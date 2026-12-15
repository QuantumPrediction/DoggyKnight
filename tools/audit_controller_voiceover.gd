extends Node
## 手把與旁白(VoiceOver / TalkBack)稽核(v1.4 Phase 2 第 4 項)。
##
## 逐一打開主要畫面,檢查兩件事:
## 1. 手把:畫面一打開就有一個按鈕拿到焦點;用十字鍵(上下左右)能走到每一個看得見、可按的按鈕。
## 2. 旁白:每一個看得見的按鈕都有名字(按鈕上的字、accessibility_name 或 tooltip_text)。
##
## 用法(請用獨立的使用者資料夾,以免寫到正在跑的測試):
##   XDG_DATA_HOME=$(mktemp -d) godot --headless --path . res://tools/audit_controller_voiceover.tscn
## 環境變數 AUDIT_OUT=<檔案> 會另存一份 JSON。有問題時結束碼為 1。
##
## 這只檢查程式裡的焦點與名稱;真正的手把手感與旁白朗讀仍要在實機上確認(docs/IMPOSSIBLE.md F1)。

const RESULT := {
	"level_id": &"2-4", "level_name": "LEVEL_2_4", "chapter": 2, "victory": true,
	"time_sec": 62.4, "kills": 18, "hero_level": 5, "tricks": [], "stars": 2,
	"star_goals": [
		{"key": "STAR_CLEAR", "met": true},
		{"key": "UI_STAR_TIME", "met": false, "value": 55},
		{"key": "UI_STAR_DAMAGE", "met": true, "value": 30},
	],
	"level_index": 3, "level_count": 6, "is_final": false,
	"waves_cleared": 2, "waves_total": 3, "can_revive": true, "revive_cost": 35,
}

var _problems: Array[String] = []
var _rows: Array[Dictionary] = []
var _service: PurchaseService


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	get_tree().root.size = Vector2i(390, 844)
	GameState.profile = ProfileState.defaults()
	GameState.profile.journey.seen_stages = ["1-1", "1-2", "1-3"]
	GameState.equipment = EquipmentInventory.defaults()
	GameState.equipment.coins = 480
	GameState.equipment.gems = 620
	GameState.chapters_cleared = 2
	GameState.chapter = 2
	var store := CommerceMockSaveStore.new()
	store.delete()
	_service = PurchaseService.new(
		store,
		func() -> Dictionary: return {"profile": GameState.profile, "equipment": GameState.equipment},
		func(data: Dictionary) -> void:
			GameState.profile = data.profile
			GameState.equipment = data.equipment
	)
	for locale: String in ["zh_TW", "en"]:
		TranslationServer.set_locale(locale)
		await _screen("title", locale, func() -> Node:
			return _scene("res://ui/screens/title.tscn"),
			func(c: Node) -> void: c.call("setup", true))
		await _screen("class_select", locale, func() -> Node:
			var c := HeroClassSelect.new()
			c.mock_allowed = true
			return c)
		await _screen("pause", locale, func() -> Node:
			return _scene("res://ui/pause/pause.tscn"),
			func(_c: Node) -> void: EventBus.game_paused.emit(true))
		EventBus.game_paused.emit(false)
		await _screen("results", locale, func() -> Node:
			return _scene("res://ui/screens/results.tscn"),
			func(c: Node) -> void: c.call("setup", RESULT))
		await _screen("failure", locale, func() -> Node:
			return _scene("res://ui/screens/failure.tscn"),
			func(c: Node) -> void:
				var lost := RESULT.duplicate()
				lost["victory"] = false
				c.call("setup", lost))
		await _screen("credits", locale, func() -> Node:
			return _scene("res://ui/screens/credits.tscn"))
		await _screen("shop", locale, func() -> Node:
			var c := ShopPanel.new()
			c.service = _service
			return c)
		await _screen("journey", locale, func() -> Node:
			return JourneyPanel.new())
		await _screen("armory", locale, func() -> Node:
			return EquipmentScreen.new())
		await _screen("journal", locale, func() -> Node:
			return _scene("res://ui/illustrated/chapter_journal.tscn"))
	TranslationServer.set_locale("zh_TW")
	var out := OS.get_environment("AUDIT_OUT")
	if not out.is_empty():
		var file := FileAccess.open(out, FileAccess.WRITE)
		if file != null:
			file.store_string(JSON.stringify({"screens": _rows, "problems": _problems}, "  "))
	for line in _problems:
		print("AUDIT_PROBLEM ", line)
	print("AUDIT_SUMMARY ", JSON.stringify({"screens": _rows.size(), "problems": _problems.size()}))
	get_tree().quit(1 if not _problems.is_empty() else 0)


func _scene(path: String) -> Node:
	return (load(path) as PackedScene).instantiate()


func _screen(id: String, locale: String, build: Callable, prepare: Callable = Callable()) -> void:
	var screen := build.call() as Node
	if screen == null:
		_problems.append("%s/%s: could not build" % [id, locale])
		return
	add_child(screen)
	if prepare.is_valid():
		prepare.call(screen)
	for i in 6:
		await get_tree().process_frame
	var buttons := _buttons(screen)
	var focus := get_viewport().gui_get_focus_owner()
	var has_focus := focus != null and (focus == screen or screen.is_ancestor_of(focus))
	var unnamed: Array[String] = []
	var unfocusable: Array[String] = []
	for button in buttons:
		if _spoken_name(button).is_empty():
			unnamed.append(String(screen.get_path_to(button)))
		if button.focus_mode != Control.FOCUS_ALL:
			unfocusable.append(String(screen.get_path_to(button)))
	var unreachable: Array[String] = []
	if has_focus:
		var reached := _walk(focus, screen)
		for button in buttons:
			if button.focus_mode == Control.FOCUS_ALL and not reached.has(button):
				unreachable.append(String(screen.get_path_to(button)))
	var row := {
		"screen": id, "locale": locale, "buttons": buttons.size(), "focus_on_open": has_focus,
		"focus": String(screen.get_path_to(focus)) if has_focus else "",
		"unnamed": unnamed, "unfocusable": unfocusable, "unreachable": unreachable,
	}
	_rows.append(row)
	print("AUDIT ", JSON.stringify(row))
	if not has_focus and not buttons.is_empty():
		_problems.append("%s/%s: no button holds focus when the screen opens" % [id, locale])
	for path in unnamed:
		_problems.append("%s/%s: button without a spoken name: %s" % [id, locale, path])
	for path in unfocusable:
		_problems.append("%s/%s: button a controller cannot focus: %s" % [id, locale, path])
	for path in unreachable:
		_problems.append("%s/%s: button the d-pad cannot reach: %s" % [id, locale, path])
	if has_focus:
		focus.release_focus()
	screen.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


## 看得見、可以按的按鈕。
func _buttons(root: Node) -> Array[BaseButton]:
	var out: Array[BaseButton] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		var button := node as BaseButton
		if button != null and button.is_visible_in_tree() and not button.disabled \
				and button.mouse_filter != Control.MOUSE_FILTER_IGNORE and button.size.x > 1.0 and button.size.y > 1.0:
			out.append(button)
		for child in node.get_children():
			stack.append(child)
	return out


func _spoken_name(button: BaseButton) -> String:
	if not button.accessibility_name.strip_edges().is_empty():
		return button.accessibility_name
	var text: Variant = button.get("text")
	if text is String and not (text as String).strip_edges().is_empty():
		return text
	return button.tooltip_text.strip_edges()


## 從起點出發,只用十字鍵的四個方向能走到的所有控制項。
func _walk(start: Control, screen: Node) -> Dictionary:
	var reached: Dictionary = {start: true}
	var queue: Array[Control] = [start]
	while not queue.is_empty():
		var at: Control = queue.pop_front()
		for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			var next := at.find_valid_focus_neighbor(side)
			if next != null and not reached.has(next) and (next == screen or screen.is_ancestor_of(next)):
				reached[next] = true
				queue.append(next)
	return reached
