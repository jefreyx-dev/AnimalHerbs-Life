extends SceneTree

## Gera um PNG de revisão do visual do jogador.
## Roda com janela (não headless):
##   godot --path . --script res://tests/preview_player_visual.gd

const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")
const OUTPUT := "res://docs/personagens/player_preview.png"


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var world := Node3D.new()
	root.add_child(world)

	var camera := Camera3D.new()
	world.add_child(camera)
	camera.position = Vector3(2.1, 1.35, 2.7)
	camera.look_at(Vector3(0.0, 0.95, 0.0))
	camera.fov = 40.0
	camera.current = true

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-45.0, -30.0, 0.0)
	light.light_energy = 1.3
	world.add_child(light)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20.0, 140.0, 0.0)
	fill.light_energy = 0.35
	world.add_child(fill)

	var visual := PlayerVisualScript.new()
	world.add_child(visual)
	var ok := visual.setup("male", 1.0, 1.0)
	if not ok:
		printerr("Falha ao montar o visual")
		quit(1)
		return
	visual.play("Idle")

	await process_frame
	await RenderingServer.frame_post_draw
	await process_frame
	await RenderingServer.frame_post_draw

	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://docs/personagens"))
	var image := root.get_texture().get_image()
	var error := image.save_png(ProjectSettings.globalize_path(OUTPUT))
	if error == OK:
		print("Preview salvo em: " + OUTPUT)
	else:
		printerr("Falha ao salvar preview: %s" % error_string(error))
	quit(0 if error == OK else 1)
