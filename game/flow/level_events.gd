class_name LevelEvents
extends Node
## 抉擇事件的進行(v2.4 BV3)。由 FlowMain 擁有;事件資料在 data/levels/events.tres。
##
## offer(event):發 EventBus.event_offered(事件 id, 選項),本地訊號 event_opened(FlowMain 暫停遊戲),
## 等 C 線的事件介面(ui/event_choice/event_choice.tscn)發 EventBus.event_chosen(事件 id, 選項索引);
## 套用選項的效果(EventOption.effects)之後發 event_closed(繼續遊戲)。
## 沒有事件介面(has_ui = false)時,等 auto_pick_delay 秒(真實時間)自動選第一項(梅林的祝福)。
## 選項附送的把戲在事件關閉前自動套用，無需再選一次。

## Production supplies never open the legacy modal. Index -1 means both
## options carry a price and the player did not opt in on the last report.
signal supply_applied(event_id: StringName, index: int)
signal event_opened()
signal choice_applied(event_id: StringName)
signal event_closed()

var progression: RunProgression
var rewards: RunRewards
## 有沒有事件介面(FlowMain 設定)。
var has_ui: bool = false
## 沒有介面時自動選第一項之前等的秒數(真實時間)。
var auto_pick_delay: float = 0.5
## 這一關選過的事件:{"id": 事件 id, "option": 索引, "tone": "merlin"|"morgana"}(結算用;沒有時為空)。
var last_choice: Dictionary = {}

var _settled_wave: int = -1
var _open: LevelEvent
var _serial: int = 0


func setup(run_progression: RunProgression, run_rewards: RunRewards) -> void:
	progression = run_progression
	rewards = run_rewards


func _enter_tree() -> void:
	EventBus.event_chosen.connect(_on_event_chosen)


func _exit_tree() -> void:
	EventBus.event_chosen.disconnect(_on_event_chosen)


func is_open() -> bool:
	return _open != null


func get_open_event() -> LevelEvent:
	return _open


func get_open_id() -> StringName:
	return _open.id if _open != null else &""


## 出一個事件(已經有事件開著時略過)。
func offer(event: LevelEvent) -> void:
	if event == null or event.options.is_empty() or _open != null:
		return
	_show(event)


## 離開關卡或關卡結束:收起事件(不套用任何效果)。
func cancel() -> void:
	_serial += 1
	if _open != null:
		_open = null
		event_closed.emit()


## 新的一關:清掉上一關的紀錄。
func reset_level() -> void:
	cancel()
	last_choice = {}
	_settled_wave = -1


## Only known benefits qualify. Never infer consent from the first slot or tone.
static func safe_option(event: LevelEvent) -> int:
	for index in event.options.size():
		var option := event.get_option(index)
		if option != null and option.tone == "merlin" and _free_effects(option.effects):
			return index
	return -1


static func _free_effects(effects: Dictionary, stats: bool = false) -> bool:
	if effects.is_empty():
		return false
	for key in effects:
		var value: Variant = effects[key]
		if not stats and key == "stats" and value is Dictionary:
			if not _free_effects(value, true):
				return false
			continue
		if not (value is int or value is float) or not is_finite(float(value)):
			return false
		if stats and key in ["attack_interval", "damage_taken_mult"]:
			if value > 0:
				return false
			continue
		var allowed := ["attack_damage", "attack_range", "move_speed", "exp_mult", "pickup_radius", "max_vigor"] \
				if stats else ["heal_ratio", "snacks", "bonus_trick_levels", "trick_choices"]
		if key not in allowed or value < 0:
			return false
	return true


## An explicit choice belongs to the next encounter only. Otherwise a safe
## option is applied automatically. Ignore duplicate or out-of-order callbacks.
func resolve_supply(event: LevelEvent, planned: int, wave: int) -> void:
	if event == null or wave <= _settled_wave or _open != null:
		return
	_settled_wave = wave
	var index := planned if event.get_option(planned) != null else safe_option(event)
	var option := event.get_option(index)
	if option != null:
		last_choice = {"id": event.id, "option": index, "tone": option.tone}
		apply(option)
	supply_applied.emit(event.id, index)


## 選一個選項(測試、沙盒與試玩機器人也可以直接呼叫)。傳回是否有套用。
func choose(index: int) -> bool:
	if _open == null:
		return false
	var option := _open.get_option(index)
	if option == null:
		push_warning("LevelEvents: 事件 %s 沒有第 %d 項,略過" % [_open.id, index])
		return false
	var event := _open
	_open = null
	_serial += 1
	last_choice = {"id": event.id, "option": index, "tone": option.tone}
	apply(option)
	choice_applied.emit(event.id)
	event_closed.emit()
	return true


## 套用一個選項的效果(EventOption 的說明)。
func apply(option: EventOption) -> void:
	var e := option.effects
	if e.has("route"):
		progression.choose_route(StringName(e["route"]))
	if e.get("stats", null) is Dictionary:
		progression.add_run_modifier(e["stats"])
	if e.has("vigor_keep_ratio"):
		var keep := clampf(float(e["vigor_keep_ratio"]), 0.0, 1.0)
		GameState.vigor = maxi(1, roundi(float(GameState.vigor) * keep))
		EventBus.vigor_changed.emit(GameState.vigor, GameState.player_stats.max_vigor)
	if e.has("heal_ratio"):
		rewards.heal_ratio(float(e["heal_ratio"]))
	if e.has("snacks"):
		rewards.add_snacks(int(e["snacks"]))
	if e.has("bonus_trick_levels"):
		progression.bonus_trick_levels += maxi(0, int(e["bonus_trick_levels"]))
	if e.has("trick_choices"):
		progression.offer_bonus_choice(int(e["trick_choices"]))


func _show(event: LevelEvent) -> void:
	_open = event
	_serial += 1
	var serial := _serial
	event_opened.emit()
	EventBus.event_offered.emit(event.id, event.offer_options())
	if has_ui:
		return
	await get_tree().create_timer(maxf(0.0, auto_pick_delay), true, false, true).timeout
	if serial == _serial and _open == event:
		choose(0)


func _on_event_chosen(event_id: StringName, option_index: int) -> void:
	if _open == null or event_id != _open.id:
		return
	choose(option_index)
