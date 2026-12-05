extends Node2D
class_name Village

## Village - 村庄场景
## 玩家与NPC交互、购物的主要场所

const GameConstants = preload("res://src/core/constants/GameConstants.gd")
const IllustratedMapBackdropScene = preload("res://src/world/maps/IllustratedMapBackdrop.gd")
const WorldCollisionLayoutScene = preload("res://src/world/maps/WorldCollisionLayout.gd")
const HUDScene = preload("res://src/ui/hud/HUD.tscn")
const HotkeyBarScene = preload("res://src/ui/hud/HotkeyBar.tscn")
const ToolDisplayScene = preload("res://src/ui/hud/ToolDisplay.tscn")
const QuestTrackerScene = preload("res://src/ui/hud/QuestTracker.tscn")
const PauseMenuScene = preload("res://src/ui/menus/PauseMenu.tscn")
const DayNightTint = preload("res://src/world/maps/DayNightTint.gd")
var tile_map: TileMap = null # Legacy builder compatibility; no longer part of the runtime scene.
@onready var map_root: EditableMap2D = $VillageMap
@onready var player_spawn: MapMarker2D = map_root.get_marker(&"player_spawn")

# 场景切换目标
const FARM_SCENE = "res://src/world/maps/Farm.tscn"
const TRANSITION_TARGETS := {
	"ToFarmArea": ["res://src/world/maps/Farm.tscn", "from_village"],
	"ToPlayerHouseArea": ["res://src/world/maps/PlayerHouse.tscn", "village_house_entrance"],
	"ToBeachArea": ["res://src/world/maps/Beach.tscn", "from_village"],
	"ToForestArea": ["res://src/world/maps/Forest.tscn", "from_village"],
	"ToMineArea": ["res://src/world/maps/Mine.tscn", "from_village"],
}
const EXIT_SIGNS := {
	"ToFarmArea": "← 农场",
	"ToBeachArea": "海滩 →",
	"ToForestArea": "↑ 森林",
	"ToMineArea": "↓ 矿洞",
	"ToPlayerHouseArea": "⌂ 住家 [空格/E]",
}
## The mine exit is a band along the bottom edge; its sign sits just above it.
const EXIT_SIGN_OFFSETS := {
	"ToMineArea": Vector2(0, -44),
}
## West of BeachSignBoard so returning from the beach is not covered by the sign.
const FROM_BEACH_SPAWN := Vector2(1020, 690)

# NPC管理器
var npc_manager: NPCManager = null
var _map_built: bool = false  # 防止重复构建
var pause_menu: PauseMenu

func _ready() -> void:
	print("[Village] Scene loaded")
	_setup_map()
	_setup_ui()
	add_child(DayNightTint.new())  # night tint (round 7)
	_connect_transition_areas()
	_add_shop_guides()
	# Also on GameManager.change_location (farm/house -> village), which does not go
	# through SceneTransition: the scene's villagers get registered and placed by
	# schedule, once (BUG-44).
	_setup_npc_manager()

	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player:
		match GameManager.current_spawn_point:
			"from_farm":
				player.global_position = Vector2(150, 300)
			# Arrive next to the exit you came through (BUG-32); the old mine spawn
			# was inside the north-east building.
			"from_beach":
				player.global_position = FROM_BEACH_SPAWN
			"from_forest":
				player.global_position = Vector2(410, -20)
			# East of SW building + Tree10 corridor (BUG-53); still above ToMineArea.
			"from_mine":
				player.global_position = Vector2(520, 880)
			# The house door on the lower road (BUG-40).
			"from_house":
				player.global_position = Vector2(470, 575)
			_:
				player.global_position = player_spawn.global_position
	AudioManager.update_location_bgm("village")

static func camera_limit_bottom_with_hud(map_bottom: int) -> int:
	return map_bottom + GameConstants.HUD_BOTTOM_CAMERA_MARGIN

func _process(_delta: float) -> void:
	var player: Node2D = get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var camera: Camera2D = player.get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		return
	apply_edge_camera_offset(player, camera)

## South edge only. Mid-map stays on the Player.tscn offset (0, -33).
## Against the bottom limit, offset.y eases from -33 toward 0 so the view
## stops on that limit instead of sitting above it (south feet under the HUD).
## North, east, and west keep (0, -33). Farm.camera_offset_for also pulls y
## toward 0 on the top limit; that pull is not applied.
static func apply_edge_camera_offset(player: Node2D, camera: Camera2D) -> void:
	if player == null or camera == null or not camera.is_inside_tree():
		return
	var zoom: Vector2 = camera.zoom
	if is_zero_approx(zoom.x) or is_zero_approx(zoom.y):
		return
	var view_px: Vector2 = camera.get_viewport().get_visible_rect().size
	if view_px.x <= 1.0 or view_px.y <= 1.0:
		return
	var screen: Vector2 = Vector2(view_px.x / zoom.x, view_px.y / zoom.y)
	var base: Vector2 = Farm.CAMERA_BASE_OFFSET
	var limits: Rect2 = Farm.camera_limit_rect(camera)
	var fitted: Vector2 = Farm.camera_offset_for(
		player.global_position,
		Rect2(),
		limits,
		screen,
		base
	)
	var offset: Vector2 = base
	var bottom_top: float = limits.end.y - screen.y
	var unoffset_top: float = player.global_position.y - screen.y * 0.5
	var south_bites: bool = limits.size.y > screen.y and unoffset_top > bottom_top
	if south_bites and fitted.y > base.y:
		offset.y = fitted.y
	camera.offset = offset

func _setup_map() -> void:
	for issue in map_root.validate():
		if issue.severity == MapValidationIssue.Severity.ERROR:
			push_error("[VillageMap:%s] %s" % [issue.code, issue.message])
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player:
		var village_camera := player.get_node_or_null("Camera2D") as Camera2D
		map_root.apply_camera_limits(village_camera)
		if village_camera != null:
			village_camera.limit_bottom = camera_limit_bottom_with_hud(village_camera.limit_bottom)
	print("[Village] Authored map loaded: ", map_root.map_id)

func _setup_tilemap() -> void:
	tile_map.scale = Vector2(GameConstants.TILE_RENDER_SCALE, GameConstants.TILE_RENDER_SCALE)
	# 确保 TileMap 格式正确
	
	# 确保有 4 层
	# Layer 0: 地面
	# Layer 1: 建筑/墙体
	# Layer 2: 装饰/物品
	# Layer 3: 碰撞层
	
	if tile_map.tile_set == null:
		var tile_set: TileSet = TileSet.new()
		tile_set.resource_name = "VillageTileSet"
		tile_map.tile_set = tile_set
	
	# 清理旧 atlas sources（如果有的话）
	if tile_map.tile_set.get_source_count() > 0:
		for i in range(tile_map.tile_set.get_source_count() - 1, -1, -1):
			tile_map.tile_set.remove_source(i)
	
	print("[Village] TileMap setup complete, format: ", tile_map.format)

func _setup_illustrated_backdrop() -> void:
	tile_map.visible = false
	var backdrop := IllustratedMapBackdropScene.new()
	backdrop.setup("village")
	add_child(backdrop)
	move_child(backdrop, 0)

func _setup_world_collision() -> void:
	var collision_layout := WorldCollisionLayoutScene.new()
	collision_layout.setup("village")
	add_child(collision_layout)

func _setup_npc_manager() -> void:
	npc_manager = get_node_or_null("/root/NPCManager")
	if npc_manager:
		npc_manager.set_current_scene(self)
		print("[Village] NPC Manager initialized")

func _setup_ui() -> void:
	var hud := HUDScene.instantiate()
	add_child(hud)
	hud.add_child(HotkeyBarScene.instantiate())
	hud.add_child(ToolDisplayScene.instantiate())
	var quest_tracker := QuestTrackerScene.instantiate()
	quest_tracker.position = Vector2(16, 70)
	hud.add_child(quest_tracker)
	# Esc / J used to do nothing in the village: only Farm.gd had these handlers (BUG-20 report).
	pause_menu = PauseMenuScene.instantiate()
	pause_menu.visible = false
	pause_menu.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_menu.resume_requested.connect(_close_pause_menu)
	pause_menu.quit_to_menu_requested.connect(GameManager.return_to_menu)
	pause_menu.quit_game_requested.connect(GameManager.quit_game)
	hud.add_child(pause_menu)
	print("[Village] UI setup complete")

## Same Esc / J handling as Farm.gd.
func _unhandled_input(event: InputEvent) -> void:
	# Not while a dialogue/shop owns the game state (pause_game() would be a no-op there).
	var playing := GameManager.current_state == GameManager.GameState.PLAYING
	if (event.is_action_pressed("inventory") or event.is_action_pressed("journal")) and playing:
		var context := {}
		if event.is_action_pressed("inventory"):
			context["tab"] = "inventory"
		UIManager.open_screen("journal", context)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause"):
		if UIManager.has_open_modal():
			return
		if GameManager.is_paused():
			_close_pause_menu()
		elif playing:
			GameManager.pause_game()
			pause_menu.visible = true
		get_viewport().set_input_as_handled()

func _close_pause_menu() -> void:
	pause_menu.visible = false
	GameManager.resume_game()

func _connect_transition_areas() -> void:
	for area_name in TRANSITION_TARGETS:
		var area := get_node_or_null("TransitionAreas/%s" % area_name) as Area2D
		if area:
			# 住家门不靠碰到就切场景。其他出口保持原样。
			if area_name == "ToPlayerHouseArea":
				area.body_entered.connect(_on_house_door_body_entered)
				area.body_exited.connect(_on_house_door_body_exited)
			else:
				area.body_entered.connect(_on_transition_body_entered.bind(area_name))
			_add_exit_sign(area, EXIT_SIGNS.get(area_name, ""), EXIT_SIGN_OFFSETS.get(area_name, Vector2.ZERO))

## Small floating sign so map exits can be found (BUG-32).
func _add_exit_sign(area: Area2D, text: String, offset := Vector2.ZERO) -> void:
	if text.is_empty() or area.get_node_or_null("ExitSign"):
		return
	var label := Label.new()
	label.name = "ExitSign"
	label.text = text
	var sign_width := 120.0
	if text.contains("[空格/E]"):
		sign_width = 200.0
	label.size = Vector2(sign_width, 26)
	label.position = Vector2(-sign_width * 0.5, -13) + offset
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.add_child(label)


## Road signs so a new arrival can find Lily without guessing which hut is the shop.
func _add_shop_guides() -> void:
	if get_node_or_null("ShopGuides"):
		return
	var root := Node2D.new()
	root.name = "ShopGuides"
	root.z_as_relative = false
	root.z_index = 20
	add_child(root)
	var signs: Array = [
		{"name": "WestSign", "pos": Vector2(280, 360), "text": "→ 莉莉的店"},
		{"name": "PlazaSign", "pos": Vector2(700, 560), "text": "→ 莉莉的店"},
	]
	for spec in signs:
		var anchor := Node2D.new()
		anchor.name = str(spec["name"])
		anchor.position = spec["pos"]
		var label := _make_guide_label(str(spec["text"]), "ShopSign", Vector2(160, 28), Vector2(-80, -14))
		anchor.add_child(label)
		root.add_child(anchor)
	var house := get_node_or_null("TransitionAreas/ToPlayerHouseArea") as Node2D
	if house and house.get_node_or_null("ShopHint") == null:
		house.add_child(_make_guide_label("商店在东边", "ShopHint", Vector2(140, 26), Vector2(-70, -42)))

func _make_guide_label(text: String, node_name: String, label_size: Vector2, label_pos: Vector2) -> Label:
	var label := Label.new()
	label.name = node_name
	label.text = text
	label.size = label_size
	label.position = label_pos
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _on_transition_body_entered(body: Node2D, area_name: String) -> void:
	if area_name == "ToPlayerHouseArea":
		return
	if not body is Player:
		return
	var target: Array = TRANSITION_TARGETS[area_name]
	SceneTransition.transition_to(target[0], target[1])

## 玩家站进住家门时，把门（本场景）交给 Player.building_in_range。
## E / 空格都走 _dispatch_interact；本脚本不是锄头优先的工作台，所以不会让给工具。
func _on_house_door_body_entered(body: Node2D) -> void:
	if body is Player:
		body.building_in_range = self

func _on_house_door_body_exited(body: Node2D) -> void:
	if body is Player and body.building_in_range == self:
		body.building_in_range = null

## 只有游戏进行中、且没有另一场切换时才进屋。NPC 优先在 Player._dispatch_interact。
func interact() -> void:
	var playing := GameManager.current_state == GameManager.GameState.PLAYING
	if not house_door_should_enter(playing, SceneTransition.is_transitioning):
		return
	var target: Array = TRANSITION_TARGETS["ToPlayerHouseArea"]
	SceneTransition.transition_to(target[0], target[1])

static func house_door_should_enter(playing: bool, transitioning: bool) -> bool:
	return playing and not transitioning

func _on_to_farm_area_body_entered(body: Node2D) -> void:
	if body is Player:
		SceneTransition.transition_to(FARM_SCENE, "from_village")

func get_player_spawn_position() -> Vector2:
	return player_spawn.global_position

# ===== 地图构建 =====
func _build_placeholder_map() -> void:
	"""构建 Village 地图（只执行一次）"""
	if _map_built:
		print("[Village] 地图已构建，跳过")
		return
	
	_map_built = true
	
	var builder = VillageBuilder.new()
	builder.name = "VillageBuilder"
	add_child(builder)
	print("[Village] 地图构建器已添加")
