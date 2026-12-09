extends Node2D

const TILE_SIZE := 32
const FIELD_ORIGIN := Vector2(536, 360)
const COLUMNS := 5
const ROWS := 3

const SOIL := Color("#9b7656")
const SOIL_EDGE := Color("#76543f")
const SOIL_LIGHT := Color("#b18b65")
const HIGHLIGHT := Color("#f3d58a")
const PLANT_GREEN := Color("#527b45")
const PLANT_LIGHT := Color("#82a95d")
const WHEAT_GOLD := Color("#d6b45f")
const TOMATO_RED := Color("#c95c4e")

const SEASONS := ["Spring", "Summer", "Autumn", "Winter"]
const WHEAT_GROWTH_DAYS := 65.0
const TOMATO_GROWTH_DAYS := 35.0
const TOMATO_REGROWTH_DAYS := 8.0

var tiles: Dictionary = {}
var target_cell := Vector2i(-1, -1)
var selected_tool := "hoe"
var season_index := 2
var day := 1
var year := 1
var inventory := {
	"wheat_seeds": 8,
	"tomato_seeds": 6,
	"wheat": 0,
	"tomato": 0
}


func _ready() -> void:
	for y in range(ROWS):
		for x in range(COLUMNS):
			tiles[Vector2i(x, y)] = {
				"tilled": false,
				"moisture_days": 0,
				"crop_id": "",
				"growth_days": 0.0,
				"mature": false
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


func select_tool(tool_id: String) -> void:
	if tool_id in ["hoe", "wheat_seeds", "tomato_seeds", "watering_can", "harvest"]:
		selected_tool = tool_id
		queue_redraw()


func interact_target() -> String:
	if not _is_valid_cell(target_cell):
		return "先走到农田旁，面向一个地块。"

	var state: Dictionary = tiles[target_cell]

	match selected_tool:
		"hoe":
			if state["tilled"]:
				return "这块土地已经耕作过了。"
			state["tilled"] = true
			tiles[target_cell] = state
			queue_redraw()
			return "土地已耕作。"

		"wheat_seeds":
			if season_index != 2:
				return "冬小麦适合秋季播种，现在不是播种季节。"
			if not state["tilled"] or state["crop_id"] != "":
				return "需要选择一块已耕作的空地播种。"
			if inventory["wheat_seeds"] <= 0:
				return "小麦种子不足。"
			state["crop_id"] = "wheat"
			state["growth_days"] = 0.0
			inventory["wheat_seeds"] -= 1
			tiles[target_cell] = state
			queue_redraw()
			return "冬小麦已播种。"

		"tomato_seeds":
			if season_index != 0:
				return "露天番茄适合春季种植，等到春天再播种。"
			if not state["tilled"] or state["crop_id"] != "":
				return "需要选择一块已耕作的空地播种。"
			if inventory["tomato_seeds"] <= 0:
				return "番茄种子不足。"
			state["crop_id"] = "tomato"
			state["growth_days"] = 0.0
			inventory["tomato_seeds"] -= 1
			tiles[target_cell] = state
			queue_redraw()
			return "番茄已播种。"

		"watering_can":
			if not state["tilled"]:
				return "先把土地耕作好，再浇水。"
			state["moisture_days"] = 3
			tiles[target_cell] = state
			queue_redraw()
			return "浇水完成，土壤湿润状态可维持约三天。"

		"harvest":
			if state["crop_id"] == "" or not state["mature"]:
				return "这块地还没有成熟的作物。"
			var harvested_crop: String = state["crop_id"]
			inventory[harvested_crop] += 1
			if harvested_crop == "tomato":
				state["growth_days"] = TOMATO_GROWTH_DAYS - TOMATO_REGROWTH_DAYS
				state["mature"] = false
			else:
				state["crop_id"] = ""
				state["growth_days"] = 0.0
				state["mature"] = false
			tiles[target_cell] = state
			queue_redraw()
			return "收获完成，获得 1 份" + ("小麦" if harvested_crop == "wheat" else "番茄") + "。"

	return "当前操作无法执行。"


func advance_day() -> String:
	day += 1
	if day > 30:
		day = 1
		season_index = (season_index + 1) % SEASONS.size()
		if season_index == 0:
			year += 1

	var rain_today := day % 7 == 0
	for cell in tiles.keys():
		var state: Dictionary = tiles[cell]

		if rain_today and state["tilled"]:
			state["moisture_days"] = maxi(state["moisture_days"], 3)

		if state["crop_id"] != "" and not state["mature"]:
			var growth_rate := 1.0
			if state["crop_id"] == "wheat":
				match season_index:
					2: growth_rate = 1.0
					3: growth_rate = 0.35
					0: growth_rate = 1.25
					_: growth_rate = 0.5

			# 作物在干燥土壤中仍会缓慢生长；水分充足时按正常速度生长。
			# 这样降雨和浇水有帮助，但不会让作物在干旱日完全停止生长。
			if state["moisture_days"] <= 0:
				growth_rate *= 0.75
			state["growth_days"] += growth_rate

			if state["crop_id"] == "wheat" and state["growth_days"] >= WHEAT_GROWTH_DAYS:
				state["mature"] = true
			elif state["crop_id"] == "tomato" and state["growth_days"] >= TOMATO_GROWTH_DAYS:
				state["mature"] = true

		if state["moisture_days"] > 0:
			state["moisture_days"] -= 1

		tiles[cell] = state

	queue_redraw()
	var message := "第 %d 年 %s 第 %d 天" % [year, SEASONS[season_index], day]
	if rain_today:
		message += "：今天下雨，耕作过的土地获得水分。"
	return message


func get_tile_state(cell: Vector2i) -> Dictionary:
	if not _is_valid_cell(cell):
		return {}
	return tiles[cell].duplicate()


func _is_valid_cell(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < COLUMNS and cell.y >= 0 and cell.y < ROWS


func _tool_name() -> String:
	match selected_tool:
		"hoe": return "锄头"
		"wheat_seeds": return "小麦种子"
		"tomato_seeds": return "番茄种子"
		"watering_can": return "水壶"
		"harvest": return "收获"
	return "未知"


func _draw_crop(cell_position: Vector2, state: Dictionary) -> void:
	var crop_id: String = state["crop_id"]
	var growth_days: float = state["growth_days"]
	var mature: bool = state["mature"]
	var stage := 1 if growth_days < 10.0 else (2 if growth_days < 25.0 else 3)

	if crop_id == "wheat":
		var height := 7.0 + stage * 3.0
		draw_rect(Rect2(cell_position.x + 14, cell_position.y + 22.0 - height, 4, height), PLANT_GREEN)
		draw_rect(Rect2(cell_position.x + 8, cell_position.y + 19.0 - height, 4, height - 2.0), PLANT_LIGHT)
		draw_rect(Rect2(cell_position.x + 20, cell_position.y + 19.0 - height, 4, height - 2.0), PLANT_GREEN)
		if mature:
			draw_rect(Rect2(cell_position.x + 11, cell_position.y + 7, 3, 7), WHEAT_GOLD)
			draw_rect(Rect2(cell_position.x + 17, cell_position.y + 5, 3, 8), WHEAT_GOLD)
			draw_rect(Rect2(cell_position.x + 22, cell_position.y + 8, 3, 6), WHEAT_GOLD)
	else:
		var plant_height := 8.0 + stage * 3.0
		draw_rect(Rect2(cell_position.x + 14, cell_position.y + 23.0 - plant_height, 4, plant_height), PLANT_GREEN)
		draw_rect(Rect2(cell_position.x + 8, cell_position.y + 15, 8, 4), PLANT_LIGHT)
		draw_rect(Rect2(cell_position.x + 16, cell_position.y + 12, 8, 4), PLANT_GREEN)
		if mature:
			draw_rect(Rect2(cell_position.x + 8, cell_position.y + 18, 6, 6), TOMATO_RED)
			draw_rect(Rect2(cell_position.x + 20, cell_position.y + 17, 6, 6), TOMATO_RED)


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

			if state["crop_id"] != "":
				_draw_crop(position, state)

			if state["moisture_days"] > 0:
				draw_rect(Rect2(position.x + 3, position.y + 26, 5, 3), Color("#6b9ca0"))

			if cell == target_cell:
				draw_rect(rect.grow(-1.0), HIGHLIGHT, false, 2.0)

	draw_string(
		ThemeDB.fallback_font,
		Vector2(28, 84),
		"%s  Year %d  Day %d" % [SEASONS[season_index], year, day],
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		13,
		Color("#f4edda")
	)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(28, 104),
		"Tool: %s  |  Wheat seeds: %d  Tomato seeds: %d  Wheat: %d  Tomato: %d" % [
			_tool_name(),
			inventory["wheat_seeds"],
			inventory["tomato_seeds"],
			inventory["wheat"],
			inventory["tomato"]
		],
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		11,
		Color("#f4edda")
	)
	draw_string(
		ThemeDB.fallback_font,
		FIELD_ORIGIN + Vector2(0, ROWS * TILE_SIZE + 24),
		"1 Hoe  2 Wheat  3 Tomato  4 Water  5 Harvest  |  E Use  N Next day",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		10,
		Color("#f4edda")
	)
