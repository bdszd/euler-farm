extends CanvasLayer

const SEASON_NAMES := ["春季", "夏季", "秋季", "冬季"]
const TOOL_DEFINITIONS := [
	{"id": "hoe", "label": "锄头", "key": "1"},
	{"id": "wheat_seeds", "label": "小麦种子", "key": "2"},
	{"id": "tomato_seeds", "label": "番茄种子", "key": "3"},
	{"id": "watering_can", "label": "水壶", "key": "4"},
	{"id": "harvest", "label": "收获", "key": "5"},
	{"id": "scythe", "label": "镰刀", "key": "6"},
	{"id": "pickaxe", "label": "石镐", "key": "7"},
	{"id": "axe", "label": "斧头", "key": "8"}
]
const COLOR_PANEL := "#263b32"
const COLOR_PANEL_LIGHT := "#354c3e"
const COLOR_BORDER := "#a9a078"
const COLOR_TEXT := "#f3ead2"
const COLOR_MUTED := "#c1c5a7"
const COLOR_SELECTED := "#c69b52"
const COLOR_SELECTED_DARK := "#765735"

@onready var field: Variant = get_node("../Field")
var date_label: Label
var stamina_label: Label
var inventory_label: Label
var message_label: Label
var tool_buttons: Dictionary = {}


func _ready() -> void:
	_build_interface()
	_refresh_interface()


func _process(_delta: float) -> void:
	_refresh_status()
	_update_tool_buttons()


func advance_day_manually() -> void:
	show_message("回到屋门口，按 E 睡觉即可结束今天。")


func show_message(message: String) -> void:
	message_label.text = message


func _build_interface() -> void:
	var top := PanelContainer.new()
	top.anchor_right = 1.0
	top.offset_left = 12.0
	top.offset_top = 10.0
	top.offset_right = -12.0
	top.offset_bottom = 78.0
	top.add_theme_stylebox_override("panel", _panel_style(COLOR_PANEL, COLOR_BORDER))
	add_child(top)

	var top_layout := VBoxContainer.new()
	top_layout.add_theme_constant_override("separation", 3)
	top.add_child(top_layout)

	var info := HBoxContainer.new()
	info.add_theme_constant_override("separation", 18)
	top_layout.add_child(info)

	date_label = _new_label(15, COLOR_TEXT)
	date_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(date_label)

	stamina_label = _new_label(13, "#f1d28c")
	info.add_child(stamina_label)

	inventory_label = _new_label(12, COLOR_MUTED)
	info.add_child(inventory_label)

	message_label = _new_label(11, COLOR_TEXT)
	top_layout.add_child(message_label)
	message_label.text = "WASD 移动 · E 交互 / 回家睡觉 · 1—8 切换工具"

	var bottom := PanelContainer.new()
	bottom.anchor_left = 0.0
	bottom.anchor_top = 1.0
	bottom.anchor_right = 1.0
	bottom.anchor_bottom = 1.0
	bottom.offset_left = 12.0
	bottom.offset_top = -76.0
	bottom.offset_right = -12.0
	bottom.offset_bottom = -10.0
	bottom.add_theme_stylebox_override("panel", _panel_style(COLOR_PANEL, COLOR_BORDER))
	add_child(bottom)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	bottom.add_child(row)

	for definition in TOOL_DEFINITIONS:
		var tool_id: String = definition["id"]
		var button := Button.new()
		button.custom_minimum_size = Vector2(100, 46)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 12)
		button.add_theme_color_override("font_color", COLOR_TEXT)
		button.add_theme_color_override("font_hover_color", "#ffffff")
		button.add_theme_stylebox_override("normal", _button_style(COLOR_PANEL_LIGHT, "#596b52"))
		button.add_theme_stylebox_override("hover", _button_style("#49634c", COLOR_BORDER))
		button.add_theme_stylebox_override("pressed", _button_style(COLOR_SELECTED_DARK, COLOR_SELECTED))
		button.pressed.connect(_on_tool_selected.bind(tool_id))
		row.add_child(button)
		tool_buttons[tool_id] = button


func _on_tool_selected(tool_id: String) -> void:
	field.select_tool(tool_id)
	_refresh_interface()


func _update_tool_buttons() -> void:
	for definition in TOOL_DEFINITIONS:
		var tool_id: String = definition["id"]
		var button: Button = tool_buttons[tool_id]
		button.set_pressed_no_signal(field.selected_tool == tool_id)
		var count_text := ""
		if tool_id == "wheat_seeds":
			count_text = "  %d" % field.inventory["wheat_seeds"]
		elif tool_id == "tomato_seeds":
			count_text = "  %d" % field.inventory["tomato_seeds"]
		button.text = "%s  %s%s" % [definition["key"], definition["label"], count_text]


func _refresh_interface() -> void:
	_refresh_status()
	_update_tool_buttons()


func _refresh_status() -> void:
	date_label.text = "第 %d 年  %s  第 %d 天" % [
		field.year, SEASON_NAMES[field.season_index], field.day
	]
	stamina_label.text = "体力 %d/%d" % [field.stamina, field.MAX_STAMINA]
	inventory_label.text = "麦 %d 番 %d · 木 %d 石 %d 纤维 %d" % [
		field.inventory["wheat"], field.inventory["tomato"],
		field.inventory["wood"], field.inventory["stone"], field.inventory["fiber"]
	]


func _new_label(font_size: int, color_hex: String) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color_hex)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _panel_style(background_hex: String, border_hex: String) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background_hex
	style.border_color = border_hex
	style.set_border_width_all(2)
	style.set_corner_radius_all(0)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 5.0
	style.content_margin_bottom = 5.0
	return style


func _button_style(background_hex: String, border_hex: String) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background_hex
	style.border_color = border_hex
	style.set_border_width_all(2)
	style.set_corner_radius_all(0)
	style.content_margin_left = 3.0
	style.content_margin_right = 3.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 3.0
	return style
