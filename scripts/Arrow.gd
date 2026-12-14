class_name ArrowProjectile
extends Node3D

## Flecha disparada pelo arco. Voa em linha reta e usa um raio físico por quadro
## para não atravessar inimigos rápidos; ao acertar, chama `take_hit` no alvo
## (mesmo contrato do golpe corpo a corpo) e fica fincada por um instante.

const WeaponBuilderScript = preload("res://scripts/WeaponBuilder.gd")
const TOON_SHADER := preload("res://assets/shaders/player_toon.gdshader")
const STICK_TIME := 2.5

var velocity: Vector3 = Vector3.ZERO
var damage: float = 26.0
var shooter: Node3D
var life: float = 3.5

var _stuck := false


func _ready() -> void:
	add_to_group("arrows")
	if get_child_count() == 0:
		_build_model()


func _build_model() -> void:
	var mesh := WeaponBuilderScript.build_arrow({
		"gold": _flat(Color(0.86, 0.66, 0.24)),
		"wood": _flat(Color(0.55, 0.38, 0.20)),
		"fletch": _flat(Color(0.72, 0.22, 0.15)),
	})
	add_child(mesh)


func _flat(color: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = TOON_SHADER
	material.set_shader_parameter("use_texture", false)
	material.set_shader_parameter("flat_color", color)
	return material


## Dispara a partir de `origin` na direção `direction`.
func launch(origin: Vector3, direction: Vector3, speed: float, dmg: float,
		from: Node3D) -> void:
	global_position = origin
	velocity = direction.normalized() * maxf(1.0, speed)
	damage = dmg
	shooter = from
	life = 3.5
	_stuck = false
	_face_velocity()


func _face_velocity() -> void:
	if velocity.length_squared() < 1e-6:
		return
	global_transform.basis = Basis.looking_at(velocity.normalized(), Vector3.UP)


func _physics_process(delta: float) -> void:
	if _stuck:
		return
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	var start := global_position
	var end := start + velocity * delta
	var query := PhysicsRayQueryParameters3D.create(start, end)
	query.collide_with_areas = false
	if shooter != null and is_instance_valid(shooter) and shooter is CollisionObject3D:
		query.exclude = [(shooter as CollisionObject3D).get_rid()]
	var space := get_world_3d().direct_space_state if is_inside_tree() else null
	if space != null:
		var hit := space.intersect_ray(query)
		if not hit.is_empty():
			_on_hit(hit, start)
			return
	global_position = end
	_face_velocity()


func _on_hit(hit: Dictionary, from_pos: Vector3) -> void:
	var collider: Object = hit.get("collider")
	var target: Node = collider as Node
	# O corpo físico pode ser filho do nó que tem o script do inimigo.
	for i in 4:
		if target == null or target.has_method("take_hit"):
			break
		target = target.get_parent()
	global_position = hit.get("position", global_position)
	if target != null and target.has_method("take_hit"):
		var origin := from_pos
		if shooter != null and is_instance_valid(shooter):
			origin = shooter.global_position
		target.take_hit(damage, origin, false)
	# Fica fincada por um instante antes de sumir (ou se o alvo morreu junto).
	_stuck = true
	velocity = Vector3.ZERO
	set_physics_process(false)
	var tween := create_tween()
	tween.tween_interval(STICK_TIME)
	tween.tween_property(self, "scale", Vector3.ONE * 0.01, 0.25)
	tween.tween_callback(queue_free)
