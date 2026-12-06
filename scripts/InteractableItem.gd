extends Area3D
class_name InteractableItem

## Ground pickup or interactive cave object (Seeds, Seiva da Raiz, Adubo/Cocô, Cristal de Ressonância, Cama de Cultivo).

@export var item_id: String = "sap_sacred"
@export var item_name: String = "Seiva da Raiz da Árvore Sagrada"
@export var item_type: String = "sap"
@export var amount: int = 1
@export var is_cultivation_bed: bool = false

var mesh_node: MeshInstance3D
var _bob_phase: float = 0.0

func _ready() -> void:
	_bob_phase = randf() * TAU
	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 1.6 if is_cultivation_bed else 0.9
	col.shape = sph
	add_child(col)

	mesh_node = MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	if is_cultivation_bed:
		var box := BoxMesh.new()
		box.size = Vector3(2.8, 0.35, 1.8)
		mesh_node.mesh = box
		mat.albedo_color = Color(0.28, 0.19, 0.12)
		mesh_node.position = Vector3(0, 0.18, 0)
	else:
		var smesh := SphereMesh.new()
		smesh.radius = 0.28
		mesh_node.mesh = smesh
		mat.albedo_color = _color_for_type(item_type)
		mat.emission_enabled = true
		mat.emission = mat.albedo_color * 0.65
		mesh_node.position = Vector3(0, 0.4, 0)
	mesh_node.material_override = mat
	add_child(mesh_node)

func _process(delta: float) -> void:
	if not is_cultivation_bed and mesh_node:
		_bob_phase += delta * 2.5
		mesh_node.position.y = 0.4 + sin(_bob_phase) * 0.1
		mesh_node.rotation.y += delta * 1.4

func get_prompt() -> String:
	if is_cultivation_bed:
		return "[E] Abrir Cama de Cultivo / Fusão"
	return "[E] Coletar %s" % item_name

func interact(_player: Node) -> void:
	if is_cultivation_bed:
		var hud := get_tree().get_first_node_in_group("hud")
		if hud and hud.has_method("open_inventory_panel"):
			hud.open_inventory_panel(true)
		return
	if item_type == "dung":
		# Beast dung cures into up to 6 fertilizer!
		var count := randi_range(3, 6)
		GameState.add_item("fertilizer", "Adubo Curtido", "fertilizer", count)
	else:
		GameState.add_item(item_id, item_name, item_type, amount)
	queue_free()

func _color_for_type(t: String) -> Color:
	match t:
		"sap": return Color(0.22, 0.85, 0.72)
		"seed": return Color(0.55, 0.82, 0.25)
		"dung": return Color(0.45, 0.32, 0.16)
		"crystal": return Color(0.70, 0.42, 0.98)
		"dna": return Color(0.95, 0.45, 0.25)
		_: return Color(0.9, 0.9, 0.9)
