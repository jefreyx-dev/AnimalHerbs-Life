class_name RiggedAnimalVisual
extends Node3D

## Visual genérico para animais rigados no Blender (GLB com Skeleton3D e
## AnimationPlayer). Os clipes esperados são Idle, Walk, Run, Attack, Damage e
## Death. A subclasse define `model_path`, `target_height`, o contorno e as
## velocidades naturais dos clipes; este nó cuida de escala, material toon,
## loop e transições.
##
## A frente do modelo é +Z e a origem fica no chão, igual ao PlayerVisual.

const TOON_SHADER := preload("res://assets/shaders/player_toon.gdshader")

var model_path := ""
var target_height := 1.0
var outline_width := 0.012
var walk_natural := 1.0
var run_natural := 2.0
var run_threshold := 1.5
var max_walk_playback := 2.0
var max_run_playback := 2.2

var _model: Node3D
var _anim: AnimationPlayer
var _speed := 0.0
var _target_speed := 0.0
var _action_left := 0.0
var _current := ""
var _dead := false
var _material_cache: Dictionary = {}

func setup() -> bool:
	if model_path.is_empty():
		push_warning("RiggedAnimalVisual: model_path vazio")
		return false
	var scene := load(model_path) as PackedScene
	if scene == null:
		push_warning("RiggedAnimalVisual: GLB não encontrado: %s" % model_path)
		return false
	var instance := scene.instantiate() as Node3D
	if instance == null:
		push_warning("RiggedAnimalVisual: falha ao instanciar %s" % model_path)
		return false

	_model = instance
	_model.name = "Model"
	add_child(_model)

	var raw_height := _measure_height(_model)
	var scale := target_height / maxf(0.1, raw_height)
	_model.scale = Vector3.ONE * scale

	_apply_materials(_model)

	_anim = _model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim == null:
		push_warning("RiggedAnimalVisual: AnimationPlayer ausente em %s" % model_path)
		return true
	_anim.playback_default_blend_time = 0.18
	_anim.animation_finished.connect(_on_animation_finished)
	for clip in ["Idle", "Walk", "Run"]:
		if _anim.has_animation(clip):
			_anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	_play("Idle")
	return true

func set_speed(value: float) -> void:
	_target_speed = maxf(0.0, value)

func play_attack() -> void:
	_one_shot("Attack")

func play_hit() -> void:
	_one_shot("Damage")

func play_death() -> void:
	_dead = true
	_target_speed = 0.0
	_current = ""
	_play("Death")

func _process(delta: float) -> void:
	if _anim == null or _dead:
		return

	_speed = lerpf(_speed, _target_speed, minf(1.0, delta * 6.0))
	_action_left = maxf(0.0, _action_left - delta)
	if _action_left > 0.0:
		return

	if _speed > run_threshold:
		_play("Run")
		_anim.speed_scale = clampf(_speed / run_natural, 0.8, max_run_playback)
	elif _speed > 0.25:
		_play("Walk")
		_anim.speed_scale = clampf(_speed / walk_natural, 0.7, max_walk_playback)
	else:
		_play("Idle")
		_anim.speed_scale = 1.0

func _play(clip: String) -> void:
	if _anim == null or _current == clip or not _anim.has_animation(clip):
		return
	_current = clip
	_anim.play(clip, 0.18)

func _one_shot(clip: String) -> void:
	if _anim == null or _dead or not _anim.has_animation(clip):
		return
	_play(clip)
	_action_left = _anim.get_animation(clip).length
	_anim.speed_scale = 1.0

func _on_animation_finished(_clip: StringName) -> void:
	_action_left = 0.0
	_current = ""

# --- medição e material ----------------------------------------------------

func _measure_height(root: Node3D) -> float:
	var low := INF
	var high := -INF
	for node in _mesh_instances(root):
		var aabb := node.mesh.get_aabb()
		var xf := _relative_transform(root, node)
		for i in 8:
			var corner := aabb.get_endpoint(i)
			var y := (xf * corner).y
			low = minf(low, y)
			high = maxf(high, y)
	return high - low

func _relative_transform(root: Node3D, node: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var current: Node = node
	while current != null and current != root:
		if current is Node3D:
			xf = (current as Node3D).transform * xf
		current = current.get_parent()
	return xf

func _mesh_instances(node: Node) -> Array[MeshInstance3D]:
	var found: Array[MeshInstance3D] = []
	if node is MeshInstance3D and node.mesh != null:
		found.append(node as MeshInstance3D)
	for child in node.get_children():
		found.append_array(_mesh_instances(child))
	return found

func _apply_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		for surface in mesh.mesh.get_surface_count():
			var base := mesh.get_active_material(surface) as BaseMaterial3D
			if base == null:
				continue
			var key := str(base.resource_name)
			if key.is_empty():
				key = "uid_%d" % base.get_instance_id()
			if not _material_cache.has(key):
				_material_cache[key] = _make_material(base)
			mesh.set_surface_override_material(surface, _material_cache[key])
	for child in node.get_children():
		_apply_materials(child)

func _make_material(base: BaseMaterial3D) -> Material:
	var material := ShaderMaterial.new()
	material.shader = TOON_SHADER
	material.set_shader_parameter("albedo_tex", base.albedo_texture)
	material.set_shader_parameter("use_texture", base.albedo_texture != null)
	material.set_shader_parameter("flat_color", base.albedo_color)
	material.set_shader_parameter("tint", base.albedo_color)
	material.set_shader_parameter("flat_shading", false)
	material.set_shader_parameter("camera_fill", 0.24)
	material.set_shader_parameter("shadow_floor", 0.50)
	material.set_shader_parameter("shadow_fill", 0.48)
	material.set_shader_parameter("rim_strength", 0.12)
	material.next_pass = _make_outline()
	return material

func _make_outline() -> StandardMaterial3D:
	var outline := StandardMaterial3D.new()
	outline.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	outline.albedo_color = Color(0.07, 0.03, 0.04)
	outline.cull_mode = BaseMaterial3D.CULL_FRONT
	outline.grow = true
	outline.grow_amount = outline_width
	return outline
