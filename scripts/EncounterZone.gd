extends Area3D
class_name EncounterZone

## Tall Grass / Polluted Lake zone that randomly triggers a Turn-Based Battle when moving inside.

@export var zone_name: String = "Lago Poluído"
@export var zone_color: Color = Color(0.18, 0.45, 0.22, 0.72)
@export var zone_size: Vector3 = Vector3(7.0, 0.4, 7.0)

var _player_inside: PlayerController = null
var _encounter_timer: float = 0.0

func _ready() -> void:
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = zone_size
	col.shape = box
	add_child(col)

	var mesh := MeshInstance3D.new()
	var bmesh := BoxMesh.new()
	bmesh.size = Vector3(zone_size.x, 0.12, zone_size.z)
	mesh.mesh = bmesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = zone_color
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.25
	mat.emission_enabled = true
	mat.emission = zone_color * 0.35
	mesh.material_override = mat
	add_child(mesh)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_player_inside = body as PlayerController
		_encounter_timer = 1.8

func _on_body_exited(body: Node) -> void:
	if body == _player_inside:
		_player_inside = null

func _process(delta: float) -> void:
	if _player_inside and _player_inside.velocity.length() > 0.5:
		var stealth_mult := 0.35 if _player_inside.is_stealth else 1.0
		_encounter_timer -= delta * stealth_mult
		if _encounter_timer <= 0.0:
			_encounter_timer = 3.5
			if randf() < 0.65:
				_trigger_random_battle()

func _trigger_random_battle() -> void:
	GameState.battle_context = {
		"active": true,
		"enemies": [
			{"name": "Hidra de Lodo (%s)" % zone_name, "max_hp": 210.0, "hp": 210.0, "atk": 18.0, "dna_drop": "dna_coral", "dna_name": "DNA de Cobra Coral"},
			{"name": "Esporo Mutante", "max_hp": 110.0, "hp": 110.0, "atk": 12.0, "dna_drop": "dna_tiger", "dna_name": "DNA de Tigre"}
		],
		"surprise_turn": false,
		"surprise_damage_ratio": 0.0,
		"source_mob_id": ""
	}
	get_tree().change_scene_to_file("res://scenes/TurnBattle.tscn")
