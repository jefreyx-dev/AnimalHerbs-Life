extends SceneTree

## Captura o jogo em execução para revisar escala e câmera do personagem.
##   godot --path . --script res://tests/preview_game.gd --resolution 1280x720

const OUTPUT := "res://docs/personagens/player_in_game.png"


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	change_scene_to_file("res://scenes/Main.tscn")
	for i in 30:
		await process_frame
	await RenderingServer.frame_post_draw

	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://docs/personagens"))
	var image := root.get_texture().get_image()
	var error := image.save_png(ProjectSettings.globalize_path(OUTPUT))
	if error == OK:
		print("Preview do jogo salvo em: " + OUTPUT)
	else:
		printerr("Falha ao salvar preview: %s" % error_string(error))
	quit(0 if error == OK else 1)
