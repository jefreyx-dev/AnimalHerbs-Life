extends SceneTree

## Renderiza as 5 expressões da cabeça 2D lado a lado.
##   godot --path . --script res://tests/preview_expressions.gd

const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")
const OUT := "res://docs/personagens/player_expressions.png"

const EXPRESSIONS := [
	["Neutra", PlayerVisualScript.EXPR_NEUTRAL],
	["Ataque", PlayerVisualScript.EXPR_ATTACK],
	["Corrida", PlayerVisualScript.EXPR_RUN],
	["Dano", PlayerVisualScript.EXPR_HURT],
	["Morte", PlayerVisualScript.EXPR_DEAD],
]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1400, 760)
	var world := Node3D.new()
	root.add_child(world)
	_setup_environment(world)

	var camera := Camera3D.new()
	camera.fov = 26.0
	camera.near = 0.02
	world.add_child(camera)
	camera.current = true
	camera.global_position = Vector3(0.0, 1.62, 6.2)
	camera.look_at(Vector3(0.0, 1.58, 0.0), Vector3.UP)

	var spacing := 1.0
	var start := -spacing * (EXPRESSIONS.size() - 1) * 0.5
	for i in EXPRESSIONS.size():
		var visual := PlayerVisualScript.new()
		world.add_child(visual)
		if not visual.setup("male", 1.0, 1.0):
			printerr("Falha ao montar o visual %d" % i)
			quit(1)
			return
		visual.position = Vector3(start + spacing * i, 0.0, 0.0)
		visual.play_idle()
		visual.set_expression(EXPRESSIONS[i][1] as int, 99.0)

	for i in 3:
		await process_frame
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var error := image.save_png(ProjectSettings.globalize_path(OUT))
	print("salvo ", OUT if error == OK else error_string(error))
	quit(0 if error == OK else 1)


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
