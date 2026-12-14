extends SceneTree

## Revisão em jogo: segura o botão direito (mira), trava no inimigo com Q e
## dispara uma flecha. Salva PNGs no temp.
##   godot --path . --script res://tests/preview_archery_game.gd

const OUT := "C:/Users/User/AppData/Local/Temp/opencode/aim_game"


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	change_scene_to_file("res://scenes/Main.tscn")
	for i in 4:
		await process_frame
	var main := current_scene
	if main == null:
		printerr("sem Main")
		quit(1)
		return
	var creation = main.get("character_creation")
	if creation != null:
		creation.confirm()
		for i in 4:
			await process_frame
	var player = main.get("player")
	var archery = player.get("archery") if player else null
	if player == null or archery == null:
		printerr("sem player/archery")
		quit(1)
		return

	# Trava no inimigo mais próximo (Q) e mira (botão direito).
	_key(KEY_Q, true)
	await process_frame
	_key(KEY_Q, false)
	_mouse(MOUSE_BUTTON_RIGHT, true)
	for i in 90:
		await process_frame
	print("aiming=", player.get("aiming"), " lock=", player.get("locked_target"),
		" reticle=", archery.get("_reticle").visible,
		" weight=", player.get("player_visual").aim_weight())
	await _shot("01_aiming.png")

	# Dispara.
	_mouse(MOUSE_BUTTON_LEFT, true)
	await process_frame
	_mouse(MOUSE_BUTTON_LEFT, false)
	for i in 8:
		await process_frame
	print("arrows=", get_nodes_in_group("arrows").size())
	await _shot("02_arrow.png")
	_mouse(MOUSE_BUTTON_RIGHT, false)
	quit(0)


func _shot(name: String) -> void:
	for i in 3:
		await process_frame
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var path := "%s/%s" % [OUT, name]
	image.save_png(path)
	print("salvo ", path)


func _mouse(button: int, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = pressed
	Input.parse_input_event(event)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
