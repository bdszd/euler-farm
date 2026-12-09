extends CharacterBody2D

const MOVE_SPEED := 150.0
const BODY := Color("#e7c79b")
const CLOTHES := Color("#7b8f9c")
const HAIR := Color("#57443c")
const BOOTS := Color("#493b35")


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

	velocity = direction.normalized() * MOVE_SPEED
	move_and_slide()

	# Keep the Euler inside the visible meadow for this first prototype.
	position.x = clampf(position.x, 20.0, 940.0)
	position.y = clampf(position.y, 78.0, 500.0)


func _draw() -> void:
	# A simple, original placeholder Euler sprite made from crisp rectangles.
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
