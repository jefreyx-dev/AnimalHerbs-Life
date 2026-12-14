extends SceneTree

## Revisão visual: Idle (twist dos braços + aljava) e pose de mira do arco.
##   godot --path . --script res://tests/preview_aim.gd

const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")
const OUT := "C:/Users/User/AppData/Local/Temp/opencode/aim_preview"


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(620, 820)
	DirAccess.make_dir_recursive_absolute(OUT)
	var world := Node3D.new()
	root.add_child(world)
	_setup_environment(world)

	var visual := PlayerVisualScript.new()
	world.add_child(visual)
	if not visual.setup("male", 1.0, 1.0):
		printerr("falha no setup")
		quit(1)
		return
	visual.play_idle()

	var camera := Camera3D.new()
	camera.fov = 32.0
	camera.near = 0.02
	world.add_child(camera)
	camera.current = true

	var shots := [
		["idle_front", false, 0.0],
		["idle_back", false, 180.0],
		["aim_front", true, 0.0],
		["aim_side", true, 80.0],
		["aim_back", true, 180.0],
		["aim_over_shoulder", true, 200.0],
	]
	for shot in shots:
		visual.set_aiming(shot[1] as bool)
		for i in 40:
			await process_frame
		var yaw := deg_to_rad(shot[2] as float)
		var basis := Basis(Vector3.UP, yaw)
		camera.global_position = Vector3(0.0, 1.15, 0.0) + basis * Vector3(0.0, 0.05, 3.1)
		camera.look_at(Vector3(0.0, 1.05, 0.0), Vector3.UP)
		for i in 3:
			await process_frame
			await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.save_png("%s/%s.png" % [OUT, shot[0]])
		print("salvo ", shot[0])
	quit(0)


func _setup_environment(world: Node3D) -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.17, 0.18, 0.2)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.7, 0.66)
	env.ambient_light_energy = 1.25
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	world_env.environment = env
	world.add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.92, 0.8)
	sun.light_energy = 2.0
	sun.rotation_degrees = Vector3(-32.0, 25.0, 0.0)
	world.add_child(sun)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(10.0, 10.0)
	ground.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.32, 0.38, 0.2)
	ground.material_override = mat
	world.add_child(ground)
