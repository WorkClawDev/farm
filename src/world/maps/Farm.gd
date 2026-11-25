extends Node2D
class_name Farm

const PHYSICS_LAYERS = preload("res://src/core/constants/PhysicsLayers.gd")

## Farm - 农场场景
## 游戏主场景，玩家农场所在地

const GameConstants = preload("res://src/core/constants/GameConstants.gd")
const FarmConstants = preload("res://src/core/constants/FarmConstants.gd")
const TimeDisplayScene = preload("res://src/ui/hud/TimeDisplay.tscn")
const ToolDisplayScene = preload("res://src/ui/hud/ToolDisplay.tscn")
const HUDScene = preload("res://src/ui/hud/HUD.tscn")
const HotkeyBarScene = preload("res://src/ui/hud/HotkeyBar.tscn")
const PauseMenuScene = preload("res://src/ui/menus/PauseMenu.tscn")
const QuestTrackerScene = preload("res://src/ui/hud/QuestTracker.tscn")
const FarmPlotScript = preload("res://src/world/objects/FarmPlot.gd")
const DayNightTint = preload("res://src/world/maps/DayNightTint.gd")
const VILLAGE_SCENE := "res://src/world/maps/Village.tscn"
## BUG-55 debug: F9 spawns one of each farm animal (debug builds only).
const DEBUG_SPAWN_ANIMALS_KEY := KEY_F9
const DEBUG_ANIMAL_SCENES := [
	"res://src/entities/animals/Chicken.tscn",
	"res://src/entities/animals/Pig.tscn",
	"res://src/entities/animals/Cow.tscn",
	"res://src/entities/animals/Sheep.tscn",
	"res://src/entities/animals/Horse.tscn",
]
## Open grass between the pond, the fenced field and the barn.
const DEBUG_ANIMAL_AREA_CENTER := Vector2(1100, 360)
const DEBUG_ANIMAL_CLEARANCE := 40.0

@onready var map_root: EditableMap2D = $FarmMap
@onready var tile_map: MapTileLayer = map_root.get_layer(&"ground") as MapTileLayer
@onready var player_spawn: MapMarker2D = map_root.get_marker(&"player_spawn")
@onready var from_village_spawn: MapMarker2D = map_root.get_marker(&"from_village")
@onready var tilled_area: Node2D = $TilledArea

var time_display: Control
var ui_canvas: CanvasLayer
var soil_plots: Array[Soil] = []
var layout_root: Node2D
var farm_plots: Dictionary = {}
var pause_menu: PauseMenu
var notification_label: Label
var _house_entrance: Area2D
var _village_exit: Area2D
var actor_layer: Node2D
var _player_at_house_door: Player = null
var _entering_house := false
## Farm ores tracked so a depleted node can be snapshotted on the way out.
var _tracked_farm_ores: Array[Ore] = []
## pave1b 玩家自铺土路：地面层容器 + 每格一个 Sprite2D。
var _path_layer: Node2D
var _path_sprites: Dictionary = {}
var _path_texture: Texture2D
## BUG-59: steps only (door point is the bottom step; shape sits above it).
const HOUSE_ENTRANCE_SIZE := Vector2(40, 24)

# Draw order on the farm. Farm.tscn offsets the FarmMap instance by z -3, so its
# profile layers (ground 0, terrain_overlay 1, decoration 2, objects 10) end up at:
#   Ground -3 < TerrainOverlay (paths/fences) -2 < TilledArea soil -1
#   < Player 0 == crop sprites 0 (Y-sorted together via Farm/TilledArea/FarmPlot y_sort)
#   < Objects 7 (other buildings stay above the player).
# The farmhouse is the exception: absolute z 0, Y-sorted with the player on the
# foundation bottom (south in front, north behind the wall).
# Plot centres sit on tile centres of the fenced field interior (tiles x 2..11, y 10..17).
const PLOT_ORIGIN := Vector2(640, 400)  # south of farmhouse; house-plot-road triangle
const PLOT_SPACING := 64.0

func _ready() -> void:
	print("[Farm] Scene loaded")
	_setup_map()
	_apply_persisted_farm_ores()
	_setup_ui()
	add_child(DayNightTint.new())  # outdoor night tint (round 8)
	_setup_soil_plots()
	_setup_player_paths()
	_setup_house_entrance()
	_setup_village_exit()
	_connect_time_signals()
	_connect_event_signals()
	FarmState.cell_changed.connect(_on_farm_cell_changed)
	FarmState.farm_reset.connect(_refresh_all_plots)
	FarmState.farm_reset.connect(_rebuild_player_paths)
	GameManager.notification_requested.connect(_show_notification)
	var player_node := get_tree().get_first_node_in_group("player") as Node2D
	if player_node:
		match GameManager.current_spawn_point:
			"house_exit":
				player_node.global_position = get_house_door_position() + Vector2(0, 72)
			"from_village":
				player_node.global_position = from_village_spawn.global_position
			_:
				player_node.global_position = player_spawn.global_position
		var player_camera := player_node.get_node_or_null("Camera2D") as Camera2D
		map_root.apply_camera_limits(player_camera)
		if player_camera != null:
			var core_limits := farm_core_camera_limits()
			player_camera.limit_left = core_limits.position.x
			player_camera.limit_top = core_limits.position.y
			player_camera.limit_right = core_limits.end.x
			player_camera.limit_bottom = core_limits.end.y
		_update_house_camera_follow()
	AudioManager.update_location_bgm("farm")

func _setup_map() -> void:
	if map_root == null:
		push_error("[Farm] FarmMap is missing")
		return
	layout_root = map_root.get_layer(&"objects") as Node2D
	if tile_map == null or layout_root == null or player_spawn == null or from_village_spawn == null:
		push_error("[Farm] FarmMap is missing one or more required layers/markers")
		return
	for issue in map_root.validate():
		if issue.severity == MapValidationIssue.Severity.ERROR:
			push_error("[FarmMap:%s] %s" % [issue.code, issue.message])
		elif issue.severity == MapValidationIssue.Severity.WARNING:
			push_warning("[FarmMap:%s] %s" % [issue.code, issue.message])
	print("[Farm] Authored map loaded: ", map_root.map_id, " (", map_root.size_in_tiles, ")")
	FarmTilesetBuilder.scatter_grass(tile_map)
	_setup_actor_layer()
	_align_house_draw_order()
	_extend_sky_for_house_follow()
	_setup_field_fence()

## Field fence follows the tilled plot rectangle. Straight runs use Kenney
## fence_h / fence_v (rails meet: horizontal pitch 48, vertical pitch 64).
## Corners and the open north ends use fence_post. The baked overlay was only
## repeating posts, offset from the ridges, with a gap along the south edge.
const TEX_FENCE_H := preload("res://assets/tiles/kenney/decor/fence_h.png")
const TEX_FENCE_V := preload("res://assets/tiles/kenney/decor/fence_v.png")
const TEX_FENCE_POST := preload("res://assets/tiles/kenney/decor/fence_post.png")
const FENCE_H_PITCH := 48.0

func _setup_field_fence() -> void:
	if map_root == null:
		return
	_clear_baked_fence_tiles()
	var rows := FarmState.GRID_HEIGHT
	var cols := FarmState.GRID_WIDTH
	var half := 30.0
	var fence := Node2D.new()
	fence.name = "FieldFence"
	# Same draw band as TerrainOverlay (FarmMap z -3 + overlay z 1).
	# Stays under the player; BUG-61 y-sort is left alone.
	fence.z_index = -2
	fence.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(fence)

	var left_x := PLOT_ORIGIN.x - half - 16.0
	var right_x := PLOT_ORIGIN.x + float(cols - 1) * PLOT_SPACING + half + 16.0
	var bottom_y := PLOT_ORIGIN.y + float(rows - 1) * PLOT_SPACING + half + 16.0
	for row in rows:
		var row_y := PLOT_ORIGIN.y + float(row) * PLOT_SPACING
		_add_fence_sprite(fence, TEX_FENCE_V, Vector2(left_x, row_y), PI * 0.5)
		_add_fence_sprite(fence, TEX_FENCE_V, Vector2(right_x, row_y), -PI * 0.5)

	var span := right_x - left_x
	var h_count := int(round(span / FENCE_H_PITCH))
	var h_run := float(h_count) * FENCE_H_PITCH
	var h_start := (left_x + right_x) * 0.5 - h_run * 0.5
	for i in h_count + 1:
		_add_fence_sprite(fence, TEX_FENCE_H, Vector2(h_start + float(i) * FENCE_H_PITCH, bottom_y), 0.0)

	var bot_post_y := PLOT_ORIGIN.y + float(rows - 1) * PLOT_SPACING + PLOT_SPACING * 0.5
	# North posts sit just south of the road row (world y 320-384).
	var north_post_y := 388.0
	for corner in [Vector2(left_x, north_post_y), Vector2(right_x, north_post_y), Vector2(left_x, bot_post_y), Vector2(right_x, bot_post_y)]:
		_add_fence_sprite(fence, TEX_FENCE_POST, corner, 0.0)

	var thickness := 16.0
	# Start below the road so Joe's tavern stand (600, 350) stays clear.
	var side_top := PLOT_ORIGIN.y - 24.0
	_add_fence_blocker(fence, Rect2(left_x - thickness * 0.5, side_top, thickness, bot_post_y - side_top + 8.0))
	_add_fence_blocker(fence, Rect2(right_x - thickness * 0.5, side_top, thickness, bot_post_y - side_top + 8.0))
	_add_fence_blocker(fence, Rect2(h_start - 16.0, bottom_y - thickness * 0.5, h_run + 32.0, thickness))


func _clear_baked_fence_tiles() -> void:
	var overlay := map_root.get_layer(&"terrain_overlay") as TileMapLayer
	if overlay == null:
		return
	var doomed: Array[Vector2i] = []
	for cell in overlay.get_used_cells():
		var atlas: Vector2i = overlay.get_cell_atlas_coords(cell)
		if atlas.x == FarmTilesetBuilder.FENCE_HORIZONTAL or atlas.x == FarmTilesetBuilder.FENCE_VERTICAL:
			doomed.append(cell)
	for cell in doomed:
		overlay.erase_cell(cell)


func _add_fence_sprite(parent: Node2D, texture: Texture2D, pos: Vector2, rotation_radians: float) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = true
	sprite.position = pos
	sprite.rotation = rotation_radians
	parent.add_child(sprite)


func _add_fence_blocker(parent: Node2D, rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = PHYSICS_LAYERS.WORLD
	body.collision_mask = 0
	body.position = rect.position + rect.size * 0.5
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)


## Animals share one Y-sorted layer with the player (z 0) so whoever stands lower
## on screen draws in front. FarmMap/Objects sits at z 7 and would always draw
## animals over the player; any Animal that lands there is moved here.
func _setup_actor_layer() -> void:
	actor_layer = Node2D.new()
	actor_layer.name = "Actors"
	actor_layer.y_sort_enabled = true
	add_child(actor_layer)
	for node in layout_root.find_children("*", "Animal", true, false):
		_adopt_actor(node)
	get_tree().node_added.connect(_on_tree_node_added)

func _on_tree_node_added(node: Node) -> void:
	if node is Animal and layout_root and layout_root.is_ancestor_of(node):
		_adopt_actor.call_deferred(node)

func _adopt_actor(node: Node) -> void:
	if not is_instance_valid(node) or actor_layer == null or node.get_parent() == actor_layer:
		return
	if layout_root and layout_root.is_ancestor_of(node):
		node.reparent(actor_layer, true)

func _setup_ui() -> void:
	var hud := HUDScene.instantiate()
	add_child(hud)
	var hotbar := HotkeyBarScene.instantiate()
	hud.add_child(hotbar)
	var tool_display := ToolDisplayScene.instantiate()
	hud.add_child(tool_display)
	var quest_tracker := QuestTrackerScene.instantiate()
	quest_tracker.position = Vector2(16, 70)
	hud.add_child(quest_tracker)

	pause_menu = PauseMenuScene.instantiate()
	pause_menu.visible = false
	pause_menu.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_menu.resume_requested.connect(_close_pause_menu)
	pause_menu.quit_to_menu_requested.connect(GameManager.return_to_menu)
	pause_menu.quit_game_requested.connect(GameManager.quit_game)
	hud.add_child(pause_menu)

	notification_label = null

func _setup_soil_plots() -> void:
	for child in tilled_area.get_children():
		child.queue_free()
	farm_plots.clear()
	for y in range(FarmState.GRID_HEIGHT):
		for x in range(FarmState.GRID_WIDTH):
			var coord := Vector2i(x, y)
			var plot: FarmPlot = FarmPlotScript.new()
			plot.position = PLOT_ORIGIN + Vector2(x, y) * PLOT_SPACING
			tilled_area.add_child(plot)
			plot.setup(coord)
			farm_plots[coord] = plot
	print("[Farm] Generated %d farm plots" % farm_plots.size())

func _connect_time_signals() -> void:
	var time_manager = get_node_or_null("/root/TimeManager")
	if time_manager:
		time_manager.hour_changed.connect(_on_hour_changed)
		time_manager.day_changed.connect(_on_day_changed)
		time_manager.season_changed.connect(_on_season_changed)
		print("[Farm] Connected to TimeManager signals")

func _connect_event_signals() -> void:
	var event_bus = get_node_or_null("/root/EventBus")
	if event_bus and event_bus.player and event_bus.farm:
		# 连接交互信号
		event_bus.player.player_interacted.connect(_on_player_interacted)
		# 连接收获信号
		event_bus.farm.crop_harvested.connect(_on_crop_harvested)
		print("[Farm] Connected to EventBus signals")

func _on_hour_changed(new_hour: int) -> void:
	print("[Farm] Hour changed to: ", new_hour)

func _on_day_changed(new_day: int) -> void:
	print("[Farm] Day changed to: ", new_day)
	# 新的一天开始，干燥所有土壤
	_dry_all_soil()

func _on_season_changed(new_season: int, season_name: String) -> void:
	print("[Farm] Season changed to: ", season_name)

func _on_player_interacted(target: Node) -> void:
	# 处理玩家与土壤的交互
	if target is Soil:
		var soil := target as Soil
		
		return
	
	# 其他交互由各自的系统处理


func _on_crop_harvested(crop_type: String, _quality: int, quantity: int) -> void:
	var display_name := crop_type
	var item = ItemDatabase.get_item(crop_type)
	if item != null and not str(item.name).is_empty():
		display_name = str(item.name)
	_show_notification("收获 %d 个 %s" % [quantity, display_name])


func _get_crop_base_price(crop_id: String) -> int:
	# 临时价格表（实际应该从配置文件加载）
	var crop_prices: Dictionary = {
		"parsnip": 35,
		"potato": 80,
		"cauliflower": 175,
		"bean": 40,
		"tomato": 60,
		"corn": 50,
		"melon": 250,
		"wheat": 25,
		"strawberry": 120,
		"pumpkin": 320,
		"eggplant": 60,
		"carrot": 35,
		"radish": 35,
		"blueberry": 50
	}

	return crop_prices.get(crop_id.to_lower(), 25)  # 默认价格25

func _dry_all_soil() -> void:
	for soil in soil_plots:
		soil.dry()
	print("[Farm] All soil plots dried for new day")

func get_player_spawn_position() -> Vector2:
	return player_spawn.global_position

## Plot the player works on: the grid cell next to the one they stand in, in the
## facing direction (-1,-1 when that is outside the field). Picking it by a point
## 32px ahead (less than the 64px plot pitch) hit the player's own plot for some
## directions, so 4 directions only tilled 3 plots, and from a plot centre the
## point fell in the 4px gap between plots and hit nothing.
func get_facing_plot_coord(world_position: Vector2, facing: Vector2) -> Vector2i:
	var local := (world_position - global_position - PLOT_ORIGIN) / PLOT_SPACING
	var standing := Vector2i(roundi(local.x), roundi(local.y))
	var target := standing + Vector2i(roundi(facing.x), roundi(facing.y))
	if target.x < 0 or target.y < 0 or target.x >= FarmState.GRID_WIDTH or target.y >= FarmState.GRID_HEIGHT:
		return Vector2i(-1, -1)
	return target


## Cell the player is standing on, or (-1, -1) outside the field.
## Unlike get_facing_plot_coord, a point just off the west edge stays off-grid
## instead of stepping one cell inward.
func get_standing_plot_coord(world_position: Vector2) -> Vector2i:
	var local := (world_position - global_position - PLOT_ORIGIN) / PLOT_SPACING
	var standing := Vector2i(roundi(local.x), roundi(local.y))
	if standing.x < 0 or standing.y < 0 or standing.x >= FarmState.GRID_WIDTH or standing.y >= FarmState.GRID_HEIGHT:
		return Vector2i(-1, -1)
	return standing

## 挥砍锁只吃掉按住不放、以及锁定期里的那一下。树桩要砍 3 下，连按空格会在
## 锁结束（约 0.28 秒）后再打到刚清掉的那一格。格子已经空了，斧头就弹
## 「这里没有树枝或树桩」，把「砍倒了树桩，获得木材」顶掉。清掉之后的这段
## 时间里，同一格的斧头或镐子空挥不再出声。别的格子，以及这段时间过了之后，仍照常提示。
const DEBRIS_CLEAR_MISS_GUARD_MS := 3000
var _debris_clear_guard_coord := Vector2i(-999, -999)
var _debris_clear_guard_until_msec := 0

func perform_farm_action(coord: Vector2i, tool_type: ToolManager.ToolType) -> Dictionary:
	if StaminaManager.current_stamina < 2.0:
		_show_notification("体力不足")
		return {"success": false, "message": "体力不足"}
	var success := false
	var message := ""
	var selected_item := Inventory.get_selected_item_id()
	var selected_data = ItemDatabase.get_item(selected_item) if not selected_item.is_empty() else null
	var cell := FarmState.get_cell(coord)
	var debris := str(cell.get("debris", ""))

	# 规则（BUG-14）：手里拿的东西决定动作。
	# - 拿着工具（1–6 直选，Q/R 循环）时只执行该工具，快捷栏里选着种子也不会播种；
	# - 点击快捷栏或按 Tab 选物品会收起工具（ToolType.NONE），这时选中的是种子才播种。
	# 格子上有杂物时，先用对应工具清除；用错工具只提示，不扣体力。
	if not debris.is_empty():
		if tool_type == ToolManager.ToolType.NONE:
			message = "这里有%s，按 1–6 或 Q/R 拿工具清除" % FarmState.debris_display_name(debris)
		else:
			var cleared := _clear_debris_with_tool(coord, tool_type)
			success = bool(cleared.get("success", false))
			message = str(cleared.get("message", ""))
			if success and FarmState.get_debris(coord).is_empty():
				_remember_debris_clear(coord)
	elif tool_type == ToolManager.ToolType.NONE:
		if selected_data and selected_data.type == ItemDatabase.ItemType.SEED:
			if int(cell.get("state", FarmState.UNTILLED)) == FarmState.UNTILLED:
				message = "先用锄头翻地再播种"
			elif bool(Dictionary(cell.get("crop", {})).get("dead", false)):
				message = "用锄头或镰刀清除枯死的作物"
			elif not Dictionary(cell.get("crop", {})).is_empty():
				message = "这里已经种了作物"
			else:
				success = FarmState.plant(coord, selected_item)
				message = "已播种" if success else "这里不能种植"
		else:
			message = "点击或 Tab 选种子，或按 1–6 / Q/R 拿工具"
	else:
		match tool_type:
			ToolManager.ToolType.HOE:
				if FarmState.is_crop_dead(coord):
					success = FarmState.clear_dead_crop(coord)
					message = "清除了枯死的作物" if success else "这里清不掉"
				else:
					success = FarmState.till(coord)
					message = "土地已翻好" if success else (
						"这里已经翻过了（点快捷栏或按 Tab 选种子）"
						if Dictionary(cell.get("crop", {})).is_empty() and not cell.is_empty()
						else "这里已经翻过了"
					)
			ToolManager.ToolType.WATERING_CAN:
				# 水量只在 FarmState 里记；只有真正浇上水才扣水、扣体力。
				match FarmState.water_with_can(coord):
					FarmState.WaterResult.WATERED_OK:
						success = true
						message = "浇水完成（水壶 %d/%d）" % [
							FarmState.get_watering_can_uses_left(),
							FarmState.get_watering_can_max_uses(),
						]
					FarmState.WaterResult.ALREADY_WATERED:
						message = "这块地今天已经浇过水了"
					FarmState.WaterResult.CAN_EMPTY:
						message = "水壶空了，去池塘边按空格装水"
					_:
						message = "这里不能浇水，先用锄头翻地"
			ToolManager.ToolType.SICKLE:
				if FarmState.is_crop_dead(coord):
					success = FarmState.clear_dead_crop(coord)
					message = "清除了枯死的作物" if success else "这里清不掉"
				else:
					var result := FarmState.harvest(coord)
					success = not result.is_empty()
					if success:
						# 文案只由 _on_crop_harvested 弹一次。这里再写同样的 message 会合成 ×2。
						# emit 保留：任务和成就听这个信号。
						EventBus.farm.crop_harvested.emit(
							str(result.get("crop_id", "")),
							int(result.get("quality", 0)),
							int(result.get("quantity", 0))
						)
						message = ""
					else:
						message = "作物尚未成熟"
			ToolManager.ToolType.AXE:
				message = "" if _debris_clear_miss_suppressed(coord) else "这里没有树枝或树桩"
			ToolManager.ToolType.PICKAXE:
				message = "" if _debris_clear_miss_suppressed(coord) else "这里没有石头"
			_:
				message = "选择种子或合适的工具"

	if success:
		StaminaManager.use_stamina(2.0)
	_show_notification(message)
	return {"success": success, "message": message}


func _remember_debris_clear(coord: Vector2i) -> void:
	_debris_clear_guard_coord = coord
	_debris_clear_guard_until_msec = Time.get_ticks_msec() + DEBRIS_CLEAR_MISS_GUARD_MS


func _debris_clear_miss_suppressed(coord: Vector2i) -> bool:
	return coord == _debris_clear_guard_coord and Time.get_ticks_msec() < _debris_clear_guard_until_msec


func _farm_tool_key(tool_type: ToolManager.ToolType) -> String:
	match tool_type:
		ToolManager.ToolType.SICKLE:
			return FarmState.TOOL_SICKLE
		ToolManager.ToolType.PICKAXE:
			return FarmState.TOOL_PICKAXE
		ToolManager.ToolType.AXE:
			return FarmState.TOOL_AXE
		_:
			return ""


func _clear_debris_with_tool(coord: Vector2i, tool_type: ToolManager.ToolType) -> Dictionary:
	var kind := FarmState.get_debris(coord)
	if kind.is_empty():
		return {"success": false, "message": ""}
	if _farm_tool_key(tool_type) != FarmState.tool_for_debris(kind):
		return {"success": false, "message": FarmState.debris_wrong_tool_message(kind)}
	var drop := FarmState.peek_debris_drop(coord)
	if drop != "" and not Inventory.can_add_item(drop, 1):
		return {"success": false, "message": "背包已满"}
	var result := FarmState.strike_debris(coord)
	if result.is_empty():
		return {"success": false, "message": "这里清不掉"}
	var item_id := str(result.get("item_id", ""))
	var quantity := int(result.get("quantity", 0))
	if item_id != "" and quantity > 0:
		Inventory.add_item(item_id, quantity)
	return {"success": true, "message": _debris_cleared_message(result)}


func _debris_cleared_message(result: Dictionary) -> String:
	var kind := str(result.get("kind", ""))
	if not bool(result.get("cleared", false)):
		return "树桩还没砍倒（%d/%d）" % [int(result.get("hits", 0)), int(result.get("hits_needed", 3))]
	match kind:
		FarmState.DEBRIS_WEED:
			return "清除了杂草，获得纤维"
		FarmState.DEBRIS_STONE:
			return "敲碎了石头，获得石头"
		FarmState.DEBRIS_TWIG:
			return "捡起了树枝，获得木材"
		FarmState.DEBRIS_STUMP:
			return "砍倒了树桩，获得木材"
		_:
			return "杂物已清除"

func get_save_state() -> Dictionary:
	return FarmState.get_save_state()

func load_save_state(data: Dictionary) -> void:
	FarmState.load_save_state(data)
	_refresh_all_plots()

func _setup_house_entrance() -> void:
	_house_entrance = Area2D.new()
	_house_entrance.name = "HouseEntrance"
	var house := (
		layout_root.get_node_or_null("PlayerHouseExterior") as HouseExterior
		if layout_root else null
	)
	var door_position := (
		house.get_door_global_position()
		if house else Vector2(841, 286)
	)
	_house_entrance.position = door_position
	player_spawn.position = door_position + Vector2(0, 72)
	_house_entrance.collision_layer = 0
	_house_entrance.collision_mask = PHYSICS_LAYERS.PLAYER
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	# BUG-59: only the porch steps (door point = bottom step), not the road in
	# front of the house. Walking past along the road must never enter.
	shape.size = HOUSE_ENTRANCE_SIZE
	collision.shape = shape
	collision.name = "CollisionShape2D"
	collision.position = Vector2(0, -HOUSE_ENTRANCE_SIZE.y * 0.5)
	_house_entrance.add_child(collision)
	_house_entrance.body_entered.connect(_on_house_entrance_entered)
	_house_entrance.body_exited.connect(_on_house_entrance_exited)
	add_child(_house_entrance)

func _on_house_entrance_entered(body: Node2D) -> void:
	if body is Player:
		_player_at_house_door = body as Player
		_try_enter_house()

func _on_house_entrance_exited(body: Node2D) -> void:
	if body == _player_at_house_door:
		_player_at_house_door = null

## Enter only while standing on the steps and walking north (into the door).
func _try_enter_house() -> void:
	var player := _player_at_house_door
	if _entering_house or player == null or not is_instance_valid(player):
		return
	if not player.is_walking or player.current_direction != Player.Direction.UP:
		return
	_entering_house = true
	GameManager.change_location("res://src/world/maps/PlayerHouse.tscn", "house_entrance")

## How far past the door (south) and past the roof (east) the camera still
## recentres the player. West and north run to the map origin: that corner is
## where the limit clamp parks the player under the quest panel (w5/w6).
const HOUSE_CAMERA_SOUTH_APRON := 220.0
const HOUSE_CAMERA_EAST_PAD := 180.0
const CAMERA_BASE_OFFSET := Vector2(0, -33)
## bottom HUD 124 screen px / zoom 0.75 plus a small gap.
const HUD_BOTTOM_CAMERA_MARGIN := GameConstants.HUD_BOTTOM_CAMERA_MARGIN
static func farm_core_camera_limits() -> Rect2i:
	# Top is 4 rows north of the wall so the highland/ramp top (y≈0-120) is not pinned under the HUD; those rows are cliff tiles.
	# Bottom is the south edge (1280) plus HUD_BOTTOM_CAMERA_MARGIN so row 18 clears the stamina panel.
	return Rect2i(0, -256, 1792, 1536 + HUD_BOTTOM_CAMERA_MARGIN)


## Rect2 of map limits (limit_left/top, size to limit_right/bottom).
static func camera_limit_rect(camera: Camera2D) -> Rect2:
	return Rect2(
		camera.limit_left,
		camera.limit_top,
		camera.limit_right - camera.limit_left,
		camera.limit_bottom - camera.limit_top
	)


## Neighbourhood where the view may slide past the map edge so the player stays
## centred. Outside it the offset is zero and the authored limits still hold.
static func house_camera_follow_region(door: Vector2, visual_center: Vector2, display_size: Vector2) -> Rect2:
	var east := maxf(visual_center.x + display_size.x * 0.5, door.x) + HOUSE_CAMERA_EAST_PAD
	var south := door.y + HOUSE_CAMERA_SOUTH_APRON
	return Rect2(Vector2.ZERO, Vector2(maxf(east, 1.0), maxf(south, 1.0)))


## Visible top-left is the limit clamp plus this offset. It must stay inside
## [limits.position, limits.end - screen_size]. screen_size is the visible
## world size (viewport / zoom). A non-zero offset used to undo the clamp and
## showed blue past x=0 / y=0, so this returns zero. An axis where the map is
## smaller than the screen keeps the centred clamp.
static func house_camera_follow_offset(player_pos: Vector2, follow_region: Rect2, limits: Rect2, screen_size: Vector2) -> Vector2:
	if screen_size.x <= 1.0 or screen_size.y <= 1.0:
		return Vector2.ZERO
	if not follow_region.has_point(player_pos):
		return Vector2.ZERO
	var desired := player_pos - screen_size * 0.5
	var clamped := desired
	if limits.size.x <= screen_size.x:
		clamped.x = limits.position.x + (limits.size.x - screen_size.x) * 0.5
	else:
		clamped.x = clampf(desired.x, limits.position.x, limits.end.x - screen_size.x)
	if limits.size.y <= screen_size.y:
		clamped.y = limits.position.y + (limits.size.y - screen_size.y) * 0.5
	else:
		clamped.y = clampf(desired.y, limits.position.y, limits.end.y - screen_size.y)
	# Clamp the visible top-left again. It already equals clamped, so the offset is zero.
	var visible := desired
	if limits.size.x > screen_size.x:
		visible.x = clampf(visible.x, limits.position.x, limits.end.x - screen_size.x)
	else:
		visible.x = clamped.x
	if limits.size.y > screen_size.y:
		visible.y = clampf(visible.y, limits.position.y, limits.end.y - screen_size.y)
	else:
		visible.y = clamped.y
	return visible - clamped


## Offset Godot adds after the limit clamp. Mid-map this is exactly base.
## On a limit edge it shrinks so the visible top-left stays inside limits.
## follow_region does not move the target; the house and open field share it.
static func camera_offset_for(player_pos: Vector2, follow_region: Rect2, limits: Rect2, screen_size: Vector2, base: Vector2) -> Vector2:
	if screen_size.x <= 1.0 or screen_size.y <= 1.0:
		return Vector2.ZERO
	var _follow_region := follow_region
	var clamped := _camera_top_left_in_limits(player_pos - screen_size * 0.5, limits, screen_size)
	var desired := player_pos + base - screen_size * 0.5
	var visible := _camera_top_left_in_limits(desired, limits, screen_size)
	return visible - clamped


## Godot's limit clamp of a view top-left. An axis smaller than the screen is centred.
static func _camera_top_left_in_limits(top_left: Vector2, limits: Rect2, screen_size: Vector2) -> Vector2:
	var clamped := top_left
	if limits.size.x <= screen_size.x:
		clamped.x = limits.position.x + (limits.size.x - screen_size.x) * 0.5
	else:
		clamped.x = clampf(top_left.x, limits.position.x, limits.end.x - screen_size.x)
	if limits.size.y <= screen_size.y:
		clamped.y = limits.position.y + (limits.size.y - screen_size.y) * 0.5
	else:
		clamped.y = clampf(top_left.y, limits.position.y, limits.end.y - screen_size.y)
	return clamped


## Greater Y draws in front. The house root sits on the foundation bottom.
static func actor_draws_in_front_of_house(actor_y: float, house_anchor_y: float) -> bool:
	return actor_y > house_anchor_y


func _process(_delta: float) -> void:
	_update_house_camera_follow()


func _align_house_draw_order() -> void:
	# Objects' absolute z is 7, so the whole sprite always covers the player.
	# Join Farm's Y-sort and draw the house at the player's z. The depth anchor
	# is already the foundation bottom.
	if map_root == null or layout_root == null:
		return
	map_root.y_sort_enabled = true
	var player := get_tree().get_first_node_in_group("player") as CanvasItem
	var actor_z := player.z_index if player != null else 0
	for item in _depth_sorted_objects():
		item.z_as_relative = false
		item.z_index = actor_z


## Objects-layer props the player can stand both north and south of. Their
## root is on (or near) the ground contact, so at the player's z they Y-sort
## against the feet. Left at Objects' absolute z 7, the ore boulder by the
## house painted over the player's waist even from the south.
func _depth_sorted_objects() -> Array[CanvasItem]:
	var out: Array[CanvasItem] = []
	if layout_root == null:
		return out
	var house := layout_root.get_node_or_null("PlayerHouseExterior") as CanvasItem
	if house != null:
		out.append(house)
	for node in layout_root.get_children():
		if node is Ore:
			out.append(node as CanvasItem)
	return out


## 挖碎的农场矿石从 FarmState 里认。节点摘掉，碰撞、提示、血条一起走。
func _apply_persisted_farm_ores() -> void:
	_tracked_farm_ores.clear()
	if layout_root == null:
		return
	var remove_nodes: Array[Node] = []
	for node in layout_root.get_children():
		if not node is Ore:
			continue
		var ore := node as Ore
		var ore_id := str(ore.name)
		if FarmState.is_farm_ore_depleted(ore_id):
			remove_nodes.append(ore)
			continue
		var saved_hp := FarmState.get_farm_ore_health(ore_id)
		if saved_hp > 0 and saved_hp < ore.max_health:
			ore.current_health = saved_hp
			if ore.health_bar:
				ore.health_bar.max_value = ore.max_health
				ore.health_bar.value = saved_hp
				ore.health_bar.visible = true
		var depleted_callback := _on_farm_ore_depleted.bind(ore_id)
		if not ore.ore_depleted.is_connected(depleted_callback):
			ore.ore_depleted.connect(depleted_callback)
		_tracked_farm_ores.append(ore)
	for node in remove_nodes:
		_remove_farm_ore(node)


func _on_farm_ore_depleted(ore_id: String) -> void:
	FarmState.note_farm_ore_depleted(ore_id)


func _remove_farm_ore(node: Node) -> void:
	var ore := node as Ore
	if ore:
		ore.visible = false
		ore.monitoring = false
		ore.monitorable = false
		ore.collision_layer = 0
		ore.collision_mask = 0
		if ore.interaction_hint:
			ore.interaction_hint.visible = false
		if ore.health_bar:
			ore.health_bar.visible = false
		if ore.collision_shape:
			ore.collision_shape.disabled = true
		if ore.solid_collision:
			ore.solid_collision.disabled = true
		var body := ore.get_node_or_null("SolidBody") as CollisionObject2D
		if body:
			body.collision_layer = 0
			body.collision_mask = 0
	var parent := node.get_parent()
	if parent:
		parent.remove_child(node)
	node.queue_free()


## ---- 玩家自铺土路（pave1b）----
## 格子是农场 64px 世界格（与 Ground 瓦片对齐），和田地的 PLOT 网格无关。
## 土路按四邻和对角自动拼接，region 查 dirt_path_atlas.json。
const PATH_CELL_SIZE := 64
const PATH_TEXTURE_PATH := "res://assets/sprites/tiles/dirt_path_atlas_alpha.png"
const PATH_ATLAS_JSON := "res://assets/sprites/tiles/dirt_path_atlas.json"
## 四邻 N=1 E=2 S=4 W=8；对角 NW=1 NE=2 SW=4 SE=8。角规则见 dirt_path_atlas.json。
const PATH_BIT_N := 1
const PATH_BIT_E := 2
const PATH_BIT_S := 4
const PATH_BIT_W := 8
const PATH_DIAG_NW := 1
const PATH_DIAG_NE := 2
const PATH_DIAG_SW := 4
const PATH_DIAG_SE := 8
## 地图原有土路（64px 世界格）。只画在 PlayerPaths 上，不写入 FarmState。
const MAP_ROADS: Array[Vector2i] = [
	Vector2i(4, 5), Vector2i(5, 5), Vector2i(6, 5), Vector2i(7, 5), Vector2i(8, 5),
	Vector2i(9, 5), Vector2i(10, 5), Vector2i(11, 5), Vector2i(12, 5), Vector2i(13, 5),
	Vector2i(14, 5), Vector2i(15, 5), Vector2i(16, 5), Vector2i(17, 5), Vector2i(18, 5),
	Vector2i(19, 5), Vector2i(20, 5), Vector2i(21, 5), Vector2i(22, 5), Vector2i(23, 5),
	Vector2i(13, 4),
	Vector2i(23, 4),
	Vector2i(20, 6), Vector2i(20, 7), Vector2i(20, 8), Vector2i(20, 9),
	Vector2i(21, 9), Vector2i(22, 9),
]

const SOUTH_EDGE_PROP_CELLS: Array[Vector2i] = [
	Vector2i(2, 18),
	Vector2i(5, 18),
	Vector2i(8, 18),
	Vector2i(11, 18),
	Vector2i(14, 18),
	Vector2i(17, 18),
	Vector2i(20, 18),
	Vector2i(23, 18),
	Vector2i(26, 18),
]

static var _path_atlas_tiles: Dictionary = {}
func _setup_player_paths() -> void:
	_path_layer = Node2D.new()
	_path_layer.name = "PlayerPaths"
	# 地面层：FarmMap 的 Ground(-3)/TerrainOverlay(-2) 之上，
	# TilledArea(-1)、装饰、物件和人物(0+) 之下。排在 FarmMap 后、篱笆前。
	_path_layer.z_index = -2
	_path_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_path_layer)
	if map_root != null:
		move_child(_path_layer, map_root.get_index() + 1)
	_rebuild_player_paths()


## 世界坐标所在的 64px 世界格。
func get_path_cell_at(world_position: Vector2) -> Vector2i:
	var local := world_position - global_position
	return Vector2i(floori(local.x / PATH_CELL_SIZE), floori(local.y / PATH_CELL_SIZE))


## 人站的那格朝面向方向的下一格。
func get_facing_path_cell(world_position: Vector2, facing: Vector2) -> Vector2i:
	return get_path_cell_at(world_position) + Vector2i(roundi(facing.x), roundi(facing.y))


func is_player_path(world_cell: Vector2i) -> bool:
	return FarmState.has_player_path(world_cell)


func is_map_road(world_cell: Vector2i) -> bool:
	return MAP_ROADS.has(world_cell)


## 地图原有路和玩家自铺路都参与自动拼接。
func is_path_cell(world_cell: Vector2i) -> bool:
	return is_map_road(world_cell) or is_player_path(world_cell)


## 铺一格土路。铺不了时弹 toast、返回 false，调用方不扣物品。
func try_place_path(world_cell: Vector2i) -> bool:
	var reason := _path_block_reason(world_cell)
	if not reason.is_empty():
		_show_notification(reason)
		return false
	if not FarmState.add_player_path(world_cell):
		_show_notification("这里已经铺了路")
		return false
	_add_path_sprite(world_cell)
	return true


## 只拆玩家铺的路。MAP_ROADS 上返回 false，精灵留着。
func try_remove_path(world_cell: Vector2i) -> bool:
	if is_map_road(world_cell):
		return false
	if not FarmState.remove_player_path(world_cell):
		return false
	_remove_path_sprite(world_cell)
	return true


## 空字符串 = 能铺。
func _path_block_reason(world_cell: Vector2i) -> String:
	if SOUTH_EDGE_PROP_CELLS.has(world_cell):
		return "这里有东西挡着，不能铺路"
	if is_map_road(world_cell) or FarmState.has_player_path(world_cell):
		return "这里已经铺了路"
	var rect := _path_cell_rect(world_cell)
	if map_root != null and not map_root.get_world_rect().encloses(rect):
		return "这里不能铺路"
	if _path_field_rect().has_point(rect.get_center()):
		return "田里不能铺路"
	if _path_cell_is_water(world_cell):
		return "水里不能铺路"
	if _path_cell_hits_solid(rect):
		return "这里有东西挡着，不能铺路"
	return ""


func _path_cell_rect(world_cell: Vector2i) -> Rect2:
	return Rect2(Vector2(world_cell * PATH_CELL_SIZE), Vector2(PATH_CELL_SIZE, PATH_CELL_SIZE))


## 田地网格（含已耕地）占的矩形，Farm 本地坐标。
## 铺路只看格子中心是否落在田里，避免田格与 64px 路网错开 32px 时把田北原有路整行挡住。
## 篱笆由 _path_cell_hits_solid 拦截。
func _path_field_rect() -> Rect2:
	var half := PLOT_SPACING * 0.5
	var top_left := PLOT_ORIGIN - Vector2(half, half)
	var size := Vector2(FarmState.GRID_WIDTH, FarmState.GRID_HEIGHT) * PLOT_SPACING
	return Rect2(top_left, size)


func _path_cell_is_water(world_cell: Vector2i) -> bool:
	var overlay := map_root.get_layer(&"terrain_overlay") as TileMapLayer if map_root != null else null
	if overlay == null:
		return false
	var center := global_position + _path_cell_rect(world_cell).get_center()
	return _is_farm_pond_water_cell(overlay, overlay.local_to_map(overlay.to_local(center)))


## 房子、树、树桩、矿石、出货箱、工作台、鸡舍/谷仓、篱笆、地图边界：
## 都是 WORLD 层的实体碰撞，直接用格子内缩 2px 的矩形去查。
func _path_cell_hits_solid(rect: Rect2) -> bool:
	if not is_inside_tree():
		return false
	var shape := RectangleShape2D.new()
	shape.size = rect.size - Vector2(4, 4)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, global_position + rect.get_center())
	query.collision_mask = PHYSICS_LAYERS.WORLD
	query.collide_with_bodies = true
	query.collide_with_areas = false
	return not get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


## 掩码转 region。cell 只决定 h/v/edge 奇偶和内部土的变体；diag 走 json 的角规则。
static func path_region_for_mask(mask: int, cell: Vector2i = Vector2i.ZERO, diag: int = 0) -> Rect2:
	return _path_region_named(_path_tile_name_for_mask(mask, cell, diag))


static func _path_tile_name_for_mask(mask: int, cell: Vector2i, diag: int) -> String:
	var suffix := "_b" if posmod(cell.x + cell.y, 2) == 1 else ""
	var nw := (diag & PATH_DIAG_NW) != 0
	var ne := (diag & PATH_DIAG_NE) != 0
	var sw := (diag & PATH_DIAG_SW) != 0
	var se := (diag & PATH_DIAG_SE) != 0
	match mask:
		15:
			var miss: Array[String] = []
			if not nw:
				miss.append("nw")
			if not ne:
				miss.append("ne")
			if not sw:
				miss.append("sw")
			if not se:
				miss.append("se")
			if miss.size() == 0 or miss.size() == 2:
				var dirt: Array[String] = ["path_dirt_a", "path_dirt_b", "path_dirt_c"]
				return dirt[posmod(cell.x + 2 * cell.y, 3)]
			if miss.size() == 1:
				return "path_inner_" + miss[0]
			return "path_cross"
		14:
			return ("path_edge_n" + suffix) if (se or sw) else "path_t_s"
		13:
			return ("path_edge_e" + suffix) if (nw or sw) else "path_t_w"
		11:
			return ("path_edge_s" + suffix) if (ne or nw) else "path_t_n"
		7:
			return ("path_edge_w" + suffix) if (ne or se) else "path_t_e"
		6:
			return "path_outer_nw" if se else "path_bend_es"
		12:
			return "path_outer_ne" if sw else "path_bend_sw"
		9:
			return "path_outer_se" if nw else "path_bend_wn"
		3:
			return "path_outer_sw" if ne else "path_bend_ne"
		5:
			return "path_v" + suffix
		10:
			return "path_h" + suffix
		1:
			return "path_end_n"
		2:
			return "path_end_e"
		4:
			return "path_end_s"
		8:
			return "path_end_w"
	return "path_end_s"


static func _path_region_named(tile_name: String) -> Rect2:
	var tiles := _path_atlas_tile_map()
	var pair = tiles.get(tile_name, [4, 1])
	var col := int(pair[0])
	var row := int(pair[1])
	return Rect2(col * PATH_CELL_SIZE, row * PATH_CELL_SIZE, PATH_CELL_SIZE, PATH_CELL_SIZE)


static func _path_atlas_tile_map() -> Dictionary:
	if not _path_atlas_tiles.is_empty():
		return _path_atlas_tiles
	var file := FileAccess.open(PATH_ATLAS_JSON, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		var tiles = parsed.get("tiles", {})
		if tiles is Dictionary and not tiles.is_empty():
			_path_atlas_tiles = tiles
	return _path_atlas_tiles


## Ramp-foot road cells. (23,3) is the ramp, so (23,4) takes PATH_BIT_N and the dirt joins the ramp with no grass gap.
const PATH_RAMP_FOOT_CELLS: Array[Vector2i] = [Vector2i(23, 4)]

## 按四邻 is_path_cell 和图集角规则选 region。纹理仍是 dirt_path_atlas_alpha.png。
func _pick_path_tile(world_cell: Vector2i) -> Rect2:
	var mask := 0
	if is_path_cell(world_cell + Vector2i(0, -1)) or PATH_RAMP_FOOT_CELLS.has(world_cell):
		mask |= PATH_BIT_N
	if is_path_cell(world_cell + Vector2i(1, 0)):
		mask |= PATH_BIT_E
	if is_path_cell(world_cell + Vector2i(0, 1)):
		mask |= PATH_BIT_S
	if is_path_cell(world_cell + Vector2i(-1, 0)):
		mask |= PATH_BIT_W
	var diag := 0
	if is_path_cell(world_cell + Vector2i(-1, -1)):
		diag |= PATH_DIAG_NW
	if is_path_cell(world_cell + Vector2i(1, -1)):
		diag |= PATH_DIAG_NE
	if is_path_cell(world_cell + Vector2i(-1, 1)):
		diag |= PATH_DIAG_SW
	if is_path_cell(world_cell + Vector2i(1, 1)):
		diag |= PATH_DIAG_SE
	return path_region_for_mask(mask, world_cell, diag)


## 铺或拆一格后，重选这一格和周围 8 格（对角决定 outer / edge / inner）。
func _refresh_path_regions(world_cell: Vector2i) -> void:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var cell := world_cell + Vector2i(dx, dy)
			var sprite = _path_sprites.get(cell)
			if sprite is Sprite2D and is_instance_valid(sprite):
				(sprite as Sprite2D).region_rect = _pick_path_tile(cell)


func _add_path_sprite(world_cell: Vector2i) -> void:
	if _path_layer == null or _path_sprites.has(world_cell):
		return
	if _path_texture == null:
		_path_texture = load(PATH_TEXTURE_PATH) as Texture2D
	var sprite := Sprite2D.new()
	sprite.name = "Path_%d_%d" % [world_cell.x, world_cell.y]
	sprite.texture = _path_texture
	sprite.region_enabled = true
	sprite.region_rect = _pick_path_tile(world_cell)
	sprite.centered = false
	sprite.position = Vector2(world_cell * PATH_CELL_SIZE)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_path_layer.add_child(sprite)
	_path_sprites[world_cell] = sprite
	_refresh_path_regions(world_cell)


func _remove_path_sprite(world_cell: Vector2i) -> void:
	var sprite = _path_sprites.get(world_cell)
	_path_sprites.erase(world_cell)
	if sprite is Node and is_instance_valid(sprite):
		(sprite as Node).queue_free()
	_refresh_path_regions(world_cell)


## 进场和读档（farm_reset）时重画地图原有路和玩家路。按四邻重选。
func _rebuild_player_paths() -> void:
	if _path_layer == null:
		return
	for sprite in _path_sprites.values():
		if sprite is Node and is_instance_valid(sprite):
			_path_layer.remove_child(sprite)
			(sprite as Node).queue_free()
	_path_sprites.clear()
	for cell in MAP_ROADS:
		_add_path_sprite(cell)
	for cell in FarmState.get_player_paths():
		_add_path_sprite(cell)
	for cell in _path_sprites.keys():
		var placed = _path_sprites.get(cell)
		if placed is Sprite2D and is_instance_valid(placed):
			(placed as Sprite2D).region_rect = _pick_path_tile(cell)


func _exit_tree() -> void:
	for ore in _tracked_farm_ores:
		if not is_instance_valid(ore):
			continue
		var ore_id := str(ore.name)
		if ore.is_depleted():
			FarmState.note_farm_ore_depleted(ore_id)
		else:
			FarmState.note_farm_ore_health(ore_id, ore.current_health, ore.max_health)


func _extend_sky_for_house_follow() -> void:
	var sky := get_node_or_null("SkyRect") as ColorRect
	if sky == null or map_root == null:
		return
	var bounds := map_root.get_world_rect()
	var margin := Vector2(720, 420)
	sky.position = bounds.position - margin
	sky.size = bounds.size + margin * 2.0


func _camera_visible_world_size(camera: Camera2D) -> Vector2:
	var screen := camera.get_viewport().get_visible_rect().size
	var zoom := camera.zoom
	if is_zero_approx(zoom.x) or is_zero_approx(zoom.y):
		return screen
	return Vector2(screen.x / zoom.x, screen.y / zoom.y)


func _update_house_camera_follow() -> void:
	if map_root == null:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		return
	var region := Rect2()
	var house := layout_root.get_node_or_null("PlayerHouseExterior") as HouseExterior if layout_root != null else null
	if house != null:
		region = house_camera_follow_region(
			house.get_door_global_position(),
			house.get_visual_center_global_position(),
			house.get_display_size()
		)
	camera.offset = camera_offset_for(
		player.global_position,
		region,
		camera_limit_rect(camera),
		_camera_visible_world_size(camera),
		CAMERA_BASE_OFFSET
	)


func _physics_process(_delta: float) -> void:
	if _player_at_house_door != null:
		_try_enter_house()

func get_house_door_position() -> Vector2:
	return _house_entrance.global_position if _house_entrance else Vector2(841, 286)


func _setup_village_exit() -> void:
	_village_exit = Area2D.new()
	_village_exit.name = "VillageExit"
	_village_exit.position = from_village_spawn.position + Vector2(100, 0)  # clear of from_village spawn (no instant bounce)
	_village_exit.collision_layer = 0
	_village_exit.collision_mask = PHYSICS_LAYERS.PLAYER
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(80, 160)
	collision.shape = shape
	_village_exit.add_child(collision)
	var label := Label.new()
	label.position = Vector2(-70, -110)
	label.size = Vector2(140, 30)
	label.text = "→ 前往村庄"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)
	_village_exit.add_child(label)
	_village_exit.body_entered.connect(_on_village_exit_entered)
	add_child(_village_exit)


func _on_village_exit_entered(body: Node2D) -> void:
	if body is Player:
		GameManager.change_location(VILLAGE_SCENE, "from_farm")

func _on_farm_cell_changed(coord: Vector2i) -> void:
	var plot: FarmPlot = farm_plots.get(coord)
	if plot:
		plot.refresh()

func _refresh_all_plots() -> void:
	for plot: FarmPlot in farm_plots.values():
		plot.refresh()

func _unhandled_input(event: InputEvent) -> void:
	if (
		OS.is_debug_build()
		and event is InputEventKey
		and event.pressed
		and not event.echo
		and (event as InputEventKey).keycode == DEBUG_SPAWN_ANIMALS_KEY
	):
		debug_spawn_animals()
		get_viewport().set_input_as_handled()
		return
	if (event.is_action_pressed("inventory") or event.is_action_pressed("journal")) and not GameManager.is_paused():
		var context := {}
		if event.is_action_pressed("inventory"):
			context["tab"] = "inventory"
		UIManager.open_screen("journal", context)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause"):
		# Esc belongs to the topmost UIManager screen/confirmation when one is open.
		if UIManager.has_open_modal():
			return
		if GameManager.is_paused():
			_close_pause_menu()
		else:
			GameManager.pause_game()
			pause_menu.visible = true
		get_viewport().set_input_as_handled()

func _close_pause_menu() -> void:
	pause_menu.visible = false
	GameManager.resume_game()

func _show_notification(message: String) -> void:
	if message.is_empty():
		return
	UIManager.show_toast(message, {}, "info")

## 农场池塘岸边（整圈水岸，不只 FishingSpot）拿水壶按空格/E 装满。
## 人已经站在钓鱼点里时返回 false，让 FishingSpot 自己装水，钓鱼逻辑不动。
func try_refill_watering_can_at_pond(player: Player) -> bool:
	if player == null or player.tool_manager == null:
		return false
	if not (player.tool_manager.get_current_tool() is WateringCan):
		return false
	if _fishing_spot_claims_player(player):
		return false
	if not is_beside_farm_pond(player.global_position):
		return false
	FishingSpot._refill_watering_can()
	return true


func _fishing_spot_claims_player(player: Player) -> bool:
	if map_root == null:
		return false
	var spot := map_root.find_child("FishingSpot", true, false)
	if spot == null:
		return false
	return bool(spot.get("is_player_in_range")) and spot.get("current_player") == player


## 站在农场池塘水格上，或与水格上下左右斜向相邻的那一圈岸上。
func is_beside_farm_pond(world_pos: Vector2) -> bool:
	var overlay := map_root.get_layer(&"terrain_overlay") as TileMapLayer if map_root != null else null
	if overlay == null:
		return false
	var cell := overlay.local_to_map(overlay.to_local(world_pos))
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if _is_farm_pond_water_cell(overlay, cell + Vector2i(dx, dy)):
				return true
	return false


func _is_farm_pond_water_cell(overlay: TileMapLayer, cell: Vector2i) -> bool:
	var atlas := overlay.get_cell_atlas_coords(cell)
	return atlas.y == 0 and atlas.x >= FarmTilesetBuilder.WATER_CENTER and atlas.x <= FarmTilesetBuilder.WATER_BOTTOM_RIGHT


## 获取指定位置的土壤地块
func get_soil_at_position(pos: Vector2) -> Soil:
	for soil in soil_plots:
		if soil.global_position.distance_to(pos) < 16.0:
			return soil
	return null

## 获取所有可种植的土壤
func get_plantable_soils() -> Array[Soil]:
	var result: Array[Soil] = []
	for soil in soil_plots:
		if soil.can_plant():
			result.append(soil)
	return result


## BUG-55: debug-only animal spawner (no save data or shop sells animals yet).
## Returns the spawned animals so tests can inspect them.
func debug_spawn_animals() -> Array[Animal]:
	var spawned: Array[Animal] = []
	if not OS.is_debug_build() or layout_root == null:
		return spawned
	var taken: Array[Vector2] = []
	for existing in get_tree().get_nodes_in_group("debug_spawned_animal"):
		if existing is Node2D:
			taken.append((existing as Node2D).global_position)
	for scene_path in DEBUG_ANIMAL_SCENES:
		var packed := load(scene_path) as PackedScene
		var animal := packed.instantiate() as Animal if packed else null
		if animal == null:
			continue
		var spot := _find_debug_animal_spot(taken)
		if spot == Vector2.INF:
			animal.free()
			continue
		taken.append(spot)
		animal.add_to_group("debug_spawned_animal")
		actor_layer.add_child(animal)
		animal.set_home_position(spot)
		animal.go_outside()
		spawned.append(animal)
	print("[Farm] DEBUG F9 spawned %d animals" % spawned.size())
	_show_notification("调试：生成了 %d 只动物" % spawned.size())
	return spawned


func _find_debug_animal_spot(taken: Array[Vector2]) -> Vector2:
	var space := get_world_2d().direct_space_state
	var probe := CircleShape2D.new()
	probe.radius = DEBUG_ANIMAL_CLEARANCE
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = probe
	query.collision_mask = PHYSICS_LAYERS.WORLD | PHYSICS_LAYERS.PLAYER | PHYSICS_LAYERS.NPC
	query.collide_with_areas = false
	for ring in range(0, 6):
		var count := maxi(1, ring * 8)
		for i in range(count):
			var angle := TAU * float(i) / float(count)
			var spot := DEBUG_ANIMAL_AREA_CENTER + Vector2(cos(angle), sin(angle)) * ring * 72.0
			var clear := true
			for other in taken:
				if other.distance_to(spot) < DEBUG_ANIMAL_CLEARANCE * 2.0:
					clear = false
					break
			if not clear:
				continue
			query.transform = Transform2D(0.0, spot)
			if space.intersect_shape(query, 1).is_empty():
				return spot
	return Vector2.INF
