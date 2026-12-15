extends CharacterBody3D
class_name GiantMob

## Colossal mob (> 2.5x player size).
## Hears footsteps and chases; on contact triggers Turn-Based Battle!
## Stealth behind its back deals 1/5 to 3/5 random max HP damage + Surprise Turn!
##
## O id de cada chefe usa um GLB rigado no Blender. Os ids sem GLB continuam
## no colosso primitivo de caixas.

const RIGGED_VISUALS := {
	"javali_anciao": preload("res://scripts/JavaliVisual.gd"),
	"avestruz": preload("res://scripts/AvestruzVisual.gd"),
	"cervo": preload("res://scripts/CervoVisual.gd"),
	"elefante": preload("res://scripts/ElefanteVisual.gd"),
	"iena": preload("res://scripts/IenaVisual.gd"),
	"minhocucu": preload("res://scripts/MinhocucuVisual.gd"),
}

const GIANT_SPECS := {
	"colosso_tigre": {"radius": 1.35, "height": 4.2, "marker": 4.4, "speed": 3.8, "contact": 2.35},
	"javali_anciao": {"radius": 0.85, "height": 2.1, "marker": 2.8, "speed": 4.2, "contact": 2.0},
	"avestruz": {"radius": 0.70, "height": 2.4, "marker": 3.0, "speed": 5.0, "contact": 1.9},
	"cervo": {"radius": 0.85, "height": 2.5, "marker": 3.2, "speed": 4.5, "contact": 2.1},
	"elefante": {"radius": 1.10, "height": 2.9, "marker": 3.8, "speed": 3.4, "contact": 2.4},
	"iena": {"radius": 0.85, "height": 2.1, "marker": 2.8, "speed": 4.8, "contact": 2.0},
	"minhocucu": {"radius": 1.00, "height": 2.2, "marker": 3.2, "speed": 2.2, "contact": 2.2},
}

@export var mob_id: String = "colosso_tigre"
@export var mob_name: String = "Colosso Tigre-Raiz Zumbi"
@export var max_hp: float = 280.0
@export var atk: float = 22.0
@export var dna_drop: String = "dna_coral"
@export var dna_name: String = "DNA de Cobra Coral"

var is_aggro: bool = false
var _battle_triggered: bool = false
var visual_rig: Node3D
var rigged_visual: RiggedAnimalVisual
var debug_hitbox: MeshInstance3D
var aggro_marker: MeshInstance3D

func _ready() -> void:
	_build_rig()
	GameState.debug_hitbox_toggled.connect(func(v: bool): debug_hitbox.visible = v)
	debug_hitbox.visible = GameState.debug_hitboxes_visible

func _build_rig() -> void:
	var spec := _spec()
	var height := float(spec["height"])
	var radius := float(spec["radius"])

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = radius
	cap.height = height
	col.shape = cap
	col.position = Vector3(0, height * 0.5, 0)
	add_child(col)

	visual_rig = Node3D.new()
	add_child(visual_rig)

	if RIGGED_VISUALS.has(mob_id):
		var visual_script: GDScript = RIGGED_VISUALS[mob_id]
		rigged_visual = visual_script.new() as RiggedAnimalVisual
		visual_rig.add_child(rigged_visual)
		if not rigged_visual.setup():
			visual_rig.remove_child(rigged_visual)
			rigged_visual.free()
			rigged_visual = null
	if rigged_visual == null:
		_build_blockout_visual()

	aggro_marker = MeshInstance3D.new()
	var amesh := SphereMesh.new()
	amesh.radius = 0.35
	aggro_marker.mesh = amesh
	var amat := StandardMaterial3D.new()
	amat.albedo_color = Color(1.0, 0.18, 0.12)
	amat.emission_enabled = true
	amat.emission = Color(1.0, 0.18, 0.12)
	aggro_marker.material_override = amat
	aggro_marker.position = Vector3(0, float(spec["marker"]), 0)
	aggro_marker.visible = false
	add_child(aggro_marker)

	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color(0.95, 0.15, 0.45, 0.25)
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	debug_hitbox = MeshInstance3D.new()
	var dmesh := CylinderMesh.new()
	dmesh.top_radius = radius + 0.25
	dmesh.bottom_radius = radius + 0.25
	dmesh.height = height + 0.1
	debug_hitbox.mesh = dmesh
	debug_hitbox.material_override = dmat
	debug_hitbox.position = Vector3(0, height * 0.5, 0)
	add_child(debug_hitbox)

func _build_blockout_visual() -> void:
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

func _spec() -> Dictionary:
	return GIANT_SPECS.get(mob_id, GIANT_SPECS["colosso_tigre"])

func _physics_process(delta: float) -> void:
	if _battle_triggered or not is_inside_tree():
		return
	var player := get_tree().get_first_node_in_group("player") as PlayerController
	if not player:
		return

	var spec := _spec()
	var contact := float(spec["contact"])
	var dist := global_position.distance_to(player.global_position)
	if not is_aggro and dist <= player.noise_radius + 3.0:
		is_aggro = true
		aggro_marker.visible = true

	if is_aggro:
		var dir := (player.global_position - global_position)
		dir.y = 0
		if dir.length() > contact:
			dir = dir.normalized()
			var speed := float(spec["speed"])
			velocity.x = dir.x * speed
			velocity.z = dir.z * speed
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

	if rigged_visual != null:
		rigged_visual.set_speed(Vector2(velocity.x, velocity.z).length())

func take_hit(_damage: float, from_pos: Vector3, is_stealth: bool) -> void:
	if _battle_triggered:
		return
	if rigged_visual != null:
		rigged_visual.play_hit()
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
	if rigged_visual != null:
		# Deixa o ataque aparecer antes da troca de cena.
		rigged_visual.play_attack()
		await get_tree().create_timer(0.85).timeout
	GameState.battle_context = {
		"active": true,
		"enemies": [
			{"name": mob_name, "max_hp": max_hp, "hp": max_hp * (1.0 - surprise_dmg_ratio), "atk": atk, "dna_drop": dna_drop, "dna_name": dna_name}
		],
		"surprise_turn": surprise,
		"surprise_damage_ratio": surprise_dmg_ratio,
		"source_mob_id": mob_id
	}
	get_tree().change_scene_to_file("res://scenes/TurnBattle.tscn")
