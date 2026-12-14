extends SceneTree

## Teste headless dos estados do Player: interação e morte/renascimento.
##   godot --headless --path . --script res://tests/test_player_states.gd

const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")

var failures := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	change_scene_to_file("res://scenes/Main.tscn")
	await process_frame
	await process_frame
	await process_frame
	var main := current_scene
	var player = main.get("player") if main != null else null
	_check(player != null, "MainWorld monta o Player")
	if player == null:
		_finish()
		return

	var creation = main.get("character_creation")
	if creation != null:
		creation.confirm()
		await process_frame
	await process_frame
	var visual = player.get("player_visual")
	_check(visual != null, "Player tem PlayerVisual")
	if visual == null:
		_finish()
		return

	# Interação: um alvo falso entra na lista e o clipe Interact toca.
	var fake := Node3D.new()
	fake.name = "FakeInteractable"
	fake.set_script(_fake_script())
	root.add_child(fake)
	player.get("_nearby_interactables").append(fake)
	player.call("_trigger_interact")
	await process_frame
	_check(float(player.get("interact_timer")) > 0.0, "interação arma o timer")
	_check(visual.animation_player().current_animation == "Interact",
		"interação toca o clipe Interact (achei %s)"
		% visual.animation_player().current_animation)
	fake.queue_free()

	# Dano: expressão de dor e clipe de dano.
	player.call("take_damage", 5.0)
	await process_frame
	_check(visual.expression() == PlayerVisualScript.EXPR_HURT,
		"dano troca para a expressão de dor")
	_check(visual.animation_player().current_animation == "Hit_Chest",
		"dano toca Hit_Chest")

	# Morte: HP vai a zero, toca Death01 e depois renasce com HP cheio.
	player.call("take_damage", 9999.0)
	await process_frame
	_check(float(player.get("death_timer")) > 0.0, "HP zerado arma o timer de morte")
	_check(visual.animation_player().current_animation == "Death01",
		"morte toca Death01")
	_check(visual.expression() == PlayerVisualScript.EXPR_DEAD,
		"morte usa a expressão de olhos fechados")
	var waited := 0.0
	while waited < 3.2:
		await create_timer(0.2).timeout
		waited += 0.2
	var gs := root.get_node_or_null("GameState")
	_check(float(player.get("death_timer")) <= 0.0, "morte termina sozinha")
	_check(gs != null and gs.get("player_hp") == gs.get("player_max_hp"),
		"renasce com HP cheio")
	_check(gs != null and float(gs.get("player_hp")) > 0.0, "HP não fica zerado")
	_check(visual.expression() == PlayerVisualScript.EXPR_NEUTRAL,
		"volta à expressão neutra ao renascer (achei %d)" % visual.expression())
	_finish()


func _fake_script() -> GDScript:
	var script := GDScript.new()
	script.source_code = "extends Node3D\nfunc interact(_p): pass\nfunc get_prompt(): return \"[E] Teste\"\n"
	script.reload()
	return script


func _finish() -> void:
	print("RESULTADO: %d falha(s)" % failures)
	quit(0 if failures == 0 else 1)


func _check(condition: bool, label: String) -> void:
	if condition:
		print("OK: " + label)
	else:
		failures += 1
		printerr("FALHA: " + label)
