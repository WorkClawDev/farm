extends Node2D
class_name PlayerHouse

## PlayerHouse - 玩家房屋场景
## 可升级的房屋内部，包含家具系统和升级功能

const GameConstants = preload("res://src/core/constants/GameConstants.gd")
const HouseConstants = preload("res://src/core/constants/HouseConstants.gd")
const HUDScene = preload("res://src/ui/hud/HUD.tscn")
const HotkeyBarScene = preload("res://src/ui/hud/HotkeyBar.tscn")
const ToolDisplayScene = preload("res://src/ui/hud/ToolDisplay.tscn")
const QuestTrackerScene = preload("res://src/ui/hud/QuestTracker.tscn")
const MapMenuInput = preload("res://src/world/maps/MapMenuInput.gd")
const IllustratedMapBackdropScene = preload("res://src/world/maps/IllustratedMapBackdrop.gd")
const WorldCollisionLayoutScene = preload("res://src/world/maps/WorldCollisionLayout.gd")
const InteractPromptScript = preload("res://src/ui/components/InteractPrompt.gd")
const ExitSignScript = preload("res://src/world/maps/ExitSign.gd")
const DOORMAT_TEXTURE := "res://assets/sprites/props/doormat.png"
const EXIT_MOUTH_PAD := 32.0

const BED_ATLAS_PATH := "res://assets/private/topdown_farm/interior/x4/hero_home/Interior_x4.png"
## Interior_x4 是 4px/像素，显示用 0.5 对齐角色的 2px 密度
## Not preloaded: ResourceLoader.exists skips the sprite when the private submodule is absent.
const BED_REGION := Rect2(268, 64, 92, 156)
const BED_DISPLAY_SCALE := 0.5
const WARDROBE_REGION := Rect2(408, 72, 76, 108) # I2
const TABLE_REGION := Rect2(528, 232, 104, 128) # I7
const CHAIR_FACE_RIGHT_REGION := Rect2(548, 636, 44, 100) # I14, faces right
const CHAIR_FACE_LEFT_REGION := Rect2(756, 636, 44, 100) # I16, faces left
const FOOD_SHELF_REGION := Rect2(88, 404, 204, 220) # I10 full food shelf
## Southeast floor, west edge x=516. The door (x≈400) to the bed stays outside the sprite.
## Feet are the Y-sort origin, so a player standing in front (larger Y) draws on top.
const FOOD_SHELF_FEET := Vector2(618, 428)

var tile_map: TileMap = null # Legacy builder compatibility; no longer part of the runtime scene.
@onready var map_root: EditableMap2D = $PlayerHouseMap
@onready var player_spawn: MapMarker2D = map_root.get_marker(&"player_spawn")
@onready var furniture_container: Node2D = $FurnitureContainer
@onready var room_extensions: Node2D = $RoomExtensions
@onready var exit_area: Area2D = $ExitArea
@onready var interaction_zones: Node2D = $InteractionZones

var time_display: Control
var ui_canvas: CanvasLayer
var house_data: Dictionary = {}

var _exit_to_village := false
var _in_bed_zone := false
var _in_upgrade_zone := false
var _exit_sign: Label

func _ready() -> void:
	print("[PlayerHouse] Scene loaded")
	_setup_map()
	_setup_ui()
	_setup_house_data()
	_connect_signals()
	_apply_house_upgrades()
	_setup_furniture()
	_setup_bed_sprite()
	_setup_bed_zone()
	_setup_bed_prompt()
	_setup_exit_guide()
	# Leave by the door you came in through (BUG-40): the village door or the farm.
	_exit_to_village = GameManager.current_spawn_point == "village_house_entrance"
	_show_village_home_hint()
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player:
		player.global_position = player_spawn.global_position


## Village door opens a furnished home, not the shop.
static func village_home_hint(spawn_point: String) -> String:
	if spawn_point == "village_house_entrance":
		return "这是住家，商店在外面找莉莉"
	return ""

static func upgrade_station_hint() -> String:
	return "房屋升级暂未开放"

func _show_village_home_hint() -> void:
	var spawn := GameManager.current_spawn_point if GameManager else ""
	var text := village_home_hint(spawn)
	if text.is_empty() or UIManager == null:
		return
	UIManager.show_toast(text, {}, "info")


const BED_ZONE_PAD := 40.0


## Bed sleep zone covers the bed's left, right and foot sides (not the headboard).
func _bed_rect() -> Rect2:
	if map_root == null:
		return Rect2()
	var shape_node := map_root.get_node_or_null("Collision/Bed/CollisionShape2D") as CollisionShape2D
	if shape_node == null:
		return Rect2()
	var rect_shape := shape_node.shape as RectangleShape2D
	if rect_shape == null:
		return Rect2()
	return Rect2(shape_node.global_position - rect_shape.size * 0.5, rect_shape.size)


func _setup_bed_zone() -> void:
	if interaction_zones == null:
		return
	var shape_node := interaction_zones.get_node_or_null("BedZone/CollisionShape2D") as CollisionShape2D
	var bed := _bed_rect()
	if shape_node == null or bed.size == Vector2.ZERO:
		return
	var zone := Rect2(bed.position.x - BED_ZONE_PAD, bed.position.y, bed.size.x + BED_ZONE_PAD * 2.0, bed.size.y + BED_ZONE_PAD)
	var shape := RectangleShape2D.new()
	shape.size = zone.size
	shape_node.shape = shape
	shape_node.global_position = zone.get_center()


func _player_faces_bed(player: Node2D) -> bool:
	if player == null or not player.has_method("_get_direction_vector"):
		return true
	var bed := _bed_rect()
	if bed.size == Vector2.ZERO or bed.has_point(player.global_position):
		return true
	var nearest := Vector2(clampf(player.global_position.x, bed.position.x, bed.end.x), clampf(player.global_position.y, bed.position.y, bed.end.y))
	var to_bed := (nearest - player.global_position).normalized()
	var dir: Vector2 = player.call("_get_direction_vector")
	return dir.dot(to_bed) > 0.3

func _bed_prompt_available(player: Node2D) -> bool:
	return _in_bed_zone and _player_faces_bed(player)

## Same InteractPrompt bubble as the workbench, shipping bin, and stove.
func _setup_bed_prompt() -> void:
	if interaction_zones == null:
		return
	var zone := interaction_zones.get_node_or_null("BedZone") as Node2D
	if zone == null:
		return
	var anchor: Node2D = zone
	if furniture_container != null:
		var bed := furniture_container.get_node_or_null("BedSprite") as Node2D
		if bed != null and bed.get_node_or_null("Sprite2D") != null:
			anchor = bed
	if anchor.get_node_or_null("InteractPrompt") != null or zone.get_node_or_null("InteractPrompt") != null:
		return
	InteractPromptScript.attach(anchor, "睡觉", InteractPromptScript.sprite_top(anchor), func(): return _bed_prompt_available(get_tree().get_first_node_in_group("player") as Node2D))


func _setup_map() -> void:
	for issue in map_root.validate():
		if issue.severity == MapValidationIssue.Severity.ERROR:
			push_error("[PlayerHouseMap:%s] %s" % [issue.code, issue.message])
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player:
		map_root.apply_camera_limits(player.get_node_or_null("Camera2D") as Camera2D)
	print("[PlayerHouse] Authored map loaded: ", map_root.map_id)

func _setup_tilemap() -> void:
	if tile_map == null:
		return

	tile_map.scale = Vector2(GameConstants.TILE_RENDER_SCALE, GameConstants.TILE_RENDER_SCALE)

	if tile_map.tile_set == null or tile_map.tile_set.get_source_count() == 0:
		tile_map.tile_set = IndoorTilesetBuilder.build_tileset()

	tile_map.clear()
	var wood_floor := IndoorTilesetBuilder.TileCoord.WOOD_FLOOR
	var wall := IndoorTilesetBuilder.TileCoord.WALLPAPER_CREAM
	var rug := IndoorTilesetBuilder.TileCoord.CARPET_RED
	var bed := IndoorTilesetBuilder.TileCoord.BED_DOUBLE
	var table := IndoorTilesetBuilder.TileCoord.TABLE
	var chest := IndoorTilesetBuilder.TileCoord.CHEST
	var stove := IndoorTilesetBuilder.TileCoord.STOVE
	var fireplace := IndoorTilesetBuilder.TileCoord.FIREPLACE

	for y in range(HouseConstants.MAP_TILES_Y):
		for x in range(HouseConstants.MAP_TILES_X):
			var tile := wood_floor
			if x < HouseConstants.BORDER_THICKNESS or y < HouseConstants.BORDER_THICKNESS or x >= HouseConstants.MAP_TILES_X - HouseConstants.BORDER_THICKNESS or y >= HouseConstants.MAP_TILES_Y - HouseConstants.BORDER_THICKNESS:
				tile = wall
			tile_map.set_cell(0, Vector2i(x, y), 0, IndoorTilesetBuilder.get_coord(tile))

	for y in range(HouseConstants.RUG_Y_MIN, HouseConstants.RUG_Y_MAX + 1):
		for x in range(HouseConstants.RUG_X_MIN, HouseConstants.RUG_X_MAX + 1):
			tile_map.set_cell(0, Vector2i(x, y), 0, IndoorTilesetBuilder.get_coord(rug))

	tile_map.set_cell(2, HouseConstants.BED_POSITION, 0, IndoorTilesetBuilder.get_coord(bed))
	tile_map.set_cell(2, HouseConstants.TABLE_POSITION, 0, IndoorTilesetBuilder.get_coord(table))
	tile_map.set_cell(2, HouseConstants.CHEST_POSITION, 0, IndoorTilesetBuilder.get_coord(chest))
	tile_map.set_cell(2, HouseConstants.STOVE_POSITION, 0, IndoorTilesetBuilder.get_coord(stove))
	tile_map.set_cell(2, HouseConstants.FIREPLACE_POSITION, 0, IndoorTilesetBuilder.get_coord(fireplace))

func _setup_illustrated_backdrop() -> void:
	tile_map.visible = false
	var backdrop := IllustratedMapBackdropScene.new()
	backdrop.setup("house")
	add_child(backdrop)
	move_child(backdrop, 0)

func _setup_world_collision() -> void:
	var collision_layout := WorldCollisionLayoutScene.new()
	collision_layout.setup("house")
	add_child(collision_layout)

func _setup_ui() -> void:
	var hud := HUDScene.instantiate()
	add_child(hud)
	hud.add_child(HotkeyBarScene.instantiate())
	hud.add_child(ToolDisplayScene.instantiate())
	var quest_tracker := QuestTrackerScene.instantiate()
	quest_tracker.position = Vector2(16, 70)
	hud.add_child(quest_tracker)
	hud.add_child(MapMenuInput.new())  # Esc / J, same as Village
	print("[PlayerHouse] Unified HUD added")

func _setup_house_data() -> void:
	# 初始化默认房屋数据
	house_data = {
		"level": 1,
		"rooms": ["main"],  # main, bedroom, kitchen, storage
		"furniture": {},
		"decorations": []
	}

func _connect_signals() -> void:
	if exit_area:
		exit_area.body_entered.connect(_on_exit_area_entered)

	# 连接床的交互
	var bed_zone = interaction_zones.get_node_or_null("BedZone")
	if bed_zone:
		bed_zone.body_entered.connect(_on_bed_zone_entered)
		bed_zone.body_exited.connect(_on_bed_zone_exited)

	# 连接升级站交互
	var upgrade_station = interaction_zones.get_node_or_null("UpgradeStation")
	if upgrade_station:
		upgrade_station.body_entered.connect(_on_upgrade_station_entered)
		upgrade_station.body_exited.connect(_on_upgrade_station_exited)

	# 连接EventBus信号
	if EventBus:
		get_node("/root/EventBus").player.spawn_point_changed.connect(_on_spawn_point_changed)

	print("[PlayerHouse] Signals connected")

func _on_exit_area_entered(body: Node2D) -> void:
	if body is Player:
		if _exit_to_village:
			GameManager.change_location("res://src/world/maps/Village.tscn", "from_house")
			print("[PlayerHouse] Player exiting to village")
		else:
			GameManager.change_location("res://src/world/maps/Farm.tscn", "house_exit")
			print("[PlayerHouse] Player exiting to farm")

func _on_bed_zone_entered(body: Node2D) -> void:
	if body is Player:
		_in_bed_zone = true

func _on_bed_zone_exited(body: Node2D) -> void:
	if body is Player:
		_in_bed_zone = false
		if UIManager and UIManager.has_open_confirmation():
			UIManager.close_top_screen()

func _on_upgrade_station_entered(body: Node2D) -> void:
	if body is Player:
		_in_upgrade_zone = true

func _on_upgrade_station_exited(body: Node2D) -> void:
	if body is Player:
		_in_upgrade_zone = false

func _input(event: InputEvent) -> void:
	# BUG-8: popup only on a fresh interact press while inside the zone.
	if _in_bed_zone:
		if event.is_echo() or not event.is_action_pressed("interact"):
			return
		if UIManager == null or UIManager.has_open_confirmation():
			return
		if GameManager.current_state != GameManager.GameState.PLAYING:
			return
		if not _player_faces_bed(get_tree().get_first_node_in_group("player") as Node2D):
			return
		get_viewport().set_input_as_handled()
		_show_sleep_dialog()
		return
	if not _in_upgrade_zone or event.is_echo() or not event.is_action_pressed("interact"):
		return
	if UIManager != null and UIManager.has_open_confirmation():
		return
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
	get_viewport().set_input_as_handled()
	_show_upgrade_ui()

func _show_sleep_dialog() -> void:
	UIManager.show_confirmation({
		"title": "休息",
		"message": "要睡觉到第二天吗？体力会完全恢复，出货箱中的物品也会结算。",
		"confirm_key": "ui.common.confirm",
		"cancel_key": "ui.common.cancel",
		"on_confirm": Callable(self, "_on_sleep_confirmed"),
		"on_cancel": Callable(self, "_on_sleep_canceled"),
		"focus_confirm": true,
	})

func _on_sleep_confirmed() -> void:
	GameManager.advance_day("sleep")

func _on_sleep_canceled() -> void:
	print("[PlayerHouse] Sleep canceled")

func _show_upgrade_ui() -> void:
	if HouseUpgradeSystem and HouseUpgradeSystem.has_method("open_upgrade_ui"):
		HouseUpgradeSystem.open_upgrade_ui()
		return
	if UIManager == null:
		return
	var toast_args: Dictionary = {}
	UIManager.show_toast(upgrade_station_hint(), toast_args, "info")

func _apply_house_upgrades() -> void:
	# 根据房屋等级和已解锁房间更新场景
	if HouseUpgradeSystem:
		var current_level = HouseUpgradeSystem.get_house_level()
		var unlocked_rooms = HouseUpgradeSystem.get_unlocked_rooms()

		# 更新TileMap或显示/隐藏房间节点
		_update_house_layout(current_level, unlocked_rooms)

		print("[PlayerHouse] Applied house level: ", current_level)

func _update_house_layout(level: int, rooms: Array) -> void:
	# 根据等级和房间调整房屋布局
	# Level 1: 基础房间
	# Level 2: 添加厨房
	# Level 3: 添加卧室
	# Level 4: 添加储藏室

	match level:
		1:
			# 基础布局
			pass
		2:
			# 显示厨房
			_enable_room("kitchen")
		3:
			# 显示卧室
			_enable_room("bedroom")
		4:
			# 显示储藏室
			_enable_room("storage")

func _enable_room(room_name: String) -> void:
	# 启用指定房间
	if room_extensions:
		var room = room_extensions.get_node_or_null(room_name)
		if room:
			room.visible = true
			room.process_mode = Node.PROCESS_MODE_INHERIT

func _setup_furniture() -> void:
	# 设置已放置的家具
	var furniture_system = get_node_or_null("/root/FurnitureSystem")
	if furniture_system and furniture_system.has_method("setup_house_furniture"):
		furniture_system.setup_house_furniture(self)

func get_spawn_position() -> Vector2:
	return player_spawn.global_position

func get_save_state() -> Dictionary:
	return {"farm": FarmState.get_save_state()}

func load_save_state(data: Dictionary) -> void:
	if data.has("farm"):
		FarmState.load_save_state(data.farm)

func get_furniture_container() -> Node2D:
	return furniture_container

func _on_spawn_point_changed(spawn_point: String) -> void:
	if spawn_point in ["house_entrance", "village_house_entrance"]:
		# 玩家从农场进入房屋
		if player_spawn:
			var player = get_tree().current_scene.find_child("Player", true, false)
			if player:
				player.global_position = player_spawn.global_position

## 保存房屋状态
func save_state() -> Dictionary:
	return {
		"level": house_data.get("level", 1),
		"rooms": house_data.get("rooms", ["main"]),
		"furniture": house_data.get("furniture", {}),
		"decorations": house_data.get("decorations", [])
	}

## 加载房屋状态
func load_state(data: Dictionary) -> void:
	house_data = data
	_apply_house_upgrades()
	_setup_furniture()

## Visual furniture only. Bed feet and the sleep prompt are unchanged.
func _setup_bed_sprite() -> void:
	if furniture_container == null or not ResourceLoader.exists(BED_ATLAS_PATH):
		return
	var atlas := load(BED_ATLAS_PATH) as Texture2D
	if atlas == null:
		return
	# Foot origin joins the player Y-sort, so someone standing at the foot draws in front.
	y_sort_enabled = true
	furniture_container.y_sort_enabled = true
	var marker := furniture_container.get_node_or_null("BedPosition") as Node2D
	var feet := Vector2(HouseConstants.BED_POSITION) * float(GameConstants.WORLD_TILE_SIZE)
	if marker != null:
		feet = furniture_container.to_local(marker.global_position)
	_spawn_interior_sprite("BedSprite", BED_REGION, feet, atlas)
	_setup_extra_furniture(atlas)

## Wardrobe, table, and chairs are sprites only. The food shelf is solid and stays off the bed.
func _setup_extra_furniture(atlas: Texture2D) -> void:
	var table_feet := _furniture_feet("TablePosition", Vector2(400, 200))
	_spawn_interior_sprite("TableSprite", TABLE_REGION, table_feet, atlas)
	# I14 faces right (west of the table). I16 faces left (east). 26 + 11 + 4px gap.
	_spawn_interior_sprite("ChairWestSprite", CHAIR_FACE_RIGHT_REGION, table_feet + Vector2(-82.0 * BED_DISPLAY_SCALE, 0), atlas)
	_spawn_interior_sprite("ChairEastSprite", CHAIR_FACE_LEFT_REGION, table_feet + Vector2(82.0 * BED_DISPLAY_SCALE, 0), atlas)
	_spawn_interior_sprite("WardrobeSprite", WARDROBE_REGION, _furniture_feet("ChestPosition", Vector2(600, 200)), atlas)
	_spawn_food_shelf(atlas)

func _furniture_feet(marker_name: String, fallback: Vector2) -> Vector2:
	var marker := furniture_container.get_node_or_null(marker_name) as Node2D
	if marker == null:
		return fallback
	return furniture_container.to_local(marker.global_position)

func _spawn_interior_sprite(node_name: String, region: Rect2, feet_local: Vector2, atlas: Texture2D) -> void:
	var texture := AtlasTexture.new()
	texture.atlas = atlas
	texture.region = region
	var root := Node2D.new()
	root.name = node_name
	root.position = feet_local
	furniture_container.add_child(root)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture = texture
	sprite.centered = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2(BED_DISPLAY_SCALE, BED_DISPLAY_SCALE)
	var display_h := region.size.y * BED_DISPLAY_SCALE
	sprite.position = Vector2(0.0, -display_h * 0.5)
	root.add_child(sprite)

func _spawn_food_shelf(atlas: Texture2D) -> void:
	# Southeast floor. The door-to-bed lane stays west of the sprite.
	# Feet are the Y-sort origin, so a player standing in front draws on top.
	_spawn_interior_sprite("FoodShelfSprite", FOOD_SHELF_REGION, FOOD_SHELF_FEET, atlas)
	var root := furniture_container.get_node_or_null("FoodShelfSprite") as Node2D
	if root == null:
		return
	var size := FOOD_SHELF_REGION.size * BED_DISPLAY_SCALE
	var body := StaticBody2D.new()
	body.name = "ShelfCollision"
	body.collision_layer = 1
	body.collision_mask = 0
	var shape_node := CollisionShape2D.new()
	shape_node.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = size
	shape_node.shape = shape
	shape_node.position = Vector2(0.0, -size.y * 0.5)
	body.add_child(shape_node)
	root.add_child(body)

## Door mat and a wider mouth so the way out is easy to find. The mat has no collision.
func _setup_exit_guide() -> void:
	_widen_exit_mouth()
	_spawn_doormat()
	_setup_exit_prompt()


func _widen_exit_mouth() -> void:
	if exit_area == null:
		return
	var shape_node := exit_area.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null:
		return
	var rect := shape_node.shape as RectangleShape2D
	if rect == null:
		return
	# BedZone and UpgradeStation share this resource.
	var widened := rect.duplicate() as RectangleShape2D
	widened.size = Vector2(rect.size.x + EXIT_MOUTH_PAD * 2.0, rect.size.y)
	shape_node.shape = widened


func _spawn_doormat() -> void:
	if map_root == null or exit_area == null or not ResourceLoader.exists(DOORMAT_TEXTURE):
		return
	var layer := map_root.get_layer(&"decoration") as Node2D
	if layer == null or layer.get_node_or_null("Doormat") != null:
		return
	var texture := load(DOORMAT_TEXTURE) as Texture2D
	if texture == null:
		return
	var sprite := Sprite2D.new()
	sprite.name = "Doormat"
	sprite.texture = texture
	sprite.centered = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Floor decal: absolute z under the player, outside the actor Y-sort.
	sprite.z_as_relative = false
	sprite.z_index = -1
	sprite.y_sort_enabled = false
	# Bottom edge sits on the exit point, so the mat lies directly above it.
	var mat_world := exit_area.global_position + Vector2(0, -texture.get_height() * 0.5)
	sprite.position = layer.to_local(mat_world)
	layer.add_child(sprite)


func _setup_exit_prompt() -> void:
	if exit_area == null or exit_area.get_node_or_null("ExitHint") != null:
		return
	var hint := Area2D.new()
	hint.name = "ExitHint"
	hint.position = Vector2(0, -48)
	hint.collision_layer = 0
	hint.collision_mask = 2
	hint.monitorable = false
	var shape_node := CollisionShape2D.new()
	shape_node.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	# Approach band above the exit. The spawn at y=300 stays outside.
	shape.size = Vector2(192, 112)
	shape_node.shape = shape
	hint.add_child(shape_node)
	exit_area.add_child(hint)
	hint.body_entered.connect(_on_exit_hint_body_entered)
	hint.body_exited.connect(_on_exit_hint_body_exited)
	_exit_sign = ExitSignScript.attach(exit_area, "↓ 出门", Vector2(0, -88))
	if _exit_sign:
		_exit_sign.visible = false
		_exit_sign.z_as_relative = false
		_exit_sign.z_index = 100


func _on_exit_hint_body_entered(body: Node2D) -> void:
	if body is Player and _exit_sign:
		_exit_sign.visible = true


func _on_exit_hint_body_exited(body: Node2D) -> void:
	if body is Player and _exit_sign:
		_exit_sign.visible = false
