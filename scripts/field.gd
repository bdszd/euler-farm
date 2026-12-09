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
var target_resource := -1
var selected_tool := "hoe"
var stamina := 100
const MAX_STAMINA := 100
var resources := [
	{"kind": "weed", "position": Vector2(400, 330), "active": true},
	{"kind": "stone", "position": Vector2(390, 430), "active": true},
	{"kind": "branch", "position": Vector2(680, 350), "active": true},
	{"kind": "weed", "position": Vector2(700, 430), "active": true},
	{"kind": "stone", "position": Vector2(360, 315), "active": true},
	{"kind": "branch", "position": Vector2(630, 465), "active": true}
var season_index := 2
var day := 1
var year := 1
var inventory := {
	"wheat_seeds": 8,
	"tomato_seeds": 6,
	"wheat": 0,
	"tomato": 0,
	"wood": 0,
	"stone": 0,
	"fiber": 0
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

	var next_resource := -1
	for i in range(resources.size()):
		if not resources[i]["active"]:
			continue
		var resource_position: Vector2 = resources[i]["position"]
		if player_position.distance_to(resource_position) <= 38.0:
			next_resource = i
			break

	if next_resource >= 0:
		next_cell = Vector2i(-1, -1)
	if next_cell != target_cell or next_resource != target_resource:
		target_cell = next_cell
		target_resource = next_resource
		queue_redraw()


func select_tool(tool_id: String) -> void:
	if tool_id in ["hoe", "wheat_seeds", "tomato_seeds", "watering_can", "harvest", "scythe", "pickaxe", "axe"]:
		selected_tool = tool_id
		queue_redraw()


func interact_target() -> String:
	if target_resource >= 0:
		return _interact_resource()
	if not _is_valid_cell(target_cell):
		return "先走到农田旁，面向一个地块。"

	var state: Dictionary = tiles[target_cell]

	match selected_tool:
		"hoe":
			if state["tilled"]:
				return "这块土地已经耕作过了。"
			if not _spend_stamina(3):
				return "体力不足，今天该休息了。"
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
			if not _spend_stamina(2):
				return "体力不足，今天该休息了。"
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
			if not _spend_stamina(2):
				return "体力不足，今天该休息了。"
			state["crop_id"] = "tomato"
			state["growth_days"] = 0.0
			inventory["tomato_seeds"] -= 1
			tiles[target_cell] = state
			queue_redraw()
			return "番茄已播种。"

		"watering_can":
			if not state["tilled"]:
				return "先把土地耕作好，再浇水。"
			if not _spend_stamina(2):
				return "体力不足，今天该休息了。"
			state["moisture_days"] = 3
			tiles[target_cell] = state
			queue_redraw()
			return "浇水完成，土壤湿润状态可维持约三天。"

		"harvest":
			if state["crop_id"] == "" or not state["mature"]:
				return "这块地还没有成熟的作物。"
			if not _spend_stamina(2):
				return "体力不足，今天该休息了。"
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


func sleep_and_advance_day() -> String:
	var result := advance_day()
	stamina = MAX_STAMINA
	return result + " 体力恢复至满值。"


func _spend_stamina(amount: int) -> bool:
	if stamina < amount:
		return false
	stamina -= amount
	return true


func _interact_resource() -> String:
	var node: Dictionary = resources[target_resource]
	match node["kind"]:
		"weed":
			if selected_tool != "scythe":
				return "发现杂草。选择镰刀（6）清理。"
			if not _spend_stamina(4):
				return "体力不足，今天该休息了。"
			inventory["fiber"] += 2
		"stone":
			if selected_tool != "pickaxe":
				return "发现石块。选择石镐（7）敲碎。"
			if not _spend_stamina(7):
				return "体力不足，今天该休息了。"
			inventory["stone"] += 2
		"branch":
			if selected_tool != "axe":
				return "发现枯枝。选择斧头（8）处理。"
			if not _spend_stamina(5):
				return "体力不足，今天该休息了。"
			inventory["wood"] += 2
	node["active"] = false
	resources[target_resource] = node
	target_resource = -1
	queue_redraw()
	return "采集完成：材料已放入背包。"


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
		"scythe": return "镰刀"
		"pickaxe": return "石镐"
		"axe": return "斧头"
	return "未知"


func _crop_stage(crop_id: String, growth_days: float, mature: bool) -> int:
	if mature:
		return 4

	var total_days := WHEAT_GROWTH_DAYS if crop_id == "wheat" else TOMATO_GROWTH_DAYS
	var progress := clampf(growth_days / total_days, 0.0, 1.0)

	if progress < 0.18:
		return 1 # 刚出土
	if progress < 0.48:
		return 2 # 幼苗
	return 3 # 生长、开花阶段；只有真正成熟后才显示收获状态


func _draw_crop(cell_position: Vector2, state: Dictionary) -> void:
	var crop_id: String = state["crop_id"]
	var stage := _crop_stage(crop_id, state["growth_days"], state["mature"])

	if crop_id == "wheat":
		match stage:
			1:
				# 刚出土：一小簇嫩芽。
				draw_rect(Rect2(cell_position.x + 15, cell_position.y + 19, 2, 5), PLANT_GREEN)
				draw_rect(Rect2(cell_position.x + 12, cell_position.y + 17, 4, 2), PLANT_LIGHT)
				draw_rect(Rect2(cell_position.x + 16, cell_position.y + 15, 4, 2), PLANT_GREEN)
			2:
				# 幼苗：几片短而分开的叶子。
				draw_rect(Rect2(cell_position.x + 15, cell_position.y + 12, 3, 12), PLANT_GREEN)
				draw_rect(Rect2(cell_position.x + 8, cell_position.y + 16, 8, 3), PLANT_LIGHT)
				draw_rect(Rect2(cell_position.x + 17, cell_position.y + 13, 8, 3), PLANT_GREEN)
				draw_rect(Rect2(cell_position.x + 10, cell_position.y + 10, 3, 5), PLANT_LIGHT)
			3, 4:
				# 拔节、抽穗：茎秆逐渐变高，成熟后麦穗转为金黄。
				var stem_height := 17.0 if stage == 3 else 20.0
				for offset in [-7.0, 0.0, 7.0]:
					var stem_x: float = cell_position.x + 16.0 + float(offset)
					draw_rect(Rect2(stem_x, cell_position.y + 23.0 - stem_height, 2, stem_height), PLANT_GREEN)
					draw_rect(Rect2(stem_x - 5.0, cell_position.y + 15.0, 5, 3), PLANT_LIGHT)
					draw_rect(Rect2(stem_x + 2.0, cell_position.y + 11.0, 5, 3), PLANT_GREEN)
				if stage == 3:
					draw_rect(Rect2(cell_position.x + 9, cell_position.y + 5, 3, 7), PLANT_LIGHT)
					draw_rect(Rect2(cell_position.x + 16, cell_position.y + 3, 3, 8), PLANT_LIGHT)
					draw_rect(Rect2(cell_position.x + 23, cell_position.y + 6, 3, 7), PLANT_LIGHT)
				else:
					draw_rect(Rect2(cell_position.x + 9, cell_position.y + 5, 4, 8), WHEAT_GOLD)
					draw_rect(Rect2(cell_position.x + 15, cell_position.y + 2, 4, 10), WHEAT_GOLD)
					draw_rect(Rect2(cell_position.x + 22, cell_position.y + 5, 4, 8), WHEAT_GOLD)
					draw_rect(Rect2(cell_position.x + 7, cell_position.y + 8, 3, 3), WHEAT_GOLD)
					draw_rect(Rect2(cell_position.x + 19, cell_position.y + 7, 3, 3), WHEAT_GOLD)
	else:
		match stage:
			1:
				# 番茄幼芽：短茎和两片子叶。
				draw_rect(Rect2(cell_position.x + 15, cell_position.y + 17, 3, 7), PLANT_GREEN)
				draw_rect(Rect2(cell_position.x + 9, cell_position.y + 15, 7, 3), PLANT_LIGHT)
				draw_rect(Rect2(cell_position.x + 18, cell_position.y + 14, 7, 3), PLANT_GREEN)
			2:
				# 植株扩展：叶片向四周生长。
				draw_rect(Rect2(cell_position.x + 15, cell_position.y + 9, 3, 15), PLANT_GREEN)
				draw_rect(Rect2(cell_position.x + 6, cell_position.y + 13, 10, 4), PLANT_LIGHT)
				draw_rect(Rect2(cell_position.x + 18, cell_position.y + 10, 9, 4), PLANT_GREEN)
				draw_rect(Rect2(cell_position.x + 9, cell_position.y + 7, 5, 4), PLANT_GREEN)
				draw_rect(Rect2(cell_position.x + 18, cell_position.y + 17, 8, 4), PLANT_LIGHT)
			3, 4:
				# 开花、结果：成熟阶段出现红色番茄。
				draw_rect(Rect2(cell_position.x + 15, cell_position.y + 7, 3, 17), PLANT_GREEN)
				draw_rect(Rect2(cell_position.x + 5, cell_position.y + 12, 12, 4), PLANT_LIGHT)
				draw_rect(Rect2(cell_position.x + 17, cell_position.y + 9, 11, 4), PLANT_GREEN)
				draw_rect(Rect2(cell_position.x + 8, cell_position.y + 5, 7, 4), PLANT_GREEN)
				draw_rect(Rect2(cell_position.x + 18, cell_position.y + 17, 9, 4), PLANT_LIGHT)
				if stage == 3:
					# 花朵用黄色中心和浅色花瓣表示。
					draw_rect(Rect2(cell_position.x + 8, cell_position.y + 8, 3, 3), Color("#e8d17b"))
					draw_rect(Rect2(cell_position.x + 21, cell_position.y + 5, 3, 3), Color("#e8d17b"))
				else:
					draw_rect(Rect2(cell_position.x + 7, cell_position.y + 8, 6, 6), TOMATO_RED)
					draw_rect(Rect2(cell_position.x + 20, cell_position.y + 13, 6, 6), TOMATO_RED)
					draw_rect(Rect2(cell_position.x + 8, cell_position.y + 7, 3, 2), PLANT_GREEN)
					draw_rect(Rect2(cell_position.x + 21, cell_position.y + 12, 3, 2), PLANT_GREEN)


func _draw() -> void:
	for node in resources:
		if not node["active"]:
			continue
		var p: Vector2 = node["position"]
		match node["kind"]:
			"weed":
				draw_rect(Rect2(p.x - 7, p.y - 3, 4, 12), PLANT_GREEN)
				draw_rect(Rect2(p.x - 2, p.y - 8, 5, 13), PLANT_LIGHT)
				draw_rect(Rect2(p.x + 3, p.y - 4, 4, 11), PLANT_GREEN)
			"stone":
				draw_rect(Rect2(p.x - 8, p.y - 5, 16, 11), Color("#85877d"))
				draw_rect(Rect2(p.x - 4, p.y - 8, 8, 4), Color("#a5a69a"))
			"branch":
				draw_line(p + Vector2(-9, 5), p + Vector2(9, -5), Color("#76513e"), 4)
				draw_line(p, p + Vector2(5, 8), Color("#76513e"), 2)
		if resources.find(node) == target_resource:
			draw_rect(Rect2(p.x - 12, p.y - 12, 24, 24), HIGHLIGHT, false, 2)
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


