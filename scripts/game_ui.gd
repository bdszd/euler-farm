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

@onready var field: Variant = get_node("../Field")

var day_elapsed_seconds := 0.0
var time_speed := 1.0
var date_label: Label
var clock_label: Label
var inventory_label: Label
var message_label: Label
var speed_buttons: Dictionary = {}
var tool_buttons: Dictionary = {}


func _ready() -> void:
	_build_interface()
	_refresh_interface()


func _process(delta: float) -> void:
	if time_speed > 0.0:
		day_elapsed_seconds += delta * time_speed
		if day_elapsed_seconds >= DAY_LENGTH_SECONDS:
			day_elapsed_seconds -= DAY_LENGTH_SECONDS
			message_label.text = field.advance_day()
			_refresh_interface()

	clock_label.text = _clock_text()
	inventory_label.text = _inventory_text()
	_update_tool_buttons()


func advance_day_manually() -> void:
	day_elapsed_seconds = 0.0
	message_label.text = field.advance_day()
	_refresh_interface()


func _build_interface() -> void:
	var top_panel := PanelContainer.new()
	top_panel.anchor_right = 1.0
	top_panel.offset_left = 12.0
	top_panel.offset_top = 10.0
	top_panel.offset_right = -12.0
	top_panel.offset_bottom = 78.0
	top_panel.add_theme_stylebox_override("panel", _panel_style("#34483b", "#a5b58b"))
	add_child(top_panel)

	var top_layout := VBoxContainer.new()
	top_layout.add_theme_constant_override("separation", 4)
	top_panel.add_child(top_layout)

	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 18)
	top_layout.add_child(status_row)

	date_label = _new_label(16, "#f4edda")
	date_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_row.add_child(date_label)

	clock_label = _new_label(16, "#f4edda")
	clock_label.custom_minimum_size.x = 90
	status_row.add_child(clock_label)

	inventory_label = _new_label(13, "#e4dfc9")
	inventory_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inventory_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status_row.add_child(inventory_label)

	message_label = _new_label(11, "#d6c9a9")
	top_layout.add_child(message_label)
	message_label.text = "WASD 移动 · 面向地块按 E 操作 · N 手动推进一天（测试）"

	var bottom_panel := PanelContainer.new()
	bottom_panel.anchor_left = 0.0
	bottom_panel.anchor_top = 1.0
	bottom_panel.anchor_right = 1.0
	bottom_panel.anchor_bottom = 1.0
	bottom_panel.offset_left = 12.0
	bottom_panel.offset_top = -72.0
	bottom_panel.offset_right = -12.0
	bottom_panel.offset_bottom = -10.0
	bottom_panel.add_theme_stylebox_override("panel", _panel_style("#34483b", "#a5b58b"))
	add_child(bottom_panel)

	var bottom_row := HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 6)
	bottom_panel.add_child(bottom_row)

	for definition in TOOL_DEFINITIONS:
		var tool_id: String = definition["id"]
		var button := Button.new()
		button.text = "%s [%s]" % [definition["label"], definition["key"]]
		button.custom_minimum_size = Vector2(112, 42)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 12)
		button.pressed.connect(_on_tool_selected.bind(tool_id))
		bottom_row.add_child(button)
		tool_buttons[tool_id] = button

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_row.add_child(spacer)

	var speed_title := _new_label(12, "#f4edda")
	speed_title.text = "时间"
	bottom_row.add_child(speed_title)

	for speed in [1.0, 2.0, 4.0]:
		var speed_button := Button.new()
		speed_button.text = "%dx" % int(speed)
		speed_button.custom_minimum_size = Vector2(48, 42)
		speed_button.toggle_mode = true
		speed_button.focus_mode = Control.FOCUS_NONE
		speed_button.pressed.connect(_set_time_speed.bind(speed))
		bottom_row.add_child(speed_button)
		speed_buttons[speed] = speed_button

	var pause_button := Button.new()
	pause_button.text = "暂停"
	pause_button.custom_minimum_size = Vector2(64, 42)
	pause_button.toggle_mode = true
	pause_button.focus_mode = Control.FOCUS_NONE
	pause_button.pressed.connect(_toggle_pause)
	bottom_row.add_child(pause_button)
	speed_buttons[0.0] = pause_button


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
		if tool_id == "wheat_seeds":
			button.text = "小麦种子 %d" % field.inventory["wheat_seeds"]
		elif tool_id == "tomato_seeds":
			button.text = "番茄种子 %d" % field.inventory["tomato_seeds"]


func _refresh_interface() -> void:
	date_label.text = "第 %d 年  %s  第 %d 天" % [
		field.year,
		SEASON_NAMES[field.season_index],
		field.day
	]
	clock_label.text = _clock_text()
	inventory_label.text = _inventory_text()
	_update_tool_buttons()
	_update_speed_buttons()


func _inventory_text() -> String:
	return "小麦 %d  ·  番茄 %d" % [
		field.inventory["wheat"],
		field.inventory["tomato"]
	]


func _clock_text() -> String:
	var game_minutes := int((day_elapsed_seconds / DAY_LENGTH_SECONDS) * 18.0 * 60.0)
	var hour := 6 + int(game_minutes / 60)
	var minute := game_minutes % 60
	return "%02d:%02d" % [hour, minute]


func _new_label(font_size: int, color_hex: String) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(color_hex))
	return label


func _panel_style(background_hex: String, border_hex: String) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(background_hex)
	style.border_color = Color(border_hex)
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	return style
