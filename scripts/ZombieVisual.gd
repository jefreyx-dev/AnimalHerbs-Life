class_name ZombieVisual
extends Node3D

## Visual procedural dos animais zumbis da primeira leva.
##
## O GLB já traz corpo, cabeça, mandíbula, cauda e pernas como nós separados.
## Este nó troca os materiais pelo player_toon e anima os pivôs, sem rig/UAL.
## A frente do modelo é +Z e a origem fica no chão, igual ao PlayerVisual.

const TOON_SHADER := preload("res://assets/shaders/player_toon.gdshader")

const MODELS := {
	"zombie_hound": "res://assets/enemies/zombie/hound/zombie_hound.glb",
	"moss_wolf": "res://assets/enemies/zombie/moss_wolf/moss_wolf.glb",
	"zombie_rabbit": "res://assets/enemies/zombie/rabbit/zombie_rabbit.glb",
	"zombie_spider": "res://assets/enemies/zombie/spider/zombie_spider.glb",
}

const OUTLINE_WIDTH := {
	"zombie_hound": 0.010,
	"moss_wolf": 0.012,
	"zombie_rabbit": 0.008,
	"zombie_spider": 0.007,
}

const QUADRUPED_LEGS := {
	"leg_fl": 0.0,
	"leg_br": 0.0,
	"leg_fr": PI,
	"leg_bl": PI,
}

const SPIDER_PHASE := [0.0, PI, 0.0, PI, 0.0, PI, 0.0, PI]

const ATTACK_DURATION := 0.35
const HIT_DURATION := 0.22

static var _material_cache: Dictionary = {}

var _enemy_id := ""
var _model: Node3D
var _parts: Dictionary = {}
var _base_pos: Dictionary = {}
var _base_rot: Dictionary = {}
var _speed := 0.0
var _target_speed := 0.0
var _phase := 0.0
var _attack_time := 0.0
var _hit_time := 0.0
var _spider := false
var _ready_visual := false


## Instancia o GLB do inimigo e prepara os pivôs. Retorna false se o asset
## não estiver disponível, para o SmallMob manter o rig primitivo de fallback.
func setup(enemy_id: String) -> bool:
	if not MODELS.has(enemy_id):
		push_warning("ZombieVisual: inimigo desconhecido: %s" % enemy_id)
		return false
	var scene := load(MODELS[enemy_id]) as PackedScene
	if scene == null:
		push_warning("ZombieVisual: GLB não encontrado: %s" % MODELS[enemy_id])
		return false
	var instance := scene.instantiate() as Node3D
	if instance == null:
		push_warning("ZombieVisual: falha ao instanciar %s" % MODELS[enemy_id])
		return false

	_enemy_id = enemy_id
	_spider = enemy_id == "zombie_spider"
	_model = instance
	_model.name = "Model"
	add_child(_model)

	_apply_materials(_model)
	_cache_parts()
	_ready_visual = _parts.has("body") or _parts.has("cephalothorax")
	return _ready_visual


func set_speed(value: float) -> void:
	_target_speed = maxf(0.0, value)


func play_attack() -> void:
	_attack_time = ATTACK_DURATION


func play_hit() -> void:
	_hit_time = HIT_DURATION


func _process(delta: float) -> void:
	if not _ready_visual:
		return

	_speed = lerpf(_speed, _target_speed, minf(1.0, delta * 8.0))
	var movement := clampf(_speed / 4.0, 0.0, 1.0)
	_phase += delta * (1.4 + _speed * 2.2)
	_attack_time = maxf(0.0, _attack_time - delta)
	_hit_time = maxf(0.0, _hit_time - delta)

	if _spider:
		_animate_spider(movement)
	else:
		_animate_quadruped(movement)


# --- Animação procedural ------------------------------------------------

func _animate_quadruped(movement: float) -> void:
	var bob := sin(_phase * 2.0) * 0.020 * movement \
		+ sin(_phase * 0.7) * 0.005
	_apply_pos("body", Vector3(0.0, bob, 0.0))

	var stride := 0.05 + 0.55 * movement
	for leg in QUADRUPED_LEGS:
		var offset: float = float(QUADRUPED_LEGS[leg])
		_apply_rot(leg, Vector3(sin(_phase + offset) * stride, 0.0, 0.0))

	var head_offset := Vector3(sin(_phase * 2.0 + 0.5) * 0.05 * movement, 0.0, 0.0)
	head_offset.z += sin(_hit_time * 70.0) * 0.10 * (_hit_time / HIT_DURATION)
	_apply_rot("head", head_offset)

	_apply_rot("tail", Vector3(0.0, sin(_phase * 0.8) * 0.22, 0.0))
	_apply_rot("ear_l", Vector3(0.0, 0.0, sin(_phase * 0.9) * 0.08))
	_apply_rot("ear_r", Vector3(0.0, 0.0, -sin(_phase * 0.9 + 0.4) * 0.08))

	var bite := _attack_curve()
	_apply_rot("jaw", Vector3(-0.50 * bite, 0.0, 0.0))


func _animate_spider(movement: float) -> void:
	var bob := sin(_phase * 2.0) * 0.015 * movement
	_apply_pos("cephalothorax", Vector3(0.0, bob, 0.0))
	_apply_pos("abdomen", Vector3(0.0, -bob * 0.4, 0.0))

	var stride := 0.04 + 0.32 * movement
	for i in 8:
		var leg := "leg_%d" % (i + 1)
		var side := -1.0 if i < 4 else 1.0
		var phase: float = _phase + float(SPIDER_PHASE[i])
		var swing := sin(phase) * stride
		# Pernas laterais: Z levanta o lado esquerdo/direito sem abrir a base.
		var lift := maxf(0.0, sin(phase)) * 0.10 * movement * side
		_apply_rot(leg, Vector3(0.0, swing, lift))

	var bite := _attack_curve()
	_apply_rot("fang_l", Vector3(0.0, 0.0, -0.30 * bite))
	_apply_rot("fang_r", Vector3(0.0, 0.0, 0.30 * bite))


func _attack_curve() -> float:
	if _attack_time <= 0.0:
		return 0.0
	var t := 1.0 - _attack_time / ATTACK_DURATION
	return sin(t * PI)


# --- Cache e material ---------------------------------------------------

func _cache_parts() -> void:
	for part in [
		"body", "head", "jaw", "tail", "ear_l", "ear_r",
		"cephalothorax", "abdomen", "fang_l", "fang_r",
		"leg_fl", "leg_fr", "leg_bl", "leg_br",
		"leg_1", "leg_2", "leg_3", "leg_4",
		"leg_5", "leg_6", "leg_7", "leg_8",
	]:
		var node := _model.find_child(part, true, false) as Node3D
		if node != null:
			_parts[part] = node
			_base_pos[part] = node.position
			_base_rot[part] = node.rotation


func _apply_pos(part: String, offset: Vector3) -> void:
	if not _parts.has(part):
		return
	var node: Node3D = _parts[part]
	node.position = (_base_pos[part] as Vector3) + offset


func _apply_rot(part: String, offset: Vector3) -> void:
	if not _parts.has(part):
		return
	var node: Node3D = _parts[part]
	node.rotation = (_base_rot[part] as Vector3) + offset


func _apply_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh != null:
			for surface in mesh.mesh.get_surface_count():
				var base := mesh.get_active_material(surface) as BaseMaterial3D
				if base == null:
					continue
				var mat_key := str(base.resource_name)
				if mat_key.is_empty():
					mat_key = "uid_%d" % base.get_instance_id()
				var key := "%s/%s" % [_enemy_id, mat_key]
				if not _material_cache.has(key):
					_material_cache[key] = _make_material(base)
				mesh.set_surface_override_material(surface, _material_cache[key])
	for child in node.get_children():
		_apply_materials(child)


func _make_material(base: BaseMaterial3D) -> Material:
	var name_lower := str(base.resource_name).to_lower()
	if name_lower.contains("eye"):
		# Olhos ficam fora do toon para manter o brilho emissivo do GLB.
		var eye := base.duplicate() as BaseMaterial3D
		eye.emission_enabled = true
		eye.emission = base.albedo_color
		eye.emission_energy_multiplier = 2.2
		return eye

	var material := ShaderMaterial.new()
	material.shader = TOON_SHADER
	material.set_shader_parameter("albedo_tex", base.albedo_texture)
	material.set_shader_parameter("use_texture", base.albedo_texture != null)
	material.set_shader_parameter("flat_color", base.albedo_color)
	material.set_shader_parameter("tint", base.albedo_color)
	# Mobs pequenos ficam legíveis mesmo na sombra da copa/ruínas.
	material.set_shader_parameter("camera_fill", 0.22)
	material.set_shader_parameter("shadow_floor", 0.40)
	material.set_shader_parameter("shadow_fill", 0.40)
	material.next_pass = _make_outline()
	return material


func _make_outline() -> StandardMaterial3D:
	var outline := StandardMaterial3D.new()
	outline.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	outline.albedo_color = Color(0.06, 0.02, 0.03)
	outline.cull_mode = BaseMaterial3D.CULL_FRONT
	outline.grow = true
	outline.grow_amount = float(OUTLINE_WIDTH.get(_enemy_id, 0.010))
	return outline
