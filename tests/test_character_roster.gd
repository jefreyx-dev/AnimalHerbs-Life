extends SceneTree

## Teste headless do elenco de heróis e do combo de três golpes.
##
##   godot --headless --path . --script res://tests/test_character_roster.gd
##
## Cobre o catálogo (arqueira, machado, tekko), o modelo/arma/cabeça de cada um,
## o rabo do esquilo, a trança da guerreira e a troca de herói na criação de
## personagem. No fim exercita o combo no Player: três passos encadeados, custo
## de stamina por golpe e volta ao primeiro passo.

const PlayerVisualScript = preload("res://scripts/PlayerVisual.gd")
# Player e CharacterCreation usam o autoload GameState, que não existe durante a
# compilação de um teste rodado com --script; por isso são carregados em runtime.
const PLAYER_SCRIPT := "res://scripts/Player.gd"
const CREATION_SCRIPT := "res://scripts/CharacterCreation.gd"

var failures := 0
var _gs: Node


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var gs = root.get_node_or_null("GameState")
	_check(gs != null, "autoload GameState disponível")
	if gs == null:
		_finish()
		return
	_gs = gs
	_check(gs.appearance_character == CharacterCatalog.default_id(),
		"aparência começa na arqueira (achei %s)" % gs.appearance_character)
	_check(CharacterCatalog.ORDER.size() == 3, "catálogo tem três heróis")
	for id in CharacterCatalog.ORDER:
		_check(CharacterCatalog.has_character(id), "catálogo conhece %s" % id)
		var data: Dictionary = CharacterCatalog.get_character(id)
		_check(FileAccess.file_exists(str(data["portrait"])),
			"retrato de %s existe" % id)
		_check(FileAccess.file_exists(str(data["model"])),
			"modelo de %s existe" % id)

	_test_visuals()

	gs.appearance_height = 1.0
	gs.appearance_build = 1.0
	gs.appearance_character = "axe"
	gs.appearance_hair_color = Color.WHITE
	var player_script := load(PLAYER_SCRIPT) as GDScript
	_check(player_script != null, "Player.gd carrega em runtime")
	if player_script == null:
		_finish()
		return
	var player = player_script.new()
	player.name = "RosterPlayer"
	root.add_child(player)
	await process_frame
	await physics_frame
	player.set_physics_process(false)
	_check(player.get("player_visual") != null, "Player monta o visual do catálogo")
	await _test_combo(player)
	_test_creation_swap(player, gs)
	_finish()


## Cada herói: modelo, altura-alvo, arma, cabeça 2D e acessórios próprios.
func _test_visuals() -> void:
	for id in CharacterCatalog.ORDER:
		var data: Dictionary = CharacterCatalog.get_character(id)
		var visual := PlayerVisualScript.new()
		root.add_child(visual)
		var ok: bool = visual.setup("male", 1.0, 1.0, Color.WHITE, id)
		_check(ok, "%s monta o modelo" % id)
		if not ok:
			visual.queue_free()
			continue
		_check(visual.character_id() == id, "%s fica com o id certo" % id)
		var target := float(data["target_height"])
		_check(absf(visual.height() - target) < 0.30,
			"%s tem altura de catálogo (%.2f ~ %.2f)" % [id, visual.height(), target])

		var clips: Array = data["attacks"]
		_check(visual.attack_step_count() == clips.size(),
			"%s tem %d passo(s) de combo" % [id, clips.size()])
		var anim: AnimationPlayer = visual.animation_player()
		for clip in clips:
			_check(anim != null and anim.has_animation(str(clip)),
				"%s tem o clipe %s" % [id, clip])
		_check(visual.attack_damage(0) > 0.0, "%s tem dano no primeiro passo" % id)
		_check(visual.attack_range() > 0.5, "%s tem alcance de golpe" % id)

		var has_bow: bool = visual.has_bow()
		_check(has_bow == (str(data["weapon"]) == "bow"),
			"%s só usa arco se for a arqueira" % id)
		var pivot: Node3D = visual.weapon_pivot()
		_check(pivot != null and pivot.get_child_count() > 0,
			"%s tem arma presa na mão" % id)
		if pivot != null and pivot.get_child_count() > 0:
			var weapon := pivot.get_child(0)
			var expected := {"bow": "Bow", "axe": "Axe", "tekko": "Tekko"}
			_check(weapon.name == StringName(expected[str(data["weapon"])]),
				"%s usa a arma %s (achei %s)" % [id, expected[str(data["weapon"])], weapon.name])

		var head := visual.find_child("HeadBillboard", true, false) as Sprite3D
		var wants_head := str(data["head_atlas"]) != ""
		_check((head != null) == wants_head,
			"%s %s cabeça 2D" % [id, "usa" if wants_head else "não usa"])
		if head != null:
			_check(head.hframes == 4 and head.vframes == 5,
				"atlas de %s é 4 vistas x 5 expressões" % id)

		var braid := visual.find_child("Braid", true, false)
		_check((braid != null) == bool(data["braid"]),
			"%s %s trança" % [id, "tem" if bool(data["braid"]) else "não tem"])
		var skel: Skeleton3D = visual.skeleton()
		var tail := skel.get_node_or_null("TailWind") if skel != null else null
		_check((tail != null) == bool(data["tail"]),
			"%s %s balanço de rabo" % [id, "tem" if bool(data["tail"]) else "não tem"])
		if skel != null and bool(data["tail"]):
			_check(skel.find_bone("mixamorig_Tail") >= 0,
				"esqueleto do %s tem osso do rabo" % id)
		visual.queue_free()


## Combo: cada golpe cobra a stamina e o dano do passo, e a janela encadeia.
func _test_combo(player) -> void:
	var visual = player.get("player_visual")
	var stamina: float = float(_gs.get("player_max_stamina"))
	_gs.set("player_stamina", stamina)
	_check(int(player.get("_combo_step")) == 0, "combo começa no primeiro passo")
	_check(player.get("_attack_range") > 1.15, "machado alcança mais que a arqueira")

	var step := 0
	while step < 3:
		player.call("_perform_attack")
		var speed: float = visual.attack_speed(step)
		var duration: float = visual.attack_step_duration(step, speed)
		_check(int(player.get("_combo_step")) == step,
			"golpe %d usa o passo %d" % [step + 1, step])
		await create_timer(duration + 0.12).timeout
		stamina -= visual.attack_stamina(step)
		_check(is_equal_approx(float(_gs.get("player_stamina")), stamina),
			"golpe %d cobra %.1f de stamina" % [step + 1, visual.attack_stamina(step)])
		if step < 2:
			_check(float(player.get("_combo_window")) > 0.0,
				"golpe %d abre a janela do combo" % (step + 1))
			player.set("_combo_window", 0.5)
		else:
			_check(float(player.get("_combo_window")) <= 0.0,
				"último golpe fecha o combo")
		step += 1

	player.set("_combo_window", 0.0)
	player.call("_perform_attack")
	_check(int(player.get("_combo_step")) == 0, "depois do terceiro volta ao primeiro passo")
	await create_timer(0.2).timeout


## A criação troca o herói ao vivo e persiste a escolha no GameState.
func _test_creation_swap(player, gs) -> void:
	var creation_script := load(CREATION_SCRIPT) as GDScript
	_check(creation_script != null, "CharacterCreation.gd carrega em runtime")
	if creation_script == null:
		return
	var creation = creation_script.new()
	root.add_child(creation)
	creation.setup(player)
	creation.call("_select_character", 2)
	_check(player.get("player_visual").character_id() == "tekko",
		"selecionar na criação troca o modelo ao vivo")
	creation.confirm()
	_check(gs.appearance_character == "tekko",
		"confirmar persiste o herói escolhido")
	_check(player.get("player_visual").has_bow() == false,
		"tekko confirmado não tem arco")
	creation.queue_free()


func _finish() -> void:
	print("RESULTADO: %d falha(s)" % failures)
	quit(0 if failures == 0 else 1)


func _check(condition: bool, label: String) -> void:
	if condition:
		print("OK: " + label)
	else:
		failures += 1
		printerr("FALHA: " + label)
