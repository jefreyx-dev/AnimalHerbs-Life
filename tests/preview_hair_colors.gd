extends SceneTree

## Compara as cores de cabelo no sprite 2D (tintura por máscara).
##   godot --path . --script res://tests/preview_hair_colors.gd

const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")
const OUT := "res://docs/personagens/player_hair_colors.png"

const COLORS := [
	["Preto", Color(0.08, 0.07, 0.06)],
	["Castanho", Color(0.32, 0.20, 0.12)],
	["Ruivo", Color(0.45, 0.11, 0.09)],
	["Loiro", Color(0.82, 0.66, 0.38)],
	["Branco", Color(0.86, 0.86, 0.82)],
]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1250, 640)
	var world := Node3D.new()
	root.add_child(world)
	_setup_environment(world)

	var camera := Camera3D.new()
	camera.fov = 32.0
	camera.near = 0.02
	world.add_child(camera)
	camera.current = true
	camera.global_position = Vector3(0.0, 1.45, 5.4)
	camera.look_at(Vector3(0.0, 1.26, 0.0), Vector3.UP)

	var spacing := 1.05
	var start := -spacing * (COLORS.size() - 1) * 0.5
	for i in COLORS.size():
		var visual := PlayerVisualScript.new()
		world.add_child(visual)
		if not visual.setup("male", 1.0, 1.0, COLORS[i][1] as Color):
			printerr("Falha ao montar o visual %d" % i)
			quit(1)
			return
		visual.position = Vector3(start + spacing * i, 0.0, 0.0)
		visual.play("Idle")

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
	env.background_color = Color(0.15, 0.16, 0.18)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.60, 0.58, 0.55)
	env.ambient_light_energy = 1.2
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	world_env.environment = env
	world.add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.9, 0.76)
	sun.light_energy = 1.7
	sun.rotation_degrees = Vector3(-40.0, 30.0, 0.0)
	world.add_child(sun)
