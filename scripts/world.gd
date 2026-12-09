extends Node2D

const GRASS := Color("#78966a")
const GRASS_LIGHT := Color("#86a276")
const GRASS_DARK := Color("#68865d")
const WOOD := Color("#76513e")
const WOOD_DARK := Color("#523b32")
const CREAM := Color("#f4edda")
const ROOF := Color("#9a6252")
const WATER := Color("#6b9ca0")


func _ready() -> void:
	_create_obstacles()
	queue_redraw()


func _create_obstacles() -> void:
	var obstacles := StaticBody2D.new()
	obstacles.name = "WorldObstacles"
	add_child(obstacles)

	# House, pond and tree trunks/canopies are solid for the first prototype.
	_add_rect_obstacle(obstacles, Vector2(270, 214), Vector2(152, 138))
	_add_rect_obstacle(obstacles, Vector2(764, 236), Vector2(112, 76))
	_add_rect_obstacle(obstacles, Vector2(105, 104), Vector2(54, 54))
	_add_rect_obstacle(obstacles, Vector2(190, 68), Vector2(44, 44))
	_add_rect_obstacle(obstacles, Vector2(790, 80), Vector2(58, 58))
	_add_rect_obstacle(obstacles, Vector2(865, 159), Vector2(44, 44))
	_add_rect_obstacle(obstacles, Vector2(115, 418), Vector2(49, 49))
	_add_rect_obstacle(obstacles, Vector2(830, 427), Vector2(51, 51))

	# Invisible map boundaries replace the old position clamp.
	_add_rect_obstacle(obstacles, Vector2(480, 20), Vector2(960, 40))
	_add_rect_obstacle(obstacles, Vector2(480, 530), Vector2(960, 20))
	_add_rect_obstacle(obstacles, Vector2(10, 270), Vector2(20, 540))
	_add_rect_obstacle(obstacles, Vector2(950, 270), Vector2(20, 540))


func _add_rect_obstacle(parent: StaticBody2D, center: Vector2, size: Vector2) -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	collision.position = center
	parent.add_child(collision)


func _draw() -> void:
	# Base meadow and subtle, deliberately sparse pixel-grass patches.
	draw_rect(Rect2(0, 0, 960, 540), GRASS)
	for x in range(24, 960, 48):
		for y in range(24, 540, 48):
			var seed := int(x * 13 + y * 7) % 5
			if seed == 0:
				draw_rect(Rect2(x, y, 5, 3), GRASS_LIGHT)
			elif seed == 1:
				draw_rect(Rect2(x + 18, y + 22, 4, 4), GRASS_DARK)

	_draw_pond()
	_draw_tree(Vector2(105, 112), 1.0)
	_draw_tree(Vector2(190, 82), 0.82)
	_draw_tree(Vector2(790, 92), 1.05)
	_draw_tree(Vector2(865, 170), 0.82)
	_draw_tree(Vector2(115, 430), 0.9)
	_draw_tree(Vector2(830, 440), 0.95)

	# A winding path connects the farmhouse and the field entrance.
	draw_rect(Rect2(330, 250, 300, 34), Color("#b69a72"))
	draw_rect(Rect2(450, 250, 38, 160), Color("#b69a72"))
	draw_rect(Rect2(330, 260, 300, 5), Color("#c7ad85"))
	draw_rect(Rect2(462, 250, 5, 160), Color("#c7ad85"))

	_draw_house()

	draw_rect(Rect2(620, 300, 7, 35), WOOD_DARK)
	draw_rect(Rect2(604, 292, 40, 20), WOOD)
	draw_string(ThemeDB.fallback_font, Vector2(608, 306), "FARM", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, CREAM)
	draw_string(ThemeDB.fallback_font, Vector2(28, 34), "EULER FARM", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, CREAM)
	draw_string(ThemeDB.fallback_font, Vector2(28, 54), "WASD / Arrow keys  Move   E  Interact", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, CREAM)


func _draw_house() -> void:
	draw_rect(Rect2(205, 190, 132, 92), WOOD_DARK)
	draw_rect(Rect2(212, 196, 118, 80), Color("#d8bd91"))
	draw_colored_polygon(
		PackedVector2Array([Vector2(195, 204), Vector2(270, 145), Vector2(347, 204)]),
		ROOF
	)
	draw_line(Vector2(203, 202), Vector2(270, 151), Color("#bd8067"), 4.0)
	draw_line(Vector2(270, 151), Vector2(339, 202), Color("#bd8067"), 4.0)
	draw_rect(Rect2(258, 226, 29, 50), WOOD)
	draw_rect(Rect2(222, 215, 23, 22), Color("#83a8a5"))
	draw_rect(Rect2(300, 215, 20, 22), Color("#83a8a5"))
	draw_rect(Rect2(309, 164, 16, 32), WOOD_DARK)
	draw_rect(Rect2(254, 272, 38, 7), WOOD_DARK)
	draw_string(ThemeDB.fallback_font, Vector2(217, 300), "HOME", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, CREAM)


func _draw_tree(center: Vector2, scale: float) -> void:
	var trunk_w := 12.0 * scale
	var trunk_h := 28.0 * scale
	draw_rect(Rect2(center.x - trunk_w / 2.0, center.y, trunk_w, trunk_h), WOOD)
	draw_rect(Rect2(center.x - 27.0 * scale, center.y - 35.0 * scale, 54.0 * scale, 42.0 * scale), Color("#496b4d"))
	draw_rect(Rect2(center.x - 20.0 * scale, center.y - 47.0 * scale, 40.0 * scale, 28.0 * scale), Color("#5d8058"))
	draw_rect(Rect2(center.x - 12.0 * scale, center.y - 40.0 * scale, 10.0 * scale, 8.0 * scale), Color("#78966a"))


func _draw_pond() -> void:
	draw_rect(Rect2(700, 205, 128, 72), Color("#526e58"))
	draw_rect(Rect2(708, 198, 112, 76), WATER)
	draw_rect(Rect2(724, 210, 32, 5), Color("#9cc3bd"))
	draw_rect(Rect2(773, 239, 25, 4), Color("#9cc3bd"))
