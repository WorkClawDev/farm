extends Node
const DebugLaunchScript = preload("res://src/core/debug/DebugLaunch.gd")
const HUDScript = preload("res://src/ui/hud/HUD.gd")

## Core Unit Tests - 核心系统单元测试
## 使用公共 API 进行测试

var total_tests = 0
var passed_tests = 0
var failed_tests = 0

func _ready() -> void:
	print("==================================================")
	print("CORE UNIT TESTS - Pastoral Tales")
	print("==================================================")
	
	run_item_database_tests()
	run_inventory_tests()
	run_time_manager_tests()
	run_growth_system_tests()
	run_crafting_system_tests()
	run_money_system_tests()
	run_shipping_system_tests()
	run_gift_system_tests()
	run_quest_system_tests()
	run_player_visual_tests()
	run_npc_sheet_tests()
	run_npc_prompt_player_head_tests()
	run_player_floating_motion_tests()
	run_map_editor_resource_tests()
	run_season_regrow_shop_tests()
	run_debug_launch_parse_tests()
	run_day_start_and_collapse_tests()
	run_eat_food_stamina_tests()
	run_watering_can_upgrade_and_rain_tests()
	run_debug_time_skip_tests()
	run_tool_upgrade_material_name_tests()
	run_tool_upgrade_focus_select_tests()
	run_seed_sprite_tests()
	run_quest_tracker_visibility_tests()
	run_shipping_bin_interact_tests()
	run_debris_wrong_tool_tests()
	run_stump_clear_toast_tests()
	run_tool_number_hotkey_tests()
	run_house_camera_follow_tests()
	run_bottom_hud_camera_tests()
	run_debris_ysort_tests()
	run_house_back_ysort_tests()
	run_shop_find_guide_tests()
	run_shop_confirm_enter_tests()
	run_shop_full_pack_enter_tests()
	run_quest_tracker_feature_tests()
	run_loopfeedback_tests()
	run_hoe_station_priority_tests()
	run_ui_polish_tests()
	run_house_wood_floor_tests()
	run_dirt_path_item_tests()
	run_player_path_state_tests()
	run_dirt_path_mask_tests()
	run_map_road_tests()
	run_cliff_north_wall_tests()
	run_south_edge_c_tests()
	run_animal_scale_tests()
	run_upgrade_station_hint_tests()
	run_pickaxe_whiff_stamina_tests()
	run_hotbar_slot_focus_tests()
	run_road_pebble_no_collision_tests()
	run_shipping_bin_face_down_tests()
	run_hotbar_tab_skip_tests()
	run_bed_zone_sides_tests()
	run_tool_null_target_tests()
	run_shop_dirt_path_charge_tests()
	run_shop_ui_highlight_status_tests()
	run_bed_prompt_facing_tests()
	run_target_highlight_tests()
	run_ore_hint_facing_tests()
	run_village_south_camera_tests()
	run_house_no_swing_tests()
	run_house_left_column_tests()
	run_house_bed_collision_tests()
	run_beach_bush_gap_tests()
	run_beach_spawn_tests()
	run_beach_jack_spawn_tests()
	run_quest_turnin_tests()
	run_quest_multi_turnin_tests()
	run_quest_turnin_batch1_tests()
	run_dialogue_esc_cancel_tests()
	run_quest_npc_alias_tests()
	run_quest_npc_alias_social_tests()
	run_village_beach_arrival_tests()
	run_village_house_door_tests()
	run_village_north_grass_stop_tests()
	run_hud_panel_fade_tests()
	
	print("==================================================")
	print("RESULTS: %d/%d passed" % [passed_tests, total_tests])
	print("==================================================")
	
	if failed_tests == 0:
		print("ALL TESTS PASSED!")
	else:
		print("FAILED: %d tests" % failed_tests)
	
	get_tree().quit()

func run_item_database_tests():
	print("\n[ItemDatabase Tests]")
	
	var db = ItemDatabase
	
	# Test: Database is loaded
	var item = db.get_item("turnip")
	assert_true(item != null, "Should get turnip item")
	
	# Test: Item properties
	assert_true(item.name == "防风草", "Turnip name should be 防风草")
	assert_true(item.type == ItemDatabase.ItemType.CROP, "Turnip should be CROP type")
	assert_true(item.sell_price > 0, "Turnip should have sell price")
	
	# Test: Get icon path
	var icon_path = db.get_icon_path("turnip")
	assert_true(icon_path != "", "Turnip should have icon path")
	
	# Test: Get multiple items
	var potato = db.get_item("potato")
	assert_true(potato != null, "Should get potato item")
	
	# Test: Get items by type
	var seeds = db.get_items_by_type(ItemDatabase.ItemType.SEED)
	assert_true(seeds.size() > 0, "Should have seed items")
	
	# Test: Get all items
	var all_items = db.get_all_items()
	assert_true(all_items.size() >= 100, "Should have many items in database")
	
	print("  ItemDatabase: All tests completed")

func run_inventory_tests():
	print("\n[Inventory Tests]")
	
	var inv = Inventory
	
	# Test: Add item
	inv.add_item("turnip", 5)
	assert_true(inv.get_item_count("turnip") == 5, "Should have 5 turnips")
	
	# Test: Has item
	assert_true(inv.has_item("turnip", 3), "Should have at least 3 turnips")
	assert_true(inv.has_item("turnip", 5), "Should have at least 5 turnips")
	assert_true(not inv.has_item("turnip", 100), "Should not have 100 turnips")
	
	# Test: Remove item
	inv.remove_item("turnip", 2)
	assert_true(inv.get_item_count("turnip") == 3, "Should have 3 turnips after removal")
	
	# Test: Add more
	inv.add_item("turnip", 10)
	assert_true(inv.get_item_count("turnip") == 13, "Should have 13 turnips after adding more")
	
	# Test: Remove all
	inv.remove_item("turnip", inv.get_item_count("turnip"))
	assert_true(inv.get_item_count("turnip") == 0, "Should have 0 turnips after removal")
	
	# Test: Multiple item types
	inv.add_item("potato", 3)
	inv.add_item("tomato", 7)
	assert_true(inv.get_item_count("potato") == 3, "Should have 3 potatoes")
	assert_true(inv.get_item_count("tomato") == 7, "Should have 7 tomatoes")
	
	# Clean up
	inv.remove_item("potato", inv.get_item_count("potato"))
	inv.remove_item("tomato", inv.get_item_count("tomato"))
	
	print("  Inventory: All tests completed")

func run_time_manager_tests():
	print("\n[TimeManager Tests]")
	
	var tm = TimeManager
	
	# Test: Get current time
	var time = tm.get_formatted_time()
	assert_true(time != "", "Should get formatted time")
	
	# Test: Get season
	var season = tm.get_season_name()
	assert_true(season == "Spring" or season == "Summer" or season == "Fall" or season == "Winter", 
		"Season should be valid")
	
	# Test: Day number
	var day = tm.current_day
	assert_true(day > 0, "Day should be positive")
	
	# Test: Time pause/resume
	tm.pause_time()
	var is_paused = tm.is_paused
	tm.resume_time()
	assert_true(is_paused and not tm.is_paused, "Pause/resume should work")

	# 6:00 to 2:00 is GAME_HOURS_PER_DAY hours. Real length must be 12 to 15 minutes.
	var day_real_seconds: float = tm.REAL_SECONDS_PER_GAME_MINUTE * float(tm.GAME_HOURS_PER_DAY) * 60.0
	assert_true(day_real_seconds >= 12.0 * 60.0 and day_real_seconds <= 15.0 * 60.0,
		"6:00 to 2:00 should take 12 to 15 real minutes")

	var saved_time: float = tm.current_time
	var saved_day: int = tm.current_day
	var saved_paused: bool = tm.is_paused
	var saved_scale: float = tm.time_scale
	var saved_acc: float = tm._time_accumulator
	var saved_count: int = tm._pause_count
	var saved_active: bool = GameManager.is_game_active
	var saved_engine: float = Engine.time_scale

	tm.current_time = 6.0
	tm.current_day = 1
	tm.is_paused = false
	tm._pause_count = 0
	tm.time_scale = 1.0
	tm._time_accumulator = 0.0
	tm._update_time(tm.REAL_SECONDS_PER_GAME_MINUTE)
	assert_true(is_equal_approx(tm.current_time, 6.0 + 1.0 / 60.0),
		"One interval advances exactly one game minute")

	GameManager.is_game_active = true
	tm.pause_time()
	var frozen: float = tm.current_time
	tm._process(30.0)
	assert_true(is_equal_approx(tm.current_time, frozen), "Paused clock ignores _process")
	tm.resume_time()
	assert_true(not tm.is_paused, "One pause and one resume clears the pause")

	Engine.time_scale = 4.0
	var before_scale: float = tm.current_time
	tm._process(tm.REAL_SECONDS_PER_GAME_MINUTE * 4.0)
	assert_true(is_equal_approx(tm.current_time, before_scale + 1.0 / 60.0),
		"Engine.time_scale does not speed the clock")
	Engine.time_scale = saved_engine

	var dup = load("res://src/autoload/TimeManager.gd").new()
	add_child(dup)
	var before_dup: float = tm.current_time
	dup.current_time = 6.0
	dup.is_paused = false
	dup._process(100.0)
	assert_true(is_equal_approx(dup.current_time, 6.0) and is_equal_approx(tm.current_time, before_dup),
		"A second TimeManager does not advance time")
	dup.queue_free()

	# Day-end emits day_end_requested. Keep the game inactive so that does not save.
	GameManager.is_game_active = false
	tm.current_time = 6.0
	tm._time_accumulator = 0.0
	tm.is_paused = false
	tm._pause_count = 0
	tm._update_time(tm.REAL_SECONDS_PER_GAME_MINUTE * float(tm.GAME_HOURS_PER_DAY) * 60.0)
	assert_true(tm.current_time >= 26.0 and tm.is_paused, "A full day reaches 2:00 and pauses")
	var ended: float = tm.current_time
	tm._update_time(tm.REAL_SECONDS_PER_GAME_MINUTE * 60.0)
	assert_true(is_equal_approx(tm.current_time, ended), "Time does not keep running after 2:00")

	tm.current_time = saved_time
	tm.current_day = saved_day
	tm.is_paused = saved_paused
	tm._pause_count = saved_count
	tm.time_scale = saved_scale
	tm._time_accumulator = saved_acc
	GameManager.is_game_active = saved_active
	Engine.time_scale = saved_engine
	
	# Test: Get current time value
	var current_time = tm.current_time
	assert_true(current_time >= 0 and current_time <= 1440, "Time should be in valid range (0-1440)")
	
	print("  TimeManager: All tests completed")

func run_growth_system_tests():
	print("\n[GrowthSystem Tests]")
	
	var gs = GrowthSystem
	
	# Test: Get crop data
	var turnip = gs.get_crop_data("turnip")
	assert_true(turnip != null, "Should get turnip crop data")
	
	# Test: Crop data is a valid resource
	assert_true(turnip is Resource, "CropData should be a Resource")
	
	# Test: Get another crop
	var potato = gs.get_crop_data("potato")
	assert_true(potato != null, "Should get potato crop data")
	
	# Test: Get all crop IDs
	var crop_ids = gs.get_all_crop_ids()
	assert_true(crop_ids.size() > 0, "Should have crop IDs")
	
	# Test: Crop exists check
	assert_true(gs.has_crop("turnip"), "Should recognize turnip crop")
	assert_true(not gs.has_crop("nonexistent_crop"), "Should reject nonexistent crop")
	
	print("  GrowthSystem: All tests completed")

func run_crafting_system_tests():
	print("\n[CraftingSystem Tests]")
	
	var cs = CraftingSystem
	
	# Test: Get recipe
	var fried_egg = cs.get_recipe("fried_egg")
	assert_true(fried_egg != null, "Should get fried_egg recipe")
	
	# Test: Recipe properties
	assert_true(fried_egg.get("name") != "" or fried_egg.name != "", "Recipe should have name")
	assert_true(fried_egg.get("ingredients").size() > 0 or fried_egg.ingredients.size() > 0, "Recipe should have ingredients")
	
	# Test: Get result item
	assert_true(fried_egg.get("result_item") != "" or fried_egg.result_item != "", "Recipe should have result item")
	
	# Test: Get all recipes
	var all_recipes = cs.get_all_recipes()
	assert_true(all_recipes.size() > 0, "Should have recipes")
	
	# Test: Recipe exists check
	assert_true(cs.has_recipe("fried_egg"), "Should recognize fried_egg recipe")
	assert_true(not cs.has_recipe("nonexistent_recipe"), "Should reject nonexistent recipe")
	
	print("  CraftingSystem: All tests completed")

func run_money_system_tests():
	print("\n[MoneySystem Tests]")
	
	var ms = MoneySystem
	
	# Test: Get initial money
	var initial_money = ms.get_money()
	assert_true(initial_money >= 0, "Money should be non-negative")
	
	# Test: Can afford check
	assert_true(ms.can_afford(100), "Should be able to afford 100")
	assert_true(ms.can_afford(0), "Should be able to afford 0")
	assert_true(not ms.can_afford(9999999), "Should not be able to afford 9999999")
	
	# Test: Add money
	var before_add = ms.get_money()
	ms.add_money(100, ms.IncomeSource.OTHER, "test")
	assert_true(ms.get_money() == before_add + 100, "Money should increase by 100")
	
	# Test: Spend money
	var before_spend = ms.get_money()
	ms.spend_money(50, ms.ExpenseType.OTHER, "test")
	assert_true(ms.get_money() == before_spend - 50, "Money should decrease by 50")
	
	# Test: Get transactions
	var transactions = ms.get_transactions(5)
	assert_true(transactions is Array, "Transactions should be an array")
	
	# Test: Get stats
	var stats = ms.get_stats()
	assert_true(stats is Dictionary, "Stats should be a dictionary")
	
	print("  MoneySystem: All tests completed")

func run_shipping_system_tests():
	print("\n[ShippingSystem Tests]")
	
	var ss = ShippingSystem
	
	# Test: Add item to shipping bin
	var added = ss.add_item("turnip", 5, 0)
	assert_true(added, "Should add turnip to shipping bin")
	
	# Test: Get bin contents
	var contents = ss.get_bin_contents()
	assert_true(contents.size() > 0, "Should have contents in shipping bin")
	
	# Test: Get total items
	var total = ss.get_total_items()
	assert_true(total >= 5, "Should have at least 5 items")
	
	# Test: Calculate total value
	var value_info = ss.calculate_total_value()
	assert_true(value_info is Dictionary, "Value info should be a dictionary")
	
	# Test: Clear bin
	ss.clear_bin()
	assert_true(ss.get_total_items() == 0, "Shipping bin should be empty after clear")
	
	print("  ShippingSystem: All tests completed")

func run_gift_system_tests():
	print("\n[GiftSystem Tests]")
	
	var gs = GiftSystem
	
	# Test: Get NPC list
	var npcs = gs.get_all_npc_ids()
	assert_true(npcs.size() > 0, "Should have NPCs in gift system")
	
	# Test: Check if NPC exists
	var first_npc = npcs[0] if npcs.size() > 0 else ""
	if first_npc != "":
		assert_true(gs.has_npc(first_npc), "Should recognize NPC")
		assert_true(not gs.has_npc("nonexistent_npc"), "Should reject nonexistent NPC")
	
	# Test: Can give gift check
	if first_npc != "":
		var can_give = gs.can_give_gift(first_npc, "turnip")
		assert_true(can_give is Dictionary, "Can give gift should return dictionary")
	
	# Test: Get reaction type (without actually giving gift)
	if first_npc != "":
		var reaction = gs.get_reaction_type(first_npc, "turnip")
		assert_true(reaction >= 0, "Reaction should be non-negative")
	
	print("  GiftSystem: All tests completed")

func run_quest_system_tests():
	print("\n[QuestSystem Tests]")
	
	var qs = QuestSystem
	
	# Test: Get available quests
	var available = qs.get_available_quests()
	assert_true(available.size() > 0, "Should have available quests")
	
	# Test: Get all quest IDs
	var quest_ids = qs.get_all_quest_ids()
	assert_true(quest_ids.size() >= 10, "Should have multiple quests")
	
	# Test: Get quest data
	var first_quest = qs.get_quest_data(quest_ids[0]) if quest_ids.size() > 0 else null
	assert_true(first_quest != null, "Should get quest data")
	
	# Test: Has quest check
	if quest_ids.size() > 0:
		assert_true(qs.has_quest(quest_ids[0]), "Should recognize existing quest")
		assert_true(not qs.has_quest("nonexistent_quest"), "Should reject nonexistent quest")
	
	# Test: Get quest by NPC
	if first_quest != null:
		var npc_id = first_quest.get("quest_giver") if first_quest else ""
		if npc_id != "":
			var npc_quests = qs.get_quests_by_npc(npc_id)
			assert_true(npc_quests.size() > 0, "NPC should have quests")
	
	print("  QuestSystem: All tests completed")

func run_player_visual_tests():
	print("\n[Player Visual Tests]")

	var player_scene: PackedScene = load("res://src/entities/player/Player.tscn")
	assert_true(player_scene != null, "Player scene should load")

	if player_scene == null:
		print("  Player visuals: Scene load failed")
		return

	var player := player_scene.instantiate()
	var player_sprite := player.get_node_or_null("Sprite2D") as Sprite2D

	assert_true(player_sprite != null, "Player sprite should exist")
	if player_sprite:
		var frame_width: int = int(player_sprite.texture.get_width() / player_sprite.hframes)
		var frame_height: int = int(player_sprite.texture.get_height() / player_sprite.vframes)
		assert_true(frame_width == 80, "Player sprite frame width should be 80")
		assert_true(frame_height == 132, "Player sprite frame height should be 132")
		assert_true(player_sprite.hframes == 4 and player_sprite.vframes == 4, "Player sheet is 4 columns by 4 rows")
		assert_true(player_sprite.scale == Vector2(1, 1), "Player sprite scale should stay 1x")
		assert_true(player_sprite.offset == Vector2(0, -62), "Player sprite offset should put the feet at the origin")
		assert_true(
			str(player_sprite.texture.resource_path).ends_with("characters_iceburgdragon/player_sheet.png"),
			"Player texture should be the iceburgdragon sheet"
		)

	var body := player.get_node_or_null("CollisionShape2D") as CollisionShape2D
	var body_shape := body.shape as RectangleShape2D if body != null else null
	assert_true(
		body_shape != null and body_shape.size == Vector2(24, 16) and body.position == Vector2(0, -8),
		"Player foot collision should be a 24x16 box at (0, -8)"
	)
	var interact := player.get_node_or_null("InteractionArea/CollisionShape2D") as CollisionShape2D
	var interact_shape := interact.shape as CircleShape2D if interact != null else null
	assert_true(
		interact_shape != null and is_equal_approx(interact_shape.radius, 72.0),
		"InteractionArea radius should stay 72"
	)
	assert_true(Player.sheet_frame(Player.Direction.DOWN, 0) == 0, "Idle down is row 0 column 0")
	assert_true(Player.sheet_frame(Player.Direction.UP, 0) == 4, "Idle up is row 1 column 0")
	assert_true(Player.sheet_frame(Player.Direction.LEFT, 0) == 8, "Idle left is row 2 column 0")
	assert_true(Player.sheet_frame(Player.Direction.RIGHT, 0) == 12, "Idle right is row 3 column 0")
	assert_true(Player.sheet_frame(Player.Direction.RIGHT, 3) == 15, "Walk frame is dir_row * 4 + column")
	assert_true(is_equal_approx(Player.WALK_FPS, 8.0), "Walk cycle should be 8 fps")

	player.sprite = player_sprite
	player.current_direction = Player.Direction.DOWN
	player.is_walking = true
	player._walk_accum = 0.0
	player._walk_frame = 0
	player._physics_delta = 0.0
	player._update_animation()
	assert_true(player_sprite.frame == 0 and not player_sprite.flip_h, "Walking starts on column 0 without flip")
	player._physics_delta = 1.0 / Player.WALK_FPS
	player._update_animation()
	assert_true(player_sprite.frame == 1, "One 8fps step advances to column 1")
	player.current_direction = Player.Direction.LEFT
	player._physics_delta = 0.0
	player._update_animation()
	assert_true(player_sprite.frame == 9, "Facing left keeps the current walk column")
	player.is_walking = false
	player._physics_delta = 1.0
	player._update_animation()
	assert_true(player_sprite.frame == 8 and not player_sprite.flip_h, "Standing uses column 0 of the facing row")

	player.free()
	print("  Player visuals: All tests completed")


func run_npc_sheet_tests() -> void:
	print("\n[NPC Sheet Tests]")
	var packed := load("res://src/entities/npc/NPC.tscn") as PackedScene
	assert_true(packed != null, "NPC scene should load")
	if packed == null:
		return

	var lily := _spawn_sheet_npc(packed, "shopkeeper_lily")
	var mary := _spawn_sheet_npc(packed, "doctor_mary")
	var mayor := _spawn_sheet_npc(packed, "mayor")
	var joe := _spawn_sheet_npc(packed, "farmer_joe")
	var tom := _spawn_sheet_npc(packed, "blacksmith_tom")
	_assert_grid_sheet_npc(lily, "shopkeeper_lily_sheet.png", "Lily")
	_assert_grid_sheet_npc(mary, "doctor_mary_sheet.png", "Mary")
	_assert_lpc_sheet_npc(mayor, "mayor_sheet.png", "Mayor")
	_assert_lpc_sheet_npc(joe, "farmer_joe_sheet.png", "Joe")
	_assert_lpc_sheet_npc(tom, "blacksmith_tom_sheet.png", "Tom")
	_assert_legacy_strip_npc(packed)
	_assert_lily_shop_overhead()

	lily.free()
	mary.free()
	mayor.free()
	joe.free()
	tom.free()
	print("  NPC sheets: All tests completed")

## NPC「Space」气泡：玩家在南边时位置不变；玩家站到 NPC 北边时抬到玩家头顶上方，不压人。
func run_npc_prompt_player_head_tests() -> void:
	print("\n[NPC Prompt Player Head Tests]")
	var packed := load("res://src/entities/npc/NPC.tscn") as PackedScene
	var player_packed := load("res://src/entities/player/Player.tscn") as PackedScene
	assert_true(packed != null and player_packed != null, "NPC 和 Player 场景可以加载")
	if packed == null or player_packed == null:
		return
	var saved_player = GameManager.player
	var joe := _spawn_sheet_npc(packed, "farmer_joe")
	joe.global_position = Vector2(400, 400)
	var player := player_packed.instantiate() as Player
	add_child(player)
	var prompt := joe.get_node("InteractPrompt") as InteractPrompt
	assert_true(prompt != null and prompt.bubble != null, "乔有 InteractPrompt 气泡")
	if prompt != null and prompt.bubble != null:
		prompt.bubble.reset_size()
		var size: Vector2 = prompt.bubble.size
		var old_pos := Vector2(-size.x * 0.5, -size.y)
		var sprite := player.get_node("Sprite2D") as Sprite2D
		var head_y: float = InteractPrompt.player_head_y(player)
		var frame_rect: Rect2 = sprite.get_rect()
		assert_true(is_equal_approx(head_y, frame_rect.position.y * Player.SPRITE_BASE_SCALE.y) and head_y < -32.0, "玩家头高按贴图现算（%.1f）" % head_y)
		player.global_position = joe.global_position + Vector2(0, 80)
		assert_true(prompt._bubble_position_for(player) == old_pos, "玩家在 NPC 南边时气泡位置跟原来一样")
		player.global_position = joe.global_position + Vector2(0, -40)
		var north_pos: Vector2 = prompt._bubble_position_for(player)
		assert_true(north_pos.x == old_pos.x and north_pos.y < old_pos.y, "玩家在 NPC 北边时气泡往上抬，水平不变")
		var bubble_rect := Rect2(prompt.to_global(north_pos), size)
		var body_rect := Rect2(player.to_global(frame_rect.position * Player.SPRITE_BASE_SCALE), frame_rect.size * Player.SPRITE_BASE_SCALE)
		assert_true(not bubble_rect.intersects(body_rect), "玩家在 NPC 北边时气泡不和玩家重叠")
		assert_true(is_equal_approx(bubble_rect.end.y, body_rect.position.y - InteractPrompt.PLAYER_HEAD_GAP), "气泡底边在玩家头顶上方留 %.0fpx" % InteractPrompt.PLAYER_HEAD_GAP)
		# 横向错开：玩家帧和气泡左右不重叠时不抬高（帧宽按贴图现算，不写死）。
		var half_w: float = InteractPrompt.player_half_width(player)
		assert_true(is_equal_approx(half_w, frame_rect.size.x * Player.SPRITE_BASE_SCALE.x * 0.5), "玩家半宽按贴图现算（%.1f）" % half_w)
		var touch_dx: float = size.x * 0.5 + half_w
		player.global_position = joe.global_position + Vector2(touch_dx + 20.0, -40)
		assert_true(prompt._bubble_position_for(player) == old_pos, "玩家在 NPC 北边但横向错开时气泡位置跟原来一样")
		player.global_position = joe.global_position + Vector2(touch_dx, -40)
		assert_true(prompt._bubble_position_for(player) == old_pos, "玩家在 NPC 北边、左右刚好贴边不重叠时不抬高")
		player.global_position = joe.global_position + Vector2(-touch_dx, -40)
		assert_true(prompt._bubble_position_for(player) == old_pos, "玩家在 NPC 北边、左侧刚好贴边不重叠时不抬高")
		player.global_position = joe.global_position + Vector2(touch_dx - 1.0, -40)
		assert_true(prompt._bubble_position_for(player).y < old_pos.y, "左右重叠 1px 时照样抬高")
	player.free()
	joe.free()
	GameManager.player = saved_player
	print("  NPC prompt player head: All tests completed")

func run_player_floating_motion_tests() -> void:
	print("\n[Player Floating Motion Tests]")
	# 俯视角：Player 必须是 Floating。Grounded 下屋顶斜边会被当成「地面」，单按 ↓ 卡在北墙和斜边的尖角里。
	var player_packed := load("res://src/entities/player/Player.tscn") as PackedScene
	assert_true(player_packed != null, "Player 场景可以加载")
	if player_packed == null:
		return
	var probe := player_packed.instantiate() as Player
	assert_true(probe.motion_mode == CharacterBody2D.MOTION_MODE_FLOATING, "Player 实例是 Floating 移动模式")
	probe.free()
	for map_path in ["res://src/world/maps/Farm.tscn", "res://src/world/maps/Village.tscn", "res://src/world/maps/Forest.tscn", "res://src/world/maps/Mine.tscn", "res://src/world/maps/Beach.tscn", "res://src/world/maps/PlayerHouse.tscn"]:
		var map_packed := load(map_path) as PackedScene
		if map_packed == null:
			assert_true(false, "%s 可以加载" % map_path)
			continue
		var map_root := map_packed.instantiate()
		var map_player := map_root.get_node_or_null("Player") as CharacterBody2D
		assert_true(map_player != null and map_player.motion_mode == CharacterBody2D.MOTION_MODE_FLOATING, "%s 里的 Player 没把 Floating 覆盖掉" % map_path.get_file())
		map_root.free()
	# 尖角卡位的实际移动在 tests/integration/test_map_walk.gd（要真物理帧，这里 _ready 里 delta 为 0）。
	print("  Player floating motion: All tests completed")

func _spawn_sheet_npc(packed: PackedScene, npc_id: String) -> NPC:
	var npc := packed.instantiate() as NPC
	npc.npc_id = npc_id
	add_child(npc)
	return npc

func _assert_grid_sheet_npc(npc: NPC, sheet_name: String, label: String) -> void:
	var sprite := npc.get_node("Sprite2D") as Sprite2D
	assert_true(sprite.hframes == 4 and sprite.vframes == 4, "%s sheet is 4 columns by 4 rows" % label)
	assert_true(
		str(sprite.texture.resource_path).ends_with("characters_iceburgdragon/" + sheet_name),
		"%s texture is the iceburgdragon sheet" % label
	)
	assert_true(sprite.offset == Vector2(0, -62) and sprite.scale == NPC.SPRITE_BASE_SCALE, "%s offset and scale match the player" % label)
	npc.is_walking = false
	assert_true(npc._get_sprite_frame(NPC.Direction.UP) == 4, "%s up frame is 4" % label)
	assert_true(npc._get_sprite_frame(NPC.Direction.LEFT) == 8, "%s left frame is 8" % label)
	assert_true(npc._get_sprite_frame(NPC.Direction.RIGHT) == 12, "%s right frame is 12" % label)
	npc.is_walking = true
	npc._walk_anim_t = 0.0
	assert_true(npc._get_sprite_frame(NPC.Direction.DOWN) == 0, "%s walk starts on column 0" % label)
	npc._walk_anim_t = 1.0 / 8.0
	assert_true(npc._get_sprite_frame(NPC.Direction.RIGHT) == 13, "%s walk advances one column at 8 fps" % label)
	var body := npc.get_node("CollisionShape2D") as CollisionShape2D
	var shape := body.shape as RectangleShape2D
	assert_true(
		shape != null and shape.size == Vector2(24, 16) and body.position == Vector2(0, -8),
		"%s foot collision is 24x16 at (0, -8)" % label
	)
	var prompt := npc.get_node("InteractPrompt") as Node2D
	assert_true(is_equal_approx(prompt.position.y, -68.0), "%s interact prompt sits above the 66px head" % label)


func _assert_lpc_sheet_npc(npc: NPC, sheet_name: String, label: String) -> void:
	var sprite := npc.get_node("Sprite2D") as Sprite2D
	assert_true(sprite.hframes == 4 and sprite.vframes == 4, "%s sheet is 4 columns by 4 rows" % label)
	assert_true(
		str(sprite.texture.resource_path).ends_with("characters/lpc/" + sheet_name),
		"%s texture is the lpc sheet" % label
	)
	var body := npc.get_node("CollisionShape2D") as CollisionShape2D
	var shape := body.shape as RectangleShape2D
	assert_true(
		shape != null and shape.size == Vector2(24, 16) and body.position == Vector2(0, -8),
		"%s foot collision is 24x16 at (0, -8)" % label
	)

func _assert_legacy_strip_npc(packed: PackedScene) -> void:
	var legacy := _spawn_sheet_npc(packed, "fisherman_old_jack")
	var legacy_sprite := legacy.get_node("Sprite2D") as Sprite2D
	var legacy_path := ""
	if legacy_sprite.texture:
		legacy_path = str(legacy_sprite.texture.resource_path)
	if legacy_path.ends_with("ninja_adventure/npc_sheets/fisherman_old_jack_sheet.png"):
		assert_true(legacy_sprite.hframes == 8 and legacy_sprite.vframes == 1, "Old 8x1 NPC keeps hframes 8")
		assert_true(legacy_sprite.scale == Vector2.ONE, "Old 8x1 NPC keeps sprite scale 1.0")
		var legacy_body := legacy.get_node("CollisionShape2D") as CollisionShape2D
		var legacy_shape := legacy_body.shape as RectangleShape2D
		assert_true(
			legacy_shape != null and legacy_shape.size == Vector2(24, 24) and legacy_body.position == Vector2(0, 4),
			"Old 8x1 NPC keeps the scene foot box"
		)
	legacy.free()

func _assert_lily_shop_overhead() -> void:
	var packed := load("res://src/entities/npc/ShopNPC.tscn") as PackedScene
	assert_true(packed != null, "ShopNPC scene should load")
	if packed == null:
		return
	var shop := packed.instantiate() as ShopNPC
	shop.npc_id = "shopkeeper_lily"
	var prompt_script = load("res://src/ui/components/InteractPrompt.gd")
	var prompt = prompt_script.new()
	prompt.name = "InteractPrompt"
	prompt.position = Vector2(0, -38)
	shop.add_child(prompt)
	add_child(shop)
	var sprite := shop.get_node("Sprite2D") as Sprite2D
	var head_top := sprite.position.y + sprite.get_rect().position.y * sprite.scale.y
	var beacon := shop.get_node_or_null("ShopBeacon") as Label
	assert_true(beacon != null and beacon.text == "商店", "Lily has a shop label")
	if beacon:
		assert_true(
			beacon.size.y >= 22.0 and beacon.position.y + beacon.size.y <= head_top + 0.01,
			"Lily shop label sits above the 66px head"
		)
		var live_prompt := shop.get_node("InteractPrompt") as Node2D
		assert_true(live_prompt.position.y <= beacon.position.y, "Lily interact prompt sits above the shop label")
		assert_true(live_prompt.position.y <= head_top + 0.01, "Lily interact prompt sits above the 66px head")
	shop.free()

func run_map_editor_resource_tests():
	print("\n[Map Editor Resource Tests]")

	var profile = load("res://data/maps/farm/farm_profile.tres")
	var library = load("res://data/maps/farm/farm_asset_library.tres")
	var tile_set = load("res://assets/tiles/farm_tileset.tres")
	var packed_map = load("res://src/world/maps/content/FarmMap.tscn")
	assert_true(profile != null, "Farm map profile should deserialize")
	assert_true(profile.layer_specs.size() == 6, "Farm profile should define six layers")
	assert_true(profile.collision_presets.size() == 3, "Farm profile should define three collision presets")
	assert_true(library != null and library.entries.size() == 8, "Farm asset library should deserialize eight entries")
	assert_true(tile_set != null and tile_set.get_terrain_sets_count() >= 3, "Farm TileSet should persist terrain sets")
	assert_true(tile_set != null and tile_set.get_physics_layers_count() >= 1, "Farm TileSet should persist collision data")

	var map = packed_map.instantiate()
	assert_true(map.size_in_tiles == Vector2i(50, 35), "Farm map should be 50 x 35")
	assert_true(map.get_layer(&"ground").get_used_cells().size() == 1750, "Farm ground should cover every tile")
	assert_true(map.get_layer(&"objects").get_child_count() == 8, "Farm map should contain eight migrated objects")
	assert_true(map.get_marker(&"player_spawn") != null, "Farm map should expose the player spawn marker")
	var custom_decoration_layer := MapLayer2D.new()
	custom_decoration_layer.layer_id = &"seasonal_decorations"
	custom_decoration_layer.layer_kind = MapLayerSpec.LayerKind.DECORATION
	map.add_child(custom_decoration_layer)
	var custom_spec: MapLayerSpec = map.get_layer_spec(&"seasonal_decorations")
	assert_true(
		custom_spec != null and custom_spec.accepts_asset_kind(MapAssetEntry.AssetKind.DECORATION),
		"Custom editor layers should retain resource type restrictions"
	)
	custom_decoration_layer.free()

	var camera := Camera2D.new()
	map.apply_camera_limits(camera)
	assert_true(
		camera.limit_left == 0 and camera.limit_top == 0
			and camera.limit_right == 3200 and camera.limit_bottom == 2240,
		"Farm camera limits should match the authored map rectangle"
	)
	assert_true(map.camera_limits_match(camera), "Map should recognize matching camera limits")
	camera.free()

	var north_boundary := map.get_node("Collision/NorthBoundary") as MapCollisionBody2D
	north_boundary.position.y -= 64.0
	var found_boundary_geometry := false
	for issue in map.validate():
		if issue.code == &"world_boundary_geometry":
			found_boundary_geometry = true
			break
	assert_true(found_boundary_geometry, "Map validation should report stale world boundary geometry")
	assert_true(map.rebuild_world_boundaries(), "Map should rebuild all four world boundaries")
	var boundary_error_after_rebuild := false
	for issue in map.validate():
		if issue.code in [&"world_boundary_geometry", &"world_boundary_missing", &"world_boundary_duplicate"]:
			boundary_error_after_rebuild = true
			break
	assert_true(not boundary_error_after_rebuild, "Rebuilt world boundaries should match the map size")

	var duplicate_marker = load("res://src/world/map_editor/MapMarker2D.gd").new()
	duplicate_marker.marker_id = &"player_spawn"
	map.get_layer(&"markers").add_child(duplicate_marker)
	var found_duplicate := false
	for issue in map.validate():
		if issue.code == &"marker_id_duplicate":
			found_duplicate = true
			break
	assert_true(found_duplicate, "Map validation should report duplicate marker ids")
	duplicate_marker.free()

	var invalid_body = load("res://src/world/map_editor/MapCollisionBody2D.gd").new()
	invalid_body.collision_layer = 1
	var invalid_polygon := CollisionPolygon2D.new()
	invalid_polygon.polygon = PackedVector2Array([Vector2.ZERO, Vector2(64, 64)])
	invalid_body.add_child(invalid_polygon)
	map.get_layer(&"collision").add_child(invalid_body)
	var found_invalid_polygon := false
	for issue in map.validate():
		if issue.code == &"collision_polygon_invalid":
			found_invalid_polygon = true
			break
	assert_true(found_invalid_polygon, "Map validation should report invalid collision polygons")
	invalid_body.free()

	var library_copy = library.duplicate(true)
	var source_path: String = library_copy.entries[0].resource.resource_path
	assert_true(library_copy.unregister(library_copy.entries[0].asset_id), "Asset library should unregister entries")
	assert_true(ResourceLoader.exists(source_path), "Unregistering should not delete the source resource")
	map.free()

	var agent_api = load("res://tools/map_editor/MapAgentAPI.gd").new()
	var agent_recipe := {
		"version": 1,
		"expected_map_id": "farm_main",
		"allowed_region": {"x": 44, "y": 29, "width": 4, "height": 4},
		"operations": [
			{"op": "paint_rect", "layer": "ground", "from": [44, 29], "to": [45, 30], "tile": {"source": 0, "atlas": [0, 0]}},
			{"op": "place_asset", "asset": "ore", "at": [45, 30], "space": "tile", "name": "AgentOre", "properties": {"ore_type": 0}},
			{"op": "collision_rect", "at": [46, 30], "space": "tile", "size": [32, 32], "preset": "world_solid"},
			{"op": "marker", "id": "agent_test_anchor", "at": [45, 31], "space": "tile"},
		],
	}
	var agent_result: Dictionary = agent_api.apply_recipe(
		"res://src/world/maps/content/FarmMap.tscn", agent_recipe, "", true
	)
	assert_true(agent_result.ok, "Agent API should apply a valid recipe transactionally")
	assert_true(agent_result.get("changes", []).size() == 4, "Agent API should report every applied operation")
	var rejected_recipe := agent_recipe.duplicate(true)
	rejected_recipe.operations[0].from = [1, 1]
	rejected_recipe.operations[0].to = [1, 1]
	var rejected_result: Dictionary = agent_api.apply_recipe(
		"res://src/world/maps/content/FarmMap.tscn", rejected_recipe, "", true
	)
	assert_true(not rejected_result.ok, "Agent API should reject edits outside allowed_region")
	var stale_recipe := agent_recipe.duplicate(true)
	stale_recipe["expected_scene_sha256"] = "stale-map-hash"
	var stale_result: Dictionary = agent_api.apply_recipe(
		"res://src/world/maps/content/FarmMap.tscn", stale_recipe, "", true
	)
	assert_true(not stale_result.ok, "Agent API should reject a stale scene hash")
	var unsafe_recipe := agent_recipe.duplicate(true)
	unsafe_recipe.operations = [
		{"op": "place_asset", "asset": "ore", "at": [45, 30], "space": "tile", "properties": {"position": [0, 0]}},
	]
	var unsafe_result: Dictionary = agent_api.apply_recipe(
		"res://src/world/maps/content/FarmMap.tscn", unsafe_recipe, "", true
	)
	assert_true(not unsafe_result.ok, "Agent API should reject non-whitelisted object properties")
	var resize_recipe := {
		"version": 1,
		"expected_map_id": "farm_main",
		"operations": [
			{"op": "resize_map", "size": [52, 36], "fill": {"source": 0, "atlas": [0, 0]}},
		],
	}
	var resize_result: Dictionary = agent_api.apply_recipe(
		"res://src/world/maps/content/FarmMap.tscn", resize_recipe, "", true
	)
	assert_true(resize_result.ok, "Agent API should resize, fill, and rebuild map boundaries transactionally")
	var restricted_resize := resize_recipe.duplicate(true)
	restricted_resize["allowed_region"] = {"x": 0, "y": 0, "width": 2, "height": 2}
	var restricted_resize_result: Dictionary = agent_api.apply_recipe(
		"res://src/world/maps/content/FarmMap.tscn", restricted_resize, "", true
	)
	assert_true(not restricted_resize_result.ok, "Agent API should reject whole-map resizing inside allowed_region")
	var metadata_recipe := {
		"version": 1,
		"expected_map_id": "farm_main",
		"operations": [
			{"op": "set_map_metadata", "map_id": "agent_named_map", "display_name": "Agent Named Map"},
		],
	}
	var metadata_result: Dictionary = agent_api.apply_recipe(
		"res://src/world/maps/content/FarmMap.tscn", metadata_recipe, "", true
	)
	assert_true(metadata_result.ok, "Agent API should update map identity transactionally")

	var example_packed := load("res://src/world/maps/content/PastoralValleyMap.tscn") as PackedScene
	assert_true(example_packed != null, "Pastoral Valley example map should deserialize")
	var example_map := example_packed.instantiate() as EditableMap2D
	assert_true(example_map.map_id == &"pastoral_valley", "Example map should use an independent map id")
	assert_true(example_map.get_layer(&"objects").get_child_count() == 10, "Example map should contain ten authored objects")
	assert_true(example_map.get_layer(&"markers").get_child_count() == 5, "Example map should contain five semantic markers")
	var example_errors := 0
	for issue in example_map.validate():
		if issue.severity == MapValidationIssue.Severity.ERROR:
			example_errors += 1
	assert_true(example_errors == 0, "Example map should pass complete map validation")
	example_map.free()

	print("  Map editor resources: All tests completed")

func run_season_regrow_shop_tests():
	print("\n[Season Regrow Shop Tests]")

	var farm_baseline: Dictionary = FarmState.get_save_state()
	var plot := _season_open_plot(farm_baseline)
	var saved_time: float = TimeManager.current_time
	var saved_day: int = TimeManager.current_day
	var saved_season: int = TimeManager.current_season
	var saved_year: int = TimeManager.current_year
	var saved_paused: bool = TimeManager.is_paused
	var saved_pause_count: int = TimeManager._pause_count
	var saved_scale: float = TimeManager.time_scale
	var saved_acc: float = TimeManager._time_accumulator
	var money_before: int = MoneySystem.get_money()
	var tracked := ["turnip_seed", "potato_seed", "green_bean_seed", "tomato_seed", "corn_seed", "pumpkin_seed", "green_bean", "fiber_seeds"]
	var counts := {}
	for item_id in tracked:
		counts[item_id] = Inventory.get_item_count(item_id)

	var turnip_data = GrowthSystem.get_crop_data("turnip")
	var bean_data = GrowthSystem.get_crop_data("green_bean")
	var corn_data = GrowthSystem.get_crop_data("corn")
	assert_true(turnip_data != null and bean_data != null and corn_data != null, "Season fixtures should resolve turnip, green bean, and corn")
	var saved_dies: bool = turnip_data.dies_out_of_season if turnip_data != null else true

	var young_turnip := {
		"crop_id": "turnip",
		"stage": 1,
		"days_in_stage": 0,
		"total_days": 2,
		"watered": false,
		"quality": 0,
		"mature": false,
	}
	TimeManager.current_season = 0
	TimeManager.current_day = TimeManager.DAYS_PER_SEASON
	TimeManager.current_time = 10.0
	assert_true(FarmState.load_save_state(_season_with_crop(farm_baseline, plot, young_turnip, FarmState.WATERED)), "Wilt fixture should load")
	FarmState.advance_day()
	var wilted := FarmState.get_cell(plot)
	var wilted_crop := Dictionary(wilted.get("crop", {}))
	assert_true(
		str(wilted_crop.get("crop_id", "")) == "turnip"
			and bool(wilted_crop.get("dead", false))
			and not bool(wilted_crop.get("mature", true)),
		"Season change keeps an out-of-season crop and marks it dead"
	)
	assert_true(int(wilted.get("state", -1)) == FarmState.TILLED, "Wilted soil stays tilled")
	assert_true(not FarmState.can_harvest(plot) and FarmState.harvest(plot).is_empty(), "A dead crop cannot be harvested")
	var dead_round := FarmState.get_save_state()
	assert_true(FarmState.load_save_state(dead_round), "Dead crop save should load")
	var reloaded_dead := Dictionary(FarmState.get_cell(plot).get("crop", {}))
	assert_true(
		str(reloaded_dead.get("crop_id", "")) == "turnip" and bool(reloaded_dead.get("dead", false)) and reloaded_dead.has("dead"),
		"Save and load keep the dead flag"
	)
	assert_true(
		FarmState.dead_crop_sprite_path("turnip") == "res://assets/sprites/crops/turnip_stagedead.png"
			and FarmState.dead_crop_sprite_path("green_bean") == "res://assets/sprites/crops/green_bean_stagedead.png"
			and ResourceLoader.exists(FarmState.dead_crop_sprite_path("turnip")),
		"Known crops resolve their stagedead sprite"
	)
	assert_true(
		FarmState.dead_crop_sprite_path("missing_crop_id") == "res://assets/sprites/crops/crop_dead.png"
			and ResourceLoader.exists(FarmState.dead_crop_sprite_path("missing_crop_id")),
		"A crop without stagedead art falls back to crop_dead.png"
	)
	var visual := FarmPlot.new()
	add_child(visual)
	visual.setup(plot)
	var shown := ""
	if visual._crop_sprite != null and visual._crop_sprite.texture != null:
		shown = str(visual._crop_sprite.texture.resource_path)
	assert_true(shown == FarmState.dead_crop_sprite_path("turnip"), "FarmPlot draws the stagedead sprite for a dead crop")
	assert_true(
		visual._crop_sprite != null
			and visual._crop_sprite.texture != null
			and visual._crop_sprite.scale.x > 0.0
			and is_equal_approx(visual._crop_sprite.scale.x, visual._crop_sprite.scale.y)
			and is_equal_approx(visual._crop_sprite.offset.y, -visual._crop_sprite.texture.get_height() / 2.0),
		"Dead crop sprite uses the same uniform scale and ground alignment as a living crop"
	)
	visual.free()
	var crop_node := Crop.new()
	var crop_sprite := Sprite2D.new()
	crop_sprite.name = "Sprite2D"
	crop_node.add_child(crop_sprite)
	add_child(crop_node)
	crop_node.crop_id = "green_bean"
	crop_node.crop_data = bean_data
	crop_node.current_state = Crop.State.DEAD
	crop_node._update_sprite()
	var crop_shown := ""
	if crop_node.sprite != null and crop_node.sprite.texture != null:
		crop_shown = str(crop_node.sprite.texture.resource_path)
	assert_true(crop_shown == FarmState.dead_crop_sprite_path("green_bean"), "Crop.gd dead state prefers the crop stagedead sprite")
	crop_node.crop_id = "missing_crop_id"
	crop_node._update_sprite()
	var fallback_shown := ""
	if crop_node.sprite != null and crop_node.sprite.texture != null:
		fallback_shown = str(crop_node.sprite.texture.resource_path)
	assert_true(fallback_shown == "res://assets/sprites/crops/crop_dead.png", "Crop.gd dead state falls back to crop_dead.png")
	crop_node.free()
	var young_bean := {
		"crop_id": "green_bean",
		"stage": 1,
		"days_in_stage": 0,
		"total_days": 2,
		"watered": false,
		"quality": 0,
		"mature": true,
	}
	TimeManager.current_season = 0
	TimeManager.current_day = TimeManager.DAYS_PER_SEASON
	assert_true(FarmState.load_save_state(_season_with_crop(farm_baseline, plot, young_bean, FarmState.WATERED)), "Green bean season fixture should load")
	FarmState.advance_day()
	var bean_wilted := Dictionary(FarmState.get_cell(plot).get("crop", {}))
	assert_true(
		str(bean_wilted.get("crop_id", "")) == "green_bean"
			and bool(bean_wilted.get("dead", false))
			and not bool(bean_wilted.get("mature", true))
			and not FarmState.can_harvest(plot),
		"Spring green beans die on summer day 1 and stay on the plot"
	)
	TimeManager.current_day = 2
	TimeManager.current_season = 1
	var bean_stage := int(bean_wilted.get("stage", -1))
	FarmState.water(plot)
	FarmState.advance_day()
	var bean_still := Dictionary(FarmState.get_cell(plot).get("crop", {}))
	assert_true(
		bool(bean_still.get("dead", false))
			and str(bean_still.get("crop_id", "")) == "green_bean"
			and int(bean_still.get("stage", -2)) == bean_stage
			and not bool(bean_still.get("mature", true)),
		"A dead crop does not grow on a later day"
	)
	var turnips_before := Inventory.get_item_count("turnip")
	var stamina_before := StaminaManager.current_stamina
	if stamina_before < 6.0:
		StaminaManager.set_stamina(StaminaManager.max_stamina)
		stamina_before = StaminaManager.current_stamina
	var farm_tools := Farm.new()
	farm_tools.perform_farm_action(plot, ToolManager.ToolType.SICKLE)
	assert_true(
		Dictionary(FarmState.get_cell(plot).get("crop", {})).is_empty()
			and int(FarmState.get_cell(plot).get("state", -1)) == FarmState.TILLED
			and Inventory.get_item_count("turnip") == turnips_before
			and is_equal_approx(StaminaManager.current_stamina, stamina_before - 2.0),
		"Sickle clears a dead crop without harvesting it"
	)
	assert_true(FarmState.load_save_state(dead_round), "Dead turnip fixture reloads for the hoe")
	farm_tools.perform_farm_action(plot, ToolManager.ToolType.HOE)
	assert_true(
		Dictionary(FarmState.get_cell(plot).get("crop", {})).is_empty()
			and int(FarmState.get_cell(plot).get("state", -1)) == FarmState.TILLED,
		"Hoe clears a dead crop and leaves tilled soil"
	)
	TimeManager.current_season = 0
	TimeManager.current_day = 2
	if Inventory.get_item_count("turnip_seed") < 1:
		Inventory.add_item("turnip_seed", 1)
	assert_true(FarmState.plant(plot, "turnip_seed"), "Tilled soil can be planted after the dead crop is cleared")
	var replanted := Dictionary(FarmState.get_cell(plot).get("crop", {}))
	assert_true(str(replanted.get("crop_id", "")) == "turnip" and not bool(replanted.get("dead", true)), "A new planting is alive")
	farm_tools.perform_farm_action(plot, ToolManager.ToolType.HOE)
	farm_tools.perform_farm_action(plot, ToolManager.ToolType.SICKLE)
	var still_alive := Dictionary(FarmState.get_cell(plot).get("crop", {}))
	assert_true(
		str(still_alive.get("crop_id", "")) == "turnip" and not bool(still_alive.get("dead", true)),
		"Hoe and sickle leave a living crop in place"
	)
	farm_tools.free()
	StaminaManager.set_stamina(stamina_before)

	TimeManager.current_season = 0
	TimeManager.current_day = 10
	assert_true(FarmState.load_save_state(_season_with_crop(farm_baseline, plot, young_turnip, FarmState.WATERED)), "Mid-season fixture should load")
	FarmState.advance_day()
	var stayed := FarmState.get_cell(plot)
	assert_true(str(Dictionary(stayed.get("crop", {})).get("crop_id", "")) == "turnip", "A day that does not change season does not wilt")
	assert_true(int(stayed.get("state", -1)) == FarmState.TILLED, "A watered plot dries back to tilled overnight")

	var young_corn := {
		"crop_id": "corn",
		"stage": 1,
		"days_in_stage": 0,
		"total_days": 2,
		"watered": false,
		"quality": 0,
		"mature": false,
	}
	TimeManager.current_season = 1
	TimeManager.current_day = TimeManager.DAYS_PER_SEASON
	assert_true(FarmState.load_save_state(_season_with_crop(farm_baseline, plot, young_corn, FarmState.WATERED)), "Corn fixture should load")
	FarmState.advance_day()
	var corn_cell := FarmState.get_cell(plot)
	assert_true(
		str(Dictionary(corn_cell.get("crop", {})).get("crop_id", "")) == "corn"
			and not bool(Dictionary(corn_cell.get("crop", {})).get("dead", false)),
		"Summer to fall keeps corn because fall is in its seasons"
	)

	if turnip_data != null:
		turnip_data.dies_out_of_season = false
	TimeManager.current_season = 0
	TimeManager.current_day = TimeManager.DAYS_PER_SEASON
	assert_true(FarmState.load_save_state(_season_with_crop(farm_baseline, plot, young_turnip, FarmState.TILLED)), "Persistent crop fixture should load")
	FarmState.advance_day()
	var kept := FarmState.get_cell(plot)
	assert_true(str(Dictionary(kept.get("crop", {})).get("crop_id", "")) == "turnip", "dies_out_of_season false keeps the crop across a season change")
	if turnip_data != null:
		turnip_data.dies_out_of_season = saved_dies

	TimeManager.current_season = 0
	TimeManager.current_day = 5
	var mature_bean := {
		"crop_id": "green_bean",
		"stage": bean_data.growth_days.size() - 1,
		"days_in_stage": 0,
		"total_days": bean_data.get_total_growth_days(),
		"watered": true,
		"quality": 0,
		"mature": true,
	}
	assert_true(FarmState.load_save_state(_season_with_crop(farm_baseline, plot, mature_bean, FarmState.TILLED)), "Regrow fixture should load")
	assert_true(Inventory.can_add_item("green_bean", bean_data.max_harvest), "Inventory should have room for a green bean harvest")
	var harvested: Dictionary = FarmState.harvest(plot)
	var after_harvest := Dictionary(FarmState.get_cell(plot).get("crop", {}))
	assert_true(not harvested.is_empty() and str(harvested.get("crop_id", "")) == "green_bean", "Harvesting a mature green bean yields the crop")
	assert_true(not bool(after_harvest.get("mature", true)) and int(after_harvest.get("regrow_days_left", -1)) == int(bean_data.regrow_days), "Harvest starts a regrow_days countdown")
	assert_true(int(after_harvest.get("stage", -1)) == bean_data.growth_days.size() - 2, "Regrow harvest steps back one stage")

	FarmState.advance_day()
	var dry := Dictionary(FarmState.get_cell(plot).get("crop", {}))
	assert_true(int(dry.get("regrow_days_left", -1)) == int(bean_data.regrow_days) and not bool(dry.get("mature", true)), "An unwatered regrow day does not decrement")

	FarmState.water(plot)
	FarmState.advance_day()
	var once := Dictionary(FarmState.get_cell(plot).get("crop", {}))
	assert_true(int(once.get("regrow_days_left", -1)) == int(bean_data.regrow_days) - 1 and not bool(once.get("mature", true)), "One watered regrow day decrements by 1")
	FarmState.water(plot)
	FarmState.advance_day()
	var twice := Dictionary(FarmState.get_cell(plot).get("crop", {}))
	assert_true(int(twice.get("regrow_days_left", -1)) == int(bean_data.regrow_days) - 2 and not bool(twice.get("mature", true)), "Two watered regrow days stay immature when regrow_days is 3")
	FarmState.water(plot)
	FarmState.advance_day()
	var ripe := Dictionary(FarmState.get_cell(plot).get("crop", {}))
	assert_true(bool(ripe.get("mature", false)) and int(ripe.get("regrow_days_left", -1)) == 0, "Regrow matures only when the countdown reaches 0")
	assert_true(int(ripe.get("stage", -1)) == bean_data.growth_days.size() - 1, "A regrown crop returns to the final stage")

	var old_save := {
		"crop_id": "green_bean",
		"stage": bean_data.growth_days.size() - 2,
		"days_in_stage": 0,
		"total_days": bean_data.get_total_growth_days(),
		"watered": false,
		"quality": 0,
		"mature": false,
	}
	assert_true(FarmState.load_save_state(_season_with_crop(farm_baseline, plot, old_save, FarmState.TILLED)), "Old regrow save should load")
	FarmState.advance_day()
	var migrated := Dictionary(FarmState.get_cell(plot).get("crop", {}))
	assert_true(migrated.has("regrow_days_left") and int(migrated.get("regrow_days_left", -1)) == int(bean_data.regrow_days), "An old save without regrow_days_left starts the countdown and skips an unwatered day")
	FarmState.water(plot)
	FarmState.advance_day()
	var migrated_wet := Dictionary(FarmState.get_cell(plot).get("crop", {}))
	assert_true(int(migrated_wet.get("regrow_days_left", -1)) == int(bean_data.regrow_days) - 1 and not bool(migrated_wet.get("mature", true)), "A migrated countdown decrements only after watering")

	var fresh_bean := {
		"crop_id": "green_bean",
		"stage": 0,
		"days_in_stage": 0,
		"total_days": 0,
		"watered": true,
		"quality": 0,
		"mature": false,
	}
	assert_true(FarmState.load_save_state(_season_with_crop(farm_baseline, plot, fresh_bean, FarmState.WATERED)), "First-growth fixture should load")
	FarmState.advance_day()
	var first := Dictionary(FarmState.get_cell(plot).get("crop", {}))
	assert_true(not first.has("regrow_days_left") and int(first.get("total_days", -1)) == 1 and int(first.get("stage", -1)) == 1 and not bool(first.get("mature", true)), "First growth still uses growth_days and does not start regrow")

	if MoneySystem.get_money() < 300:
		MoneySystem.add_money(1000, MoneySystem.IncomeSource.OTHER, "season_test_pad")
	TimeManager.current_time = 10.0
	TimeManager.current_day = 10
	TimeManager.current_season = 0
	TimeManager.is_paused = false
	TimeManager._pause_count = 0
	var shop = load("res://src/core/economy/ShopSystem.gd").new()
	add_child(shop)
	var caught := {"reason": ""}
	shop.purchase_failed.connect(func(reason: String) -> void: caught["reason"] = reason)
	assert_true(shop.open_shop("seed_shop"), "Seed shop should be open at 10:00")

	var spring_ids: Array = _season_shop_ids(shop, "seed_shop")
	assert_true(spring_ids.has("green_bean_seed") and spring_ids.has("turnip_seed") and spring_ids.has("potato_seed"), "Spring seed shop lists spring seeds including green beans")
	assert_true(not spring_ids.has("fiber_seeds") and spring_ids.has("basic_fertilizer") and not spring_ids.has("sunflower") and not spring_ids.has("daffodil"), "Spring seed shop keeps fertilizer, does not sell fiber seeds, and does not sell foraged flowers")
	assert_true(not spring_ids.has("tomato_seed") and not spring_ids.has("corn_seed") and not spring_ids.has("pumpkin_seed"), "Spring seed shop hides summer and fall seeds")

	caught["reason"] = ""
	var tomato_before: int = Inventory.get_item_count("tomato_seed")
	var money_at_reject: int = MoneySystem.get_money()
	assert_true(not shop.buy_item("tomato_seed", 1), "Spring purchase of tomato seeds should fail")
	assert_true(str(caught["reason"]) == "wrong_season", "Out-of-season seed purchase reports wrong_season")
	assert_true(MoneySystem.get_money() == money_at_reject and Inventory.get_item_count("tomato_seed") == tomato_before, "A rejected seasonal purchase changes neither money nor inventory")

	var turnip_before: int = Inventory.get_item_count("turnip_seed")
	var money_at_turnip: int = MoneySystem.get_money()
	var bought_turnip: bool = shop.buy_item("turnip_seed", 1)
	assert_true(bought_turnip and Inventory.get_item_count("turnip_seed") == turnip_before + 1, "Spring turnip seeds can be bought")
	assert_true(money_at_turnip - MoneySystem.get_money() == shop.calculate_buy_price("turnip_seed", 1), "Spring turnip seeds charge the shop price")

	var bean_before: int = Inventory.get_item_count("green_bean_seed")
	var bought_bean: bool = shop.buy_item("green_bean_seed", 1)
	assert_true(bought_bean and Inventory.get_item_count("green_bean_seed") == bean_before + 1, "Spring green bean seeds can be bought")

	TimeManager.current_season = 1
	var summer_ids: Array = _season_shop_ids(shop, "seed_shop")
	assert_true(summer_ids.has("tomato_seed") and summer_ids.has("corn_seed") and not summer_ids.has("fiber_seeds"), "Summer seed shop lists summer seeds without fiber seeds")
	assert_true(not summer_ids.has("green_bean_seed") and not summer_ids.has("turnip_seed") and not summer_ids.has("potato_seed") and not summer_ids.has("pumpkin_seed"), "Summer seed shop hides spring and fall seeds")
	caught["reason"] = ""
	var summer_turnip_before: int = Inventory.get_item_count("turnip_seed")
	var money_at_summer: int = MoneySystem.get_money()
	assert_true(not shop.buy_item("turnip_seed", 1) and str(caught["reason"]) == "wrong_season", "Summer purchase of turnip seeds should fail as wrong_season")
	assert_true(MoneySystem.get_money() == money_at_summer and Inventory.get_item_count("turnip_seed") == summer_turnip_before, "Summer rejection keeps money and turnip seeds")
	var summer_tomato_before: int = Inventory.get_item_count("tomato_seed")
	assert_true(shop.buy_item("tomato_seed", 1) and Inventory.get_item_count("tomato_seed") == summer_tomato_before + 1, "Summer tomato seeds can be bought")

	var shelf_has_fiber := false
	for shop_id in shop.get_all_shop_ids():
		var shelf = shop.get_shop(str(shop_id))
		if shelf == null:
			continue
		for entry in shelf.items:
			if str(entry.get("item_id", "")) == "fiber_seeds":
				shelf_has_fiber = true
	assert_true(not shelf_has_fiber, "No shop shelf lists fiber_seeds")
	assert_true(ItemDatabase.has_item("fiber_seeds"), "fiber_seeds stays in the item database")

	shop.close_shop()
	remove_child(shop)
	shop.free()

	if turnip_data != null:
		turnip_data.dies_out_of_season = saved_dies
	FarmState.load_save_state(farm_baseline)
	TimeManager.current_time = saved_time
	TimeManager.current_day = saved_day
	TimeManager.current_season = saved_season
	TimeManager.current_year = saved_year
	TimeManager.is_paused = saved_paused
	TimeManager._pause_count = saved_pause_count
	TimeManager.time_scale = saved_scale
	TimeManager._time_accumulator = saved_acc
	var money_delta := MoneySystem.get_money() - money_before
	if money_delta > 0:
		MoneySystem.spend_money(money_delta, MoneySystem.ExpenseType.OTHER, "season_test_restore")
	elif money_delta < 0:
		MoneySystem.add_money(-money_delta, MoneySystem.IncomeSource.OTHER, "season_test_restore")
	for item_id in tracked:
		_season_restore_count(item_id, int(counts[item_id]))
	assert_true(MoneySystem.get_money() == money_before, "Season tests restore the original money")
	assert_true(Inventory.get_item_count("green_bean") == int(counts["green_bean"]), "Season tests restore harvested green beans")
	assert_true(Inventory.get_item_count("tomato_seed") == int(counts["tomato_seed"]), "Season tests restore tomato seeds")

	print("  Season regrow shop: All tests completed")


func _season_open_plot(state: Dictionary) -> Vector2i:
	for raw in state.get("cells", []):
		if str(raw.get("debris", "")) == "":
			return Vector2i(int(raw.get("x", 0)), int(raw.get("y", 0)))
	return Vector2i(1, 1)


func _season_with_crop(state: Dictionary, coord: Vector2i, crop: Dictionary, soil: int) -> Dictionary:
	var data := state.duplicate(true) as Dictionary
	for raw in data.get("cells", []):
		if int(raw.get("x", -1)) == coord.x and int(raw.get("y", -1)) == coord.y:
			raw["state"] = soil
			raw["debris"] = ""
			raw["debris_hits"] = 0
			raw["crop"] = crop.duplicate(true)
			break
	return data


func _season_shop_ids(shop, shop_id: String) -> Array:
	var ids: Array = []
	for entry in shop.get_shop_items(shop_id):
		ids.append(str(entry.get("item_id", "")))
	return ids


func _season_restore_count(item_id: String, before: int) -> void:
	var now := Inventory.get_item_count(item_id)
	if now > before:
		Inventory.remove_item(item_id, now - before)
	elif now < before:
		Inventory.add_item(item_id, before - now)


func run_debug_launch_parse_tests() -> void:
	print("\n[Debug Launch Parse Tests]")

	var enabled := DebugLaunchScript.parse(PackedStringArray([
		"--new-game",
		"--start-day=14",
		"--season=summer",
		"--debug-crops",
	]), true)
	assert_true(
		bool(enabled.get("new_game", false))
			and int(enabled.get("start_day", 0)) == 14
			and str(enabled.get("season", "")) == "summer"
			and bool(enabled.get("debug_crops", false))
			and int(enabled.get("slot", 0)) == -1,
		"--new-game with start-day, season and debug-crops parses all three"
	)

	var reordered := DebugLaunchScript.parse(PackedStringArray([
		"--start-day=7",
		"--season=Winter",
		"--debug-crops",
		"--new-game",
	]), true)
	assert_true(
		bool(reordered.get("new_game", false))
			and int(reordered.get("start_day", 0)) == 7
			and str(reordered.get("season", "")) == "winter"
			and bool(reordered.get("debug_crops", false)),
		"Flags before --new-game still parse, and season is case-insensitive"
	)

	var bounds := DebugLaunchScript.parse(PackedStringArray([
		"--new-game",
		"--start-day=1",
		"--start-day=28",
		"--start-day=29",
		"--season=fall",
		"--season=autumn",
		"--debug-crops",
		"--debug-crop=tomato",
		"--debug-crops=tomato",
	]), true)
	assert_true(int(bounds.get("start_day", 0)) == 28, "start-day 1 and 28 are valid; 29 does not replace 28")
	assert_true(str(bounds.get("season", "")) == "fall", "season=fall is kept and autumn is ignored")
	assert_true(bool(bounds.get("debug_crops", false)), "--debug-crops is a flag; an old --debug-crop= value does not turn it off")

	var rejected := DebugLaunchScript.parse(PackedStringArray([
		"--new-game",
		"--start-day=0",
		"--start-day=abc",
		"--start-day=",
		"--season=",
		"--season=springtime",
		"--debug-crop=tomato",
		"--debug-crops=green_bean",
	]), true)
	assert_true(
		bool(rejected.get("new_game", false))
			and int(rejected.get("start_day", -1)) == 0
			and str(rejected.get("season", "x")) == ""
			and not bool(rejected.get("debug_crops", true)),
		"Out-of-range values are ignored, and --debug-crops does not take an id"
	)

	var plain := DebugLaunchScript.parse(PackedStringArray([
		"--start-day=14",
		"--season=winter",
		"--debug-crops",
		"--load-slot=2",
	]), true)
	assert_true(
		not bool(plain.get("new_game", false))
			and int(plain.get("start_day", -1)) == 0
			and str(plain.get("season", "x")) == ""
			and not bool(plain.get("debug_crops", true))
			and int(plain.get("slot", -1)) == 1,
		"Without --new-game the day, season and debug-crops flags are dropped"
	)

	var only_new := DebugLaunchScript.parse(PackedStringArray(["--new-game"]), true)
	assert_true(
		bool(only_new.get("new_game", false))
			and int(only_new.get("start_day", -1)) == 0
			and str(only_new.get("season", "x")) == ""
			and not bool(only_new.get("debug_crops", true)),
		"--new-game alone leaves day, season and debug-crops unset"
	)

	var release := DebugLaunchScript.parse(PackedStringArray([
		"--new-game",
		"--start-day=14",
		"--season=summer",
		"--debug-crops",
	]), false)
	assert_true(
		not bool(release.get("new_game", false))
			and int(release.get("start_day", -1)) == 0
			and str(release.get("season", "x")) == ""
			and not bool(release.get("debug_crops", true)),
		"Release builds ignore --new-game and the debug calendar flags"
	)

	var last_day := DebugLaunchScript.parse(PackedStringArray([
		"--new-game",
		"--start-day=3",
		"--start-day=10",
		"--start-day=99",
	]), true)
	assert_true(int(last_day.get("start_day", 0)) == 10, "The last valid --start-day wins")

	var pinned := FarmState.progress_one_day_before_mature([2, 2, 2, 3])
	assert_true(
		int(pinned.get("stage", -1)) == 3
			and int(pinned.get("days_in_stage", -1)) == 2
			and int(pinned.get("total_days", -1)) == 8,
		"Tomato-shaped growth [2,2,2,3] is one watered day from mature"
	)
	var bean_pin := FarmState.progress_one_day_before_mature([1, 2, 2, 3])
	assert_true(
		int(bean_pin.get("stage", -1)) == 3
			and int(bean_pin.get("days_in_stage", -1)) == 2
			and int(bean_pin.get("total_days", -1)) == 7,
		"Green-bean-shaped growth [1,2,2,3] is one watered day from mature"
	)
	var single := FarmState.progress_one_day_before_mature([1])
	assert_true(
		int(single.get("stage", -1)) == 0 and int(single.get("days_in_stage", -1)) == 0,
		"A one-day crop sits at stage 0 with zero days in that stage"
	)
	assert_true(FarmState.progress_one_day_before_mature([]).is_empty(), "Empty growth_days has no debug progress")

	var saved_day := TimeManager.current_day
	var saved_season := TimeManager.current_season
	var saved_time := TimeManager.current_time
	var saved_game_season := -1
	if GameSession != null and GameSession.season != null:
		saved_game_season = int(GameSession.season.current_season)
	var farm_baseline: Dictionary = FarmState.get_save_state()
	var tomato_seeds_before := Inventory.get_item_count("tomato_seed")
	var bean_seeds_before := Inventory.get_item_count("green_bean_seed")
	var can_before := FarmState.get_watering_can_water()
	var day_before_noop := TimeManager.current_day
	DebugLaunchScript.apply_new_game_options({
		"new_game": false,
		"start_day": 14,
		"season": "winter",
		"debug_crops": true,
	})
	assert_true(TimeManager.current_day == day_before_noop, "apply without --new-game does not change the day")

	var launch := DebugLaunchScript.parse(PackedStringArray([
		"--debug-crops",
		"--season=summer",
		"--start-day=14",
		"--new-game",
	]), true)
	DebugLaunchScript.apply_new_game_options(launch)
	var tomato_cell := FarmState.get_cell(FarmState.DEBUG_FIRST_RIDGE)
	var bean_cell := FarmState.get_cell(FarmState.DEBUG_SECOND_RIDGE)
	var tomato_crop: Dictionary = tomato_cell.get("crop", {})
	var bean_crop: Dictionary = bean_cell.get("crop", {})
	var tomato = GrowthSystem.get_crop_data("tomato")
	var green_bean = GrowthSystem.get_crop_data("green_bean")
	var tomato_expected: Dictionary = {}
	var bean_expected: Dictionary = {}
	if tomato != null:
		tomato_expected = FarmState.progress_one_day_before_mature(tomato.growth_days)
	if green_bean != null:
		bean_expected = FarmState.progress_one_day_before_mature(green_bean.growth_days)
	var planted := 0
	for y in FarmState.GRID_HEIGHT:
		for x in FarmState.GRID_WIDTH:
			var other: Dictionary = FarmState.get_cell(Vector2i(x, y)).get("crop", {})
			if not other.is_empty():
				planted += 1
	assert_true(
		TimeManager.current_day == 14 and is_equal_approx(TimeManager.current_time, 9.0),
		"apply sets day 14 at 9:00"
	)
	assert_true(TimeManager.current_season == 1, "summer is season index 1")
	assert_true(
		GameSession != null and GameSession.season != null and int(GameSession.season.current_season) == 1,
		"SeasonSystem follows the debug season"
	)
	assert_true(
		int(tomato_cell.get("state", -1)) == FarmState.WATERED
			and str(tomato_cell.get("debris", "x")) == ""
			and str(tomato_crop.get("crop_id", "")) == "tomato"
			and bool(tomato_crop.get("watered", false))
			and not bool(tomato_crop.get("mature", true))
			and not tomato_crop.has("regrow_days_left")
			and int(tomato_crop.get("stage", -1)) == int(tomato_expected.get("stage", -2))
			and int(tomato_crop.get("days_in_stage", -1)) == int(tomato_expected.get("days_in_stage", -2))
			and int(tomato_crop.get("total_days", -1)) == int(tomato_expected.get("total_days", -2)),
		"First ridge holds one watered tomato one day before mature"
	)
	assert_true(
		int(bean_cell.get("state", -1)) == FarmState.WATERED
			and str(bean_cell.get("debris", "x")) == ""
			and str(bean_crop.get("crop_id", "")) == "green_bean"
			and bool(bean_crop.get("watered", false))
			and not bool(bean_crop.get("mature", true))
			and not bean_crop.has("regrow_days_left")
			and int(bean_crop.get("stage", -1)) == int(bean_expected.get("stage", -2))
			and int(bean_crop.get("days_in_stage", -1)) == int(bean_expected.get("days_in_stage", -2))
			and int(bean_crop.get("total_days", -1)) == int(bean_expected.get("total_days", -2)),
		"Next ridge holds one watered green bean one day before mature"
	)
	assert_true(planted == 2, "Debug crops plant tomato and green bean only")
	assert_true(Inventory.get_item_count("tomato_seed") == tomato_seeds_before, "Debug crops do not spend tomato seeds")
	assert_true(Inventory.get_item_count("green_bean_seed") == bean_seeds_before, "Debug crops do not spend green bean seeds")
	assert_true(FarmState.get_watering_can_water() == can_before, "Debug crops do not spend watering-can water")

	FarmState.advance_day()
	var grown_tomato: Dictionary = FarmState.get_cell(FarmState.DEBUG_FIRST_RIDGE).get("crop", {})
	var grown_bean: Dictionary = FarmState.get_cell(FarmState.DEBUG_SECOND_RIDGE).get("crop", {})
	assert_true(
		bool(grown_tomato.get("mature", false)) and not bool(grown_tomato.get("watered", true))
			and bool(grown_bean.get("mature", false)) and not bool(grown_bean.get("watered", true)),
		"One watered night matures both debug crops"
	)
	var before_unknown := FarmState.get_cell(FarmState.DEBUG_FIRST_RIDGE)
	assert_true(not FarmState.place_debug_crop_before_mature("not_a_real_crop"), "Unknown crop id is rejected")
	assert_true(
		FarmState.get_cell(FarmState.DEBUG_FIRST_RIDGE) == before_unknown,
		"Rejecting an unknown crop leaves the cell unchanged"
	)

	FarmState.load_save_state(farm_baseline)
	TimeManager.current_day = saved_day
	TimeManager.current_season = saved_season
	TimeManager.current_time = saved_time
	if saved_game_season >= 0 and GameSession != null and GameSession.season != null:
		GameSession.season.current_season = saved_game_season
	var restored_tomato := FarmState.get_cell(FarmState.DEBUG_FIRST_RIDGE)
	var restored_bean := FarmState.get_cell(FarmState.DEBUG_SECOND_RIDGE)
	var baseline_tomato := {}
	var baseline_bean := {}
	for raw in farm_baseline.get("cells", []):
		if int(raw.get("x", -1)) == FarmState.DEBUG_FIRST_RIDGE.x and int(raw.get("y", -1)) == FarmState.DEBUG_FIRST_RIDGE.y:
			baseline_tomato = raw
		if int(raw.get("x", -1)) == FarmState.DEBUG_SECOND_RIDGE.x and int(raw.get("y", -1)) == FarmState.DEBUG_SECOND_RIDGE.y:
			baseline_bean = raw
	assert_true(
		str(restored_tomato.get("debris", "")) == str(baseline_tomato.get("debris", ""))
			and str(Dictionary(restored_tomato.get("crop", {})).get("crop_id", "")) == str(Dictionary(baseline_tomato.get("crop", {})).get("crop_id", ""))
			and str(restored_bean.get("debris", "")) == str(baseline_bean.get("debris", ""))
			and str(Dictionary(restored_bean.get("crop", {})).get("crop_id", "")) == str(Dictionary(baseline_bean.get("crop", {})).get("crop_id", "")),
		"Debug crop test restores both ridge cells"
	)
	assert_true(TimeManager.current_day == saved_day and TimeManager.current_season == saved_season, "Debug crop test restores the calendar")

	print("  Debug launch parse: All tests completed")

var _day_notices: Array[String] = []

func _on_day_notice(message: String) -> void:
	_day_notices.append(message)

func run_day_start_and_collapse_tests() -> void:
	print("\n[Day Start And Collapse Tests]")

	assert_true(GameManager.forced_overnight_fee(0) == 0, "Broke players pay no collapse fee")
	assert_true(GameManager.forced_overnight_fee(-5) == 0, "Negative gold does not create a fee")
	assert_true(GameManager.forced_overnight_fee(1) == 1, "A fee below 50 takes the smaller held amount")
	assert_true(GameManager.forced_overnight_fee(30) == 30, "30 gold collapses for the whole 30")
	assert_true(GameManager.forced_overnight_fee(200) == 50, "10% under 50 still charges the 50 floor")
	assert_true(GameManager.forced_overnight_fee(499) == 50, "499 gold still uses the 50 floor")
	assert_true(GameManager.forced_overnight_fee(500) == 50, "500 gold is exactly the 10% floor")
	assert_true(GameManager.forced_overnight_fee(1000) == 100, "1000 gold charges 10%")
	assert_true(GameManager.forced_overnight_fee(2500) == 250, "2500 gold charges 10% with no extra cap")
	assert_true(GameManager.day_start_notice({}) == "新的一天开始了", "Empty shipment omits the amount")
	assert_true(
		GameManager.day_start_notice({"success": false, "reason": "empty"}) == "新的一天开始了",
		"An empty bin reason omits the amount"
	)
	assert_true(
		GameManager.day_start_notice({"total_money": 120}) == "新的一天开始了，出货到账 120 金",
		"A payout names the credited amount"
	)
	assert_true(
		GameManager.day_start_notice({"total_money": 80}, 50) == "新的一天开始了，出货到账 80 金。\n凌晨倒地，扣除 50 金",
		"Collapse notice keeps the payout and the fee"
	)

	var saved_day: int = TimeManager.current_day
	var saved_season: int = TimeManager.current_season
	var saved_year: int = TimeManager.current_year
	var saved_time: float = TimeManager.current_time
	var saved_paused: bool = TimeManager.is_paused
	var saved_pause_count: int = TimeManager._pause_count
	var saved_money: int = MoneySystem.get_money()
	var saved_stamina: float = StaminaManager.current_stamina
	var saved_active: bool = GameManager.is_game_active
	var saved_spawn: String = GameManager.current_spawn_point
	var saved_slot: int = SaveManager.get_current_slot()
	var farm_snapshot: Dictionary = FarmState.get_save_state()
	var shipping_snapshot: Dictionary = ShippingSystem.save_state()
	var scene_path := get_tree().current_scene.scene_file_path if get_tree().current_scene else ""
	if saved_slot >= 0:
		SaveManager.reset_session(-1)
	TimeManager.current_day = 3
	TimeManager.current_time = 10.0
	GameManager.is_game_active = false
	GameManager.current_spawn_point = "farm_start"
	MoneySystem.set_money(1000)
	var idle_day := TimeManager.current_day
	GameManager.advance_day("forced_2am")
	assert_true(
		TimeManager.current_day == idle_day and MoneySystem.get_money() == 1000,
		"Inactive game does not collapse or charge"
	)

	if not GameManager.notification_requested.is_connected(_on_day_notice):
		GameManager.notification_requested.connect(_on_day_notice)
	GameManager.is_game_active = true
	ShippingSystem.clear_bin()
	assert_true(ShippingSystem.add_item("turnip", 4, 0), "Sleep fixture can fill the shipping bin")
	var sleep_sale := int(ShippingSystem.calculate_total_value().get("total_value", 0))
	StaminaManager.set_stamina(11.0)
	_day_notices.clear()
	GameManager.advance_day("sleep")
	assert_true(sleep_sale > 0, "Sleep fixture shipment is worth something")
	assert_true(MoneySystem.get_money() == 1000 + sleep_sale, "Sleep pays the bin and does not charge a fee")
	assert_true(
		is_equal_approx(StaminaManager.current_stamina, StaminaManager.max_stamina),
		"Sleep refills stamina"
	)
	assert_true(GameManager.current_spawn_point == "farm_start", "Sleep leaves the spawn point alone")
	assert_true(
		get_tree().current_scene != null and get_tree().current_scene.scene_file_path == scene_path,
		"Sleep does not change the current scene"
	)
	assert_true(
		_day_notices.size() == 1 and _day_notices[0] == "新的一天开始了，出货到账 %d 金" % sleep_sale,
		"Sleep notice names the shipment payout"
	)
	assert_true(
		_unit_toast_has("昨日出货 +%d 金" % sleep_sale),
		"睡觉后弹出昨日出货金额"
	)

	MoneySystem.set_money(200)
	ShippingSystem.clear_bin()
	StaminaManager.set_stamina(6.0)
	_day_notices.clear()
	GameManager.advance_day("forced_2am")
	assert_true(MoneySystem.get_money() == 150, "200 gold at 2am pays the 50 floor and stays non-negative")
	assert_true(
		is_equal_approx(StaminaManager.current_stamina, StaminaManager.max_stamina),
		"Passing out still refills stamina"
	)
	assert_true(GameManager.current_spawn_point == GameManager.PLAYER_HOUSE_SPAWN, "2am records the farmhouse spawn")
	assert_true(
		get_tree().current_scene != null and get_tree().current_scene.scene_file_path == scene_path,
		"A test runner is not swapped for the farmhouse"
	)
	assert_true(
		_day_notices.size() == 1 and _day_notices[0] == "新的一天开始了。\n凌晨倒地，扣除 50 金",
		"Empty bin at 2am names the fee and omits a payout"
	)

	MoneySystem.set_money(30)
	ShippingSystem.clear_bin()
	_day_notices.clear()
	GameManager.advance_day("forced_2am")
	assert_true(MoneySystem.get_money() == 0, "Less than 50 gold is taken entirely and not driven negative")
	assert_true(
		_day_notices.size() == 1 and _day_notices[0] == "新的一天开始了。\n凌晨倒地，扣除 30 金",
		"The smaller fee is the amount actually taken"
	)

	MoneySystem.set_money(1000)
	ShippingSystem.clear_bin()
	assert_true(ShippingSystem.add_item("turnip", 4, 0), "Collapse fixture can fill the shipping bin")
	var collapse_sale := int(ShippingSystem.calculate_total_value().get("total_value", 0))
	_day_notices.clear()
	GameManager.advance_day("forced_2am")
	assert_true(
		MoneySystem.get_money() == 1000 - 100 + collapse_sale,
		"2am takes 10% first and then credits the whole shipment"
	)
	assert_true(
		_day_notices.size() == 1
			and _day_notices[0] == "新的一天开始了，出货到账 %d 金。\n凌晨倒地，扣除 100 金" % collapse_sale,
		"2am notice names both the payout and the 10% fee"
	)
	assert_true(not GameManager._advancing_day, "Day advance releases its guard")

	if GameManager.notification_requested.is_connected(_on_day_notice):
		GameManager.notification_requested.disconnect(_on_day_notice)
	_day_notices.clear()
	TimeManager.current_day = saved_day
	TimeManager.current_season = saved_season
	TimeManager.current_year = saved_year
	TimeManager.current_time = saved_time
	TimeManager._pause_count = saved_pause_count
	TimeManager.is_paused = saved_paused
	FarmState.load_save_state(farm_snapshot)
	ShippingSystem.load_state(shipping_snapshot)
	StaminaManager.set_stamina(saved_stamina)
	MoneySystem.set_money(saved_money)
	GameManager.is_game_active = saved_active
	GameManager.current_spawn_point = saved_spawn
	GameManager._advancing_day = false
	if saved_slot >= 0:
		SaveManager.reset_session(saved_slot)
	else:
		SaveManager.reset_session(-1)

	print("  Day start and collapse: All tests completed")


func run_eat_food_stamina_tests() -> void:
	print("\n[Eat Food Stamina Tests]")
	# 体力已满时不吃：不扣物品，体力保持上限，避免浪费食物。
	# 没满时允许吃，溢出的部分被 restore_stamina 钳在上限，物品仍然消耗。
	var inv_snapshot: Dictionary = Inventory.save_state()
	var saved_stamina := StaminaManager.current_stamina
	var saved_max := StaminaManager.max_stamina

	var berry: ItemDatabase.ItemData = ItemDatabase.get_item("wild_berry")
	var bread: ItemDatabase.ItemData = ItemDatabase.get_item("bread")
	var seed: ItemDatabase.ItemData = ItemDatabase.get_item("turnip_seed")
	var stone: ItemDatabase.ItemData = ItemDatabase.get_item("stone")
	assert_true(berry != null and bread != null and seed != null and stone != null, "Eat fixtures resolve berry, bread, seed, and stone")
	assert_true(berry.use_effect.has("energy") and int(berry.use_effect["energy"]) == 8, "wild_berry restores 8 energy")
	assert_true(bread.use_effect.has("energy") and int(bread.use_effect["energy"]) == 30, "bread restores 30 energy")
	assert_true(not seed.use_effect.has("energy"), "Seeds have no energy and must not be eaten")
	assert_true(not stone.use_effect.has("energy"), "Stone has no energy and must not be eaten")

	Inventory.clear_inventory()
	Inventory.set_slot(0, "wild_berry", 2)
	Inventory.set_selected_hotbar_index(0)
	StaminaManager.set_stamina(40.0)
	assert_true(Inventory.use_selected_item() == Inventory.EAT_ATE, "Eating wild_berry succeeds")
	assert_true(is_equal_approx(StaminaManager.current_stamina, 48.0), "wild_berry restores 8 stamina (40 -> 48)")
	assert_true(Inventory.get_item_count("wild_berry") == 1, "Eating removes one wild_berry")
	assert_true(Inventory.get_slot(0).quantity == 1, "The selected stack drops by one")

	assert_true(Inventory.use_selected_item() == Inventory.EAT_ATE, "A second berry can be eaten")
	assert_true(is_equal_approx(StaminaManager.current_stamina, 56.0), "Second berry restores another 8 (48 -> 56)")
	assert_true(Inventory.get_item_count("wild_berry") == 0, "Both berries are consumed")
	assert_true(Inventory.use_selected_item() == Inventory.EAT_NOT_EDIBLE, "An empty slot is not edible")
	assert_true(is_equal_approx(StaminaManager.current_stamina, 56.0), "Empty use does not change stamina")

	Inventory.set_slot(0, "bread", 1)
	Inventory.set_selected_hotbar_index(0)
	StaminaManager.set_stamina(50.0)
	assert_true(Inventory.use_selected_item() == Inventory.EAT_ATE, "Eating bread succeeds")
	assert_true(is_equal_approx(StaminaManager.current_stamina, 80.0), "bread restores 30 stamina (50 -> 80)")
	assert_true(Inventory.get_item_count("bread") == 0, "Eating removes the bread")

	Inventory.set_slot(0, "bread", 1)
	StaminaManager.set_stamina(95.0)
	assert_true(Inventory.use_selected_item() == Inventory.EAT_ATE, "Eating below the cap still consumes the food")
	assert_true(is_equal_approx(StaminaManager.current_stamina, StaminaManager.max_stamina), "Overflow is clamped to max stamina")
	assert_true(Inventory.get_item_count("bread") == 0, "Clamped eat still removes one bread")

	Inventory.set_slot(0, "wild_berry", 3)
	Inventory.set_selected_hotbar_index(0)
	StaminaManager.set_stamina(StaminaManager.max_stamina)
	assert_true(Inventory.use_selected_item() == Inventory.EAT_FULL, "Full stamina refuses to eat")
	assert_true(is_equal_approx(StaminaManager.current_stamina, StaminaManager.max_stamina), "Full stamina stays at the cap")
	assert_true(Inventory.get_item_count("wild_berry") == 3, "Refusing at full stamina does not remove the berry")

	Inventory.set_slot(0, "turnip_seed", 4)
	Inventory.set_selected_hotbar_index(0)
	StaminaManager.set_stamina(30.0)
	assert_true(Inventory.use_selected_item() == Inventory.EAT_NOT_EDIBLE, "Seeds are not eaten")
	assert_true(Inventory.get_item_count("turnip_seed") == 4, "Seed count stays put")
	assert_true(is_equal_approx(StaminaManager.current_stamina, 30.0), "Seeds do not restore stamina")

	Inventory.set_slot(0, "stone", 6)
	assert_true(Inventory.use_selected_item() == Inventory.EAT_NOT_EDIBLE, "Stone is not eaten")
	assert_true(Inventory.get_item_count("stone") == 6, "Stone count stays put")
	assert_true(is_equal_approx(StaminaManager.current_stamina, 30.0), "Stone does not restore stamina")

	Inventory.load_state(inv_snapshot)
	StaminaManager.set_max_stamina(saved_max)
	StaminaManager.set_stamina(saved_stamina)
	print("  Eat food stamina: All tests completed")

func run_watering_can_upgrade_and_rain_tests() -> void:
	print("\n[Watering Can Upgrade And Rain Tests]")

	var farm_snapshot: Dictionary = FarmState.get_save_state()
	var inv_snapshot: Dictionary = Inventory.save_state()
	var money_before: int = MoneySystem.get_money()
	var saved_time: float = TimeManager.current_time
	var saved_day: int = TimeManager.current_day
	var saved_season: int = TimeManager.current_season
	var saved_year: int = TimeManager.current_year
	var saved_paused: bool = TimeManager.is_paused
	var saved_pause_count: int = TimeManager._pause_count
	var saved_weather: String = GameSession.weather.get_current_weather()
	var saved_state: int = GameManager.current_state
	var saved_active: bool = GameManager.is_game_active
	var tree_paused: bool = get_tree().paused

	FarmState.reset()
	assert_true(FarmState.get_watering_can_max_uses() == 20, "未升级水壶是 20 次")
	assert_true(FarmState.get_watering_can_uses_left() == 20, "新水壶是满的 20 次")
	assert_true(FarmState.get_watering_can_max_water() == 100, "铜壶水量上限是 100")

	var iron_before: int = Inventory.get_item_count("iron_ingot")
	if iron_before > 0:
		Inventory.remove_item("iron_ingot", iron_before)
	var coins_before: int = Inventory.get_item_count("gold_coins")
	if coins_before > 0:
		Inventory.remove_item("gold_coins", coins_before)
	MoneySystem.set_money(0)

	var system: ToolUpgrade = ToolUpgrade.new()
	add_child(system)
	system.set_inventory(Inventory)
	assert_true(not system.upgrade_tool(ToolUpgrade.ToolType.WATERING_CAN), "没有材料和金币时不能升级水壶")
	assert_true(FarmState.get_watering_can_max_uses() == 20, "升级失败时水壶仍是 20 次")

	FarmState.set_watering_can_water(15)
	var requirements: Array = system.get_upgrade_requirements(ToolUpgrade.ToolTier.COPPER)
	var gold_cost: int = 0
	for req in requirements:
		if str(req.material_id) == "gold_coins":
			gold_cost = int(req.quantity)
			MoneySystem.set_money(gold_cost)
		else:
			Inventory.add_item(str(req.material_id), int(req.quantity))
	assert_true(gold_cost == 500, "铜升铁花费 500 金币")
	assert_true(system.upgrade_tool(ToolUpgrade.ToolType.WATERING_CAN), "材料加金币可以升级水壶")
	var upgraded = system.get_tool_data(ToolUpgrade.ToolType.WATERING_CAN)
	assert_true(upgraded != null and int(upgraded.current_tier) == ToolUpgrade.ToolTier.IRON, "水壶升到铁")
	assert_true(FarmState.get_watering_can_max_uses() == 40, "升级后水壶是 40 次")
	assert_true(FarmState.get_watering_can_max_water() == 200, "铁壶水量上限是 200")
	assert_true(FarmState.get_watering_can_uses_left() == 40, "升级后立刻灌满")
	assert_true(MoneySystem.get_money() == 0, "升级扣掉金币")
	assert_true(Inventory.get_item_count("iron_ingot") == 0, "升级消耗铁锭")
	assert_true(not system.upgrade_tool(ToolUpgrade.ToolType.WATERING_CAN), "没有下一级材料时不再升级")
	assert_true(FarmState.get_watering_can_max_uses() == 40, "下一级失败后仍是 40 次")
	system.free()

	var again: ToolUpgrade = ToolUpgrade.new()
	add_child(again)
	again.sync_watering_can_from_farm()
	var synced = again.get_tool_data(ToolUpgrade.ToolType.WATERING_CAN)
	assert_true(synced != null and int(synced.current_tier) == ToolUpgrade.ToolTier.IRON, "再次打开升级界面时铁壶不会退回铜")
	again.free()

	FarmState.set_watering_can_water(50)
	var upgraded_save: Dictionary = FarmState.get_save_state()
	FarmState.reset()
	assert_true(FarmState.get_watering_can_max_uses() == 20, "重置后回到 20 次")
	assert_true(FarmState.load_save_state(upgraded_save), "铁壶存档可以读回")
	assert_true(FarmState.get_watering_can_max_uses() == 40, "存档记住 40 次上限")
	assert_true(FarmState.get_watering_can_uses_left() == 10, "存档记住剩余水量")

	var legacy: Dictionary = upgraded_save.duplicate(true)
	legacy.erase("watering_can_max_water")
	legacy.erase("watering_can_water")
	assert_true(FarmState.load_save_state(legacy), "旧档可以读")
	assert_true(FarmState.get_watering_can_max_uses() == 20, "旧档没有上限字段时仍是 20 次")
	assert_true(FarmState.get_watering_can_uses_left() == 20, "旧档没有水量字段时按满水")

	FarmState.reset()
	TimeManager.current_season = 0
	TimeManager.current_day = 10
	var bare: Dictionary = FarmState.get_save_state()
	for raw in bare["cells"]:
		if int(raw.get("x", -1)) == 5 and int(raw.get("y", -1)) == 1:
			raw["state"] = FarmState.UNTILLED
			raw["debris"] = ""
			raw["moisture"] = 0
			raw["crop"] = {
				"crop_id": "turnip",
				"stage": 0,
				"days_in_stage": 0,
				"total_days": 0,
				"watered": false,
				"quality": 0,
				"mature": false,
			}
		elif int(raw.get("x", -1)) == 6 and int(raw.get("y", -1)) == 1:
			raw["state"] = FarmState.UNTILLED
			raw["debris"] = ""
			raw["moisture"] = 0
			raw["crop"] = {}
	assert_true(FarmState.load_save_state(bare), "雨天夹具可以读")
	GameSession.weather.set_current_weather("rainy")
	GameSession.weather.apply_day_start_watering()
	var cropped := FarmState.get_cell(Vector2i(5, 1))
	var empty := FarmState.get_cell(Vector2i(6, 1))
	assert_true(int(cropped.get("state", -1)) == FarmState.WATERED and bool(Dictionary(cropped.get("crop", {})).get("watered", false)), "雨天把有作物的格子浇湿")
	assert_true(int(empty.get("state", -1)) == FarmState.UNTILLED, "雨天不浇空的未翻地")

	FarmState.reset()
	TimeManager.current_season = 0
	TimeManager.current_day = 10
	var plot := Vector2i(1, 1)
	var open_soil := Vector2i(2, 1)
	var untouched := Vector2i(3, 1)
	var guarded := Vector2i(4, 1)
	assert_true(Inventory.add_item("turnip_seed", 1), "雨天夹具有一包萝卜种子")
	assert_true(FarmState.till(plot) and FarmState.plant(plot, "turnip_seed"), "雨天夹具翻地并种下萝卜")
	assert_true(FarmState.till(open_soil), "雨天夹具有一块空耕地")
	GameSession.weather.set_current_weather("rainy")
	FarmState.advance_day()
	var dried := FarmState.get_cell(plot)
	var dried_crop: Dictionary = dried.get("crop", {})
	assert_true(int(dried.get("state", -1)) == FarmState.TILLED and not bool(dried_crop.get("watered", true)) and int(dried_crop.get("total_days", -1)) == 0, "过夜结算本身不因当前是雨天而浇水，未浇过的作物不生长")
	GameSession.weather.apply_day_start_watering()
	var soaked := FarmState.get_cell(plot)
	var soaked_crop: Dictionary = soaked.get("crop", {})
	assert_true(int(soaked.get("state", -1)) == FarmState.WATERED and bool(soaked_crop.get("watered", false)) and int(soaked_crop.get("total_days", -1)) == 0, "雨天开始后耕地被浇湿，但不再额外长一天")
	assert_true(int(FarmState.get_cell(open_soil).get("state", -1)) == FarmState.WATERED, "雨天浇湿没有作物的耕地")
	assert_true(int(FarmState.get_cell(untouched).get("state", -1)) == FarmState.UNTILLED, "雨天不改未翻的空地")
	FarmState.advance_day()
	var grown: Dictionary = FarmState.get_cell(plot).get("crop", {})
	assert_true(int(grown.get("total_days", -1)) == 1, "雨天浇过的下一夜作物生长")

	FarmState.advance_day()
	GameSession.weather.set_current_weather("sunny")
	GameSession.weather.apply_day_start_watering()
	assert_true(int(FarmState.get_cell(plot).get("state", -1)) == FarmState.TILLED, "晴天不会把耕地浇湿")

	assert_true(FarmState.till(guarded), "暴风雨夹具可以翻开一块新地")
	GameSession.weather.forced_weather = "stormy"
	TimeManager.current_time = 9.0
	GameSession.weather._on_day_changed(TimeManager.current_day)
	assert_true(GameSession.weather.get_current_weather() == "stormy", "可钉住暴风雨")
	assert_true(int(FarmState.get_cell(guarded).get("state", -1)) == FarmState.TILLED, "重置时刻的 day_changed 不浇地")
	TimeManager.current_time = 6.0
	GameSession.weather._on_day_changed(TimeManager.current_day)
	assert_true(int(FarmState.get_cell(guarded).get("state", -1)) == FarmState.WATERED, "过夜 6 点的暴风雨浇湿耕地")
	assert_true(int(FarmState.get_cell(untouched).get("state", -1)) == FarmState.UNTILLED, "暴风雨也不浇空的未翻地")
	GameSession.weather.forced_weather = ""

	DialogueManager._trigger_single_effect({"type": "open_tool_upgrade"})
	var from_dialogue := get_tree().root.find_child("ToolUpgradeUI", true, false)
	assert_true(from_dialogue != null and from_dialogue.visible, "水壶对话效果打开升级界面")
	if from_dialogue and from_dialogue.has_method("close"):
		from_dialogue.close()
		from_dialogue.free()

	TimeManager.current_time = 10.0
	var packed := load("res://src/entities/npc/NPC.tscn") as PackedScene
	assert_true(packed != null, "NPC 场景可以加载")
	if packed != null:
		var tom := packed.instantiate() as NPC
		tom.npc_id = "blacksmith_tom"
		add_child(tom)
		assert_true(tom.can_interact(), "上午的铁匠汤姆可以交互")
		tom.interact()
		var smith_ui := get_tree().root.find_child("ToolUpgradeUI", true, false)
		assert_true(smith_ui != null and smith_ui.visible, "铁匠汤姆打开工具升级界面")
		assert_true(not DialogueManager.is_in_dialogue(), "铁匠交互直接打开升级界面，不卡在对话里")
		if smith_ui and smith_ui.has_method("close"):
			smith_ui.close()
		tom.free()
		if smith_ui and is_instance_valid(smith_ui):
			smith_ui.free()

	GameSession.weather.forced_weather = ""
	GameSession.weather.set_current_weather(saved_weather)
	TimeManager.current_time = saved_time
	TimeManager.current_day = saved_day
	TimeManager.current_season = saved_season
	TimeManager.current_year = saved_year
	TimeManager._pause_count = saved_pause_count
	TimeManager.is_paused = saved_paused
	MoneySystem.set_money(money_before)
	Inventory.load_state(inv_snapshot)
	FarmState.load_save_state(farm_snapshot)
	GameManager.current_state = saved_state
	GameManager.is_game_active = saved_active
	get_tree().paused = tree_paused
	print("  Watering can upgrade and rain: All tests completed")


func run_debug_time_skip_tests() -> void:
	print("\n[Debug Time Skip Tests]")
	var key := InputEventKey.new()
	key.pressed = true
	key.echo = false
	key.keycode = KEY_F7
	key.physical_keycode = KEY_F7
	assert_true(not GameManager.wants_debug_time_skip(key, false), "发行版不响应 F7 跳时")
	var mouse := InputEventMouseButton.new()
	mouse.pressed = true
	assert_true(not GameManager.wants_debug_time_skip(mouse, false), "发行版对任意事件都不跳时")
	var target := GameManager.debug_time_skip_target()
	var minute := int((target - float(int(target))) * 60.0)
	assert_true(
		is_equal_approx(target, 25.0 + 55.0 / 60.0) and target < 26.0 and int(target) % 24 == 1 and minute == 55,
		"跳时目标是 1:55（25 + 55/60），且小于 2:00"
	)

	var saved_state = GameManager.current_state
	var saved_active = GameManager.is_game_active
	var saved_paused := get_tree().paused
	var saved_time := TimeManager.current_time
	var saved_accum := TimeManager._time_accumulator
	var saved_toasts := _debug_skip_toast_signature()

	GameManager.is_game_active = true
	GameManager.current_state = GameManager.GameState.PLAYING
	get_tree().paused = false
	assert_true(GameManager._debug_time_skip_allowed(), "PLAYING 且未暂停、无模态时可以跳时")

	get_tree().paused = true
	assert_true(not GameManager._debug_time_skip_allowed(), "场景树暂停时不能跳时")
	_assert_f7_does_not_skip(key, saved_time, saved_accum, saved_toasts, "暂停时 F7 不改时间也不弹 toast")
	get_tree().paused = false

	GameManager.current_state = GameManager.GameState.PAUSED
	assert_true(not GameManager._debug_time_skip_allowed(), "暂停菜单状态不能跳时")
	_assert_f7_does_not_skip(key, saved_time, saved_accum, saved_toasts, "暂停状态时 F7 不改时间也不弹 toast")
	GameManager.current_state = GameManager.GameState.PLAYING
	assert_true(GameManager._debug_time_skip_allowed(), "回到 PLAYING 且未暂停后可以跳时")

	var modal := Control.new()
	modal.name = "F7ModalProbe"
	add_child(modal)
	var stack_before := UIManager._stack.size()
	UIManager._stack.append({
		"id": "f7_probe",
		"node": modal,
		"focus": null,
		"pause": false,
	})
	assert_true(UIManager.has_open_modal() and not get_tree().paused, "模态夹具打开且场景树未暂停")
	assert_true(not GameManager._debug_time_skip_allowed(), "有中心模态时不能跳时")
	_assert_f7_does_not_skip(key, saved_time, saved_accum, saved_toasts, "有模态时 F7 不改时间也不弹 toast")
	while UIManager._stack.size() > stack_before:
		UIManager._stack.pop_back()
	modal.free()
	assert_true(not UIManager.has_open_modal(), "模态夹具已清掉")
	assert_true(GameManager._debug_time_skip_allowed(), "关掉模态后可以跳时")

	var upgrade := Control.new()
	upgrade.name = "ToolUpgradeUI"
	upgrade.visible = true
	add_child(upgrade)
	assert_true(
		upgrade.visible and not get_tree().paused and not UIManager.has_open_modal(),
		"升级界面可见且未进暂停或模态栈"
	)
	assert_true(not GameManager._debug_time_skip_allowed(), "可见工具升级界面时不能跳时")
	_assert_f7_does_not_skip(key, saved_time, saved_accum, saved_toasts, "升级界面开着时 F7 不改时间也不弹 toast")
	upgrade.visible = false
	assert_true(GameManager._debug_time_skip_allowed(), "隐藏的升级界面不拦截跳时")
	upgrade.free()

	var blocker := Control.new()
	blocker.name = "F7CenterBlocker"
	blocker.visible = true
	blocker.add_to_group(QuestTracker.BLOCKER_GROUP)
	add_child(blocker)
	assert_true(not GameManager._debug_time_skip_allowed(), "可见 quest_bar_blockers 时不能跳时")
	_assert_f7_does_not_skip(key, saved_time, saved_accum, saved_toasts, "中心遮挡开着时 F7 不改时间也不弹 toast")
	blocker.visible = false
	assert_true(GameManager._debug_time_skip_allowed(), "隐藏的中心遮挡不拦截跳时")
	blocker.free()

	assert_true(is_equal_approx(TimeManager.current_time, saved_time), "门闩测试没有改时间")
	assert_true(is_equal_approx(TimeManager._time_accumulator, saved_accum), "门闩测试没有改时间累计")
	GameManager.current_state = saved_state
	GameManager.is_game_active = saved_active
	get_tree().paused = saved_paused
	print("  Debug time skip: All tests completed")


func _debug_skip_toast_signature() -> String:
	if UIManager == null or UIManager._toast_root == null:
		return ""
	var parts: PackedStringArray = []
	for child in UIManager._toast_root.get_children():
		if child.is_queued_for_deletion():
			continue
		parts.append("%s#%s" % [str(child.get_meta("toast_text", "")), str(child.get_meta("toast_count", 1))])
	return "|".join(parts)


func _assert_f7_does_not_skip(event: InputEvent, time_before: float, accum_before: float, toast_before: String, message: String) -> void:
	if GameManager._debug_time_skip_allowed():
		assert_true(false, message)
		return
	GameManager._unhandled_input(event)
	var time_same := is_equal_approx(TimeManager.current_time, time_before)
	var accum_same := is_equal_approx(TimeManager._time_accumulator, accum_before)
	var toast_same := _debug_skip_toast_signature() == toast_before
	if not time_same:
		TimeManager.current_time = time_before
	if not accum_same:
		TimeManager._time_accumulator = accum_before
	assert_true(time_same and accum_same and toast_same, message)


func run_tool_upgrade_material_name_tests() -> void:
	print("\n[Tool Upgrade Material Names]")
	var ui := ToolUpgradeUI.new()
	assert_true(ui._material_display_name("iron_ingot") == "铁锭", "iron_ingot 显示为铁锭")
	assert_true(ui._material_display_name("gold_coins") == "金币", "gold_coins 显示为金币")
	assert_true(ui._material_display_name("gold_ingot") == "金锭", "gold_ingot 显示为金锭")
	assert_true(ui._material_display_name("diamond") == "钻石", "diamond 显示为钻石")
	assert_true(ui._material_display_name("missing_upgrade_material") == "missing_upgrade_material", "没有中文名时回退材料 id")
	ui.free()
	print("  Tool upgrade material names: All tests completed")


func run_tool_upgrade_focus_select_tests() -> void:
	print("\n[Tool Upgrade Focus Select]")
	var hoe_button := Button.new()
	hoe_button.set_meta("tool_type", ToolUpgrade.ToolType.HOE)
	var plain_button := Button.new()
	assert_true(ToolUpgradeUI.selection_for_focus_target(hoe_button) == ToolUpgrade.ToolType.HOE, "工具按钮焦点解析为该工具")
	assert_true(ToolUpgradeUI.selection_for_focus_target(plain_button) == -1, "没有工具标记的按钮不改变选中")
	hoe_button.free()
	plain_button.free()

	var saved_state = GameManager.current_state
	var saved_active = GameManager.is_game_active
	var saved_paused := get_tree().paused
	var inv_snapshot: Dictionary = Inventory.save_state()
	var money_before := MoneySystem.get_money()
	var packed := load("res://src/ui/menus/ToolUpgradeUI.tscn") as PackedScene
	assert_true(packed != null, "工具升级界面可以加载")
	var ui: ToolUpgradeUI = null
	if packed != null:
		ui = packed.instantiate() as ToolUpgradeUI
		add_child(ui)
		ui.open()
		assert_true(ui._tool_buttons.size() >= 2, "升级界面至少有两行工具")
		if ui._tool_buttons.size() >= 2:
			var first: Button = ui._tool_buttons[0]
			var second: Button = ui._tool_buttons[1]
			var first_type := int(first.get_meta("tool_type"))
			var second_type := int(second.get_meta("tool_type"))
			var first_name := str(ui.tool_upgrade_system.get_tool_data(first_type).get_type_name())
			var second_name := str(ui.tool_upgrade_system.get_tool_data(second_type).get_type_name())
			assert_true(ui.selected_tool_type == first_type, "打开界面时第一行已经被选中")
			assert_true(ui.tool_name_label.text == first_name, "打开界面时右侧名称是第一行工具")
			assert_true(str(ui.tool_tier_label.text).begins_with("当前等级:"), "打开界面时右侧有等级")
			assert_true(str(ui.upgrade_effects_label.text) != "", "打开界面时右侧有效果")
			assert_true(str(ui.upgrade_button.text) != "选择工具", "打开界面时升级按钮已按该工具刷新")
			var material_text := ""
			for child in ui.materials_list.get_children():
				if child.is_queued_for_deletion() or not (child is HBoxContainer):
					continue
				for sub in child.get_children():
					if sub is Label and not sub.is_queued_for_deletion():
						material_text += str(sub.text)
			assert_true("铁锭" in material_text and "金币" in material_text, "打开界面时右侧材料是第一行的需求")
			assert_true(ui._focus_owner() == first, "打开界面时绿框在第一行")

			ui._select_tool_type(second_type)
			assert_true(ui.selected_tool_type == second_type and ui.tool_name_label.text == second_name, "选中函数会刷新右侧名称")
			ui._select_tool_type(second_type)
			ui._select_tool_type(-1)
			assert_true(ui.selected_tool_type == second_type and ui.tool_name_label.text == second_name, "重复选中或空类型不会清空资料")

			ui._grab(first)
			assert_true(ui.selected_tool_type == first_type and ui.tool_name_label.text == first_name, "焦点落到工具行时立刻选中")
			var down := InputEventAction.new()
			down.action = "ui_down"
			down.pressed = true
			ui._input(down)
			assert_true(ui.selected_tool_type == second_type and ui.tool_name_label.text == second_name, "下键移到下一行时右侧资料跟着变")
			assert_true(ui._focus_owner() == second, "下键后绿框在下一行")
			var up := InputEventAction.new()
			up.action = "ui_up"
			up.pressed = true
			ui._input(up)
			assert_true(ui.selected_tool_type == first_type and ui._focus_owner() == first, "上键回到上一行时也选中该工具")

			var tab := InputEventAction.new()
			tab.action = "ui_focus_next"
			tab.pressed = true
			ui._input(tab)
			assert_true(ui.selected_tool_type == second_type and ui.tool_name_label.text == second_name, "Tab 链移到工具行时刷新资料")

			var last: Button = ui._tool_buttons[ui._tool_buttons.size() - 1]
			ui._grab(last)
			var last_type := ui.selected_tool_type
			var last_name := str(ui.tool_name_label.text)
			var last_tier := str(ui.tool_tier_label.text)
			var last_effect := str(ui.upgrade_effects_label.text)
			var last_button := str(ui.upgrade_button.text)
			var next_tab := InputEventAction.new()
			next_tab.action = "ui_focus_next"
			next_tab.pressed = true
			ui._input(next_tab)
			var parked := ui._focus_owner()
			assert_true(parked == ui.upgrade_button or parked == ui.close_button, "工具列表末尾再 Tab 会落到升级或关闭")
			assert_true(
				ui.selected_tool_type == last_type
				and ui.tool_name_label.text == last_name
				and ui.tool_tier_label.text == last_tier
				and ui.upgrade_effects_label.text == last_effect
				and ui.upgrade_button.text == last_button,
				"焦点移到升级或关闭时保留上次选中的工具资料"
			)

			ui._grab(second)
			var tier_before := int(ui.tool_upgrade_system.get_tool_data(second_type).current_tier)
			assert_true(ui._is_tool_button(ui._focus_owner()), "确定键测试前焦点在工具行")
			if ui._is_tool_button(ui._focus_owner()):
				var accept := InputEventAction.new()
				accept.action = "ui_accept"
				accept.pressed = true
				ui._input(accept)
				var tier_after := int(ui.tool_upgrade_system.get_tool_data(second_type).current_tier)
				assert_true(
					ui.selected_tool_type == second_type
					and ui.tool_name_label.text == second_name
					and tier_before == tier_after
					and ui.visible,
					"工具行上再按确定不升级、不关闭、资料不变"
				)
		if ui.has_method("close"):
			ui.close()
		ui.queue_free()
	GameManager.current_state = saved_state
	GameManager.is_game_active = saved_active
	get_tree().paused = saved_paused
	Inventory.load_state(inv_snapshot)
	MoneySystem.set_money(money_before)
	print("  Tool upgrade focus select: All tests completed")


func run_seed_sprite_tests() -> void:
	print("\n[Seed Sprite Tests]")
	var stage0 := "res://assets/sprites/crops/turnip_stage0.png"
	assert_true(ResourceLoader.exists(stage0), "turnip stage0 贴图在磁盘上")
	var turnip = GrowthSystem.get_crop_data("turnip")
	assert_true(turnip != null and turnip.stage_sprites.size() > 0, "turnip 作物数据有阶段贴图")
	assert_true(str(turnip.stage_sprites[0]) == stage0, "turnip 阶段表从 stage0 开始")
	assert_true(
		FarmState.crop_stage_sprite_path("turnip", 0, turnip.stage_sprites) == stage0,
		"stage 0 解析到 turnip_stage0.png"
	)
	assert_true(
		str(FarmState.crop_stage_sprite_path("turnip", 1, turnip.stage_sprites)).ends_with("turnip_stage1.png"),
		"stage 1 仍是 turnip_stage1.png"
	)
	var omitted: Array = [
		"res://assets/sprites/crops/turnip_stage1.png",
		"res://assets/sprites/crops/turnip_stage2.png",
		"res://assets/sprites/crops/turnip_stage3.png",
		"res://assets/sprites/crops/turnip_stage4.png",
	]
	assert_true(FarmState.crop_stage_sprite_path("turnip", 0, omitted) == stage0, "缺 stage0 的列表回退到 stage0 文件")
	assert_true(
		str(FarmState.crop_stage_sprite_path("turnip", 1, omitted)).ends_with("turnip_stage1.png"),
		"回退时 stage 1 不跳过下一张"
	)
	var kept := FarmState.crop_stage_sprite_path("missing_crop_zz", 0, ["res://assets/sprites/crops/turnip_stage1.png"])
	assert_true(kept == "res://assets/sprites/crops/turnip_stage1.png", "没有 stage0 也没有图标时保持原列表")
	var iconed := FarmState.crop_stage_sprite_path("wood", 0, [])
	assert_true(iconed.ends_with("wood.png") and ResourceLoader.exists(iconed), "没有 stage0 时用现有物品图标")

	var farm_snapshot: Dictionary = FarmState.get_save_state()
	var inv_snapshot: Dictionary = Inventory.save_state()
	var saved_season: int = TimeManager.current_season
	FarmState.reset()
	TimeManager.current_season = 0
	var open: Array[Vector2i] = []
	for y in range(FarmState.GRID_HEIGHT):
		for x in range(FarmState.GRID_WIDTH):
			var coord := Vector2i(x, y)
			if FarmState.get_debris(coord) != "":
				continue
			if int(FarmState.get_cell(coord).get("state", -1)) != FarmState.UNTILLED:
				continue
			open.append(coord)
			if open.size() >= 2:
				break
		if open.size() >= 2:
			break
	assert_true(open.size() >= 2, "有两格空地可以种和对照")
	if open.size() >= 2:
		var planted := open[0]
		var empty := open[1]
		assert_true(Inventory.add_item("turnip_seed", 1), "测试有一包防风草种子")
		assert_true(FarmState.till(planted) and FarmState.plant(planted, "turnip_seed"), "翻地后播下防风草")
		assert_true(int(Dictionary(FarmState.get_cell(planted).get("crop", {})).get("stage", -1)) == 0, "刚播下的阶段是 0")
		assert_true(FarmState.till(empty), "对照格只翻土不播种")
		var visual := FarmPlot.new()
		add_child(visual)
		visual.setup(planted)
		var shown := ""
		if visual._crop_sprite != null and visual._crop_sprite.texture != null:
			shown = str(visual._crop_sprite.texture.resource_path)
		assert_true(shown != "" and shown == stage0, "播种后格子拿到非空的 stage0 精灵")
		if visual._crop_sprite != null and visual._crop_sprite.texture != null:
			var tex_size: Vector2 = visual._crop_sprite.texture.get_size()
			var max_dim := maxf(tex_size.x, tex_size.y)
			assert_true(
				visual._crop_sprite.scale.x > 0.0 and is_equal_approx(visual._crop_sprite.scale.x, visual._crop_sprite.scale.y),
				"种子精灵等比缩放"
			)
			if max_dim > FarmPlot.SIZE:
				var base := (FarmPlot.SIZE * 0.85) / max_dim
				var cap := (FarmPlot.SIZE * FarmPlot.EARLY_SPRITE_CAP) / max_dim
				assert_true(
					visual._crop_sprite.scale.x > base and visual._crop_sprite.scale.x <= cap + 0.0001
						and is_equal_approx(visual._crop_sprite.position.y, FarmPlot.SIZE * 0.48),
					"大画布的 stage0 略放大并贴地，且不超出格子"
				)
		visual.free()
		var bare := FarmPlot.new()
		add_child(bare)
		bare.setup(empty)
		assert_true(bare._crop_sprite != null and bare._crop_sprite.texture == null, "空土没有作物精灵")
		bare.free()

	var crop_node := Crop.new()
	var crop_sprite := Sprite2D.new()
	crop_sprite.name = "Sprite2D"
	crop_node.add_child(crop_sprite)
	add_child(crop_node)
	crop_node.crop_id = "turnip"
	crop_node.crop_data = turnip
	crop_node.current_stage = 0
	crop_node.current_state = Crop.State.SEED
	crop_node._update_sprite()
	var crop_shown := ""
	if crop_node.sprite != null and crop_node.sprite.texture != null:
		crop_shown = str(crop_node.sprite.texture.resource_path)
	assert_true(crop_shown == stage0, "Crop.gd 的种子阶段也用 stage0")
	crop_node.free()

	TimeManager.current_season = saved_season
	Inventory.load_state(inv_snapshot)
	FarmState.load_save_state(farm_snapshot)
	print("  Seed sprites: All tests completed")

func run_quest_tracker_visibility_tests() -> void:
	print("\n[Quest Tracker Visibility]")
	assert_true(not QuestTracker.should_show(false, false), "没有活跃任务时任务条隐藏")
	assert_true(QuestTracker.should_show(true, false), "有任务且没有遮挡时任务条显示")
	assert_true(not QuestTracker.should_show(true, true), "被遮挡时任务条隐藏")
	assert_true(not QuestTracker.should_show(false, true), "没有任务时遮挡也不把任务条打开")
	assert_true(QuestTracker.blocks_bar(true, false, false, false), "场景树暂停遮挡任务条")
	assert_true(QuestTracker.blocks_bar(false, true, false, false), "游戏暂停遮挡任务条")
	assert_true(QuestTracker.blocks_bar(false, false, true, false), "模态打开遮挡任务条")
	assert_true(QuestTracker.blocks_bar(false, false, false, true), "中心界面打开遮挡任务条")
	assert_true(not QuestTracker.blocks_bar(false, false, false, false), "平时不遮挡任务条")

	var saved_state = GameManager.current_state
	var saved_active = GameManager.is_game_active
	var saved_paused := get_tree().paused
	var quest_snapshot: Dictionary = QuestSystem.save_state()
	GameManager.is_game_active = true
	GameManager.current_state = GameManager.GameState.PLAYING
	if get_tree().paused:
		get_tree().paused = false
	if QuestSystem.get_active_quests().is_empty() and QuestSystem.can_accept_quest("village_introduction"):
		QuestSystem.accept_quest("village_introduction")
	var has_quest := not QuestSystem.get_active_quests().is_empty()
	assert_true(has_quest, "任务条夹具有一条活跃任务")

	var tracker := load("res://src/ui/hud/QuestTracker.tscn").instantiate() as QuestTracker
	add_child(tracker)
	assert_true(tracker != null and tracker.visible == has_quest, "有活跃任务时任务条出现")

	var blocker := Control.new()
	blocker.visible = false
	blocker.add_to_group(QuestTracker.BLOCKER_GROUP)
	add_child(blocker)
	blocker.visible = true
	tracker.visible = true
	EventBus.ui_opened.emit("center_modal")
	assert_true(not tracker.visible, "中心界面打开的事件让任务条隐藏")
	blocker.visible = false
	EventBus.ui_closed.emit("center_modal")
	assert_true(tracker.visible == has_quest, "中心界面关掉后按活跃任务恢复")

	var packed := load("res://src/ui/menus/ToolUpgradeUI.tscn") as PackedScene
	assert_true(packed != null, "工具升级界面可以加载")
	if packed != null and tracker != null:
		var ui := packed.instantiate() as ToolUpgradeUI
		add_child(ui)
		ui.open()
		assert_true(ui.visible and not tracker.visible, "工具升级打开时任务条隐藏")
		ui.close()
		assert_true(not ui.visible and tracker.visible == has_quest, "工具升级关闭后任务条按活跃任务恢复")
		ui.queue_free()

	GameManager.current_state = GameManager.GameState.PLAYING
	if get_tree().paused:
		get_tree().paused = false
	GameManager.pause_game()
	assert_true(get_tree().paused and not tracker.visible, "暂停时任务条隐藏")
	GameManager.resume_game()
	assert_true(not get_tree().paused and tracker.visible == has_quest, "恢复游戏后任务条按活跃任务回来")

	blocker.queue_free()
	tracker.queue_free()
	QuestSystem.load_state(quest_snapshot)
	GameManager.current_state = saved_state
	GameManager.is_game_active = saved_active
	get_tree().paused = saved_paused
	print("  Quest tracker visibility: All tests completed")


func run_shipping_bin_interact_tests() -> void:
	print("\n[ShippingBin Interact]")
	var saved_state = GameManager.current_state
	var saved_active = GameManager.is_game_active
	var saved_paused := get_tree().paused
	var saved_bindings := InputManager.serialize_bindings()

	assert_true(
		InputManager.get_action_short_prompt(&"interact") == "Space",
		"键盘互动短提示偏好 Space，而不是更短的 E"
	)
	var only_e := InputEventKey.new()
	only_e.physical_keycode = KEY_E
	var remapped_e := InputManager.remap_action(&"interact", only_e)
	assert_true(
		remapped_e and InputManager.get_action_short_prompt(&"interact") == "E",
		"互动只绑 E 时短提示为 E"
	)
	InputManager.apply_serialized_bindings(saved_bindings)
	assert_true(
		InputManager.get_action_short_prompt(&"interact") == "Space",
		"恢复默认键位后短提示回到 Space"
	)

	var bin := (load("res://src/world/objects/ShippingBin.tscn") as PackedScene).instantiate() as ShippingBin
	add_child(bin)
	var player := Player.new()
	var prompt := bin.get_node_or_null("InteractPrompt") as InteractPrompt
	var label_text := bin.prompt_label.text if bin.prompt_label else ""
	assert_true(bin != null and player != null and prompt != null, "出货箱、玩家和气泡可以实例化")
	assert_true(
		not bin.interaction_prompt.contains("Press E") and not label_text.contains("Press E"),
		"出货文案不再写 Press E"
	)
	assert_true(
		prompt != null and prompt.key_label.text == "Space" and prompt.text_label.text == "出货",
		"出货气泡是 Space 出货"
	)

	var hits: Array[int] = [0]
	bin.bin_interacted.connect(func(_node): hits[0] += 1)
	bin.interact()
	assert_true(hits[0] == 0 and not UIManager.is_screen_open("shipping_bin"), "不在范围内 interact 不开箱")

	bin._on_body_entered(player)
	assert_true(
		player.building_in_range == bin and bin._player_in_range and bin.has_method("interact"),
		"进范围后 building_in_range 指向出货箱"
	)
	if player.building_in_range != null:
		player.building_in_range.interact()
	var screen := UIManager.get_screen("shipping_bin")
	assert_true(hits[0] == 1 and screen != null, "进范围后 interact 打开出货界面")
	if player.building_in_range != null:
		player.building_in_range.interact()
	assert_true(
		hits[0] == 2 and UIManager.get_screen("shipping_bin") == screen,
		"再 interact 不叠第二层出货界面"
	)
	UIManager.close_all()

	var other := Node.new()
	player.building_in_range = other
	bin._on_body_exited(player)
	assert_true(
		player.building_in_range == other and not bin._player_in_range,
		"离开时不清除别的建筑目标"
	)
	other.free()

	bin._on_body_entered(player)
	bin.set_interactable(false)
	assert_true(player.building_in_range == null, "关闭交互时放开 building_in_range")
	var hits_before := hits[0]
	bin.interact()
	assert_true(
		hits[0] == hits_before and not UIManager.is_screen_open("shipping_bin"),
		"不可交互时 interact 不开箱"
	)
	bin.set_interactable(true)
	assert_true(player.building_in_range == bin, "重新可交互且仍在范围内时占回 building_in_range")
	bin._on_body_exited(player)
	assert_true(player.building_in_range == null, "离开范围后清除 building_in_range")

	player.free()
	bin.queue_free()
	UIManager.close_all()
	InputManager.apply_serialized_bindings(saved_bindings)
	GameManager.current_state = saved_state
	GameManager.is_game_active = saved_active
	get_tree().paused = saved_paused
	print("  ShippingBin interact: All tests completed")


func run_debris_wrong_tool_tests() -> void:
	print("\n[Debris Wrong Tool]")
	var farm_snapshot := FarmState.get_save_state()
	var inv_snapshot := Inventory.save_state()
	var saved_stamina := StaminaManager.current_stamina
	StaminaManager.set_stamina(StaminaManager.max_stamina)
	var fixture := FarmState.get_save_state()
	var placed := {
		Vector2i(1, 1): FarmState.DEBRIS_WEED,
		Vector2i(2, 1): FarmState.DEBRIS_STONE,
		Vector2i(3, 1): FarmState.DEBRIS_TWIG,
		Vector2i(4, 1): FarmState.DEBRIS_STUMP,
	}
	for raw in fixture.get("cells", []):
		var coord := Vector2i(int(raw.get("x", -1)), int(raw.get("y", -1)))
		raw["debris"] = str(placed.get(coord, ""))
		raw["debris_hits"] = 0
		raw["debris_variant"] = 0
		raw["state"] = FarmState.UNTILLED
		raw["crop"] = {}
	assert_true(FarmState.load_save_state(fixture), "用错工具夹具可以载入")
	assert_true(FarmState.debris_wrong_tool_message(FarmState.DEBRIS_WEED) == "杂草要用镰刀清除", "杂草文案")
	assert_true(FarmState.debris_wrong_tool_message(FarmState.DEBRIS_STONE) == "石头要用镐子清除", "石头文案")
	assert_true(FarmState.debris_wrong_tool_message(FarmState.DEBRIS_TWIG) == "树枝要用斧头清除", "树枝文案")
	assert_true(FarmState.debris_wrong_tool_message(FarmState.DEBRIS_STUMP) == "树桩要用斧头清除", "树桩文案仍是要用斧头")
	var farm := Farm.new()
	var tools_by_kind := {
		FarmState.DEBRIS_WEED: [
			ToolManager.ToolType.HOE,
			ToolManager.ToolType.AXE,
			ToolManager.ToolType.PICKAXE,
			ToolManager.ToolType.WATERING_CAN,
		],
		FarmState.DEBRIS_STONE: [
			ToolManager.ToolType.HOE,
			ToolManager.ToolType.AXE,
			ToolManager.ToolType.SICKLE,
			ToolManager.ToolType.WATERING_CAN,
		],
		FarmState.DEBRIS_TWIG: [
			ToolManager.ToolType.HOE,
			ToolManager.ToolType.PICKAXE,
			ToolManager.ToolType.SICKLE,
			ToolManager.ToolType.WATERING_CAN,
		],
		FarmState.DEBRIS_STUMP: [
			ToolManager.ToolType.HOE,
			ToolManager.ToolType.PICKAXE,
			ToolManager.ToolType.SICKLE,
			ToolManager.ToolType.WATERING_CAN,
		],
	}
	var coords := {
		FarmState.DEBRIS_WEED: Vector2i(1, 1),
		FarmState.DEBRIS_STONE: Vector2i(2, 1),
		FarmState.DEBRIS_TWIG: Vector2i(3, 1),
		FarmState.DEBRIS_STUMP: Vector2i(4, 1),
	}
	for kind in [FarmState.DEBRIS_WEED, FarmState.DEBRIS_STONE, FarmState.DEBRIS_TWIG, FarmState.DEBRIS_STUMP]:
		var expect := FarmState.debris_wrong_tool_message(kind)
		var plot: Vector2i = coords[kind]
		for tool in tools_by_kind[kind]:
			var before_stam := StaminaManager.current_stamina
			var before_water := FarmState.get_watering_can_uses_left()
			var before_state := int(FarmState.get_cell(plot).get("state", -1))
			var result := farm.perform_farm_action(plot, tool)
			assert_true(
				bool(result.get("success", true)) == false
					and str(result.get("message", "")) == expect
					and FarmState.get_debris(plot) == kind
					and int(FarmState.get_cell(plot).get("state", -2)) == before_state
					and is_equal_approx(StaminaManager.current_stamina, before_stam)
					and FarmState.get_watering_can_uses_left() == before_water,
				"%s对%s：%s，success=false，不翻地不扣体力" % [
					_wrong_tool_label(tool),
					FarmState.debris_display_name(kind),
					expect,
				]
			)
	var fiber_before := Inventory.get_item_count("fiber")
	var clear_stam := StaminaManager.current_stamina
	var cleared := farm.perform_farm_action(Vector2i(1, 1), ToolManager.ToolType.SICKLE)
	assert_true(
		bool(cleared.get("success", false))
			and str(cleared.get("message", "")) == "清除了杂草，获得纤维"
			and FarmState.get_debris(Vector2i(1, 1)).is_empty()
			and Inventory.get_item_count("fiber") == fiber_before + 1
			and is_equal_approx(StaminaManager.current_stamina, clear_stam - 2.0)
			and int(FarmState.get_cell(Vector2i(1, 1)).get("state", -1)) == FarmState.UNTILLED,
		"镰刀清草仍然成功、掉纤维、扣 2 体力，不翻地"
	)
	farm.free()
	var toast_root := UIManager.get_node_or_null("UIOverlay/ToastRoot")
	if toast_root != null:
		for child in toast_root.get_children():
			child.free()
	FarmState.load_save_state(farm_snapshot)
	Inventory.load_state(inv_snapshot)
	StaminaManager.set_stamina(saved_stamina)
	print("  Debris wrong tool: All tests completed")


func _unit_clear_toasts() -> void:
	var toast_root := UIManager.get_node_or_null("UIOverlay/ToastRoot")
	if toast_root == null:
		return
	for child in toast_root.get_children():
		child.free()


func _unit_toast_count() -> int:
	var toast_root := UIManager.get_node_or_null("UIOverlay/ToastRoot")
	if toast_root == null:
		return 0
	var n := 0
	for child in toast_root.get_children():
		if not child.is_queued_for_deletion():
			n += 1
	return n


func _unit_toast_has(fragment: String) -> bool:
	var toast_root := UIManager.get_node_or_null("UIOverlay/ToastRoot")
	if toast_root == null:
		return false
	for child in toast_root.get_children():
		if child.is_queued_for_deletion():
			continue
		if str(child.get_meta("toast_text", "")).find(fragment) >= 0:
			return true
	return false


## 斧头连砍树桩 3 下：第 3 下是砍倒和木材。紧接着再挥（连按在挥砍锁之后打到空格）
## 不能再弹「这里没有树枝或树桩」。别的空地仍要这句提示。
func run_stump_clear_toast_tests() -> void:
	print("\n[Stump Clear Toast]")
	var farm_snapshot := FarmState.get_save_state()
	var inv_snapshot := Inventory.save_state()
	var saved_stamina := StaminaManager.current_stamina
	StaminaManager.set_stamina(StaminaManager.max_stamina)
	var stump := Vector2i(4, 1)
	var other := Vector2i(6, 1)
	var fixture := FarmState.get_save_state()
	for raw in fixture.get("cells", []):
		var coord := Vector2i(int(raw.get("x", -1)), int(raw.get("y", -1)))
		raw["debris"] = FarmState.DEBRIS_STUMP if coord == stump else ""
		raw["debris_hits"] = 0
		raw["debris_variant"] = 0
		raw["state"] = FarmState.UNTILLED
		raw["crop"] = {}
	assert_true(FarmState.load_save_state(fixture), "树桩提示夹具可以载入")
	var farm := Farm.new()
	_unit_clear_toasts()
	var wood_before := Inventory.get_item_count("wood")
	var empty_before := farm.perform_farm_action(other, ToolManager.ToolType.AXE)
	assert_true(
		str(empty_before.get("message", "")) == "这里没有树枝或树桩"
			and not bool(empty_before.get("success", true))
			and _unit_toast_has("这里没有树枝或树桩"),
		"还没砍倒任何东西时，空地斧头仍提示这里没有树枝或树桩"
	)
	_unit_clear_toasts()
	var stamina := StaminaManager.current_stamina
	var hit1 := farm.perform_farm_action(stump, ToolManager.ToolType.AXE)
	var hit2 := farm.perform_farm_action(stump, ToolManager.ToolType.AXE)
	var hit3 := farm.perform_farm_action(stump, ToolManager.ToolType.AXE)
	var third := str(hit3.get("message", ""))
	assert_true(str(hit1.get("message", "")) == "树桩还没砍倒（1/3）", "第 1 下是树桩还没砍倒（1/3）")
	assert_true(str(hit2.get("message", "")) == "树桩还没砍倒（2/3）", "第 2 下是树桩还没砍倒（2/3）")
	assert_true(
		third.find("砍倒") >= 0 and third.find("木材") >= 0 and third.find("这里没有树枝或树桩") < 0,
		"第 3 下返回砍倒了树桩、获得木材，不是这里没有树枝或树桩"
	)
	assert_true(
		bool(hit3.get("success", false))
			and FarmState.get_debris(stump).is_empty()
			and Inventory.get_item_count("wood") == wood_before + 1
			and is_equal_approx(StaminaManager.current_stamina, stamina - 6.0)
			and _unit_toast_has("砍倒了树桩，获得木材")
			and not _unit_toast_has("这里没有树枝或树桩"),
		"第 3 下清掉树桩、掉 1 个木材、扣 6 体力，提示只有砍倒"
	)
	var follow := farm.perform_farm_action(stump, ToolManager.ToolType.AXE)
	var follow_again := farm.perform_farm_action(stump, ToolManager.ToolType.AXE)
	assert_true(
		str(follow.get("message", "")) != "这里没有树枝或树桩"
			and str(follow_again.get("message", "")) != "这里没有树枝或树桩"
			and not bool(follow.get("success", true))
			and not bool(follow_again.get("success", true))
			and Inventory.get_item_count("wood") == wood_before + 1
			and is_equal_approx(StaminaManager.current_stamina, stamina - 6.0)
			and _unit_toast_has("砍倒了树桩，获得木材")
			and not _unit_toast_has("这里没有树枝或树桩"),
		"清除后紧接着再挥两下不弹这里没有树枝或树桩，也不再扣体力、不再掉木头"
	)
	var elsewhere := farm.perform_farm_action(other, ToolManager.ToolType.AXE)
	assert_true(
		str(elsewhere.get("message", "")) == "这里没有树枝或树桩"
			and not bool(elsewhere.get("success", true))
			and _unit_toast_has("这里没有树枝或树桩")
			and _unit_toast_has("砍倒了树桩，获得木材")
			and is_equal_approx(StaminaManager.current_stamina, stamina - 6.0),
		"别的空地真空挥仍提示这里没有树枝或树桩，砍倒提示还在"
	)
	farm.free()
	_unit_clear_toasts()
	FarmState.load_save_state(farm_snapshot)
	Inventory.load_state(inv_snapshot)
	StaminaManager.set_stamina(saved_stamina)
	print("  Stump clear toast: All tests completed")


func _wrong_tool_label(tool: int) -> String:
	match tool:
		ToolManager.ToolType.HOE:
			return "锄头"
		ToolManager.ToolType.WATERING_CAN:
			return "水壶"
		ToolManager.ToolType.AXE:
			return "斧头"
		ToolManager.ToolType.PICKAXE:
			return "镐子"
		ToolManager.ToolType.SICKLE:
			return "镰刀"
		_:
			return str(tool)


func run_tool_number_hotkey_tests() -> void:
	print("\n[Tool Number Hotkeys]")
	var inv_snapshot: Dictionary = Inventory.save_state()
	var farm_snapshot: Dictionary = FarmState.get_save_state()
	var saved_stamina := StaminaManager.current_stamina
	var order: Array = ToolManager.TOOL_HOTKEY_ORDER
	assert_true(order.size() == 6, "工具直选有 6 个")
	assert_true(order[0] == ToolManager.ToolType.HOE, "1 是锄头")
	assert_true(order[1] == ToolManager.ToolType.WATERING_CAN, "2 是水壶")
	assert_true(order[2] == ToolManager.ToolType.AXE, "3 是斧头")
	assert_true(order[3] == ToolManager.ToolType.PICKAXE, "4 是镐子")
	assert_true(order[4] == ToolManager.ToolType.SICKLE, "5 是镰刀")
	assert_true(order[5] == ToolManager.ToolType.FISHING_ROD, "6 是鱼竿")
	assert_true(ToolDisplay.HINT_TOOL == "1–6 直选 · Q/R 切换", "工具提示写明 1–6 与 Q/R")
	assert_true(ToolDisplay.HINT_HAND == "1–6 直选 · Q/R 拿回", "收起时提示仍是 1–6 与 Q/R")

	var tm := ToolManager.new()
	add_child(tm)
	tm.equip_tool(ToolManager.ToolType.HOE)
	tm.equip_tool_by_hotkey(1)
	assert_true(tm.get_current_tool_type() == ToolManager.ToolType.WATERING_CAN, "下标 1 一键装备水壶")
	tm.equip_tool_by_hotkey(1)
	assert_true(tm.get_current_tool_type() == ToolManager.ToolType.WATERING_CAN, "已是水壶时下标 1 保持")
	tm.equip_tool_by_hotkey(-1)
	tm.equip_tool_by_hotkey(6)
	assert_true(tm.get_current_tool_type() == ToolManager.ToolType.WATERING_CAN, "越界下标不换工具")
	tm.next_tool()
	assert_true(tm.get_current_tool_type() == ToolManager.ToolType.AXE, "Q/R 的下一个仍是斧头")
	tm.previous_tool()
	assert_true(tm.get_current_tool_type() == ToolManager.ToolType.WATERING_CAN, "Q/R 的上一个仍回到水壶")
	tm.put_away_tool()
	assert_true(tm.is_using_hotbar_item(), "put_away 仍收起工具")
	tm.equip_tool_by_hotkey(1)
	assert_true(tm.get_current_tool_type() == ToolManager.ToolType.WATERING_CAN, "收起后数字键下标仍能直选水壶")

	var player := Player.new()
	player.tool_manager = tm
	tm.equip_tool(ToolManager.ToolType.HOE)
	assert_true(InputMap.has_action("tool_2"), "tool_2 动作已注册")
	var bound_2 := false
	if InputMap.has_action("tool_2"):
		for event in InputMap.action_get_events("tool_2"):
			if event is InputEventKey:
				var key_event := event as InputEventKey
				if key_event.physical_keycode == KEY_2 or key_event.keycode == KEY_2:
					bound_2 = true
	assert_true(bound_2, "数字键 2 绑定到水壶")
	if InputMap.has_action("tool_2"):
		Input.action_press("tool_2")
		player._handle_tool_input()
		Input.action_release("tool_2")
	assert_true(tm.get_current_tool_type() == ToolManager.ToolType.WATERING_CAN, "模拟按下 2 切到水壶")

	var index_before := Inventory.get_selected_hotbar_index()
	var bar := HotkeyBar.new()
	add_child(bar)
	var key := InputEventKey.new()
	key.keycode = KEY_1
	key.physical_keycode = KEY_1
	key.pressed = true
	bar._input(key)
	assert_true(Inventory.get_selected_hotbar_index() == index_before, "快捷栏不再吃数字键 1")
	assert_true(bar.get_node("SelectHint").text == "点击或 Tab 选物品", "快捷栏提示改用点击或 Tab")
	var tab_backups: Array[Dictionary] = []
	var selected_before_tab: int = Inventory.get_selected_hotbar_index()
	for tab_index in range(HotkeyBar.HOTBAR_SIZE):
		var tab_data: Variant = Inventory.get_slot(tab_index)
		var tab_item_id: String = ""
		var tab_quantity: int = 0
		if tab_data:
			tab_item_id = str(tab_data.item_id)
			tab_quantity = int(tab_data.quantity)
		tab_backups.append({"item_id": tab_item_id, "quantity": tab_quantity})
	for tab_index in range(HotkeyBar.HOTBAR_SIZE):
		Inventory.set_slot(tab_index, "", 0)
	Inventory.set_slot(0, "turnip_seed", 1)
	Inventory.set_slot(2, "turnip", 1)
	Inventory.set_selected_hotbar_index(0)
	var tab: InputEventAction = InputEventAction.new()
	tab.action = "hotbar_next"
	tab.pressed = true
	bar._input(tab)
	assert_true(
		Inventory.get_selected_hotbar_index() == 2,
		"Tab 仍切换快捷栏"
	)
	for tab_index in range(HotkeyBar.HOTBAR_SIZE):
		var tab_entry: Dictionary = tab_backups[tab_index]
		Inventory.set_slot(tab_index, str(tab_entry["item_id"]), int(tab_entry["quantity"]))
	Inventory.set_selected_hotbar_index(selected_before_tab)
	bar.queue_free()
	tm.queue_free()
	player.free()

	StaminaManager.set_stamina(StaminaManager.max_stamina)
	FarmState.reset()
	FarmState.till(Vector2i(1, 1))
	var farm := Farm.new()
	var again: Dictionary = farm.perform_farm_action(Vector2i(1, 1), ToolManager.ToolType.HOE)
	assert_true(
		str(again.get("message", "")) == "这里已经翻过了（点快捷栏或按 Tab 选种子）",
		"翻过的地提示改用快捷栏或 Tab 选种子"
	)
	farm.free()
	var toast_root := UIManager.get_node_or_null("UIOverlay/ToastRoot")
	if toast_root != null:
		for child in toast_root.get_children():
			child.free()
	FarmState.load_save_state(farm_snapshot)
	Inventory.load_state(inv_snapshot)
	StaminaManager.set_stamina(saved_stamina)
	print("  Tool number hotkeys: All tests completed")

func run_house_camera_follow_tests() -> void:
	print("\n[House Camera Follow]")
	assert_true(Player.SPRITE_BASE_SCALE == Vector2(0.5, 0.5), "Player SPRITE_BASE_SCALE is half size")
	assert_true(NPC.SPRITE_BASE_SCALE == Vector2(0.5, 0.5), "NPC SPRITE_BASE_SCALE is half size")
	assert_true(Farm.farm_core_camera_limits() == Rect2i(0, -256, 1792, 1536 + GameConstants.HUD_BOTTOM_CAMERA_MARGIN), "Farm core camera limits reach 4 rows north of the wall and lower the bottom by the HUD margin")
	assert_true(Farm.CAMERA_BASE_OFFSET == Vector2(0, -33), "Farm camera base offset is (0, -33)")
	var screen := Vector2(1280, 720)
	var limits := Rect2(0, 0, 3200, 2240)
	var door := Vector2(841, 286)
	var visual := Vector2(850, 158)
	var display := Vector2(252, 256)
	var region := Farm.house_camera_follow_region(door, visual, display)
	assert_true(region.has_point(Vector2(260, 240)), "Follow region includes the northwest corner by the house")
	assert_true(region.has_point(door + Vector2(0, 72)), "Follow region includes the door apron")
	assert_true(not region.has_point(Vector2(2500, 1800)), "Follow region does not cover the far map edge")

	var corner := Vector2(260, 240)
	var corner_offset := Farm.house_camera_follow_offset(corner, region, limits, screen)
	var corner_raw := corner - screen * 0.5
	var corner_desired := Vector2(
		clampf(corner_raw.x, limits.position.x, limits.end.x - screen.x),
		clampf(corner_raw.y, limits.position.y, limits.end.y - screen.y)
	)
	var corner_top := corner_desired + corner_offset
	assert_true(
		corner_top.x >= 0.0 and corner_top.y >= 0.0 and corner_top.x + screen.x <= limits.end.x and corner_top.y + screen.y <= limits.end.y,
		"Northwest view stays inside the map limits"
	)
	var door_offset := Farm.house_camera_follow_offset(door, region, limits, screen)
	assert_true(door_offset == Vector2.ZERO, "Door follow offset stays zero with the camhouse limits")
	assert_true(Farm.CAMERA_BASE_OFFSET + door_offset == Farm.CAMERA_BASE_OFFSET, "Door camera offset equals CAMERA_BASE_OFFSET")
	var door_raw := door - screen * 0.5
	var door_desired := Vector2(
		clampf(door_raw.x, limits.position.x, limits.end.x - screen.x),
		clampf(door_raw.y, limits.position.y, limits.end.y - screen.y)
	)
	var door_top := door_desired + door_offset
	assert_true(
		door_top.x >= 0.0 and door_top.y >= 0.0 and door_top.x + screen.x <= limits.end.x and door_top.y + screen.y <= limits.end.y,
		"Door view stays inside the map limits"
	)
	var west := Vector2(40, 1100)
	var west_offset := Farm.house_camera_follow_offset(west, region, limits, screen)
	var west_raw := west - screen * 0.5
	var west_desired := Vector2(
		clampf(west_raw.x, limits.position.x, limits.end.x - screen.x),
		clampf(west_raw.y, limits.position.y, limits.end.y - screen.y)
	)
	var west_top := west_desired + west_offset
	assert_true(
		west_top.x >= 0.0 and west_top.y >= 0.0 and west_top.x + screen.x <= limits.end.x and west_top.y + screen.y <= limits.end.y,
		"West edge view stays inside the map limits"
	)
	var north := Vector2(1600, 60)
	var north_offset := Farm.house_camera_follow_offset(north, region, limits, screen)
	var north_raw := north - screen * 0.5
	var north_desired := Vector2(
		clampf(north_raw.x, limits.position.x, limits.end.x - screen.x),
		clampf(north_raw.y, limits.position.y, limits.end.y - screen.y)
	)
	var north_top := north_desired + north_offset
	assert_true(
		north_top.x >= 0.0 and north_top.y >= 0.0 and north_top.x + screen.x <= limits.end.x and north_top.y + screen.y <= limits.end.y,
		"North edge view stays inside the map limits"
	)
	var clear := Vector2(900, 450)
	assert_true(
		region.has_point(clear) and Farm.house_camera_follow_offset(clear, region, limits, screen) == Vector2.ZERO,
		"Inside the house area but clear of the edge, limits already centre the player"
	)
	assert_true(
		Farm.house_camera_follow_offset(Vector2(1600, 1100), region, limits, screen) == Vector2.ZERO,
		"Mid-map keeps a zero offset so the map limits still apply"
	)
	assert_true(
		Farm.house_camera_follow_offset(Vector2(3100, 1800), region, limits, screen) == Vector2.ZERO,
		"The far edge keeps a zero offset"
	)
	var wide_screen := Vector2(1706.67, 960)
	var core_limits := Rect2(0, 0, 1792, 1280)
	var mid_offset := Farm.camera_offset_for(Vector2(900, 700), region, core_limits, wide_screen, Farm.CAMERA_BASE_OFFSET)
	assert_true(mid_offset == Vector2(0, -33), "Mid-map camera offset is exactly the base (0, -33)")
	var top_pos := Vector2(520, 220)
	var top_offset := Farm.camera_offset_for(top_pos, region, core_limits, wide_screen, Farm.CAMERA_BASE_OFFSET)
	assert_true(top_offset == Vector2(0, 0), "Top edge camera offset shrinks to (0, 0)")
	var top_left_y := clampf(top_pos.y - wide_screen.y * 0.5, core_limits.position.y, core_limits.end.y - wide_screen.y)
	var view_top := top_left_y + top_offset.y
	assert_true(view_top >= 0.0, "Top edge view_top stays inside the core limits")
	var boundary_offset := Farm.camera_offset_for(Vector2(900, 513), region, core_limits, wide_screen, Farm.CAMERA_BASE_OFFSET)
	assert_true(boundary_offset == Vector2(0, -33), "Offset is the full base exactly at the top boundary (480 + 33)")
	assert_true(Farm.actor_draws_in_front_of_house(360.0, 278.0), "South of the foundation the player draws in front")
	assert_true(not Farm.actor_draws_in_front_of_house(200.0, 278.0), "North of the foundation the wall draws in front")
	var farm_limits := Rect2(Farm.farm_core_camera_limits())
	var small_screen := Vector2(1024, 576) / 0.75
	for hp: Vector2 in [Vector2(1500, 16), Vector2(1400, 60)]:
		var hl_offset := Farm.camera_offset_for(hp, region, farm_limits, small_screen, Farm.CAMERA_BASE_OFFSET)
		var hl_top := clampf(hp.y - small_screen.y * 0.5, farm_limits.position.y, farm_limits.end.y - small_screen.y) + hl_offset.y
		# head is 66px above the feet; HUD covers about the top 100 screen px (=133 world px at zoom 0.75)
		assert_true(hp.y - 66.0 - hl_top >= 133.0, "Highland player at %s stays below the top HUD band" % hp)
	print("  House camera follow: All tests completed")


func run_bottom_hud_camera_tests() -> void:
	print("\n[Bottom HUD Camera]")
	var viewport := Vector2(1280, 720)
	var zoom := 0.75
	var screen := viewport / zoom
	var hud_top := viewport.y - 124.0
	var base := Farm.CAMERA_BASE_OFFSET
	assert_true(
		is_equal_approx(screen.x, 1280.0 / 0.75) and is_equal_approx(screen.y, 960.0),
		"Game viewport 1280x720 at zoom 0.75 is a 1706.67x960 world view"
	)
	assert_true(GameConstants.HUD_BOTTOM_CAMERA_MARGIN == 176, "HUD bottom camera margin is 176 world px")
	var farm_limits := Rect2(Farm.farm_core_camera_limits())
	assert_true(
		is_equal_approx(farm_limits.end.y, 1280.0 + float(GameConstants.HUD_BOTTOM_CAMERA_MARGIN)),
		"Farm limit_bottom is 1280 plus the HUD margin"
	)
	_assert_bottom_row_above_hud("Farm", Vector2(896, 1184), farm_limits, screen, zoom, hud_top, base)
	var beach_map := (load("res://src/world/maps/content/BeachMap.tscn") as PackedScene).instantiate() as EditableMap2D
	var beach_camera := Camera2D.new()
	beach_map.apply_camera_limits(beach_camera)
	beach_camera.limit_bottom += GameConstants.HUD_BOTTOM_CAMERA_MARGIN
	assert_true(beach_camera.limit_bottom == 376, "Beach limit_bottom is 376")
	var beach_limits := Farm.camera_limit_rect(beach_camera)
	_assert_bottom_row_above_hud("Beach", Vector2(300, 168), beach_limits, screen, zoom, hud_top, base)
	beach_camera.free()
	beach_map.free()
	print("  Bottom HUD camera: All tests completed")


func run_village_south_camera_tests() -> void:
	print("\n[Village South Camera]")
	var window_size: Vector2i = Vector2i(1280, 720)
	var zoom: float = 0.75
	var sub_viewport: SubViewport = SubViewport.new()
	sub_viewport.size = window_size
	add_child(sub_viewport)
	var saved_player: Node2D = GameManager.player if is_instance_valid(GameManager.player) else null
	var player: Player = (load("res://src/entities/player/Player.tscn") as PackedScene).instantiate() as Player
	sub_viewport.add_child(player)
	var camera: Camera2D = player.get_node("Camera2D") as Camera2D
	var village_map: EditableMap2D = (load("res://src/world/maps/content/VillageMap.tscn") as PackedScene).instantiate() as EditableMap2D
	village_map.apply_camera_limits(camera)
	camera.limit_bottom = Village.camera_limit_bottom_with_hud(camera.limit_bottom)
	assert_true(camera.limit_bottom == 1144, "Village limit_bottom is 1144")
	assert_true(Village.camera_limit_bottom_with_hud(968) == 1144, "Village camera_limit_bottom_with_hud(968) is 1144")
	assert_true(is_equal_approx(camera.zoom.x, zoom) and is_equal_approx(camera.zoom.y, zoom), "Village test uses the player Camera2D zoom 0.75")
	assert_true(camera.offset.is_equal_approx(Vector2(0, -33)), "Player Camera2D offset starts at (0, -33)")
	var feet_points: Array[Vector2] = [Vector2(180, 960), Vector2(180, 940)]
	for feet_index in feet_points.size():
		var feet: Vector2 = feet_points[feet_index]
		player.global_position = feet
		Village.apply_edge_camera_offset(player, camera)
		camera.make_current()
		camera.force_update_scroll()
		var center: Vector2 = camera.get_screen_center_position()
		var screen_bottom_y: float = center.y + (360.0 / zoom)
		var gap_px: float = (screen_bottom_y - feet.y) * zoom
		print("  VILLAGE_SOUTH_GAP feet=%s px=%.2f center=%s offset=%s" % [feet, gap_px, center, camera.offset])
		assert_true(gap_px > 124.0, "Village feet %s are %.1f px above the screen bottom, past the 124 px HUD" % [feet, gap_px])
	var north_feet: Vector2 = Vector2(180, -104)
	player.global_position = north_feet
	var base_offset: Vector2 = Vector2(0, -33)
	camera.offset = base_offset
	camera.make_current()
	camera.force_update_scroll()
	var sprite: Sprite2D = player.get_node("Sprite2D") as Sprite2D
	var sprite_rect: Rect2 = sprite.get_rect()
	var head_y: float = sprite.to_global(sprite_rect.position).y
	var baseline_center: Vector2 = camera.get_screen_center_position()
	var baseline_top_y: float = baseline_center.y - (360.0 / zoom)
	var baseline_head_px: float = (head_y - baseline_top_y) * zoom
	Village.apply_edge_camera_offset(player, camera)
	camera.force_update_scroll()
	var north_center: Vector2 = camera.get_screen_center_position()
	var north_top_y: float = north_center.y - (360.0 / zoom)
	var north_head_px: float = (head_y - north_top_y) * zoom
	print("  VILLAGE_NORTH_HEAD feet=%s px=%.2f baseline=%.2f offset=%s" % [north_feet, north_head_px, baseline_head_px, camera.offset])
	assert_true(camera.offset.is_equal_approx(base_offset), "Village north wall keeps Camera2D offset (0, -33), got %s" % camera.offset)
	assert_true(north_head_px + 0.01 >= baseline_head_px, "Village north head gap %.2f px is not smaller than the Player.tscn offset gap %.2f px" % [north_head_px, baseline_head_px])
	var side_points: Array[Vector2] = [Vector2(-108, 400), Vector2(1212, 400)]
	for side_index in side_points.size():
		var side_feet: Vector2 = side_points[side_index]
		player.global_position = side_feet
		Village.apply_edge_camera_offset(player, camera)
		camera.force_update_scroll()
		print("  VILLAGE_SIDE_OFFSET feet=%s offset=%s" % [side_feet, camera.offset])
		assert_true(is_equal_approx(camera.offset.x, 0.0) and is_equal_approx(camera.offset.y, -33.0), "Village side %s keeps offset (0, -33), got %s" % [side_feet, camera.offset])
	sub_viewport.free()
	village_map.free()
	GameManager.player = saved_player if is_instance_valid(saved_player) else null
	print("  Village south camera: All tests completed")

func run_house_no_swing_tests() -> void:
	print("\n[House No Swing]")
	var saved_player: Node2D = GameManager.player if is_instance_valid(GameManager.player) else null
	var saved_stamina: float = StaminaManager.current_stamina
	var outside: Node = Node.new()
	add_child(outside)
	var outdoor_player: Player = (load("res://src/entities/player/Player.tscn") as PackedScene).instantiate() as Player
	add_child(outdoor_player)
	var house: PlayerHouse = (load("res://src/world/maps/PlayerHouse.tscn") as PackedScene).instantiate() as PlayerHouse
	add_child(house)
	var house_player: Player = house.get_node("Player") as Player
	assert_true(not outdoor_player._is_inside_player_house(outside), "室外节点不在农舍")
	assert_true(not outdoor_player._is_inside_player_house(outdoor_player), "室外玩家不在农舍")
	assert_true(house_player._is_inside_player_house(house_player), "农舍里的玩家算室内")
	var original_tool: ToolManager = house_player.tool_manager
	var tool: ToolManager = ToolManager.new()
	tool.current_tool_type = ToolManager.ToolType.HOE
	house_player.tool_manager = tool
	StaminaManager.set_stamina(40.0)
	var before_stamina: float = StaminaManager.current_stamina
	var lock_before: int = house_player._tool_lock_until_msec
	house_player._use_tool_on_target()
	assert_true(is_equal_approx(StaminaManager.current_stamina, before_stamina), "农舍里使用工具不扣体力")
	assert_true(house_player._tool_lock_until_msec == lock_before and not house_player.is_tool_locked(), "农舍里使用工具不进入挥动")
	var bed: Rect2 = house._bed_rect()
	var zone_node: CollisionShape2D = house.interaction_zones.get_node("BedZone/CollisionShape2D") as CollisionShape2D
	var zone_shape: RectangleShape2D = zone_node.shape as RectangleShape2D
	var zone: Rect2 = Rect2(zone_node.global_position - zone_shape.size * 0.5, zone_shape.size)
	var mid_y: float = bed.get_center().y
	var left30: Vector2 = Vector2(bed.position.x - 30.0, mid_y)
	var right30: Vector2 = Vector2(bed.end.x + 30.0, mid_y)
	var foot30: Vector2 = Vector2(bed.get_center().x, bed.end.y + 30.0)
	var head20: Vector2 = Vector2(bed.get_center().x, bed.position.y - 20.0)
	var side_pad: float = bed.position.x - zone.position.x
	var right_pad: float = zone.end.x - bed.end.x
	var foot_pad: float = zone.end.y - bed.end.y
	assert_true(bed.size != Vector2.ZERO, "能取到床碰撞矩形")
	assert_true(is_equal_approx(side_pad, 40.0) and is_equal_approx(right_pad, 40.0) and is_equal_approx(foot_pad, 40.0), "睡觉区左右和床尾保持 40")
	assert_true(zone.has_point(left30) and zone.has_point(right30) and zone.has_point(foot30), "离床边约 30 的左、右、床尾仍在睡觉区内")
	assert_true(not zone.has_point(head20), "床头上方不在睡觉区")
	var facing: _FacingStub = _FacingStub.new()
	house.add_child(facing)
	house._in_bed_zone = true
	facing.global_position = left30
	facing.dir = Vector2.RIGHT
	var left_prompt: bool = house._bed_prompt_available(facing)
	facing.global_position = right30
	facing.dir = Vector2.LEFT
	var right_prompt: bool = house._bed_prompt_available(facing)
	facing.global_position = foot30
	facing.dir = Vector2.UP
	var foot_prompt: bool = house._bed_prompt_available(facing)
	assert_true(left_prompt and right_prompt and foot_prompt, "床左、右、床尾约 30 且面朝床时睡觉气泡可用")
	facing.global_position = left30
	facing.dir = Vector2.LEFT
	var away_prompt: bool = house._bed_prompt_available(facing)
	assert_true(not away_prompt, "床边背对床时睡觉气泡不可用")
	house._in_bed_zone = false
	var door: Vector2 = house.exit_area.global_position
	facing.global_position = door
	facing.dir = Vector2.UP
	var far_prompt: bool = house._bed_prompt_available(facing)
	assert_true(not zone.has_point(door) and not far_prompt, "门口离床很远，睡觉气泡不可用")
	house_player.tool_manager = original_tool
	tool.free()
	outside.free()
	outdoor_player.queue_free()
	house.queue_free()
	GameManager.player = saved_player if is_instance_valid(saved_player) else null
	StaminaManager.set_stamina(saved_stamina)
	print("  House no swing: All tests completed")


func run_house_left_column_tests() -> void:
	print("\n[House Left Column]")
	var packed: PackedScene = load("res://src/world/maps/content/PlayerHouseMap.tscn") as PackedScene
	var map: Node2D = packed.instantiate() as Node2D
	add_child(map)
	var collision: Node = map.get_node_or_null("Collision")
	assert_true(collision != null, "农舍地图有 Collision")
	var rects: Array[Rect2] = []
	var bed_bottom: float = -1.0
	var wall_top: float = -1.0
	if collision != null:
		for child in collision.get_children():
			var body: StaticBody2D = child as StaticBody2D
			if body == null:
				continue
			var shape_node: CollisionShape2D = body.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if shape_node == null:
				continue
			var rect_shape: RectangleShape2D = shape_node.shape as RectangleShape2D
			if rect_shape == null:
				continue
			var center: Vector2 = body.position + shape_node.position
			var rect: Rect2 = Rect2(center - rect_shape.size * 0.5, rect_shape.size)
			rects.append(rect)
			if body.name == "Bed":
				bed_bottom = rect.end.y
			elif body.name == "HouseBottomWallLeft":
				wall_top = rect.position.y
	var samples: Array[Vector2] = [Vector2(130, 314), Vector2(155, 314), Vector2(180, 314), Vector2(155, 280), Vector2(155, 350)]
	for sample_index in samples.size():
		var point: Vector2 = samples[sample_index]
		var inside: bool = false
		for rect_index in rects.size():
			var rect: Rect2 = rects[rect_index]
			if rect.has_point(point):
				inside = true
				break
		assert_true(not inside, "左列 %s 不落在碰撞矩形里" % point)
	assert_true(bed_bottom >= 0.0 and wall_top > bed_bottom, "能取到床下沿和下墙上沿")
	var lane_hit: bool = false
	var lane_x: float = 155.0
	for rect_index in rects.size():
		var lane_rect: Rect2 = rects[rect_index]
		var overlaps_x: bool = lane_rect.position.x < lane_x and lane_rect.end.x > lane_x
		if not overlaps_x:
			continue
		var y0: float = maxf(lane_rect.position.y, bed_bottom)
		var y1: float = minf(lane_rect.end.y, wall_top)
		if y1 > y0:
			lane_hit = true
			break
	assert_true(not lane_hit, "x=155 从床下沿到下墙上沿没有碰撞矩形")
	map.free()
	print("  House left column: All tests completed")


func run_house_bed_collision_tests() -> void:
	print("\n[House Bed Collision]")
	# PlayerHouse.gd _setup_bed_sprite / _spawn_interior_sprite:
	# BED_REGION 92x156, BED_DISPLAY_SCALE 0.5, centered sprite, foot at the bottom.
	# BedPosition is (200, 200) on FurnitureContainer; both that node and PlayerHouse sit at the origin.
	# World rect is Rect2(177, 122, 46, 78). Collision rects below are PlayerHouseMap-local.
	var region_size: Vector2 = Vector2(92, 156)
	var display_scale: float = 0.5
	var display_size: Vector2 = region_size * display_scale
	var feet_world: Vector2 = Vector2(200, 200)
	var sprite_world: Rect2 = Rect2(feet_world.x - display_size.x * 0.5, feet_world.y - display_size.y, display_size.x, display_size.y)
	var packed: PackedScene = load("res://src/world/maps/content/PlayerHouseMap.tscn") as PackedScene
	var map: Node2D = packed.instantiate() as Node2D
	var map_origin: Vector2 = map.position
	add_child(map)
	var sprite: Rect2 = Rect2(sprite_world.position - map_origin, sprite_world.size)
	var collision: Node = map.get_node_or_null("Collision")
	assert_true(collision != null, "农舍地图有 Collision")
	assert_true(sprite_world.is_equal_approx(Rect2(177, 122, 46, 78)), "床精灵世界矩形是 (177, 122, 46, 78)")
	var rects: Array[Rect2] = []
	var bed_rect: Rect2 = Rect2()
	var found_bed: bool = false
	if collision != null:
		for child in collision.get_children():
			var body: StaticBody2D = child as StaticBody2D
			if body == null:
				continue
			var shape_node: CollisionShape2D = body.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if shape_node == null:
				continue
			var rect_shape: RectangleShape2D = shape_node.shape as RectangleShape2D
			if rect_shape == null:
				continue
			var center: Vector2 = body.position + shape_node.position
			var rect: Rect2 = Rect2(center - rect_shape.size * 0.5, rect_shape.size)
			rects.append(rect)
			if body.name == "Bed":
				bed_rect = rect
				found_bed = true
	assert_true(found_bed, "能取到 Collision/Bed")
	assert_true(bed_rect.size.is_equal_approx(Vector2(46, 40)), "Collision/Bed 大小仍是 (46, 40)")
	assert_true(bed_rect.get_center().is_equal_approx(Vector2(155, 130)), "Collision/Bed 中心仍是 (155, 130)")
	var head_y: float = sprite.position.y + sprite.size.y / 6.0
	var mid_y: float = sprite.get_center().y
	var foot_y: float = sprite.position.y + sprite.size.y * 5.0 / 6.0
	var left_x: float = sprite.position.x + 8.0
	var right_x: float = sprite.end.x - 8.0
	var samples: Array[Vector2] = [
		Vector2(left_x, head_y),
		Vector2(right_x, head_y),
		Vector2(left_x, mid_y),
		Vector2(right_x, mid_y),
		Vector2(left_x, foot_y),
		Vector2(right_x, foot_y),
	]
	var sample_names: Array[String] = ["床头左", "床头右", "床中左", "床中右", "床尾左", "床尾右"]
	for sample_index in samples.size():
		var point: Vector2 = samples[sample_index]
		var covered: bool = false
		for rect_index in rects.size():
			var cover_rect: Rect2 = rects[rect_index]
			if cover_rect.has_point(point):
				covered = true
				break
		assert_true(covered, "%s %s 被床碰撞盖住" % [sample_names[sample_index], point])
	var side_y: float = bed_rect.get_center().y
	var stand_points: Array[Vector2] = [
		Vector2(bed_rect.position.x - 30.0, side_y),
		Vector2(bed_rect.end.x + 30.0, side_y),
		Vector2(bed_rect.get_center().x, bed_rect.end.y + 30.0),
	]
	var stand_names: Array[String] = ["床左 30", "床右 30", "床脚 30"]
	for stand_index in stand_points.size():
		var stand: Vector2 = stand_points[stand_index]
		var blocked: bool = false
		for rect_index in rects.size():
			var stand_rect: Rect2 = rects[rect_index]
			if stand_rect.has_point(stand):
				blocked = true
				break
		assert_true(not blocked, "%s %s 不在碰撞里" % [stand_names[stand_index], stand])
	var column_points: Array[Vector2] = [
		Vector2(130, 280),
		Vector2(155, 280),
		Vector2(180, 280),
		Vector2(130, 350),
		Vector2(155, 350),
		Vector2(180, 350),
	]
	for column_index in column_points.size():
		var column_point: Vector2 = column_points[column_index]
		var column_hit: bool = false
		for rect_index in rects.size():
			var column_rect: Rect2 = rects[rect_index]
			if column_rect.has_point(column_point):
				column_hit = true
				break
		assert_true(not column_hit, "左列 %s 没有碰撞" % column_point)
	map.free()
	print("  House bed collision: All tests completed")


## Visible top-left is the limit clamp of (player + base offset - half the world view),
## which is what camera_offset_for leaves on screen after it shrinks the offset.
func _assert_bottom_row_above_hud(label: String, feet: Vector2, limits: Rect2, screen: Vector2, zoom: float, hud_top: float, base: Vector2) -> void:
	var visible := Farm._camera_top_left_in_limits(feet + base - screen * 0.5, limits, screen)
	var via_offset := Farm._camera_top_left_in_limits(feet - screen * 0.5, limits, screen) + Farm.camera_offset_for(feet, Rect2(), limits, screen, base)
	assert_true(visible.distance_to(via_offset) < 0.01, "%s camera_offset_for matches the clamped view" % label)
	var feet_screen := (feet.y - visible.y) * zoom
	var head_screen := (feet.y - 64.0 - visible.y) * zoom
	assert_true(
		feet_screen < hud_top and head_screen < hud_top,
		"%s bottom-row feet %.1f and sprite top %.1f sit above the HUD top %.1f" % [label, feet_screen, head_screen, hud_top]
	)




## Charswap y-sort fix: the farmhouse wall outline stops the player's feet on
## the back-wall ground line, north of the foundation anchor, so the roof
## covers the lower body while the head still shows above the peak.
func run_house_back_ysort_tests() -> void:
	print("\n[House Back Y-Sort]")
	var house := (load("res://src/world/objects/HouseExterior.tscn") as PackedScene).instantiate() as HouseExterior
	add_child(house)
	var roof := house.get_node_or_null("RoofCollision") as CollisionPolygon2D
	var sprite := house.get_node_or_null("Sprite2D") as Sprite2D
	if roof == null or sprite == null or sprite.texture == null:
		print("  (private farmhouse art missing, skipped)")
		house.free()
		return
	var back_y := INF
	for point in roof.polygon:
		back_y = minf(back_y, point.y)
	var peak_y := sprite.position.y - house.get_display_size().y * 0.5
	# Player feet rest on the wall (hitbox bottom = node origin). Visible sheet
	# height is about 124px above the feet (cell 132, frame bottom +4, padding).
	var player_height := 124.0
	assert_true(not Farm.actor_draws_in_front_of_house(back_y, 0.0), "屋后被墙挡住时脚在地基北侧，屋子画在人前")
	assert_true(back_y > peak_y + 32.0, "屋后停步点在屋脊以南，屋顶能盖住下半身")
	assert_true(back_y - player_height < peak_y, "屋后停步时头还露在屋脊上方")
	assert_true(Farm.actor_draws_in_front_of_house(8.0, 0.0), "站在地基南侧（门前）人画在屋前")
	house.free()
	print("  House back y-sort: All tests completed")


func run_debris_ysort_tests() -> void:
	print("\n[Debris Y-Sort]")
	var image := Image.create(16, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	image.fill_rect(Rect2i(2, 4, 12, 16), Color(0.45, 0.28, 0.12, 1))
	var tex := ImageTexture.create_from_image(image)
	var place := FarmPlot.debris_sprite_placement(tex, 1.0, FarmPlot.SIZE * 0.5)
	assert_true(is_equal_approx(float(place.inset_px), 12.0), "透明底边不计入树桩脚底")
	assert_true(
		is_equal_approx(float(place.position_y), FarmPlot.SIZE * 0.5 - 12.0),
		"排序原点在可见脚底，不在贴图底边"
	)
	assert_true(is_equal_approx(float(place.offset_y), -4.0), "偏移让脚底落在节点原点")
	var foot := float(place.position_y)
	assert_true(FarmPlot.actor_draws_in_front_of_debris(foot + 4.0, foot), "脚在桩南侧时人画在前面")
	assert_true(not FarmPlot.actor_draws_in_front_of_debris(foot - 4.0, foot), "脚在桩北侧时桩仍画在前面")
	assert_true(
		FarmPlot.actor_draws_in_front_of_debris(2.0, 1.0) == Farm.actor_draws_in_front_of_house(2.0, 1.0)
			and FarmPlot.actor_draws_in_front_of_debris(0.0, 1.0) == Farm.actor_draws_in_front_of_house(0.0, 1.0),
		"树桩和农舍用同一条脚底 Y 规则"
	)
	var solid := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	solid.fill(Color(1, 1, 1, 1))
	var solid_tex := ImageTexture.create_from_image(solid)
	var solid_place := FarmPlot.debris_sprite_placement(solid_tex, 1.0, FarmPlot.SIZE * 0.5)
	assert_true(
		is_equal_approx(float(solid_place.inset_px), 0.0)
			and is_equal_approx(float(solid_place.position_y), FarmPlot.SIZE * 0.5),
		"没有透明边时脚底就在贴图底边"
	)
	var plot := FarmPlot.new()
	add_child(plot)
	plot.setup(Vector2i(0, 0))
	plot._apply_debris("stump", 0)
	var sprite := plot._debris_sprite
	assert_true(
		sprite != null and not sprite.z_as_relative and sprite.z_index == 0,
		"树桩精灵绝对 z 为 0，和玩家同一层"
	)
	if sprite != null and sprite.texture != null:
		var live := FarmPlot.debris_sprite_placement(sprite.texture, sprite.scale.y, FarmPlot.SIZE * 0.5)
		assert_true(is_equal_approx(sprite.position.y, float(live.position_y)), "树上的树桩节点落在脚底")
		assert_true(is_equal_approx(sprite.offset.y, float(live.offset_y)), "树上的树桩偏移对准脚底")
		var anchor_y := sprite.position.y
		assert_true(FarmPlot.actor_draws_in_front_of_debris(anchor_y + 8.0, anchor_y), "站在树桩南侧时角色画在桩前")
		assert_true(not FarmPlot.actor_draws_in_front_of_debris(anchor_y - 8.0, anchor_y), "站在树桩北侧时桩还能挡住角色")
		if str(sprite.texture.resource_path).begins_with("res://assets/private/"):
			assert_true(
				float(live.inset_px) >= 8.0 and float(live.inset_px) <= 32.0,
				"私有树桩脚底在贴图底边之上、树冠之下"
			)
	plot.free()
	tex = null
	solid_tex = null
	image = null
	solid = null
	print("  Debris Y-sort: All tests completed")



func run_shop_find_guide_tests() -> void:
	print("\n[Shop Find Guide]")
	assert_true(
		QuestSystem.get_objective_description("village_introduction", 0) == "去找店主莉莉买种子",
		"认识村民的第一目标是去找店主莉莉买种子"
	)
	assert_true(
		PlayerHouse.village_home_hint("village_house_entrance") == "这是住家，商店在外面找莉莉",
		"从村里进住家会提示商店在外面找莉莉"
	)
	assert_true(PlayerHouse.village_home_hint("house_entrance") == "", "从农场回家不把住家说成店")
	assert_true(PlayerHouse.village_home_hint("farm_start") == "", "其他出生点不提示住家")
	print("  Shop find guide: All tests completed")


func run_shop_confirm_enter_tests() -> void:
	print("\n[Shop Confirm Enter]")
	var saved_time: float = TimeManager.current_time
	var saved_day: int = TimeManager.current_day
	var saved_season: int = TimeManager.current_season
	var money_before: int = MoneySystem.get_money()
	var inv_snapshot: Dictionary = Inventory.save_state()
	TimeManager.current_time = 10.0
	TimeManager.current_day = 10
	TimeManager.current_season = 0
	if MoneySystem.get_money() < 500:
		MoneySystem.add_money(1000, MoneySystem.IncomeSource.OTHER, "shop_enter_test_pad")
	var shop := ShopUI.new()
	add_child(shop)
	# open() emits shop_opened, and that handler awaits a frame. Skip it so this test stays synchronous.
	shop.shop_system.disconnect("shop_opened", shop._on_shop_opened)
	var shop_open: bool = bool(shop.shop_system.call("is_shop_open", "seed_shop"))
	if shop_open:
		shop.open("seed_shop")
		shop.set_mode(ShopUI.UIMode.BUY)
	var path_unit := int(shop.shop_system.call("calculate_buy_price", "dirt_path", 1))
	var path_triple := int(shop.shop_system.call("calculate_buy_price", "dirt_path", 3))
	assert_true(
		shop_open and path_unit > 0 and path_triple == path_unit * 3,
		"土路买 3 件的价格等于单价乘以 3"
	)
	var item_id := ""
	if not shop._item_buttons.is_empty():
		item_id = str(shop._item_buttons[0].get_meta("shop_item_id", ""))
	if item_id != "":
		shop._select_item(item_id)
	var price := int(shop.shop_system.call("calculate_buy_price", item_id, 1))
	var money_at_buy := MoneySystem.get_money()
	var count_before := 0
	if item_id != "":
		count_before = Inventory.get_item_count(item_id)
	var focused := false
	if shop._confirm != null and not shop._confirm.disabled:
		shop._confirm.grab_focus()
		focused = shop.get_viewport().gui_get_focus_owner() == shop._confirm
	if focused:
		var accept := InputEventAction.new()
		accept.action = "ui_accept"
		accept.pressed = true
		shop.get_viewport().push_input(accept)
	var money_after := MoneySystem.get_money()
	var count_after := 0
	if item_id != "":
		count_after = Inventory.get_item_count(item_id)
	assert_true(
		shop_open
			and focused
			and item_id != ""
			and price > 0
			and money_after == money_at_buy - price
			and count_after == count_before + 1,
		"焦点在购买按钮时 ui_accept 只买一次，金币少一笔，背包加一个"
	)
	var row_focused: bool = false
	if not shop._item_buttons.is_empty():
		shop._item_buttons[0].grab_focus()
		row_focused = shop.get_viewport().gui_get_focus_owner() == shop._item_buttons[0]
	var tab_item := ""
	if row_focused:
		tab_item = str(shop._item_buttons[0].get_meta("shop_item_id", ""))
	var tab_price := 0
	if tab_item != "":
		tab_price = int(shop.shop_system.call("calculate_buy_price", tab_item, 1))
	var tab_money := MoneySystem.get_money()
	var tab_count := 0
	if tab_item != "":
		tab_count = Inventory.get_item_count(tab_item)
	var tab_on_confirm := false
	if row_focused:
		var tab_ev := InputEventAction.new()
		tab_ev.action = "ui_focus_next"
		tab_ev.pressed = true
		shop.get_viewport().push_input(tab_ev)
		tab_on_confirm = shop._confirm != null and shop.get_viewport().gui_get_focus_owner() == shop._confirm
	if tab_on_confirm:
		var accept_tab := InputEventAction.new()
		accept_tab.action = "ui_accept"
		accept_tab.pressed = true
		shop.get_viewport().push_input(accept_tab)
	var tab_money_after := MoneySystem.get_money()
	var tab_count_after := 0
	if tab_item != "":
		tab_count_after = Inventory.get_item_count(tab_item)
	assert_true(
		row_focused
			and tab_on_confirm
			and tab_item != ""
			and tab_price > 0
			and tab_money_after == tab_money - tab_price
			and tab_count_after == tab_count + 1,
		"商品按钮上 ui_focus_next 落到购买，再按 ui_accept 成交一次"
	)
	var qty_focused: bool = false
	if shop._quantity != null:
		shop._quantity.value = 1
		shop._focus_quantity()
		qty_focused = shop._is_quantity_focus(shop.get_viewport().gui_get_focus_owner())
	var qty_item := ""
	if qty_focused and item_id != "":
		qty_item = item_id
	var unit_price := 0
	if qty_item != "":
		unit_price = int(shop.shop_system.call("calculate_buy_price", qty_item, 1))
	var qty_money := MoneySystem.get_money()
	var qty_count := 0
	if qty_item != "":
		qty_count = Inventory.get_item_count(qty_item)
	if qty_focused and unit_price > 0:
		shop._status.text = ""
		var accept_qty := InputEventAction.new()
		accept_qty.action = "ui_accept"
		accept_qty.pressed = true
		shop.get_viewport().push_input(accept_qty)
	var qty_money_after := MoneySystem.get_money()
	var qty_count_after := 0
	if qty_item != "":
		qty_count_after = Inventory.get_item_count(qty_item)
	assert_true(
		qty_focused
			and qty_item != ""
			and unit_price > 0
			and qty_money_after == qty_money - unit_price
			and qty_count_after == qty_count + 1,
		"焦点在数量框时 ui_accept 只买一次，金币少一份单价，背包加一个"
	)
	assert_true(
		qty_focused and str(shop._status.text).contains("购买成功"),
		"数量框按 Enter 买成功后提示购买成功"
	)
	MoneySystem.set_money(0)
	shop._update_checkout()
	var broke_disabled: bool = shop._confirm != null and shop._confirm.disabled
	var broke_focused: bool = false
	if shop._quantity != null:
		shop._focus_quantity()
		broke_focused = shop._is_quantity_focus(shop.get_viewport().gui_get_focus_owner())
	var broke_item := ""
	if broke_focused and item_id != "":
		broke_item = item_id
	var broke_count := 0
	if broke_item != "":
		broke_count = Inventory.get_item_count(broke_item)
	if broke_focused:
		var accept_broke := InputEventAction.new()
		accept_broke.action = "ui_accept"
		accept_broke.pressed = true
		shop.get_viewport().push_input(accept_broke)
	var broke_count_after := 0
	if broke_item != "":
		broke_count_after = Inventory.get_item_count(broke_item)
	assert_true(
		broke_focused
			and broke_item != ""
			and broke_disabled
			and shop._status.text == "金币不足"
			and MoneySystem.get_money() == 0
			and broke_count_after == broke_count,
		"没钱时购买按钮禁用，数量框上 ui_accept 提示金币不足，金币仍为 0，背包数量不变"
	)
	var sell_probe_id: String = ""
	for raw_sell_id in ItemDatabase.get_all_item_ids():
		var candidate_id: String = str(raw_sell_id)
		var candidate_data: Variant = ItemDatabase.get_item(candidate_id)
		if candidate_data == null:
			continue
		if int(candidate_data.sell_price) <= 0:
			continue
		if int(candidate_data.type) == ItemDatabase.ItemType.QUEST or int(candidate_data.type) == ItemDatabase.ItemType.TOOL:
			continue
		sell_probe_id = candidate_id
		break
	var sell_unit: int = 0
	var sell_triple: int = 0
	if sell_probe_id != "":
		sell_unit = int(shop.shop_system.call("calculate_sell_price", sell_probe_id, 1))
		sell_triple = int(shop.shop_system.call("calculate_sell_price", sell_probe_id, 3))
	assert_true(
		sell_probe_id != "" and sell_unit > 0 and sell_triple == sell_unit * 3,
		"卖价乘以 3 等于出售单价乘以 3"
	)
	Inventory.clear_inventory()
	var filler_id: String = ""
	for raw_fill_id in ItemDatabase.get_all_item_ids():
		var fill_candidate: String = str(raw_fill_id)
		if fill_candidate == item_id or not ItemDatabase.has_item(fill_candidate):
			continue
		filler_id = fill_candidate
		break
	var filled_pack: bool = false
	if filler_id != "":
		filled_pack = Inventory.add_item(filler_id, Inventory.MAX_SLOTS * Inventory.MAX_STACK)
	var pack_blocked: bool = item_id != "" and not Inventory.can_add_item(item_id, 1)
	MoneySystem.set_money(100000)
	if item_id != "":
		shop._select_item(item_id)
	shop._update_checkout()
	assert_true(
		filled_pack
			and pack_blocked
			and shop._confirm != null
			and shop._confirm.disabled
			and shop._status.text == "背包空间不足"
			and shop._checkout_error == "背包空间不足",
		"背包已满且金币足够时，结算提示背包空间不足"
	)
	Inventory.clear_inventory()
	var sell_a: String = "turnip"
	var sell_b: String = "green_bean"
	var added_a: bool = Inventory.add_item(sell_a, 1)
	var added_b: bool = Inventory.add_item(sell_b, 2)
	shop.set_mode(ShopUI.UIMode.SELL)
	var first_listed: String = ""
	var second_listed: String = ""
	if shop._item_buttons.size() >= 1:
		first_listed = str(shop._item_buttons[0].get_meta("shop_item_id", ""))
	if shop._item_buttons.size() >= 2:
		second_listed = str(shop._item_buttons[1].get_meta("shop_item_id", ""))
	if first_listed == sell_a:
		shop._select_item(sell_a)
	var sell_ready: bool = (
		shop._confirm != null
		and not shop._confirm.disabled
		and shop.selected_item_id == sell_a
	)
	if sell_ready:
		shop._on_confirm_pressed()
	assert_true(
		added_a
			and added_b
			and first_listed == sell_a
			and second_listed == sell_b
			and sell_ready
			and shop.selected_item_id == sell_b
			and not str(shop._item_meta.text).contains("持有 0"),
		"卖掉最后一件后选中下一件，详情不再停在持有 0"
	)
	shop.free()
	Inventory.load_state(inv_snapshot)
	MoneySystem.set_money(money_before)
	TimeManager.current_time = saved_time
	TimeManager.current_day = saved_day
	TimeManager.current_season = saved_season
	print("  Shop confirm enter: All tests completed")


func run_shop_full_pack_enter_tests() -> void:
	print("\n[Shop Full Pack Enter]")
	var saved_time: float = TimeManager.current_time
	var saved_day: int = TimeManager.current_day
	var saved_season: int = TimeManager.current_season
	var money_before: int = MoneySystem.get_money()
	var inv_snapshot: Dictionary = Inventory.save_state()
	TimeManager.current_time = 10.0
	TimeManager.current_day = 10
	TimeManager.current_season = 0
	var shop: ShopUI = ShopUI.new()
	add_child(shop)
	# open() emits shop_opened, and that handler awaits a frame. Skip it so this test stays synchronous.
	shop.shop_system.disconnect("shop_opened", shop._on_shop_opened)
	var shop_open: bool = bool(shop.shop_system.call("is_shop_open", "seed_shop"))
	if shop_open:
		shop.open("seed_shop")
		shop.set_mode(ShopUI.UIMode.BUY)
	var item_id: String = ""
	if not shop._item_buttons.is_empty():
		item_id = str(shop._item_buttons[0].get_meta("shop_item_id", ""))
	Inventory.clear_inventory()
	var filler_id: String = ""
	for raw_fill_id in ItemDatabase.get_all_item_ids():
		var fill_candidate: String = str(raw_fill_id)
		if fill_candidate == item_id or not ItemDatabase.has_item(fill_candidate):
			continue
		filler_id = fill_candidate
		break
	var filled_pack: bool = false
	if filler_id != "":
		filled_pack = Inventory.add_item(filler_id, Inventory.MAX_SLOTS * Inventory.MAX_STACK)
	var pack_blocked: bool = item_id != "" and not Inventory.can_add_item(item_id, 1)
	MoneySystem.set_money(100000)
	var count_before: int = 0
	if item_id != "":
		count_before = Inventory.get_item_count(item_id)
		shop._select_item(item_id)
	shop._update_checkout()
	var money_at_try: int = MoneySystem.get_money()
	var qty_focused: bool = false
	if shop._quantity != null and shop._confirm != null and shop._confirm.disabled:
		shop._focus_quantity()
		qty_focused = shop._is_quantity_focus(shop.get_viewport().gui_get_focus_owner())
	if qty_focused:
		var accept_qty: InputEventAction = InputEventAction.new()
		accept_qty.action = "ui_accept"
		accept_qty.pressed = true
		shop.get_viewport().push_input(accept_qty)
	var count_after: int = 0
	if item_id != "":
		count_after = Inventory.get_item_count(item_id)
	assert_true(
		shop_open
			and filled_pack
			and pack_blocked
			and qty_focused
			and item_id != ""
			and shop.visible
			and count_after == count_before
			and MoneySystem.get_money() == money_at_try
			and shop._status.text == shop._checkout_error
			and shop._checkout_error == "背包空间不足",
		"背包已满时数量框 ui_accept 没买成，商店仍可见，提示等于背包空间不足"
	)
	shop._clear_selection()
	assert_true(shop._checkout_error == "", "清空选择后结算错误为空")
	if item_id != "":
		shop._select_item(item_id)
	shop._update_checkout()
	var buy_disabled: bool = shop._confirm != null and shop._confirm.disabled and not shop._checkout_error.is_empty()
	var close_focused: bool = false
	if buy_disabled and shop._close_button != null:
		shop._status.text = ""
		shop._close_button.grab_focus()
		close_focused = shop.get_viewport().gui_get_focus_owner() == shop._close_button
	if close_focused:
		var accept_close: InputEventAction = InputEventAction.new()
		accept_close.action = "ui_accept"
		accept_close.pressed = true
		shop.get_viewport().push_input(accept_close)
	assert_true(
		close_focused
			and buy_disabled
			and shop.visible
			and not shop._is_closing
			and shop._status.text == shop._checkout_error
			and shop._checkout_error == "背包空间不足",
		"购买禁用且焦点在关闭按钮时按 Enter 不关店"
	)
	shop.free()
	Inventory.load_state(inv_snapshot)
	MoneySystem.set_money(money_before)
	TimeManager.current_time = saved_time
	TimeManager.current_day = saved_day
	TimeManager.current_season = saved_season
	print("  Shop full pack enter: All tests completed")


func run_quest_tracker_feature_tests() -> void:
	print("\n[Quest Tracker Feature]")
	var tutorial = QuestSystem.get_quest("tutorial_farming")
	var village = QuestSystem.get_quest("village_introduction")
	var fisher = QuestSystem.get_quest("fisherman_catch")
	assert_true(tutorial != null and village != null and fisher != null, "任务条选择夹具能读到三张任务")
	var featured = QuestTracker.select_featured_quest([tutorial, village])
	assert_true(featured != null and str(featured.id) == "village_introduction", "先接农场入门再接村导时，任务条选认识村民")
	var reversed = QuestTracker.select_featured_quest([village, tutorial])
	assert_true(reversed != null and str(reversed.id) == "village_introduction", "村导进行中时不因农场入门排在后面而退回农场入门")
	var newest = QuestTracker.select_featured_quest([tutorial, fisher])
	assert_true(newest != null and str(newest.id) == "fisherman_catch", "没有村导时任务条显示最近接受的任务")
	var only = QuestTracker.select_featured_quest([tutorial])
	assert_true(only != null and str(only.id) == "tutorial_farming", "只有农场入门时任务条仍显示农场入门")
	assert_true(QuestTracker.select_featured_quest([]) == null, "没有活跃任务时没有要展示的任务")
	assert_true(QuestTracker.first_incomplete_objective([{"required": 1}, {"required": 1}], [0, 0]) == 0, "两项都未完成时当前目标是第一项")
	assert_true(QuestTracker.first_incomplete_objective([{"required": 1}, {"required": 1}], [1, 0]) == 1, "第一项完成后当前目标切到下一项")

	var snapshot: Dictionary = QuestSystem.save_state()
	QuestSystem.reset()
	var tracker: QuestTracker = null
	QuestSystem.unlock_quest("tutorial_farming")
	assert_true(QuestSystem.accept_quest("tutorial_farming"), "任务条夹具先接受农场入门")
	tracker = load("res://src/ui/hud/QuestTracker.tscn").instantiate() as QuestTracker
	add_child(tracker)
	assert_true(tracker._title != null and tracker._title.text == "农场入门", "只接农场入门时左上标题是农场入门")
	assert_true("收获1个防风草" in tracker._objective.text, "只接农场入门时当前目标是收获防风草")
	QuestSystem.unlock_quest("village_introduction")
	assert_true(QuestSystem.accept_quest("village_introduction"), "任务条夹具再接受认识村民")
	var active := QuestSystem.get_active_quests()
	var active_ids: Array[String] = []
	for quest in active:
		active_ids.append(str(quest.id))
	assert_true(active_ids == ["tutorial_farming", "village_introduction"], "农场入门仍在活跃列表里，手册还能看到")
	assert_true(tracker._title.text == "认识村民", "接了村导后任务条标题切到认识村民")
	assert_true("去找店主莉莉买种子" in tracker._objective.text, "接了村导后当前目标是去找店主莉莉买种子")
	assert_true("收获1个防风草" not in tracker._objective.text, "接了村导后任务条不再停在收获防风草")
	QuestSystem.set_objective_progress("village_introduction", 0, 1)
	assert_true(tracker._title.text == "认识村民", "买到种子前的第一步完成后标题仍是认识村民")
	assert_true("农夫·乔" in tracker._objective.text, "当前目标改为未完成的第一项：农夫·乔")
	var farmer_desc: String = QuestSystem.get_objective_description("village_introduction", 1)
	assert_true("村子西边" in farmer_desc and "农夫·乔" in farmer_desc, "认识村民第二目标缺词 村子西边=%s 农夫·乔=%s 文案=%s" % ["村子西边" in farmer_desc, "农夫·乔" in farmer_desc, farmer_desc])
	var fisher_desc: String = QuestSystem.get_objective_description("village_introduction", 2)
	assert_true("海滩" in fisher_desc and "杰克" in fisher_desc, "认识村民第三目标缺词 海滩=%s 杰克=%s 文案=%s" % ["海滩" in fisher_desc, "杰克" in fisher_desc, fisher_desc])
	assert_true("去找店主莉莉买种子" not in tracker._objective.text, "收起的任务条不再把已完成的买种子目标当成当前目标")
	if tracker != null:
		tracker.free()
	QuestSystem.load_state(snapshot)
	print("  Quest tracker feature: All tests completed")



func run_loopfeedback_tests() -> void:
	print("\n[Loop Feedback]")
	var farm_snapshot: Dictionary = FarmState.get_save_state()
	var inv_snapshot: Dictionary = Inventory.save_state()
	var ship_snapshot: Dictionary = ShippingSystem.save_state()
	var saved_stamina: float = StaminaManager.current_stamina
	var saved_day: int = TimeManager.current_day
	var saved_season: int = TimeManager.current_season
	var saved_money: int = MoneySystem.get_money()
	var saved_state: int = GameManager.current_state
	var saved_active: bool = GameManager.is_game_active
	var saved_paused: bool = get_tree().paused
	var saved_player: Node2D = GameManager.player

	TimeManager.current_day = 2
	var wet := Vector2i(2, 2)
	var dry := Vector2i(3, 2)
	var fixture: Dictionary = FarmState.get_save_state()
	for raw in fixture.get("cells", []):
		var coord := Vector2i(int(raw.get("x", -1)), int(raw.get("y", -1)))
		if coord != wet and coord != dry:
			continue
		raw["debris"] = ""
		raw["debris_hits"] = 0
		raw["state"] = FarmState.TILLED
		raw["moisture"] = 0
		raw["crop"] = {
			"crop_id": "turnip",
			"stage": 0,
			"days_in_stage": 0,
			"total_days": 0,
			"watered": coord == wet,
			"quality": 0,
			"mature": false,
			"dead": false,
		}
	assert_true(FarmState.load_save_state(fixture), "成长计数夹具可以载入")
	var before_wet := int(Dictionary(FarmState.get_cell(wet).get("crop", {})).get("total_days", -1))
	var before_dry := int(Dictionary(FarmState.get_cell(dry).get("crop", {})).get("total_days", -1))
	FarmState.advance_day()
	var grown_wet := int(Dictionary(FarmState.get_cell(wet).get("crop", {})).get("total_days", -1))
	var grown_dry := int(Dictionary(FarmState.get_cell(dry).get("crop", {})).get("total_days", -1))
	var counted := GrowthSystem.update_all_crops()
	var again_wet := int(Dictionary(FarmState.get_cell(wet).get("crop", {})).get("total_days", -1))
	var again_dry := int(Dictionary(FarmState.get_cell(dry).get("crop", {})).get("total_days", -1))
	assert_true(before_wet == 0 and grown_wet == 1 and again_wet == 1, "浇过水的作物过夜长 1 天，计数后再读不会再长")
	assert_true(before_dry == 0 and grown_dry == 0 and again_dry == 0, "没浇水的作物过夜不长")
	assert_true(counted == 2 and GrowthSystem.get_all_crops().is_empty(), "过夜计数是田里的 2 棵活作物，不是空的 Crop 节点列表")
	var second := GrowthSystem.update_all_crops()
	var still_wet := int(Dictionary(FarmState.get_cell(wet).get("crop", {})).get("total_days", -1))
	assert_true(second == 0 and still_wet == 1, "没有新的过夜结算时不再报田里的数量，也不再长")

	FarmState.load_save_state(farm_snapshot)
	TimeManager.current_season = 0
	TimeManager.current_day = 2
	var plot := Vector2i(4, 2)
	var plant_fixture: Dictionary = FarmState.get_save_state()
	for raw2 in plant_fixture.get("cells", []):
		var plant_coord := Vector2i(int(raw2.get("x", -1)), int(raw2.get("y", -1)))
		if plant_coord != plot:
			continue
		raw2["debris"] = ""
		raw2["debris_hits"] = 0
		raw2["state"] = FarmState.TILLED
		raw2["moisture"] = 0
		raw2["crop"] = {}
	assert_true(FarmState.load_save_state(plant_fixture), "播种浇水夹具可以载入")
	FarmState.refill_watering_can()
	StaminaManager.set_stamina(StaminaManager.max_stamina)
	Inventory.set_slot(0, "turnip_seed", 2)
	Inventory.set_selected_hotbar_index(0)
	var farm := Farm.new()
	_unit_clear_toasts()
	var planted: Dictionary = farm.perform_farm_action(plot, ToolManager.ToolType.NONE)
	assert_true(bool(planted.get("success", false)) and _unit_toast_has("已播种"), "播种弹出已播种")
	_unit_clear_toasts()
	var watered: Dictionary = farm.perform_farm_action(plot, ToolManager.ToolType.WATERING_CAN)
	assert_true(
		bool(watered.get("success", false))
			and int(FarmState.get_cell(plot).get("state", -1)) == FarmState.WATERED
			and _unit_toast_has("浇水"),
		"浇水弹出浇水提示并浇湿耕地"
	)
	farm.free()

	if Inventory.can_add_item("turnip", 1):
		Inventory.add_item("turnip", 1)
	else:
		Inventory.set_slot(1, "turnip", 1)
	_unit_clear_toasts()
	var bin_ui := ShippingBinUI.new()
	bin_ui._deposit("turnip", 1)
	assert_true(_unit_toast_has("出货"), "出货弹出提示")
	bin_ui.free()

	var color_coord := Vector2i(5, 2)
	var color_fixture: Dictionary = FarmState.get_save_state()
	for raw3 in color_fixture.get("cells", []):
		var color_at := Vector2i(int(raw3.get("x", -1)), int(raw3.get("y", -1)))
		if color_at != color_coord:
			continue
		raw3["debris"] = ""
		raw3["state"] = FarmState.TILLED
		raw3["crop"] = {}
	assert_true(FarmState.load_save_state(color_fixture), "干湿土夹具可以载入")
	var visual := FarmPlot.new()
	visual.setup(color_coord)
	var dry_color: Color = visual._ground.color
	FarmState.water(color_coord)
	visual.refresh()
	var wet_color: Color = visual._ground.color
	var dry_lum := dry_color.r * 0.299 + dry_color.g * 0.587 + dry_color.b * 0.114
	var wet_lum := wet_color.r * 0.299 + wet_color.g * 0.587 + wet_color.b * 0.114
	assert_true(
		dry_color == FarmPlot.COLOR_TILLED
			and wet_color == FarmPlot.COLOR_WATERED
			and wet_color.r < dry_color.r
			and wet_color.g < dry_color.g
			and wet_color.b < dry_color.b
			and dry_lum - wet_lum > 0.15,
		"湿土比干土明显更深"
	)
	visual.free()

	var hud = load("res://src/ui/hud/HUD.gd").new()
	add_child(hud)
	var water_label := hud.find_child("WaterLabel", true, false) as Label
	assert_true(
		water_label != null and water_label.text == "水壶 %d/%d" % [FarmState.get_watering_can_uses_left(), FarmState.get_watering_can_max_uses()],
		"HUD 显示水壶剩余次数"
	)
	FarmState.set_watering_can_max_water(50)
	FarmState.set_watering_can_water(40)
	assert_true(water_label != null and water_label.text == "水壶 8/10", "水壶剩 8 次、上限 10 次时 HUD 是 8/10")
	hud.queue_free()

	var house := (load("res://src/world/maps/PlayerHouse.tscn") as PackedScene).instantiate() as PlayerHouse
	add_child(house)
	var sleep_prompt: InteractPrompt = null
	for node in house.find_children("InteractPrompt", "", true, false):
		var candidate := node as InteractPrompt
		if candidate != null and str(candidate.action_text) == "睡觉":
			sleep_prompt = candidate
			break
	assert_true(sleep_prompt != null, "床有 InteractPrompt 气泡")
	if sleep_prompt != null:
		UIManager.close_all()
		GameManager.is_game_active = true
		GameManager.current_state = GameManager.GameState.PLAYING
		get_tree().paused = false
		house._in_bed_zone = true
		var hidden_players: Array[Node] = get_tree().get_nodes_in_group("player")
		for hidden_player in hidden_players:
			hidden_player.remove_from_group("player")
		if get_tree().has_meta(InteractPrompt.CACHE_META):
			get_tree().remove_meta(InteractPrompt.CACHE_META)
		sleep_prompt._process(0.0)
		assert_true(
			sleep_prompt.visible
				and sleep_prompt.key_label.text == "Space"
				and sleep_prompt.text_label.text == "睡觉"
				and sleep_prompt.bubble.theme_type_variation == &"InteractPromptBubble",
			"靠近床显示 Space 睡觉，样式与工作台气泡相同"
		)
		house._in_bed_zone = false
		for hidden_player in hidden_players:
			hidden_player.add_to_group("player")
		assert_true(not sleep_prompt.available(), "离开床边后睡觉气泡不可用")
	assert_true(PlayerHouse.BED_DISPLAY_SCALE == 0.5, "室内家具显示缩放是 0.5")
	var bed_body: Node2D = house.map_root.get_node("Collision/Bed") as Node2D
	var table_body: Node2D = house.map_root.get_node("Collision/Table") as Node2D
	var chest_body: Node2D = house.map_root.get_node("Collision/Chest") as Node2D
	var bed_shape_node: CollisionShape2D = bed_body.get_node("CollisionShape2D") as CollisionShape2D
	var table_shape_node: CollisionShape2D = table_body.get_node("CollisionShape2D") as CollisionShape2D
	var chest_shape_node: CollisionShape2D = chest_body.get_node("CollisionShape2D") as CollisionShape2D
	var bed_shape: RectangleShape2D = bed_shape_node.shape as RectangleShape2D
	var table_shape: RectangleShape2D = table_shape_node.shape as RectangleShape2D
	var chest_shape: RectangleShape2D = chest_shape_node.shape as RectangleShape2D
	assert_true(bed_shape != null and bed_shape.size == Vector2(46, 40), "床碰撞框是 46×40")
	assert_true(table_shape != null and table_shape.size == Vector2(52, 32), "桌碰撞框是 52×32")
	assert_true(chest_shape != null and chest_shape.size == Vector2(38, 24), "衣柜碰撞框是 38×24")
	var bed_feet: Vector2 = (house.furniture_container.get_node("BedPosition") as Node2D).global_position
	var table_feet: Vector2 = (house.furniture_container.get_node("TablePosition") as Node2D).global_position
	var chest_feet: Vector2 = (house.furniture_container.get_node("ChestPosition") as Node2D).global_position
	assert_true(
		absf(bed_shape_node.global_position.y + bed_shape.size.y * 0.5 - bed_feet.y) <= 2.0
			and absf(bed_shape_node.global_position.x - bed_feet.x) <= 2.0,
		"床碰撞底边和水平中心贴在床脚点"
	)
	assert_true(
		absf(table_shape_node.global_position.y + table_shape.size.y * 0.5 - table_feet.y) <= 2.0
			and absf(table_shape_node.global_position.x - table_feet.x) <= 2.0,
		"桌碰撞底边和水平中心贴在桌脚点"
	)
	assert_true(
		absf(chest_shape_node.global_position.y + chest_shape.size.y * 0.5 - chest_feet.y) <= 2.0
			and absf(chest_shape_node.global_position.x - chest_feet.x) <= 2.0,
		"衣柜碰撞底边和水平中心贴在柜脚点"
	)
	var bed_zone: Area2D = house.interaction_zones.get_node("BedZone") as Area2D
	var zone_shape_node: CollisionShape2D = bed_zone.get_node("CollisionShape2D") as CollisionShape2D
	var zone_shape: RectangleShape2D = zone_shape_node.shape as RectangleShape2D
	var sleeper: Node2D = house.get_node("Player") as Node2D
	var foot_node: CollisionShape2D = sleeper.get_node("CollisionShape2D") as CollisionShape2D
	var foot_shape: RectangleShape2D = foot_node.shape as RectangleShape2D
	var foot_center: Vector2 = bed_zone.global_position + foot_node.position
	var foot_rect := Rect2(foot_center - foot_shape.size * 0.5, foot_shape.size)
	var zone_rect := Rect2(zone_shape_node.global_position - zone_shape.size * 0.5, zone_shape.size)
	var bed_rect := Rect2(bed_shape_node.global_position - bed_shape.size * 0.5, bed_shape.size)
	assert_true(
		not (zone_shape.size == bed_shape.size and zone_shape_node.global_position.is_equal_approx(bed_shape_node.global_position))
			and foot_rect.intersects(zone_rect)
			and not foot_rect.intersects(bed_rect),
		"床碰撞框与 BedZone 不重合，玩家脚可以走进睡觉区"
	)
	GameManager.player = saved_player
	house.queue_free()
	GameManager.player = saved_player

	FarmState.load_save_state(farm_snapshot)
	Inventory.load_state(inv_snapshot)
	ShippingSystem.load_state(ship_snapshot)
	StaminaManager.set_stamina(saved_stamina)
	TimeManager.current_day = saved_day
	TimeManager.current_season = saved_season
	MoneySystem.set_money(saved_money)
	GameManager.current_state = saved_state
	GameManager.is_game_active = saved_active
	get_tree().paused = saved_paused
	GameManager.player = saved_player
	print("  Loop feedback: All tests completed")


func run_shipping_bin_face_down_tests() -> void:
	print("\n[Shipping Bin Face Down]")
	var saved_state = GameManager.current_state
	var saved_active = GameManager.is_game_active
	var saved_paused := get_tree().paused
	var saved_player = GameManager.player

	var farm := HoeStationFarmStub.new()
	add_child(farm)
	var bin := (load("res://src/world/objects/ShippingBin.tscn") as PackedScene).instantiate() as ShippingBin
	bin.position = Vector2.ZERO
	farm.add_child(bin)
	var player := (load("res://src/entities/player/Player.tscn") as PackedScene).instantiate() as Player
	farm.add_child(player)
	GameManager.current_state = GameManager.GameState.PLAYING
	GameManager.is_game_active = true
	get_tree().paused = false
	player._interact_needs_release = false
	player._interact_blocked_until_msec = 0

	var solid: Node2D = bin.get_node_or_null("SolidBody")
	if solid == null:
		assert_true(false, "出货箱 SolidBody 存在")
		GameManager.current_state = saved_state
		GameManager.is_game_active = saved_active
		get_tree().paused = saved_paused
		GameManager.player = saved_player
		farm.queue_free()
		return
	player.global_position = solid.global_position + Vector2(0, -24)
	player.current_direction = player.Direction.DOWN
	player.tool_manager.equip_tool(ToolManager.ToolType.HOE)
	bin._on_body_entered(player)
	assert_true(player.station_interact_yields_to_tool(bin) == false, "出货箱 SolidBody 正北约 24px 朝下时不让给锄头")

	GameManager.current_state = saved_state
	GameManager.is_game_active = saved_active
	get_tree().paused = saved_paused
	GameManager.player = saved_player
	farm.queue_free()

class HoeStationFarmStub extends Node2D:
	var actions: Array = []
	const PLOT_ORIGIN := Vector2.ZERO
	const PLOT_SPACING := 64.0

	func get_facing_plot_coord(world_position: Vector2, facing: Vector2) -> Vector2i:
		var local := (world_position - global_position - PLOT_ORIGIN) / PLOT_SPACING
		var standing := Vector2i(roundi(local.x), roundi(local.y))
		var target := standing + Vector2i(roundi(facing.x), roundi(facing.y))
		if target.x < 0 or target.y < 0 or target.x >= FarmState.GRID_WIDTH or target.y >= FarmState.GRID_HEIGHT:
			return Vector2i(-1, -1)
		return target

	func get_standing_plot_coord(world_position: Vector2) -> Vector2i:
		var local := (world_position - global_position - PLOT_ORIGIN) / PLOT_SPACING
		var standing := Vector2i(roundi(local.x), roundi(local.y))
		if standing.x < 0 or standing.y < 0 or standing.x >= FarmState.GRID_WIDTH or standing.y >= FarmState.GRID_HEIGHT:
			return Vector2i(-1, -1)
		return standing

	func perform_farm_action(coord: Vector2i, tool_type: int) -> Dictionary:
		actions.append({"coord": coord, "tool": tool_type})
		return {"success": true, "message": "ok"}


func run_hoe_station_priority_tests() -> void:
	print("\n[Hoe Station Priority]")
	var saved_state = GameManager.current_state
	var saved_active = GameManager.is_game_active
	var saved_paused := get_tree().paused
	var saved_player = GameManager.player
	var inv_snapshot: Dictionary = Inventory.save_state()

	var farm := HoeStationFarmStub.new()
	add_child(farm)
	var bin := (load("res://src/world/objects/ShippingBin.tscn") as PackedScene).instantiate() as ShippingBin
	bin.position = Vector2.ZERO
	farm.add_child(bin)
	var bench := (load("res://src/world/objects/Workbench.tscn") as PackedScene).instantiate() as Workbench
	bench.position = Vector2(400, 0)
	farm.add_child(bench)
	var player := (load("res://src/entities/player/Player.tscn") as PackedScene).instantiate() as Player
	farm.add_child(player)
	GameManager.current_state = GameManager.GameState.PLAYING
	GameManager.is_game_active = true
	get_tree().paused = false
	player._interact_needs_release = false
	player._interact_blocked_until_msec = 0

	var bin_cells := _hoe_station_cells(farm, bin)
	var bench_cells := _hoe_station_cells(farm, bench)
	assert_true(bin_cells["covered"] != Vector2i(-1, -1) and bin_cells["open"] != Vector2i(-1, -1), "出货箱有本体格和旁边可耕格")
	assert_true(bench_cells["covered"] != Vector2i(-1, -1) and bench_cells["open"] != Vector2i(-1, -1), "工作台有本体格和旁边可耕格")

	bin._on_body_entered(player)
	_hoe_face_cell(player, farm, bin_cells["open"])
	player.tool_manager.equip_tool(ToolManager.ToolType.HOE)
	_hoe_case_begin(player, farm)
	assert_true(player.station_interact_yields_to_tool(bin), "出货箱旁锄头面对可耕地时工具优先")
	player._dispatch_interact()
	assert_true(
		_hoe_action_is(farm, bin_cells["open"], ToolManager.ToolType.HOE) and not UIManager.is_screen_open("shipping_bin"),
		"出货箱旁手持锄头、面前可耕地：Space 锄地不开箱"
	)

	_hoe_face_cell(player, farm, bin_cells["covered"])
	_hoe_case_begin(player, farm)
	assert_true(not player.station_interact_yields_to_tool(bin), "面对出货箱本体时不让给锄头")
	player._dispatch_interact()
	assert_true(
		farm.actions.is_empty() and UIManager.is_screen_open("shipping_bin"),
		"出货箱旁手持锄头、面前是出货箱本体：Space 开箱不锄"
	)

	_hoe_face_cell(player, farm, bin_cells["open"])
	player.tool_manager.put_away_tool()
	_hoe_case_begin(player, farm)
	assert_true(not player.station_interact_yields_to_tool(bin), "空手时出货箱不让路")
	player._dispatch_interact()
	assert_true(
		farm.actions.is_empty() and UIManager.is_screen_open("shipping_bin"),
		"出货箱旁空手、面前可耕地：Space 开箱"
	)

	_hoe_face_cell(player, farm, bin_cells["open"])
	player.tool_manager.equip_tool(ToolManager.ToolType.WATERING_CAN)
	_hoe_case_begin(player, farm)
	player._dispatch_interact()
	assert_true(
		_hoe_action_is(farm, bin_cells["open"], ToolManager.ToolType.WATERING_CAN) and not UIManager.is_screen_open("shipping_bin"),
		"出货箱旁手持水壶、面前可耕地：Space 用水壶不开箱"
	)

	_hoe_face_cell(player, farm, bin_cells["open"])
	player.tool_manager.equip_tool(ToolManager.ToolType.AXE)
	_hoe_case_begin(player, farm)
	player._dispatch_interact()
	assert_true(
		_hoe_action_is(farm, bin_cells["open"], ToolManager.ToolType.AXE) and not UIManager.is_screen_open("shipping_bin"),
		"出货箱旁手持斧头、面前可耕地：Space 用斧头不开箱"
	)

	_hoe_face_cell(player, farm, bin_cells["open"])
	player.tool_manager.equip_tool(ToolManager.ToolType.FISHING_ROD)
	_hoe_case_begin(player, farm)
	player._dispatch_interact()
	assert_true(
		farm.actions.is_empty() and UIManager.is_screen_open("shipping_bin"),
		"出货箱旁手持鱼竿、面前可耕地：Space 开箱"
	)

	player.global_position = Vector2(0, 64)
	player.current_direction = player.Direction.LEFT
	player.tool_manager.equip_tool(ToolManager.ToolType.HOE)
	_hoe_case_begin(player, farm)
	assert_true(not player.station_interact_yields_to_tool(bin), "面前出了田时锄头不抢出货箱")
	player._dispatch_interact()
	assert_true(
		farm.actions.is_empty() and UIManager.is_screen_open("shipping_bin"),
		"出货箱旁手持锄头、面前是田外：Space 开箱"
	)

	bin._on_body_exited(player)
	player.building_in_range = null
	bench._on_body_entered(player)
	_hoe_face_cell(player, farm, bench_cells["open"])
	player.tool_manager.equip_tool(ToolManager.ToolType.HOE)
	_hoe_case_begin(player, farm)
	assert_true(player.station_interact_yields_to_tool(bench), "工作台旁锄头面对可耕地时工具优先")
	_hoe_workbench_space(bench, player)
	assert_true(
		_hoe_action_is(farm, bench_cells["open"], ToolManager.ToolType.HOE) and not UIManager.is_screen_open("journal"),
		"工作台旁手持锄头、面前可耕地：Space 锄地不打开制作"
	)

	_hoe_face_cell(player, farm, bench_cells["covered"])
	_hoe_case_begin(player, farm)
	assert_true(not player.station_interact_yields_to_tool(bench), "面对工作台本体时不让给锄头")
	_hoe_workbench_space(bench, player)
	assert_true(
		farm.actions.is_empty() and UIManager.is_screen_open("journal"),
		"工作台旁手持锄头、面前是工作台本体：Space 打开制作不锄"
	)

	_hoe_face_cell(player, farm, bench_cells["open"])
	player.tool_manager.put_away_tool()
	_hoe_case_begin(player, farm)
	_hoe_workbench_space(bench, player)
	assert_true(
		farm.actions.is_empty() and UIManager.is_screen_open("journal"),
		"工作台旁空手、面前可耕地：Space 打开制作"
	)

	bench._on_body_exited(player)
	UIManager.close_all()
	player.free()
	farm.free()
	Inventory.load_state(inv_snapshot)
	GameManager.player = saved_player
	GameManager.current_state = saved_state
	GameManager.is_game_active = saved_active
	get_tree().paused = saved_paused
	print("  Hoe station priority: All tests completed")


func _hoe_station_cells(farm: HoeStationFarmStub, station: Node2D) -> Dictionary:
	var covered := Vector2i(-1, -1)
	var open := Vector2i(-1, -1)
	for y in FarmState.GRID_HEIGHT:
		for x in FarmState.GRID_WIDTH:
			var coord := Vector2i(x, y)
			var center := farm.global_position + farm.PLOT_ORIGIN + Vector2(coord) * farm.PLOT_SPACING
			if _hoe_solid_covers(station, center):
				if covered.x < 0:
					covered = coord
			elif open.x < 0:
				open = coord
	return {"covered": covered, "open": open}


func _hoe_solid_covers(station: Node, point: Vector2) -> bool:
	var shape_node := station.get_node_or_null("SolidBody/CollisionShape2D") as CollisionShape2D
	if shape_node == null or not (shape_node.shape is RectangleShape2D):
		return false
	var rect := shape_node.shape as RectangleShape2D
	var half := rect.size * 0.5
	return Rect2(shape_node.global_position - half, rect.size).has_point(point)


func _hoe_face_cell(player: Player, farm: HoeStationFarmStub, target: Vector2i) -> void:
	var stand := target + Vector2i(0, 1)
	player.global_position = farm.global_position + farm.PLOT_ORIGIN + Vector2(stand) * farm.PLOT_SPACING
	player.current_direction = player.Direction.UP


func _hoe_case_begin(player: Player, farm: HoeStationFarmStub) -> void:
	UIManager.close_all()
	GameManager.current_state = GameManager.GameState.PLAYING
	get_tree().paused = false
	player._interact_needs_release = false
	player._interact_blocked_until_msec = 0
	player.npc_in_range = null
	farm.actions.clear()


func _hoe_action_is(farm: HoeStationFarmStub, coord: Vector2i, tool: int) -> bool:
	if farm.actions.size() != 1:
		return false
	var last: Dictionary = farm.actions[0]
	return Vector2i(last["coord"]) == coord and int(last["tool"]) == tool


func _hoe_workbench_space(bench: Workbench, player: Player) -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_SPACE
	event.physical_keycode = KEY_SPACE
	event.pressed = true
	bench._input(event)
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
	player._interact_needs_release = false
	player._dispatch_interact()


func run_ui_polish_tests() -> void:
	print("\n[UI Polish]")
	var saved_state = GameManager.current_state
	var saved_active = GameManager.is_game_active
	var saved_paused := get_tree().paused
	UIManager.close_all()
	var toast_root := UIManager.get_node_or_null("UIOverlay/ToastRoot") as Control
	assert_true(
		UIManager.TOAST_TOP_DEFAULT == 88
			and UIManager.toast_top_for_screen("pause") == 88
			and UIManager.TOAST_TOP_BELOW_SHIPPING_TITLE >= 160
			and UIManager.toast_top_for_screen("shipping_bin") == UIManager.TOAST_TOP_BELOW_SHIPPING_TITLE,
		"普通 toast 仍在 y=88，出货 toast 锚点更低"
	)
	assert_true(
		toast_root != null and is_equal_approx(toast_root.offset_top, float(UIManager.TOAST_TOP_DEFAULT)),
		"没打开出货箱时 toast 在原位"
	)
	var screen := ShippingBinUI.new()
	UIManager._screen_root.add_child(screen)
	UIManager._stack.append({
		"id": "shipping_bin",
		"node": screen,
		"focus": null,
		"pause": false,
	})
	UIManager._apply_toast_top()
	assert_true(
		toast_root != null and is_equal_approx(toast_root.offset_top, float(UIManager.TOAST_TOP_BELOW_SHIPPING_TITLE)),
		"出货箱打开时 toast 下移，避开面板标题"
	)
	_unit_clear_toasts()
	UIManager.show_toast("已出货 ×1（预计 +10 金）", {}, "success")
	assert_true(
		toast_root != null
			and is_equal_approx(toast_root.offset_top, float(UIManager.TOAST_TOP_BELOW_SHIPPING_TITLE))
			and _unit_toast_has("已出货"),
		"出货 toast 显示在标题下方"
	)
	UIManager.close_all()
	_unit_clear_toasts()
	assert_true(
		toast_root != null and is_equal_approx(toast_root.offset_top, float(UIManager.TOAST_TOP_DEFAULT)),
		"关掉出货箱后 toast 回到原位"
	)

	var pm := PauseMenu.new()
	add_child(pm)
	var focus_box := pm._resume_button.get_theme_stylebox("focus") as StyleBoxFlat
	var ink := pm._resume_button.get_theme_color("font_focus_color")
	var bg := focus_box.bg_color if focus_box else Color.WHITE
	var rim := focus_box.border_color if focus_box else Color.BLACK
	assert_true(
		focus_box != null
			and bg.r < 0.2 and bg.g < 0.2 and bg.b < 0.2
			and rim.r > 0.9 and rim.g > 0.7
			and focus_box.border_width_left >= 3
			and focus_box.border_width_top >= 3
			and focus_box.border_width_right >= 3
			and focus_box.border_width_bottom >= 3
			and ink.r > 0.9 and ink.g > 0.9 and ink.b > 0.85,
		"暂停按钮焦点是深色底、亮色描边，文字清楚"
	)
	pm._confirm_quit()
	var owner := get_viewport().gui_get_focus_owner()
	var owner_text := (owner as Button).text if owner is Button else ""
	assert_true(owner_text == "取消", "退出确认框默认焦点仍在取消")
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.physical_keycode = KEY_ESCAPE
	esc.pressed = true
	UIManager._unhandled_input(esc)
	var back := get_viewport().gui_get_focus_owner()
	var back_text := (back as Button).text if back is Button else ""
	assert_true(
		not UIManager.has_open_confirmation() and back == pm._resume_button and back_text == "继续",
		"退出确认框按 Esc 取消后焦点回到继续"
	)
	UIManager.close_all()
	pm.queue_free()

	var house := (load("res://src/world/maps/PlayerHouse.tscn") as PackedScene).instantiate() as PlayerHouse
	add_child(house)
	var exit := house.exit_area
	var exit_shape := (exit.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
	var bed_shape := (house.interaction_zones.get_node("BedZone/CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
	var mat := house.map_root.get_layer(&"decoration").get_node_or_null("Doormat") as Sprite2D
	var sign := exit.get_node_or_null("ExitSign") as Label
	var hint := exit.get_node_or_null("ExitHint") as Area2D
	assert_true(
		mat != null and mat.texture != null
			and mat.texture.get_width() == 128 and mat.texture.get_height() == 64
			and mat.get_child_count() == 0
			and absf(mat.global_position.x - exit.global_position.x) < 1.0
			and is_equal_approx(mat.global_position.y, exit.global_position.y - 32.0),
		"门垫 128×64 铺在出口正上方，没有碰撞"
	)
	assert_true(
		exit_shape != null and bed_shape != null
			and is_equal_approx(exit_shape.size.x, 128.0)
			and is_equal_approx(exit_shape.size.y, 32.0)
			and bed_shape.size.x > 64.0,
		"出口判定两侧各加宽 32px；床判定单独扩到左右和床尾"
	)
	assert_true(
		hint != null and sign != null and sign.text == "↓ 出门" and not sign.visible,
		"出门提示默认隐藏"
	)
	house._on_exit_hint_body_entered(house.get_node("Player"))
	assert_true(sign.visible, "靠近出口显示 ↓ 出门")
	house._on_exit_hint_body_exited(house.get_node("Player"))
	assert_true(not sign.visible, "离开出口后门牌消失")
	var stranger := Node2D.new()
	house._on_exit_hint_body_entered(stranger)
	assert_true(not sign.visible, "不是玩家靠近不显示出门提示")
	stranger.free()
	house.queue_free()

	get_tree().paused = saved_paused
	GameManager.current_state = saved_state
	GameManager.is_game_active = saved_active
	print("  UI Polish: All tests completed")


func run_house_wood_floor_tests() -> void:
	print("\n[House Wood Floor]")
	var backdrop := IllustratedMapBackdrop.new()
	backdrop.setup("house")
	var tiles: Array = backdrop._house_wood_tiles()
	var main := tiles[0] as AtlasTexture if not tiles.is_empty() else null
	var alt := tiles[1] as AtlasTexture if tiles.size() > 1 else null
	var sheet := main.atlas if main != null else null
	assert_true(
		backdrop.map_style == "house"
			and main != null and alt != null and sheet != null
			and str(sheet.resource_path).ends_with("wood_floor.png")
			and sheet.get_width() == 128 and sheet.get_height() == 64
			and main.region == Rect2(0, 0, 64, 64)
			and alt.region == Rect2(64, 0, 64, 64)
			and alt.atlas == sheet,
		"house 背景加载 wood_floor.png 纹理且成功"
	)
	backdrop.free()


func run_dirt_path_item_tests() -> void:
	print("\n[Dirt Path Item]")
	var item = ItemDatabase.get_item("dirt_path")
	assert_true(item != null, "dirt_path item exists")
	var icon_path := str(ItemDatabase.get_icon_path("dirt_path"))
	assert_true(load(icon_path) != null, "dirt_path icon loads from %s" % icon_path)
	var shop = load("res://src/core/economy/ShopSystem.gd").new()
	add_child(shop)
	var saved_time := TimeManager.current_time
	TimeManager.current_time = 10.0
	var opened = shop.open_shop("seed_shop")
	var ids: Array = []
	for entry in shop.get_shop_items("seed_shop"):
		ids.append(str(entry.get("item_id", "")))
	var price = shop.calculate_buy_price("dirt_path", 1)
	assert_true(opened and ids.has("dirt_path"), "seed shop lists dirt_path")
	assert_true(price == 5, "dirt_path costs 5 gold")
	shop.close_shop()
	TimeManager.current_time = saved_time
	remove_child(shop)
	shop.free()
	print("  Dirt path item: All tests completed")


func run_player_path_state_tests() -> void:
	print("\n[Player Path State]")
	FarmState.reset()
	var a := Vector2i(3, 12)
	var b := Vector2i(-1, 4)
	assert_true(FarmState.get_player_paths().is_empty(), "player paths start empty after reset")
	assert_true(FarmState.add_player_path(a) and FarmState.has_player_path(a), "add_player_path then has_player_path")
	assert_true(not FarmState.add_player_path(a), "adding the same path cell twice is refused")
	FarmState.add_player_path(b)
	assert_true(FarmState.remove_player_path(b) and not FarmState.has_player_path(b), "remove_player_path clears the cell")
	assert_true(not FarmState.remove_player_path(b), "removing a missing path cell returns false")
	var saved := FarmState.get_save_state()
	var json_saved = JSON.parse_string(JSON.stringify(saved))
	FarmState.reset()
	var loaded := json_saved is Dictionary and FarmState.load_save_state(json_saved)
	assert_true(
		loaded and FarmState.has_player_path(a) and FarmState.get_player_paths().size() == 1,
		"player paths survive save_state JSON round-trip"
	)
	var old_save := saved.duplicate(true)
	old_save.erase("player_paths")
	var old_loaded := FarmState.load_save_state(old_save)
	assert_true(old_loaded and FarmState.get_player_paths().is_empty(), "old save without player_paths loads with no paths")
	FarmState.add_player_path(a)
	FarmState.reset()
	assert_true(FarmState.get_player_paths().is_empty(), "reset clears player paths")
	print("  Player path state: All tests completed")



func run_dirt_path_mask_tests() -> void:
	print("\n[Dirt Path Mask]")
	var farm_script = load("res://src/world/maps/Farm.gd")
	var even := Vector2i(0, 0)
	var odd := Vector2i(1, 0)
	_assert_path_mask(farm_script, 0, even, 0, Rect2(256, 64, 64, 64), "isolated cell uses path_end_s")
	_assert_path_mask(farm_script, 1, even, 0, Rect2(128, 64, 64, 64), "north end uses path_end_n")
	_assert_path_mask(farm_script, 2, even, 0, Rect2(192, 64, 64, 64), "east end uses path_end_e")
	_assert_path_mask(farm_script, 4, even, 0, Rect2(256, 64, 64, 64), "south end uses path_end_s")
	_assert_path_mask(farm_script, 8, even, 0, Rect2(320, 64, 64, 64), "west end uses path_end_w")
	_assert_path_mask(farm_script, 10, even, 0, Rect2(256, 0, 64, 64), "horizontal road uses path_h")
	_assert_path_mask(farm_script, 10, odd, 0, Rect2(320, 0, 64, 64), "horizontal road odd cell uses path_h_b")
	_assert_path_mask(farm_script, 5, even, 0, Rect2(0, 64, 64, 64), "vertical road uses path_v")
	_assert_path_mask(farm_script, 5, odd, 0, Rect2(64, 64, 64, 64), "vertical road odd cell uses path_v_b")
	_assert_path_mask(farm_script, 3, even, 0, Rect2(192, 128, 64, 64), "NE bend uses path_bend_ne")
	_assert_path_mask(farm_script, 6, even, 0, Rect2(0, 128, 64, 64), "ES bend uses path_bend_es")
	_assert_path_mask(farm_script, 9, even, 0, Rect2(128, 128, 64, 64), "WN bend uses path_bend_wn")
	_assert_path_mask(farm_script, 12, even, 0, Rect2(64, 128, 64, 64), "SW bend uses path_bend_sw")
	_assert_path_mask(farm_script, 11, even, 0, Rect2(256, 128, 64, 64), "NEW junction uses path_t_n")
	_assert_path_mask(farm_script, 7, even, 0, Rect2(320, 128, 64, 64), "NES junction uses path_t_e")
	_assert_path_mask(farm_script, 14, even, 0, Rect2(0, 192, 64, 64), "ESW junction uses path_t_s")
	_assert_path_mask(farm_script, 13, even, 0, Rect2(64, 192, 64, 64), "NSW junction uses path_t_w")
	_assert_path_mask(farm_script, 15, even, 0, Rect2(192, 0, 64, 64), "cross uses path_cross")
	_assert_path_mask(farm_script, 6, even, 8, Rect2(256, 256, 64, 64), "ES bend with SE path uses path_outer_nw")
	_assert_path_mask(farm_script, 14, even, 8, Rect2(128, 192, 64, 64), "ESW with a south diagonal uses path_edge_n")
	_assert_path_mask(farm_script, 14, odd, 8, Rect2(0, 256, 64, 64), "ESW edge variant uses path_edge_n_b")
	_assert_path_mask(farm_script, 15, even, 15, Rect2(0, 0, 64, 64), "four diagonals use path_dirt_a")
	_assert_path_mask(farm_script, 15, odd, 15, Rect2(64, 0, 64, 64), "four diagonals odd cell uses path_dirt_b")
	_assert_path_mask(farm_script, 15, even, 14, Rect2(128, 320, 64, 64), "one missing NW diagonal uses path_inner_nw")
	print("  Dirt path mask: All tests completed")


func run_map_road_tests() -> void:
	print("\n[Map Roads]")
	var snapshot: Dictionary = FarmState.get_save_state()
	FarmState.reset()
	var farm: Farm = Farm.new()
	FarmState.farm_reset.connect(farm._rebuild_player_paths)
	farm._setup_player_paths()
	assert_true(Farm.MAP_ROADS.size() == 28, "MAP_ROADS has 28 cells")
	var leaked := false
	for road in Farm.MAP_ROADS:
		if FarmState.has_player_path(road):
			leaked = true
	assert_true(not leaked, "map roads are not stored as player paths")
	assert_true(farm._path_sprites.size() == 28, "startup draws one sprite per map road")
	var cell_13_4 := Vector2i(13, 4)
	var cell_13_5 := Vector2i(13, 5)
	assert_true(farm.is_path_cell(cell_13_4) and farm.is_path_cell(cell_13_5), "MAP_ROADS cells count as paths")
	assert_true(not farm.is_player_path(cell_13_4), "(13,4) is a map road, not a player path")
	var tile_13_5: Rect2 = farm._pick_path_tile(cell_13_5)
	assert_true(
		tile_13_5 == Farm.path_region_for_mask(11, cell_13_5, 0),
		"(13,5) mask includes north neighbor (13,4) (got %s)" % tile_13_5
	)
	var sprite_13 = farm._path_sprites.get(cell_13_5)
	var region_13 := Rect2()
	if sprite_13 is Sprite2D:
		region_13 = (sprite_13 as Sprite2D).region_rect
	assert_true(sprite_13 is Sprite2D and region_13 == tile_13_5, "(13,5) sprite uses the north-neighbor tile")
	assert_true(not farm.try_place_path(cell_13_5), "try_place_path refuses a map road cell")
	assert_true(not farm.try_remove_path(cell_13_5), "try_remove_path refuses a map road cell")
	assert_true(
		farm._path_sprites.has(cell_13_5) and is_instance_valid(farm._path_sprites[cell_13_5]),
		"map road sprite stays when removal is refused"
	)
	var cell_23_5 := Vector2i(23, 5)
	var cell_24_5 := Vector2i(24, 5)
	var region_23 := _map_road_sprite_region(farm, cell_23_5)
	assert_true(
		region_23 == Farm.path_region_for_mask(9, cell_23_5, 0),
		"(23,5) starts as a WN bend beside the north road"
	)
	assert_true(farm.try_place_path(cell_24_5), "player path places on (24,5)")
	var joined: Rect2 = Farm.path_region_for_mask(11, cell_23_5, 0)
	assert_true(farm._pick_path_tile(cell_23_5) == joined, "(23,5) counts (24,5) as an east neighbor and (23,4) as north")
	assert_true(_map_road_sprite_region(farm, cell_23_5) == joined, "(23,5) map road tile refreshes onto the player path")
	var saved: Dictionary = FarmState.get_save_state()
	var saved_paths = saved.get("player_paths", [])
	var map_in_save := false
	if saved_paths is Array:
		for road in Farm.MAP_ROADS:
			for raw in saved_paths:
				if raw is Array and raw.size() >= 2 and int(raw[0]) == road.x and int(raw[1]) == road.y:
					map_in_save = true
	assert_true(
		saved_paths is Array and not map_in_save and saved_paths.size() == 1,
		"save player_paths omits MAP_ROADS and keeps only the player cell"
	)
	assert_true(farm.try_remove_path(cell_24_5), "player path at (24,5) can be removed")
	assert_true(not farm._path_sprites.has(cell_24_5), "removed player path sprite is gone")
	assert_true(
		farm._path_sprites.has(cell_23_5) and is_instance_valid(farm._path_sprites[cell_23_5]),
		"map road (23,5) remains after the player path is removed"
	)
	assert_true(
		_map_road_sprite_region(farm, cell_23_5) == Farm.path_region_for_mask(9, cell_23_5, 0),
		"(23,5) map road tile refreshes back after the player path is removed"
	)
	assert_true(not FarmState.has_player_path(cell_23_5), "map road cell stays out of FarmState")
	assert_true(FarmState.add_player_path(cell_24_5), "stage a player path before farm_reset")
	FarmState.reset()
	assert_true(
		farm._path_sprites.size() == 28 and farm._path_sprites.has(cell_23_5) and not farm._path_sprites.has(cell_24_5),
		"farm_reset redraws map roads and drops player paths"
	)
	var hoed := 0
	for y in FarmState.GRID_HEIGHT:
		for x in FarmState.GRID_WIDTH:
			var coord := Vector2i(x, y)
			var guard := 0
			while FarmState.get_debris(coord) != "" and guard < 6:
				FarmState.strike_debris(coord)
				guard += 1
			if FarmState.till(coord):
				hoed += 1
	assert_true(hoed == 80, "all 80 plots can be hoed")
	if FarmState.farm_reset.is_connected(farm._rebuild_player_paths):
		FarmState.farm_reset.disconnect(farm._rebuild_player_paths)
	farm.free()
	FarmState.load_save_state(snapshot)
	print("  Map roads: All tests completed")


func _map_road_sprite_region(farm: Farm, cell: Vector2i) -> Rect2:
	var sprite = farm._path_sprites.get(cell)
	if sprite is Sprite2D:
		return (sprite as Sprite2D).region_rect
	return Rect2()


func _assert_path_mask(farm_script, mask: int, cell: Vector2i, diag: int, expected: Rect2, message: String) -> void:
	var got: Rect2 = farm_script.path_region_for_mask(mask, cell, diag)
	assert_true(got == expected, "%s (got %s)" % [message, got])


func assert_true(condition: bool, message: String):
	total_tests += 1
	if condition:
		passed_tests += 1
		print("  [PASS] %s" % message)
	else:
		failed_tests += 1
		print("  [FAIL] %s" % message)

func run_cliff_north_wall_tests() -> void:
	print("\n[Cliff North Wall]")
	var packed_map = load("res://src/world/maps/content/FarmMap.tscn")
	var map = packed_map.instantiate()
	var cliffs := map.get_node_or_null("Cliffs") as TileMapLayer
	var overlay := map.get_node_or_null("TerrainOverlay") as TileMapLayer
	assert_true(cliffs != null, "Cliffs layer exists")
	if cliffs == null or cliffs.tile_set == null:
		map.free()
		print("  Cliff north wall: aborted")
		return
	var row0 := false
	for cell in cliffs.get_used_cells():
		if cell.y == 0:
			row0 = true
			break
	assert_true(row0, "Cliffs row 0 has tiles")
	assert_true(
		overlay != null and cliffs.z_index == overlay.z_index and not cliffs.y_sort_enabled,
		"Cliffs shares TerrainOverlay z and does not y-sort"
	)
	assert_true(cliffs.tile_set.get_physics_layers_count() >= 1, "Cliff TileSet has physics layer 0")
	assert_true(
		cliffs.tile_set.get_physics_layer_collision_layer(0) == 1,
		"Cliff physics layer 0 is world_solid collision layer 1"
	)
	var source := cliffs.tile_set.get_source(0) as TileSetAtlasSource
	var top_data: TileData = null
	if source != null:
		top_data = source.get_tile_data(cliffs.get_cell_atlas_coords(Vector2i(13, 0)), 0)
	assert_true(
		top_data != null and top_data.get_collision_polygons_count(0) > 0,
		"North wall cell (13, 0) has collision"
	)
	# Real walk. Foot is 24x16 at (0, -8), so the top of the box is 16px above the origin.
	# The farmhouse stands on this ray (back wall near y=205) and is not the cliff under test.
	add_child(map)
	if cliffs.has_method("update_internals"):
		cliffs.update_internals()
	var house := map.get_node_or_null("Objects/PlayerHouseExterior") as CollisionObject2D
	if house != null:
		house.collision_layer = 0
	var player_scene := load("res://src/entities/player/Player.tscn") as PackedScene
	var player := player_scene.instantiate() as CharacterBody2D
	map.add_child(player)
	player.global_position = Vector2(841, 358)
	player.force_update_transform()
	PhysicsServer2D.body_set_state(player.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, player.global_transform)
	var hit := player.move_and_collide(Vector2(0, -400))
	var stop_y := player.global_position.y
	assert_true(
		hit != null and hit.get_collider() == cliffs,
		"Walking north from (841, 358) first hits the Cliffs layer"
	)
	assert_true(
		stop_y >= 120.0 and stop_y <= 140.0,
		"Walking north from (841, 358) stops at y 120..140 (stop %.1f)" % stop_y
	)
	assert_true(stop_y >= 110.0, "Walking north from (841, 358) stops at y>=110 (stop %.1f)" % stop_y)
	var cliff_td_242 := cliffs.get_cell_tile_data(Vector2i(24, 2))
	var cliff_td_243 := cliffs.get_cell_tile_data(Vector2i(24, 3))
	assert_true(
		cliffs.get_cell_atlas_coords(Vector2i(23, 2)) == Vector2i(7, 4),
		"Cliff (23,2) atlas is ramp_s_top"
	)
	assert_true(
		cliffs.get_cell_atlas_coords(Vector2i(23, 3)) == Vector2i(8, 4),
		"Cliff (23,3) atlas is ramp_s_bot"
	)
	assert_true(
		cliffs.get_cell_atlas_coords(Vector2i(24, 2)) == Vector2i(2, 0) and cliff_td_242 != null and cliff_td_242.get_collision_polygons_count(0) > 0,
		"Cliff (24,2) atlas is cliff_face_s_top_c and has collision"
	)
	assert_true(
		cliffs.get_cell_atlas_coords(Vector2i(24, 3)) == Vector2i(6, 0) and cliff_td_243 != null and cliff_td_243.get_collision_polygons_count(0) > 0,
		"Cliff (24,3) atlas is cliff_face_s_bot_c and has collision"
	)
	var edge_1 := cliffs.get_cell_atlas_coords(Vector2i(1, 19))
	var edge_26 := cliffs.get_cell_atlas_coords(Vector2i(26, 19))
	assert_true(
		edge_1 == Vector2i(0, 2) and edge_26 == Vector2i(1, 2),
		"Row 19 col 1 and col 26 are back lip (cliff_lip_n / _b)"
	)
	var ramp_farm := Farm.new()
	var ramp_foot := Vector2i(23, 4)
	var ramp_foot_tile: Rect2 = ramp_farm._pick_path_tile(ramp_foot)
	assert_true(
		ramp_foot_tile == Farm.path_region_for_mask(Farm.PATH_BIT_N | Farm.PATH_BIT_S, ramp_foot, 0),
		"road (23,4) mask includes N (got %s)" % ramp_foot_tile
	)
	ramp_farm.free()
	var side_22: Vector2i = cliffs.get_cell_atlas_coords(Vector2i(22, 2))
	var side_25: Vector2i = cliffs.get_cell_atlas_coords(Vector2i(25, 2))
	assert_true(
		side_22 != Vector2i(3, 4) and side_22 != Vector2i(4, 4) and side_22 != Vector2i(5, 4) and side_22 != Vector2i(6, 4) and side_25 != Vector2i(3, 4) and side_25 != Vector2i(4, 4) and side_25 != Vector2i(5, 4) and side_25 != Vector2i(6, 4),
		"(22,2) and (25,2) are not ramp tiles (got %s %s)" % [side_22, side_25]
	)
	# 1-wide ramp on cell 23. Cheeks are local x 0..12 and 52..64 (world 1472..1484 and 1524..1536).
	# Foot box is 24px wide (half-width 12) at the shape origin, so the stop sits half a foot inside each cheek.
	var foot_node := player.get_node("CollisionShape2D") as CollisionShape2D
	var foot_rect := foot_node.shape as RectangleShape2D
	var half_w := foot_rect.size.x * 0.5
	var cell23_x := 23.0 * 64.0
	var west_expect := cell23_x + 12.0 + half_w
	var east_expect := cell23_x + 52.0 - half_w
	player.global_position = Vector2(1504, 288)
	player.force_update_transform()
	PhysicsServer2D.body_set_state(player.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, player.global_transform)
	var ramp_north := player.move_and_collide(Vector2(0, -400))
	var north_pos := player.global_position
	var north_hit := "none" if ramp_north == null or ramp_north.get_collider() == null else str(ramp_north.get_collider().name)
	assert_true(
		north_pos.y <= 110.0,
		"Walking north on ramp x=1504 from y=288 reaches terrace y<=110 (stop %.1f, %.1f hit %s)" % [north_pos.x, north_pos.y, north_hit]
	)
	player.global_position = Vector2(1504, 96)
	player.force_update_transform()
	PhysicsServer2D.body_set_state(player.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, player.global_transform)
	var ramp_south := player.move_and_collide(Vector2(0, 400))
	var south_pos := player.global_position
	var south_hit := "none" if ramp_south == null or ramp_south.get_collider() == null else str(ramp_south.get_collider().name)
	assert_true(
		south_pos.y >= 280.0,
		"Walking south from terrace (1504, 96) reaches y>=280 (stop %.1f, %.1f hit %s)" % [south_pos.x, south_pos.y, south_hit]
	)
	player.global_position = Vector2(1504, 192)
	player.force_update_transform()
	PhysicsServer2D.body_set_state(player.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, player.global_transform)
	var ramp_west := player.move_and_collide(Vector2(-400, 0))
	var west_pos := player.global_position
	assert_true(
		ramp_west != null and ramp_west.get_collider() == cliffs and absf(west_pos.x - west_expect) <= 5.0,
		"Walking west from ramp middle (1504, 192) stops on the left cheek %.1f+/-5 (stop %.1f, %.1f)" % [west_expect, west_pos.x, west_pos.y]
	)
	player.global_position = Vector2(1504, 192)
	player.force_update_transform()
	PhysicsServer2D.body_set_state(player.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, player.global_transform)
	var ramp_east := player.move_and_collide(Vector2(400, 0))
	var east_pos := player.global_position
	assert_true(
		ramp_east != null and ramp_east.get_collider() == cliffs and absf(east_pos.x - east_expect) <= 5.0,
		"Walking east from ramp middle (1504, 192) stops on the right cheek %.1f+/-5 (stop %.1f, %.1f)" % [east_expect, east_pos.x, east_pos.y]
	)
	player.global_position = Vector2(1700, 700)
	player.force_update_transform()
	PhysicsServer2D.body_set_state(player.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, player.global_transform)
	var east_low := player.move_and_collide(Vector2(400, 0))
	var east_low_pos := player.global_position
	assert_true(
		east_low != null and east_low.get_collider() == cliffs and east_low_pos.x >= 1715.0 and east_low_pos.x <= 1735.0,
		"Walking east from (1700, 700) stops at x 1715..1735 on Cliffs (stop %.1f, %.1f)" % [east_low_pos.x, east_low_pos.y]
	)
	player.global_position = Vector2(150, 700)
	player.force_update_transform()
	PhysicsServer2D.body_set_state(player.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, player.global_transform)
	var west_low := player.move_and_collide(Vector2(-400, 0))
	var west_low_pos := player.global_position
	assert_true(
		west_low != null and west_low.get_collider() == cliffs and west_low_pos.x >= 55.0 and west_low_pos.x <= 85.0,
		"Walking west from (150, 700) stops at x 55..85 on Cliffs (stop %.1f, %.1f)" % [west_low_pos.x, west_low_pos.y]
	)
	var cliff_td_02 := cliffs.get_cell_tile_data(Vector2i(0, 2))
	assert_true(
		cliffs.get_cell_atlas_coords(Vector2i(0, 2)) == Vector2i(4, 1) and cliff_td_02 != null and cliff_td_02.get_collision_polygons_count(0) > 0,
		"Cliffs cell (0, 2) atlas coords are (4, 1) and collision polygon count > 0"
	)
	var cliff_td_03 := cliffs.get_cell_tile_data(Vector2i(0, 3))
	assert_true(
		cliffs.get_cell_atlas_coords(Vector2i(0, 3)) == Vector2i(5, 1) and cliff_td_03 != null and cliff_td_03.get_collision_polygons_count(0) > 0,
		"Cliffs cell (0, 3) atlas coords are (5, 1) and collision polygon count > 0"
	)
	player.global_position = Vector2(900, 1150)
	player.force_update_transform()
	PhysicsServer2D.body_set_state(player.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, player.global_transform)
	var south_low := player.move_and_collide(Vector2(0, 400))
	var south_low_pos := player.global_position
	assert_true(
		south_low != null and south_low.get_collider() == cliffs and south_low_pos.y >= 1205.0 and south_low_pos.y <= 1225.0,
		"Walking south from (900, 1150) stops at y 1205..1225 on Cliffs (stop %.1f, %.1f)" % [south_low_pos.x, south_low_pos.y]
	)
	player.global_position = Vector2(1700, 400)
	player.force_update_transform()
	PhysicsServer2D.body_set_state(player.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, player.global_transform)
	var east_gap := player.move_and_collide(Vector2(400, 0))
	var east_gap_pos := player.global_position
	assert_true(
		east_gap != null and east_gap.get_collider() == cliffs and east_gap_pos.x >= 1715.0 and east_gap_pos.x <= 1735.0,
		"Walking east from (1700, 400) stops at x 1715..1735 on Cliffs (stop %.1f, %.1f)" % [east_gap_pos.x, east_gap_pos.y]
	)
	map.free()
	print("  Cliff north wall: All tests completed")


func run_south_edge_c_tests() -> void:
	print("\n[South Edge C]")
	var decor_script = load("res://src/world/objects/FarmMapDecor.gd")
	var placements: Array = decor_script.SOUTH_EDGE_PLACEMENTS
	var expected: Array = [
		["bushes/x4/separately/Assets_texture_shadow/Bush_simple1_2_x4.png", Vector2(160, 1212), "bush", Vector2i(2, 18)],
		["rocks/x4/separately/Rock1_grass_shadow5_x4.png", Vector2(352, 1214), "rock", Vector2i(5, 18)],
		["bushes/x4/separately/Assets_texture_shadow/Bush_simple2_1_x4.png", Vector2(544, 1210), "bush", Vector2i(8, 18)],
		["bushes/x4/separately/Assets_texture_shadow/Bush_simple1_3_x4.png", Vector2(736, 1214), "bush", Vector2i(11, 18)],
		["rocks/x4/separately/Rock1_5_x4.png", Vector2(928, 1214), "rock", Vector2i(14, 18)],
		["bushes/x4/separately/Assets_texture_shadow/Fern1_2_x4.png", Vector2(1120, 1212), "bush", Vector2i(17, 18)],
		["bushes/x4/separately/Assets_texture_shadow/Bush_simple2_2_x4.png", Vector2(1312, 1210), "bush", Vector2i(20, 18)],
		["rocks/x4/separately/Rock1_grass_shadow5_x4.png", Vector2(1504, 1214), "rock", Vector2i(23, 18)],
		["bushes/x4/separately/Assets_texture_shadow/Bush_simple1_2_x4.png", Vector2(1696, 1212), "bush", Vector2i(26, 18)],
	]
	assert_true(placements.size() == 9, "SOUTH_EDGE_PLACEMENTS has 9 entries")
	var prop_cells: Array[Vector2i] = []
	var prev_x := -10000.0
	var prev_cell_x := -100
	for i in expected.size():
		if i >= placements.size():
			break
		var entry: Dictionary = placements[i]
		var want: Array = expected[i]
		var pos: Vector2 = entry["pos"]
		var prop_cell := Vector2i(int(pos.x / 64.0), int(pos.y / 64.0))
		prop_cells.append(prop_cell)
		assert_true(str(entry["path"]) == str(want[0]), "south edge path %d" % i)
		assert_true(pos == want[1], "south edge feet %d are %s" % [i, pos])
		assert_true(str(entry["kind"]) == str(want[2]), "south edge kind %d" % i)
		assert_true(prop_cell == want[3], "south edge cell %d is %s" % [i, prop_cell])
		assert_true(pos.y >= 1210.0 and pos.y <= 1214.0, "south edge feet y stays on row 18")
		assert_true(prop_cell.y == 18 and prop_cell.x != 0 and prop_cell.x != 27, "south edge prop is not a corner cell")
		if i > 0:
			assert_true(pos.x - prev_x >= 192.0, "neighbouring south edge feet are at least 192px apart")
			assert_true(prop_cell.x - prev_cell_x - 1 >= 2, "neighbouring south edge props leave a walkable gap of at least 2 cells")
		prev_x = pos.x
		prev_cell_x = prop_cell.x
	for a in expected.size():
		for b in range(a + 1, expected.size()):
			if a < placements.size() and b < placements.size():
				var pa: Vector2 = placements[a]["pos"]
				var pb: Vector2 = placements[b]["pos"]
				assert_true(absf(pa.x - pb.x) >= 192.0, "pairwise south edge x gap is at least 192")
	var holder := Node2D.new()
	var missing := PrivateDecor.spawn(holder, "no/such/south_edge_c.png", Vector2(3, 4), "bush", 8.0)
	assert_true(missing == null and holder.get_child_count() == 0, "PrivateDecor.spawn returns null for a missing path")
	var missing_zero := PrivateDecor.spawn(holder, "no/such/south_edge_c.png", Vector2(3, 4), "bush", 0.0)
	assert_true(missing_zero == null and holder.get_child_count() == 0, "PrivateDecor.spawn radius 0 still returns null for a missing texture")
	holder.free()
	var packed_map = load("res://src/world/maps/content/FarmMap.tscn")
	var map = packed_map.instantiate()
	add_child(map)
	var shadow := map.get_node_or_null("SouthEdgeShadow") as TileMapLayer
	var cliffs := map.get_node_or_null("Cliffs") as TileMapLayer
	var overlay := map.get_node_or_null("TerrainOverlay") as TileMapLayer
	assert_true(shadow != null, "SouthEdgeShadow layer exists")
	assert_true(
		shadow != null and overlay != null and cliffs != null and overlay.get_index() < shadow.get_index() and shadow.get_index() < cliffs.get_index(),
		"SouthEdgeShadow sits after TerrainOverlay and before Cliffs"
	)
	if shadow == null or cliffs == null:
		map.free()
		print("  South edge C: aborted")
		return
	assert_true(shadow.z_index == 1 and not shadow.y_sort_enabled, "SouthEdgeShadow z_index is 1 and does not y-sort")
	assert_true(shadow.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "SouthEdgeShadow filters nearest")
	assert_true(shadow.tile_set != null and shadow.tile_set.get_physics_layers_count() == 0, "SouthEdgeShadow tileset has no physics")
	var used := shadow.get_used_cells()
	assert_true(used.size() == 26, "SouthEdgeShadow paints 26 cells")
	var shadow_bad := 0
	for used_cell in used:
		if used_cell.y != 18 or used_cell.x < 1 or used_cell.x > 26:
			shadow_bad += 1
		elif shadow.get_cell_atlas_coords(used_cell) != Vector2i(0, 0):
			shadow_bad += 1
	assert_true(shadow_bad == 0, "SouthEdgeShadow cells are (1..26, 18) atlas (0, 0)")
	assert_true(shadow.get_cell_source_id(Vector2i(0, 18)) == -1, "SouthEdgeShadow leaves (0, 18) empty")
	assert_true(shadow.get_cell_source_id(Vector2i(27, 18)) == -1, "SouthEdgeShadow leaves (27, 18) empty")
	var row19_shadow := 0
	for sx in range(0, 50):
		if shadow.get_cell_source_id(Vector2i(sx, 19)) != -1:
			row19_shadow += 1
	assert_true(row19_shadow == 0, "SouthEdgeShadow does not paint row 19")
	for px in range(1, 27):
		assert_true(shadow.get_cell_source_id(Vector2i(px, 18)) != -1, "SouthEdgeShadow paints (%d, 18)" % px)
	assert_true(cliffs.get_cell_atlas_coords(Vector2i(0, 18)) == Vector2i(9, 1), "Cliffs (0, 18) stays inner_sw")
	assert_true(cliffs.get_cell_atlas_coords(Vector2i(27, 18)) == Vector2i(8, 1), "Cliffs (27, 18) stays inner_se")
	var row18_mid := 0
	for mx in range(1, 27):
		if cliffs.get_cell_source_id(Vector2i(mx, 18)) != -1:
			row18_mid += 1
	assert_true(row18_mid == 0, "Cliffs row 18 cols 1..26 stay empty")
	var row18_grass := 0
	for gx in range(28, 50):
		if cliffs.get_cell_atlas_coords(Vector2i(gx, 18)) != Vector2i(4, 2):
			row18_grass += 1
	assert_true(row18_grass == 0, "Cliffs row 18 cols 28..49 stay grass_high (4, 2)")
	var lip_bad := 0
	for lx in range(0, 28):
		var lip := Vector2i(1, 2)
		if lx % 2 == 1:
			lip = Vector2i(0, 2)
		if cliffs.get_cell_atlas_coords(Vector2i(lx, 19)) != lip:
			lip_bad += 1
	assert_true(lip_bad == 0, "Cliffs row 19 cols 0..27 stay lip_n / lip_n_b")
	var high_bad := 0
	for hy in range(20, 23):
		for hx in range(-2, 50):
			if cliffs.get_cell_atlas_coords(Vector2i(hx, hy)) != Vector2i(4, 2):
				high_bad += 1
	assert_true(high_bad == 0, "Cliffs rows 20-22 stay grass_high (4, 2)")
	var decor: Node = map.get_node_or_null("Decoration/Decor")
	assert_true(decor != null, "FarmMap Decor node exists")
	if decor != null:
		for n in expected.size():
			var want_e: Array = expected[n]
			var feet: Vector2 = want_e[1]
			var body: Node = decor.get_node_or_null("%s_%d_%d" % [str(want_e[2]), int(feet.x), int(feet.y)])
			var tex_ok := ResourceLoader.exists(PrivateDecor.PRIVATE_ROOT + str(want_e[0]))
			if tex_ok:
				var collision_count: int = 0
				var radius: float = -1.0
				if body != null:
					for child in body.get_children():
						if child is CollisionShape2D:
							collision_count += 1
							var shape: CircleShape2D = (child as CollisionShape2D).shape as CircleShape2D
							if shape != null:
								radius = shape.radius
				var kind: String = str(want_e[2])
				if kind == "bush":
					assert_true(body != null and collision_count == 0, "south bush %d has no CollisionShape2D" % n)
				else:
					assert_true(body != null and kind == "rock" and collision_count == 1 and absf(radius - 8.0) < 0.01, "south rock %d CircleShape2D radius is 8" % n)
			else:
				assert_true(body == null, "missing private root skips south prop %d" % n)
	var snapshot: Dictionary = FarmState.get_save_state()
	var farm := Farm.new()
	farm._setup_player_paths()
	for place_cell in prop_cells:
		var center := Vector2(place_cell.x * 64 + 32, place_cell.y * 64 + 32)
		assert_true(farm.get_standing_plot_coord(center) == Vector2i(-1, -1), "row 18 cell %s is outside the till grid" % place_cell)
		assert_true(farm.get_facing_plot_coord(center, Vector2(0, -1)) == Vector2i(-1, -1), "facing north from %s does not enter the field" % place_cell)
		assert_true(not FarmState.till(place_cell), "FarmState.till refuses world cell %s" % place_cell)
		assert_true(not FarmState.plant(place_cell, "turnip_seeds"), "FarmState.plant refuses world cell %s" % place_cell)
		assert_true(not farm.try_place_path(place_cell), "try_place_path refuses south prop cell %s" % place_cell)
		assert_true(Farm.SOUTH_EDGE_PROP_CELLS.has(place_cell), "SOUTH_EDGE_PROP_CELLS includes %s" % place_cell)
	farm.free()
	FarmState.load_save_state(snapshot)
	map.free()
	print("  South edge C: All tests completed")


func run_animal_scale_tests() -> void:
	print("\n[Animal Scale Tests]")
	_assert_scaled_animal(Cow.new(), 0.8, "Cow", 30.0 * 0.8, 72.0 * 0.8, Vector2(0, 24) * 0.8)
	_assert_scaled_animal(Pig.new(), 0.8, "Pig", 22.0 * 0.8, 56.0 * 0.8, Vector2.ZERO)
	_assert_scaled_animal(Sheep.new(), 0.8, "Sheep", -1.0, -1.0, Vector2.ZERO)
	_assert_scaled_animal(Chicken.new(), 1.0, "Chicken", 14.0, 48.0, Vector2.ZERO)
	print("  Animal scale: All tests completed")


func _assert_scaled_animal(animal: Animal, collision_scale: float, label: String, body_radius: float, interaction_radius: float, product_point: Vector2) -> void:
	var body := CollisionShape2D.new()
	body.name = "CollisionShape2D"
	body.shape = CircleShape2D.new()
	animal.add_child(body)
	var area := Area2D.new()
	area.name = "InteractionArea"
	var interact := CollisionShape2D.new()
	interact.name = "CollisionShape2D"
	interact.shape = CircleShape2D.new()
	area.add_child(interact)
	animal.add_child(area)
	var spawn := Marker2D.new()
	spawn.name = "ProductSpawnPoint"
	animal.add_child(spawn)
	animal.product_spawn_point = spawn
	animal._ready()
	animal._apply_private_collision_sizes()
	assert_true(animal.private_sprite_scale == 0.5, "%s private_sprite_scale should be 0.5" % label)
	assert_true(animal.private_collision_scale == collision_scale, "%s private_collision_scale should be %s" % [label, collision_scale])
	if body_radius >= 0.0:
		assert_true(is_equal_approx((body.shape as CircleShape2D).radius, body_radius), "%s body radius should be %s" % [label, body_radius])
	if interaction_radius >= 0.0:
		var shape := interact.shape as CircleShape2D
		assert_true(shape != null and is_equal_approx(shape.radius, interaction_radius), "%s interaction radius should be %s" % [label, interaction_radius])
	if label == "Cow":
		assert_true(animal.product_spawn_point != null and animal.product_spawn_point.position == product_point, "Cow product point should be (0, 24) * 0.8")
	animal.free()


func run_upgrade_station_hint_tests() -> void:
	print("\n[Upgrade Station Hint]")
	assert_true(
		PlayerHouse.upgrade_station_hint() == "房屋升级暂未开放",
		"升级站提示房屋升级暂未开放"
	)
	var house := PlayerHouse.new()
	assert_true(house.has_method("_on_upgrade_station_exited"), "PlayerHouse 有升级站离开处理")
	house.free()
	print("  Upgrade station hint: All tests completed")


class PickaxeWhiffFarm extends Node2D:
	var logic: Farm
	var calls: int = 0

	func get_facing_plot_coord(world_position: Vector2, facing: Vector2) -> Vector2i:
		return logic.get_facing_plot_coord(world_position, facing)

	func get_standing_plot_coord(world_position: Vector2) -> Vector2i:
		return logic.get_standing_plot_coord(world_position)

	func perform_farm_action(coord: Vector2i, tool_type: ToolManager.ToolType) -> Dictionary:
		calls += 1
		var result: Dictionary = logic.perform_farm_action(coord, tool_type)
		return result

class PickaxeSuppressedFarm extends Node2D:
	var logic: Farm

	func get_facing_plot_coord(world_position: Vector2, facing: Vector2) -> Vector2i:
		return logic.get_facing_plot_coord(world_position, facing)

	func get_standing_plot_coord(world_position: Vector2) -> Vector2i:
		return logic.get_standing_plot_coord(world_position)

	func perform_farm_action(coord: Vector2i, tool_type: ToolManager.ToolType) -> Dictionary:
		return {"success": false, "message": ""}

## 镐子挥空：田格和网格外都只扣一次 Pickaxe.energy_cost。
func run_pickaxe_whiff_stamina_tests() -> void:
	print("\n[Pickaxe Whiff Stamina]")
	var saved_stamina: float = StaminaManager.current_stamina
	var farm_snapshot: Dictionary = FarmState.get_save_state()
	var inv_snapshot: Dictionary = Inventory.save_state()
	var saved_state: int = GameManager.current_state
	var saved_active: bool = GameManager.is_game_active
	var saved_paused: bool = get_tree().paused
	var saved_player: Node2D = GameManager.player if is_instance_valid(GameManager.player) else null
	var plot := Vector2i(3, 3)
	var fixture: Dictionary = FarmState.get_save_state()
	var cells: Array = fixture.get("cells", [])
	for raw in cells:
		var cell: Dictionary = raw
		var coord := Vector2i(int(cell.get("x", -1)), int(cell.get("y", -1)))
		if coord != plot:
			continue
		cell["debris"] = ""
		cell["debris_hits"] = 0
		cell["state"] = FarmState.UNTILLED
		cell["crop"] = {}
	assert_true(FarmState.load_save_state(fixture), "镐子挥空夹具可以载入")
	assert_true(FarmState.get_debris(plot).is_empty(), "挥空那格没有杂物")

	var logic: Farm = Farm.new()
	var host := PickaxeWhiffFarm.new()
	host.logic = logic
	add_child(host)
	var player := (load("res://src/entities/player/Player.tscn") as PackedScene).instantiate() as Player
	host.add_child(player)
	player.tool_manager.equip_tool(ToolManager.ToolType.PICKAXE)
	var pickaxe: Pickaxe = player.tool_manager.tools.get(ToolManager.ToolType.PICKAXE) as Pickaxe
	var cost: int = pickaxe.energy_cost if pickaxe != null else 0
	assert_true(cost > 0, "镐子 energy_cost 大于 0")
	var origin: Vector2 = logic.PLOT_ORIGIN
	var spacing: float = logic.PLOT_SPACING
	var state_before: int = int(FarmState.get_cell(plot).get("state", -1))

	StaminaManager.set_stamina(40.0)
	player.global_position = origin + Vector2(plot + Vector2i(0, 1)) * spacing
	player.current_direction = player.Direction.UP
	player.velocity = Vector2.ZERO
	var before_plot: float = StaminaManager.current_stamina
	_unit_clear_toasts()
	player._use_tool_on_target()
	assert_true(
		host.calls == 1
			and is_equal_approx(StaminaManager.current_stamina, before_plot - float(cost))
			and not is_equal_approx(StaminaManager.current_stamina, before_plot - float(cost) * 2.0)
			and FarmState.get_debris(plot).is_empty()
			and int(FarmState.get_cell(plot).get("state", -1)) == state_before,
		"镐子在田格挥空只扣一次 energy_cost"
	)
	assert_true(_unit_toast_has("这里没有石头"), "镐子在田格挥空弹「这里没有石头」")
	assert_true(not _unit_toast_has("没打中"), "镐子在田格挥空不再叠一条「没打中」")
	assert_true(_unit_toast_count() == 1, "镐子在田格挥空只弹一条提示")

	StaminaManager.set_stamina(40.0)
	var calls_after_plot: int = host.calls
	player.global_position = origin + Vector2(-2, 3) * spacing
	player.current_direction = player.Direction.LEFT
	player.velocity = Vector2.ZERO
	var before_out: float = StaminaManager.current_stamina
	_unit_clear_toasts()
	player._use_tool_on_target()
	assert_true(
		host.calls == calls_after_plot
			and is_equal_approx(StaminaManager.current_stamina, before_out - float(cost))
			and not is_equal_approx(StaminaManager.current_stamina, before_out - float(cost) * 2.0),
		"镐子在网格外挥空只扣一次 energy_cost"
	)
	assert_true(_unit_toast_has("没打中"), "镐子在网格外挥空会弹「没打中」")

	StaminaManager.set_stamina(0.0)
	_unit_clear_toasts()
	player.global_position = origin + Vector2(-2, 3) * spacing
	player.current_direction = player.Direction.LEFT
	player.velocity = Vector2.ZERO
	player._use_tool_on_target()
	assert_true(not _unit_toast_has("没打中"), "体力不足时不弹没打中")

	var host2 := PickaxeSuppressedFarm.new()
	host2.logic = logic
	add_child(host2)
	var player2 := (load("res://src/entities/player/Player.tscn") as PackedScene).instantiate() as Player
	host2.add_child(player2)
	player2.tool_manager.equip_tool(ToolManager.ToolType.PICKAXE)
	StaminaManager.set_stamina(40.0)
	_unit_clear_toasts()
	player2.global_position = origin + Vector2(plot + Vector2i(0, 1)) * spacing
	player2.current_direction = player2.Direction.UP
	player2.velocity = Vector2.ZERO
	var before_empty: float = StaminaManager.current_stamina
	player2._use_tool_on_target()
	assert_true(
		is_equal_approx(StaminaManager.current_stamina, before_empty - float(cost)),
		"message 为空的田格挥空照扣体力"
	)
	assert_true(not _unit_toast_has("没打中"), "message 为空的田格挥空不弹没打中")
	assert_true(_unit_toast_count() == 0, "清石守卫窗口内田格挥空：照扣体力、不出任何提示（设计如此）")
	host2.free()

	# 矿洞没有农场节点：挥空仍弹「没打中」并扣一次体力。
	var mine_host := Node2D.new()
	add_child(mine_host)
	var player3 := (load("res://src/entities/player/Player.tscn") as PackedScene).instantiate() as Player
	mine_host.add_child(player3)
	player3.tool_manager.equip_tool(ToolManager.ToolType.PICKAXE)
	StaminaManager.set_stamina(40.0)
	_unit_clear_toasts()
	player3.global_position = Vector2(-5000, -5000)
	player3.current_direction = player3.Direction.DOWN
	player3.velocity = Vector2.ZERO
	var before_mine: float = StaminaManager.current_stamina
	player3._use_tool_on_target()
	assert_true(is_equal_approx(StaminaManager.current_stamina, before_mine - float(cost)), "矿洞挥空照扣一次 energy_cost")
	assert_true(_unit_toast_has("没打中") and not _unit_toast_has("这里没有石头"), "矿洞挥空照弹「没打中」")
	mine_host.free()

	_unit_clear_toasts()
	GameManager.player = saved_player if is_instance_valid(saved_player) else null
	host.free()
	logic.free()
	FarmState.load_save_state(farm_snapshot)
	Inventory.load_state(inv_snapshot)
	StaminaManager.set_stamina(saved_stamina)
	GameManager.current_state = saved_state
	GameManager.is_game_active = saved_active
	get_tree().paused = saved_paused
	print("  Pickaxe whiff stamina: All tests completed")

## 快捷栏格子是 Button。鼠标点选后不能抢键盘焦点，否则 Space（ui_accept）会再按下该格。
func run_hotbar_slot_focus_tests() -> void:
	print("\n[Hotbar Slot Focus]")
	var bar: HotkeyBar = HotkeyBar.new()
	add_child(bar)
	for index in range(HotkeyBar.HOTBAR_SIZE):
		var slot_name: String = "Slot_%d" % index
		var slot: Button = bar.find_child(slot_name, true, false) as Button
		assert_true(
			slot != null and slot.focus_mode == Control.FOCUS_NONE,
			"快捷栏 %s 不抢键盘焦点" % slot_name
		)
	bar.queue_free()
	print("  Hotbar slot focus: All tests completed")

func run_hotbar_tab_skip_tests() -> void:
	print("\n[Hotbar Tab Skip]")
	var backups: Array[Dictionary] = []
	var selected_backup: int = Inventory.get_selected_hotbar_index()
	for index in range(HotkeyBar.HOTBAR_SIZE):
		var data: Variant = Inventory.get_slot(index)
		var item_id: String = ""
		var quantity: int = 0
		if data:
			item_id = str(data.item_id)
			quantity = int(data.quantity)
		backups.append({"item_id": item_id, "quantity": quantity})
	for index in range(HotkeyBar.HOTBAR_SIZE):
		Inventory.set_slot(index, "", 0)
	Inventory.set_slot(0, "turnip_seed", 1)
	Inventory.set_slot(3, "turnip", 1)
	var bar: HotkeyBar = HotkeyBar.new()
	add_child(bar)
	assert_true(bar.next_occupied_hotbar_index(0) == 3, "只有 0 和 3 有物品时从 0 跳到 3")
	assert_true(bar.next_occupied_hotbar_index(3) == 0, "只有 0 和 3 有物品时从 3 回到 0")
	for index in range(HotkeyBar.HOTBAR_SIZE):
		Inventory.set_slot(index, "", 0)
	Inventory.set_slot(3, "turnip", 1)
	Inventory.set_selected_hotbar_index(3)
	assert_true(
		Inventory.get_selected_hotbar_index() == 3 and bar.next_occupied_hotbar_index(3) == 3,
		"只有 3 号格有物品且选中 3 时下一格仍是 3"
	)
	for index in range(HotkeyBar.HOTBAR_SIZE):
		Inventory.set_slot(index, "", 0)
	assert_true(bar.next_occupied_hotbar_index(0) == -1, "快捷栏全空时下一格是 -1")
	var empty_selected: int = Inventory.get_selected_hotbar_index()
	var empty_tab: InputEventAction = InputEventAction.new()
	empty_tab.action = "hotbar_next"
	empty_tab.pressed = true
	bar._input(empty_tab)
	assert_true(Inventory.get_selected_hotbar_index() == empty_selected, "快捷栏全空时 Tab 不改变选中格")
	for index in range(HotkeyBar.HOTBAR_SIZE):
		var entry: Dictionary = backups[index]
		Inventory.set_slot(index, str(entry["item_id"]), int(entry["quantity"]))
	Inventory.set_selected_hotbar_index(selected_backup)
	bar.queue_free()
	print("  Hotbar tab skip: All tests completed")

## 东边土路石子 (1200, 300) 只显示，不挡路。
func run_road_pebble_no_collision_tests() -> void:
	print("\n[Road Pebble]")
	var decor_script: GDScript = load("res://src/world/objects/FarmMapDecor.gd")
	var placements: Array = decor_script.EDGE_PLACEMENTS
	var found_pebble := false
	var pebble_radius_ok := false
	var stray_radius := 0
	for raw in placements:
		var entry: Dictionary = raw
		var pos: Vector2 = entry["pos"]
		if pos == Vector2(1200, 300):
			found_pebble = true
			pebble_radius_ok = entry.has("radius") and is_equal_approx(float(entry["radius"]), 0.0)
		elif entry.has("radius"):
			stray_radius += 1
	assert_true(found_pebble and pebble_radius_ok, "EDGE_PLACEMENTS (1200, 300) radius is 0.0")
	assert_true(stray_radius == 0, "other EDGE_PLACEMENTS entries have no radius key")
	var decor: Node2D = decor_script.new() as Node2D
	add_child(decor)
	var pebble: Node = decor.get_node_or_null("edge_rock_1200_300")
	var pebble_shapes: int = 0
	if pebble != null:
		for child in pebble.get_children():
			if child is CollisionShape2D:
				pebble_shapes += 1
	assert_true(pebble != null and pebble_shapes == 0, "edge_rock_1200_300 exists and has no CollisionShape2D")
	var bush: Node = decor.get_node_or_null("edge_bush_520_500")
	var bush_shapes: int = 0
	if bush != null:
		for child in bush.get_children():
			if child is CollisionShape2D:
				bush_shapes += 1
	assert_true(bush != null and bush_shapes > 0, "edge_bush_520_500 still has collision")
	decor.free()
	print("  Road pebble: All tests completed")

class _FacingStub extends Node2D:
	var dir := Vector2.ZERO
	func _get_direction_vector() -> Vector2:
		return dir


func run_bed_zone_sides_tests() -> void:
	print("\n--- Bed Zone Sides Tests ---")
	var saved_player = GameManager.player
	var house := (load("res://src/world/maps/PlayerHouse.tscn") as PackedScene).instantiate() as PlayerHouse
	add_child(house)
	var bed: Rect2 = house._bed_rect()
	var zone_node := house.interaction_zones.get_node("BedZone/CollisionShape2D") as CollisionShape2D
	var zone_shape := zone_node.shape as RectangleShape2D
	var zone := Rect2(zone_node.global_position - zone_shape.size * 0.5, zone_shape.size)
	var mid_y: float = bed.get_center().y
	var left := Vector2(bed.position.x - 20.0, mid_y)
	var right := Vector2(bed.end.x + 20.0, mid_y)
	var foot := Vector2(bed.get_center().x, bed.end.y + 20.0)
	var head := Vector2(bed.get_center().x, bed.position.y - 20.0)
	assert_true(bed.size != Vector2.ZERO, "能取到床碰撞矩形")
	assert_true(zone.has_point(left) and zone.has_point(right) and zone.has_point(foot), "床左、右、床尾都在睡觉区内")
	assert_true(not zone.has_point(head), "床头上方不在睡觉区")
	assert_true(not zone.has_point(house.exit_area.global_position), "门口不在睡觉区")
	var up := house.interaction_zones.get_node_or_null("UpgradeStation") as Node2D
	assert_true(up == null or not zone.has_point(up.global_position), "睡觉区不覆盖升级站")
	var stub := _FacingStub.new()
	house.add_child(stub)
	stub.global_position = left
	stub.dir = Vector2.RIGHT
	var left_ok: bool = house._player_faces_bed(stub)
	stub.dir = Vector2.LEFT
	var left_away: bool = house._player_faces_bed(stub)
	stub.global_position = right
	stub.dir = Vector2.LEFT
	var right_ok: bool = house._player_faces_bed(stub)
	stub.global_position = foot
	stub.dir = Vector2.UP
	var foot_ok: bool = house._player_faces_bed(stub)
	stub.dir = Vector2.DOWN
	var foot_away: bool = house._player_faces_bed(stub)
	assert_true(left_ok and right_ok and foot_ok, "左/右/床尾面朝床判定为可睡")
	assert_true(not left_away and not foot_away, "背对床不触发睡觉")
	house.queue_free()
	GameManager.player = saved_player

func run_tool_null_target_tests() -> void:
	print("\n--- Tool Null Target Tests ---")
	var pickaxe := (load("res://src/entities/tools/Pickaxe.tscn") as PackedScene).instantiate()
	var hoe := (load("res://src/entities/tools/Hoe.tscn") as PackedScene).instantiate()
	add_child(pickaxe)
	add_child(hoe)
	var p_ok: bool = pickaxe.call("use", null)
	var h_ok: bool = hoe.call("use", null)
	assert_true(not p_ok and not bool(pickaxe.get("is_mining")), "镐子挥空返回 false 且不进入挖掘状态")
	assert_true(not h_ok and not bool(hoe.get("is_using")), "锄头挥空返回 false 且不进入使用状态")
	pickaxe.queue_free()
	hoe.queue_free()

func run_shop_dirt_path_charge_tests() -> void:
	print("\n[Dirt Path Charge]")
	var shop = load("res://src/core/economy/ShopSystem.gd").new()
	add_child(shop)
	var saved_time := TimeManager.current_time
	TimeManager.current_time = 10.0
	var opened = shop.open_shop("seed_shop")
	var money = shop._get_money_system()
	var inventory = shop._get_inventory()
	var original_money: int = int(money.get_money())
	money.set_money(500)
	var original_count: int = int(inventory.get_item_count("dirt_path"))
	var unit: int = int(shop.calculate_buy_price("dirt_path", 1))
	var total4: int = int(shop.calculate_buy_price("dirt_path", 4))
	var bought: bool = bool(shop.buy_item("dirt_path", 4))
	var spent: int = 500 - int(money.get_money())
	assert_true(bool(opened) and bought and unit == 5 and total4 == unit * 4 and spent == total4, "土路买 4 个：单价×4 = 合计 = 实际扣款")
	var extra: int = int(inventory.get_item_count("dirt_path")) - original_count
	if extra > 0:
		inventory.remove_item("dirt_path", extra)
	money.set_money(original_money)
	shop.close_shop()
	TimeManager.current_time = saved_time
	remove_child(shop)
	shop.free()

func run_shop_ui_highlight_status_tests() -> void:
	print("\n[Shop UI Highlight/Status]")
	var saved_time: float = TimeManager.current_time
	var saved_day: int = TimeManager.current_day
	var saved_season: int = TimeManager.current_season
	var money_before: int = MoneySystem.get_money()
	var inv_snapshot: Dictionary = Inventory.save_state()
	TimeManager.current_time = 10.0
	TimeManager.current_day = 10
	TimeManager.current_season = 0
	var shop: ShopUI = ShopUI.new()
	add_child(shop)
	shop.shop_system.disconnect("shop_opened", shop._on_shop_opened)
	var shop_open: bool = bool(shop.shop_system.call("is_shop_open", "seed_shop"))
	if shop_open:
		shop.open("seed_shop")
		shop.set_mode(ShopUI.UIMode.BUY)
	var enough: bool = shop._item_buttons.size() >= 2
	var focus_ok: bool = false
	if enough:
		var second: Button = shop._item_buttons[1]
		shop._select_item(str(second.get_meta("shop_item_id", "")))
		var owner: Control = shop.get_viewport().gui_get_focus_owner()
		focus_ok = owner == second and owner != shop._item_buttons[0]
	assert_true(shop_open and enough and focus_ok, "商店选中第二件后焦点跟到第二件，第一件不再高亮")
	shop.show_message("购买成功：测试 ×1（1 金）")
	shop.set_mode(ShopUI.UIMode.SELL)
	assert_true(str(shop._status.text) == "" and shop._status.modulate == Color.WHITE, "切到出售页时清掉上一笔购买成功提示")
	remove_child(shop)
	shop.free()
	Inventory.load_state(inv_snapshot)
	MoneySystem.set_money(money_before)
	TimeManager.current_time = saved_time
	TimeManager.current_day = saved_day
	TimeManager.current_season = saved_season

func run_bed_prompt_facing_tests() -> void:
	print("\n--- Bed Prompt Facing Tests ---")
	var saved_player = GameManager.player
	var house := (load("res://src/world/maps/PlayerHouse.tscn") as PackedScene).instantiate() as PlayerHouse
	add_child(house)
	var bed: Rect2 = house._bed_rect()
	var left := Vector2(bed.position.x - 20.0, bed.get_center().y)
	var stub := _FacingStub.new()
	house.add_child(stub)
	stub.global_position = left
	house._in_bed_zone = true
	stub.dir = Vector2.RIGHT
	var facing_shown: bool = house._bed_prompt_available(stub)
	stub.dir = Vector2.LEFT
	var away_shown: bool = house._bed_prompt_available(stub)
	house._in_bed_zone = false
	stub.dir = Vector2.RIGHT
	var outside_shown: bool = house._bed_prompt_available(stub)
	assert_true(facing_shown, "在睡觉区且面朝床时显示睡觉气泡")
	assert_true(not away_shown, "背对床时不显示睡觉气泡")
	assert_true(not outside_shown, "不在睡觉区时不显示睡觉气泡")
	house.queue_free()
	GameManager.player = saved_player

func run_target_highlight_tests() -> void:
	print("\n--- Target Highlight Tests ---")
	var farm := Farm.new()
	var origin := Vector2(640, 400)
	var spacing := 64.0
	var center := origin + Vector2(5, 3) * spacing
	var down: Vector2i = farm.get_facing_plot_coord(center, Vector2(0, 1))
	var up: Vector2i = farm.get_facing_plot_coord(center, Vector2(0, -1))
	var right: Vector2i = farm.get_facing_plot_coord(center, Vector2(1, 0))
	var left: Vector2i = farm.get_facing_plot_coord(center, Vector2(-1, 0))
	assert_true(down == Vector2i(5, 4), "站在格 (5,3) 中心朝下，落点是 (5,4)")
	assert_true(up == Vector2i(5, 2), "站在格 (5,3) 中心朝上，落点是 (5,2)")
	assert_true(right == Vector2i(6, 3), "站在格 (5,3) 中心朝右，落点是 (6,3)")
	assert_true(left == Vector2i(4, 3), "站在格 (5,3) 中心朝左，落点是 (4,3)")
	var y3 := origin.y + 3.0 * spacing
	var x5 := origin.x + 5.0 * spacing
	var east_near: Vector2i = farm.get_facing_plot_coord(Vector2(x5 + 31.9, y3), Vector2(0, 1))
	var west_near: Vector2i = farm.get_facing_plot_coord(Vector2(x5 - 31.9, y3), Vector2(0, 1))
	var east_far: Vector2i = farm.get_facing_plot_coord(Vector2(x5 + 32.1, y3), Vector2(0, 1))
	var east_edge: Vector2i = farm.get_facing_plot_coord(Vector2(x5 + 32.0, y3), Vector2(0, 1))
	assert_true(east_near == Vector2i(5, 4), "格 5 中心偏东 31.9 朝下，落点仍是 (5,4)")
	assert_true(west_near == Vector2i(5, 4), "格 5 中心偏西 31.9 朝下，落点仍是 (5,4)")
	assert_true(east_far == Vector2i(6, 4), "格 5 中心偏东 32.1 朝下，落点是 (6,4)")
	assert_true(east_edge.y == 4 and (east_edge.x == 5 or east_edge.x == 6), "格 5 中心恰好偏东 32 朝下，落在 (5,4) 或 (6,4)")
	var south_near: Vector2i = farm.get_facing_plot_coord(Vector2(x5, y3 + 31.9), Vector2(1, 0))
	var north_near: Vector2i = farm.get_facing_plot_coord(Vector2(x5, y3 - 31.9), Vector2(1, 0))
	var south_far: Vector2i = farm.get_facing_plot_coord(Vector2(x5, y3 + 32.1), Vector2(1, 0))
	assert_true(south_near.y == 3, "格 3 中心偏南 31.9 朝右，落点 y 是 3")
	assert_true(north_near.y == 3, "格 3 中心偏北 31.9 朝右，落点 y 是 3")
	assert_true(south_far.y == 4, "格 3 中心偏南 32.1 朝右，落点 y 是 4")
	var corner := origin + Vector2(0, 0) * spacing
	var out_left: Vector2i = farm.get_facing_plot_coord(corner, Vector2(-1, 0))
	var out_up: Vector2i = farm.get_facing_plot_coord(corner, Vector2(0, -1))
	assert_true(out_left == Vector2i(-1, -1), "站在格 (0,0) 朝左，目标在田外")
	assert_true(out_up == Vector2i(-1, -1), "站在格 (0,0) 朝上，目标在田外")
	var cell := TargetHighlight.cell_center(Vector2(640, 400), 64.0, Vector2i(5, 4))
	assert_true(cell == Vector2(960, 656), "格子中心等于原点加坐标乘间距")
	var mark := TargetHighlight.new()
	mark.show_cell(Vector2(10, 20), 64.0)
	assert_true(mark.visible, "show_cell 后高亮可见")
	assert_true(mark.global_position == Vector2(10, 20), "show_cell 把高亮放在给定中心")
	mark.hide_cell()
	assert_true(not mark.visible, "hide_cell 后高亮不可见")
	mark.free()
	farm.free()


func run_ore_hint_facing_tests() -> void:
	print("\n[Ore Hint Facing]")
	assert_true(not Ore.hint_reach_facing(Vector2(0, 60), Vector2.DOWN, 32.0), "站在矿石南边 60 处朝下：气泡不亮，对应实测白挥")
	assert_true(Ore.hint_reach_facing(Vector2(0, 60), Vector2.UP, 32.0), "站在矿石南边 60 处朝上：面向点落进感应区，气泡亮")
	assert_true(Ore.hint_reach_facing(Vector2(0, 38), Vector2.UP, 32.0), "站在矿石南边 38 处朝上：气泡亮")
	assert_true(not Ore.hint_reach_facing(Vector2(0, 38), Vector2.DOWN, 32.0), "站在矿石南边 38 处朝下：面向点在感应区外，气泡不亮")
	assert_true(Ore.hint_reach_facing(Vector2(0, -60), Vector2.DOWN, 32.0), "站在矿石北边 60 处朝下：气泡亮")
	assert_true(not Ore.hint_reach_facing(Vector2(0, -60), Vector2.UP, 32.0), "站在矿石北边 60 处朝上：气泡不亮")
	assert_true(Ore.hint_reach_facing(Vector2(-60, 0), Vector2.RIGHT, 32.0), "站在矿石西边 60 处朝右：气泡亮")
	assert_true(not Ore.hint_reach_facing(Vector2(-60, 0), Vector2.LEFT, 32.0), "站在矿石西边 60 处朝左：气泡不亮")
	assert_true(Ore.hint_reach_facing(Vector2(60, 0), Vector2.LEFT, 32.0), "站在矿石东边 60 处朝左：气泡亮")
	assert_true(not Ore.hint_reach_facing(Vector2(60, 0), Vector2.RIGHT, 32.0), "站在矿石东边 60 处朝右：气泡不亮")
	assert_true(not Ore.hint_reach_facing(Vector2(0, 100), Vector2.UP, 32.0), "站在矿石南边 100 处朝上：超出十字形范围，气泡不亮")
	assert_true(Ore.hint_reach_facing(Vector2(0, 0), Vector2.DOWN, 32.0), "站在矿石中心朝下：气泡亮")
	assert_true(Ore.hint_reach_facing(Vector2(0, 0), Vector2.UP, 32.0), "站在矿石中心朝上：气泡亮")
	assert_true(Ore.hint_reach_facing(Vector2(0, 0), Vector2.LEFT, 32.0), "站在矿石中心朝左：气泡亮")
	assert_true(Ore.hint_reach_facing(Vector2(0, 0), Vector2.RIGHT, 32.0), "站在矿石中心朝右：气泡亮")
	assert_true(Ore.hint_reach_facing(Vector2(50, 0), Vector2.LEFT, 32.0), "十字形水平带内站在东边 50 处朝左：面向点 x=18 落进感应区，气泡亮")
	print("  Ore hint facing: All tests completed")

func _beach_draw_bush_rects() -> Array[Rect2]:
	# 直接用 IllustratedMapBackdrop.beach_bush_rects()，不再抄一份。
	return IllustratedMapBackdrop.beach_bush_rects()

func run_beach_bush_gap_tests() -> void:
	print("\n--- Beach Bush Gap Tests ---")
	var packed: PackedScene = load("res://src/world/maps/Beach.tscn") as PackedScene
	var beach: Node2D = packed.instantiate() as Node2D
	var row: Node = beach.get_node_or_null("BushRow")
	assert_true(row != null and row.get_node_or_null("BushW72") == null, "BushRow 下没有 BushW72")
	var in_gap: bool = false
	if row != null:
		for child in row.get_children():
			var body: StaticBody2D = child as StaticBody2D
			if body == null:
				continue
			var shape_node: CollisionShape2D = body.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if shape_node == null:
				continue
			var center_x: float = shape_node.position.x
			var walker: Node = body
			while walker != null and walker != beach:
				var walker_2d: Node2D = walker as Node2D
				if walker_2d != null:
					center_x += walker_2d.position.x
				walker = walker.get_parent()
			if center_x >= -136.0 and center_x <= 184.0:
				in_gap = true
	assert_true(not in_gap, "灌木碰撞体中心 x 不落在 [-136, 184]")
	assert_true(row != null and row.get_node_or_null("BushW168") != null, "BushW168 仍在缺口西侧")
	assert_true(row != null and row.get_node_or_null("BushE120") == null, "BushE120 已经不存在")
	assert_true(row != null and row.get_node_or_null("BushE216") != null, "BushE216 仍在缺口东侧")
	assert_true(beach.get_node_or_null("ExitToVillage") != null, "ExitToVillage 存在")
	# BUGS.md:1615：缺口里也不能画灌木精灵（只看背景灌木，碰撞体上面已查）。
	var gap_left: float = -140.0  # BushW168 碰撞右缘
	var gap_right: float = 188.0  # BushE216 碰撞左缘
	var drawn_in_gap: bool = false
	for drawn in _beach_draw_bush_rects():
		# 两侧灌木精灵 64 宽、碰撞 56 宽，边缘各宽出 4px 是同一丛，按中心判断。
		var drawn_cx: float = drawn.get_center().x
		if drawn_cx > gap_left and drawn_cx < gap_right:
			drawn_in_gap = true
	assert_true(not drawn_in_gap, "出口缺口 x∈(-140, 188) 内没有灌木精灵")
	beach.free()
	print("  Beach bush gap: All tests completed")

func run_beach_spawn_tests() -> void:
	print("\n--- Beach Spawn Tests ---")
	var packed: PackedScene = load("res://src/world/maps/Beach.tscn") as PackedScene
	var beach: Node2D = packed.instantiate() as Node2D
	var spawn: Node2D = beach.get_node_or_null("BeachMap/Markers/PlayerSpawn") as Node2D
	assert_true(spawn != null, "PlayerSpawn 存在")
	var local_pos: Vector2 = Vector2.ZERO
	if spawn != null:
		local_pos = spawn.position
		var walker: Node = spawn.get_parent()
		while walker != null and walker != beach:
			var walker_2d: Node2D = walker as Node2D
			if walker_2d != null:
				local_pos += walker_2d.position
			walker = walker.get_parent()
	assert_true(local_pos == Vector2(120, 28), "出生点局部坐标是 (120, 28)")
	var half_w: float = 14.0
	var body_rect: Rect2 = Rect2(local_pos.x - 24.0, local_pos.y - 90.0, 48.0, 90.0)
	var sign: Node2D = beach.get_node_or_null("VillagePathSign") as Node2D
	assert_true(sign != null, "VillagePathSign 存在")
	if sign != null:
		var board: ColorRect = sign.get_node_or_null("Board") as ColorRect
		var post: ColorRect = sign.get_node_or_null("Post") as ColorRect
		assert_true(board != null, "VillagePathSign Board 存在")
		assert_true(post != null, "VillagePathSign Post 存在")
		if board != null:
			var board_pos: Vector2 = sign.position + Vector2(board.offset_left, board.offset_top)
			var board_size: Vector2 = Vector2(board.offset_right - board.offset_left, board.offset_bottom - board.offset_top)
			var board_rect: Rect2 = Rect2(board_pos, board_size)
			assert_true(not body_rect.intersects(board_rect), "人物框不与 VillagePathSign Board 相交")
		if post != null:
			var post_pos: Vector2 = sign.position + Vector2(post.offset_left, post.offset_top)
			var post_size: Vector2 = Vector2(post.offset_right - post.offset_left, post.offset_bottom - post.offset_top)
			var post_rect: Rect2 = Rect2(post_pos, post_size)
			assert_true(not body_rect.intersects(post_rect), "人物框不与 VillagePathSign Post 相交")
	var backdrop_bushes: Array[Rect2] = _beach_draw_bush_rects()
	var drawn_hit: bool = false
	for drawn_index in backdrop_bushes.size():
		var drawn_rect: Rect2 = backdrop_bushes[drawn_index]
		if body_rect.intersects(drawn_rect):
			drawn_hit = true
	assert_true(backdrop_bushes.size() > 0 and not drawn_hit, "人物框不与每一丛背景灌木矩形相交")
	var exit_area: Area2D = beach.get_node_or_null("ExitToVillage") as Area2D
	assert_true(exit_area != null, "ExitToVillage 存在")
	if exit_area != null:
		var exit_shape_node: CollisionShape2D = exit_area.get_node_or_null("CollisionShape2D") as CollisionShape2D
		assert_true(exit_shape_node != null, "ExitToVillage 碰撞形状存在")
		if exit_shape_node != null:
			var exit_shape: RectangleShape2D = exit_shape_node.shape as RectangleShape2D
			assert_true(exit_shape != null, "ExitToVillage 碰撞是矩形")
			if exit_shape != null:
				var exit_center: Vector2 = exit_area.position + exit_shape_node.position
				var exit_half_x: float = exit_shape.size.x * 0.5
				assert_true(local_pos.x >= exit_center.x - exit_half_x and local_pos.x <= exit_center.x + exit_half_x, "落点 x 落在 ExitToVillage 碰撞的 x 范围内")
	var lane: Rect2 = Rect2(local_pos.x - half_w, -176.0, half_w * 2.0, local_pos.y - (-176.0))
	var lane_blocked: bool = false
	var bush_row: Node = beach.get_node_or_null("BushRow")
	assert_true(bush_row != null, "BushRow 存在")
	if bush_row != null:
		for bush_child in bush_row.get_children():
			var bush_body: StaticBody2D = bush_child as StaticBody2D
			if bush_body == null:
				continue
			var bush_shape_node: CollisionShape2D = bush_body.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if bush_shape_node == null:
				continue
			var bush_rect_shape: RectangleShape2D = bush_shape_node.shape as RectangleShape2D
			if bush_rect_shape == null:
				continue
			var bush_center: Vector2 = bush_shape_node.position
			var bush_walker: Node = bush_body
			while bush_walker != null and bush_walker != beach:
				var bush_walker_2d: Node2D = bush_walker as Node2D
				if bush_walker_2d != null:
					bush_center += bush_walker_2d.position
				bush_walker = bush_walker.get_parent()
			var solid_rect: Rect2 = Rect2(bush_center - bush_rect_shape.size * 0.5, bush_rect_shape.size)
			if lane.intersects(solid_rect):
				lane_blocked = true
	assert_true(not lane_blocked, "落点到出口的竖条（x 从 120-14 到 120+14，y 从 -176 到 28）不与 BushRow 碰撞矩形相交")
	var spots: Node = beach.get_node_or_null("FishingSpots")
	assert_true(spots != null, "FishingSpots 存在")
	var spot_count: int = 0
	if spots != null:
		for child in spots.get_children():
			var area: Area2D = child as Area2D
			if area == null:
				continue
			var shape_node: CollisionShape2D = area.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if shape_node == null:
				continue
			var circle: CircleShape2D = shape_node.shape as CircleShape2D
			if circle == null:
				continue
			var spot_pos: Vector2 = area.position + shape_node.position
			var parent: Node = area.get_parent()
			while parent != null and parent != beach:
				var parent_2d: Node2D = parent as Node2D
				if parent_2d != null:
					spot_pos += parent_2d.position
				parent = parent.get_parent()
			spot_count += 1
			var dist: float = local_pos.distance_to(spot_pos)
			assert_true(dist > circle.radius + half_w, "出生点离 %s 大于半径加半宽" % area.name)
	assert_true(spot_count == 3, "三个钓鱼点都量过距离")
	beach.free()
	print("  Beach spawn: All tests completed")

## 老渔夫杰克每个海滩站位的交互框（再往外放一个人身 64px）都不能盖住海滩落点的人物脚框。
func run_beach_jack_spawn_tests() -> void:
	print("\n--- Beach Jack Spawn Tests ---")
	var packed: PackedScene = load("res://src/world/maps/Beach.tscn") as PackedScene
	var beach: Node2D = packed.instantiate() as Node2D
	var spawn: Node2D = beach.get_node_or_null("BeachMap/Markers/PlayerSpawn") as Node2D
	assert_true(spawn != null, "PlayerSpawn 存在")
	var spawn_pos: Vector2 = Vector2.ZERO
	if spawn != null:
		spawn_pos = spawn.position
		var walker: Node = spawn.get_parent()
		while walker != null and walker != beach:
			var walker_2d: Node2D = walker as Node2D
			if walker_2d != null:
				spawn_pos += walker_2d.position
			walker = walker.get_parent()
	beach.free()
	var player_packed: PackedScene = load("res://src/entities/player/Player.tscn") as PackedScene
	var player: Node2D = player_packed.instantiate() as Node2D
	var player_shape_node: CollisionShape2D = player.get_node_or_null("CollisionShape2D") as CollisionShape2D
	var player_shape: RectangleShape2D = player_shape_node.shape as RectangleShape2D if player_shape_node != null else null
	assert_true(player_shape != null, "玩家脚框是矩形")
	var feet: Rect2 = Rect2()
	if player_shape != null:
		feet = Rect2(spawn_pos + player_shape_node.position - player_shape.size * 0.5, player_shape.size)
	player.free()
	var npc_packed: PackedScene = load("res://src/entities/npc/NPC.tscn") as PackedScene
	var npc: Node2D = npc_packed.instantiate() as Node2D
	var area_shape_node: CollisionShape2D = npc.get_node_or_null("InteractionArea/CollisionShape2D") as CollisionShape2D
	var area_shape: RectangleShape2D = area_shape_node.shape as RectangleShape2D if area_shape_node != null else null
	assert_true(area_shape != null, "NPC 交互框是矩形")
	var area_size: Vector2 = area_shape.size if area_shape != null else Vector2(128, 128)
	var area_offset: Vector2 = area_shape_node.position if area_shape_node != null else Vector2.ZERO
	npc.free()
	var file := FileAccess.open("res://data/npcs.json", FileAccess.READ)
	assert_true(file != null, "npcs.json 可读")
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	var schedule: Array = []
	if parsed is Dictionary:
		for raw_npc in (parsed as Dictionary).get("npcs", []):
			if raw_npc is Dictionary and str((raw_npc as Dictionary).get("id", "")) == "fisherman_old_jack":
				schedule = (raw_npc as Dictionary).get("schedule", [])
	assert_true(not schedule.is_empty(), "杰克有日程")
	var body_margin: float = 64.0
	var bush_rects: Array[Rect2] = _beach_draw_bush_rects()
	for raw_entry in schedule:
		if not raw_entry is Dictionary:
			continue
		var entry: Dictionary = raw_entry
		var pos_data: Dictionary = entry.get("location_position", {})
		var jack_pos: Vector2 = Vector2(float(pos_data.get("x", 0.0)), float(pos_data.get("y", 0.0)))
		var label: String = "%s %.0f-%.0f 点" % [str(entry.get("location_id", "")), float(entry.get("start_time", 0.0)), float(entry.get("end_time", 0.0))]
		var reach: Rect2 = Rect2(jack_pos + area_offset - area_size * 0.5, area_size).grow(body_margin)
		assert_true(not reach.intersects(feet), "杰克 %s 的交互框外加一个人身不盖住海滩落点" % label)
		var jack_body: Rect2 = Rect2(jack_pos - Vector2(12, 12), Vector2(24, 24))
		var in_bush: bool = false
		for bush_rect in bush_rects:
			if jack_body.intersects(bush_rect):
				in_bush = true
		assert_true(not in_bush, "杰克 %s 不站进灌木" % label)
		assert_true(jack_body.end.y < 80.0, "杰克 %s 不站进水里（水面从 y=80 开始）" % label)
	print("  Beach Jack spawn: All tests completed")

func run_village_beach_arrival_tests() -> void:
	print("\n--- Village Beach Arrival Tests ---")
	var spawn: Vector2 = Village.FROM_BEACH_SPAWN
	var packed: PackedScene = load("res://src/world/maps/Village.tscn") as PackedScene
	var village: Node2D = packed.instantiate() as Node2D
	assert_true(village != null, "Village 场景可实例化")
	if village == null:
		print("  Village beach arrival: aborted")
		return
	var area: Area2D = village.get_node_or_null("TransitionAreas/ToBeachArea") as Area2D
	assert_true(area != null, "ToBeachArea 存在")
	var half_w: float = 14.0
	if area != null:
		var board: ColorRect = area.get_node_or_null("BeachSignBoard") as ColorRect
		var post: ColorRect = area.get_node_or_null("BeachSignPost") as ColorRect
		assert_true(board != null, "BeachSignBoard 存在")
		assert_true(post != null, "BeachSignPost 存在")
		if board != null:
			var board_left: float = area.position.x + board.offset_left - half_w
			var board_right: float = area.position.x + board.offset_right + half_w
			var board_top: float = area.position.y + board.offset_top
			var board_bottom: float = area.position.y + board.offset_bottom
			var inside_board: bool = spawn.x >= board_left and spawn.x <= board_right and spawn.y >= board_top and spawn.y <= board_bottom
			assert_true(not inside_board, "from_beach 落点不在 BeachSignBoard 内（左右各加半宽 14）")
		if post != null:
			var post_left: float = area.position.x + post.offset_left - half_w
			var post_right: float = area.position.x + post.offset_right + half_w
			var post_top: float = area.position.y + post.offset_top
			var post_bottom: float = area.position.y + post.offset_bottom
			var inside_post: bool = spawn.x >= post_left and spawn.x <= post_right and spawn.y >= post_top and spawn.y <= post_bottom
			assert_true(not inside_post, "from_beach 落点不在 BeachSignPost 内（左右各加半宽 14）")
		var shape_node: CollisionShape2D = area.get_node_or_null("CollisionShape2D") as CollisionShape2D
		assert_true(shape_node != null, "ToBeachArea 碰撞形状存在")
		if shape_node != null:
			var rect_shape: RectangleShape2D = shape_node.shape as RectangleShape2D
			assert_true(rect_shape != null, "ToBeachArea 碰撞是矩形")
			if rect_shape != null:
				var center: Vector2 = area.position + shape_node.position
				var half_size: Vector2 = rect_shape.size * 0.5
				var exit_left: float = center.x - half_size.x
				var exit_right: float = center.x + half_size.x
				var exit_top: float = center.y - half_size.y
				var exit_bottom: float = center.y + half_size.y
				var inside_exit: bool = spawn.x >= exit_left and spawn.x <= exit_right and spawn.y >= exit_top and spawn.y <= exit_bottom
				assert_true(not inside_exit, "from_beach 落点在 ToBeachArea 碰撞矩形之外")
	village.free()
	print("  Village beach arrival: All tests completed")

func run_village_house_door_tests() -> void:
	print("\n--- Village House Door Tests ---")
	assert_true(Village.house_door_should_enter(true, false), "house_door_should_enter(true, false) 为 true")
	assert_true(not Village.house_door_should_enter(false, false), "playing=false 时不进屋")
	assert_true(not Village.house_door_should_enter(true, true), "transitioning=true 时不进屋")
	assert_true(not Village.house_door_should_enter(false, true), "playing=false 且 transitioning=true 时不进屋")
	assert_true(str(Village.EXIT_SIGNS["ToPlayerHouseArea"]) == "⌂ 住家 [空格/E]", "门牌 EXIT_SIGNS[ToPlayerHouseArea] 是 ⌂ 住家 [空格/E]")
	var packed: PackedScene = load("res://src/world/maps/Village.tscn") as PackedScene
	var village: Village = packed.instantiate() as Village
	assert_true(village != null, "Village 场景可实例化")
	if village == null:
		print("  Village house door: aborted")
		return
	village._connect_transition_areas()
	var area: Area2D = village.get_node_or_null("TransitionAreas/ToPlayerHouseArea") as Area2D
	assert_true(area != null, "ToPlayerHouseArea 存在")
	if area != null:
		var transition_cb: Callable = village._on_transition_body_entered
		var linked_transition: bool = area.body_entered.is_connected(transition_cb) or area.body_entered.is_connected(transition_cb.bind("ToPlayerHouseArea"))
		for conn_value in area.body_entered.get_connections():
			var conn: Dictionary = conn_value as Dictionary
			var cb: Callable = conn.get("callable", Callable()) as Callable
			if cb.is_valid() and str(cb.get_method()) == "_on_transition_body_entered":
				linked_transition = true
		assert_true(area.body_entered.get_connections().size() > 0 and not linked_transition, "ToPlayerHouseArea 的 body_entered 没有连到 _on_transition_body_entered")
		var sign: Label = area.get_node_or_null("ExitSign") as Label
		assert_true(sign != null and sign.text == "⌂ 住家 [空格/E]", "实例化后 ExitSign.text 是 ⌂ 住家 [空格/E]")
		var shape_node: CollisionShape2D = area.get_node_or_null("CollisionShape2D") as CollisionShape2D
		assert_true(shape_node != null, "ToPlayerHouseArea 碰撞形状存在")
		if shape_node != null:
			var rect_shape: RectangleShape2D = shape_node.shape as RectangleShape2D
			assert_true(rect_shape != null, "ToPlayerHouseArea 碰撞是矩形")
			if rect_shape != null:
				var spawn: Vector2 = Vector2(470, 575)
				var center: Vector2 = area.position + shape_node.position
				var half_size: Vector2 = rect_shape.size * 0.5
				var exit_left: float = center.x - half_size.x
				var exit_right: float = center.x + half_size.x
				var exit_top: float = center.y - half_size.y
				var exit_bottom: float = center.y + half_size.y
				var inside_exit: bool = spawn.x >= exit_left and spawn.x <= exit_right and spawn.y >= exit_top and spawn.y <= exit_bottom
				assert_true(not inside_exit, "from_house 落点在 ToPlayerHouseArea 碰撞矩形之外")
	_village_door_priority_behavior()
	village.free()
	print("  Village house door: All tests completed")

func _village_door_priority_behavior() -> void:
	# 行为测试：NPC 和门（建筑）同时在范围内时，按交互键只找 NPC；没有 NPC 时才进门。
	var holder := Node2D.new()
	add_child(holder)
	var player: Player = (load("res://src/entities/player/Player.tscn") as PackedScene).instantiate() as Player
	holder.add_child(player)
	player.global_position = Vector2.ZERO
	var npc := DoorPriorityNpcStub.new()
	holder.add_child(npc)
	npc.global_position = Vector2(16, 0)
	var door := DoorPriorityBuildingStub.new()
	holder.add_child(door)
	player.nearby_npcs.clear()
	player.nearby_npcs.append(npc)
	player.building_in_range = door
	player._dispatch_interact()
	assert_true(npc.interact_calls == 1, "NPC 和门都在范围内：NPC 被交互 1 次")
	assert_true(door.interact_calls == 0, "NPC 和门都在范围内：门没被交互")
	player.nearby_npcs.clear()
	player.npc_in_range = null
	player.building_in_range = door
	player._dispatch_interact()
	assert_true(npc.interact_calls == 1, "只剩门时：NPC 不再被交互")
	assert_true(door.interact_calls == 1, "只剩门时：门被交互 1 次")
	player.building_in_range = null
	holder.free()

class DoorPriorityNpcStub extends NPC:
	var interact_calls: int = 0

	func _ready() -> void:
		pass

	func _physics_process(_delta: float) -> void:
		pass

	func face_position(_target_pos: Vector2) -> void:
		pass

	func interact() -> void:
		interact_calls += 1

class DoorPriorityBuildingStub extends Node:
	var interact_calls: int = 0

	func interact() -> void:
		interact_calls += 1

func _player_sprite_head_height() -> float:
	# 贴图头顶到脚底（Player 原点）的距离：跟 NPC 交互提示框共用 InteractPrompt.player_head_y()，
	# 按运行时的 SPRITE_BASE_SCALE（0.5）算，不读 Player.tscn 里写的 scale=1。
	var probe: Player = (load("res://src/entities/player/Player.tscn") as PackedScene).instantiate() as Player
	var height: float = -InteractPrompt.player_head_y(probe)
	probe.free()
	return height

func run_village_north_grass_stop_tests() -> void:
	print("\n--- Village North Grass Stop Tests ---")
	var packed: PackedScene = load("res://src/world/maps/Village.tscn") as PackedScene
	var village: Village = packed.instantiate() as Village
	assert_true(village != null, "Village 场景可实例化")
	if village == null:
		print("  Village north grass stop: aborted")
		return
	var map: EditableMap2D = village.get_node_or_null("VillageMap") as EditableMap2D
	assert_true(map != null, "VillageMap 存在")
	var west: StaticBody2D = null
	var east: StaticBody2D = null
	if map != null:
		west = map.get_node_or_null("Collision/NorthGrassStopWest") as StaticBody2D
		east = map.get_node_or_null("Collision/NorthGrassStopEast") as StaticBody2D
	assert_true(west != null, "NorthGrassStopWest 存在")
	assert_true(east != null, "NorthGrassStopEast 存在")
	if map != null and west != null and east != null:
		var west_shape_node: CollisionShape2D = west.get_node_or_null("CollisionShape2D") as CollisionShape2D
		var east_shape_node: CollisionShape2D = east.get_node_or_null("CollisionShape2D") as CollisionShape2D
		var west_rect_shape: RectangleShape2D = west_shape_node.shape as RectangleShape2D if west_shape_node != null else null
		var east_rect_shape: RectangleShape2D = east_shape_node.shape as RectangleShape2D if east_shape_node != null else null
		assert_true(west_rect_shape != null, "NorthGrassStopWest 碰撞是矩形")
		assert_true(east_rect_shape != null, "NorthGrassStopEast 碰撞是矩形")
		if west_rect_shape != null and east_rect_shape != null:
			var west_center: Vector2 = west_shape_node.global_position
			var east_center: Vector2 = east_shape_node.global_position
			var west_half: Vector2 = west_rect_shape.size * 0.5
			var east_half: Vector2 = east_rect_shape.size * 0.5
			var west_bottom: float = west_center.y + west_half.y
			var east_bottom: float = east_center.y + east_half.y
			# 人物被墙挡住时，脚底碰撞框（24x16，上沿在脚底上方 16px）顶着墙的下沿；
			# 头顶高度用 InteractPrompt.player_head_y() 按运行时贴图现算（128px 帧 × 0.5 ≈ 64px），镜头上限取 apply_camera_limits 设出来的 limit_top。
			# 现在镜头上方还有约 64px 余量（墙下沿 + 16 - 64），贴图变高时要一起看北墙。
			var camera := Camera2D.new()
			map.apply_camera_limits(camera)
			var limit_top: float = float(camera.limit_top)
			camera.free()
			var player_shape: RectangleShape2D = null
			var player_shape_offset: Vector2 = Vector2.ZERO
			var player_probe: Player = (load("res://src/entities/player/Player.tscn") as PackedScene).instantiate() as Player
			var player_shape_node: CollisionShape2D = player_probe.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if player_shape_node != null:
				player_shape = player_shape_node.shape as RectangleShape2D
				player_shape_offset = player_shape_node.position
			player_probe.free()
			assert_true(player_shape != null, "人物脚底碰撞是矩形")
			if player_shape != null:
				var feet_to_box_top: float = -(player_shape_offset.y - player_shape.size.y * 0.5)
				var player_height: float = _player_sprite_head_height()
				assert_true(player_height >= 48.0 and player_height <= 96.0, "人物身高按运行时贴图算出约 64px（实际 %.1f）" % player_height)
				var west_head_y: float = west_bottom + feet_to_box_top - player_height
				var east_head_y: float = east_bottom + feet_to_box_top - player_height
				assert_true(west_head_y >= limit_top, "被 NorthGrassStopWest 挡住时人物头顶（y=%.1f）不高于镜头上限 limit_top（%.1f）" % [west_head_y, limit_top])
				assert_true(east_head_y >= limit_top, "被 NorthGrassStopEast 挡住时人物头顶（y=%.1f）不高于镜头上限 limit_top（%.1f）" % [east_head_y, limit_top])
			var area: Area2D = village.get_node_or_null("TransitionAreas/ToForestArea") as Area2D
			assert_true(area != null, "ToForestArea 存在")
			if area != null:
				var area_shape_node: CollisionShape2D = area.get_node_or_null("CollisionShape2D") as CollisionShape2D
				var area_shape: RectangleShape2D = area_shape_node.shape as RectangleShape2D if area_shape_node != null else null
				assert_true(area_shape != null, "ToForestArea 碰撞是矩形")
				if area_shape != null:
					var area_left: float = area.global_position.x - area_shape.size.x * 0.5
					var area_right: float = area.global_position.x + area_shape.size.x * 0.5
					var gap_left: float = west_center.x + west_half.x
					var gap_right: float = east_center.x - east_half.x
					if west_center.x > east_center.x:
						gap_left = east_center.x + east_half.x
						gap_right = west_center.x - west_half.x
					assert_true(gap_left <= area_left and gap_right >= area_right, "两段空隙覆盖 ToForestArea 的全局 x 范围")
			var spawn: Vector2 = Vector2(410, -20)
			var west_left: float = west_center.x - west_half.x
			var west_right: float = west_center.x + west_half.x
			var west_top: float = west_center.y - west_half.y
			var east_left: float = east_center.x - east_half.x
			var east_right: float = east_center.x + east_half.x
			var east_top: float = east_center.y - east_half.y
			var inside_west: bool = spawn.x >= west_left and spawn.x <= west_right and spawn.y >= west_top and spawn.y <= west_bottom
			var inside_east: bool = spawn.x >= east_left and spawn.x <= east_right and spawn.y >= east_top and spawn.y <= east_bottom
			assert_true(not inside_west and not inside_east, "from_forest 落点不在两段碰撞矩形内")
	if map != null:
		var has_error: bool = false
		for issue in map.validate():
			if issue.severity == MapValidationIssue.Severity.ERROR:
				has_error = true
				break
		assert_true(not has_error, "VillageMap.validate() 没有 Severity.ERROR")
	village.free()
	print("  Village north grass stop: All tests completed")

func run_hud_panel_fade_tests() -> void:
	print("\n--- HUD Panel Fade Tests ---")
	var overlap_a := Rect2(0.0, 0.0, 40.0, 40.0)
	var overlap_b := Rect2(10.0, 10.0, 40.0, 40.0)
	var apart := Rect2(200.0, 200.0, 40.0, 40.0)
	var hit := HUDScript.panel_alpha_for(overlap_a, overlap_b)
	var clear := HUDScript.panel_alpha_for(overlap_a, apart)
	assert_true(is_equal_approx(hit, 0.35), "人物框与面板相交时 alpha 为 0.35")
	assert_true(is_equal_approx(clear, 1.0), "人物框与面板不相交时 alpha 为 1.0，走开后恢复")
	var feet := Vector2(320.0, 180.0)
	var zoom := 0.75
	var body: Rect2 = HUDScript.player_screen_rect(feet, zoom)
	assert_true(is_equal_approx(body.size.x, 48.0 * zoom) and is_equal_approx(body.size.y, 90.0 * zoom), "player_screen_rect 宽 48*zoom、高 90*zoom")
	var bottom_mid := Vector2(body.position.x + body.size.x * 0.5, body.position.y + body.size.y)
	assert_true(bottom_mid.is_equal_approx(feet), "player_screen_rect 底边中点在脚底屏幕坐标")
	var info_panel := Rect2(900.0, 8.0, 360.0, 160.0)
	var feet_in_panel := Vector2(1100.0, 90.0)
	var standing: Rect2 = HUDScript.player_screen_rect(feet_in_panel, zoom)
	assert_true(info_panel.encloses(standing), "人物框落在右上角面板矩形内")
	var covered: float = HUDScript.panel_alpha_for(standing, info_panel)
	assert_true(is_equal_approx(covered, 0.35), "右上角面板里的人物框 alpha 为 0.35")
	var root_rect := Rect2(16.0, 70.0, 340.0, 170.0)
	var quest_panel := Rect2(16.0, 70.0, 340.0, 90.0)
	var body_below := Rect2(48.0, 200.0, 36.0, 30.0)
	assert_true(root_rect.intersects(body_below) and not quest_panel.intersects(body_below), "y≈200 的人物框在根节点 340x170 内、在 _panel 下方")
	var shown: Rect2 = QuestTracker.fade_rect_for(quest_panel, true)
	var below_alpha: float = HUDScript.panel_alpha_for(body_below, shown)
	assert_true(is_equal_approx(below_alpha, 1.0), "人物在 _panel 下方时 fade_rect 不算相交，alpha 为 1.0")
	var hidden: Rect2 = QuestTracker.fade_rect_for(quest_panel, false)
	assert_true(hidden == Rect2(), "fade_rect_for 在不可见时返回空矩形")
	var hidden_alpha: float = HUDScript.panel_alpha_for(body_below, hidden)
	assert_true(is_equal_approx(hidden_alpha, 1.0), "空矩形与人物框不相交，alpha 为 1.0")
	var stepped: float = HUDScript.step_alpha(0.35, 1.0, 1.0)
	assert_true(stepped == 1.0, "step_alpha(0.35, 1.0, 1.0) == 1.0")
	var alpha := 0.35
	for _step in 200:
		alpha = HUDScript.step_alpha(alpha, 1.0, 0.016)
	assert_true(alpha == 1.0, "从 0.35 用 delta 0.016 迭代 200 次后正好为 1.0")
	print("  HUD panel fade: All tests completed")

func run_quest_turnin_tests() -> void:
	print("\n--- Quest Turn-in Tests ---")
	var quest_snap: Dictionary = QuestSystem.save_state()
	var money_snap: Dictionary = MoneySystem.save_state()
	var inv_snap: Dictionary = Inventory.save_state()
	var pause_count_snap: int = TimeManager._pause_count
	var paused_snap: bool = TimeManager.is_paused
	var dialogue_snap: Dictionary = DialogueManager.save_state()
	_quest_turnin_intro_gate_case("village_introduction")
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_intro_gate_case("tutorial_farming")
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_reward_case("village_introduction")
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_reward_case("tutorial_farming")
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_save_case("village_introduction")
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_save_case("tutorial_farming")
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_no_dialogue_case()
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	print("  Quest turn-in: All tests completed")


func _quest_turnin_restore(quest_snap: Dictionary, money_snap: Dictionary, inv_snap: Dictionary, pause_count_snap: int, paused_snap: bool, dialogue_snap: Dictionary) -> void:
	if DialogueManager.is_in_dialogue():
		DialogueManager.force_end_dialogue()
	QuestSystem.load_state(quest_snap)
	Inventory.load_state(inv_snap)
	MoneySystem.load_state(money_snap)
	TimeManager._pause_count = pause_count_snap
	TimeManager.is_paused = paused_snap
	DialogueManager.load_state(dialogue_snap)


## 测试里模拟“正常聊完”：对话框收起后走 dialogue_finished 的处理，会发交任务奖励。
## force_end_dialogue 现在是强制结束，不发奖励，交付类断言不能再用它收尾。
func _dialogue_finish_normally() -> void:
	if DialogueManager._dialogue_box:
		DialogueManager._dialogue_box.hide_dialogue()
	DialogueManager._on_dialogue_finished()


func _quest_ids_of(quests: Array) -> Array:
	var ids: Array = []
	for quest_data in quests:
		ids.append(str((quest_data as Dictionary).get("id", "")))
	return ids


## 任务 NPC 别名：NPC 节点 id（farmer_joe / blacksmith_tom）与任务数据里登记的 id 要能对上。
func run_quest_npc_alias_tests() -> void:
	print("\n--- Quest NPC Alias Tests ---")
	var farmer_expected: Array = []
	var blacksmith_expected: Array = []
	for quest_id in QuestSystem.get_all_quest_ids():
		var giver: String = QuestSystem.get_quest(quest_id).quest_giver
		if giver == "farmer" or giver == "farmer_joe":
			farmer_expected.append(quest_id)
		elif giver == "blacksmith" or giver == "blacksmith_tom":
			blacksmith_expected.append(quest_id)
	assert_true(farmer_expected.size() >= 2, "任务数据里有登记在 farmer 名下的任务")
	assert_true(blacksmith_expected.has("blacksmith_delivery"), "blacksmith_delivery 登记在铁匠名下")
	for npc_id in ["farmer_joe", "farmer"]:
		var ids := _quest_ids_of(QuestSystem.get_quests_by_npc(npc_id))
		ids.sort()
		var expected := farmer_expected.duplicate()
		expected.sort()
		assert_true(ids == expected, "get_quests_by_npc(%s) 查到农夫名下全部任务" % npc_id)
	for npc_id in ["blacksmith_tom", "blacksmith"]:
		var ids := _quest_ids_of(QuestSystem.get_quests_by_npc(npc_id))
		ids.sort()
		var expected := blacksmith_expected.duplicate()
		expected.sort()
		assert_true(ids == expected, "get_quests_by_npc(%s) 查到铁匠名下全部任务" % npc_id)
	assert_true(QuestSystem.get_quests_by_npc("nobody_here").is_empty(), "不存在的 NPC 查不到任务")
	assert_true(not _quest_ids_of(QuestSystem.get_quests_by_npc("farmer_joe")).has("blacksmith_delivery"), "农夫查不到铁匠的任务")

	var delivery: Variant = QuestSystem.get_quest("blacksmith_delivery")
	assert_true(delivery != null, "blacksmith_delivery 存在")
	if delivery == null:
		return
	var objective: Dictionary = (delivery.objectives as Array)[0]
	assert_true(str(objective.get("npc_id", "")) == "blacksmith_tom", "blacksmith_delivery 交付目标 npc_id 是 blacksmith_tom")
	assert_true(QuestSystem._get_npc_name(str(objective.get("npc_id", ""))) == "铁匠·汤姆", "交付目标 npc_id 解析成铁匠·汤姆")
	assert_true(int(objective.get("required", 0)) == 20 and str(objective.get("target", "")) == "stone", "交付目标仍是 20 个石头")
	assert_true(int((delivery.rewards as Dictionary).get("money", 0)) == 300, "blacksmith_delivery 奖励金额没变")
	assert_true(Array(delivery.prerequisites) == ["mining_intro"], "blacksmith_delivery 前置条件没变")
	print("  Quest NPC alias: All tests completed")


## 送礼、加好感也走别名表：传 blacksmith_tom 或 blacksmith，登记在任一写法下的目标都要涨。
func run_quest_npc_alias_social_tests() -> void:
	print("\n--- Quest NPC Alias Social Tests ---")
	var quest_snap: Dictionary = QuestSystem.save_state()
	var quest_id := "test_alias_blacksmith_social"
	var fixture: Variant = QuestSystem._parse_quest({
		"id": quest_id,
		"title": "别名测试",
		"description": "",
		"quest_giver": "blacksmith_tom",
		"objectives": [
			{"type": "gift_to", "target": "blacksmith", "required": 1},
			{"type": "gift_to", "target": "blacksmith_tom", "required": 1},
			{"type": "reach_hearts", "target": "hearts", "required": 3, "npc_id": "blacksmith"},
			{"type": "reach_hearts", "target": "hearts", "required": 3, "npc_id": "blacksmith_tom"},
		],
		"rewards": {},
	})
	for npc_id in ["blacksmith_tom", "blacksmith"]:
		QuestSystem.reset()
		QuestSystem._quest_database[quest_id] = fixture
		QuestSystem.unlock_quest(quest_id)
		assert_true(QuestSystem.accept_quest(quest_id), "接受别名测试任务（%s）" % npc_id)
		QuestSystem._on_gift_given("farmer_joe", "stone", 0)
		QuestSystem._on_friendship_changed("farmer_joe", 2)
		var untouched := true
		for index in range(4):
			untouched = untouched and QuestSystem.get_objective_progress(quest_id, index) == 0
		assert_true(untouched, "给农夫送礼、加好感不动铁匠的目标（%s 轮）" % npc_id)
		QuestSystem._on_gift_given(npc_id, "stone", 0)
		assert_true(QuestSystem.get_objective_progress(quest_id, 0) == 1, "给 %s 送礼推进登记为 blacksmith 的送礼目标" % npc_id)
		assert_true(QuestSystem.get_objective_progress(quest_id, 1) == 1, "给 %s 送礼推进登记为 blacksmith_tom 的送礼目标" % npc_id)
		QuestSystem._on_friendship_changed(npc_id, 2)
		assert_true(QuestSystem.get_objective_progress(quest_id, 2) == 2, "和 %s 加好感推进登记为 blacksmith 的好感目标" % npc_id)
		assert_true(QuestSystem.get_objective_progress(quest_id, 3) == 2, "和 %s 加好感推进登记为 blacksmith_tom 的好感目标" % npc_id)
	QuestSystem._quest_database.erase(quest_id)
	QuestSystem.load_state(quest_snap)
	assert_true(not QuestSystem.has_quest(quest_id), "别名测试任务已清理")
	print("  Quest NPC alias social: All tests completed")


func run_dialogue_esc_cancel_tests() -> void:
	print("\n--- Dialogue Esc Cancel Tests ---")
	var quest_snap: Dictionary = QuestSystem.save_state()
	var money_snap: Dictionary = MoneySystem.save_state()
	var inv_snap: Dictionary = Inventory.save_state()
	var pause_count_snap: int = TimeManager._pause_count
	var paused_snap: bool = TimeManager.is_paused
	var dialogue_snap: Dictionary = DialogueManager.save_state()
	var prev_box: DialogueBox = DialogueManager._dialogue_box
	var box: DialogueBox = load("res://src/ui/dialogs/DialogueBox.tscn").instantiate() as DialogueBox
	add_child(box)
	DialogueManager.set_dialogue_box(box)
	_dialogue_esc_cancel_case(box, "village_introduction")
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_dialogue_esc_finish_case(box, "village_introduction")
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_dialogue_force_end_case(box, "village_introduction")
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	DialogueManager.set_dialogue_box(prev_box)
	box.free()
	print("  Dialogue Esc cancel: All tests completed")


func _dialogue_esc_start_turn_in(quest_id: String) -> bool:
	DialogueManager.set_flag("met_mayor", true)
	var turn_in_id := str(DialogueManager._quest_dialogues[quest_id].get("id", ""))
	var started: bool = DialogueManager.start_dialogue("mayor")
	assert_true(started, "%s 找镇长开始交付对话" % quest_id)
	if started:
		assert_true(DialogueManager._current_dialogue_id == turn_in_id, "%s 播的是交付对话" % quest_id)
		assert_true(not DialogueManager._turn_in_effects.is_empty(), "%s 交付对话排了待发奖励" % quest_id)
	return started


func _dialogue_esc_reward_money(quest_id: String) -> int:
	var quest: Variant = QuestSystem.get_quest(quest_id)
	return int((quest.rewards as Dictionary).get("money", 0))


## 中途按 Esc：奖励不发、任务不算交；关掉后再聊还能正常交。
func _dialogue_esc_cancel_case(box: DialogueBox, quest_id: String) -> void:
	_quest_turnin_reach(quest_id)
	var reward_money := _dialogue_esc_reward_money(quest_id)
	assert_true(reward_money > 0, "%s 交付奖励金币为正" % quest_id)
	var money_before: int = MoneySystem.get_money()
	if not _dialogue_esc_start_turn_in(quest_id):
		return
	assert_true(box.visible, "交付对话时对话框可见")
	var esc := InputEventAction.new()
	esc.action = &"ui_cancel"
	esc.pressed = true
	# 历史面板开着时 Esc 只关历史，不关对话。
	box._toggle_history()
	box._input(esc)
	assert_true(not box.history_panel.visible, "历史面板开着时 Esc 先关历史")
	assert_true(DialogueManager.is_in_dialogue() and box.visible, "关历史的 Esc 不结束对话")
	box._input(esc)
	assert_true(not DialogueManager.is_in_dialogue(), "中途按 Esc 结束对话")
	assert_true(not box.visible, "中途按 Esc 收起对话框")
	assert_true(DialogueManager._turn_in_effects.is_empty(), "Esc 后待发奖励清空")
	assert_true(MoneySystem.get_money() == money_before, "中途按 Esc 金币不变")
	assert_true(QuestSystem.get_quest_state(quest_id) == QuestSystem.QuestState.COMPLETED, "中途按 Esc 任务仍是 COMPLETED，不算交掉")
	if not _dialogue_esc_start_turn_in(quest_id):
		return
	box._end_dialogue()
	assert_true(not DialogueManager.is_in_dialogue(), "关掉后再聊能聊完")
	assert_true(MoneySystem.get_money() == money_before + reward_money, "关掉后再聊交付发一次奖励")
	assert_true(QuestSystem.get_quest_state(quest_id) == QuestSystem.QuestState.TURNED_IN, "关掉后再聊任务交掉")


## 正常聊完：对话框发 dialogue_finished，奖励发、任务交掉。
func _dialogue_esc_finish_case(box: DialogueBox, quest_id: String) -> void:
	_quest_turnin_reach(quest_id)
	var reward_money := _dialogue_esc_reward_money(quest_id)
	var money_before: int = MoneySystem.get_money()
	if not _dialogue_esc_start_turn_in(quest_id):
		return
	box._end_dialogue()
	assert_true(not DialogueManager.is_in_dialogue(), "正常聊完结束对话")
	assert_true(MoneySystem.get_money() == money_before + reward_money, "正常聊完发交付奖励")
	assert_true(QuestSystem.get_quest_state(quest_id) == QuestSystem.QuestState.TURNED_IN, "正常聊完任务交掉")


## force_end_dialogue 是强制结束：不发奖励，任务留着。
func _dialogue_force_end_case(box: DialogueBox, quest_id: String) -> void:
	_quest_turnin_reach(quest_id)
	var money_before: int = MoneySystem.get_money()
	if not _dialogue_esc_start_turn_in(quest_id):
		return
	DialogueManager.force_end_dialogue()
	assert_true(not DialogueManager.is_in_dialogue(), "force_end_dialogue 结束对话")
	assert_true(not box.visible, "force_end_dialogue 收起对话框")
	assert_true(MoneySystem.get_money() == money_before, "force_end_dialogue 不发奖励")
	assert_true(QuestSystem.get_quest_state(quest_id) == QuestSystem.QuestState.COMPLETED, "force_end_dialogue 不算交掉任务")


func _quest_turnin_reach(quest_id: String) -> void:
	QuestSystem.reset()
	QuestSystem.unlock_quest(quest_id)
	var accepted: bool = QuestSystem.accept_quest(quest_id)
	assert_true(accepted, "接受 %s" % quest_id)
	var quest: Variant = QuestSystem.get_quest(quest_id)
	var objectives: Array = quest.objectives as Array
	for index in range(objectives.size()):
		var objective: Dictionary = objectives[index]
		var required: int = int(objective.get("required", 1))
		QuestSystem.set_objective_progress(quest_id, index, required)
	assert_true(QuestSystem.get_quest_state(quest_id) == QuestSystem.QuestState.COMPLETED, "%s 完成到 COMPLETED" % quest_id)


func _quest_turnin_play(quest_id: String) -> void:
	DialogueManager.set_flag("met_mayor", true)
	var dialogue: Dictionary = DialogueManager._quest_dialogues[quest_id]
	var dialogue_id: String = str(dialogue.get("id", ""))
	var started: bool = DialogueManager.start_dialogue("mayor")
	assert_true(started, "%s 找镇长开始交付对话" % quest_id)
	if started:
		assert_true(DialogueManager._current_dialogue_id == dialogue_id, "%s 播的是交付对话" % quest_id)
		_dialogue_finish_normally()


func _quest_turnin_reward_case(quest_id: String) -> void:
	_quest_turnin_reach(quest_id)
	var quest: Variant = QuestSystem.get_quest(quest_id)
	var rewards: Dictionary = quest.rewards as Dictionary
	var reward_money: int = int(rewards.get("money", 0))
	assert_true(reward_money > 0, "%s rewards.money 从任务数据读到正数" % quest_id)
	var tracker: QuestTracker = load("res://src/ui/hud/QuestTracker.tscn").instantiate() as QuestTracker
	add_child(tracker)
	var prompt := "去找 镇长·威廉 提交"
	assert_true(prompt in tracker._objective.text, "%s COMPLETED 文案含去找 镇长·威廉 提交" % quest_id)
	var before: int = MoneySystem.get_money()
	_quest_turnin_play(quest_id)
	assert_true(QuestSystem.get_quest_state(quest_id) == QuestSystem.QuestState.TURNED_IN, "%s 变为 TURNED_IN" % quest_id)
	assert_true(MoneySystem.get_money() == before + reward_money, "%s 金钱增加等于 rewards.money (%d)" % [quest_id, reward_money])
	tracker._refresh()
	assert_true(not ("去找 镇长·威廉 提交" in tracker._objective.text), "%s TURNED_IN 后不含去找 镇长·威廉 提交" % quest_id)
	assert_true(not _quest_text_has_turn_in_prompt(tracker._objective.text), "%s TURNED_IN 后不含提交提示" % quest_id)
	var after: int = MoneySystem.get_money()
	var effects_value: Variant = DialogueManager._quest_dialogues[quest_id].get("effects", [])
	var effects: Array = effects_value
	DialogueManager._trigger_effects(effects)
	assert_true(MoneySystem.get_money() == after, "%s 再次触发 complete_quest 金币不再增加" % quest_id)
	assert_true(QuestSystem.get_quest_state(quest_id) == QuestSystem.QuestState.TURNED_IN, "%s 再次触发仍是 TURNED_IN" % quest_id)
	var replay: bool = DialogueManager.start_dialogue("mayor")
	if replay:
		var turn_in_id: String = str(DialogueManager._quest_dialogues[quest_id].get("id", ""))
		assert_true(DialogueManager._current_dialogue_id != turn_in_id, "%s 已提交后再对话不是交付" % quest_id)
		_dialogue_finish_normally()
	assert_true(MoneySystem.get_money() == after, "%s 再对话不再发钱" % quest_id)
	tracker.free()


func _quest_turnin_save_case(quest_id: String) -> void:
	_quest_turnin_reach(quest_id)
	var quest: Variant = QuestSystem.get_quest(quest_id)
	var rewards: Dictionary = quest.rewards as Dictionary
	var reward_money: int = int(rewards.get("money", 0))
	var saved_completed: Dictionary = QuestSystem.save_state()
	var money_at_completed: int = MoneySystem.get_money()
	QuestSystem.reset()
	QuestSystem.load_state(saved_completed)
	assert_true(QuestSystem.get_quest_state(quest_id) == QuestSystem.QuestState.COMPLETED, "%s 读档后仍是 COMPLETED" % quest_id)
	_quest_turnin_play(quest_id)
	assert_true(QuestSystem.get_quest_state(quest_id) == QuestSystem.QuestState.TURNED_IN, "%s 读档后可以交付" % quest_id)
	assert_true(MoneySystem.get_money() == money_at_completed + reward_money, "%s 读档交付金钱只增加一次" % quest_id)
	var saved_turned: Dictionary = QuestSystem.save_state()
	var money_after: int = MoneySystem.get_money()
	QuestSystem.reset()
	QuestSystem.load_state(saved_turned)
	assert_true(QuestSystem.get_quest_state(quest_id) == QuestSystem.QuestState.TURNED_IN, "%s 读档后仍是 TURNED_IN" % quest_id)
	var effects_value: Variant = DialogueManager._quest_dialogues[quest_id].get("effects", [])
	var effects: Array = effects_value
	DialogueManager._trigger_effects(effects)
	assert_true(MoneySystem.get_money() == money_after, "%s TURNED_IN 读档后再触发不发奖" % quest_id)
	var replay: bool = DialogueManager.start_dialogue("mayor")
	if replay:
		_dialogue_finish_normally()
	assert_true(MoneySystem.get_money() == money_after, "%s TURNED_IN 读档后再对话不发奖" % quest_id)


func _quest_turnin_load_only(quest_id: String) -> void:
	var quest: Variant = QuestSystem.get_quest(quest_id)
	var objectives: Array = quest.objectives as Array
	var progress_values: Array = []
	for objective_value in objectives:
		var objective: Dictionary = objective_value
		progress_values.append(int(objective.get("required", 1)))
	QuestSystem.load_state({
		"progress": {
			quest_id: {
				"state": int(QuestSystem.QuestState.COMPLETED),
				"objective_progress": progress_values,
				"start_day": 1,
				"start_season": 0,
				"start_year": 1,
			},
		},
		"active_quests": [quest_id],
		"completed_quests": [],
		"player_xp": 0,
		"player_level": 1,
	})



func _quest_turnin_intro_gate_case(quest_id: String) -> void:
	_quest_turnin_reach(quest_id)
	DialogueManager._player_flags.erase("met_mayor")
	var turn_in_id := str(DialogueManager._quest_dialogues[quest_id].get("id", ""))
	var started: bool = DialogueManager.start_dialogue("mayor")
	assert_true(started, "%s 未见过镇长仍能开始对话" % quest_id)
	if started:
		assert_true(DialogueManager._current_dialogue_id == "mayor_first_meeting", "%s 未见过镇长先走首次见面" % quest_id)
		var meeting: Dictionary = DialogueManager._dialogue_data["mayor"]["first_meeting"]
		var meeting_lines: Array = meeting.get("lines", [])
		var choice_line := 0
		for line_index in range(meeting_lines.size()):
			var meeting_line: Variant = meeting_lines[line_index]
			if meeting_line is Dictionary and (meeting_line as Dictionary).has("choices"):
				choice_line = line_index
				break
		DialogueManager._current_line_index = choice_line
		if DialogueManager._dialogue_box:
			DialogueManager._dialogue_box.current_line_index = choice_line
		DialogueManager._on_choice_selected(0)
		assert_true(bool(DialogueManager._player_flags.get("met_mayor", false)), "%s 首次见面把 met_mayor 设上" % quest_id)
		_dialogue_finish_normally()
	var again: bool = DialogueManager.start_dialogue("mayor")
	assert_true(again, "%s 见过镇长后可以再对话" % quest_id)
	if again:
		assert_true(DialogueManager._current_dialogue_id == turn_in_id, "%s 下一次对话才走交付" % quest_id)
		_dialogue_finish_normally()
	assert_true(QuestSystem.get_quest_state(quest_id) == QuestSystem.QuestState.TURNED_IN, "%s 第二次对话完成交付" % quest_id)
	_quest_turnin_reach(quest_id)
	DialogueManager.set_flag("met_mayor", true)
	var direct: bool = DialogueManager.start_dialogue("mayor")
	assert_true(direct, "%s 已见过镇长可以直接对话" % quest_id)
	if direct:
		assert_true(DialogueManager._current_dialogue_id == turn_in_id, "%s 已见过镇长直接交付" % quest_id)
		_dialogue_finish_normally()


func _quest_text_has_turn_in_prompt(text: String) -> bool:
	for line in text.split("\n"):
		if line.begins_with(QuestTracker.TURN_IN_PROMPT_PREFIX) and line.ends_with(QuestTracker.TURN_IN_PROMPT_SUFFIX):
			return true
	return false


func _quest_turnin_no_dialogue_case() -> void:
	QuestSystem.reset()
	_quest_turnin_load_only("village_hero")
	var tracker: QuestTracker = load("res://src/ui/hud/QuestTracker.tscn").instantiate() as QuestTracker
	add_child(tracker)
	assert_true(QuestSystem.get_quest_state("village_hero") == QuestSystem.QuestState.COMPLETED, "village_hero 处于 COMPLETED")
	assert_true(not ("去找 镇长·威廉 提交" in tracker._objective.text), "没有交付对话的任务不含去找 镇长·威廉 提交")
	assert_true(not _quest_text_has_turn_in_prompt(tracker._objective.text), "没有交付对话的任务不含提交提示")
	var money_before: int = MoneySystem.get_money()
	var started: bool = DialogueManager.start_dialogue("mayor")
	if started:
		assert_true(DialogueManager._current_dialogue_id != "quest_village_hero", "找镇长不播放没有交付对话的任务")
		_dialogue_finish_normally()
	assert_true(MoneySystem.get_money() == money_before, "没有交付对话的任务不发奖")
	assert_true(QuestSystem.get_quest_state("village_hero") == QuestSystem.QuestState.COMPLETED, "village_hero 仍是 COMPLETED")
	tracker.free()

func run_quest_multi_turnin_tests() -> void:
	print("\n--- Quest Multi Turn-in Tests ---")
	var quest_snap: Dictionary = QuestSystem.save_state()
	var money_snap: Dictionary = MoneySystem.save_state()
	var inv_snap: Dictionary = Inventory.save_state()
	var pause_count_snap: int = TimeManager._pause_count
	var paused_snap: bool = TimeManager.is_paused
	var dialogue_snap: Dictionary = DialogueManager.save_state()
	_quest_multi_turnin_merge_case()
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_multi_turnin_both_case()
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_multi_turnin_interrupt_case()
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_multi_turnin_only_one_case()
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	print("  Quest multi turn-in: All tests completed")


func _quest_multi_turnin_line_text(lines: Array, index: int) -> String:
	if index < 0 or index >= lines.size():
		return ""
	var line: Variant = lines[index]
	if line is Dictionary:
		return str((line as Dictionary).get("text", ""))
	return str(line)


func _quest_multi_turnin_merge_case() -> void:
	var none: Dictionary = DialogueManager.merge_turn_in_dialogues([])
	assert_true(none.is_empty(), "0 段合并得到空字典")
	var intro: Dictionary = DialogueManager._quest_dialogues["village_introduction"]
	var farming: Dictionary = DialogueManager._quest_dialogues["tutorial_farming"]
	var intro_lines: Array = []
	var farming_lines: Array = []
	var intro_effects: Array = []
	var farming_effects: Array = []
	var intro_lines_value: Variant = intro.get("lines", [])
	var farming_lines_value: Variant = farming.get("lines", [])
	var intro_effects_value: Variant = intro.get("effects", [])
	var farming_effects_value: Variant = farming.get("effects", [])
	if intro_lines_value is Array:
		intro_lines = intro_lines_value
	if farming_lines_value is Array:
		farming_lines = farming_lines_value
	if intro_effects_value is Array:
		intro_effects = intro_effects_value
	if farming_effects_value is Array:
		farming_effects = farming_effects_value
	var intro_line_count: int = intro_lines.size()
	var farming_line_count: int = farming_lines.size()
	var intro_effect_count: int = intro_effects.size()
	var farming_effect_count: int = farming_effects.size()
	var intro_text_0: String = _quest_multi_turnin_line_text(intro_lines, 0)
	var intro_text_1: String = _quest_multi_turnin_line_text(intro_lines, 1)
	var farming_text_0: String = _quest_multi_turnin_line_text(farming_lines, 0)
	var farming_text_1: String = _quest_multi_turnin_line_text(farming_lines, 1)
	var single: Dictionary = DialogueManager.merge_turn_in_dialogues([intro])
	assert_true(str(single.get("id", "")) == str(intro.get("id", "")), "1 段 id 原样")
	assert_true(str(single.get("quest_id", "")) == str(intro.get("quest_id", "")), "1 段 quest_id 原样")
	var single_lines_value: Variant = single.get("lines", [])
	var single_effects_value: Variant = single.get("effects", [])
	var single_lines: Array = []
	var single_effects: Array = []
	if single_lines_value is Array:
		single_lines = single_lines_value
	if single_effects_value is Array:
		single_effects = single_effects_value
	assert_true(single_lines.size() == intro_line_count, "1 段台词原样")
	assert_true(single_effects.size() == intro_effect_count, "1 段效果原样")
	assert_true(not single.has("quest_ids"), "1 段不附加 quest_ids")
	var merged: Dictionary = DialogueManager.merge_turn_in_dialogues([intro, farming])
	var merged_lines_value: Variant = merged.get("lines", [])
	var merged_effects_value: Variant = merged.get("effects", [])
	var merged_lines: Array = []
	var merged_effects: Array = []
	if merged_lines_value is Array:
		merged_lines = merged_lines_value
	if merged_effects_value is Array:
		merged_effects = merged_effects_value
	assert_true(intro_line_count == 2 and farming_line_count == 2, "两段各有 2 句台词")
	assert_true(merged_lines.size() == 4, "2 段合并后 4 句台词都在")
	assert_true(merged_lines.size() == intro_line_count + farming_line_count, "2 段台词按顺序拼在一起")
	if merged_lines.size() == 4:
		assert_true(_quest_multi_turnin_line_text(merged_lines, 0) == intro_text_0, "第 1 句来自 village_introduction")
		assert_true(_quest_multi_turnin_line_text(merged_lines, 1) == intro_text_1, "第 2 句来自 village_introduction")
		assert_true(_quest_multi_turnin_line_text(merged_lines, 2) == farming_text_0, "第 3 句来自 tutorial_farming")
		assert_true(_quest_multi_turnin_line_text(merged_lines, 3) == farming_text_1, "第 4 句来自 tutorial_farming")
	var saw_intro: bool = false
	var saw_farming: bool = false
	for effect_value in merged_effects:
		if effect_value is Dictionary:
			var effect: Dictionary = effect_value
			if str(effect.get("type", "")) == "complete_quest":
				var effect_quest: String = str(effect.get("quest_id", ""))
				if effect_quest == "village_introduction":
					saw_intro = true
				elif effect_quest == "tutorial_farming":
					saw_farming = true
	assert_true(saw_intro and saw_farming, "2 段两个 complete_quest 效果都在")
	assert_true(merged_effects.size() == intro_effect_count + farming_effect_count, "2 段效果按顺序拼在一起")
	var quest_ids_value: Variant = merged.get("quest_ids", [])
	var quest_ids: Array = []
	if quest_ids_value is Array:
		quest_ids = quest_ids_value
	assert_true(quest_ids.size() == 2, "quest_ids 有两项")
	if quest_ids.size() == 2:
		assert_true(str(quest_ids[0]) == "village_introduction" and str(quest_ids[1]) == "tutorial_farming", "quest_ids 按顺序记下两个 id")
	assert_true(str(merged.get("quest_id", "")) == "village_introduction", "合并后 quest_id 用第一段")
	assert_true((intro.get("lines", []) as Array).size() == intro_line_count, "合并不改写第一段台词")
	assert_true((farming.get("lines", []) as Array).size() == farming_line_count, "合并不改写第二段台词")
	assert_true((intro.get("effects", []) as Array).size() == intro_effect_count, "合并不改写第一段效果")
	assert_true((farming.get("effects", []) as Array).size() == farming_effect_count, "合并不改写第二段效果")


func _quest_multi_turnin_reach(quest_ids: Array) -> void:
	QuestSystem.reset()
	for raw_quest_id in quest_ids:
		var quest_id := str(raw_quest_id)
		QuestSystem.unlock_quest(quest_id)
		var accepted: bool = QuestSystem.accept_quest(quest_id)
		assert_true(accepted, "接受 %s" % quest_id)
		var quest: Variant = QuestSystem.get_quest(quest_id)
		var objectives: Array = quest.objectives as Array
		for index in range(objectives.size()):
			var objective: Dictionary = objectives[index]
			var required: int = int(objective.get("required", 1))
			QuestSystem.set_objective_progress(quest_id, index, required)
		assert_true(QuestSystem.get_quest_state(quest_id) == QuestSystem.QuestState.COMPLETED, "%s 完成到 COMPLETED" % quest_id)


func _quest_multi_turnin_reward_money(quest_id: String) -> int:
	var quest: Variant = QuestSystem.get_quest(quest_id)
	var rewards: Dictionary = quest.rewards as Dictionary
	return int(rewards.get("money", 0))


func _quest_multi_turnin_reward_xp(quest_id: String) -> int:
	var quest: Variant = QuestSystem.get_quest(quest_id)
	var rewards: Dictionary = quest.rewards as Dictionary
	return int(rewards.get("experience", 0))


func _quest_multi_turnin_both_case() -> void:
	_quest_multi_turnin_reach(["village_introduction", "tutorial_farming"])
	DialogueManager.set_flag("met_mayor", true)
	var intro_money: int = _quest_multi_turnin_reward_money("village_introduction")
	var farming_money: int = _quest_multi_turnin_reward_money("tutorial_farming")
	var intro_xp: int = _quest_multi_turnin_reward_xp("village_introduction")
	var farming_xp: int = _quest_multi_turnin_reward_xp("tutorial_farming")
	var reward_money: int = intro_money + farming_money
	var reward_xp: int = intro_xp + farming_xp
	assert_true(intro_money > 0 and farming_money > 0, "两段 rewards.money 都从任务数据读到正数")
	assert_true(intro_xp > 0 and farming_xp > 0, "两段 rewards.experience 都从任务数据读到正数")
	var before_money: int = MoneySystem.get_money()
	var before_xp: int = QuestSystem.get_current_xp()
	var started: bool = DialogueManager.start_dialogue("mayor")
	assert_true(started, "两个 COMPLETED 时找镇长开始对话")
	if started:
		_dialogue_finish_normally()
	assert_true(QuestSystem.get_quest_state("village_introduction") == QuestSystem.QuestState.TURNED_IN, "village_introduction 变为 TURNED_IN")
	assert_true(QuestSystem.get_quest_state("tutorial_farming") == QuestSystem.QuestState.TURNED_IN, "tutorial_farming 变为 TURNED_IN")
	assert_true(MoneySystem.get_money() == before_money + reward_money, "金钱增加等于两段 rewards.money 之和")
	assert_true(QuestSystem.get_current_xp() == before_xp + reward_xp, "经验增加等于两段 rewards.experience 之和")
	var money_after: int = MoneySystem.get_money()
	var xp_after: int = QuestSystem.get_current_xp()
	assert_true(not QuestSystem.turn_in_quest("village_introduction"), "village_introduction 再交返回 false")
	assert_true(not QuestSystem.turn_in_quest("tutorial_farming"), "tutorial_farming 再交返回 false")
	assert_true(MoneySystem.get_money() == money_after, "再交钱不变")
	assert_true(QuestSystem.get_current_xp() == xp_after, "再交经验不变")
	assert_true(QuestSystem.get_quest_state("village_introduction") == QuestSystem.QuestState.TURNED_IN, "再交后 village_introduction 仍是 TURNED_IN")
	assert_true(QuestSystem.get_quest_state("tutorial_farming") == QuestSystem.QuestState.TURNED_IN, "再交后 tutorial_farming 仍是 TURNED_IN")
	var saved: Dictionary = QuestSystem.save_state()
	QuestSystem.reset()
	QuestSystem.load_state(saved)
	assert_true(QuestSystem.get_quest_state("village_introduction") == QuestSystem.QuestState.TURNED_IN, "读档后 village_introduction 仍是 TURNED_IN")
	assert_true(QuestSystem.get_quest_state("tutorial_farming") == QuestSystem.QuestState.TURNED_IN, "读档后 tutorial_farming 仍是 TURNED_IN")
	var replay: bool = DialogueManager.start_dialogue("mayor")
	if replay:
		var intro_turn_id: String = str(DialogueManager._quest_dialogues["village_introduction"].get("id", ""))
		var farming_turn_id: String = str(DialogueManager._quest_dialogues["tutorial_farming"].get("id", ""))
		assert_true(DialogueManager._current_dialogue_id != intro_turn_id and DialogueManager._current_dialogue_id != farming_turn_id, "已提交后再对话不是交付")
		_dialogue_finish_normally()
	assert_true(QuestSystem.get_quest_state("village_introduction") == QuestSystem.QuestState.TURNED_IN, "再对话后 village_introduction 仍是 TURNED_IN")
	assert_true(QuestSystem.get_quest_state("tutorial_farming") == QuestSystem.QuestState.TURNED_IN, "再对话后 tutorial_farming 仍是 TURNED_IN")
	assert_true(MoneySystem.get_money() == money_after, "读档后再对话不发钱")
	assert_true(QuestSystem.get_current_xp() == xp_after, "读档后再对话不发经验")


func _quest_multi_turnin_interrupt_case() -> void:
	_quest_multi_turnin_reach(["village_introduction", "tutorial_farming"])
	DialogueManager.set_flag("met_mayor", true)
	var before_money: int = MoneySystem.get_money()
	var before_xp: int = QuestSystem.get_current_xp()
	var saved_state: int = GameManager.current_state
	var started: bool = DialogueManager.start_dialogue("mayor")
	assert_true(started, "中途打断前对话已开始")
	if started:
		var queued_intro: bool = false
		var queued_farming: bool = false
		for effect_value in DialogueManager._turn_in_effects:
			if effect_value is Dictionary:
				var effect: Dictionary = effect_value
				if str(effect.get("type", "")) == "complete_quest" and str(effect.get("quest_id", "")) == "village_introduction":
					queued_intro = true
				if str(effect.get("type", "")) == "complete_quest" and str(effect.get("quest_id", "")) == "tutorial_farming":
					queued_farming = true
		assert_true(queued_intro and queued_farming, "开始时两段 complete_quest 都排上了")
		DialogueManager.reset()
	GameManager.current_state = saved_state
	assert_true(QuestSystem.get_quest_state("village_introduction") == QuestSystem.QuestState.COMPLETED, "打断后 village_introduction 仍是 COMPLETED")
	assert_true(QuestSystem.get_quest_state("tutorial_farming") == QuestSystem.QuestState.COMPLETED, "打断后 tutorial_farming 仍是 COMPLETED")
	assert_true(MoneySystem.get_money() == before_money, "打断后钱不变")
	assert_true(QuestSystem.get_current_xp() == before_xp, "打断后经验不变")
	assert_true(DialogueManager._turn_in_effects.is_empty(), "打断后交付效果已清空")


func _quest_multi_turnin_only_one_case() -> void:
	_quest_multi_turnin_only("village_introduction", "tutorial_farming")
	_quest_multi_turnin_only("tutorial_farming", "village_introduction")


func _quest_multi_turnin_only(done_id: String, other_id: String) -> void:
	QuestSystem.reset()
	for raw_quest_id in [done_id, other_id]:
		var quest_id := str(raw_quest_id)
		QuestSystem.unlock_quest(quest_id)
		var accepted: bool = QuestSystem.accept_quest(quest_id)
		assert_true(accepted, "接受 %s" % quest_id)
	var done_quest: Variant = QuestSystem.get_quest(done_id)
	var objectives: Array = done_quest.objectives as Array
	for index in range(objectives.size()):
		var objective: Dictionary = objectives[index]
		var required: int = int(objective.get("required", 1))
		QuestSystem.set_objective_progress(done_id, index, required)
	assert_true(QuestSystem.get_quest_state(done_id) == QuestSystem.QuestState.COMPLETED, "%s 完成到 COMPLETED" % done_id)
	assert_true(QuestSystem.get_quest_state(other_id) == QuestSystem.QuestState.ACTIVE, "%s 仍是 ACTIVE" % other_id)
	DialogueManager.set_flag("met_mayor", true)
	var reward_money: int = _quest_multi_turnin_reward_money(done_id)
	var reward_xp: int = _quest_multi_turnin_reward_xp(done_id)
	var before_money: int = MoneySystem.get_money()
	var before_xp: int = QuestSystem.get_current_xp()
	var started: bool = DialogueManager.start_dialogue("mayor")
	assert_true(started, "只完成 %s 时能开始对话" % done_id)
	if started:
		var expected_id: String = str(DialogueManager._quest_dialogues[done_id].get("id", ""))
		assert_true(DialogueManager._current_dialogue_id == expected_id, "只播 %s 的交付对话" % done_id)
		_dialogue_finish_normally()
	assert_true(QuestSystem.get_quest_state(done_id) == QuestSystem.QuestState.TURNED_IN, "只交掉 %s" % done_id)
	assert_true(QuestSystem.get_quest_state(other_id) == QuestSystem.QuestState.ACTIVE, "未完成的 %s 不交" % other_id)
	assert_true(MoneySystem.get_money() == before_money + reward_money, "只加 %s 的钱" % done_id)
	assert_true(QuestSystem.get_current_xp() == before_xp + reward_xp, "只加 %s 的经验" % done_id)

func run_quest_turnin_batch1_tests() -> void:
	print("\n--- Quest Turn-in Batch 1 Tests ---")
	var quest_snap: Dictionary = QuestSystem.save_state()
	var money_snap: Dictionary = MoneySystem.save_state()
	var inv_snap: Dictionary = Inventory.save_state()
	var pause_count_snap: int = TimeManager._pause_count
	var paused_snap: bool = TimeManager.is_paused
	var dialogue_snap: Dictionary = DialogueManager.save_state()
	_quest_turnin_batch1_single("first_harvest", "farmer_joe", 200)
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_batch1_single("mining_intro", "blacksmith_tom", 250)
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_batch1_single("blacksmith_delivery", "blacksmith_tom", 300)
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_batch1_single("fisherman_catch", "fisherman_old_jack", 150)
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_batch1_single("fisherman_master", "fisherman_old_jack", 500)
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_batch1_mayor_case()
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_batch1_pair("mining_intro", "blacksmith_delivery", "blacksmith_tom", 550)
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_batch1_pair("fisherman_catch", "fisherman_master", "fisherman_old_jack", 650)
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_batch1_names()
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_batch1_blacksmith_interact()
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_batch1_blacksmith_fallback()
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	_quest_turnin_batch1_blacksmith_other_dialogue()
	_quest_turnin_restore(quest_snap, money_snap, inv_snap, pause_count_snap, paused_snap, dialogue_snap)
	print("  Quest turn-in batch 1: All tests completed")


func _quest_turnin_batch1_stash_prereqs(quest_ids: Array) -> Dictionary:
	var saved: Dictionary = {}
	for raw_id in quest_ids:
		var quest_id := str(raw_id)
		var quest: Variant = QuestSystem.get_quest(quest_id)
		var prereqs: Array = []
		if quest != null:
			for prereq_id in quest.prerequisites:
				prereqs.append(str(prereq_id))
			quest.prerequisites.clear()
			assert_true((quest.prerequisites as Array).is_empty(), "%s 前置暂时清空以便接受" % quest_id)
		saved[quest_id] = prereqs
	return saved


func _quest_turnin_batch1_restore_prereqs(saved: Dictionary) -> void:
	for raw_id in saved.keys():
		var quest_id := str(raw_id)
		var quest: Variant = QuestSystem.get_quest(quest_id)
		if quest == null:
			continue
		var prereqs: Array = saved[quest_id]
		quest.prerequisites.clear()
		for prereq_id in prereqs:
			quest.prerequisites.append(str(prereq_id))
		assert_true((quest.prerequisites as Array).size() == prereqs.size(), "%s 前置已恢复" % quest_id)


func _quest_turnin_batch1_reach(quest_id: String) -> void:
	var saved: Dictionary = _quest_turnin_batch1_stash_prereqs([quest_id])
	_quest_turnin_reach(quest_id)
	_quest_turnin_batch1_restore_prereqs(saved)


func _quest_turnin_batch1_reach_many(quest_ids: Array) -> void:
	var saved: Dictionary = _quest_turnin_batch1_stash_prereqs(quest_ids)
	_quest_multi_turnin_reach(quest_ids)
	_quest_turnin_batch1_restore_prereqs(saved)


func _quest_turnin_batch1_single(quest_id: String, npc_id: String, expected_money: int) -> void:
	_quest_turnin_batch1_reach(quest_id)
	var quest: Variant = QuestSystem.get_quest(quest_id)
	var rewards: Dictionary = quest.rewards as Dictionary
	var reward_money: int = int(rewards.get("money", 0))
	assert_true(reward_money == expected_money, "%s rewards.money 是 %d" % [quest_id, expected_money])
	var before: int = MoneySystem.get_money()
	var started: bool = DialogueManager.start_dialogue(npc_id)
	assert_true(started, "%s 用 %s 开始交付对话" % [quest_id, npc_id])
	if started:
		assert_true(DialogueManager._current_dialogue_id == "quest_" + quest_id, "%s 播的是交付对话" % quest_id)
		_dialogue_finish_normally()
	assert_true(QuestSystem.get_quest_state(quest_id) == QuestSystem.QuestState.TURNED_IN, "%s 变为 TURNED_IN" % quest_id)
	assert_true(MoneySystem.get_money() == before + reward_money, "%s 金钱增加 %d" % [quest_id, reward_money])
	if quest_id == "first_harvest":
		assert_true(MoneySystem.get_money() == before + 200, "first_harvest 交付后金钱只 +200，没有多出 100")
	var after: int = MoneySystem.get_money()
	var replay: bool = DialogueManager.start_dialogue(npc_id)
	if replay:
		assert_true(DialogueManager._current_dialogue_id != "quest_" + quest_id, "%s 再对话不是交付" % quest_id)
		_dialogue_finish_normally()
	assert_true(MoneySystem.get_money() == after, "%s 再对话不再发钱" % quest_id)
	assert_true(QuestSystem.get_quest_state(quest_id) == QuestSystem.QuestState.TURNED_IN, "%s 再对话仍是 TURNED_IN" % quest_id)


func _quest_turnin_batch1_mayor_case() -> void:
	_quest_turnin_batch1_reach("first_harvest")
	var before: int = MoneySystem.get_money()
	var started: bool = DialogueManager.start_dialogue("mayor")
	assert_true(started, "first_harvest 完成后仍能找镇长说话")
	if started:
		assert_true(DialogueManager._current_dialogue_id != "quest_first_harvest", "用 mayor 开对话不会播放 quest_first_harvest")
		_dialogue_finish_normally()
	assert_true(MoneySystem.get_money() == before, "找镇长不给 first_harvest 的钱")
	assert_true(QuestSystem.get_quest_state("first_harvest") == QuestSystem.QuestState.COMPLETED, "找镇长后 first_harvest 仍是 COMPLETED")


func _quest_turnin_batch1_pair(quest_a: String, quest_b: String, npc_id: String, expected_sum: int) -> void:
	_quest_turnin_batch1_reach_many([quest_a, quest_b])
	var money_a: int = _quest_multi_turnin_reward_money(quest_a)
	var money_b: int = _quest_multi_turnin_reward_money(quest_b)
	assert_true(money_a + money_b == expected_sum, "%s 与 %s 的 money 之和是 %d" % [quest_a, quest_b, expected_sum])
	var before: int = MoneySystem.get_money()
	var started: bool = DialogueManager.start_dialogue(npc_id)
	assert_true(started, "%s 与 %s 一次对话开始" % [quest_a, quest_b])
	if started:
		var count_a: int = 0
		var count_b: int = 0
		for effect_value in DialogueManager._turn_in_effects:
			if effect_value is Dictionary:
				var effect: Dictionary = effect_value
				if str(effect.get("type", "")) == "complete_quest":
					var effect_quest := str(effect.get("quest_id", ""))
					if effect_quest == quest_a:
						count_a += 1
					elif effect_quest == quest_b:
						count_b += 1
		assert_true(count_a == 1 and count_b == 1, "%s 与 %s 各排一次 complete_quest" % [quest_a, quest_b])
		_dialogue_finish_normally()
	assert_true(QuestSystem.get_quest_state(quest_a) == QuestSystem.QuestState.TURNED_IN, "%s 已交付" % quest_a)
	assert_true(QuestSystem.get_quest_state(quest_b) == QuestSystem.QuestState.TURNED_IN, "%s 已交付" % quest_b)
	assert_true(MoneySystem.get_money() == before + expected_sum, "一次对话金钱 +%d" % expected_sum)
	var after: int = MoneySystem.get_money()
	assert_true(not QuestSystem.turn_in_quest(quest_a), "%s 再交返回 false" % quest_a)
	assert_true(not QuestSystem.turn_in_quest(quest_b), "%s 再交返回 false" % quest_b)
	assert_true(MoneySystem.get_money() == after, "再交钱不变")
	var replay: bool = DialogueManager.start_dialogue(npc_id)
	if replay:
		_dialogue_finish_normally()
	assert_true(MoneySystem.get_money() == after, "第二次对话不再发钱")
	assert_true(QuestSystem.get_quest_state(quest_a) == QuestSystem.QuestState.TURNED_IN, "第二次对话后 %s 仍是 TURNED_IN" % quest_a)
	assert_true(QuestSystem.get_quest_state(quest_b) == QuestSystem.QuestState.TURNED_IN, "第二次对话后 %s 仍是 TURNED_IN" % quest_b)


func _quest_turnin_batch1_blacksmith_interact() -> void:
	var saved_time: float = TimeManager.current_time
	_quest_turnin_batch1_reach_many(["mining_intro", "blacksmith_delivery"])
	var before: int = MoneySystem.get_money()
	TimeManager.current_time = 10.0
	var packed := load("res://src/entities/npc/NPC.tscn") as PackedScene
	assert_true(packed != null, "NPC 场景可以加载")
	var tom = null
	if packed != null:
		tom = packed.instantiate() as NPC
		tom.npc_id = "blacksmith_tom"
		add_child(tom)
		assert_true(tom.can_interact(), "上午的铁匠汤姆可以交互")
		tom.interact()
		var early_ui := get_tree().root.find_child("ToolUpgradeUI", true, false)
		assert_true(DialogueManager.is_in_dialogue(), "待交付时铁匠交互进入对话")
		assert_true(early_ui == null or not early_ui.visible, "待交付时没有可见的工具升级界面")
		_dialogue_finish_normally()
		assert_true(MoneySystem.get_money() == before + 550, "交付后金币正好 +550")
		assert_true(QuestSystem.get_quest_state("mining_intro") == QuestSystem.QuestState.TURNED_IN, "mining_intro 已交付")
		assert_true(QuestSystem.get_quest_state("blacksmith_delivery") == QuestSystem.QuestState.TURNED_IN, "blacksmith_delivery 已交付")
		if tom.is_interacting:
			tom.end_interaction()
		TimeManager.current_time = 10.0
		if tom.schedule:
			tom.schedule.update(TimeManager.current_time, TimeManager.current_day, TimeManager.current_season)
		tom.is_resting = false
		assert_true(tom.can_interact(), "交付后上午的铁匠汤姆可以交互")
		var leftover := get_tree().root.find_child("ToolUpgradeUI", true, false)
		while leftover != null and is_instance_valid(leftover):
			if leftover.has_method("close"):
				leftover.close()
			if is_instance_valid(leftover):
				leftover.free()
			leftover = get_tree().root.find_child("ToolUpgradeUI", true, false)
		var after: int = MoneySystem.get_money()
		tom.interact()
		var smith_ui := get_tree().root.find_child("ToolUpgradeUI", true, false)
		assert_true(smith_ui != null and smith_ui.visible, "交付后再交互打开工具升级界面")
		assert_true(not DialogueManager.is_in_dialogue(), "交付后再交互不进入对话")
		assert_true(MoneySystem.get_money() == after, "再交互金币不变")
		if smith_ui and smith_ui.has_method("close"):
			smith_ui.close()
		tom.free()
		if smith_ui and is_instance_valid(smith_ui):
			smith_ui.free()
	TimeManager.current_time = saved_time


## 汤姆有待交任务、但交付对话开不起来时，退回工具升级界面，不能按了没反应。
func _quest_turnin_batch1_blacksmith_fallback() -> void:
	var saved_time: float = TimeManager.current_time
	_quest_turnin_batch1_reach_many(["mining_intro", "blacksmith_delivery"])
	var before: int = MoneySystem.get_money()
	TimeManager.current_time = 10.0
	var packed := load("res://src/entities/npc/NPC.tscn") as PackedScene
	assert_true(packed != null, "NPC 场景可以加载")
	if packed == null:
		TimeManager.current_time = saved_time
		return
	var tom := packed.instantiate() as NPC
	tom.npc_id = "blacksmith_tom"
	add_child(tom)
	assert_true(DialogueManager.has_pending_turn_in("blacksmith_tom"), "汤姆有待交任务")
	var source_id: String = str(DialogueManager.DIALOGUE_ID_ALIASES.get("blacksmith_tom", "blacksmith_tom"))
	var saved_dialogue: Variant = DialogueManager._dialogue_data.get(source_id)
	DialogueManager._dialogue_data.erase(source_id)
	assert_true(not DialogueManager.start_dialogue("blacksmith_tom"), "拿掉铁匠对话数据后 start_dialogue 返回 false")
	assert_true(tom.can_interact(), "上午的铁匠汤姆可以交互")
	tom.interact()
	var smith_ui := get_tree().root.find_child("ToolUpgradeUI", true, false)
	assert_true(not DialogueManager.is_in_dialogue(), "交付对话开失败时不卡在对话里")
	assert_true(smith_ui != null and smith_ui.visible, "交付对话开失败时退回工具升级界面")
	assert_true(MoneySystem.get_money() == before, "开失败不发奖励")
	assert_true(QuestSystem.get_quest_state("blacksmith_delivery") == QuestSystem.QuestState.COMPLETED, "开失败任务仍待交")
	if saved_dialogue != null:
		DialogueManager._dialogue_data[source_id] = saved_dialogue
	if smith_ui and smith_ui.has_method("close"):
		smith_ui.close()
	if smith_ui and is_instance_valid(smith_ui):
		smith_ui.free()
	if tom.is_interacting:
		tom.end_interaction()
	tom.free()
	TimeManager.current_time = saved_time


## 回退只看「是否在汤姆的交付对话里」：卡在别人的对话里时，按汤姆也要退回工具升级界面。
func _quest_turnin_batch1_blacksmith_other_dialogue() -> void:
	var saved_time: float = TimeManager.current_time
	_quest_turnin_batch1_reach_many(["mining_intro", "blacksmith_delivery"])
	var before: int = MoneySystem.get_money()
	TimeManager.current_time = 10.0
	assert_true(not DialogueManager.is_in_turn_in_dialogue("blacksmith_tom"), "没在对话时不算在汤姆的交付对话里")
	assert_true(DialogueManager.start_dialogue("blacksmith_tom"), "汤姆有待交任务时交付对话能开")
	assert_true(DialogueManager.is_in_turn_in_dialogue("blacksmith_tom"), "汤姆的交付对话算在汤姆的交付对话里")
	assert_true(not DialogueManager.is_in_turn_in_dialogue("farmer_joe"), "汤姆的交付对话不算乔的交付对话")
	DialogueManager.force_end_dialogue()
	assert_true(DialogueManager.start_dialogue("farmer_joe"), "乔的普通对话能开")
	assert_true(DialogueManager.is_in_dialogue(), "乔的对话进行中")
	assert_true(not DialogueManager.is_in_turn_in_dialogue("blacksmith_tom"), "乔的对话不算汤姆的交付对话")
	assert_true(not DialogueManager.is_in_turn_in_dialogue("farmer_joe"), "乔的普通对话不算交付对话")
	var packed := load("res://src/entities/npc/NPC.tscn") as PackedScene
	assert_true(packed != null, "NPC 场景可以加载")
	if packed == null:
		DialogueManager.force_end_dialogue()
		TimeManager.current_time = saved_time
		return
	var tom := packed.instantiate() as NPC
	tom.npc_id = "blacksmith_tom"
	add_child(tom)
	assert_true(tom.can_interact(), "上午的铁匠汤姆可以交互")
	tom.interact()
	var smith_ui := get_tree().root.find_child("ToolUpgradeUI", true, false)
	assert_true(smith_ui != null and smith_ui.visible, "卡在乔的对话里按汤姆，退回工具升级界面")
	assert_true(not DialogueManager.is_in_turn_in_dialogue("blacksmith_tom"), "汤姆的交付对话没有开起来")
	DialogueManager.force_end_dialogue()
	assert_true(MoneySystem.get_money() == before, "没交付不发奖励")
	assert_true(QuestSystem.get_quest_state("blacksmith_delivery") == QuestSystem.QuestState.COMPLETED, "任务仍待交")
	if smith_ui and smith_ui.has_method("close"):
		smith_ui.close()
	if smith_ui and is_instance_valid(smith_ui):
		smith_ui.free()
	if tom.is_interacting:
		tom.end_interaction()
	tom.free()
	TimeManager.current_time = saved_time


func _quest_turnin_batch1_names() -> void:
	_quest_turnin_batch1_name("fisherman_catch", "fisherman_old_jack", "老渔夫·杰克")
	_quest_turnin_batch1_name("mining_intro", "blacksmith_tom", "铁匠·汤姆")
	_quest_turnin_batch1_name("first_harvest", "farmer_joe", "农夫·乔")


func _quest_turnin_batch1_name(quest_id: String, giver_id: String, giver_name: String) -> void:
	var quest: Variant = QuestSystem.get_quest(quest_id)
	var giver := str(quest.quest_giver)
	assert_true(giver == giver_id, "%s 的 quest_giver 是 %s" % [quest_id, giver_id])
	var prompt := QuestTracker.turn_in_prompt(quest_id, giver, true)
	assert_true(prompt == "去找 %s 提交" % giver_name, "%s 提示含 %s" % [quest_id, giver_name])
	assert_true(not (giver_id in prompt), "%s 提示不含 %s" % [quest_id, giver_id])
