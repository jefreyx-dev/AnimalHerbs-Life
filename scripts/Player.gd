extends CharacterBody3D
class_name PlayerController

## Top-down 3D player with primitive deformable transform rig, stealth sound ring,
## Hack'n Slash combat with game feel, and visible debug hitboxes.

signal stats_changed(hp: float, max_hp: float, stamina: float, max_stamina: float, noise_radius: float, is_stealth: bool)
signal interact_prompt_changed(text: String)

const MeshBuilder = preload("res://scripts/CreatureMeshBuilder.gd")
const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")
const ArcheryControllerScript = preload("res://scripts/ArcheryController.gd")

@export var walk_speed: float = 6.2
@export var sprint_speed: float = 9.6
@export var stealth_speed: float = 3.1

# Combo de três golpes (machado e tekko). O primeiro golpe abre o combo; os
# seguintes encadeiam se o ataque for pedido dentro da janela, e o índice volta
# ao primeiro quando a janela fecha. A arqueira tem um golpe só e nunca encadeia.
const COMBO_WINDOW := 0.55
const ATTACK_MIN_COOLDOWN := 0.26

var noise_radius: float = 1.2
var is_stealth: bool = false
var is_attacking: bool = false
var attack_cooldown: float = 0.0
var hitstop_timer: float = 0.0
var camera_shake: float = 0.0
var death_timer: float = 0.0
var interact_timer: float = 0.0
var aiming: bool = false
var archery: Node

var visual_rig: Node3D
var player_visual
var hand_pivot: Node3D
var sound_ring: MeshInstance3D
var body_hitbox_debug: MeshInstance3D
var attack_hitbox_debug: MeshInstance3D
var attack_area: Area3D
var interact_area: Area3D
var companion_rig: Node3D
var companion_pos: Vector3 = Vector3(-1.5, 0, 1.5)

var _target_rig_scale: Vector3 = Vector3.ONE
var _walk_bob_time: float = 0.0
var _combo_step: int = 0
var _combo_window: float = 0.0
var _queued_attack: bool = false
var _attack_damage: float = 28.0
var _attack_range: float = 1.15
var _nearby_interactables: Array[Node] = []
var _companion_token: int = 0

func _ready() -> void:
	add_to_group("player")
	_build_body_collider()
	_build_visual_rig()
	_build_debug_hitboxes()
	_build_sound_ring()
	_build_areas()
	_rebuild_companion()
	GameState.herbbeasts_changed.connect(_rebuild_companion)
	GameState.debug_hitbox_toggled.connect(_on_debug_toggled)
	_on_debug_toggled(GameState.debug_hitboxes_visible)
	archery = ArcheryControllerScript.new()
	add_child(archery)

func _build_body_collider() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.45
	col.shape = cap
	col.position = Vector3(0, 0.725, 0)
	add_child(col)

func _build_visual_rig() -> void:
	visual_rig = Node3D.new()
	visual_rig.name = "VisualRig"
	add_child(visual_rig)

	player_visual = PlayerVisualScript.new()
	player_visual.name = "PlayerVisual"
	visual_rig.add_child(player_visual)
	if not player_visual.setup(
			GameState.appearance_gender,
			GameState.appearance_height,
			GameState.appearance_build,
			GameState.appearance_hair_color,
			GameState.appearance_character):
		_build_fallback_rig()
		return

	hand_pivot = player_visual.weapon_pivot()
	_refresh_attack_profile()


# Mantém o protótipo jogável se o modelo importado falhar.
func _build_fallback_rig() -> void:
	var mat_body := StandardMaterial3D.new()
	mat_body.albedo_color = Color(0.22, 0.56, 0.85)
	mat_body.roughness = 0.45

	var mat_head := StandardMaterial3D.new()
	mat_head.albedo_color = Color(0.92, 0.78, 0.64)
	mat_head.roughness = 0.5

	var torso := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.32
	cap.height = 1.1
	torso.mesh = cap
	torso.material_override = mat_body
	torso.position = Vector3(0, 0.65, 0)
	visual_rig.add_child(torso)

	var head := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.24
	head.mesh = sph
	head.material_override = mat_head
	head.position = Vector3(0, 1.38, 0)
	visual_rig.add_child(head)

	hand_pivot = Node3D.new()
	hand_pivot.position = Vector3(0.38, 0.82, 0.15)
	visual_rig.add_child(hand_pivot)
	_build_sword(hand_pivot)


func _build_sword(parent: Node3D) -> void:
	var mat_blade := StandardMaterial3D.new()
	mat_blade.albedo_color = Color(0.86, 0.90, 0.95)
	mat_blade.metallic = 0.8
	mat_blade.roughness = 0.25

	var blade := MeshInstance3D.new()
	var bmesh := BoxMesh.new()
	bmesh.size = Vector3(0.10, 0.14, 0.95)
	blade.mesh = bmesh
	blade.material_override = mat_blade
	blade.position = Vector3(0, 0, 0.48)
	parent.add_child(blade)

func _build_debug_hitboxes() -> void:
	var mat_green := StandardMaterial3D.new()
	mat_green.albedo_color = Color(0.15, 0.95, 0.35, 0.28)
	mat_green.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_green.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	body_hitbox_debug = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.42
	cyl.bottom_radius = 0.42
	cyl.height = 1.55
	body_hitbox_debug.mesh = cyl
	body_hitbox_debug.material_override = mat_green
	body_hitbox_debug.position = Vector3(0, 0.78, 0)
	add_child(body_hitbox_debug)

	var mat_red := StandardMaterial3D.new()
	mat_red.albedo_color = Color(0.95, 0.20, 0.20, 0.32)
	mat_red.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_red.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	attack_hitbox_debug = MeshInstance3D.new()
	var abox := BoxMesh.new()
	abox.size = Vector3(1.8, 1.1, 1.6)
	attack_hitbox_debug.mesh = abox
	attack_hitbox_debug.material_override = mat_red
	attack_hitbox_debug.position = Vector3(0, 0.8, 1.15)
	attack_hitbox_debug.visible = false
	visual_rig.add_child(attack_hitbox_debug)

func _build_sound_ring() -> void:
	sound_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.94
	torus.outer_radius = 1.0
	torus.rings = 36
	torus.ring_segments = 8
	sound_ring.mesh = torus
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.45, 0.85, 1.0, 0.35)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sound_ring.material_override = mat
	sound_ring.position = Vector3(0, 0.06, 0)
	sound_ring.scale = Vector3(noise_radius, 0.2, noise_radius)
	add_child(sound_ring)

func _build_areas() -> void:
	attack_area = Area3D.new()
	var a_shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.8, 1.1, 1.6)
	a_shape.shape = box
	attack_area.add_child(a_shape)
	attack_area.position = Vector3(0, 0.8, 1.15)
	visual_rig.add_child(attack_area)
	_refresh_attack_profile()

	interact_area = Area3D.new()
	var i_shape := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 2.4
	i_shape.shape = sph
	interact_area.add_child(i_shape)
	add_child(interact_area)
	interact_area.body_entered.connect(_on_interact_entered)
	interact_area.body_exited.connect(_on_interact_exited)
	interact_area.area_entered.connect(_on_interact_entered)
	interact_area.area_exited.connect(_on_interact_exited)

## Alcance do golpe por personagem: o machado chega mais longe que as garras
## do esquilo. A caixa do ataque acompanha o alcance mantendo a mesma espessura.
func _refresh_attack_profile() -> void:
	_attack_range = 1.15
	if player_visual != null and player_visual.has_method("attack_range"):
		_attack_range = player_visual.attack_range()
	if attack_area == null or attack_area.get_child_count() == 0:
		return
	var shape := attack_area.get_child(0) as CollisionShape3D
	if shape == null or shape.shape == null:
		return
	var box := shape.shape as BoxShape3D
	if box == null:
		return
	var stretch := _attack_range / 1.15
	box.size = Vector3(1.8, 1.1, 1.6 * stretch)
	attack_area.position = Vector3(0.0, 0.8, 1.15 * stretch)


func _rebuild_companion() -> void:
	_companion_token += 1
	if companion_rig and is_instance_valid(companion_rig):
		if companion_rig.is_inside_tree():
			companion_rig.queue_free()
		companion_rig = null
	if GameState.active_herbbeasts.size() > 0:
		var rig := MeshBuilder.build_herbbeast_rig(GameState.active_herbbeasts[0])
		companion_rig = rig
		call_deferred("_attach_companion", rig, _companion_token)
		companion_pos = global_position + Vector3(-1.6, 0, 1.4)

func _attach_companion(rig: Node3D, token: int) -> void:
	# Só o rig da chamada mais recente é anexado; os anteriores são descartados.
	if not is_instance_valid(rig):
		return
	if token != _companion_token or rig != companion_rig:
		rig.queue_free()
		return
	var parent := get_parent()
	if parent and is_instance_valid(parent) and rig.get_parent() == null:
		parent.add_child(rig)

func _on_debug_toggled(vis: bool) -> void:
	if body_hitbox_debug:
		body_hitbox_debug.visible = vis
	if not vis and attack_hitbox_debug:
		attack_hitbox_debug.visible = false

func _physics_process(delta: float) -> void:
	# A cena pode ser trocada (batalha) no meio do frame por um ataque/interação.
	if not is_inside_tree():
		return
	if hitstop_timer > 0.0:
		hitstop_timer -= delta
		return

	# Morte: fica no clipe Death01 sem controlar o personagem e depois renasce.
	if death_timer > 0.0:
		death_timer = maxf(0.0, death_timer - delta)
		velocity = Vector3.ZERO
		if death_timer <= 0.0:
			_respawn()
		stats_changed.emit(GameState.player_hp, GameState.player_max_hp, GameState.player_stamina, GameState.player_max_stamina, noise_radius, is_stealth)
		return

	interact_timer = maxf(0.0, interact_timer - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	camera_shake = maxf(0.0, camera_shake - delta * 3.5)

	# Combo: a janela só fica aberta depois de um golpe; fora dela o próximo
	# ataque volta ao primeiro passo.
	_combo_window = maxf(0.0, _combo_window - delta)
	if _combo_window <= 0.0 and not is_attacking:
		_combo_step = 0
		_queued_attack = false

	# Mirar com o arco (botão direito). A mira bloqueia o golpe corpo a corpo e
	# deixa o ArcheryController disparar flechas; ver scripts/ArcheryController.gd.
	# Só a arqueira tem arco: machado e tekko batem direto, sem retícula.
	var can_aim: bool = player_visual != null \
		and player_visual.has_method("has_bow") and player_visual.has_bow()
	aiming = can_aim and not is_attacking and death_timer <= 0.0 \
		and interact_timer <= 0.0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)

	var input_dir := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	)
	if input_dir.length() > 1.0:
		input_dir = input_dir.normalized()

	is_stealth = Input.is_action_pressed("stealth")
	var wants_sprint := Input.is_action_pressed("sprint") and not is_stealth and input_dir.length() > 0.1 and GameState.player_stamina > 5.0

	var move_speed := walk_speed
	var target_noise := 1.2
	if is_stealth:
		move_speed = stealth_speed
		target_noise = 0.85 if input_dir.length() > 0.1 else 0.65
		_target_rig_scale = Vector3(1.12, 0.72, 1.12)
	elif wants_sprint:
		move_speed = sprint_speed
		target_noise = 9.5
		GameState.player_stamina = maxf(0.0, GameState.player_stamina - 22.0 * delta)
		_target_rig_scale = Vector3(0.92, 1.08, 0.92)
	elif input_dir.length() > 0.1:
		target_noise = 4.6
		_target_rig_scale = Vector3.ONE
	else:
		_target_rig_scale = Vector3.ONE

	# Mirando, o heroi anda devagar para a flecha nao sair em corrida.
	if aiming and input_dir.length() > 0.1:
		move_speed = minf(move_speed, walk_speed * 0.55)

	if not wants_sprint:
		GameState.player_stamina = minf(GameState.player_max_stamina, GameState.player_stamina + 16.0 * delta)

	if is_attacking:
		target_noise = maxf(target_noise, 10.5)

	noise_radius = lerpf(noise_radius, target_noise, delta * 9.0)
	sound_ring.scale = Vector3(noise_radius, 0.15, noise_radius)

	var dir3 := Vector3(input_dir.x, 0, input_dir.y)
	velocity.x = dir3.x * move_speed
	velocity.z = dir3.z * move_speed
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()

	if dir3.length() > 0.1:
		var target_yaw := atan2(dir3.x, dir3.z)
		visual_rig.rotation.y = lerp_angle(visual_rig.rotation.y, target_yaw, delta * 14.0)
		_walk_bob_time += delta * (14.0 if wants_sprint else 9.0)
		visual_rig.position.y = absf(sin(_walk_bob_time)) * (0.12 if not is_stealth else 0.04)
	else:
		visual_rig.position.y = lerpf(visual_rig.position.y, 0.0, delta * 10.0)

	visual_rig.scale = visual_rig.scale.lerp(_target_rig_scale, delta * 14.0)
	_update_locomotion(input_dir.length() > 0.1, wants_sprint, move_speed)

	if Input.is_action_just_pressed("attack") and not aiming:
		if is_attacking:
			# Guarda o próximo golpe: ao terminar o clipe atual ele emenda,
			# desde que ainda haja passo no combo e stamina.
			_queued_attack = true
		elif attack_cooldown <= 0.0:
			_perform_attack()
			if not is_inside_tree():
				return

	if Input.is_action_just_pressed("interact"):
		_trigger_interact()
		if not is_inside_tree():
			return

	if Input.is_action_just_pressed("toggle_debug_hitbox"):
		GameState.toggle_debug_hitboxes()

	# Smooth companion follow
	if companion_rig and is_instance_valid(companion_rig) and companion_rig.is_inside_tree():
		var follow_target := global_position - visual_rig.global_transform.basis.z * 1.6 + visual_rig.global_transform.basis.x * 1.2
		companion_pos = companion_pos.lerp(follow_target, delta * 4.5)
		companion_rig.global_position = companion_pos
		var look_dir := follow_target - companion_pos
		if look_dir.length() > 0.05:
			companion_rig.rotation.y = lerp_angle(companion_rig.rotation.y, atan2(look_dir.x, look_dir.z), delta * 8.0)

	GameState.player_return_pos = global_position
	stats_changed.emit(GameState.player_hp, GameState.player_max_hp, GameState.player_stamina, GameState.player_max_stamina, noise_radius, is_stealth)

func _update_locomotion(moving: bool, sprinting: bool, move_speed: float) -> void:
	if player_visual == null or is_attacking or interact_timer > 0.0:
		return
	player_visual.play_move(sprinting, is_stealth, moving, move_speed)


## Reaplica a aparência escolhida na criação de personagem. O ponto da arma
## é recriado junto com o modelo, então atualizamos a referência e o perfil de
## ataque (alcance, dano e combo mudam com o herói).
func apply_appearance(gender: String, height: float = 1.0, build: float = 1.0,
		hair_color: Color = Color.WHITE, character: String = "") -> void:
	if player_visual == null:
		return
	if player_visual.setup(gender, height, build, hair_color, character):
		hand_pivot = player_visual.weapon_pivot()
		_refresh_attack_profile()
		_combo_step = 0
		_combo_window = 0.0
		_queued_attack = false


## Um passo do combo. O passo, o dano, o custo de stamina e a velocidade saem
## do catálogo do herói; a arqueira tem um passo só e cai sempre no índice 0.
func _perform_attack() -> void:
	if player_visual == null:
		return
	var count: int = player_visual.attack_step_count()
	var step := 0
	if count > 1 and _combo_window > 0.0 and _combo_step + 1 < count:
		step = _combo_step + 1
	var cost: float = player_visual.attack_stamina(step)
	if GameState.player_stamina < cost:
		_combo_step = 0
		_combo_window = 0.0
		_queued_attack = false
		return
	_combo_step = step
	_combo_window = 0.0
	_queued_attack = false
	GameState.player_stamina -= cost
	_attack_damage = player_visual.attack_damage(step)
	var speed: float = player_visual.attack_speed(step)
	is_attacking = true
	player_visual.play_attack_step(step, speed)
	var attack_time: float = player_visual.attack_step_duration(step, speed)
	attack_cooldown = maxf(ATTACK_MIN_COOLDOWN, attack_time * 0.7)
	visual_rig.scale = Vector3(1.25, 0.82, 1.32) # Squash & stretch lunge
	if GameState.debug_hitboxes_visible:
		attack_hitbox_debug.visible = true

	if hand_pivot:
		var tw := create_tween()
		var swing := 85.0 if step < 2 else 120.0
		hand_pivot.rotation_degrees.y = -75.0
		tw.tween_property(hand_pivot, "rotation_degrees:y", swing, 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		tw.tween_property(hand_pivot, "rotation_degrees:y", 0.0, 0.18)

	var attack_origin := global_position
	var tree := get_tree()
	var hit_anything := false
	for body in attack_area.get_overlapping_bodies():
		if body.has_method("take_hit"):
			body.take_hit(_attack_damage, attack_origin, is_stealth)
			hit_anything = true
			if not is_inside_tree():
				return
	for area in attack_area.get_overlapping_areas():
		if area.has_method("take_hit"):
			area.take_hit(_attack_damage, attack_origin, is_stealth)
			hit_anything = true
			if not is_inside_tree():
				return

	if hit_anything:
		hitstop_timer = 0.045
		camera_shake = 0.25

	if not is_inside_tree() or tree == null:
		return
	await tree.create_timer(attack_time).timeout
	if not is_inside_tree():
		return
	is_attacking = false
	if attack_hitbox_debug:
		attack_hitbox_debug.visible = false
	# Janela para emendar o próximo golpe; no último passo ela não abre.
	_combo_window = COMBO_WINDOW if step + 1 < count else 0.0
	if _queued_attack and _combo_window > 0.0:
		_perform_attack()

func take_damage(amount: float) -> void:
	if death_timer > 0.0:
		return
	GameState.player_hp = maxf(0.0, GameState.player_hp - amount)
	if player_visual:
		player_visual.play_hit()
	visual_rig.scale = Vector3(1.35, 0.65, 1.35)
	camera_shake = 0.35
	if GameState.player_hp <= 0.0:
		_die()


func _die() -> void:
	is_attacking = false
	interact_timer = 0.0
	velocity = Vector3.ZERO
	death_timer = player_visual.death_duration() if player_visual else 2.2
	if player_visual:
		player_visual.play_death()


func _respawn() -> void:
	GameState.player_hp = GameState.player_max_hp
	GameState.player_stamina = GameState.player_max_stamina
	global_position = Vector3(0, 0.5, 4)
	visual_rig.scale = Vector3.ONE
	if player_visual:
		player_visual.play_idle()

func _on_interact_entered(node: Node) -> void:
	if node.has_method("interact") and not _nearby_interactables.has(node):
		_nearby_interactables.append(node)
		_refresh_prompt()

func _on_interact_exited(node: Node) -> void:
	_nearby_interactables.erase(node)
	_refresh_prompt()

func _refresh_prompt() -> void:
	# Coletáveis chamam queue_free() em interact(); descarta entradas já liberadas
	# antes de ler o prompt para não acessar instância morta.
	for i in range(_nearby_interactables.size() - 1, -1, -1):
		if not is_instance_valid(_nearby_interactables[i]):
			_nearby_interactables.remove_at(i)
	if _nearby_interactables.is_empty():
		interact_prompt_changed.emit("")
	else:
		var target := _nearby_interactables[0]
		if target.has_method("get_prompt"):
			interact_prompt_changed.emit(target.get_prompt())
		else:
			interact_prompt_changed.emit("[E] Interagir")

func _trigger_interact() -> void:
	if _nearby_interactables.is_empty():
		return
	var target := _nearby_interactables[0]
	if is_instance_valid(target) and target.has_method("interact"):
		target.interact(self)
		if player_visual:
			player_visual.play_interact()
		interact_timer = 0.6
		_refresh_prompt()
