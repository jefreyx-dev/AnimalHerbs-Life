extends CharacterBody3D
class_name SmallMob

## Hack'n Slash enemy (<= 2.5x player size).
## Listens to player's noise_radius, enters Dangerous/Aggro state, chases & attacks.
## If player leaves its spawn leash area, forgets player and returns to post.

@export var mob_name: String = "Lobo-Fungo Zumbi"
@export var max_hp: float = 80.0
@export var leash_radius: float = 15.0
@export var attack_damage: float = 12.0

var hp: float
var spawn_pos: Vector3
var is_aggro: bool = false
var attack_cd: float = 0.0
var visual_rig: Node3D
var debug_hitbox: MeshInstance3D
var aggro_marker: MeshInstance3D

func _ready() -> void:
	hp = max_hp
	spawn_pos = global_position
	_build_rig()
	GameState.debug_hitbox_toggled.connect(func(v: bool): debug_hitbox.visible = v)
	debug_hitbox.visible = GameState.debug_hitboxes_visible

func _build_rig() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.55
	cap.height = 1.6
	col.shape = cap
	col.position = Vector3(0, 0.8, 0)
	add_child(col)

	visual_rig = Node3D.new()
	add_child(visual_rig)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.68, 0.24, 0.28)
	mat.roughness = 0.6

	var body := MeshInstance3D.new()
	var bmesh := BoxMesh.new()
	bmesh.size = Vector3(0.9, 0.85, 1.35)
	body.mesh = bmesh
	body.material_override = mat
	body.position = Vector3(0, 0.65, 0)
	visual_rig.add_child(body)

	var head := MeshInstance3D.new()
	var hmesh := PrismMesh.new()
	hmesh.size = Vector3(0.55, 0.55, 0.6)
	head.mesh = hmesh
	head.material_override = mat
	head.position = Vector3(0, 1.15, 0.55)
	visual_rig.add_child(head)

	# Aggro "!" indicator sphere
	aggro_marker = MeshInstance3D.new()
	var amesh := SphereMesh.new()
	amesh.radius = 0.18
	aggro_marker.mesh = amesh
	var amat := StandardMaterial3D.new()
	amat.albedo_color = Color(1.0, 0.2, 0.2)
	amat.emission_enabled = true
	amat.emission = Color(1.0, 0.15, 0.15)
	aggro_marker.material_override = amat
	aggro_marker.position = Vector3(0, 2.0, 0)
	aggro_marker.visible = false
	add_child(aggro_marker)

	# Debug hitbox
	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color(0.95, 0.35, 0.15, 0.28)
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	debug_hitbox = MeshInstance3D.new()
	var dmesh := CylinderMesh.new()
	dmesh.top_radius = 0.7
	dmesh.bottom_radius = 0.7
	dmesh.height = 1.7
	debug_hitbox.mesh = dmesh
	debug_hitbox.material_override = dmat
	debug_hitbox.position = Vector3(0, 0.85, 0)
	add_child(debug_hitbox)

func _physics_process(delta: float) -> void:
	attack_cd = maxf(0.0, attack_cd - delta)
	visual_rig.scale = visual_rig.scale.lerp(Vector3.ONE, delta * 10.0)

	var player := get_tree().get_first_node_in_group("player") as PlayerController
	if not player:
		return

	var dist_to_player := global_position.distance_to(player.global_position)
	var dist_from_spawn := global_position.distance_to(spawn_pos)

	# Hears footsteps within player's noise_radius + mob hearing sensitivity
	if not is_aggro and dist_to_player <= player.noise_radius + 2.2:
		is_aggro = true
		aggro_marker.visible = true

	if is_aggro:
		if dist_from_spawn > leash_radius:
			# Forgets player and returns to post
			is_aggro = false
			aggro_marker.visible = false
		else:
			var dir := (player.global_position - global_position)
			dir.y = 0
			if dir.length() > 1.55:
				dir = dir.normalized()
				velocity.x = dir.x * 4.4
				velocity.z = dir.z * 4.4
				visual_rig.rotation.y = lerp_angle(visual_rig.rotation.y, atan2(dir.x, dir.z), delta * 8.0)
			else:
				velocity.x = 0
				velocity.z = 0
				if attack_cd <= 0.0:
					attack_cd = 1.25
					visual_rig.scale = Vector3(1.25, 0.8, 1.25)
					player.take_damage(attack_damage)
	else:
		var back := spawn_pos - global_position
		back.y = 0
		if back.length() > 0.6:
			back = back.normalized()
			velocity.x = back.x * 2.8
			velocity.z = back.z * 2.8
			visual_rig.rotation.y = lerp_angle(visual_rig.rotation.y, atan2(back.x, back.z), delta * 6.0)
		else:
			velocity.x = 0
			velocity.z = 0

	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()

func take_hit(damage: float, from_pos: Vector3, _is_stealth: bool) -> void:
	hp -= damage
	is_aggro = true
	aggro_marker.visible = true
	visual_rig.scale = Vector3(1.35, 0.68, 1.35)
	var knock := (global_position - from_pos).normalized()
	global_position += Vector3(knock.x, 0, knock.z) * 0.45

	if hp <= 0.0:
		GameState.add_item("dna_tiger", "DNA de Tigre", "dna", 1, {"animal_id": "tiger", "rank": "A"})
		GameState.add_item("fertilizer", "Adubo Curtido", "fertilizer", 2)
		queue_free()
