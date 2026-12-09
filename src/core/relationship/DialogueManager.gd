extends Node

## DialogueManager - 对话管理器
## 负责加载对话数据、条件检测、触发对话、处理分支

signal dialogue_started(npc_id: String)
signal dialogue_ended(npc_id: String)
signal dialogue_line_displayed(speaker: String, text: String)
signal choice_made(choice_index: int, choice_data: Dictionary)
signal effect_triggered(effect_type: String, effect_data: Dictionary)

# 对话数据
var _dialogue_data: Dictionary = {}
var _npc_data: Dictionary = {}
var _quest_dialogues: Dictionary = {}
var _turn_in_effects: Array = []

# 当前对话状态
var _current_npc_id: String = ""
var _current_dialogue_id: String = ""
var _current_branch: String = ""
var _current_line_index: int = 0
var _is_in_dialogue: bool = false

# 玩家状态（用于条件检测）
var _player_flags: Dictionary = {}
var _player_stats: Dictionary = {}

# 好感度数据
var _friendship_data: Dictionary = {}

# DialogueBox 引用
var _dialogue_box: DialogueBox = null

# 数据路径
const DIALOGUE_DATA_PATH: String = "res://data/dialogues.json"
const DIALOGUE_BOX_SCENE := preload("res://src/ui/dialogs/DialogueBox.tscn")
## BUG-20 re-entrancy guards (see start_dialogue / _on_event_dialogue_started).
var _emitting_started := false
var _starting := false
var _dialogue_clock_paused := false

const DIALOGUE_ID_ALIASES := {
	"farmer_joe": "farmer",
	"shopkeeper_lily": "merchant",
	"blacksmith_tom": "blacksmith",
	"doctor_mary": "doctor",
}

func _ready() -> void:
	print("[DialogueManager] Initialized")
	_load_dialogue_data()
	_connect_event_bus()
	_ensure_dialogue_box()

func _ensure_dialogue_box() -> void:
	if _dialogue_box:
		return
	var canvas := CanvasLayer.new()
	canvas.name = "DialogueCanvas"
	canvas.layer = 80
	add_child(canvas)
	var box := DIALOGUE_BOX_SCENE.instantiate() as DialogueBox
	box.process_mode = Node.PROCESS_MODE_ALWAYS
	canvas.add_child(box)
	set_dialogue_box(box)

func _connect_event_bus() -> void:
	if EventBus:
		get_node("/root/EventBus").social.dialogue_started.connect(_on_event_dialogue_started)
		get_node("/root/EventBus").social.dialogue_ended.connect(_on_event_dialogue_ended)

## 加载对话数据
func _load_dialogue_data() -> void:
	var file = FileAccess.open(DIALOGUE_DATA_PATH, FileAccess.READ)
	if file:
		var json_text = file.get_as_text()
		file.close()

		var json = JSON.new()
		var parse_result = json.parse(json_text)

		if parse_result == OK:
			_dialogue_data = json.data.get("dialogues", {})
			_npc_data = json.data.get("npcs", {})
			_quest_dialogues = json.data.get("quest_dialogues", {})
			print("[DialogueManager] Loaded dialogue data for ", _dialogue_data.size(), " NPCs")
		else:
			push_error("[DialogueManager] Failed to parse dialogue data: " + json.get_error_message())
	else:
		push_warning("[DialogueManager] Dialogue data file not found at: " + DIALOGUE_DATA_PATH)

## 设置 DialogueBox 引用
func set_dialogue_box(dialogue_box: DialogueBox) -> void:
	if _dialogue_box:
		_disconnect_dialogue_box_signals()

	_dialogue_box = dialogue_box

	if _dialogue_box:
		_connect_dialogue_box_signals()

func _connect_dialogue_box_signals() -> void:
	if _dialogue_box:
		_dialogue_box.dialogue_finished.connect(_on_dialogue_finished)
		_dialogue_box.choice_selected.connect(_on_choice_selected)
		_dialogue_box.dialogue_cancelled.connect(_on_dialogue_cancelled)

func _disconnect_dialogue_box_signals() -> void:
	if _dialogue_box:
		if _dialogue_box.dialogue_finished.is_connected(_on_dialogue_finished):
			_dialogue_box.dialogue_finished.disconnect(_on_dialogue_finished)
		if _dialogue_box.choice_selected.is_connected(_on_choice_selected):
			_dialogue_box.choice_selected.disconnect(_on_choice_selected)
		if _dialogue_box.dialogue_cancelled.is_connected(_on_dialogue_cancelled):
			_dialogue_box.dialogue_cancelled.disconnect(_on_dialogue_cancelled)


func has_pending_turn_in(npc_id: String) -> bool:
	var source_npc_id: String = DIALOGUE_ID_ALIASES.get(npc_id, npc_id)
	return not _completed_turn_in_dialogues(source_npc_id).is_empty()


func _completed_turn_in_dialogues(npc_id: String) -> Array:
	var matches: Array = []
	if QuestSystem == null:
		return matches
	if _unmet_intro_blocks_turn_in(npc_id):
		return matches
	for raw_quest_id in _quest_dialogues.keys():
		var quest_id := str(raw_quest_id)
		if not _is_turn_in_dialogue(quest_id):
			continue
		var quest: Variant = QuestSystem.get_quest(quest_id)
		if quest == null:
			continue
		var giver := str(quest.quest_giver)
		if DIALOGUE_ID_ALIASES.get(giver, giver) != npc_id:
			continue
		if QuestSystem.get_quest_state(quest_id) != QuestSystem.QuestState.COMPLETED:
			continue
		var found: Variant = _quest_dialogues[raw_quest_id]
		if found is Dictionary:
			matches.append(found)
	return matches


func _unmet_intro_blocks_turn_in(npc_id: String) -> bool:
	var met_flags: Array = _intro_met_flags(npc_id)
	if met_flags.is_empty():
		return false
	for flag_key in met_flags:
		if not bool(_player_flags.get(str(flag_key), false)):
			return true
	return false


func _intro_met_flags(npc_id: String) -> Array:
	var found: Array = []
	_collect_met_flags(_dialogue_data.get(npc_id, {}), found)
	return found


func _collect_met_flags(value: Variant, found: Array) -> void:
	if value is Dictionary:
		var data: Dictionary = value as Dictionary
		var flag_key := str(data.get("key", ""))
		var kind := str(data.get("type", ""))
		if flag_key.begins_with("met_") and (kind == "flag" or kind == "set_flag") and not found.has(flag_key):
			found.append(flag_key)
		for child in data.values():
			_collect_met_flags(child, found)
	elif value is Array:
		for child in value:
			_collect_met_flags(child, found)


func _is_turn_in_dialogue(quest_id: String) -> bool:
	var raw: Variant = _quest_dialogues.get(quest_id, {})
	if not raw is Dictionary:
		return false
	var dialogue: Dictionary = raw as Dictionary
	if str(dialogue.get("trigger", "")) != "quest_turn_in":
		return false
	var raw_effects: Variant = dialogue.get("effects", [])
	if not raw_effects is Array:
		return false
	var effects: Array = raw_effects
	for effect in effects:
		if not effect is Dictionary:
			continue
		var effect_data: Dictionary = effect
		if str(effect_data.get("type", "")) == "complete_quest" and str(effect_data.get("quest_id", "")) == quest_id:
			return true
	return false


func has_turn_in_dialogue(quest_id: String) -> bool:
	return _is_turn_in_dialogue(quest_id)


static func merge_turn_in_dialogues(list: Array) -> Dictionary:
	if list.is_empty():
		return {}
	var first_value: Variant = list[0]
	if not first_value is Dictionary:
		return {}
	var first: Dictionary = (first_value as Dictionary).duplicate(true)
	if list.size() == 1:
		return first
	var lines: Array = []
	var effects: Array = []
	var quest_ids: Array = []
	for entry in list:
		if not entry is Dictionary:
			continue
		var dialogue: Dictionary = entry
		quest_ids.append(str(dialogue.get("quest_id", "")))
		var raw_lines: Variant = dialogue.get("lines", [])
		if raw_lines is Array:
			lines.append_array((raw_lines as Array).duplicate(true))
		var raw_effects: Variant = dialogue.get("effects", [])
		if raw_effects is Array:
			effects.append_array((raw_effects as Array).duplicate(true))
	first["lines"] = lines
	first["effects"] = effects
	first["quest_id"] = str((first_value as Dictionary).get("quest_id", ""))
	first["quest_ids"] = quest_ids
	return first


func _turn_in_effects_for(dialogue: Dictionary) -> Array:
	var quest_ids_value: Variant = dialogue.get("quest_ids", [])
	if quest_ids_value is Array and not (quest_ids_value as Array).is_empty():
		var quest_ids: Array = quest_ids_value
		var kept: Array = []
		for raw_id in quest_ids:
			var listed_id := str(raw_id)
			if not _is_turn_in_dialogue(listed_id):
				continue
			var raw_dialogue: Variant = _quest_dialogues.get(listed_id, {})
			if not raw_dialogue is Dictionary:
				continue
			var listed_effects: Variant = (raw_dialogue as Dictionary).get("effects", [])
			if listed_effects is Array:
				kept.append_array(listed_effects as Array)
		return kept
	var quest_id := str(dialogue.get("quest_id", ""))
	if quest_id.is_empty() or not _is_turn_in_dialogue(quest_id):
		return []
	var single_effects: Variant = dialogue.get("effects", [])
	if single_effects is Array:
		return (single_effects as Array).duplicate()
	return []


## 开始与 NPC 对话
func start_dialogue(npc_id: String, dialogue_key: String = "") -> bool:
	if _is_in_dialogue:
		push_warning("[DialogueManager] Already in dialogue")
		return false

	var source_npc_id: String = DIALOGUE_ID_ALIASES.get(npc_id, npc_id)
	if not _dialogue_data.has(source_npc_id):
		push_warning("[DialogueManager] No dialogue data for NPC: " + npc_id)
		return false

	# 查找合适的对话
	var dialogue: Dictionary = {}
	if dialogue_key == "":
		dialogue = merge_turn_in_dialogues(_completed_turn_in_dialogues(source_npc_id))
	if dialogue.is_empty():
		dialogue = _find_dialogue(source_npc_id, dialogue_key)
	if dialogue.is_empty():
		push_warning("[DialogueManager] No valid dialogue found for: " + npc_id)
		return false
	if (dialogue.get("lines", []) as Array).is_empty():
		# An empty dialogue would end inside show_dialogue_advanced(), before we
		# even announce it started (BUG-20 loop). Refuse it instead.
		push_warning("[DialogueManager] Dialogue has no lines: " + str(dialogue.get("id", "")))
		return false

	# 设置当前对话状态
	_current_npc_id = npc_id
	_current_dialogue_id = dialogue.get("id", "")
	_current_branch = ""
	_current_line_index = 0
	_is_in_dialogue = true
	_turn_in_effects = _turn_in_effects_for(dialogue)

	# 获取 NPC 名称
	var npc_name = _get_npc_name(source_npc_id)

	# 显示对话
	if _dialogue_box:
		_dialogue_box.show_dialogue_advanced({
			"speaker": npc_name,
			"lines": dialogue.get("lines", [])
		})

	if not _is_in_dialogue:
		# The box already finished (and dialogue_ended was emitted) synchronously.
		return false
	_pause_dialogue_clock()
	dialogue_started.emit(npc_id)
	if EventBus:
		# This emit comes back to _on_event_dialogue_started; the guard there stops
		# it from starting the dialogue again (BUG-20 infinite recursion).
		_emitting_started = true
		get_node("/root/EventBus").social.dialogue_started.emit(npc_id)
		_emitting_started = false

	print("[DialogueManager] Started dialogue: ", _current_dialogue_id)
	GameManager.current_state = GameManager.GameState.DIALOGUE
	return true

## 查找可用的对话
func _find_dialogue(npc_id: String, preferred_key: String = "") -> Dictionary:
	var npc_dialogues = _dialogue_data.get(npc_id, {})

	if npc_dialogues.is_empty():
		return {}

	# 如果指定了对话键，优先使用
	if preferred_key != "" and npc_dialogues.has(preferred_key):
		var dialogue = npc_dialogues[preferred_key]
		if _check_conditions(dialogue.get("conditions", [])):
			return dialogue

	# 按优先级排序找到最高优先级的可用对话
	var best_dialogue: Dictionary = {}
	var best_priority: int = -999

	for key in npc_dialogues.keys():
		var dialogue = npc_dialogues[key]
		var priority = dialogue.get("priority", 0)

		if priority > best_priority:
			if _check_conditions(dialogue.get("conditions", [])):
				best_dialogue = dialogue
				best_priority = priority

	return best_dialogue

## 检查对话条件
func _check_conditions(conditions: Array) -> bool:
	for condition in conditions:
		if not _check_single_condition(condition):
			return false
	return true

## 检查单个条件
func _check_single_condition(condition: Dictionary) -> bool:
	var condition_type = condition.get("type", "")

	match condition_type:
		"flag":
			var key = condition.get("key", "")
			var expected = condition.get("value", true)
			return _player_flags.get(key, false) == expected

		"time":
			var current_time = get_node("/root/TimeManager").current_time if TimeManager else 6.0
			var min_time = condition.get("min", 0.0)
			var max_time = condition.get("max", 24.0)
			return current_time >= min_time and current_time < max_time

		"season":
			var current_season = get_node("/root/TimeManager").get_season_name() if TimeManager else "Spring"
			var expected_season = condition.get("value", "Spring")
			return current_season == expected_season

		"day":
			var current_day = get_node("/root/TimeManager").current_day if TimeManager else 1
			var expected_day = condition.get("value", 1)
			return current_day == expected_day

		"friendship":
			var npc = condition.get("npc", "")
			var min_hearts = condition.get("min", 0)
			var hearts = get_friendship_hearts(npc)
			return hearts >= min_hearts

		"player_energy":
			var max_energy = condition.get("max", 100)
			var current_energy = StaminaManager.current_stamina if StaminaManager else 100.0
			return current_energy <= max_energy

		"money":
			var min_money = condition.get("min", 0)
			var current_money = MoneySystem.get_money() if MoneySystem else 0
			return current_money >= min_money

		"weather":
			# WeatherSystem 未实现，始终返回 true
			return true

		"random":
			var chance = condition.get("chance", 1.0)
			return randf() < chance

		_:
			push_warning("[DialogueManager] Unknown condition type: " + condition_type)
			return true

	return true

## 获取 NPC 名称
func _get_npc_name(npc_id: String) -> String:
	if _npc_data.has(npc_id):
		return _npc_data[npc_id].get("name", npc_id)
	return npc_id

## 对话结束回调
func _on_dialogue_finished() -> void:
	_finish_dialogue(true)

## 中途按 Esc 关掉对话：待发的交任务奖励不发，任务留着，下次再聊还能交。
func _on_dialogue_cancelled() -> void:
	_finish_dialogue(false)

## 收尾对话。只有正常聊完（apply_turn_in_effects 为 true）才发交任务的奖励。
func _finish_dialogue(apply_turn_in_effects: bool) -> void:
	if not _is_in_dialogue:
		return
	_resume_dialogue_clock()

	var turn_in_effects: Array = _turn_in_effects.duplicate()
	_turn_in_effects = []
	var npc_id = _current_npc_id
	_is_in_dialogue = false
	_current_npc_id = ""
	_current_dialogue_id = ""
	if apply_turn_in_effects and not turn_in_effects.is_empty():
		_trigger_effects(turn_in_effects)

	dialogue_ended.emit(npc_id)
	if EventBus:
		get_node("/root/EventBus").social.dialogue_ended.emit(npc_id)

	print("[DialogueManager] Dialogue ended")
	if GameManager.is_game_active:
		GameManager.current_state = GameManager.GameState.PLAYING

## 选项选择回调
func _on_choice_selected(choice_index: int) -> void:
	print("[DialogueManager] Choice selected: ", choice_index)

	# 获取当前对话的分支数据
	var current_dialogue = _get_current_dialogue()
	if current_dialogue.is_empty():
		return

	var lines = current_dialogue.get("lines", [])
	# The box tracks which line is on screen; _current_line_index is never advanced,
	# so reading it here looked at line 0 (no choices) and the choice was dropped,
	# leaving a blank page with no continue prompt (BUG-20).
	if _dialogue_box:
		_current_line_index = _dialogue_box.current_line_index
	if _current_line_index >= lines.size():
		_advance_box_after_choice()
		return

	var current_line = lines[_current_line_index]
	var choices = current_line.get("choices", []) if current_line is Dictionary else []

	if choice_index >= choices.size():
		_advance_box_after_choice()
		return

	var choice_data = choices[choice_index]

	# 触发选项效果
	choice_made.emit(choice_index, choice_data)

	# 处理分支
	if choice_data.has("next") and _show_branch(choice_data["next"]):
		return
	_advance_box_after_choice()


## No branch to show after a choice: move on (or end) instead of leaving the box empty.
func _advance_box_after_choice() -> void:
	if _dialogue_box and _dialogue_box.visible:
		_dialogue_box._advance_dialogue()

## 显示分支对话
func _show_branch(branch_id: String) -> bool:
	var current_dialogue = _get_current_dialogue()
	if current_dialogue.is_empty():
		return false

	var branches = current_dialogue.get("branches", {})
	if not branches.has(branch_id):
		push_warning("[DialogueManager] Branch not found: " + branch_id)
		return false

	var branch_data = branches[branch_id]

	# 触发分支效果
	_trigger_effects(branch_data.get("effects", []))

	# 显示分支对话
	if _dialogue_box and branch_data.has("lines"):
		var npc_name = _get_npc_name(_current_npc_id)
		_current_branch = branch_id
		_dialogue_box.show_dialogue_advanced({
			"speaker": npc_name,
			"lines": branch_data["lines"]
		})
		return true
	return false

## 获取当前对话数据
func _get_current_dialogue() -> Dictionary:
	if _current_npc_id.is_empty() or _current_dialogue_id.is_empty():
		return {}

	var source_npc_id: String = DIALOGUE_ID_ALIASES.get(_current_npc_id, _current_npc_id)
	var npc_dialogues = _dialogue_data.get(source_npc_id, {})
	for key in npc_dialogues.keys():
		if npc_dialogues[key].get("id", "") == _current_dialogue_id:
			return npc_dialogues[key]

	return {}

## 触发效果
func _trigger_effects(effects: Array) -> void:
	for effect in effects:
		_trigger_single_effect(effect)

## 触发单个效果
func _trigger_single_effect(effect: Dictionary) -> void:
	var effect_type = effect.get("type", "")

	match effect_type:
		"set_flag":
			var key = effect.get("key", "")
			var value = effect.get("value", true)
			_player_flags[key] = value
			print("[DialogueManager] Set flag: ", key, " = ", value)

		"add_friendship":
			var npc = effect.get("npc", "")
			var amount = effect.get("amount", 0)
			add_friendship_points(npc, amount)

		"add_money":
			var amount = effect.get("amount", 0)
			if MoneySystem:
				MoneySystem.add_money(amount, MoneySystem.IncomeSource.OTHER, "dialogue_reward")

		"remove_money":
			var amount = effect.get("amount", 0)
			if MoneySystem:
				MoneySystem.spend_money(amount, MoneySystem.ExpenseType.OTHER, "dialogue_cost")

		"complete_quest":
			var quest_id = effect.get("quest_id", "")
			if QuestSystem and QuestSystem.has_method("turn_in_quest"):
				var ok = QuestSystem.turn_in_quest(quest_id)
				print("[DialogueManager] Complete quest: %s -> %s" % [quest_id, "ok" if ok else "failed"])
			else:
				print("[DialogueManager] Complete quest (no system): ", quest_id)

		"unlock_shop":
			var shop_id = effect.get("shop", "")
			# ShopSystem 未实现，记录日志
			print("[DialogueManager] Unlock shop (no system): ", shop_id)

		"open_tool_upgrade":
			ToolUpgradeUI.present()

		"trigger_dialogue":
			var npc = effect.get("npc", "")
			var dialogue = effect.get("dialogue", "")
			# 延迟触发下一个对话
			call_deferred("start_dialogue", npc, dialogue)

		_:
			push_warning("[DialogueManager] Unknown effect type: " + effect_type)

	effect_triggered.emit(effect_type, effect)

## 好感度系统
func add_friendship_points(npc_id: String, points: int) -> void:
	if not _friendship_data.has(npc_id):
		_friendship_data[npc_id] = {"hearts": 0, "points": 0}

	var data = _friendship_data[npc_id]
	data["points"] += points

	# 每250点增加一颗心
	var new_hearts = data["points"] / 250
	if new_hearts > data["hearts"]:
		data["hearts"] = min(new_hearts, 10)
		print("[DialogueManager] Friendship with ", npc_id, " increased to ", data["hearts"], " hearts")

	if EventBus:
		get_node("/root/EventBus").social.friendship_changed.emit(npc_id, data["hearts"])

func get_friendship_hearts(npc_id: String) -> int:
	if _friendship_data.has(npc_id):
		return _friendship_data[npc_id].get("hearts", 0)
	return 0

func get_friendship_points(npc_id: String) -> int:
	if _friendship_data.has(npc_id):
		return _friendship_data[npc_id].get("points", 0)
	return 0

## 设置玩家标志
func set_flag(key: String, value: Variant) -> void:
	_player_flags[key] = value

func get_flag(key: String, default: Variant = false) -> Variant:
	return _player_flags.get(key, default)

func has_flag(key: String) -> bool:
	return _player_flags.has(key)

## 检查是否在对话中
func is_in_dialogue() -> bool:
	return _is_in_dialogue

## 是否正在跟这个 NPC 进行交付对话（这次对话带着交任务奖励）
func is_in_turn_in_dialogue(npc_id: String) -> bool:
	if not _is_in_dialogue or _turn_in_effects.is_empty():
		return false
	return DIALOGUE_ID_ALIASES.get(_current_npc_id, _current_npc_id) == DIALOGUE_ID_ALIASES.get(npc_id, npc_id)

## 强制结束对话
func force_end_dialogue() -> void:
	if _dialogue_box:
		_dialogue_box.hide_dialogue()
	# 强制结束不算聊完，不发交任务奖励。
	_finish_dialogue(false)

## 保存状态
func save_state() -> Dictionary:
	return {
		"flags": _player_flags.duplicate(),
		"friendship": _friendship_data.duplicate()
	}

## 加载状态
func load_state(data: Dictionary) -> void:
	_player_flags = data.get("flags", {})
	_friendship_data = data.get("friendship", {})
	print("[DialogueManager] State loaded")


func _pause_dialogue_clock() -> void:
	if _dialogue_clock_paused:
		return
	_dialogue_clock_paused = true
	TimeManager.pause_time()


func _resume_dialogue_clock() -> void:
	if not _dialogue_clock_paused:
		return
	_dialogue_clock_paused = false
	TimeManager.resume_time()


func reset() -> void:
	_resume_dialogue_clock()
	_player_flags.clear()
	_friendship_data.clear()
	_current_npc_id = ""
	_current_dialogue_id = ""
	_current_branch = ""
	_current_line_index = 0
	_is_in_dialogue = false
	_turn_in_effects = []
	if _dialogue_box:
		_dialogue_box.hide_dialogue()

## 事件总线回调
func _on_event_dialogue_started(npc_id: String) -> void:
	# Ignore our own re-broadcast and any event that arrives while a start is in progress.
	if _emitting_started or _starting or _is_in_dialogue:
		return
	_starting = true
	start_dialogue(npc_id)
	_starting = false

func _on_event_dialogue_ended(npc_id: String) -> void:
	# 由 DialogueManager 自身触发，这里不需要额外处理
	pass

## 获取 NPC 数据
func get_npc_data(npc_id: String) -> Dictionary:
	return _npc_data.get(npc_id, {})

## 获取所有 NPC 列表
func get_all_npcs() -> Dictionary:
	return _npc_data.duplicate()

## 获取 NPC 好感度信息
func get_npc_friendship_info(npc_id: String) -> Dictionary:
	var base_data = _npc_data.get(npc_id, {})
	var friendship = _friendship_data.get(npc_id, {"hearts": 0, "points": 0})

	return {
		"id": npc_id,
		"name": base_data.get("name", npc_id),
		"hearts": friendship.get("hearts", 0),
		"points": friendship.get("points", 0),
		"max_hearts": 10
	}
