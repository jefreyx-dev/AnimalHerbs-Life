extends CharacterBody3D
class_name GiantMob

## Colossal mob (> 2.5x player size).
## Hears footsteps and chases; on contact triggers Turn-Based Battle!
## Stealth behind its back deals 1/5 to 3/5 random max HP damage + Surprise Turn!

@export var mob_id: String = "colosso_tigre"
@export var mob_name: String = "Colosso Tigre-Raiz Zumbi"
@export var max_hp: float = 280.0

var is_aggro: bool = false
var _battle_triggered: bool = false
var visual_rig: Node3D
var debug_hitbox: MeshInstance3D
var aggro_marker: MeshInstance3D

func _ready() -> void:
	_build_rig()
	GameState.debug_hitbox_toggled.connect(func(v: bool): debug_hitbox.visible = v)
	debug_hitbox.visible = GameState.debug_hitboxes_visible

func _build_rig() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 1.35
	cap.height = 4.2
	col.shape = cap
	col.position = Vector3(0, 2.1, 0)
	add_child(col)

	visual_rig = Node3D.new()
	add_child(visual_rig)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 0.16, 0.14)
	mat.roughness = 0.55

	var mat_horn := StandardMaterial3D.new()
	mat_horn.albedo_color = Color(0.85, 0.78, 0.62)

	var body := MeshInstance3D.new()
	var bmesh := BoxMesh.new()
	bmesh.size = Vector3(2.2, 2.6, 2.8)
	body.mesh = bmesh
	body.material_override = mat
	body.position = Vector3(0, 1.8, 0)
	visual_rig.add_child(body)

	var head := MeshInstance3D.new()
	var hmesh := BoxMesh.new()
	hmesh.size = Vector3(1.3, 1.2, 1.4)
	head.mesh = hmesh
	head.material_override = mat_horn
	head.position = Vector3(0, 3.2, 0.9)
	visual_rig.add_child(head)

	aggro_marker = MeshInstance3D.new()
	var amesh := SphereMesh.new()
	amesh.radius = 0.35
	aggro_marker.mesh = amesh
	var amat := StandardMaterial3D.new()
	amat.albedo_color = Color(1.0, 0.18, 0.12)
	amat.emission_enabled = true
	amat.emission = Color(1.0, 0.18, 0.12)
	aggro_marker.material_override = amat
	aggro_marker.position = Vector3(0, 4.4, 0)
	aggro_marker.visible = false
	add_child(aggro_marker)

	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color(0.95, 0.15, 0.45, 0.25)
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	debug_hitbox = MeshInstance3D.new()
	var dmesh := CylinderMesh.new()
	dmesh.top_radius = 1.6
	dmesh.bottom_radius = 1.6
	dmesh.height = 4.3
	debug_hitbox.mesh = dmesh
	debug_hitbox.material_override = dmat
	debug_hitbox.position = Vector3(0, 2.15, 0)
	add_child(debug_hitbox)

func _physics_process(delta: float) -> void:
	if _battle_triggered or not is_inside_tree():
		return
	var player := get_tree().get_first_node_in_group("player") as PlayerController
	if not player:
		return

	var dist := global_position.distance_to(player.global_position)
	if not is_aggro and dist <= player.noise_radius + 3.0:
		is_aggro = true
		aggro_marker.visible = true

	if is_aggro:
		var dir := (player.global_position - global_position)
		dir.y = 0
		if dir.length() > 2.35:
			dir = dir.normalized()
			velocity.x = dir.x * 3.8
			velocity.z = dir.z * 3.8
			visual_rig.rotation.y = lerp_angle(visual_rig.rotation.y, atan2(dir.x, dir.z), delta * 6.0)
		else:
			_start_turn_battle(false, 0.0)
			return
	else:
		velocity.x = 0
		velocity.z = 0

	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()

func take_hit(_damage: float, from_pos: Vector3, is_stealth: bool) -> void:
	if _battle_triggered:
		return
	# Check if player attacked from behind in stealth!
	var forward := visual_rig.global_transform.basis.z.normalized()
	var to_player := (from_pos - global_position).normalized()
	var behind := forward.dot(to_player) < -0.15
	if is_stealth and behind and not is_aggro:
		var surprise_ratio := randf_range(0.2, 0.6) # 1/5 to 3/5 of max HP
		_start_turn_battle(true, surprise_ratio)
	else:
		_start_turn_battle(false, 0.0)

func _start_turn_battle(surprise: bool, surprise_dmg_ratio: float) -> void:
	_battle_triggered = true
	GameState.battle_context = {
		"active": true,
		"enemies": [
			{"name": mob_name, "max_hp": max_hp, "hp": max_hp * (1.0 - surprise_dmg_ratio), "atk": 22.0, "dna_drop": "dna_coral", "dna_name": "DNA de Cobra Coral"}
		],
		"surprise_turn": surprise,
		"surprise_damage_ratio": surprise_dmg_ratio,
		"source_mob_id": mob_id
	}
	get_tree().change_scene_to_file("res://scenes/TurnBattle.tscn")
