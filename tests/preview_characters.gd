extends SceneTree

## Renderiza os três heróis: de frente (arma e cabeça) e de costas (trança da
## guerreira, rabo do esquilo).
##   godot --path . --script res://tests/preview_characters.gd

const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")
const OUT := "res://docs/personagens/roster.png"

const FRONT := Vector3(0.0, 0.0, 0.0)
const BACK := Vector3(0.0, 0.0, -2.2)
const SPACING := 1.55


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1400, 980)
	var world := Node3D.new()
	root.add_child(world)
	_setup_environment(world)

	var camera := Camera3D.new()
	camera.fov = 30.0
	camera.near = 0.05
	world.add_child(camera)
	camera.current = true
	camera.global_position = Vector3(0.0, 1.45, 6.6)
	camera.look_at(Vector3(0.0, 1.02, -1.1), Vector3.UP)

	var ids: Array[String] = ["archer", "axe", "tekko"]
	var start := -SPACING * (ids.size() - 1) * 0.5
	var visuals: Array = []
	for i in ids.size():
		var front := _spawn(world, ids[i], start + SPACING * i)
		front.position = FRONT + Vector3(start + SPACING * i, 0.0, 0.0)
		visuals.append(front)
		var back := _spawn(world, ids[i], start + SPACING * i)
		back.position = BACK + Vector3(start + SPACING * i + 0.82, 0.0, 0.0)
		back.rotation.y = PI
		visuals.append(back)

	# Alguns quadros para a trança/rabo assentarem e a cabeça escolher a vista.
	for i in 30:
		await process_frame
	for i in 3:
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var error := image.save_png(ProjectSettings.globalize_path(OUT))
	print("salvo ", OUT if error == OK else error_string(error))
	for v in visuals:
		v.queue_free()
	quit(0 if error == OK else 1)


func _spawn(world: Node3D, id: String, x: float) -> Node3D:
	var visual := PlayerVisualScript.new()
	world.add_child(visual)
	if not visual.setup("male", 1.0, 1.0, Color.WHITE, id):
		printerr("Falha ao montar ", id)
		quit(1)
		return visual
	visual.position = Vector3(x, 0.0, 0.0)
	visual.play_idle()
	return visual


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
