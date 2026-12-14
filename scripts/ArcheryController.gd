class_name ArcheryController
extends Node

## Mira e disparo de flechas do arqueiro. Fica como filho do Player e cuida de:
## - ligar/desligar a pose de puxar a corda (PlayerVisual.set_aiming);
## - escolher o alvo travado: o `locked_target` do Player (quando o lock-on
##   manual está ativo) ou o inimigo mais próximo do centro da mira;
## - disparar uma flecha do punho do arco ao clicar com o botão esquerdo
##   enquanto está mirando;
## - desenhar a mira (cruz livre / anel de trava) num CanvasLayer próprio.
##
## A entrada "mirar" é o botão direito do mouse; o Player expõe `aiming` no
## mesmo quadro e bloqueia o golpe corpo a corpo enquanto ela está ativa.

const ArrowScript = preload("res://scripts/Arrow.gd")
const AimReticleScript = preload("res://scripts/AimReticle.gd")
const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")

const AIM_RANGE := 28.0
const LOCK_CONE_DEG := 12.0
const ARROW_SPEED := 44.0
const ARROW_DAMAGE := 26.0
const SHOT_STAMINA := 8.0
const SHOT_COOLDOWN := 0.6
const ARROW_SPAWN_AHEAD := 0.30

var aiming := false
var locked_target: Node3D = null
var _player: Node3D
var _visual
var _cooldown := 0.0
var _reticle_layer: CanvasLayer
var _reticle


func _ready() -> void:
	name = "Archery"
	_player = get_parent() as Node3D
	_visual = _player.get("player_visual") if _player != null else null
	_build_reticle()


func _build_reticle() -> void:
	_reticle_layer = CanvasLayer.new()
	_reticle_layer.name = "AimLayer"
	_reticle_layer.layer = 11
	add_child(_reticle_layer)
	_reticle = AimReticleScript.new()
	_reticle.name = "AimReticle"
	_reticle_layer.add_child(_reticle)


func is_aiming() -> bool:
	return aiming


## Ponto do mundo para onde a flecha vai agora (centro da câmera ou alvo travado).
func current_aim_point() -> Vector3:
	if _has_target():
		return _target_point(locked_target)
	return _camera_point()


func _physics_process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if _player == null or not is_instance_valid(_player):
		return
	aiming = bool(_player.get("aiming")) and _can_aim()
	if _visual == null or not is_instance_valid(_visual):
		_visual = _player.get("player_visual")
	if aiming:
		_update_lock_target()
		_face_aim(delta)
		if Input.is_action_just_pressed("attack") and _cooldown <= 0.0:
			fire()
	else:
		locked_target = null
	if _visual != null and is_instance_valid(_visual) and _visual.has_method("set_aiming"):
		_visual.set_aiming(aiming)
	_update_reticle()


func _can_aim() -> bool:
	if not _player.is_physics_processing():
		return false
	if bool(_player.get("is_attacking")):
		return false
	if float(_player.get("death_timer")) > 0.0 or float(_player.get("interact_timer")) > 0.0:
		return false
	return true


## Alvo travado: o lock-on manual do Player tem prioridade; senão gruda no
## inimigo mais perto do centro da mira (dentro do cone) enquanto mirar.
func _update_lock_target() -> void:
	var manual = _player.get("locked_target")
	if manual is Node3D and is_instance_valid(manual) and manual.is_inside_tree():
		locked_target = manual
		return
	if _has_target() and _player.global_position.distance_to(locked_target.global_position) <= AIM_RANGE + 4.0:
		return
	locked_target = _find_best_target()


func _find_best_target() -> Node3D:
	if not is_inside_tree():
		return null
	var camera := get_viewport().get_camera_3d()
	var aim_dir := Vector3.FORWARD
	if camera != null:
		aim_dir = camera.project_ray_normal(get_viewport().get_visible_rect().size * 0.5)
	aim_dir.y = 0.0
	if aim_dir.length_squared() < 1e-4:
		return null
	aim_dir = aim_dir.normalized()
	var cos_limit := cos(deg_to_rad(LOCK_CONE_DEG))
	var best: Node3D = null
	var best_score := -INF
	for node in get_tree().get_nodes_in_group("lockable_enemies"):
		if not (node is Node3D) or not is_instance_valid(node) or not node.is_inside_tree():
			continue
		var offset: Vector3 = node.global_position - _player.global_position
		offset.y = 0.0
		var dist := offset.length()
		if dist < 0.3 or dist > AIM_RANGE:
			continue
		var dot := aim_dir.dot(offset / dist)
		if dot < cos_limit:
			continue
		# Mais centralizado e mais perto ganha.
		var score := dot * 2.0 - dist / AIM_RANGE
		if score > best_score:
			best_score = score
			best = node
	return best


func _has_target() -> bool:
	return locked_target != null and is_instance_valid(locked_target) \
		and locked_target.is_inside_tree()


func _target_point(target: Node3D) -> Vector3:
	return target.global_position + Vector3.UP * 1.0


func _camera_point() -> Vector3:
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	if camera == null:
		var forward: Vector3 = -_player.global_transform.basis.z if _player != null else Vector3.FORWARD
		return _player.global_position + Vector3.UP * 1.3 + forward * 20.0
	var center := get_viewport().get_visible_rect().size * 0.5
	var origin := camera.project_ray_origin(center)
	var dir := camera.project_ray_normal(center)
	# Limita a inclinação para a flecha não cravar no chão quando a câmera olha
	# muito para baixo.
	dir.y = clampf(dir.y, -0.35, 0.55)
	dir = dir.normalized()
	return origin + dir * 40.0


func _face_aim(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		return
	var visual_rig = _player.get("visual_rig")
	if not (visual_rig is Node3D):
		return
	var point := current_aim_point()
	var to_point: Vector3 = point - _player.global_position
	if _has_target():
		to_point = locked_target.global_position - _player.global_position
	to_point.y = 0.0
	if to_point.length_squared() < 0.01:
		return
	var yaw := atan2(to_point.x, to_point.z)
	(visual_rig as Node3D).rotation.y = lerp_angle(
		(visual_rig as Node3D).rotation.y, yaw, clampf(delta * 18.0, 0.0, 1.0))


## Dispara uma flecha para o alvo atual. Retorna a flecha criada (ou null).
func fire() -> Node3D:
	if _cooldown > 0.0 or _player == null or not is_instance_valid(_player):
		return null
	if GameState.player_stamina < SHOT_STAMINA:
		return null
	_cooldown = SHOT_COOLDOWN
	GameState.player_stamina = maxf(0.0, GameState.player_stamina - SHOT_STAMINA)
	var origin := _muzzle_position()
	var point := current_aim_point()
	var direction := point - origin
	if direction.length_squared() < 0.01:
		return null
	direction = direction.normalized()
	origin += direction * ARROW_SPAWN_AHEAD
	var arrow := ArrowScript.new()
	arrow.name = "Arrow"
	var host: Node = get_tree().current_scene
	if host == null:
		host = get_tree().root
	host.add_child(arrow)
	arrow.launch(origin, direction, ARROW_SPEED, ARROW_DAMAGE, _player)
	_player.set("camera_shake", maxf(float(_player.get("camera_shake")), 0.12))
	if _visual != null and is_instance_valid(_visual) and _visual.has_method("set_expression"):
		_visual.set_expression(PlayerVisualScript.EXPR_ATTACK, 0.30)
	return arrow


func _muzzle_position() -> Vector3:
	if _visual != null and is_instance_valid(_visual) and _visual.has_method("bow_node"):
		var bow = _visual.bow_node()
		if bow is Node3D and is_instance_valid(bow):
			return (bow as Node3D).global_position
	if _player == null:
		return Vector3.ZERO
	var forward: Vector3 = -_player.global_transform.basis.z
	return _player.global_position + Vector3.UP * 1.35 + forward * 0.6


func _update_reticle() -> void:
	if _reticle == null or not is_instance_valid(_reticle):
		return
	_reticle.visible = aiming
	if not aiming:
		return
	_reticle.locked = _has_target()
	_reticle.show_target = false
	if _has_target():
		var camera := get_viewport().get_camera_3d()
		if camera != null:
			var screen_pos := _target_point(locked_target)
			if not camera.is_position_behind(screen_pos):
				_reticle.show_target = true
				_reticle.target_screen = camera.unproject_position(screen_pos)
