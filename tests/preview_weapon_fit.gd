extends SceneTree

## Closes da mão direita com o machado e o tekko, no Idle e no meio do golpe,
## para revisar o encaixe da arma.
##   godot --path . --script res://tests/preview_weapon_fit.gd

const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")
const OUT_DIR := "res://docs/personagens/"

const CASES := [
	["axe", "Stepping_Diagonal_Chop"],
	["tekko", "Punch_Cross"],
]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(900, 720)
	var world := Node3D.new()
	root.add_child(world)
	_setup_environment(world)

	var camera := Camera3D.new()
	camera.fov = 34.0
	camera.near = 0.02
	world.add_child(camera)
	camera.current = true

	for case in CASES:
		var id: String = case[0]
		var clip: String = case[1]
		var visual := PlayerVisualScript.new()
		world.add_child(visual)
		if not visual.setup("male", 1.0, 1.0, Color.WHITE, id):
			printerr("Falha ao montar ", id)
			quit(1)
			return
		visual.play("Idle")
		for i in 4:
			await process_frame
		var hand := _hand_world(visual)
		camera.global_position = hand + Vector3(1.15, 0.42, 1.15)
		camera.look_at(hand, Vector3.UP)
		if not await _capture(OUT_DIR + id + "_hand_idle.png"):
			quit(1)
			return

		var anim: AnimationPlayer = visual.animation_player()
		if anim.has_animation(clip):
			var a := anim.get_animation(clip)
			anim.play(clip, 0.0, 1.0)
			anim.seek(a.length * 0.45, true)
			anim.pause()
		for i in 3:
			await process_frame
		hand = _hand_world(visual)
		camera.global_position = hand + Vector3(1.3, 0.6, 1.2)
		camera.look_at(hand, Vector3.UP)
		if not await _capture(OUT_DIR + id + "_hand_attack.png"):
			quit(1)
			return
		visual.queue_free()
	quit(0)


func _hand_world(visual) -> Vector3:
	var skeleton: Skeleton3D = visual.skeleton()
	var index := skeleton.find_bone("mixamorig_RightHand")
	return skeleton.global_transform * skeleton.get_bone_global_pose(index).origin


func _capture(path: String) -> bool:
	await process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://docs/personagens"))
	var image := root.get_texture().get_image()
	var error := image.save_png(ProjectSettings.globalize_path(path))
	if error == OK:
		print("salvo ", path)
		return true
	printerr("Falha ao salvar: %s" % error_string(error))
	return false


func _setup_environment(world: Node3D) -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.13, 0.14, 0.16)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.58, 0.55)
	env.ambient_light_energy = 1.1
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	world_env.environment = env
	world.add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.9, 0.76)
	sun.light_energy = 1.8
	sun.rotation_degrees = Vector3(-40.0, 25.0, 0.0)
	world.add_child(sun)
