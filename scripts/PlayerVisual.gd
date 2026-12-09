class_name PlayerVisual
extends Node3D

## Visual do jogador: base Quaternius (65 ossos) + Universal Animation Library.
##
## A malha e o esqueleto vêm do Universal Base Characters; os clipes vêm da
## UAL1_Standard, que usa exatamente os mesmos nomes de ossos. Não há retarget:
## as animações são copiadas para um AnimationPlayer local e tocam direto.
##
## A colisão continua no CharacterBody3D do Player.gd. Este nó cuida só do
## visual, da troca de gênero/altura e do ponto de encaixe da arma.

const MODEL_MALE := "res://assets/characters/Superhero_Male_FullBody.gltf"
const MODEL_FEMALE := "res://assets/characters/Superhero_Female_FullBody.gltf"
const UAL_PATH := "res://assets/animations/UAL1_Standard.glb"

# Textura provisória de naufrágio, gerada por tools/generate_player_texture.py.
# Substitui o albedo realista do Quaternius mantendo normal e roughness.
const TEXTURE_MALE := "res://assets/characters/T_Superhero_Male_Survivor.png"
const TEXTURE_FEMALE := "res://assets/characters/T_Superhero_Female_Survivor.png"

# Cel shading: bandas duras + rim light no modelo, contorno por next_pass.
const TOON_SHADER := preload("res://assets/shaders/player_toon.gdshader")
const OUTLINE_COLOR := Color(0.07, 0.02, 0.04)
const OUTLINE_WIDTH := 0.011

# Cabelo provisório: o Quaternius FullBody é careca (o material "Hair" é só das
# sobrancelhas). Este tom é o "Natural" e também tinge as sobrancelhas.
const DEFAULT_HAIR_COLOR := Color(0.20, 0.13, 0.09)

const ANIM_IDLE := "Idle"
const ANIM_WALK := "Walk"
const ANIM_SPRINT := "Sprint"
const ANIM_CROUCH_IDLE := "Crouch_Idle"
const ANIM_CROUCH_WALK := "Crouch_Fwd"
const ANIM_ATTACK := "Sword_Attack"
const ANIM_HIT := "Hit_Chest"
const ANIM_DEATH := "Death01"
const ANIM_INTERACT := "Interact"

# Teto de velocidade da animação por clipe. O jogo anda mais rápido do que o
# passo natural da UAL (walk 6,2 m/s contra ~1,0 m/s do clipe), então casar
# 100% deixaria as pernas em 6x. Estes tetos reduzem o deslize sem virar blur;
# o Sprint fica praticamente casado (2,73x) e o Walk/Crouch ficam em 2x.
const MAX_SPEED_SCALE := {
	"Walk": 2.0,
	"Sprint": 2.8,
	"Crouch_Fwd": 2.0,
}

# Clipes que devem repetir. O importador já marca os "_Loop"; a lista garante
# o loop mesmo se o nome chegar sem o sufixo.
const LOOPING := [
	"Idle", "Walk", "Sprint", "Jog_Fwd", "Crouch_Idle", "Crouch_Fwd",
	"Swim_Idle", "Swim_Fwd", "Sword_Idle", "Spell_Simple_Idle",
	"Idle_Talking", "Idle_Torch", "Dance", "Push", "Driving", "Sitting_Idle",
]

static var _model_cache: Dictionary = {}
static var _clip_cache: Dictionary = {}

var _model: Node3D
var _anim: AnimationPlayer
var _skeleton: Skeleton3D
var _hand_socket: BoneAttachment3D
var _weapon_pivot: Node3D
var _current := ""
var _height := 1.8
var _stride_cache: Dictionary = {}


## Monta o modelo e o AnimationPlayer. "gender": "male" ou "female".
## "height" e "build" são multiplicadores (1.0 = base Quaternius).
func setup(gender: String = "male", height: float = 1.0, build: float = 1.0,
		hair_color: Color = Color.WHITE) -> bool:
	_clear()
	var female := gender.to_lower().begins_with("f")
	var path := MODEL_FEMALE if female else MODEL_MALE
	var scene := _load_model(path)
	if scene == null:
		push_warning("PlayerVisual: modelo não encontrado: %s" % path)
		return false

	_model = scene.instantiate() as Node3D
	if _model == null:
		push_warning("PlayerVisual: falha ao instanciar %s" % path)
		return false

	# O glTF do Quaternius olha para +Z e o Player.gd também trata +Z como
	# frente (a hitbox de ataque fica em z = +1.15). Não giramos o modelo.
	_model.scale = Vector3(maxf(0.1, build), maxf(0.1, height), maxf(0.1, build))
	add_child(_model)

	_apply_nearest_filter(_model)
	_apply_survivor_texture(female)
	var resolved_hair := hair_color if hair_color != Color.WHITE else DEFAULT_HAIR_COLOR
	_tint_material(_model, "Hair", resolved_hair)
	# Depois do albedo/tint, para o shader herdar textura e cor finais.
	_toonify(_model)

	_skeleton = _model.find_child("Skeleton3D", true, false) as Skeleton3D
	_height = _measure_height(_model) * maxf(0.1, height)
	_setup_animations()
	_setup_hand_socket()
	_setup_hair(resolved_hair)
	_build_sword()
	play_idle()
	return true


func _clear() -> void:
	_model = null
	_anim = null
	_skeleton = null
	_hand_socket = null
	_weapon_pivot = null
	_current = ""
	for child in get_children():
		remove_child(child)
		child.free()


func _load_model(path: String) -> PackedScene:
	if _model_cache.has(path):
		return _model_cache[path] as PackedScene
	var scene := load(path) as PackedScene
	_model_cache[path] = scene
	return scene


# --- Animação ---------------------------------------------------------

func _setup_animations() -> void:
	_anim = AnimationPlayer.new()
	_anim.name = "AnimationPlayer"
	_anim.playback_default_blend_time = 0.12
	add_child(_anim)
	_anim.root_node = _anim.get_path_to(_model)

	var clips := _load_clips()
	var library := AnimationLibrary.new()
	for name in clips.keys():
		library.add_animation(str(name), clips[name] as Animation)
	_anim.add_animation_library("", library)
	_measure_strides()


# Mede o passo de cada clipe de locomoção: o quanto o pé viaja em Z ao longo
# do ciclo. Com isso a animação acelera junto com a velocidade real do Player.
func _measure_strides() -> void:
	_stride_cache.clear()
	if _skeleton == null or _anim == null:
		return
	var left := _skeleton.find_bone("foot_l")
	var right := _skeleton.find_bone("foot_r")
	if left < 0 or right < 0:
		return
	const SAMPLES := 32
	for clip_name in MAX_SPEED_SCALE.keys():
		if not _anim.has_animation(clip_name):
			continue
		var clip := _anim.get_animation(clip_name)
		if clip == null or clip.length <= 0.0:
			continue
		var lo_l := INF
		var hi_l := -INF
		var lo_r := INF
		var hi_r := -INF
		_anim.play(clip_name, 0.0)
		for i in SAMPLES:
			_anim.seek(clip.length * float(i) / float(SAMPLES), true)
			var pl := _skeleton.get_bone_global_pose(left).origin.z
			var pr := _skeleton.get_bone_global_pose(right).origin.z
			lo_l = minf(lo_l, pl)
			hi_l = maxf(hi_l, pl)
			lo_r = minf(lo_r, pr)
			hi_r = maxf(hi_r, pr)
		var step := ((hi_l - lo_l) + (hi_r - lo_r)) * 0.5
		_stride_cache[clip_name] = 2.0 * step / clip.length
	_anim.stop()


## Velocidade natural (m/s) do clipe, já com a escala do corpo aplicada.
func natural_speed(clip_name: String) -> float:
	if not _stride_cache.has(clip_name):
		return 0.0
	var scale_z := _model.scale.z if _model != null else 1.0
	return float(_stride_cache[clip_name]) * scale_z


func _load_clips() -> Dictionary:
	if not _clip_cache.is_empty():
		return _clip_cache
	var scene := load(UAL_PATH) as PackedScene
	if scene == null:
		push_warning("PlayerVisual: UAL não encontrada: %s" % UAL_PATH)
		return _clip_cache
	var root := scene.instantiate()
	var source := root.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if source != null:
		for raw_name in source.get_animation_list():
			var name := str(raw_name)
			if name.ends_with("_Loop"):
				name = name.substr(0, name.length() - 5)
			var anim := source.get_animation(raw_name).duplicate() as Animation
			if anim != null:
				_clip_cache[name] = _rotations_only(anim, name)
	root.free()
	return _clip_cache


# A UAL traz posição e escala de todos os ossos. Removemos essas trilhas para
# o personagem não deslizar (root motion) e para a escala escolhida no
# personagem valer em todos os clipes.
func _rotations_only(anim: Animation, name: String) -> Animation:
	for i in range(anim.get_track_count() - 1, -1, -1):
		var type := anim.track_get_type(i)
		if type == Animation.TYPE_POSITION_3D or type == Animation.TYPE_SCALE_3D:
			anim.remove_track(i)
	if name in LOOPING:
		anim.loop_mode = Animation.LOOP_LINEAR
	return anim


func play(name: String, speed: float = 1.0, restart: bool = false) -> void:
	if _anim == null or not _anim.has_animation(name):
		return
	if _current == name and not restart:
		# Mesmo clipe com velocidade diferente (ex.: walk -> sprint mais rápido
		# sem trocar de clipe): atualiza sem reiniciar o ciclo.
		if not is_equal_approx(_anim.get_playing_speed(), speed):
			var position := _anim.current_animation_position
			_current = name
			_anim.play(name, 0.0, maxf(0.01, speed))
			_anim.seek(position, true)
		return
	_current = name
	_anim.play(name, 0.12, maxf(0.01, speed))


func play_idle() -> void:
	play(ANIM_IDLE)


func play_move(sprinting: bool, stealth: bool, moving: bool = true,
		move_speed: float = 0.0) -> void:
	var name := ANIM_IDLE
	if stealth:
		name = ANIM_CROUCH_WALK if moving else ANIM_CROUCH_IDLE
	elif moving:
		name = ANIM_SPRINT if sprinting else ANIM_WALK
	var speed := 1.0
	if moving and move_speed > 0.0 and MAX_SPEED_SCALE.has(name):
		var natural := natural_speed(name)
		if natural > 0.01:
			speed = clampf(move_speed / natural, 1.0, float(MAX_SPEED_SCALE[name]))
	play(name, speed)


func play_attack(speed: float = 1.5) -> void:
	play(ANIM_ATTACK, speed, true)


## Duração real do clipe de ataque na velocidade pedida. O Player usa isso para
## manter o ataque ativo até o fim da animação, sem cortar o golpe no meio.
func attack_duration(speed: float = 1.5) -> float:
	if _anim == null or not _anim.has_animation(ANIM_ATTACK):
		return 0.4
	return _anim.get_animation(ANIM_ATTACK).length / maxf(0.01, speed)


func play_hit() -> void:
	play(ANIM_HIT, 1.0, true)


func play_death() -> void:
	play(ANIM_DEATH, 1.0, true)


func play_interact() -> void:
	play(ANIM_INTERACT, 1.5, true)


func current_animation() -> String:
	return _current


func animation_player() -> AnimationPlayer:
	return _anim


func skeleton() -> Skeleton3D:
	return _skeleton


## Ponto onde a arma é presa. Fica no osso hand_r para acompanhar o ataque.
func weapon_pivot() -> Node3D:
	return _weapon_pivot


# --- Esqueleto e encaixe ---------------------------------------------

func _setup_hand_socket() -> void:
	if _skeleton == null:
		return
	var bone := _skeleton.find_bone("hand_r")
	if bone < 0:
		push_warning("PlayerVisual: osso hand_r não encontrado")
		return
	_hand_socket = BoneAttachment3D.new()
	_hand_socket.name = "HandSocket"
	_skeleton.add_child(_hand_socket)
	_hand_socket.bone_name = "hand_r"
	_hand_socket.bone_idx = bone

	_weapon_pivot = Node3D.new()
	_weapon_pivot.name = "WeaponPivot"
	_hand_socket.add_child(_weapon_pivot)


# Cabelo provisório preso ao osso Head. O Quaternius FullBody não tem malha de
# cabelo, então uma calota simples dá silhueta e torna a cor escolhida visível.
func _setup_hair(color: Color) -> void:
	if _skeleton == null:
		return
	var bone := _skeleton.find_bone("Head")
	if bone < 0:
		push_warning("PlayerVisual: osso Head não encontrado")
		return

	var socket := BoneAttachment3D.new()
	socket.name = "HairSocket"
	_skeleton.add_child(socket)
	socket.bone_name = "Head"
	socket.bone_idx = bone

	var material := _toon_flat(color)

	var cap := SphereMesh.new()
	cap.radius = 0.125
	cap.height = 0.25
	cap.radial_segments = 8
	cap.rings = 4

	var hair := MeshInstance3D.new()
	hair.name = "HairCap"
	hair.mesh = cap
	hair.material_override = material
	hair.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hair.position = Vector3(0.0, 0.12, -0.045)
	hair.scale = Vector3(1.0, 0.95, 0.95)
	socket.add_child(hair)

	# Volume atrás/na nuca para o cabelo não parecer só um chapéu.
	var back_mesh := SphereMesh.new()
	back_mesh.radius = 0.105
	back_mesh.height = 0.21
	back_mesh.radial_segments = 8
	back_mesh.rings = 4

	var back := MeshInstance3D.new()
	back.name = "HairBack"
	back.mesh = back_mesh
	back.material_override = material
	back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	back.position = Vector3(0.0, 0.11, -0.075)
	back.scale = Vector3(0.95, 0.95, 0.9)
	socket.add_child(back)

	# Franja em prismas achatados no topo do rosto: lê como cabelo de anime
	# sem virar uma coroa de espinhos. Continua presa ao osso Head.
	var bangs := [-0.08, -0.04, 0.0, 0.04, 0.08]
	for i in bangs.size():
		var x: float = bangs[i]
		var bang := PrismMesh.new()
		bang.size = Vector3(0.045, 0.068 + 0.014 * float(i % 2), 0.05)

		var fringe := MeshInstance3D.new()
		fringe.mesh = bang
		fringe.material_override = material
		fringe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fringe.position = Vector3(x, 0.135, 0.075)
		fringe.rotation_degrees = Vector3(0.0, 0.0, 180.0 + x * 80.0)
		socket.add_child(fringe)

	var side_tufts := [-0.108, 0.108]
	for x in side_tufts:
		var side := PrismMesh.new()
		side.size = Vector3(0.042, 0.14, 0.05)

		var tuft := MeshInstance3D.new()
		tuft.mesh = side
		tuft.material_override = material
		tuft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tuft.position = Vector3(x, 0.07, 0.015)
		tuft.rotation_degrees = Vector3(0.0, 0.0, 180.0 + signf(x) * 6.0)
		socket.add_child(tuft)


# Espada provisória do protótipo. O encaixe segue o osso hand_r; o ajuste
# fino de posição/rotação fica no WeaponPivot para não mexer no esqueleto.
func _build_sword() -> void:
	if _weapon_pivot == null:
		return
	var steel := _toon_flat(Color(0.34, 0.37, 0.42))
	var grip_material := _toon_flat(Color(0.24, 0.16, 0.10))

	# O osso hand_r tem origem no punho e +Y aponta para os dedos. O cabo fica
	# no meio da palma, a guarda logo após os dedos e a lâmina além da mão.
	var blade := MeshInstance3D.new()
	var blade_mesh := BoxMesh.new()
	blade_mesh.size = Vector3(0.075, 0.78, 0.035)
	blade.mesh = blade_mesh
	blade.material_override = steel
	blade.position = Vector3(0.0, 0.54, 0.0)
	_weapon_pivot.add_child(blade)

	var guard := MeshInstance3D.new()
	var guard_mesh := BoxMesh.new()
	guard_mesh.size = Vector3(0.26, 0.035, 0.06)
	guard.mesh = guard_mesh
	guard.material_override = steel
	guard.position = Vector3(0.0, 0.15, 0.0)
	_weapon_pivot.add_child(guard)

	var grip := MeshInstance3D.new()
	var grip_mesh := CylinderMesh.new()
	grip_mesh.top_radius = 0.028
	grip_mesh.bottom_radius = 0.028
	grip_mesh.height = 0.16
	grip.mesh = grip_mesh
	grip.material_override = grip_material
	grip.position = Vector3(0.0, 0.06, 0.0)
	_weapon_pivot.add_child(grip)


# --- Material e medida ------------------------------------------------

# Pixel art: filtro nearest em todas as superfícies do personagem.
func _apply_nearest_filter(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh != null:
			for surface in mesh.mesh.get_surface_count():
				var material := mesh.get_active_material(surface)
				if material is BaseMaterial3D:
					var copy := (material as BaseMaterial3D).duplicate() as BaseMaterial3D
					copy.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
					mesh.set_surface_override_material(surface, copy)
	for child in node.get_children():
		_apply_nearest_filter(child)


# Troca só o albedo do corpo (a textura cujo caminho contém "superhero"),
# preservando normal/roughness e o filtro nearest já aplicado.
func _apply_survivor_texture(female: bool) -> void:
	var path := TEXTURE_FEMALE if female else TEXTURE_MALE
	var texture := load(path) as Texture2D
	if texture == null:
		push_warning("PlayerVisual: textura de sobrevivente ausente: %s" % path)
		return
	_set_albedo(_model, "superhero", texture)


func _set_albedo(node: Node, path_part: String, texture: Texture2D) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh != null:
			for surface in mesh.mesh.get_surface_count():
				var material := mesh.get_active_material(surface)
				if material is BaseMaterial3D:
					var base := material as BaseMaterial3D
					var current := base.albedo_texture
					if current != null and current.resource_path.to_lower().contains(path_part):
						var copy := base.duplicate() as BaseMaterial3D
						copy.albedo_texture = texture
						mesh.set_surface_override_material(surface, copy)
	for child in node.get_children():
		_set_albedo(child, path_part, texture)


# Tingir preserva a textura: albedo_color multiplica a cor original.
func _tint_material(node: Node, name_part: String, color: Color) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh != null:
			for surface in mesh.mesh.get_surface_count():
				var material := mesh.get_active_material(surface)
				if material is BaseMaterial3D:
					var base := material as BaseMaterial3D
					if str(base.resource_name).to_lower().contains(name_part.to_lower()):
						var copy := base.duplicate() as BaseMaterial3D
						copy.albedo_color = color
						mesh.set_surface_override_material(surface, copy)
	for child in node.get_children():
		_tint_material(child, name_part, color)


# Converte os materiais do glTF em ShaderMaterial de cel shading, preservando
# textura e cor. Olhos e sobrancelhas ficam sem contorno para não fechar a
# expressão; o resto ganha o contorno do next_pass.
func _toonify(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh != null:
			for surface in mesh.mesh.get_surface_count():
				var material := mesh.get_active_material(surface)
				if material is BaseMaterial3D:
					var base := material as BaseMaterial3D
					var name_lower := str(base.resource_name).to_lower()
					var wants_outline := not name_lower.contains("eye") \
						and not name_lower.contains("hair")
					mesh.set_surface_override_material(
						surface, _make_toon(base, wants_outline))
	for child in node.get_children():
		_toonify(child)


func _make_toon(base: BaseMaterial3D, outline: bool = true) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = TOON_SHADER
	material.set_shader_parameter("albedo_tex", base.albedo_texture)
	material.set_shader_parameter("use_texture", base.albedo_texture != null)
	material.set_shader_parameter("flat_color", base.albedo_color)
	material.set_shader_parameter("tint", base.albedo_color)
	if outline:
		material.next_pass = _make_outline()
	return material


func _toon_flat(color: Color, outline: bool = true) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = TOON_SHADER
	material.set_shader_parameter("use_texture", false)
	material.set_shader_parameter("flat_color", color)
	if outline:
		material.next_pass = _make_outline()
	return material


func _make_outline() -> StandardMaterial3D:
	var outline := StandardMaterial3D.new()
	outline.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	outline.albedo_color = OUTLINE_COLOR
	outline.cull_mode = BaseMaterial3D.CULL_FRONT
	outline.grow = true
	outline.grow_amount = OUTLINE_WIDTH
	return outline


func _measure_height(node: Node) -> float:
	var top := 0.0
	for child in node.get_children():
		top = maxf(top, _measure_height(child))
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh != null:
			var box := mesh.get_aabb()
			var corners := [
				box.position, box.end,
				Vector3(box.position.x, box.position.y, box.end.z),
				Vector3(box.position.x, box.end.y, box.position.z),
				Vector3(box.end.x, box.position.y, box.position.z),
				Vector3(box.end.x, box.end.y, box.position.z),
				Vector3(box.end.x, box.position.y, box.end.z),
				Vector3(box.position.x, box.end.y, box.end.z),
			]
			for corner in corners:
				top = maxf(top, (mesh.transform * corner).y)
	return top


func height() -> float:
	return _height
