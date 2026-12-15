extends CanvasLayer

## Asset-driven HUD. Every background, border, bar and slot is a texture from
## assets/ui/ (forge2D kit); this script only positions nodes and binds state.
## D005: no StyleBoxFlat, no decorative ColorRect, no Polygon2D.

const THEME_PATH := "res://assets/ui/ui_theme.tres"
const UI_DIR := "res://assets/ui/"
const BAR_SIZE := Vector2(384.0, 32.0)
const SLOT_SIZE := Vector2(80.0, 80.0)
const PANEL_WIDTH := 360.0
const ICON_KEYS := [
	"icon_seed", "icon_sap", "icon_fertilizer", "icon_dna",
	"icon_crystal", "icon_sword", "icon_herbbeast", "icon_stealth",
]

var hp_fill: TextureProgressBar
var stam_fill: TextureProgressBar
var hp_value_label: Label
var stam_value_label: Label
var stealth_label: Label
var prompt_label: Label
var prompt_bg: TextureRect
var hotbar_slots_ui: Array[Control] = []
var side_panel: PanelContainer
var inv_list_box: VBoxContainer
var bed_box: VBoxContainer
var fusion_box: VBoxContainer
var use_crystal_check: CheckBox
var ui_root: Control

var _target_hp: float = 100.0
var _target_max_hp: float = 100.0
var _target_stam: float = 100.0
var _target_max_stam: float = 100.0
var _icon_cache: Dictionary = {}
var _slot_textures: Dictionary = {}


func _ready() -> void:
	add_to_group("hud")
	_load_icons()
	_load_slot_textures()
	_build_hud()
	GameState.inventory_changed.connect(_refresh_side_panel)
	GameState.cultivation_changed.connect(_refresh_side_panel)
	GameState.herbbeasts_changed.connect(_refresh_side_panel)
	_refresh_hotbar()
	_refresh_side_panel()


func _load_ui_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var tex := load(path)
		if tex is Texture2D:
			return tex
	var abs_path := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img:
			return ImageTexture.create_from_image(img)
	return null


func _load_icons() -> void:
	for key in ICON_KEYS:
		var tex := _load_ui_tex("%s%s.png" % [UI_DIR, key])
		if tex:
			_icon_cache[key] = tex


func _load_slot_textures() -> void:
	_slot_textures = {
		"normal": _load_ui_tex(UI_DIR + "slot_bg.png"),
		"hover": _load_ui_tex(UI_DIR + "slot_hover.png"),
		"selected": _load_ui_tex(UI_DIR + "slot_selected.png"),
		"disabled": _load_ui_tex(UI_DIR + "slot_disabled.png"),
	}


func _build_hud() -> void:
	ui_root = Control.new()
	ui_root.name = "UiRoot"
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.theme = load(THEME_PATH) as Theme
	add_child(ui_root)

	_build_status()
	_build_hotbar()
	_build_prompt()
	_build_side_panel()


func _build_status() -> void:
	var tl_box := VBoxContainer.new()
	tl_box.position = Vector2(26.0, 22.0)
	tl_box.add_theme_constant_override("separation", 8)
	ui_root.add_child(tl_box)

	hp_fill = _create_bar("hud_bar_hp_fill.png", "HP")
	stam_fill = _create_bar("hud_bar_stamina_fill.png", "ST")
	tl_box.add_child(hp_fill)
	tl_box.add_child(stam_fill)
	tl_box.add_child(_make_divider("divider_wide.png", 312.0, 8.0))

	stealth_label = Label.new()
	stealth_label.theme_type_variation = &"StatusLabel"
	stealth_label.text = "EXPLORANDO  |  SOM: 1.2m  |  [I] INVENTÁRIO  [F3] HITBOX"
	tl_box.add_child(stealth_label)


func _create_bar(fill_file: String, short_name: String) -> TextureProgressBar:
	var bar := TextureProgressBar.new()
	bar.custom_minimum_size = BAR_SIZE
	bar.size = BAR_SIZE
	bar.max_value = 100.0
	bar.value = 100.0
	bar.texture_under = _load_ui_tex(UI_DIR + "hud_bar_bg.png")
	bar.texture_progress = _load_ui_tex(UI_DIR + fill_file)
	bar.fill_mode = TextureProgressBar.FILL_LEFT_TO_RIGHT
	bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var value_label := Label.new()
	value_label.name = "Value"
	value_label.theme_type_variation = &"BarLabel"
	value_label.position = Vector2(14.0, 8.0)
	value_label.size = Vector2(250.0, 16.0)
	value_label.text = "%s  100 / 100" % short_name
	value_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(value_label)
	if short_name == "HP":
		hp_value_label = value_label
	else:
		stam_value_label = value_label
	return bar


func _build_hotbar() -> void:
	var hb_wrap := CenterContainer.new()
	hb_wrap.anchor_left = 0.0
	hb_wrap.anchor_right = 1.0
	hb_wrap.anchor_top = 1.0
	hb_wrap.anchor_bottom = 1.0
	hb_wrap.offset_top = -104.0
	hb_wrap.offset_bottom = -16.0
	hb_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(hb_wrap)

	var hb_outer := HBoxContainer.new()
	hb_outer.add_theme_constant_override("separation", 18)
	hb_outer.alignment = BoxContainer.ALIGNMENT_CENTER
	hb_wrap.add_child(hb_outer)
	hb_outer.add_child(_make_divider("divider_short.png", 96.0, 8.0))

	var hb_row := HBoxContainer.new()
	hb_row.add_theme_constant_override("separation", 12)
	hb_outer.add_child(hb_row)
	for i in range(4):
		var slot := _create_hotbar_slot(i)
		hb_row.add_child(slot)
		hotbar_slots_ui.append(slot)

	hb_outer.add_child(_make_divider("divider_short.png", 96.0, 8.0))


func _create_hotbar_slot(idx: int) -> Control:
	var slot := Control.new()
	slot.custom_minimum_size = SLOT_SIZE
	slot.size = SLOT_SIZE
	slot.mouse_filter = Control.MOUSE_FILTER_STOP

	var bg := TextureRect.new()
	bg.name = "BG"
	bg.texture = _slot_textures.get("normal")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(bg)

	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.position = Vector2(8.0, 8.0)
	icon.size = Vector2(64.0, 64.0)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(icon)

	var num := Label.new()
	num.name = "Num"
	num.theme_type_variation = &"TinyLabel"
	num.text = str(idx + 1)
	num.position = Vector2(5.0, 1.0)
	num.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(num)

	var count := Label.new()
	count.name = "Count"
	count.theme_type_variation = &"MutedLabel"
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	count.position = Vector2(40.0, 54.0)
	count.size = Vector2(34.0, 22.0)
	count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(count)

	slot.mouse_entered.connect(func() -> void: _on_slot_hover(idx, true))
	slot.mouse_exited.connect(func() -> void: _on_slot_hover(idx, false))
	slot.gui_input.connect(func(event: InputEvent) -> void: _on_slot_input(idx, event))
	return slot


func _on_slot_hover(idx: int, entered: bool) -> void:
	if idx == GameState.selected_hotbar_slot:
		return
	var bg := hotbar_slots_ui[idx].get_node("BG") as TextureRect
	bg.texture = _slot_textures.get("hover" if entered else "normal")


func _on_slot_input(idx: int, event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton
	if mouse and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
		GameState.selected_hotbar_slot = idx
		_refresh_hotbar()


func _build_prompt() -> void:
	prompt_bg = TextureRect.new()
	prompt_bg.name = "Prompt"
	prompt_bg.texture = _load_ui_tex(UI_DIR + "prompt_bg.png")
	prompt_bg.anchor_left = 0.5
	prompt_bg.anchor_right = 0.5
	prompt_bg.anchor_top = 1.0
	prompt_bg.anchor_bottom = 1.0
	prompt_bg.offset_left = -192.0
	prompt_bg.offset_right = 192.0
	prompt_bg.offset_top = -160.0
	prompt_bg.offset_bottom = -112.0
	prompt_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	prompt_bg.stretch_mode = TextureRect.STRETCH_SCALE
	prompt_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prompt_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_bg.visible = false
	ui_root.add_child(prompt_bg)

	prompt_label = Label.new()
	prompt_label.theme_type_variation = &"PromptLabel"
	prompt_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_bg.add_child(prompt_label)


func _build_side_panel() -> void:
	side_panel = PanelContainer.new()
	side_panel.anchor_left = 1.0
	side_panel.anchor_right = 1.0
	side_panel.anchor_top = 0.0
	side_panel.anchor_bottom = 1.0
	side_panel.offset_left = -18.0 - PANEL_WIDTH
	side_panel.offset_right = -18.0
	side_panel.offset_top = 22.0
	side_panel.offset_bottom = -22.0
	side_panel.visible = false
	ui_root.add_child(side_panel)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side_panel.add_child(scroll)

	var svbox := VBoxContainer.new()
	svbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	svbox.add_theme_constant_override("separation", 10)
	scroll.add_child(svbox)

	var title_inv := Label.new()
	title_inv.text = "INVENTÁRIO"
	title_inv.theme_type_variation = &"HeaderLabel"
	svbox.add_child(title_inv)
	svbox.add_child(_make_divider("divider_wide.png", 312.0, 8.0))

	inv_list_box = VBoxContainer.new()
	inv_list_box.add_theme_constant_override("separation", 6)
	svbox.add_child(inv_list_box)

	svbox.add_child(_make_divider("divider_wide.png", 312.0, 8.0))
	var title_bed := Label.new()
	title_bed.text = "CAMA DE CULTIVO (CAVERNA)"
	title_bed.theme_type_variation = &"TealLabel"
	svbox.add_child(title_bed)

	bed_box = VBoxContainer.new()
	bed_box.add_theme_constant_override("separation", 6)
	svbox.add_child(bed_box)

	svbox.add_child(_make_divider("divider_wide.png", 312.0, 8.0))
	var title_fus := Label.new()
	title_fus.text = "HERBBEASTS & FUSÃO DE DNA"
	title_fus.theme_type_variation = &"RustLabel"
	svbox.add_child(title_fus)

	use_crystal_check = CheckBox.new()
	use_crystal_check.theme_type_variation = &"UiCheckBox"
	use_crystal_check.text = "Usar Cristal de Ressonância (trava 1 skill)"
	use_crystal_check.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	use_crystal_check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	svbox.add_child(use_crystal_check)

	fusion_box = VBoxContainer.new()
	fusion_box.add_theme_constant_override("separation", 6)
	svbox.add_child(fusion_box)


func _make_divider(file: String, width: float, height: float) -> TextureRect:
	var divider := TextureRect.new()
	divider.texture = _load_ui_tex(UI_DIR + file)
	divider.custom_minimum_size = Vector2(width, height)
	divider.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	divider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	divider.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	divider.stretch_mode = TextureRect.STRETCH_SCALE
	divider.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return divider


func _process(delta: float) -> void:
	hp_fill.max_value = _target_max_hp
	hp_fill.value = lerpf(hp_fill.value, _target_hp, delta * 8.0)
	stam_fill.max_value = _target_max_stam
	stam_fill.value = lerpf(stam_fill.value, _target_stam, delta * 10.0)
	if hp_value_label:
		hp_value_label.text = "HP  %d / %d" % [int(round(hp_fill.value)), int(round(_target_max_hp))]
	if stam_value_label:
		stam_value_label.text = "ST  %d / %d" % [int(round(stam_fill.value)), int(round(_target_max_stam))]

	if Input.is_action_just_pressed("toggle_inventory"):
		side_panel.visible = not side_panel.visible
		_refresh_side_panel()

	for i in range(4):
		if Input.is_key_pressed(KEY_1 + i):
			if GameState.selected_hotbar_slot != i:
				GameState.selected_hotbar_slot = i
				_refresh_hotbar()


func update_stats(hp: float, max_hp: float, stam: float, max_stam: float, noise_r: float, stealth: bool) -> void:
	_target_hp = hp
	_target_max_hp = max_hp
	_target_stam = stam
	_target_max_stam = max_stam
	var mode_txt := "STEALTH" if stealth else ("CORRENDO" if noise_r > 6.5 else "EXPLORANDO")
	stealth_label.text = "%s  |  SOM: %.1fm  |  [I] INVENTÁRIO  [F3] HITBOX" % [mode_txt, noise_r]


func set_interact_prompt(txt: String) -> void:
	prompt_label.text = txt
	prompt_bg.visible = not txt.is_empty()


func open_inventory_panel(open: bool) -> void:
	side_panel.visible = open
	if open:
		_refresh_side_panel()


func _refresh_hotbar() -> void:
	for i in range(4):
		var slot := hotbar_slots_ui[i]
		var bg := slot.get_node("BG") as TextureRect
		var icon_rect := slot.get_node("Icon") as TextureRect
		var count_lbl := slot.get_node("Count") as Label
		var state := "selected" if i == GameState.selected_hotbar_slot else "normal"
		bg.texture = _slot_textures.get(state)
		if i < GameState.inventory.size():
			var item: Dictionary = GameState.inventory[i]
			icon_rect.texture = _icon_cache.get(item.get("icon", "icon_seed"), null)
			count_lbl.text = str(item["count"])
		else:
			icon_rect.texture = null
			count_lbl.text = ""


func _refresh_side_panel() -> void:
	_refresh_hotbar()
	_clear_box(inv_list_box)
	_clear_box(bed_box)
	_clear_box(fusion_box)

	for item in GameState.inventory:
		inv_list_box.add_child(_make_inventory_row(item))

	for i in range(GameState.cultivation_beds.size()):
		var bed: Dictionary = GameState.cultivation_beds[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		if not bed["occupied"]:
			row.add_child(_mini_btn("Cama %d: Jaca" % (i + 1), func() -> void: GameState.plant_seed_in_bed(i, "seed_jaca")))
			row.add_child(_mini_btn("Morango", func() -> void: GameState.plant_seed_in_bed(i, "seed_strawberry")))
		elif bed["stage"] < 3:
			row.add_child(_mini_btn("Cama %d: Nv.%d  Regar+Adubo" % [i + 1, bed["stage"]], func() -> void: GameState.care_for_bed(i, true, true)))
		else:
			row.add_child(_mini_btn("Colher %s Nv.3!" % bed["plant_id"], func() -> void: GameState.harvest_bed_to_herbbeast(i), true))
		bed_box.add_child(row)

	for i in range(GameState.active_herbbeasts.size()):
		var hb: Dictionary = GameState.active_herbbeasts[i]
		var lbl := Label.new()
		var skills_txt := ""
		for skill in hb["skills"]:
			skills_txt += "%s[%s] " % [skill["name"], skill["rank"]]
		lbl.text = "%s (Nv.%d)  %s" % [hb["name"], hb["level"], skills_txt]
		lbl.theme_type_variation = &"GoodLabel"
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		fusion_box.add_child(lbl)

		if hb["level"] >= 3:
			var frow := HFlowContainer.new()
			frow.add_theme_constant_override("h_separation", 6)
			frow.add_theme_constant_override("v_separation", 4)
			for item in GameState.inventory:
				if item.get("type", "") != "dna" or int(item.get("count", 0)) <= 0:
					continue
				var dna_id: String = item["id"]
				var short_name: String = str(item["name"]).replace("DNA de ", "").replace("DNA ", "")
				frow.add_child(_dna_fuse_button(i, dna_id, short_name))
			fusion_box.add_child(frow)

	if GameState.active_herbbeasts.size() >= 2:
		fusion_box.add_child(_mini_btn("Fundir HerbBeast 1 + HerbBeast 2",
			func() -> void: GameState.fuse_two_herbbeasts(0, 1, use_crystal_check.button_pressed), true))


func _make_inventory_row(item: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)

	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(32.0, 32.0)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.texture = _icon_cache.get(item.get("icon", "icon_seed"), null)
	row.add_child(icon)

	var name_label := Label.new()
	name_label.text = str(item["name"])
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)

	var count_label := Label.new()
	count_label.theme_type_variation = &"MutedLabel"
	count_label.text = "x%d" % int(item["count"])
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(count_label)
	return row


func _dna_fuse_button(index: int, dna_id: String, short_name: String) -> Button:
	return _mini_btn("+ DNA " + short_name, func() -> void:
		GameState.fuse_herbbeast_with_dna(index, dna_id, use_crystal_check.button_pressed))

func _mini_btn(txt: String, cb: Callable, accent: bool = false) -> Button:
	var button := Button.new()
	button.text = txt
	button.custom_minimum_size = Vector2(0.0, 38.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.clip_text = true
	if accent:
		button.theme_type_variation = &"AccentButton"
	button.pressed.connect(cb)
	return button


func _clear_box(box: VBoxContainer) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
