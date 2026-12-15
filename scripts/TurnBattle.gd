extends Node3D

## Separate 3D Turn-Based Battle Arena (Opção B).
## Supports Player + up to 2 HerbBeasts vs 1+ Giant/Zone Mobs, Surprise Turn, DNA extraction, and Mutant Rank-ups.

const MeshBuilder = preload("res://scripts/CreatureMeshBuilder.gd")

var enemies: Array[Dictionary] = []
var turn_queue: Array[Dictionary] = []
var current_actor: Dictionary = {}
var battle_over: bool = false

var player_rig: Node3D
var beast_rigs: Array[Node3D] = []
var enemy_rigs: Array[Node3D] = []

var log_label: Label
var turn_label: Label
var enemy_status_label: Label
var ally_status_label: Label
var actions_box: HBoxContainer
var skill1_btn: Button
var skill2_btn: Button

func _ready() -> void:
	_setup_arena_lighting()
	_setup_arena_floor()
	_spawn_combatants()
	_build_battle_ui()
	_build_turn_queue()
	_advance_turn()
	if FileAccess.file_exists("res://autoshot.flag"):
		_capture_battle_shot()

func _capture_battle_shot() -> void:
	await get_tree().create_timer(1.1).timeout
	var img := get_viewport().get_texture().get_image()
	img.save_png("c:/Users/User/Desktop/AnimalHerbs/prints/03_turn_battle_arena.png")
	get_tree().quit()

func _setup_arena_lighting() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.08, 0.09, 0.11)
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.ssao_enabled = true
	env.glow_enabled = true
	we.environment = env
	add_child(we)

	var light := DirectionalLight3D.new()
	light.light_color = Color(1.0, 0.85, 0.72)
	light.light_energy = 2.0
	light.shadow_enabled = true
	light.rotation_degrees = Vector3(-45, 35, 0)
	add_child(light)

	var cam := Camera3D.new()
	cam.fov = 46.0
	cam.position = Vector3(0, 7.2, 11.5)
	cam.rotation_degrees = Vector3(-28, 0, 0)
	add_child(cam)
	cam.make_current()

func _setup_arena_floor() -> void:
	var floor_mesh := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 12.0
	cyl.bottom_radius = 12.0
	cyl.height = 0.4
	floor_mesh.mesh = cyl
	floor_mesh.position = Vector3(0, -0.2, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.16, 0.18, 0.17)
	mat.roughness = 0.75
	floor_mesh.material_override = mat
	add_child(floor_mesh)

func _spawn_combatants() -> void:
	enemies.clear()
	for e in GameState.battle_context.get("enemies", []):
		enemies.append((e as Dictionary).duplicate(true))
	if enemies.is_empty():
		enemies = [{"name": "Colosso Tigre-Raiz", "max_hp": 250.0, "hp": 250.0, "atk": 20.0, "dna_drop": "dna_tiger", "dna_name": "DNA de Tigre"}]

	# Player rig (left)
	player_rig = Node3D.new()
	var pm := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.35
	cap.height = 1.2
	pm.mesh = cap
	pm.position = Vector3(0, 0.7, 0)
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.22, 0.56, 0.85)
	pm.material_override = pmat
	player_rig.add_child(pm)
	player_rig.position = Vector3(-4.2, 0, 1.0)
	add_child(player_rig)

	# Up to 2 HerbBeasts
	var beast_offsets := [Vector3(-3.0, 0, -1.6), Vector3(-5.2, 0, -1.8)]
	for i in range(mini(2, GameState.active_herbbeasts.size())):
		var rig := MeshBuilder.build_herbbeast_rig(GameState.active_herbbeasts[i])
		rig.position = beast_offsets[i]
		rig.rotation_degrees.y = 75.0
		add_child(rig)
		beast_rigs.append(rig)

	# Enemies (right)
	for i in range(enemies.size()):
		var erig := Node3D.new()
		var em := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(2.0, 2.4, 2.2)
		em.mesh = b
		em.position = Vector3(0, 1.3, 0)
		var emat := StandardMaterial3D.new()
		emat.albedo_color = Color(0.62, 0.18, 0.18)
		em.material_override = emat
		erig.add_child(em)
		erig.position = Vector3(4.2, 0, (i - 0.5 * (enemies.size() - 1)) * 3.0)
		add_child(erig)
		enemy_rigs.append(erig)

func _build_battle_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)

	var root := Control.new()
	root.name = "BattleUiRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = load("res://assets/ui/ui_theme.tres") as Theme
	canvas.add_child(root)

	var top_panel := PanelContainer.new()
	top_panel.position = Vector2(28, 24)
	top_panel.size = Vector2(620, 120)
	root.add_child(top_panel)

	var tvbox := VBoxContainer.new()
	tvbox.add_theme_constant_override("separation", 4)
	top_panel.add_child(tvbox)
	turn_label = Label.new()
	turn_label.theme_type_variation = &"HeaderLabel"
	tvbox.add_child(turn_label)
	enemy_status_label = Label.new()
	enemy_status_label.theme_type_variation = &"DangerLabel"
	tvbox.add_child(enemy_status_label)
	ally_status_label = Label.new()
	ally_status_label.theme_type_variation = &"GoodLabel"
	tvbox.add_child(ally_status_label)

	var bot_panel := PanelContainer.new()
	bot_panel.anchor_top = 1.0
	bot_panel.anchor_bottom = 1.0
	bot_panel.anchor_left = 0.5
	bot_panel.anchor_right = 0.5
	bot_panel.offset_left = -480
	bot_panel.offset_right = 480
	bot_panel.offset_top = -150
	bot_panel.offset_bottom = -24
	root.add_child(bot_panel)

	var bvbox := VBoxContainer.new()
	bvbox.add_theme_constant_override("separation", 8)
	bot_panel.add_child(bvbox)
	log_label = Label.new()
	if GameState.battle_context.get("surprise_turn", false):
		var pct := int(GameState.battle_context.get("surprise_damage_ratio", 0.0) * 100.0)
		log_label.text = "ATAQUE SURPRESA EM STEALTH! Inimigo sofreu %d%% de dano!" % pct
	else:
		log_label.text = "Batalha em Turnos iniciada!"
	bvbox.add_child(log_label)

	actions_box = HBoxContainer.new()
	actions_box.add_theme_constant_override("separation", 8)
	bvbox.add_child(actions_box)

	var btn_atk := _make_btn("Atacar", func(): _player_attack(28.0, "Ataque Direto"), true, 110.0)
	skill1_btn = _make_btn("Skill 1", func(): _use_skill(0), false, 210.0)
	skill2_btn = _make_btn("Skill 2", func(): _use_skill(1), false, 210.0)
	var btn_heal := _make_btn("Seiva (+HP)", _use_sap_heal, false, 120.0)
	var btn_cap := _make_btn("Extrair DNA", _try_extract_dna, true, 130.0)
	var btn_flee := _make_btn("Fugir", _flee_battle, false, 90.0)

	for b in [btn_atk, skill1_btn, skill2_btn, btn_heal, btn_cap, btn_flee]:
		actions_box.add_child(b)

	_refresh_status_labels()

func _make_btn(txt: String, cb: Callable, accent: bool = false, width: float = 104.0) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(width, 44)
	b.clip_text = true
	b.theme_type_variation = &"BattleAccentButton" if accent else &"BattleButton"
	b.pressed.connect(cb)
	return b

func _build_turn_queue() -> void:
	turn_queue.clear()
	var surprise: bool = GameState.battle_context.get("surprise_turn", false)
	var allies: Array[Dictionary] = [{"kind": "player", "name": "Explorador", "idx": 0}]
	for i in range(mini(2, GameState.active_herbbeasts.size())):
		allies.append({"kind": "beast", "name": GameState.active_herbbeasts[i]["name"], "idx": i})

	if surprise:
		# Player starts, then alternates Mob -> Ally
		turn_queue.append(allies[0])
		for i in range(1, maxi(allies.size(), enemies.size())):
			turn_queue.append({"kind": "enemy", "name": enemies[0]["name"], "idx": 0})
			if i < allies.size():
				turn_queue.append(allies[i])
	else:
		# Mob caught player: Mob -> Player -> HerbBeast 1 -> Mob -> HerbBeast 2 -> Mob -> Player
		for i in range(allies.size()):
			var e_idx := i % enemies.size()
			turn_queue.append({"kind": "enemy", "name": enemies[e_idx]["name"], "idx": e_idx})
			turn_queue.append(allies[i])

func _advance_turn() -> void:
	if battle_over:
		return
	_refresh_status_labels()
	if _all_enemies_dead():
		_win_battle()
		return
	if GameState.player_hp <= 0.0:
		_lose_battle()
		return

	if turn_queue.is_empty():
		_build_turn_queue()
	current_actor = turn_queue.pop_front()

	if current_actor["kind"] == "enemy":
		var e_idx: int = current_actor["idx"]
		if e_idx >= enemies.size() or enemies[e_idx]["hp"] <= 0.0:
			_advance_turn()
			return
		actions_box.visible = false
		turn_label.text = "Turno do Inimigo: %s" % enemies[e_idx]["name"]
		await get_tree().create_timer(0.75).timeout
		_enemy_act(e_idx)
	else:
		actions_box.visible = true
		turn_label.text = "Seu Turno: %s" % current_actor["name"]
		_update_skill_buttons()

func _update_skill_buttons() -> void:
	var hb_idx: int = 0
	if current_actor["kind"] == "beast":
		hb_idx = current_actor["idx"]
	if hb_idx < GameState.active_herbbeasts.size():
		var skills: Array = GameState.active_herbbeasts[hb_idx]["skills"]
		skill1_btn.text = "%s [%s]" % [skills[0]["name"], skills[0]["rank"]] if skills.size() > 0 else "Skill 1"
		skill2_btn.text = "%s [%s]" % [skills[1]["name"], skills[1]["rank"]] if skills.size() > 1 else "Skill 2"

func _player_attack(dmg: float, label_name: String) -> void:
	var target_idx := _first_alive_enemy()
	if target_idx == -1:
		return
	enemies[target_idx]["hp"] = maxf(0.0, enemies[target_idx]["hp"] - dmg)
	log_label.text = "%s usou %s e causou %d de dano!" % [current_actor["name"], label_name, int(dmg)]
	_shake_rig(enemy_rigs[target_idx])
	_advance_turn()

func _use_skill(skill_slot: int) -> void:
	var hb_idx: int = current_actor["idx"] if current_actor["kind"] == "beast" else 0
	if hb_idx >= GameState.active_herbbeasts.size():
		_player_attack(24.0, "Golpe Selvagem")
		return
	var skills: Array = GameState.active_herbbeasts[hb_idx]["skills"]
	if skill_slot >= skills.size():
		return
	var sk: Dictionary = skills[skill_slot]
	var rank_bonus := GameState.RANKS.find(sk["rank"]) * 6.0
	_player_attack(float(sk["power"]) + rank_bonus, "%s (%s)" % [sk["name"], sk["rank"]])

func _use_sap_heal() -> void:
	if GameState.consume_item("sap_sacred", 1):
		GameState.player_hp = minf(GameState.player_max_hp, GameState.player_hp + 40.0)
		log_label.text = "Usou Seiva da Raiz da Árvore Sagrada (+40 HP)!"
		_advance_turn()
	else:
		log_label.text = "Sem Seiva no inventário!"

func _try_extract_dna() -> void:
	var target_idx := _first_alive_enemy()
	if target_idx == -1:
		return
	var e := enemies[target_idx]
	var hp_ratio: float = e["hp"] / e["max_hp"]
	if hp_ratio <= 0.45 or randf() < 0.35:
		var dna_drop: String = str(e.get("dna_drop", "dna_tiger"))
		var animal_id: String = dna_drop.trim_prefix("dna_")
		if animal_id == "coral":
			animal_id = "cobra_coral"
		GameState.add_item(dna_drop, e.get("dna_name", "DNA de Tigre"), "dna", 1, {"animal_id": animal_id, "rank": "A"})
		enemies[target_idx]["hp"] = 0.0
		log_label.text = "DNA extraído com sucesso de %s!" % e["name"]
	else:
		log_label.text = "Extração falhou! Enfraqueça mais o monstro."
	_advance_turn()

func _flee_battle() -> void:
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _enemy_act(e_idx: int) -> void:
	var dmg: float = enemies[e_idx]["atk"]
	GameState.player_hp = maxf(0.0, GameState.player_hp - dmg)
	log_label.text = "%s atacou e causou %d de dano!" % [enemies[e_idx]["name"], int(dmg)]
	_shake_rig(player_rig)
	_advance_turn()

func _win_battle() -> void:
	battle_over = true
	actions_box.visible = false
	for e in enemies:
		var dna_drop: String = str(e.get("dna_drop", "dna_tiger"))
		var animal_id: String = dna_drop.trim_prefix("dna_")
		if animal_id == "coral":
			animal_id = "cobra_coral"
		GameState.add_item(dna_drop, e.get("dna_name", "DNA Animal"), "dna", 1, {"animal_id": animal_id, "rank": "A"})
	var mut_logs := GameState.try_trigger_mutant_rank_ups()
	var msg := "Vitória! DNA coletado."
	if not mut_logs.is_empty():
		msg += " " + mut_logs[0]
	log_label.text = msg
	await get_tree().create_timer(1.6).timeout
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _lose_battle() -> void:
	battle_over = true
	GameState.player_hp = GameState.player_max_hp
	GameState.player_return_pos = Vector3(0, 0.5, 4)
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _first_alive_enemy() -> int:
	for i in range(enemies.size()):
		if enemies[i]["hp"] > 0.0:
			return i
	return -1

func _all_enemies_dead() -> bool:
	return _first_alive_enemy() == -1

func _shake_rig(rig: Node3D) -> void:
	if not rig:
		return
	var tw := create_tween()
	tw.tween_property(rig, "scale", Vector3(1.25, 0.78, 1.25), 0.08)
	tw.tween_property(rig, "scale", Vector3.ONE, 0.14)

func _refresh_status_labels() -> void:
	var etxt := ""
	for e in enemies:
		etxt += "%s: %d/%d HP   " % [e["name"], int(e["hp"]), int(e["max_hp"])]
	enemy_status_label.text = etxt
	var bnames := ""
	for hb in GameState.active_herbbeasts:
		bnames += " | %s (Lv.%d)" % [hb["name"], hb["level"]]
	ally_status_label.text = "Player: %d/%d HP%s" % [int(GameState.player_hp), int(GameState.player_max_hp), bnames]
