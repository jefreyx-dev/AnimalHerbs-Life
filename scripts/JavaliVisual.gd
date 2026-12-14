class_name JavaliVisual
extends Node3D

## Visual do chefe Javali Cogumelo.
##
## O GLB foi rigado no Blender a partir da armadura do Bull e traz seis clipes:
## Idle, Walk, Run (Gallop), Attack (Headbutt), Damage (HitReact) e Death.
## A frente do modelo é +Z e a origem fica no chão, igual ao PlayerVisual.
## A locomoção escolhe o clipe pela velocidade e escala o playback para o passo
## não patinar; ataque e dano são one-shots que devolvem ao clipe de base.

const MODEL_PATH := "res://assets/enemies/boss/javali/models/javali.glb"
const TOON_SHADER := preload("res://assets/shaders/player_toon.gdshader")

const TARGET_HEIGHT := 2.1
const OUTLINE_WIDTH := 0.014

# Velocidade natural dos clipes depois do encaixe no javali (m/s), medida com
# o pé da frente em Godot. Serve só para sincronizar o playback; o
# deslocamento real continua vindo do GiantMob.
const WALK_NATURAL := 0.76
const RUN_NATURAL := 1.87
const RUN_THRESHOLD := 2.2

var _model: Node3D
var _anim: AnimationPlayer
var _speed := 0.0
var _target_speed := 0.0
var _action_left := 0.0
var _current := ""
var _dead := false
var _material_cache: Dictionary = {}

func setup() -> bool:
	var scene := load(MODEL_PATH) as PackedScene
	if scene == null:
		push_warning("JavaliVisual: GLB não encontrado: %s" % MODEL_PATH)
		return false
	var instance := scene.instantiate() as Node3D
	if instance == null:
		push_warning("JavaliVisual: falha ao instanciar %s" % MODEL_PATH)
		return false

	_model = instance
	_model.name = "Model"
	add_child(_model)

	var raw_height := _measure_height(_model)
	var scale := TARGET_HEIGHT / maxf(0.1, raw_height)
	_model.scale = Vector3.ONE * scale

	_apply_materials(_model)

	_anim = _model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim == null:
		push_warning("JavaliVisual: AnimationPlayer ausente no GLB")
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

	if _speed > RUN_THRESHOLD:
		_play("Run")
		_anim.speed_scale = clampf(_speed / RUN_NATURAL, 0.8, 2.2)
	elif _speed > 0.25:
		_play("Walk")
		_anim.speed_scale = clampf(_speed / WALK_NATURAL, 0.7, 2.0)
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
	outline.grow_amount = OUTLINE_WIDTH
	return outline
