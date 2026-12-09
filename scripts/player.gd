extends CharacterBody2D

const MOVE_SPEED := 150.0
const BODY := Color("#e7c79b")
const CLOTHES := Color("#7b8f9c")
const HAIR := Color("#57443c")
const BOOTS := Color("#493b35")

var facing := Vector2.DOWN
@onready var field: Node2D = get_node("../Field")
@onready var game_ui: Variant = get_node("../GameUI")


func _ready() -> void:
	z_index = 10
	queue_redraw()


func _physics_process(_delta: float) -> void:
	var direction := Vector2.ZERO

	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		direction.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		direction.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		direction.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		direction.y += 1.0

	if direction != Vector2.ZERO:
		if absf(direction.x) > absf(direction.y):
			facing = Vector2.RIGHT if direction.x > 0.0 else Vector2.LEFT
		else:
			facing = Vector2.DOWN if direction.y > 0.0 else Vector2.UP

	velocity = direction.normalized() * MOVE_SPEED
	move_and_slide()
	field.update_target(global_position, facing)


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return

	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	match key_event.physical_keycode:
		KEY_E:
			if global_position.distance_to(Vector2(270, 290)) < 76.0:
				game_ui.show_message(field.advance_day())
				global_position = Vector2(458, 376)
			else:
				game_ui.show_message(field.interact_target())
		KEY_N:
			game_ui.advance_day_manually()
		KEY_1:
			field.select_tool("hoe")
		KEY_2:
			field.select_tool("wheat_seeds")
		KEY_3:
			field.select_tool("tomato_seeds")
		KEY_4:
			field.select_tool("watering_can")
		KEY_5:
			field.select_tool("harvest")
		KEY_6:
			field.select_tool("scythe")
		KEY_7:
			field.select_tool("pickaxe")
		KEY_8:
			field.select_tool("axe")


func _draw() -> void:
	draw_rect(Rect2(-11, 13, 22, 5), Color(0, 0, 0, 0.22))
	draw_rect(Rect2(-7, -15, 14, 15), BODY)
	draw_rect(Rect2(-9, -5, 18, 17), CLOTHES)
	draw_rect(Rect2(-8, 10, 7, 6), BOOTS)
	draw_rect(Rect2(1, 10, 7, 6), BOOTS)
	draw_rect(Rect2(-8, -19, 16, 8), HAIR)
	draw_rect(Rect2(-9, -15, 4, 7), HAIR)
	draw_rect(Rect2(5, -15, 4, 7), HAIR)
	draw_rect(Rect2(-4, -12, 2, 2), Color("#3b3430"))
	draw_rect(Rect2(3, -12, 2, 2), Color("#3b3430"))
