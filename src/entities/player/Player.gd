extends CharacterBody2D
class_name Player

# 移动速度
@export var speed: float = 150.0

# 方向枚举
enum Direction { DOWN, UP, LEFT, RIGHT }

# 当前方向
var current_direction: Direction = Direction.DOWN

# 动画状态
var is_walking: bool = false

# NPC交互
var npc_in_range: NPC = null
var nearby_npcs: Array[NPC] = []
var animal_in_range: Animal = null
var nearby_animals: Array[Animal] = []

# 建筑交互
var building_in_range: Node = null

# 对话/商店刚结束时，要先松开交互键才会再次交互（BUG-20）
var _interact_needs_release := false
## After a dialogue closes, a second E/Space within this window is taken as part of
## closing it, not as "talk again" (BUG-26 residual: the line after the last one).
const DIALOGUE_RETALK_COOLDOWN_MS := 600
const DIRT_PATH_ITEM_ID := "dirt_path"
var _interact_blocked_until_msec := 0
## A direction key still held from walking into the previous map's exit would
## carry the player past the arrival spot (BUG-37); ignore it until released.
var _move_needs_release := false

# 战斗组件
var combat: PlayerCombat

# 工具管理器
var tool_manager: ToolManager = null

# 交互检测区域
var interaction_range: float = 32.0

# 节点引用
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var camera: Camera2D = $Camera2D
@onready var interaction_area: Area2D = $InteractionArea

# 4 列 × 4 行，行顺序 下 / 上 / 左 / 右。走路循环 0–3 列，8fps。站立用第 0 列。
const SHEET_COLUMNS := 4
const WALK_FPS := 8.0
var _walk_accum := 0.0
var _walk_frame := 0
var _physics_delta := 0.0

static func sheet_frame(direction: Direction, walk_col: int) -> int:
	return int(direction) * SHEET_COLUMNS + posmod(walk_col, SHEET_COLUMNS)

func _ready() -> void:
	# 初始化相机
	if camera:
		camera.enabled = true
		camera.make_current()
	# 设置初始帧（朝下站立，第 0 列）
	if sprite:
		sprite.frame = sheet_frame(current_direction, 0)
		sprite.flip_h = false
	# 初始化战斗系统
	_setup_combat()
	# 初始化工具管理器
	_setup_tool_manager()
	# 设置交互区域
	_setup_interaction_area()
	# 添加到玩家组
	add_to_group("player")
	GameManager.register_player(self)
	_move_needs_release = InputManager.get_movement_vector() != Vector2.ZERO

func _physics_process(delta: float) -> void:
	_physics_delta = delta
	if GameManager.current_state != GameManager.GameState.PLAYING:
		# The E/Space press that closes a dialogue or shop is still "just pressed"
		# when control comes back here; without this it re-talks to the NPC and the
		# shop reopens (BUG-20). Wait until the key is released.
		_interact_needs_release = true
		if GameManager.current_state == GameManager.GameState.DIALOGUE:
			_interact_blocked_until_msec = Time.get_ticks_msec() + DIALOGUE_RETALK_COOLDOWN_MS
		velocity = Vector2.ZERO
		# 对话/商店等非游戏状态下停在原地，不要原地踏步。
		is_walking = false
		_update_animation()
		return
	# 挥工具期间站定，挥完立刻恢复（按住的方向键会直接接着走）
	if is_tool_locked():
		velocity = Vector2.ZERO
		is_walking = false
		_update_animation()
		_handle_tool_input()
		return
	# 获取输入方向
	var input_direction := _get_input_direction()
	if _move_needs_release:
		if input_direction == Vector2.ZERO:
			_move_needs_release = false
		else:
			input_direction = Vector2.ZERO

	# 更新速度
	velocity = input_direction * speed

	# 更新方向和动画
	_update_direction(input_direction)
	_update_animation()

	# 移动
	var start_pos := global_position
	move_and_slide()
	_update_npc_squeeze(input_direction, start_pos)

	# 处理NPC交互
	_handle_interaction()

	# 处理战斗输入
	_handle_combat_input()

	# 处理工具切换输入
	_handle_tool_input()

func _get_input_direction() -> Vector2:
	return InputManager.get_movement_vector()

func _update_direction(input_direction: Vector2) -> void:
	if input_direction == Vector2.ZERO:
		is_walking = false
		return

	is_walking = true

	var previous_direction := current_direction
	# 根据主要方向更新当前方向
	if abs(input_direction.x) > abs(input_direction.y):
		current_direction = Direction.LEFT if input_direction.x < 0 else Direction.RIGHT
	else:
		current_direction = Direction.UP if input_direction.y < 0 else Direction.DOWN
	if current_direction != previous_direction and tool_manager:
		tool_manager.update_pose()

func _update_animation() -> void:
	var col := _advance_walk_column()
	# 场景里的旧条带动画会改 frame / flip_h。新的四方向 sheet 只靠帧号。
	if animation_player and animation_player.is_playing():
		animation_player.stop(true)
	if sprite == null:
		return
	sprite.frame = sheet_frame(current_direction, col)
	sprite.flip_h = false

func _advance_walk_column() -> int:
	if not is_walking:
		_walk_accum = 0.0
		_walk_frame = 0
		return 0
	var step := 1.0 / WALK_FPS
	_walk_accum += _physics_delta
	var guard := 0
	while _walk_accum >= step and guard < 16:
		_walk_accum -= step
		_walk_frame = (_walk_frame + 1) % SHEET_COLUMNS
		guard += 1
	return _walk_frame

# 设置玩家位置（用于传送等）
func set_spawn_position(pos: Vector2) -> void:
	global_position = pos

# 处理NPC交互
func _handle_interaction() -> void:
	if _interact_needs_release:
		# A quick tap (xdotool, fast fingers) delivers press and release in the same
		# frame: the key is never seen held, but is_action_just_pressed is still true
		# on the first PLAYING physics frame, so the closing press restarted the
		# dialogue (BUG-26). Swallow that press too; Space is also ui_accept.
		if _interact_key_active():
			return
		_interact_needs_release = false
	if Time.get_ticks_msec() < _interact_blocked_until_msec:
		return
	if Input.is_action_just_pressed("interact"):
		_dispatch_interact()

## Space / E 按下后的交互顺序。NPC 优先。出货箱在可耕地面前让给地块工具。
func _dispatch_interact() -> void:
	_refresh_nearest_npc()
	_refresh_nearest_animal()
	if npc_in_range and npc_in_range.interactable:
		_interact_with_npc()
	elif building_in_range and building_in_range.has_method("interact"):
		if station_interact_yields_to_tool(building_in_range):
			_use_tool_on_target()
		else:
			building_in_range.interact()
	else:
		# 农场池塘岸边拿着水壶：装满。人在钓鱼点里时仍交给 FishingSpot，避免弹两次。
		var farm := _find_farm_scene()
		if farm != null and farm.has_method("try_refill_watering_can_at_pond") and bool(farm.call("try_refill_watering_can_at_pond", self)):
			return
		# 使用工具进行交互
		_use_tool_on_target()

func _interact_key_active() -> bool:
	for action in [&"interact", &"ui_accept"]:
		if Input.is_action_pressed(action) or Input.is_action_just_pressed(action):
			return true
	return false

## 收起工具时，手里的食物用交互键吃掉。拿着工具时不吃。
## 返回 Inventory.EAT_* 。不是食物时返回 EAT_NOT_EDIBLE，调用方继续挥工具。
func try_eat_held_item() -> int:
	if tool_manager == null or not tool_manager.is_using_hotbar_item():
		return Inventory.EAT_NOT_EDIBLE
	return Inventory.use_selected_item()

## 出货箱/工作台旁按 Space：手持锄头、水壶、斧、镐、镰，且面前格子在田里、
## 不是这两件本体所占的那一格时，先用工具。空手、鱼竿，或面前就是本体/田外，才打开面板。
func station_interact_yields_to_tool(station: Node) -> bool:
	if station == null or not _is_hoe_priority_station(station):
		return false
	if not _held_tool_acts_on_plot():
		return false
	var ahead: Vector2 = global_position + _get_direction_vector() * interaction_range
	if _station_solid_covers_point(station, ahead):
		return false
	var farm := _find_farm_scene()
	if farm == null:
		return false
	var origin_value = farm.get("PLOT_ORIGIN")
	var spacing_value = farm.get("PLOT_SPACING")
	if origin_value == null or spacing_value == null:
		return false
	var facing_coord := Vector2i(-1, -1)
	facing_coord = farm.get_facing_plot_coord(global_position, _get_direction_vector())
	if facing_coord.x < 0:
		return false
	var origin: Vector2 = origin_value
	var spacing := float(spacing_value)
	var root := farm as Node2D
	var origin_world := root.global_position if root != null else Vector2.ZERO
	var center := origin_world + origin + Vector2(facing_coord) * spacing
	return not _station_solid_covers_point(station, center)


func _is_hoe_priority_station(station: Node) -> bool:
	var script := station.get_script() as Script
	if script == null:
		return false
	var path := str(script.resource_path)
	return path.ends_with("/ShippingBin.gd") or path.ends_with("/Workbench.gd")


func _held_tool_acts_on_plot() -> bool:
	if tool_manager == null:
		return false
	match tool_manager.get_current_tool_type():
		ToolManager.ToolType.HOE, ToolManager.ToolType.WATERING_CAN, ToolManager.ToolType.AXE, ToolManager.ToolType.PICKAXE, ToolManager.ToolType.SICKLE:
			return true
		_:
			return false


func _station_solid_covers_point(station: Node, point: Vector2) -> bool:
	var shape_node := station.get_node_or_null("SolidBody/CollisionShape2D") as CollisionShape2D
	if shape_node == null:
		return false
	var rect := shape_node.shape as RectangleShape2D
	if rect == null:
		return false
	var half := rect.size * 0.5
	return Rect2(shape_node.global_position - half, rect.size).has_point(point)


## 从 node 沿父节点查找：当前场景或玩家自己挂在农舍下，都算室内。
func _is_inside_player_house(node: Node) -> bool:
	var current: Node = node
	while current != null:
		if current is PlayerHouse:
			return true
		var script: Script = current.get_script() as Script
		if script != null:
			var path: String = str(script.resource_path)
			if path.ends_with("/PlayerHouse.gd"):
				return true
		current = current.get_parent()
	return false


## 使用工具与目标交互
func _use_tool_on_target() -> void:
	if tool_manager == null:
		return

	# 空手拿着食物：空格/交互回体力，不挥工具、不播种。
	if try_eat_held_item() != Inventory.EAT_NOT_EDIBLE:
		return

	# 农舍里不挥工具、不扣体力、不播挥动。床和升级站仍走各自的交互。
	var house_scene: Node = get_tree().current_scene
	if _is_inside_player_house(house_scene) or _is_inside_player_house(self):
		return

	_play_use_feedback()

	# 面前是矿石（农场 OreNorth/OreSouth、矿洞）：镐子走 Pickaxe.use → Ore.take_damage，
	# 和矿洞同一套扣体力/血条/掉落；其它工具只提示。放在田格判断前，矿石压着田格也不会翻地。
	var facing_ore := _find_facing_ore()
	if facing_ore != null:
		_use_tool_on_ore(facing_ore)
		return

	# pave1b 自铺土路：放在矿石之后、田格之前。
	# - 收起工具、快捷栏选着土路：在面前 64px 世界格铺路，成功才扣 1 个。
	# - 镐子或锄头对着玩家铺的路：拆掉退回 1 个，不再往下走耕地/敲石头。
	var path_farm := _find_farm_scene()
	if path_farm != null and path_farm.has_method("try_place_path"):
		var path_cell: Vector2i = path_farm.get_facing_path_cell(global_position, _get_direction_vector())
		if tool_manager.is_using_hotbar_item() and Inventory.get_selected_item_id() == DIRT_PATH_ITEM_ID:
			if Inventory.has_item(DIRT_PATH_ITEM_ID, 1) and bool(path_farm.try_place_path(path_cell)):
				Inventory.remove_item(DIRT_PATH_ITEM_ID, 1)
			return
		var held_tool := tool_manager.get_current_tool_type()
		if (held_tool == ToolManager.ToolType.PICKAXE or held_tool == ToolManager.ToolType.HOE) and FarmState.has_player_path(path_cell):
			if not Inventory.can_add_item(DIRT_PATH_ITEM_ID, 1):
				UIManager.show_toast("背包已满", {}, "info")
				return
			if bool(path_farm.try_remove_path(path_cell)):
				Inventory.add_item(DIRT_PATH_ITEM_ID, 1)
			return

	# 农场：按格子选“脚下那格的前一格”（BUG：四个方向只锄出 3 格）
	var farm := _find_farm_scene()
	var facing_coord := Vector2i(-1, -1)
	if farm:
		facing_coord = farm.get_facing_plot_coord(global_position, _get_direction_vector())
		# 站在田里的杂物上朝田外挥时，面向格会落到网格外。锄头会误报「这里不能耕地」，
		# 斧头、镐子、水壶则什么都不提示。这一下改打脚下那格：用错工具给专属文案，
		# 不翻地、不扣体力、不挥空。脚下没有杂物的田外草地/土路仍走下面的分支。
		if facing_coord.x < 0:
			var standing: Vector2i = farm.get_standing_plot_coord(global_position)
			if standing.x >= 0 and not FarmState.get_debris(standing).is_empty():
				facing_coord = standing
		if facing_coord.x >= 0:
			# 田格上的镐子挥空：没打中矿石，格子上也没有杂物。付不起就不挥。
			# 清石头仍只走 perform_farm_action 的 2 点；打中矿石已在上面 return。
			var pickaxe_whiff: bool = _is_pickaxe_plot_whiff(facing_coord)
			if pickaxe_whiff and not _pickaxe_whiff_affordable():
				UIManager.show_toast("体力不足", {}, "info")
				return
			var action: Dictionary = farm.perform_farm_action(facing_coord, tool_manager.get_current_tool_type())
			# 田格挥空只留 Farm 给的「这里没有石头」（守卫窗口内 message 为空，也不补「没打中」）。
			if pickaxe_whiff and not bool(action.get("success", false)) and str(action.get("message", "")) != "体力不足":
				_spend_pickaxe_whiff(false)
			return
		# BUG-9: 面向田地网格外（草地/土路，脚下不是杂物）时锄头要有提示。不翻地、不扣体力。其它工具仍走下面的探测。
		if tool_manager.get_current_tool_type() == ToolManager.ToolType.HOE:
			UIManager.show_toast("这里不能耕地", {}, "info")
			return

	# 草地 / 网格外：镐子挥空同样扣一次。打中矿石的分支已经 return，不会扣第二次。
	if tool_manager.get_current_tool_type() == ToolManager.ToolType.PICKAXE:
		if not _pickaxe_whiff_affordable():
			UIManager.show_toast("体力不足", {}, "info")
			return
		_spend_pickaxe_whiff()

	# 获取面向位置的目标
	var target_pos = global_position + _get_direction_vector() * interaction_range

	# 检测目标位置的土壤
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsPointQueryParameters2D.new()
	query.position = target_pos
	query.collide_with_areas = true
	query.collide_with_bodies = true

	var results = space_state.intersect_point(query)

	for result in results:
		var collider = result.collider
		if collider is FarmPlot:
			if farm:
				continue  # facing out of the field: don't fall back to the plot under our own feet
			var scene := get_tree().current_scene
			if scene and scene.has_method("perform_farm_action"):
				scene.perform_farm_action(collider.grid_coord, tool_manager.get_current_tool_type())
			return
		if collider is Soil:
			tool_manager.use_tool(collider)
			return
		elif collider.get_parent() is Soil:
			tool_manager.use_tool(collider.get_parent())
			return

	# 如果没有找到土壤，尝试使用工具（如钓鱼）
	tool_manager.use_tool(null)

## 面向点上还能挖的矿石（Ore 的 Area2D 或它的 SolidBody）。
func _find_facing_ore() -> Ore:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = global_position + _get_direction_vector() * interaction_range
	query.collide_with_areas = true
	query.collide_with_bodies = true
	for result in get_world_2d().direct_space_state.intersect_point(query):
		var collider: Object = result.collider
		var ore := collider as Ore
		if ore == null and collider is Node and (collider as Node).get_parent() is Ore:
			ore = (collider as Node).get_parent() as Ore
		if ore != null and ore.can_mine():
			return ore
	return null

func _use_tool_on_ore(ore: Ore) -> void:
	if tool_manager.get_current_tool_type() != ToolManager.ToolType.PICKAXE:
		UIManager.show_toast("需要镐子才能挖矿石", {}, "info")
		return
	if tool_manager.use_tool(ore):
		return
	var pickaxe = tool_manager.tools.get(ToolManager.ToolType.PICKAXE)
	if pickaxe != null and not pickaxe.is_mining and StaminaManager.current_stamina < pickaxe.energy_cost:
		UIManager.show_toast("体力不足", {}, "info")

## 面前这格没有杂物时，镐子才算挥空。石头、树枝等仍交给 perform_farm_action。
func _is_pickaxe_plot_whiff(coord: Vector2i) -> bool:
	if tool_manager == null or tool_manager.get_current_tool_type() != ToolManager.ToolType.PICKAXE:
		return false
	return FarmState.get_debris(coord).is_empty()


func _pickaxe_energy_cost() -> int:
	if tool_manager == null:
		return 0
	var pickaxe: Pickaxe = tool_manager.tools.get(ToolManager.ToolType.PICKAXE) as Pickaxe
	if pickaxe == null:
		return 0
	return pickaxe.energy_cost


func _pickaxe_whiff_affordable() -> bool:
	var cost: int = _pickaxe_energy_cost()
	if cost <= 0:
		return true
	return StaminaManager.current_stamina >= float(cost)


func _spend_pickaxe_whiff(show_toast: bool = true) -> void:
	var cost: int = _pickaxe_energy_cost()
	if cost > 0:
		StaminaManager.use_stamina(float(cost))
	if show_toast:
		UIManager.show_toast("没打中", {}, "info")

## BUG-21: villagers are solid, but when they crowd the player (three of them share
## the plaza target by the fountain) WASD looked dead. Like Stardew, pushing into a
## villager for a moment lets the player squeeze past; it's solid again once apart.
const NPC_SQUEEZE_SECONDS := 0.25
const NPC_SQUEEZE_CLEAR_DISTANCE := 40.0
var _npc_push_time := {}  # NPC -> seconds spent pushing into it without getting anywhere
var _npc_passing: Array[PhysicsBody2D] = []

func _update_npc_squeeze(input_direction: Vector2, start_pos: Vector2) -> void:
	var delta := get_physics_process_delta_time()
	for i in range(_npc_passing.size() - 1, -1, -1):
		var npc := _npc_passing[i]
		if not is_instance_valid(npc) or npc.global_position.distance_to(global_position) > NPC_SQUEEZE_CLEAR_DISTANCE:
			if is_instance_valid(npc):
				remove_collision_exception_with(npc)
				npc.remove_collision_exception_with(self)
			_npc_passing.remove_at(i)
	if input_direction == Vector2.ZERO:
		_npc_push_time.clear()
		return
	var expected := speed * delta
	var stuck := global_position.distance_to(start_pos) < expected * 0.5
	var pushing := {}
	for i in get_slide_collision_count():
		var npc := get_slide_collision(i).get_collider() as NPC
		if npc and stuck and not _npc_passing.has(npc):
			pushing[npc] = float(_npc_push_time.get(npc, 0.0)) + delta
	_npc_push_time = pushing
	for npc in pushing:
		if pushing[npc] >= NPC_SQUEEZE_SECONDS:
			add_collision_exception_with(npc)
			npc.add_collision_exception_with(self)
			_npc_passing.append(npc)
			_npc_push_time.erase(npc)

## Farm scene that owns the plot grid: an ancestor (or the current scene) with get_facing_plot_coord.
func _find_farm_scene() -> Node:
	var node: Node = get_parent()
	while node:
		if node.has_method("get_facing_plot_coord"):
			return node
		node = node.get_parent()
	var scene := get_tree().current_scene
	return scene if scene and scene.has_method("get_facing_plot_coord") else null

## 使用工具/物品时的动作反馈：手里的工具朝面向方向挥一下，身体往前一探。
## 只动 ToolManager 的旋转和 Sprite 的位置/缩放，结束后复原，不影响移动和判定。
var _use_tween: Tween = null
const USE_LUNGE := 4.0
## Swing = 0.07 + 0.09 + 0.12 s (see _play_use_feedback). The player can't walk meanwhile.
const TOOL_SWING_SECONDS := 0.28
var _tool_lock_until_msec := 0

func is_tool_locked() -> bool:
	return Time.get_ticks_msec() < _tool_lock_until_msec

func _play_use_feedback() -> void:
	_tool_lock_until_msec = Time.get_ticks_msec() + int(TOOL_SWING_SECONDS * 1000.0)
	if sprite == null:
		return
	if _use_tween and _use_tween.is_valid():
		_use_tween.kill()
	var base_scale := SPRITE_BASE_SCALE
	sprite.position = Vector2.ZERO
	sprite.scale = base_scale
	var forward := _get_direction_vector()
	var swing := -1.0 if current_direction == Direction.LEFT else 1.0
	_use_tween = create_tween()
	# 抬手（0.07s）→ 挥下（0.09s）→ 收回（0.12s）
	_use_tween.set_parallel(true)
	_use_tween.tween_property(sprite, "position", -forward * 1.0, 0.07)
	if tool_manager:
		tool_manager.rotation = 0.0
		_use_tween.tween_property(tool_manager, "rotation", -0.5 * swing, 0.07)
	_use_tween.chain().tween_property(sprite, "position", forward * USE_LUNGE, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_use_tween.tween_property(sprite, "scale", base_scale * Vector2(1.06, 0.94), 0.09)
	if tool_manager:
		_use_tween.tween_property(tool_manager, "rotation", 1.0 * swing, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_use_tween.chain().tween_property(sprite, "position", Vector2.ZERO, 0.12)
	_use_tween.tween_property(sprite, "scale", base_scale, 0.12)
	if tool_manager:
		_use_tween.tween_property(tool_manager, "rotation", 0.0, 0.12)

## Idle breathing: a slow, subtle stretch of the sprite while standing still.
## Visual only (Sprite2D scale/position); the body, collision, y-sort origin and the
## tool holder are untouched. The feet stay put because the stretch is anchored at
## the frame bottom. Off while walking, swinging a tool, outside PLAYING (dialogue,
## shop, menus) and with reduce_motion.
const BREATH_PERIOD := 2.2
const BREATH_AMOUNT := 0.025
const SPRITE_BASE_SCALE := Vector2(0.5, 0.5)  # player_sheet cells are already 80×132
const SPRITE_FEET_Y := 32.0  # frame bottom, in texture pixels below the sprite centre
var _breath_time := 0.0
var _breathing := false

var _target_highlight: TargetHighlight = null

func _process(delta: float) -> void:
	_update_idle_breathing(delta)
	_update_target_highlight()

func _exit_tree() -> void:
	if _target_highlight != null and is_instance_valid(_target_highlight):
		_target_highlight.queue_free()
		_target_highlight = null

func _update_target_highlight() -> void:
	if _target_highlight == null:
		var scene: Node = get_tree().current_scene
		if scene == null:
			return
		_target_highlight = TargetHighlight.new()
		scene.add_child(_target_highlight)
	var farm := _find_farm_scene()
	if farm == null or not _held_tool_acts_on_plot():
		_target_highlight.hide_cell()
		return
	var facing: Vector2i = farm.get_facing_plot_coord(global_position, _get_direction_vector())
	if facing.x < 0:
		_target_highlight.hide_cell()
		return
	var origin_value: Variant = farm.get("PLOT_ORIGIN")
	var spacing_value: Variant = farm.get("PLOT_SPACING")
	if origin_value == null or spacing_value == null:
		_target_highlight.hide_cell()
		return
	var origin: Vector2 = origin_value
	var spacing: float = float(spacing_value)
	var farm_root := farm as Node2D
	if farm_root == null:
		_target_highlight.hide_cell()
		return
	var center: Vector2 = farm_root.global_position + TargetHighlight.cell_center(origin, spacing, facing)
	_target_highlight.show_cell(center, spacing)

func is_breathing() -> bool:
	return _breathing

func _update_idle_breathing(delta: float) -> void:
	if sprite == null:
		return
	var swinging := _use_tween != null and _use_tween.is_running()
	var reduce_motion := UserSettings != null and bool(UserSettings.get_value("accessibility", "reduce_motion", false))
	var idle := (GameManager.current_state == GameManager.GameState.PLAYING
		and not is_walking and not is_tool_locked() and not swinging and not reduce_motion)
	if not idle:
		if _breathing:
			_breathing = false
			_breath_time = 0.0
			if not swinging:  # the swing tween owns the sprite while it runs
				sprite.scale = SPRITE_BASE_SCALE
				sprite.position = Vector2.ZERO
		return
	_breathing = true
	_breath_time = fmod(_breath_time + delta, BREATH_PERIOD)
	# 0 at the start of each cycle, so starting/stopping never pops.
	var k := BREATH_AMOUNT * 0.5 * (1.0 - cos(TAU * _breath_time / BREATH_PERIOD))
	sprite.scale = Vector2(SPRITE_BASE_SCALE.x, SPRITE_BASE_SCALE.y * (1.0 + k))
	sprite.position = Vector2(0.0, -SPRITE_FEET_Y * SPRITE_BASE_SCALE.y * k)

# 与NPC交互
func _interact_with_npc() -> void:
	if not npc_in_range:
		return

	# NPC面向玩家
	npc_in_range.face_position(global_position)
	npc_in_range.interact()

	print("[Player] Interacting with %s" % npc_in_range.npc_name)

	# 发送交互信号
	var event_bus = get_node_or_null("/root/EventBus")
	if event_bus and event_bus.social:
		event_bus.social.npc_interacted.emit(npc_in_range)

## 初始化战斗系统
func _setup_combat() -> void:
	combat = PlayerCombat.new()
	add_child(combat)
	combat.initialize(self)
	print("[Player] Combat system initialized")

## 初始化工具管理器
func _setup_tool_manager() -> void:
	tool_manager = ToolManager.new()
	tool_manager.name = "ToolManager"
	add_child(tool_manager)
	tool_manager.initialize(self)
	print("[Player] Tool manager initialized")

## 设置交互区域
func _setup_interaction_area() -> void:
	if interaction_area:
		interaction_area.body_entered.connect(_on_interaction_body_entered)
		interaction_area.body_exited.connect(_on_interaction_body_exited)
		interaction_area.area_entered.connect(_on_interaction_area_entered)
		interaction_area.area_exited.connect(_on_interaction_area_exited)

## 交互区域进入
func _on_interaction_body_entered(body: Node) -> void:
	if body is NPC:
		register_nearby_npc(body)

## 交互区域离开
func _on_interaction_body_exited(body: Node) -> void:
	if body is NPC:
		unregister_nearby_npc(body)

func register_nearby_npc(npc: NPC) -> void:
	if npc == null or nearby_npcs.has(npc):
		return
	nearby_npcs.append(npc)
	_refresh_nearest_npc()

func unregister_nearby_npc(npc: NPC) -> void:
	nearby_npcs.erase(npc)
	_refresh_nearest_npc()

func _refresh_nearest_npc() -> void:
	var nearest: NPC = null
	var nearest_distance := INF
	for npc in nearby_npcs.duplicate():
		if not is_instance_valid(npc):
			nearby_npcs.erase(npc)
			continue
		var distance := global_position.distance_squared_to(npc.global_position)
		if distance < nearest_distance:
			nearest = npc
			nearest_distance = distance
	npc_in_range = nearest

func register_nearby_animal(animal: Animal) -> void:
	if animal == null or nearby_animals.has(animal):
		return
	nearby_animals.append(animal)
	_refresh_nearest_animal()

func unregister_nearby_animal(animal: Animal) -> void:
	nearby_animals.erase(animal)
	_refresh_nearest_animal()

func _refresh_nearest_animal() -> void:
	var nearest: Animal = null
	var nearest_distance := INF
	for animal in nearby_animals.duplicate():
		if not is_instance_valid(animal):
			nearby_animals.erase(animal)
			continue
		var distance := global_position.distance_squared_to(animal.global_position)
		if distance < nearest_distance:
			nearest = animal
			nearest_distance = distance
	animal_in_range = nearest

## 交互区域（Area2D）进入
func _on_interaction_area_entered(area: Area2D) -> void:
	# 可以在这里处理与Area2D的交互
	pass

## 交互区域（Area2D）离开
func _on_interaction_area_exited(area: Area2D) -> void:
	pass

## 获取面向方向的向量
func get_direction() -> Vector2:
	return _get_direction_vector()

## 处理战斗输入
func _handle_combat_input() -> void:
	# 战斗未纳入当前可玩切片。
	return

## 处理工具切换输入。1–6 直选（tool_1..tool_6），Q/R 仍循环。
func _handle_tool_input() -> void:
	if tool_manager == null:
		return
	for slot in ToolManager.TOOL_HOTKEY_ORDER.size():
		if Input.is_action_just_pressed("tool_%d" % (slot + 1)):
			tool_manager.equip_tool_by_hotkey(slot)
			return
	if Input.is_action_just_pressed("tool_previous"):
		tool_manager.previous_tool()
	elif Input.is_action_just_pressed("tool_next"):
		tool_manager.next_tool()

## 获取方向向量
func _get_direction_vector() -> Vector2:
	match current_direction:
		Direction.DOWN:
			return Vector2.DOWN
		Direction.UP:
			return Vector2.UP
		Direction.LEFT:
			return Vector2.LEFT
		Direction.RIGHT:
			return Vector2.RIGHT
		_:
			return Vector2.DOWN

func get_facing_vector() -> Vector2:
	return _get_direction_vector()

## 受到伤害
func take_damage(damage: int, source: Node = null) -> void:
	if combat:
		combat.take_damage(damage, source)

## 治疗
func heal(amount: int) -> void:
	if combat:
		combat.heal(amount)

## 获取当前生命值
func get_current_health() -> int:
	if combat:
		return combat.current_health
	return 0

## 获取最大生命值
func get_max_health() -> int:
	if combat:
		return combat.max_health
	return 0
