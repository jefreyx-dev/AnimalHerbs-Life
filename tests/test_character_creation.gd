extends SceneTree

## Teste headless da criação de personagem e da persistência da aparência.
##
##   godot --headless --path . --script res://tests/test_character_creation.gd

const MAIN_SCENE := "res://scenes/Main.tscn"

var failures := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var game_state = root.get_node_or_null("GameState")
	_check(game_state != null, "autoload GameState disponível")
	if game_state == null:
		_finish()
		return

	game_state.character_created = false
	game_state.appearance_gender = "female"
	game_state.appearance_height = 1.05
	game_state.appearance_build = 0.95
	game_state.appearance_hair_color = Color(0.62, 0.24, 0.12)

	change_scene_to_file(MAIN_SCENE)
	await _wait_frames(12)

	var main := current_scene
	_check(main != null, "Main carregou")
	var creation = main.get("character_creation") if main != null else null
	_check(creation != null, "abre a criação na primeira partida")

	if creation != null:
		creation.confirm()
		await _wait_frames(3)
		_check(game_state.character_created, "confirmar marca a criação como concluída")
		_check(main.get("character_creation") == null, "confirmar fecha a tela")
		_check(main.get("preview_cam") == null, "confirmar remove a câmera de prévia")

	change_scene_to_file(MAIN_SCENE)
	await _wait_frames(12)

	main = current_scene
	_check(main != null and main.get("character_creation") == null,
		"não reabre a criação depois de concluída")

	var player = main.get("player") if main != null else null
	var visual = player.get("player_visual") if player != null else null
	_check(visual != null, "jogador tem PlayerVisual")
	if visual != null:
		_check(visual.height() > 1.7, "altura escolhida é aplicada (%.2f)" % visual.height())
		var hair := visual.find_child("HairCap", true, false) as MeshInstance3D
		var hair_mat: ShaderMaterial = null
		if hair != null:
			hair_mat = hair.material_override as ShaderMaterial
		var hair_color: Color = hair_mat.get_shader_parameter("flat_color") \
			if hair_mat else Color.BLACK
		_check(hair_mat != null and hair_color.is_equal_approx(
			game_state.appearance_hair_color),
			"cor de cabelo persiste no reload da cena")

	_finish()


func _finish() -> void:
	print("RESULTADO: %d falha(s)" % failures)
	quit(0 if failures == 0 else 1)


func _wait_frames(count: int) -> void:
	for i in count:
		await process_frame


func _check(condition: bool, label: String) -> void:
	if condition:
		print("OK: " + label)
	else:
		failures += 1
		printerr("FALHA: " + label)
