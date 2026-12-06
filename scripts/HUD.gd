extends CanvasLayer

## Dark minimalist flat HUD (Tech-Organic Angular, Opção A) with NO outlines:
## - Top-left sloped HP (red) & Stamina (green) bars with smooth interpolation
## - Bottom-center 4-slot hotbar
## - Side-framed Inventory + Cultivation Bed + Jade Cocoon-style DNA Fusion panel

var hp_fill: TextureProgressBar
var stam_fill: TextureProgressBar
var stealth_label: Label
var prompt_label: Label
var hotbar_slots_ui: Array[Control] = []
var side_panel: PanelContainer
var inv_list_box: VBoxContainer
var bed_box: VBoxContainer
var fusion_box: VBoxContainer
var use_crystal_check: CheckBox

var _target_hp: float = 100.0
var _target_max_hp: float = 100.0
var _target_stam: float = 100.0
var _target_max_stam: float = 100.0
var _icon_cache: Dictionary = {}

func _ready() -> void:
	add_to_group("hud")
	_load_icons()
	_build_hud()
	GameState.inventory_changed.connect(_refresh_side_panel)
	GameState.cultivation_changed.connect(_refresh_side_panel)
	GameState.herbbeasts_changed.connect(_refresh_side_panel)
	_refresh_hotbar()
	_refresh_side_panel()

func _load_ui_tex(p: String) -> Texture2D:
	if ResourceLoader.exists(p):
		var tex := load(p)
		if tex is Texture2D:
			return tex
	var abs_p := ProjectSettings.globalize_path(p)
	if FileAccess.file_exists(abs_p):
		var img := Image.load_from_file(abs_p)
		if img:
			return ImageTexture.create_from_image(img)
	return null

func _load_icons() -> void:
	for k in ["icon_seed", "icon_sap", "icon_fertilizer", "icon_dna", "icon_crystal", "icon_sword", "icon_herbbeast", "icon_stealth"]:
		var t := _load_ui_tex("res://assets/ui/%s.png" % k)
		if t:
			_icon_cache[k] = t

func _build_hud() -> void:
	var font_path := "res://assets/ui/font_ui.ttf"
	var ui_font: Font = load(font_path) if ResourceLoader.exists(font_path) else null

	# Top-left Sloped Status Bars
	var tl_box := VBoxContainer.new()
	tl_box.position = Vector2(26, 22)
	tl_box.add_theme_constant_override("separation", 8)
	add_child(tl_box)

	hp_fill = _create_sloped_bar("res://assets/ui/hud_bar_bg.png", "res://assets/ui/hud_bar_hp_fill.png", Color(0.88, 0.24, 0.24))
	stam_fill = _create_sloped_bar("res://assets/ui/hud_bar_bg.png", "res://assets/ui/hud_bar_stamina_fill.png", Color(0.20, 0.78, 0.41))
	tl_box.add_child(hp_fill)
	tl_box.add_child(stam_fill)

	stealth_label = Label.new()
	stealth_label.text = "SOM: 1.2m  |  [C] STEALTH  [F3] HITBOX"
	stealth_label.add_theme_color_override("font_color", Color(0.92, 0.94, 0.96, 0.9))
	stealth_label.add_theme_font_size_override("font_size", 13)
	if ui_font:
		stealth_label.add_theme_font_override("font", ui_font)
	tl_box.add_child(_make_angular_divider(310, 5, Color(0.55, 0.62, 0.74, 0.72)))
	tl_box.add_child(stealth_label)

	# Bottom-center 4-slot Hotbar flanked by single-line angular wing dividers
	var hb_wrap := CenterContainer.new()
	hb_wrap.anchor_top = 1.0
	hb_wrap.anchor_bottom = 1.0
	hb_wrap.anchor_left = 0.0
	hb_wrap.anchor_right = 1.0
	hb_wrap.offset_top = -98
	hb_wrap.offset_bottom = -20
	add_child(hb_wrap)

	var hb_outer := HBoxContainer.new()
	hb_outer.add_theme_constant_override("separation", 18)
	hb_outer.alignment = BoxContainer.ALIGNMENT_CENTER
	hb_wrap.add_child(hb_outer)

	hb_outer.add_child(_make_angular_divider(90, 6, Color(0.55, 0.62, 0.74, 0.75)))

	var hb_row := HBoxContainer.new()
	hb_row.add_theme_constant_override("separation", 12)
	hb_outer.add_child(hb_row)

	for i in range(4):
		var slot := _create_hotbar_slot(i)
		hb_row.add_child(slot)
		hotbar_slots_ui.append(slot)

	hb_outer.add_child(_make_angular_divider(90, 6, Color(0.55, 0.62, 0.74, 0.75)))

	# Interaction Prompt
	prompt_label = Label.new()
	prompt_label.anchor_top = 1.0
	prompt_label.anchor_bottom = 1.0
	prompt_label.anchor_left = 0.5
	prompt_label.anchor_right = 0.5
	prompt_label.offset_left = -220
	prompt_label.offset_right = 220
	prompt_label.offset_top = -140
	prompt_label.offset_bottom = -112
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_color_override("font_color", Color.WHITE)
	add_child(prompt_label)

	# Side-framed Flat Dark Inventory & Cultivation/Fusion Panel (Right)
	side_panel = PanelContainer.new()
	side_panel.anchor_left = 1.0
	side_panel.anchor_right = 1.0
	side_panel.anchor_top = 0.0
	side_panel.anchor_bottom = 1.0
	side_panel.offset_left = -360
	side_panel.offset_right = -18
	side_panel.offset_top = 22
	side_panel.offset_bottom = -22
	var pstyle := StyleBoxFlat.new()
	pstyle.bg_color = Color(0.06, 0.07, 0.09, 0.88)
	pstyle.content_margin_left = 16
	pstyle.content_margin_right = 16
	pstyle.content_margin_top = 16
	pstyle.content_margin_bottom = 16
	side_panel.add_theme_stylebox_override("panel", pstyle)
	side_panel.visible = false
	add_child(side_panel)

	var scroll := ScrollContainer.new()
	side_panel.add_child(scroll)
	var svbox := VBoxContainer.new()
	svbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	svbox.add_theme_constant_override("separation", 10)
	scroll.add_child(svbox)

	var title_inv := Label.new()
	title_inv.text = "INVENTÁRIO"
	title_inv.add_theme_color_override("font_color", Color.WHITE)
	svbox.add_child(title_inv)
	svbox.add_child(_make_angular_divider(300, 5, Color(0.55, 0.62, 0.74, 0.72)))
	inv_list_box = VBoxContainer.new()
	inv_list_box.add_theme_constant_override("separation", 4)
	svbox.add_child(inv_list_box)

	svbox.add_child(_make_angular_divider(300, 5, Color(0.45, 0.78, 0.62, 0.72)))
	var title_bed := Label.new()
	title_bed.text = "CAMA DE CULTIVO (CAVERNA)"
	title_bed.add_theme_color_override("font_color", Color(0.45, 0.92, 0.72))
	svbox.add_child(title_bed)
	bed_box = VBoxContainer.new()
	bed_box.add_theme_constant_override("separation", 6)
	svbox.add_child(bed_box)

	svbox.add_child(_make_angular_divider(300, 5, Color(0.85, 0.65, 0.35, 0.72)))
	var title_fus := Label.new()
	title_fus.text = "HERBBEASTS & FUSÃO DE DNA"
	title_fus.add_theme_color_override("font_color", Color(0.95, 0.72, 0.35))
	svbox.add_child(title_fus)

	use_crystal_check = CheckBox.new()
	use_crystal_check.text = "Usar Cristal de Ressonância (trava 1 skill)"
	use_crystal_check.add_theme_color_override("font_color", Color.WHITE)
	svbox.add_child(use_crystal_check)

	fusion_box = VBoxContainer.new()
	fusion_box.add_theme_constant_override("separation", 6)
	svbox.add_child(fusion_box)

func _make_angular_divider(width: float, height: float, col: Color) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(width, height)
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var poly := Polygon2D.new()
	var skew := height * 1.1
	poly.polygon = PackedVector2Array([
		Vector2(skew, 0.0),
		Vector2(width, 0.0),
		Vector2(width - skew, height),
		Vector2(0.0, height),
	])
	poly.color = col
	holder.add_child(poly)
	return holder

func _create_sloped_bar(bg_path: String, fill_path: String, fallback_col: Color) -> TextureProgressBar:
	var bar := TextureProgressBar.new()
	bar.custom_minimum_size = Vector2(310, 26)
	bar.nine_patch_stretch = true
	bar.max_value = 100.0
	bar.value = 100.0
	var bg_tex := _load_ui_tex(bg_path)
	var fill_tex := _load_ui_tex(fill_path)
	if bg_tex:
		bar.texture_under = bg_tex
	if fill_tex:
		bar.texture_progress = fill_tex
	else:
		bar.tint_progress = fallback_col
	return bar

func _create_hotbar_slot(idx: int) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(68, 68)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.09, 0.11, 0.80)
	panel.add_theme_stylebox_override("panel", sb)

	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(44, 44)
	panel.add_child(icon)

	var num := Label.new()
	num.text = str(idx + 1)
	num.add_theme_color_override("font_color", Color(1, 1, 1, 0.65))
	num.add_theme_font_size_override("font_size", 11)
	panel.add_child(num)

	var cnt := Label.new()
	cnt.name = "Count"
	cnt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cnt.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	cnt.add_theme_color_override("font_color", Color.WHITE)
	cnt.add_theme_font_size_override("font_size", 12)
	panel.add_child(cnt)
	return panel

func _process(delta: float) -> void:
	hp_fill.max_value = _target_max_hp
	hp_fill.value = lerpf(hp_fill.value, _target_hp, delta * 8.0)
	stam_fill.max_value = _target_max_stam
	stam_fill.value = lerpf(stam_fill.value, _target_stam, delta * 10.0)

	if Input.is_action_just_pressed("toggle_inventory"):
		side_panel.visible = not side_panel.visible
		_refresh_side_panel()

	for i in range(4):
		if Input.is_key_pressed(KEY_1 + i):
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

func open_inventory_panel(open: bool) -> void:
	side_panel.visible = open
	if open:
		_refresh_side_panel()

func _refresh_hotbar() -> void:
	var tex_normal := _load_ui_tex("res://assets/ui/slot_bg.png")
	var tex_sel := _load_ui_tex("res://assets/ui/slot_selected.png")
	for i in range(4):
		var slot := hotbar_slots_ui[i]
		var chosen := tex_sel if i == GameState.selected_hotbar_slot else tex_normal
		if chosen:
			var sbt := StyleBoxTexture.new()
			sbt.texture = chosen
			slot.add_theme_stylebox_override("panel", sbt)
		else:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.16, 0.19, 0.24, 0.92) if i == GameState.selected_hotbar_slot else Color(0.08, 0.09, 0.11, 0.80)
			slot.add_theme_stylebox_override("panel", sb)
		var icon_rect := slot.get_node("Icon") as TextureRect
		var cnt_lbl := slot.get_node("Count") as Label
		if i < GameState.inventory.size():
			var item := GameState.inventory[i]
			var icon_key: String = item.get("icon", "icon_seed")
			icon_rect.texture = _icon_cache.get(icon_key, null)
			cnt_lbl.text = str(item["count"])
		else:
			icon_rect.texture = null
			cnt_lbl.text = ""

func _refresh_side_panel() -> void:
	_refresh_hotbar()
	for c in inv_list_box.get_children(): c.queue_free()
	for c in bed_box.get_children(): c.queue_free()
	for c in fusion_box.get_children(): c.queue_free()

	for item in GameState.inventory:
		var row := HBoxContainer.new()
		var ic := TextureRect.new()
		ic.custom_minimum_size = Vector2(22, 22)
		ic.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		ic.texture = _icon_cache.get(item.get("icon", "icon_seed"), null)
		row.add_child(ic)
		var lbl := Label.new()
		lbl.text = "%s (x%d)" % [item["name"], item["count"]]
		lbl.add_theme_color_override("font_color", Color.WHITE)
		lbl.add_theme_font_size_override("font_size", 13)
		row.add_child(lbl)
		inv_list_box.add_child(row)

	for i in range(GameState.cultivation_beds.size()):
		var bed := GameState.cultivation_beds[i]
		var row := HBoxContainer.new()
		if not bed["occupied"]:
			var b1 := _mini_btn("Cama %d: Plantar Jaca" % (i + 1), func(): GameState.plant_seed_in_bed(i, "seed_jaca"))
			var b2 := _mini_btn("Morango", func(): GameState.plant_seed_in_bed(i, "seed_strawberry"))
			row.add_child(b1)
			row.add_child(b2)
		elif bed["stage"] < 3:
			var b_care := _mini_btn("%s Nv.%d (Regar+Adubo)" % [bed["plant_id"], bed["stage"]], func(): GameState.care_for_bed(i, true, true))
			row.add_child(b_care)
		else:
			var b_harv := _mini_btn("Colher %s Nv.3!" % bed["plant_id"], func(): GameState.harvest_bed_to_herbbeast(i))
			row.add_child(b_harv)
		bed_box.add_child(row)

	for i in range(GameState.active_herbbeasts.size()):
		var hb := GameState.active_herbbeasts[i]
		var lbl := Label.new()
		var sk_txt := ""
		for s in hb["skills"]:
			sk_txt += "%s[%s] " % [s["name"], s["rank"]]
		lbl.text = "%s (Nv.%d) - %s" % [hb["name"], hb["level"], sk_txt]
		lbl.add_theme_color_override("font_color", Color(0.85, 0.95, 0.85))
		lbl.add_theme_font_size_override("font_size", 12)
		fusion_box.add_child(lbl)

		if hb["level"] >= 3:
			var frow := HBoxContainer.new()
			frow.add_child(_mini_btn("+DNA Tigre", func(): GameState.fuse_herbbeast_with_dna(i, "dna_tiger", use_crystal_check.button_pressed)))
			frow.add_child(_mini_btn("+DNA Coral", func(): GameState.fuse_herbbeast_with_dna(i, "dna_coral", use_crystal_check.button_pressed)))
			fusion_box.add_child(frow)

	if GameState.active_herbbeasts.size() >= 2:
		var cross_btn := _mini_btn("Fundir HerbBeast 1 + HerbBeast 2", func(): GameState.fuse_two_herbbeasts(0, 1, use_crystal_check.button_pressed))
		fusion_box.add_child(cross_btn)

func _mini_btn(txt: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.16, 0.21, 0.92)
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_font_size_override("font_size", 12)
	b.pressed.connect(cb)
	return b
