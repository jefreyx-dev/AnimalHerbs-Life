extends Node3D

## Builds the 3D top-down blockout world with ultra-realistic lighting (Godot 4.7.2 Forward+),
## Crystal Cave base, Forest ShakeTrees, City Ruins, Polluted Lake, SmallMob, and GiantMob.

const PlayerScript = preload("res://scripts/Player.gd")
const EncounterZoneScript = preload("res://scripts/EncounterZone.gd")
const InteractableScript = preload("res://scripts/InteractableItem.gd")
const ShakeTreeScript = preload("res://scripts/ShakeTree.gd")
const SmallMobScript = preload("res://scripts/SmallMob.gd")
const GiantMobScript = preload("res://scripts/GiantMob.gd")
const CharacterCreationScript = preload("res://scripts/CharacterCreation.gd")
const MapaRuinasScene = preload("res://scenes/MapaRuinas.tscn")

const AUTOSHOT_DIR := "user://prints"

var player: CharacterBody3D
var cam: Camera3D
var cam_yaw: float = 0.0
var cam_pitch: float = -0.18
var _current_cam_pos: Vector3 = Vector3.ZERO
var _current_look_at: Vector3 = Vector3.ZERO
var hud: CanvasLayer
var character_creation
var preview_cam: Camera3D
var preview_light: OmniLight3D
var _debug_hitboxes_were_visible := false
var _mapa_ruinas: Node3D

## Blockout materials are shared per (albedo, roughness) so the world uses a
## handful of materials instead of one per mesh.
var _blockout_materials: Dictionary = {}

func _ready() -> void:
	# MSAA está off por custo; FXAA reduz o serrilhado que sobra no 3D.
	get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	print("MAINWORLD READY")
	_setup_ultra_realistic_lighting()
	_build_ground_and_zones()
	_spawn_player_and_camera()
	_spawn_entities()
	_attach_hud()
	if not GameState.character_created:
		_open_character_creation()
	if FileAccess.file_exists("res://autoshot.flag"):
		_run_auto_screenshots()

func _save_screenshot(img: Image, file_name: String) -> void:
	if img == null:
		print("AUTOSHOT: sem imagem para ", file_name)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(AUTOSHOT_DIR))
	var path := AUTOSHOT_DIR.path_join(file_name)
	print("AUTOSHOT: save ", path, " -> ", img.save_png(path))

func _run_auto_screenshots() -> void:
	print("AUTOSHOT: waiting 2.0s")
	await get_tree().create_timer(2.0).timeout
	if character_creation != null:
		_save_screenshot(get_viewport().get_texture().get_image(), "00_character_creation.png")
		character_creation.confirm()
		await get_tree().create_timer(0.6).timeout
	_save_screenshot(get_viewport().get_texture().get_image(), "01_exploration_topdown.png")
	if hud and hud.has_method("open_inventory_panel"):
		hud.open_inventory_panel(true)
	await get_tree().create_timer(0.5).timeout
	_save_screenshot(get_viewport().get_texture().get_image(), "02_exploration_inventory.png")
	GameState.battle_context = {
		"active": true,
		"enemies": [{"name": "Colosso Tigre-Raiz Zumbi", "max_hp": 280.0, "hp": 196.0, "atk": 22.0, "dna_drop": "dna_coral", "dna_name": "DNA de Cobra Coral"}],
		"surprise_turn": true,
		"surprise_damage_ratio": 0.30,
		"source_mob_id": "colosso_tigre"
	}
	get_tree().change_scene_to_file("res://scenes/TurnBattle.tscn")

func _load_glb(res_path: String) -> Node3D:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var abs_p := ProjectSettings.globalize_path(res_path)
	if doc.append_from_file(abs_p, state) == OK:
		return doc.generate_scene(state) as Node3D
	return null

func _setup_ultra_realistic_lighting() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.18, 0.24, 0.34)
	sky_mat.sky_horizon_color = Color(0.68, 0.52, 0.36)
	sky_mat.ground_bottom_color = Color(0.12, 0.11, 0.10)
	sky.sky_material = sky_mat
	env.sky = sky

	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.08
	env.ssao_enabled = false
	env.ssao_radius = 1.8
	env.ssao_intensity = 1.6
	# Desligados para testar custo/look (GI dinâmico é o maior custo de tela cheia).
	env.ssil_enabled = false
	env.sdfgi_enabled = false
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.18
	env.fog_enabled = true
	env.fog_light_color = Color(0.58, 0.48, 0.36)
	env.fog_density = 0.0015
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.86, 0.68)
	sun.light_energy = 2.1
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.rotation_degrees = Vector3(-48.0, 38.0, 0.0)
	add_child(sun)

func _get_blockout_material(albedo: Color, roughness: float) -> StandardMaterial3D:
	var key := "%s/%.2f" % [albedo.to_html(), roughness]
	if not _blockout_materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = albedo
		mat.roughness = roughness
		_blockout_materials[key] = mat
	return _blockout_materials[key]

func _pos_no_terreno(pos: Vector3, folga_y: float = 0.0) -> Vector3:
	if _mapa_ruinas == null or not _mapa_ruinas.has_method("cota_em"):
		return pos
	return Vector3(pos.x, _mapa_ruinas.cota_em(pos.x, pos.z) + folga_y, pos.z)

func _build_ground_and_zones() -> void:
	_mapa_ruinas = MapaRuinasScene.instantiate()
	_mapa_ruinas.incluir_ambiente_proprio = false
	add_child(_mapa_ruinas)

	# Zonas de encontro alinhadas a planta das Ruinas do Aqueduto (Lagoa e Mata Sul)
	var lake := EncounterZoneScript.new()
	lake.zone_name = "Lagoa dos Lírios"
	lake.zone_color = Color(0.25, 0.62, 0.22, 0.72)
	lake.position = _pos_no_terreno(Vector3(22.0, 0.0, 11.0), 0.08)
	add_child(lake)

	var grass := EncounterZoneScript.new()
	grass.zone_name = "Mata Alta Mutante"
	grass.zone_color = Color(0.38, 0.48, 0.16, 0.78)
	grass.position = _pos_no_terreno(Vector3(-8.0, 0.0, 12.0), 0.08)
	add_child(grass)

func _spawn_player_and_camera() -> void:
	player = PlayerScript.new()
	var spawn_pos := GameState.player_return_pos
	if _mapa_ruinas != null and _mapa_ruinas.has_method("cota_em"):
		spawn_pos.y = maxf(spawn_pos.y, _mapa_ruinas.cota_em(spawn_pos.x, spawn_pos.z) + 0.15)
	player.position = spawn_pos
	add_child(player)

	# 3rd-Person Camera (matching reference: behind & slightly above player, FOV 55°)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = 55.0
	_current_cam_pos = player.position + Vector3(0.0, 2.1, 4.0)
	_current_look_at = player.position + Vector3(0.0, 1.5, -6.0)
	cam.position = _current_cam_pos
	add_child(cam)
	cam.look_at(_current_look_at, Vector3.UP)
	cam.make_current()
	if GameState.character_created and not FileAccess.file_exists("res://autoshot.flag"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _spawn_entities() -> void:
	# Cultivation Bed inside Cave
	var bed := InteractableScript.new()
	bed.is_cultivation_bed = true
	bed.position = _pos_no_terreno(Vector3(-12.0, 0.0, -10.0))
	add_child(bed)

	# Dungeon Portal inside Cave
	var portal := InteractableScript.new()
	portal.is_dungeon_portal = true
	portal.item_type = "sap"
	portal.position = _pos_no_terreno(Vector3(-15.0, 0.0, -11.5))
	add_child(portal)

	# Ground items
	var items_data := [
		["sap_sacred", "Seiva da Raiz da Árvore Sagrada", "sap", Vector3(-3.2, 0.0, 2.5)],
		["seed_jaca", "Semente de Jaca-Pau", "seed", Vector3(2.8, 0.0, 5.2)],
		["dung_beast", "Cocô de Besta (Adubo)", "dung", Vector3(4.5, 0.0, 2.2)],
		["resonance_crystal", "Cristal de Ressonância", "crystal", Vector3(-4.5, 0.0, 6.5)],
	]
	for d in items_data:
		var it := InteractableScript.new()
		it.item_id = d[0]
		it.item_name = d[1]
		it.item_type = d[2]
		it.position = _pos_no_terreno(d[3])
		add_child(it)

	# ShakeTrees
	for tpos in [Vector3(-4.5, 0, 1.2), Vector3(-2.0, 0, 7.2), Vector3(4.8, 0, 0.2), Vector3(5.5, 0, 6.2), Vector3(-7.0, 0, 4.5)]:
		var tree := ShakeTreeScript.new()
		tree.position = _pos_no_terreno(tpos)
		add_child(tree)

	# Small Mobs (Hack'n Slash <= 2.5x). A primeira leva cobre as quatro
	# silhuetas em zonas diferentes para validar leitura top-down e cel shading.
	var small_mobs := [
		["zombie_hound", "Cão Zumbi", Vector3(4.5, 0.0, 4.2)],
		["zombie_rabbit", "Coelho Zumbi", Vector3(7.0, 0.0, -3.5)],
		["moss_wolf", "Lobo de Musgo", Vector3(-8.0, 0.0, 12.0)],
		["zombie_spider", "Aranha Zumbi", Vector3(12.0, 0.0, -8.0)],
		["cao_raivoso", "Cão Raivoso", Vector3(2.0, 0.0, -6.0)],
		["galo", "Galo Zumbi", Vector3(-6.0, 0.0, -9.0)],
		["rato", "Rato Zumbi", Vector3(9.0, 0.0, 7.0)],
	]
	var mob_stats := {
		"cao_raivoso": [110.0, 16.0, "dna_cao", "DNA de Cão Raivoso"],
		"galo": [75.0, 11.0, "dna_galo", "DNA de Galo"],
		"rato": [55.0, 8.0, "dna_rato", "DNA de Rato"],
	}
	for entry in small_mobs:
		var smob := SmallMobScript.new()
		smob.enemy_id = str(entry[0])
		smob.mob_name = str(entry[1])
		smob.position = _pos_no_terreno(entry[2])
		if mob_stats.has(smob.enemy_id):
			var stats: Array = mob_stats[smob.enemy_id]
			smob.max_hp = float(stats[0])
			smob.attack_damage = float(stats[1])
			smob.dna_drop = str(stats[2])
			smob.dna_name = str(stats[3])
		add_child(smob)

	# Giant Mob (Turn-Based > 2.5x)
	var gmob := GiantMobScript.new()
	gmob.position = _pos_no_terreno(Vector3(13.0, 0.0, 12.0))
	add_child(gmob)

	# Chefes rigados no Blender (GLB com seis clipes cada).
	var bosses := [
		["javali_anciao", "Javali Cogumelo Ancião", 420.0, 26.0, "dna_javali", "DNA de Javali", Vector3(-20.0, 0.0, 17.0)],
		["avestruz", "Avestruz Herbívoro", 260.0, 20.0, "dna_avestruz", "DNA de Avestruz", Vector3(18.0, 0.0, -16.0)],
		["cervo", "Cervo-Ancião", 300.0, 22.0, "dna_cervo", "DNA de Cervo", Vector3(-16.0, 0.0, -18.0)],
		["elefante", "Elefante do Pântano", 380.0, 28.0, "dna_elefante", "DNA de Elefante", Vector3(22.0, 0.0, 6.0)],
		["iena", "Hiena Florida", 240.0, 21.0, "dna_iena", "DNA de Hiena", Vector3(-10.0, 0.0, 20.0)],
		["minhocucu", "Minhocuçu Devorador", 320.0, 24.0, "dna_minhocucu", "DNA de Minhocuçu", Vector3(0.0, 0.0, 22.0)],
	]
	for data in bosses:
		var boss := GiantMobScript.new()
		boss.mob_id = str(data[0])
		boss.mob_name = str(data[1])
		boss.max_hp = float(data[2])
		boss.atk = float(data[3])
		boss.dna_drop = str(data[4])
		boss.dna_name = str(data[5])
		boss.position = _pos_no_terreno(data[6])
		add_child(boss)

func _attach_hud() -> void:
	var hud_scene := load("res://scenes/HUD.tscn") as PackedScene
	if hud_scene:
		hud = hud_scene.instantiate()
		add_child(hud)
		player.stats_changed.connect(hud.update_stats)
		player.interact_prompt_changed.connect(hud.set_interact_prompt)
		player.lock_target_changed.connect(hud.set_lock_target)

func _open_character_creation() -> void:
	if player == null:
		return
	player.set_physics_process(false)
	if player.sound_ring:
		player.sound_ring.visible = false
	if player.companion_rig and is_instance_valid(player.companion_rig):
		player.companion_rig.visible = false
	_debug_hitboxes_were_visible = GameState.debug_hitboxes_visible
	if _debug_hitboxes_were_visible:
		GameState.toggle_debug_hitboxes()
	if hud:
		hud.visible = false

	preview_cam = Camera3D.new()
	preview_cam.name = "CreationCamera"
	preview_cam.fov = 35.0
	add_child(preview_cam)
	preview_cam.global_position = player.global_position + Vector3(0.0, 1.35, 4.2)
	preview_cam.look_at(player.global_position + Vector3(-1.2, 0.95, 0.0))
	preview_cam.make_current()

	# Luz de prévia: o spawn pode cair na sombra da copa, e a criação precisa
	# mostrar o cel shading com o personagem legível.
	preview_light = OmniLight3D.new()
	preview_light.name = "CreationLight"
	preview_light.light_color = Color(1.0, 0.93, 0.86)
	preview_light.light_energy = 1.0
	preview_light.omni_range = 6.0
	preview_light.shadow_enabled = false
	add_child(preview_light)
	preview_light.global_position = player.global_position + Vector3(1.6, 2.4, 2.2)

	character_creation = CharacterCreationScript.new()
	add_child(character_creation)
	character_creation.setup(player)
	character_creation.confirmed.connect(_on_character_confirmed)


func _on_character_confirmed(gender: String, height: float, build: float,
		hair_color: Color, character: String) -> void:
	if player and player.has_method("apply_appearance"):
		player.apply_appearance(gender, height, build, hair_color, character)
	_close_character_creation()


func _close_character_creation() -> void:
	if character_creation != null:
		character_creation.queue_free()
		character_creation = null
	if preview_cam != null:
		preview_cam.queue_free()
		preview_cam = null
	if preview_light != null:
		preview_light.queue_free()
		preview_light = null
	if cam:
		cam.make_current()
	if hud:
		hud.visible = true
	if not FileAccess.file_exists("res://autoshot.flag"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if _debug_hitboxes_were_visible and not GameState.debug_hitboxes_visible:
		GameState.toggle_debug_hitboxes()
	if player:
		if player.sound_ring:
			player.sound_ring.visible = true
		if player.companion_rig and is_instance_valid(player.companion_rig):
			player.companion_rig.visible = true
		player.set_physics_process(true)


func _unhandled_input(event: InputEvent) -> void:
	if character_creation != null:
		return
	var inv_open: bool = hud != null and hud.get("side_panel") != null and hud.side_panel.visible
	if event is InputEventMouseMotion and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or (not inv_open and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT))):
		if player == null or player.locked_target == null:
			cam_yaw -= event.relative.x * 0.0032
			cam_pitch = clampf(cam_pitch - event.relative.y * 0.0028, -0.75, 0.35)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	if not (player and cam) or character_creation != null:
		return
	var inv_open: bool = hud != null and hud.get("side_panel") != null and hud.side_panel.visible
	if not FileAccess.file_exists("res://autoshot.flag"):
		var desired_mode := Input.MOUSE_MODE_VISIBLE if inv_open else Input.MOUSE_MODE_CAPTURED
		if Input.mouse_mode != desired_mode and not Input.is_key_pressed(KEY_ESCAPE):
			Input.mouse_mode = desired_mode

	var target_cam_pos: Vector3
	var target_look: Vector3
	var target_fov: float = 55.0

	var locked: Node3D = player.locked_target
	if locked != null and is_instance_valid(locked):
		var to_enemy := locked.global_position - player.global_position
		var dist := to_enemy.length()
		var flat_dir := Vector3(to_enemy.x, 0.0, to_enemy.z).normalized()
		if flat_dir.length() > 0.01:
			cam_yaw = lerp_angle(cam_yaw, atan2(-flat_dir.x, -flat_dir.z), delta * 9.0)
		var right_vec := Vector3(cos(cam_yaw), 0.0, -sin(cam_yaw))
		var back_vec := Vector3(sin(cam_yaw), 0.0, cos(cam_yaw))

		var far_t := clampf((dist - 5.5) / 10.0, 0.0, 1.0)
		var back_dist := lerpf(3.5, 2.6, far_t)
		var cam_height := lerpf(1.48, 1.75, far_t)
		target_fov = lerpf(56.0, 80.0, far_t)

		target_cam_pos = player.global_position + back_vec * back_dist - right_vec * 1.05 + Vector3(0.0, cam_height, 0.0)
		target_look = locked.global_position + Vector3(0.0, lerpf(2.25, 2.1, far_t), 0.0)
	else:
		var rot_basis := Basis(Vector3.UP, cam_yaw) * Basis(Vector3.RIGHT, cam_pitch)
		var offset := rot_basis * Vector3(0.0, 0.0, 4.0)
		target_cam_pos = player.global_position + Vector3(0.0, 2.05, 0.0) + offset
		var look_dir := rot_basis * Vector3(0.0, 0.0, -10.0)
		target_look = player.global_position + Vector3(0.0, 1.55, 0.0) + look_dir

	player.camera_yaw = cam_yaw
	if player.camera_shake > 0.0:
		target_cam_pos += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * player.camera_shake

	var cam_pivot := player.global_position + Vector3(0.0, 1.5, 0.0)
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(cam_pivot, target_cam_pos)
	query.exclude = [player.get_rid()]
	var hit := space.intersect_ray(query)
	if not hit.is_empty():
		target_cam_pos = hit["position"] + hit["normal"] * 0.35

	_current_cam_pos = _current_cam_pos.lerp(target_cam_pos, delta * 10.0)
	_current_look_at = _current_look_at.lerp(target_look, delta * 12.0)
	cam.fov = lerpf(cam.fov, target_fov, delta * 7.5)
	cam.global_position = _current_cam_pos
	cam.look_at(_current_look_at, Vector3.UP)
