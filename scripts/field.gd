extends Node2D

const TILE_SIZE := 32
const FIELD_ORIGIN := Vector2(536, 360)
const COLUMNS := 5
const ROWS := 3

const SOIL := Color("#9b7656")
const SOIL_EDGE := Color("#76543f")
const SOIL_LIGHT := Color("#b18b65")
const HIGHLIGHT := Color("#f3d58a")

var tiles: Dictionary = {}
var target_cell := Vector2i(-1, -1)


func _ready() -> void:
	for y in range(ROWS):
		for x in range(COLUMNS):
			tiles[Vector2i(x, y)] = {
				"tilled": false,
				"watered": false,
				"crop_id": ""
			}
		queue_redraw()


func update_target(player_position: Vector2, facing: Vector2) -> void:
	var target_position := player_position + facing * TILE_SIZE
	var local_position := target_position - FIELD_ORIGIN
	var next_cell := Vector2i(
		floori(local_position.x / TILE_SIZE),
		floori(local_position.y / TILE_SIZE)
	)

	if next_cell.x < 0 or next_cell.x >= COLUMNS or next_cell.y < 0 or next_cell.y >= ROWS:
		next_cell = Vector2i(-1, -1)
	else:
		var cell_center := FIELD_ORIGIN + Vector2(next_cell) * TILE_SIZE + Vector2.ONE * TILE_SIZE * 0.5
		if player_position.distance_to(cell_center) > TILE_SIZE * 1.75:
			next_cell = Vector2i(-1, -1)

	if next_cell != target_cell:
		target_cell = next_cell
		queue_redraw()


func till_target() -> bool:
	if not _is_valid_cell(target_cell):
		return false

	var state: Dictionary = tiles[target_cell]
	if state["tilled"]:
		return false

	state["tilled"] = true
	tiles[target_cell] = state
	queue_redraw()
	return true


func get_tile_state(cell: Vector2i) -> Dictionary:
	if not _is_valid_cell(cell):
		return {}
	return tiles[cell].duplicate()


func _is_valid_cell(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < COLUMNS and cell.y >= 0 and cell.y < ROWS


func _draw() -> void:
	for y in range(ROWS):
		for x in range(COLUMNS):
			var cell := Vector2i(x, y)
			var position := FIELD_ORIGIN + Vector2(x, y) * TILE_SIZE
			var rect := Rect2(position, Vector2.ONE * TILE_SIZE)
			var state: Dictionary = tiles[cell]

			draw_rect(rect, SOIL_EDGE)
			draw_rect(rect.grow(-2.0), SOIL)

			if state["tilled"]:
				for furrow in range(3):
					var line_y := position.y + 8.0 + furrow * 8.0
					draw_line(
						Vector2(position.x + 5.0, line_y),
						Vector2(position.x + 27.0, line_y),
						SOIL_LIGHT,
					2.0
					)

			if cell == target_cell:
				draw_rect(rect.grow(-1.0), HIGHLIGHT, false, 2.0)

	draw_string(
		ThemeDB.fallback_font,
		FIELD_ORIGIN + Vector2(0, ROWS * TILE_SIZE + 24),
		"Face a tile and press E to till",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		12,
		Color("#f4edda")
	)
