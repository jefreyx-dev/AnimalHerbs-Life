extends CanvasLayer

## Primeira partida: escolha de altura, porte e cabelo com prévia 3D ao vivo.
## O jogo tem um único personagem; a tela só monta nós e usa o tema/kit de UI,
## e a câmera e o pause ficam com o MainWorld.

signal confirmed(gender: String, height: float, build: float, hair_color: Color,
	character: String)

const THEME_PATH := "res://assets/ui/ui_theme.tres"
const UI_DIR := "res://assets/ui/"

const HEIGHTS := [
	{"value": 0.95, "label": "Baixa"},
	{"value": 1.00, "label": "Média"},
	{"value": 1.05, "label": "Alta"},
]

const BUILDS := [
	{"value": 0.95, "label": "Esbelto"},
	{"value": 1.00, "label": "Médio"},
	{"value": 1.05, "label": "Robusto"},
]

## Color.WHITE é o sentinela de "sem tint" em PlayerVisual.setup().
const HAIR_COLORS := [
	{"label": "Natural", "color": Color.WHITE},
	{"label": "Preto", "color": Color(0.08, 0.07, 0.06)},
	{"label": "Castanho", "color": Color(0.32, 0.20, 0.12)},
	{"label": "Ruivo", "color": Color(0.45, 0.11, 0.09)},
	{"label": "Loiro", "color": Color(0.82, 0.66, 0.38)},
	{"label": "Branco", "color": Color(0.86, 0.86, 0.82)},
]

var _player: Node
var _gender := "male"
var _height := 1.0
var _build := 1.0
var _hair_color := Color.WHITE
var _height_index := 1
var _build_index := 1
var _hair_index := 0
var _character := CharacterCatalog.default_id()
var _character_index := 0
var _confirmed := false

var _height_buttons: Array[Button] = []
var _build_buttons: Array[Button] = []
var _hair_buttons: Array[Button] = []
var _character_buttons: Array[Button] = []
var _character_description: Label


func setup(player: Node) -> void:
	_player = player
	_character = GameState.appearance_character
	if not CharacterCatalog.has_character(_character):
		_character = CharacterCatalog.default_id()
	_character_index = maxi(0, CharacterCatalog.ORDER.find(_character))
	_height = GameState.appearance_height
	_build = GameState.appearance_build
	_hair_color = GameState.appearance_hair_color
	_height_index = _nearest_index(HEIGHTS, "value", _height)
	_build_index = _nearest_index(BUILDS, "value", _build)
	_hair_index = _find_hair_index(_hair_color)
	_build_ui()
	_refresh_styles()
	# O Player já nasceu com a aparência do GameState; não recarrega o modelo
	# à toa na abertura. Só as trocas de opção chamam _apply_live().
	_height_buttons[_height_index].call_deferred("grab_focus")


func confirm() -> void:
	if _confirmed:
		return
	_confirmed = true
	GameState.appearance_gender = _gender
	GameState.appearance_character = _character
	GameState.appearance_height = _height
	GameState.appearance_build = _build
	GameState.appearance_hair_color = _hair_color
	GameState.character_created = true
	confirmed.emit(_gender, _height, _build, _hair_color, _character)


func _build_ui() -> void:
	var root := Control.new()
	root.name = "CharacterCreationUI"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.theme = load(THEME_PATH) as Theme
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	# Coluna fixa à esquerda; o painel encolhe para o conteúdo e fica centrado
	# na vertical, sem depender da altura da janela.
	var column := MarginContainer.new()
	column.name = "Column"
	column.anchor_left = 0.0
	column.anchor_right = 0.0
	column.anchor_top = 0.0
	column.anchor_bottom = 1.0
	column.offset_left = 40.0
	column.offset_right = 488.0
	column.offset_top = 22.0
	column.offset_bottom = -22.0
	root.add_child(column)

	var center := CenterContainer.new()
	center.name = "Center"
	column.add_child(center)

	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.custom_minimum_size = Vector2(448, 0)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	var title := _label("CRIAÇÃO DE PERSONAGEM", &"HeaderLabel")
	box.add_child(title)

	var subtitle := _label("Escolha o herói e ajuste o corpo antes de partir.", &"MutedLabel")
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(subtitle)

	box.add_child(_make_divider())

	box.add_child(_label("PERSONAGEM", &"TealLabel"))
	_character_buttons = _build_character_row(box)
	_character_description = _label("", &"TinyLabel")
	_character_description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_character_description)

	box.add_child(_label("ALTURA", &"TealLabel"))
	_height_buttons = _build_row(box, HEIGHTS, "label", _select_height)

	box.add_child(_label("PORTE", &"TealLabel"))
	_build_buttons = _build_row(box, BUILDS, "label", _select_build)

	box.add_child(_label("CABELO", &"TealLabel"))
	_hair_buttons = _build_grid(box, HAIR_COLORS, 3, _select_hair)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 2)
	box.add_child(spacer)

	var confirm_button := Button.new()
	confirm_button.text = "CONFIRMAR"
	confirm_button.theme_type_variation = &"AccentButton"
	confirm_button.custom_minimum_size = Vector2(220, 48)
	confirm_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	confirm_button.pressed.connect(confirm)
	box.add_child(confirm_button)

	var hint := _label("A escolha vale para esta partida.", &"TinyLabel")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(hint)


func _build_character_row(parent: VBoxContainer) -> Array[Button]:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	var buttons: Array[Button] = []
	for i in CharacterCatalog.ORDER.size():
		var id: String = CharacterCatalog.ORDER[i]
		var data := CharacterCatalog.get_character(id)
		var button := Button.new()
		button.text = str(data["short"])
		button.tooltip_text = "%s — %s" % [str(data["name"]), str(data["description"])]
		button.icon = load(str(data["portrait"])) as Texture2D
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 46)
		button.alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.custom_minimum_size = Vector2(0, 92)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.theme_type_variation = &"Button"
		button.pressed.connect(_select_character.bind(i))
		row.add_child(button)
		buttons.append(button)
	return buttons


func _build_row(parent: VBoxContainer, options: Array, key: String,
		handler: Callable) -> Array[Button]:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	var buttons: Array[Button] = []
	for i in options.size():
		var button := _make_choice(str(options[i][key]), handler.bind(i))
		row.add_child(button)
		buttons.append(button)
	return buttons


func _build_grid(parent: VBoxContainer, options: Array, columns: int,
		handler: Callable) -> Array[Button]:
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	parent.add_child(grid)
	var buttons: Array[Button] = []
	for i in options.size():
		var button := _make_choice(str(options[i]["label"]), handler.bind(i), 40.0)
		grid.add_child(button)
		buttons.append(button)
	return buttons


func _make_choice(text: String, handler: Callable, min_height: float = 44.0) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, min_height)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.theme_type_variation = &"Button"
	button.pressed.connect(handler)
	return button


func _make_divider() -> TextureRect:
	var divider := TextureRect.new()
	divider.texture = load(UI_DIR + "divider_wide.png") as Texture2D
	divider.custom_minimum_size = Vector2(312, 8)
	divider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	divider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	divider.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	divider.stretch_mode = TextureRect.STRETCH_SCALE
	divider.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return divider


func _label(text: String, variation: StringName) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	return label


func _select_height(index: int) -> void:
	_height_index = index
	_height = float(HEIGHTS[index]["value"])
	_refresh_styles()
	_apply_live()


func _select_character(index: int) -> void:
	_character_index = clampi(index, 0, CharacterCatalog.ORDER.size() - 1)
	_character = CharacterCatalog.ORDER[_character_index]
	_refresh_styles()
	_apply_live()


func _select_build(index: int) -> void:
	_build_index = index
	_build = float(BUILDS[index]["value"])
	_refresh_styles()
	_apply_live()


func _select_hair(index: int) -> void:
	_hair_index = index
	var color: Color = HAIR_COLORS[index]["color"]
	_hair_color = color
	_refresh_styles()
	_apply_live()


func _refresh_styles() -> void:
	_update_styles(_height_buttons, _height_index)
	_update_styles(_build_buttons, _build_index)
	_update_styles(_hair_buttons, _hair_index)
	_update_styles(_character_buttons, _character_index)
	if _character_description != null:
		var data := CharacterCatalog.get_character(_character)
		_character_description.text = "%s — %s" % [
			str(data["name"]), str(data["description"])]


func _update_styles(buttons: Array[Button], selected: int) -> void:
	for i in buttons.size():
		buttons[i].theme_type_variation = &"AccentButton" if i == selected else &"Button"


func _apply_live() -> void:
	if _player != null and _player.has_method("apply_appearance"):
		_player.apply_appearance(_gender, _height, _build, _hair_color, _character)


func _find_hair_index(color: Color) -> int:
	for i in HAIR_COLORS.size():
		if HAIR_COLORS[i]["color"] == color:
			return i
	return 0


func _nearest_index(options: Array, key: String, value: float) -> int:
	var best := 0
	var best_delta := INF
	for i in options.size():
		var delta := absf(float(options[i][key]) - value)
		if delta < best_delta:
			best_delta = delta
			best = i
	return best
