extends SceneTree

## Gera closes da mão direita com a espada para revisar o encaixe.
## Roda com janela (não headless):
##   godot --path . --script res://tests/preview_hand.gd

const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")
const OUT_IDLE := "res://docs/personagens/player_hand_idle.png"
const OUT_ATTACK := "res://docs/personagens/player_hand_attack.png"

var _camera: Camera3D


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var world := Node3D.new()
	root.add_child(world)

	_camera = Camera3D.new()
	world.add_child(_camera)
	_camera.fov = 35.0
	_camera.current = true

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-45.0, -30.0, 0.0)
	light.light_energy = 1.3
	world.add_child(light)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20.0, 140.0, 0.0)
	fill.light_energy = 0.4
	world.add_child(fill)

	var visual := PlayerVisualScript.new()
	world.add_child(visual)
	if not visual.setup("male", 1.0, 1.0):
		printerr("Falha ao montar o visual")
		quit(1)
		return
	visual.play("Idle")
	await process_frame
	await process_frame

	var skeleton := visual.skeleton()
	var hand := skeleton.get_bone_global_pose(skeleton.find_bone("mixamorig_RightHand")).origin
	var hand_world := skeleton.global_transform * hand
	print("mão direita em %s" % hand_world)

	# Frente-direita, de leve por cima, para ver a empunhadura contra a palma.
	_camera.position = hand_world + Vector3(1.1, 0.35, 1.1)
	_camera.look_at(hand_world)
	if not await _capture(OUT_IDLE):
		quit(1)
		return

	# Congela o meio do golpe para o encaixe não mudar entre calcular a câmera
	# e capturar o frame.
	var anim := visual.animation_player()
	if anim.has_animation("Sword_Attack"):
		var clip := anim.get_animation("Sword_Attack")
		anim.play("Sword_Attack", 0.0, 1.0)
		anim.seek(clip.length * 0.45, true)
		anim.pause()
	await process_frame
	await process_frame
	hand = skeleton.get_bone_global_pose(skeleton.find_bone("mixamorig_RightHand")).origin
	hand_world = skeleton.global_transform * hand
	_camera.position = hand_world + Vector3(1.4, 0.5, 1.2)
	_camera.look_at(hand_world)
	if not await _capture(OUT_ATTACK):
		quit(1)
		return

	quit(0)


func _capture(path: String) -> bool:
	await process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://docs/personagens"))
	var image := root.get_texture().get_image()
	var error := image.save_png(ProjectSettings.globalize_path(path))
	if error == OK:
		print("Preview salvo em: " + path)
		return true
	printerr("Falha ao salvar preview: %s" % error_string(error))
	return false
