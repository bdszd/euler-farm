extends Node2D

const VIEW_SIZE := Vector2(960, 540)
const GRASS := Color("#78966a")
const DARK_GRASS := Color("#58764f")
const SOIL := Color("#9b7656")
const SOIL_LIGHT := Color("#b18b65")
const INK := Color("#f4edda")


func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	# Temporary title-screen prototype. The first playable farm will replace this.
	draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), GRASS)

	# A small decorative field, drawn with crisp rectangles for a pixel-art feel.
	for row in range(3):
		for column in range(5):
			var position := Vector2(350 + column * 54, 285 + row * 42)
			draw_rect(Rect2(position, Vector2(46, 34)), SOIL)
			draw_rect(Rect2(position + Vector2(4, 4), Vector2(38, 26)), SOIL_LIGHT)

	draw_string(
		ThemeDB.fallback_font,
		Vector2(365, 190),
		"Euler Farm",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		48,
		INK
	)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(360, 225),
		"A little world, waiting to grow.",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		18,
		INK
	)
