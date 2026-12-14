class_name PlayerVisual
extends Node3D

## Visual do jogador: corpo 3D do arqueiro (rig Mixamo, 65 ossos) + cabeça 2D.
##
## O corpo vem de `archer.glb`, já com as 48 animações assadas dentro do GLB
## (retarget da UAL para o rig Mixamo). A cabeça é uma camada 2D presa ao osso
## `mixamorig_Head`: quatro vistas (frente, 3/4, perfil, costas) escolhidas
## conforme o ângulo entre a câmera e o personagem. O cabelo é tingido no
## shader pela máscara, mantendo o sombreado pintado à mão.
##
## A colisão continua no CharacterBody3D do Player.gd. Este nó cuida só do
## visual, da troca de altura/porte/cabelo e do ponto de encaixe da arma.

const MODEL_PATH := "res://assets/characters/archer/archer.glb"
const HEAD_ATLAS := "res://assets/characters/archer/head/head_atlas.png"
const HEAD_MASK := "res://assets/characters/archer/head/head_hair_mask.png"
const HEAD_SHADER := preload("res://assets/shaders/head_billboard.gdshader")
const WeaponBuilderScript = preload("res://scripts/WeaponBuilder.gd")
const AimPoseModifierScript = preload("res://scripts/AimPoseModifier.gd")
const ArmPoseModifierScript = preload("res://scripts/ArmPoseModifier.gd")

const TOON_SHADER := preload("res://assets/shaders/player_toon.gdshader")
const OUTLINE_COLOR := Color(0.07, 0.02, 0.04)
const OUTLINE_WIDTH := 0.011

## Color.WHITE é o sentinela de "manter o cabelo pintado" (sem tintura).
const DEFAULT_HAIR_COLOR := Color(0.33, 0.20, 0.12)

# Osso Mixamo no Godot: os dois-pontos do glTF viram underscore.
const BONE_HEAD := "mixamorig_Head"
const BONE_HAND := "mixamorig_RightHand"
const BONE_SPINE2 := "mixamorig_Spine2"
const BONE_FOOT_L := "mixamorig_LeftFoot"
const BONE_FOOT_R := "mixamorig_RightFoot"

# Altura final do herói em metros (com a cabeça 2D). O corpo cru mede ~1,13 m;
# o fator é calculado no setup para caber no mundo e na cápsula de 1,45 m.
const TARGET_HEIGHT := 1.78

# O arco é modelado em metros e preso ao punho direito. O osso aponta para os
# dedos (+Y), então o arco gira 90° para os limbos ficarem perpendiculares à mão.
const BOW_ROTATION := Vector3(0.0, 0.0, 90.0)
const BOW_POSITION := Vector3(0.0, 0.075, 0.0)
const BOW_SCALE := 0.94

# Correção de rotação (roll) nos braços para todos os clipes. O retarget por
# "swing" (só direção) perdia o giro do braço em torno do próprio eixo: as
# ombreiras e a parte de cima do braço giravam para dentro do peito e parecia
# faltar o peitoral. +24° no braço esquerdo e -24° no direito abrem os ombros
# sem levantar a aba da ombreira (42° abria uma fresta na frente do ombro).
# Ajustável só para diagnóstico (previews/testes podem mudar antes do setup).
static var ARM_TWIST_LEFT_DEG := 24.0
static var ARM_TWIST_RIGHT_DEG := -24.0

# Velocidade com que a pose de mira entra/sai (peso 0..1 por segundo).
const AIM_BLEND_SPEED := 7.0

# Linhas do atlas da cabeça (4 vistas por linha).
const EXPR_NEUTRAL := 0
const EXPR_ATTACK := 1
const EXPR_RUN := 2
const EXPR_HURT := 3
const EXPR_DEAD := 4
const EXPRESSION_COUNT := 5

# A cabeça é desenhada em 300 px de altura útil; 0,00086 m/px deixa o crânio
# com ~0,28 m, proporção de anime contra o corpo de 1,13 m.
const HEAD_PIXEL_SIZE := 0.00086
# Centro do sprite acima do osso Head: o osso fica na base do crânio.
const HEAD_CENTER_OFFSET := 0.030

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
# passo natural dos clipes, então casar 100% deixaria as pernas em 6x. Estes
# tetos reduzem o deslize sem virar blur.
const MAX_SPEED_SCALE := {
	"Walk": 2.0,
	"Sprint": 2.8,
	"Crouch_Fwd": 2.0,
}

# Clipes que devem repetir. O importador marca os que terminam em "_Loop";
# estes garantem o loop mesmo quando o nome chega sem o sufixo.
const LOOPING := [
	"Idle", "Walk", "Sprint", "Jog_Fwd", "Run_Unarmed", "Crouch_Idle",
	"Crouch_Fwd", "Swim_Idle", "Swim_Fwd", "Sword_Idle", "Spell_Simple_Idle",
	"Idle_Talking", "Idle_Torch", "Dance", "Push", "Driving", "Sitting_Idle",
]

const VIEW_FRONT := 0
const VIEW_THREE_QUARTER := 1
const VIEW_SIDE := 2
const VIEW_BACK := 3

static var _model_cache: Dictionary = {}
# Biblioteca de animações intacta do GLB. O PackedScene é cacheado e o
# AnimationPlayer compartilha os recursos entre instâncias; sem esta cópia,
# cada setup (criação + apply_appearance) reaplicaria o twist dos braços.
static var _anim_source_cache: Dictionary = {}

var _model: Node3D
var _anim: AnimationPlayer
var _skeleton: Skeleton3D
var _weapon_pivot: Node3D
var _head: Sprite3D
var _head_material: ShaderMaterial
var _head_bone := -1
var _quiver: Node3D
var _quiver_bone := -1
var _bow: Node3D
var _bow_rest := Transform3D.IDENTITY
var _bow_aiming := false
var _aim_modifier: SkeletonModifier3D
var _arm_modifier: SkeletonModifier3D
var _aim_target := 0.0
var _aim_weight := 0.0
var _current := ""
var _height := 1.4
var _stride_cache: Dictionary = {}
var _view := VIEW_FRONT
var _expression := EXPR_NEUTRAL
var _expression_hold := 0.0


## Monta o modelo e o AnimationPlayer. O parâmetro "gender" é mantido por
## compatibilidade com a criação de personagem, mas o jogo tem um só herói.
## "height" e "build" são multiplicadores (1.0 = base).
func setup(_gender: String = "male", height: float = 1.0, build: float = 1.0,
		hair_color: Color = Color.WHITE) -> bool:
	_clear()
	var scene := _load_model(MODEL_PATH)
	if scene == null:
		push_warning("PlayerVisual: modelo não encontrado: %s" % MODEL_PATH)
		return false

	_model = scene.instantiate() as Node3D
	if _model == null:
		push_warning("PlayerVisual: falha ao instanciar %s" % MODEL_PATH)
		return false

	# O rig olha para +Z, a mesma frente que o Player.gd usa (hitbox em z=+1.15).
	# O corpo cru mede ~1,13 m sem cabeça; normalizamos para TARGET_HEIGHT para
	# o herói ler na mesma escala do mundo e dos mobs.
	var raw_body := _measure_height(_model)
	var norm := TARGET_HEIGHT / maxf(0.5, raw_body + 0.24)
	_model.scale = Vector3(maxf(0.1, build), maxf(0.1, height), maxf(0.1, build)) * norm
	add_child(_model)

	_toonify(_model)

	_skeleton = _model.find_child("Skeleton3D", true, false) as Skeleton3D
	if _skeleton == null:
		push_warning("PlayerVisual: Skeleton3D ausente em %s" % MODEL_PATH)
		return false
	_head_bone = _skeleton.find_bone(BONE_HEAD)

	_height = (raw_body + 0.24) * _model.scale.y
	_setup_animations()
	_setup_arm_modifier()
	_setup_aim_modifier()
	_setup_hand_socket()
	_setup_head(hair_color)
	_setup_quiver()
	_build_bow()
	play_idle()
	return true


func _clear() -> void:
	_model = null
	_anim = null
	_skeleton = null
	_weapon_pivot = null
	_head = null
	_head_material = null
	_head_bone = -1
	_quiver = null
	_quiver_bone = -1
	_bow = null
	_aim_modifier = null
	_arm_modifier = null
	_aim_target = 0.0
	_aim_weight = 0.0
	_current = ""
	_view = VIEW_FRONT
	_expression = EXPR_NEUTRAL
	_expression_hold = 0.0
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
	var source := _model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if source == null:
		push_warning("PlayerVisual: AnimationPlayer ausente no GLB")
		return
	_anim = source
	_anim.playback_default_blend_time = 0.12
	# Cada instância/setup recebe uma cópia própria das animações: os recursos do
	# GLB são compartilhados, e as edições abaixo (remover trilhas, girar braços)
	# se acumulariam entre a prévia da criação e o player.
	var library := _anim.get_animation_library("")
	if library != null:
		var pristine := _anim_source_cache.get(MODEL_PATH) as AnimationLibrary
		if pristine == null:
			pristine = library.duplicate(true) as AnimationLibrary
			_anim_source_cache[MODEL_PATH] = pristine
		var copy := pristine.duplicate(true) as AnimationLibrary
		_anim.remove_animation_library("")
		_anim.add_animation_library("", copy)
		library = copy
	# A pose de referência T não é um clipe de gameplay.
	if library != null and library.has_animation("A_TPose"):
		library.remove_animation("A_TPose")
	for name in _anim.get_animation_list():
		var clip := _anim.get_animation(name)
		if clip != null:
			_rotations_only(clip, name)
			_apply_arm_twist(clip)
	_measure_strides()


# Gira os braços em torno do próprio eixo (osso Y local) em todos os clipes.
# O retarget por direção não carrega o roll; sem isto as ombreiras caíam para
# dentro do peito em Idle/Walk. O giro é multiplicado à direita do key, o que
# preserva a direção do osso (ver AimPoseModifier para a mesma ideia em runtime).
# O antebraço recebe o giro inverso: assim o twist fica só no braço (ombreira e
# manga) e não gira o antebraço/mão, que continuam com o roll original do clipe.
func _apply_arm_twist(anim: Animation) -> void:
	for i in anim.get_track_count():
		if anim.track_get_type(i) != Animation.TYPE_ROTATION_3D:
			continue
		var path := str(anim.track_get_path(i))
		var twist := Quaternion.IDENTITY
		var counter := false
		if path.ends_with(":mixamorig_LeftArm"):
			twist = Quaternion(Vector3.UP, deg_to_rad(ARM_TWIST_LEFT_DEG))
		elif path.ends_with(":mixamorig_RightArm"):
			twist = Quaternion(Vector3.UP, deg_to_rad(ARM_TWIST_RIGHT_DEG))
		elif path.ends_with(":mixamorig_LeftForeArm"):
			twist = Quaternion(Vector3.UP, deg_to_rad(ARM_TWIST_LEFT_DEG))
			counter = true
		elif path.ends_with(":mixamorig_RightForeArm"):
			twist = Quaternion(Vector3.UP, deg_to_rad(ARM_TWIST_RIGHT_DEG))
			counter = true
		else:
			continue
		for k in anim.track_get_key_count(i):
			var q: Quaternion = anim.track_get_key_value(i, k)
			if counter:
				q = twist.inverse() * q
			else:
				q = q * twist
			anim.track_set_key_value(i, k, q.normalized())


# Os clipes vêm do Blender com trilhas de posição em todos os ossos (o GLB
# exporta TRS completo). Removemos posição e escala para o personagem não
# deslizar (root motion) e para a escala escolhida valer em todos os clipes.
func _rotations_only(anim: Animation, name: String) -> void:
	for i in range(anim.get_track_count() - 1, -1, -1):
		var type := anim.track_get_type(i)
		if type == Animation.TYPE_POSITION_3D or type == Animation.TYPE_SCALE_3D:
			anim.remove_track(i)
	if name in LOOPING:
		anim.loop_mode = Animation.LOOP_LINEAR


# Mede o passo de cada clipe de locomoção: o quanto o pé viaja no eixo para
# frente ao longo do ciclo. Com isso a animação acelera junto com a velocidade
# real do Player. O esqueleto Mixamo fica em centímetros e com o eixo para
# frente em +Y local (a Armature gira 90° em X), por isso a conversão de escala.
func _measure_strides() -> void:
	_stride_cache.clear()
	if _skeleton == null or _anim == null:
		return
	var left := _skeleton.find_bone(BONE_FOOT_L)
	var right := _skeleton.find_bone(BONE_FOOT_R)
	if left < 0 or right < 0:
		return
	var unit := _skeleton.global_transform.basis.get_scale().y
	if unit < 1e-6:
		unit = 1.0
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
			var pl := _skeleton.get_bone_global_pose(left).origin.y
			var pr := _skeleton.get_bone_global_pose(right).origin.y
			lo_l = minf(lo_l, pl)
			hi_l = maxf(hi_l, pl)
			lo_r = minf(lo_r, pr)
			hi_r = maxf(hi_r, pr)
		var step := ((hi_l - lo_l) + (hi_r - lo_r)) * 0.5
		_stride_cache[clip_name] = 2.0 * step * unit / clip.length
	_anim.stop()


## Velocidade natural (m/s) do clipe, já em unidades de mundo.
func natural_speed(clip_name: String) -> float:
	if not _stride_cache.has(clip_name):
		return 0.0
	return float(_stride_cache[clip_name])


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
	set_expression(EXPR_NEUTRAL)
	play(ANIM_IDLE)


func play_move(sprinting: bool, stealth: bool, moving: bool = true,
		move_speed: float = 0.0) -> void:
	var name := ANIM_IDLE
	if stealth:
		name = ANIM_CROUCH_WALK if moving else ANIM_CROUCH_IDLE
	elif moving:
		name = ANIM_SPRINT if sprinting else ANIM_WALK
	if _expression_hold <= 0.0:
		set_expression(EXPR_RUN if (moving and sprinting) else EXPR_NEUTRAL)
	var speed := 1.0
	if moving and move_speed > 0.0 and MAX_SPEED_SCALE.has(name):
		var natural := natural_speed(name)
		if natural > 0.01:
			speed = clampf(move_speed / natural, 1.0, float(MAX_SPEED_SCALE[name]))
	play(name, speed)


func play_attack(speed: float = 1.5) -> void:
	set_expression(EXPR_ATTACK)
	play(ANIM_ATTACK, speed, true)


## Duração real do clipe de ataque na velocidade pedida. O Player usa isso para
## manter o ataque ativo até o fim da animação, sem cortar o golpe no meio.
func attack_duration(speed: float = 1.5) -> float:
	if _anim == null or not _anim.has_animation(ANIM_ATTACK):
		return 0.4
	return _anim.get_animation(ANIM_ATTACK).length / maxf(0.01, speed)


func play_hit() -> void:
	play(ANIM_HIT, 1.0, true)
	set_expression(EXPR_HURT, 0.45)


func play_death() -> void:
	play(ANIM_DEATH, 1.0, true)
	set_expression(EXPR_DEAD, death_duration() + 0.2)


## Duração do clipe de morte a 1x (o Player espera isso antes de renascer).
func death_duration() -> float:
	if _anim == null or not _anim.has_animation(ANIM_DEATH):
		return 2.2
	return _anim.get_animation(ANIM_DEATH).length


func play_interact() -> void:
	set_expression(EXPR_NEUTRAL, 0.0)
	play(ANIM_INTERACT, 2.2, true)


func current_animation() -> String:
	return _current


func animation_player() -> AnimationPlayer:
	return _anim


func skeleton() -> Skeleton3D:
	return _skeleton


## Ponto onde a arma é presa. Fica no osso da mão direita para acompanhar o ataque.
func weapon_pivot() -> Node3D:
	return _weapon_pivot


## Vista atual da cabeça 2D (0 frente, 1 três quartos, 2 perfil, 3 costas).
func head_view() -> int:
	return _view


## Entra/sai da pose de arco (puxar a corda). O modificador mistura com o clipe
## atual, então andar mirando continua animado.
func set_aiming(active: bool) -> void:
	_aim_target = 1.0 if active else 0.0


## Peso atual da pose de mira (0..1), útil para HUD/testes.
func aim_weight() -> float:
	return _aim_weight


## Nó do arco, para a flecha sair do punho certo.
func bow_node() -> Node3D:
	return _bow


## Expressão atual da cabeça 2D (linha do atlas; ver EXPR_*).
func expression() -> int:
	return _expression


## Troca a expressão da cabeça. "hold" > 0 mantém a expressão por esse tempo
## (dano, morte) mesmo que o Player esteja chamando play_move a cada quadro.
func set_expression(index: int, hold: float = 0.0) -> void:
	var clamped := clampi(index, 0, EXPRESSION_COUNT - 1)
	if hold > _expression_hold:
		_expression_hold = hold
	if clamped == _expression and _head != null:
		return
	_expression = clamped
	_apply_head_frame()


# --- Esqueleto e encaixe ---------------------------------------------

func _setup_hand_socket() -> void:
	if _skeleton == null:
		return
	var bone := _skeleton.find_bone(BONE_HAND)
	if bone < 0:
		push_warning("PlayerVisual: osso %s não encontrado" % BONE_HAND)
		return

	var socket := BoneAttachment3D.new()
	socket.name = "HandSocket"
	_skeleton.add_child(socket)
	socket.bone_name = BONE_HAND
	socket.bone_idx = bone

	_weapon_pivot = Node3D.new()
	_weapon_pivot.name = "WeaponPivot"
	# O esqueleto Mixamo está em centímetros (Armature com escala ~0,0075).
	# O anexo herda essa escala; compensamos para a arma ser desenhada em metros.
	var unit := _skeleton.global_transform.basis.get_scale()
	_weapon_pivot.scale = Vector3(
		1.0 / maxf(unit.x, 1e-6),
		1.0 / maxf(unit.y, 1e-6),
		1.0 / maxf(unit.z, 1e-6))
	socket.add_child(_weapon_pivot)


# --- Cabeça 2D --------------------------------------------------------

# Sprite3D preso ao osso Head, mas posicionado em coordenadas de mundo para
# não herdar a rotação do osso (a cabeça 2D fica sempre em pé) nem a escala em
# centímetros do esqueleto. A vista troca conforme o ângulo da câmera.
func _setup_head(hair_color: Color) -> void:
	if _skeleton == null or _head_bone < 0:
		push_warning("PlayerVisual: osso %s não encontrado" % BONE_HEAD)
		return
	var atlas := load(HEAD_ATLAS) as Texture2D
	var mask := load(HEAD_MASK) as Texture2D
	if atlas == null:
		push_warning("PlayerVisual: atlas da cabeça ausente: %s" % HEAD_ATLAS)
		return

	_head_material = ShaderMaterial.new()
	_head_material.shader = HEAD_SHADER
	_head_material.set_shader_parameter("albedo_tex", atlas)
	_head_material.set_shader_parameter("hair_mask", mask)
	var tint := hair_color if hair_color != Color.WHITE else DEFAULT_HAIR_COLOR
	_head_material.set_shader_parameter("hair_tint", tint)
	_head_material.set_shader_parameter("hair_tint_strength",
		0.0 if hair_color == Color.WHITE else 1.0)

	_head = Sprite3D.new()
	_head.name = "HeadBillboard"
	_head.texture = atlas
	_head.hframes = 4
	_head.vframes = EXPRESSION_COUNT
	_head.frame = VIEW_FRONT
	_head.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	_head.pixel_size = HEAD_PIXEL_SIZE * _model.scale.y
	_head.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_head.material_override = _head_material
	add_child(_head)
	_update_head_transform()
	_apply_head_frame()


func _apply_head_frame() -> void:
	if _head == null:
		return
	_head.frame = _expression * 4 + _view


func _process(delta: float) -> void:
	if _expression_hold > 0.0:
		_expression_hold = maxf(0.0, _expression_hold - delta)
	_aim_weight = move_toward(_aim_weight, _aim_target, delta * AIM_BLEND_SPEED)
	if _aim_modifier != null:
		_aim_modifier.influence = _aim_weight
	if _arm_modifier != null:
		_arm_modifier.influence = 1.0 - _aim_weight
	_update_bow_aim()
	_update_head_transform()
	_update_head_view()
	_update_quiver_transform()


## Mirando, o arco deixa de seguir o roll da mão e é alinhado em mundo: limbos
## na vertical (eixo Y), corda do lado do arqueiro e a flecha apontando para a
## frente do personagem. Fora da mira ele volta ao encaixe da mão.
func _update_bow_aim() -> void:
	if _bow == null or _weapon_pivot == null:
		return
	if _aim_weight <= 0.001:
		if _bow_aiming:
			_bow.transform = _bow_rest
			_bow_aiming = false
		return
	_bow_aiming = true
	var hand_index := _skeleton.find_bone(BONE_HAND) if _skeleton != null else -1
	var aim_dir := global_transform.basis.z
	aim_dir.y = 0.0
	if aim_dir.length_squared() < 1e-6:
		aim_dir = Vector3.FORWARD
	aim_dir = aim_dir.normalized()
	var up := Vector3.UP
	var z_axis := aim_dir.cross(up).normalized()
	var aim_basis := Basis(aim_dir, up, z_axis)
	var hand_world := _bow.global_position
	if _aim_modifier != null and bool(_aim_modifier.get("has_aim_hand")):
		hand_world = _aim_modifier.get("aim_hand_world") as Vector3
	elif hand_index >= 0:
		hand_world = _skeleton.global_transform * _skeleton.get_bone_global_pose(hand_index).origin
	# O arco encostado na palma, meio passo à frente do punho.
	var aim_pos := hand_world + aim_dir * (0.045 * _model.scale.y) + up * (0.01 * _model.scale.y)
	# Transformação "no punho" para misturar quando a mira entra/sai.
	var attached := _weapon_pivot.global_transform * _bow_rest
	var from_basis := attached.basis.orthonormalized()
	var q := from_basis.get_rotation_quaternion().slerp(
		aim_basis.get_rotation_quaternion(), _aim_weight)
	var pos := attached.origin.lerp(aim_pos, _aim_weight)
	_bow.global_transform = Transform3D(Basis(q) * Basis.from_scale(Vector3.ONE * BOW_SCALE), pos)


func _update_head_transform() -> void:
	if _head == null or _skeleton == null or _head_bone < 0:
		return
	var bone := _skeleton.get_bone_global_pose(_head_bone)
	var head_world := _skeleton.global_transform * bone.origin
	var offset := HEAD_CENTER_OFFSET * _model.scale.y
	_head.global_position = head_world + global_transform.basis.y.normalized() * offset


## Escolhe a vista pela posição da câmera no espaço do personagem.
## Ângulo 0 = câmera na frente; 180 = atrás. O 3/4 e o perfil da folha olham
## para a esquerda, então o lado direito do personagem usa o sprite espelhado.
func _update_head_view() -> void:
	if _head == null:
		return
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var to_camera := camera.global_position - _head.global_position
	to_camera.y = 0.0
	if to_camera.length_squared() < 1e-6:
		return
	var local := global_transform.basis.inverse() * to_camera
	# Gira o quad para encarar a câmera no eixo Y. O billboard do Sprite3D não
	# vale aqui porque o material próprio não recebe o modo billboard.
	_head.global_rotation = Vector3(0.0, atan2(to_camera.x, to_camera.z), 0.0)
	var angle := rad_to_deg(atan2(local.x, local.z))
	var view := VIEW_BACK
	var abs_angle := absf(angle)
	if abs_angle <= 22.5:
		view = VIEW_FRONT
	elif abs_angle <= 67.5:
		view = VIEW_THREE_QUARTER
	elif abs_angle <= 112.5:
		view = VIEW_SIDE
	if view != _view:
		_view = view
		_apply_head_frame()
	_head.flip_h = angle < -0.01 and view != VIEW_BACK


## Braços: afasta/inclina um pouco para a capa não cobrir o braço e o arco.
## Na mira o peso vai a zero, porque o AimPoseModifier posa os braços por inteiro.
func _setup_arm_modifier() -> void:
	if _skeleton == null:
		return
	_arm_modifier = ArmPoseModifierScript.new()
	_arm_modifier.name = "ArmPose"
	_arm_modifier.set("character", self)
	_arm_modifier.influence = 1.0
	_skeleton.add_child(_arm_modifier)


## Posa de mira: modificador preso ao esqueleto, desligado até o Player mirar.
func _setup_aim_modifier() -> void:
	if _skeleton == null:
		return
	_aim_modifier = AimPoseModifierScript.new()
	_aim_modifier.name = "AimPose"
	_aim_modifier.set("character", self)
	_aim_modifier.influence = 0.0
	_skeleton.add_child(_aim_modifier)


# --- Arma -------------------------------------------------------------

# Arco recurvo procedural preso ao punho direito. O arco é a arma do arqueiro;
# o ataque corpo a corpo vira uma marretada com ele, e mirando ele dispara
# flechas (ArcheryController). A aljava vai nas costas.
func _build_bow() -> void:
	if _weapon_pivot == null:
		return
	var bow := WeaponBuilderScript.build_bow({
		"gold": _toon_flat(Color(0.86, 0.66, 0.24)),
		"grip": _toon_flat(Color(0.23, 0.15, 0.10)),
		"string": _toon_flat(Color(0.88, 0.86, 0.76), false),
	})
	bow.rotation_degrees = BOW_ROTATION
	bow.position = BOW_POSITION
	bow.scale = Vector3.ONE * BOW_SCALE
	_weapon_pivot.add_child(bow)
	_bow = bow
	_bow_rest = Transform3D(Basis.from_euler(bow.rotation).scaled(bow.scale), bow.position)
	_bow_aiming = false


func _setup_quiver() -> void:
	if _skeleton == null:
		return
	_quiver_bone = _skeleton.find_bone(BONE_SPINE2)
	if _quiver_bone < 0:
		push_warning("PlayerVisual: osso %s não encontrado" % BONE_SPINE2)
		return
	_quiver = WeaponBuilderScript.build_quiver({
		"leather": _toon_flat(Color(0.30, 0.20, 0.13)),
		"gold": _toon_flat(Color(0.78, 0.58, 0.20)),
		"wood": _toon_flat(Color(0.50, 0.34, 0.18)),
		"fletch": _toon_flat(Color(0.52, 0.19, 0.13)),
	})
	add_child(_quiver)
	_update_quiver_transform()


# A aljava acompanha o osso Spine2 em posição, mas mantém a orientação do corpo
# (giro do PlayerVisual) para não girar junto com o tronco nos clipes.
func _update_quiver_transform() -> void:
	if _quiver == null or _skeleton == null or _quiver_bone < 0:
		return
	var bone := _skeleton.get_bone_global_pose(_quiver_bone)
	var spine_world := _skeleton.global_transform * bone.origin
	var body := global_transform.basis
	var s := _model.scale.y
	# Meio das costas, abaixo das escápulas: a boca da aljava fica no ombro,
	# longe da cabeça (antes as penas pareciam uma mão levantada).
	_quiver.global_position = spine_world - body.z * (0.15 * s) \
		- body.y * (0.06 * s) + body.x * (0.055 * s)
	var tilt := Basis.from_euler(Vector3(deg_to_rad(10.0), 0.0, deg_to_rad(-24.0)))
	_quiver.global_transform.basis = body * tilt
	_quiver.scale = Vector3.ONE * s


# --- Material e medida ------------------------------------------------

# Converte os materiais do glTF em ShaderMaterial de cel shading, preservando
# textura e cor. O contorno por next_pass fecha a silhueta contra o cenário.
func _toonify(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh != null:
			for surface in mesh.mesh.get_surface_count():
				var material := mesh.get_active_material(surface)
				if material is BaseMaterial3D:
					mesh.set_surface_override_material(
						surface, _make_toon(material as BaseMaterial3D, true))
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
