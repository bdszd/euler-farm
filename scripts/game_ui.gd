extends CanvasLayer

const DAY_LENGTH_SECONDS := 1200.0
const SEASON_NAMES := ["春季", "夏季", "秋季", "冬季"]
const TOOL_DEFINITIONS := [
	{"id": "hoe", "label": "锄头", "key": "1"},
	{"id": "wheat_seeds", "label": "小麦种子", "key": "2"},
	{"id": "tomato_seeds", "label": "番茄种子", "key": "3"},
	{"id": "watering_can", "label": "水壶", "key": "4"},
	{"id": "harvest", "label": "收获", "key": "5"}
]

const COLOR_PANEL := "#263b32"
const COLOR_PANEL_LIGHT := "#354c3e"
const COLOR_BORDER := "#a9a078"
const COLOR_TEXT := "#f3ead2"
const COLOR_MUTED := "#c1c5a7"
const COLOR_SELECTED := "#c69b52"
const COLOR_SELECTED_DARK := "#765735"

@onready var field: Variant = get_node("../Field")

var day_elapsed_seconds := 0.0
var time_speed := 1.0
var date_label: Label
var clock_label: Label
var harvest_label: Label
var seed_label: Label
var message_label: Label
var speed_buttons: Dictionary = {}
var tool_buttons: Dictionary = {}


func _ready() -> void:
	_build_interface()
	_refresh_interface()


func _process(delta: float) -> void:
	if time_speed > 0.0:
		day_elapsed_seconds += delta * time_speed
		while day_elapsed_seconds >= DAY_LENGTH_SECONDS:
			day_elapsed_seconds -= DAY_LENGTH_SECONDS
			message_label.text = field.advance_day()
			_refresh_date()

	clock_label.text = _clock_text()
	_refresh_inventory()
	_update_tool_buttons()


func advance_day_manually() -> void:
	day_elapsed_seconds = 0.0
	message_label.text = field.advance_day()
	_refresh_interface()


func show_message(message: String) -> void:
	message_label.text = message


func _build_interface() -> void:
	_build_top_bar()
	_build_bottom_bar()


func _build_top_bar() -> void:
	var panel := PanelContainer.new()
	panel.anchor_right = 1.0
	panel.offset_left = 12.0
	panel.offset_top = 10.0
	panel.offset_right = -12.0
	panel.offset_bottom = 76.0
	panel.add_theme_stylebox_override("panel", _panel_style(COLOR_PANEL, COLOR_BORDER, 2))
	add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 3)
	panel.add_child(layout)

	var main_row := HBoxContainer.new()
	main_row.add_theme_constant_override("separation", 16)
	layout.add_child(main_row)

	date_label = _new_label(15, COLOR_TEXT)
	date_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_row.add_child(date_label)

	clock_label = _new_label(17, "#f1d28c")
	clock_label.custom_minimum_size.x = 82
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_row.add_child(clock_label)

	var separator := _new_label(14, COLOR_MUTED)
	separator.text = "│"
	main_row.add_child(separator)

	harvest_label = _new_label(12, COLOR_TEXT)
	harvest_label.custom_minimum_size.x = 132
	main_row.add_child(harvest_label)

	seed_label = _new_label(12, COLOR_MUTED)
	seed_label.custom_minimum_size.x = 164
	main_row.add_child(seed_label)

	message_label = _new_label(11, COLOR_MUTED)
	layout.add_child(message_label)
	message_label.text = "WASD 移动   ·   面向地块按 E 操作   ·   N 手动推进一天（测试）"


func _build_bottom_bar() -> void:
	var panel := PanelContainer.new()
	panel.anchor_left = 0.0
	panel.anchor_top = 1.0
	panel.anchor_right = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 12.0
	panel.offset_top = -82.0
	panel.offset_right = -12.0
	panel.offset_bottom = -10.0
	panel.add_theme_stylebox_override("panel", _panel_style(COLOR_PANEL, COLOR_BORDER, 2))
	add_child(panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	panel.add_child(row)

	var tools_title := _new_label(11, COLOR_MUTED)
	tools_title.text = "工具"
	tools_title.custom_minimum_size.x = 30
	tools_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(tools_title)

	for definition in TOOL_DEFINITIONS:
		var tool_id: String = definition["id"]
		var button := Button.new()
		button.custom_minimum_size = Vector2(88, 48)
		button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 12)
		button.add_theme_color_override("font_color", COLOR_TEXT)
		button.add_theme_color_override("font_hover_color", "#ffffff")
		button.add_theme_color_override("font_pressed_color", "#fff7df")
		button.add_theme_stylebox_override("normal", _button_style(COLOR_PANEL_LIGHT, "#596b52"))
		button.add_theme_stylebox_override("hover", _button_style("#49634c", COLOR_BORDER))
		button.add_theme_stylebox_override("pressed", _button_style(COLOR_SELECTED_DARK, COLOR_SELECTED))
		button.add_theme_stylebox_override("focus", _button_style(COLOR_PANEL_LIGHT, COLOR_BORDER))
		button.pressed.connect(_on_tool_selected.bind(tool_id))
		row.add_child(button)
		tool_buttons[tool_id] = button

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)

	var time_title := _new_label(11, COLOR_MUTED)
	time_title.text = "时间"
	time_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(time_title)

	for speed_value in [1.0, 2.0, 4.0]:
		var speed: float = speed_value
		var button := Button.new()
		button.text = "%d×" % int(speed)
		button.custom_minimum_size = Vector2(48, 42)
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 13)
		_style_speed_button(button)
		button.pressed.connect(_set_time_speed.bind(speed))
		row.add_child(button)
		speed_buttons[speed] = button

	var pause_button := Button.new()
	pause_button.text = "Ⅱ"
	pause_button.tooltip_text = "暂停 / 继续"
	pause_button.custom_minimum_size = Vector2(44, 42)
	pause_button.toggle_mode = true
	pause_button.focus_mode = Control.FOCUS_NONE
	pause_button.add_theme_font_size_override("font_size", 16)
	_style_speed_button(pause_button)
	pause_button.pressed.connect(_toggle_pause)
	row.add_child(pause_button)
	speed_buttons[0.0] = pause_button


func _style_speed_button(button: Button) -> void:
	button.add_theme_color_override("font_color", COLOR_TEXT)
	button.add_theme_stylebox_override("normal", _button_style(COLOR_PANEL_LIGHT, "#596b52"))
	button.add_theme_stylebox_override("hover", _button_style("#49634c", COLOR_BORDER))
	button.add_theme_stylebox_override("pressed", _button_style(COLOR_SELECTED_DARK, COLOR_SELECTED))
	button.add_theme_stylebox_override("focus", _button_style(COLOR_PANEL_LIGHT, COLOR_BORDER))


func _on_tool_selected(tool_id: String) -> void:
	field.select_tool(tool_id)
	_refresh_interface()


func _set_time_speed(speed: float) -> void:
	time_speed = speed
	_update_speed_buttons()


func _toggle_pause() -> void:
	if time_speed == 0.0:
		_set_time_speed(1.0)
	else:
		_set_time_speed(0.0)


func _update_speed_buttons() -> void:
	for speed in speed_buttons:
		var button: Button = speed_buttons[speed]
		button.set_pressed_no_signal(is_equal_approx(float(speed), time_speed))


func _update_tool_buttons() -> void:
	for definition in TOOL_DEFINITIONS:
		var tool_id: String = definition["id"]
		var button: Button = tool_buttons[tool_id]
		var selected: bool = field.selected_tool == tool_id
		button.set_pressed_no_signal(selected)
		var count_text := ""
		if tool_id == "wheat_seeds":
			count_text = "  %d" % field.inventory["wheat_seeds"]
		elif tool_id == "tomato_seeds":
			count_text = "  %d" % field.inventory["tomato_seeds"]
		button.text = "%s\n%s%s" % [definition["key"], definition["label"], count_text]


func _refresh_interface() -> void:
	_refresh_date()
	_refresh_inventory()
	_update_tool_buttons()
	_update_speed_buttons()


func _refresh_date() -> void:
	date_label.text = "第 %d 年   %s   第 %d 天" % [
		field.year,
		SEASON_NAMES[field.season_index],
		field.day
	]


func _refresh_inventory() -> void:
	harvest_label.text = "收获  麦 %d  番 %d" % [
		field.inventory["wheat"],
		field.inventory["tomato"]
	]
	seed_label.text = "种子  麦 %d  番 %d" % [
		field.inventory["wheat_seeds"],
		field.inventory["tomato_seeds"]
	]


func _clock_text() -> String:
	var game_minutes := int((day_elapsed_seconds / DAY_LENGTH_SECONDS) * 18.0 * 60.0)
	var hour := 6 + int(game_minutes / 60)
	var minute := game_minutes % 60
	return "%02d:%02d" % [hour, minute]


func _new_label(font_size: int, color_hex: String) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color_hex)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _panel_style(background_hex: String, border_hex: String, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background_hex
	style.border_color = border_hex
	style.set_border_width_all(border_width)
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
	style.content_margin_left = 4.0
	style.content_margin_right = 4.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 3.0
	return style
