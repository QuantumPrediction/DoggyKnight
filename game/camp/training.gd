class_name CampTraining
extends Control
## 營地訓練介面(DEV_PLAN 4.12、17 DV1):用遊戲內的零食讓金毛永久變強。不涉及真錢,不是商店。
##
## 用法(場景 game/camp/training.tscn,根節點是全螢幕的 Control):
## - 營地:選單的「訓練」打開(Camp.open_training),關掉後回到營地選單。
## - 標題:B 線收到 title 的 training_pressed 後,把這個場景加到自己的 CanvasLayer(第 30 層)之下;
##   收到 closed 訊號後移除它(或設定 free_on_close = true 讓它自己刪除)。
## - 返回鍵(EventBus.back_requested):close_on_back 為 true 時自己關閉。B 線在標題畫面開著訓練時不必處理返回鍵。
##
## 畫面:五項升級(vitality、strength、agility、loyalty、luck),每列顯示圖示、名稱、等級(5 格)、
## 價格牌與效果(現在 → 下一級);最上面是零食數。整列就是購買按鈕(手指好按),買得起才可以按。
## 買了:GameState.snacks -= 價格、GameState.meta_upgrades[id] += 1、發 EventBus.snacks_changed(總數)、
## 升級演出包含音效、輕震和粒子。手記另保留最近一次已購訓練與實際花費。
## 升級表的來源與規則見 TrainingShop;數值套用到金毛由 B 線負責(新遊戲 reset_run() 之後)。
## 不會暫停遊戲,也不連網;存檔由 B 線負責(snacks_changed、切到背景時)。

const INSIGNIA := preload("res://assets/illustrated/camp/training_insignia.webp")
const DISPLAY_FONT := preload("res://assets/fonts/StorySerif.otf")
const INK := Color("342b20")
const PALE := Color("f2dfb4")
const BRASS := Color("c69a55")
const DEEP := Color("193532")
const EMBLEM_RECT := Rect2(4, 1, 29, 29)
const EMBLEMS := {&"vitality": 0, &"strength": 1, &"agility": 2, &"loyalty": 3, &"luck": 4}
const STAR_BURST_PATH: String = "res://assets/fx/particles/star_burst.tscn"
const SPARKLE_PATH: String = "res://assets/fx/particles/sparkle.tscn"
const DEFAULT_CONFIG_PATH: String = "res://game/camp/training_config.tres"

## 玩家關掉訓練介面(按「返回」或返回鍵)。
signal closed()
## 買了一級。
signal upgraded(id: StringName, new_level: int)

@export var config: TrainingConfig
## 收到 EventBus.back_requested 時自己關閉。
@export var close_on_back: bool = true
## 關閉時自己 queue_free(預設由打開它的一方移除)。
@export var free_on_close: bool = false

## 測試用:讀寫這個物件而不是 GameState(要有 snacks 與 meta_upgrades 欄位)。
var state_override: Object
## The adventure commits to its active SaveStore and announces the new wallet after success.
var commit_purchase: Callable
## 整理過的升級表(TrainingShop.normalize 的格式)。
var entries: Array[Dictionary] = []
var is_closed: bool = false

var _rows: Dictionary = {}
var _backdrop: ColorRect
var _content: Control
var _title: Label
var _hint: Label
var _snack_label: Label
var _snack_icon: TextureRect
var _scroll: ScrollContainer
var _list: VBoxContainer
var _close_button: Button
var _balance_caption: Label
var _order: Array[Control] = []
var _confirm_press: InputEvent
var _confirm_row: Control
var _cover := Rect2()
var _star_burst: PackedScene
var _sparkle: PackedScene
var _flash: Dictionary = {}         # id → 剩下的秒數
var _open_t: float = 0.0



func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if config == null:
		config = load(DEFAULT_CONFIG_PATH) as TrainingConfig if ResourceLoader.exists(DEFAULT_CONFIG_PATH) else TrainingConfig.new()
	_load_assets()
	entries = TrainingShop.load_entries(config.upgrade_paths)
	MinigameUi.apply_shared_theme(self)
	_build()
	refresh()
	resized.connect(_layout)
	_layout()
	_order.front().grab_focus(true)
	EventBus.snacks_changed.connect(_on_snacks_changed)
	EventBus.back_requested.connect(_on_back_requested)


func _exit_tree() -> void:
	if EventBus.snacks_changed.is_connected(_on_snacks_changed):
		EventBus.snacks_changed.disconnect(_on_snacks_changed)
	if EventBus.back_requested.is_connected(_on_back_requested):
		EventBus.back_requested.disconnect(_on_back_requested)


func _process(delta: float) -> void:
	_open_t = minf(1.0, _open_t + delta / maxf(config.open_sec, 0.01))
	_content.modulate.a = 0.7 + 0.3 * _open_t
	for id: StringName in _flash.keys():
		(_rows[id]["row"] as Control).queue_redraw()
		_flash[id] = float(_flash[id]) - delta
		if float(_flash[id]) <= 0.0:
			_flash.erase(id)


# --- 公開方法(營地、B 線、測試) ---

## 讀寫的狀態:GameState,或測試用的 state_override。
func state() -> Object:
	return state_override if state_override != null else get_node_or_null(^"/root/GameState")


func snacks() -> int:
	var s := state()
	return TrainingShop.snacks_of(s) if s != null else 0


func level_of(id: StringName) -> int:
	var s := state()
	return TrainingShop.level_of(s, id) if s != null else 0


func entry_for(id: StringName) -> Dictionary:
	for e: Dictionary in entries:
		if e["id"] == id:
			return e
	return {}


func can_buy(id: StringName) -> bool:
	var e := entry_for(id)
	var s := state()
	return not e.is_empty() and s != null and TrainingShop.can_buy(s, e)


func get_buy_button(id: StringName) -> Button:
	return _rows[id]["button"] if _rows.has(id) else null


## 價格牌上的文字(價格,或「滿級」)。
func get_price_text(id: StringName) -> String:
	return (_rows[id]["price"] as Label).text if _rows.has(id) else ""


func get_close_button() -> Button:
	return _close_button


## 列的效果文字(給測試看)。
func get_effect_text(id: StringName) -> String:
	return (_rows[id]["effect"] as Label).text if _rows.has(id) else ""


## 買一級(價格按鈕也是呼叫這個)。成功傳回 true。
func buy(id: StringName) -> bool:
	if is_closed:
		return false
	var e := entry_for(id)
	var s := state()
	if e.is_empty() or s == null:
		return false
	var before := TrainingShop.snacks_of(s)
	var old_levels: Dictionary = s.meta_upgrades.duplicate() if commit_purchase.is_valid() else {}
	var new_level := TrainingShop.buy(s, e)
	if new_level < 0:
		Sfx.play(&"ui_tap")
		return false
	var spent := before - TrainingShop.snacks_of(s)
	if commit_purchase.is_valid():
		if not commit_purchase.call():
			s.snacks = before
			s.meta_upgrades = old_levels
			_hint.text = tr("TRAINING_SAVE_FAILED")
			refresh()
			return false
	elif s == get_node_or_null(^"/root/GameState"):
		EventBus.snacks_changed.emit(TrainingShop.snacks_of(s))
	_hint.text = tr("TRAINING_PURCHASED") % [tr(String(e["name_key"])), new_level, spent]
	_celebrate(id, new_level)
	refresh()
	upgraded.emit(id, new_level)
	return true


## 跳過打開時的滑入動畫(測試與截圖用)。
func finish_intro() -> void:
	_open_t = 1.0
	_content.position = Vector2.ZERO
	_content.modulate.a = 1.0


## 關閉(「返回」按鈕、返回鍵)。
func close() -> void:
	if is_closed:
		return
	is_closed = true
	Sfx.play(&"ui_tap")
	for id: StringName in _rows:
		(_rows[id]["button"] as Button).disabled = true
	_close_button.disabled = true
	closed.emit()
	if free_on_close:
		queue_free()


## 依目前的零食與等級更新每一列(價格、能不能按、效果)。
func refresh() -> void:
	_snack_label.text = str(snacks())
	for id: StringName in _rows:
		var r: Dictionary = _rows[id]
		var e: Dictionary = r["entry"]
		var level := level_of(id)
		var button := r["button"] as Button
		var price := r["price"] as Label
		var cost := TrainingShop.cost_for(e, level)
		var reason := r["reason"] as Label
		var maxed := cost < 0
		price.text = tr("TRAINING_MAX") if maxed else str(cost)
		button.disabled = is_closed or maxed or not can_buy(id)
		reason.text = tr("TRAINING_SHORT") % (cost - snacks()) if not maxed and snacks() < cost else ""
		var effect := r["effect"] as Label
		effect.text = _effect_line(e, level)
		var row := r["row"] as Control
		row.accessibility_name = "%s %d/%d" % [tr(String(e["name_key"])), level, e["max_level"]]
		row.accessibility_description = "%s，%s，%s" % [effect.text,
				price.text if maxed else tr("TRAINING_COST") % cost, reason.text]
		button.accessibility_name = row.accessibility_name
		button.accessibility_description = row.accessibility_description
		_layout_row(id)
		row.queue_redraw()



# --- 內部 ---

func _effect_line(e: Dictionary, level: int) -> String:
	var now := TrainingShop.effect_text(e, level)
	var value := now if TrainingShop.is_maxed(e, level) else "%s→%s" % [now, TrainingShop.effect_text(e, level + 1)]
	var desc := tr(String(e["desc_key"]))
	return desc % value if desc.contains("%s") else "%s %s" % [desc, value]


func _celebrate(id: StringName, new_level: int) -> void:
	Sfx.play(config.upgrade_sfx)
	Haptics.play(config.upgrade_haptic)
	_flash[id] = config.flash_sec
	var emblem := _rows[id]["fx"] as Control
	_spawn(_star_burst, emblem, Vector2(16, 14))
	_spawn(_sparkle, emblem, Vector2(_rank_point(new_level - 1).x - emblem.position.x, 22))


func _spawn(scene: PackedScene, emblem: Control, at: Vector2) -> void:
	if scene == null:
		return
	var effect := scene.instantiate()
	if effect is Node2D:
		(effect as Node2D).position = at.round()
		(effect as Node2D).z_index = 0
	if effect is CPUParticles2D:
		(effect as CPUParticles2D).local_coords = true
	emblem.add_child(effect)


func _on_snacks_changed(_total: int) -> void:
	refresh()


func _on_back_requested() -> void:
	if close_on_back and is_visible_in_tree():
		close()


func _load_assets() -> void:
	_star_burst = config.star_burst_particles
	if _star_burst == null and ResourceLoader.exists(STAR_BURST_PATH):
		_star_burst = load(STAR_BURST_PATH) as PackedScene
	_sparkle = config.sparkle_particles
	if _sparkle == null and ResourceLoader.exists(SPARKLE_PATH):
		_sparkle = load(SPARKLE_PATH) as PackedScene


func _build() -> void:
	_backdrop = ColorRect.new()
	_backdrop.name = "Backdrop"
	_backdrop.color = config.backdrop_color
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_backdrop)

	_content = Control.new()
	_content.name = "Content"
	_content.set_anchors_preset(Control.PRESET_FULL_RECT)
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_content)

	_content.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_content.draw.connect(_draw_cover)
	_title = _label("Title", tr("TRAINING_TITLE"), 19, PALE, true)
	_content.add_child(_title)
	_snack_icon = UiKit.texture_rect(StoryArt.ui_icon("icon_snack"))
	_snack_icon.name = "SnackIcon"
	_snack_icon.custom_minimum_size = Vector2.ZERO
	_snack_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_content.add_child(_snack_icon)
	_balance_caption = _label("BalanceCaption", tr("TRAINING_WALLET"), 10, PALE)
	_content.add_child(_balance_caption)
	_snack_label = _label("Snacks", "0", 12, Color("ffdf8b"))
	_content.add_child(_snack_label)
	_hint = _label("Hint", tr("TRAINING_HINT"), 10, PALE)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(_hint)

	_scroll = ScrollContainer.new()
	_scroll.name = "Scroll"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_content.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.name = "Rows"
	_list.add_theme_constant_override(&"separation", config.row_gap)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_list)
	for e: Dictionary in entries:
		_add_row(e)

	_close_button = MinigameUi.make_button(tr("TRAINING_CLOSE"), config.close_button_size, MinigameUi.FONT_S,
			config.close_fill_color, config.close_border_color)
	_close_button.name = "CloseButton"
	_close_button.theme_type_variation = &"ButtonAlt"
	_close_button.focus_mode = Control.FOCUS_ALL
	_order.append(_close_button)
	_close_button.pressed.connect(close)
	_content.add_child(_close_button)


func _label(node_name: String, value: String, point_size: int, color: Color, display := false) -> Label:
	var label := UiKit.label(value, &"", HORIZONTAL_ALIGNMENT_LEFT)
	label.name = node_name
	label.add_theme_font_size_override(&"font_size", point_size)
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_constant_override(&"outline_size", 0)
	label.add_theme_constant_override(&"shadow_offset_x", 0)
	label.add_theme_constant_override(&"shadow_offset_y", 0)
	label.add_theme_color_override(&"font_shadow_color", Color.TRANSPARENT)
	if display:
		label.add_theme_font_override(&"font", DISPLAY_FONT)
	return label


func _add_row(e: Dictionary) -> void:
	var id: StringName = e["id"]
	var row := Control.new()
	row.name = "Row_%s" % id
	row.custom_minimum_size = Vector2(0, config.row_height)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.focus_mode = Control.FOCUS_ALL
	_list.add_child(row)
	_order.append(row)
	var title := _label("Name", tr(String(e["name_key"])), 13, INK, true)
	var effect := _label("Effect", "", 10, Color("37453d"))
	var price := _label("Price", "", 11, Color("fff2ca"))
	var reason := _label("Reason", "", 9, Color("74381e"))
	price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reason.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for label: Label in [title, effect, price, reason]:
		row.add_child(label)
	var button := Button.new()
	button.name = "BuyButton"
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_PASS
	for style: StringName in [&"normal", &"hover", &"pressed", &"disabled", &"focus", &"hover_pressed"]:
		button.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	row.add_child(button)
	var fx := Control.new()
	fx.name = "Fx"
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.clip_contents = true
	fx.position = EMBLEM_RECT.position
	fx.size = EMBLEM_RECT.size
	row.add_child(fx)
	button.pressed.connect(func() -> void:
		row.grab_focus(false)
		buy(id))
	row.focus_entered.connect(func() -> void:
		_scroll.ensure_control_visible(row)
		row.queue_redraw())
	row.focus_exited.connect(row.queue_redraw)
	row.resized.connect(_layout_row.bind(id))
	row.draw.connect(_draw_row.bind(id))
	_rows[id] = {"row": row, "name": title, "effect": effect, "price": price, "reason": reason, "button": button, "entry": e, "fx": fx}


func _input(event: InputEvent) -> void:
	if is_closed or not is_visible_in_tree() or _order.is_empty():
		return
	var pad := event as InputEventJoypadButton
	var step := 0
	if event.is_action(&"ui_focus_prev") or event.is_action(&"ui_up") or (pad and pad.button_index == JOY_BUTTON_DPAD_UP):
		step = -1
	elif event.is_action(&"ui_focus_next") or event.is_action(&"ui_down") or (pad and pad.button_index == JOY_BUTTON_DPAD_DOWN):
		step = 1
	var viewport := get_viewport()
	var focus := viewport.gui_get_focus_owner()
	var index := _order.find(focus)
	if step != 0:
		viewport.set_input_as_handled()
		if event.is_pressed() and not event.is_echo():
			_confirm_press = null
			_order[posmod(index + step, _order.size())].grab_focus(true)
		return
	if event.is_action(&"ui_cancel") or (pad and pad.button_index == JOY_BUTTON_B):
		viewport.set_input_as_handled()
		if not event.is_pressed() and close_on_back:
			close()
		return
	if not event.is_action(&"ui_accept") and not (pad and pad.button_index == JOY_BUTTON_A):
		return
	viewport.set_input_as_handled()
	if event.is_echo():
		return
	if event.is_pressed():
		if _confirm_press == null:
			_confirm_press = event
			_confirm_row = focus
	elif _confirm_press != null and event.device == _confirm_press.device and event.is_match(_confirm_press):
		_confirm_press = null
		if index >= 0 and _confirm_row == focus:
			if focus == _close_button:
				close()
			else:
				buy(entries[index]["id"])


func _layout() -> void:
	if _content == null:
		return
	var safe := SafeArea.get_safe_rect()
	var width := minf(config.panel_max_width, safe.size.x - 8)
	var left := roundf(safe.get_center().x - width * 0.5)
	var top := safe.position.y + 3
	var close_y := roundf(safe.end.y - config.bottom_margin - config.close_button_size.y)
	_cover = Rect2(left, top, width, 49)
	_title.position = Vector2(left + 55, top + 2)
	_title.size = Vector2(width - 59, 25)
	_balance_caption.position = Vector2(left + 55, top + 27)
	_balance_caption.size = Vector2(24, 16)
	_snack_icon.position = Vector2(left + 80, top + 30)
	_snack_icon.size = Vector2(12, 12)
	_snack_label.position = Vector2(left + 95, top + 26)
	_snack_label.size = Vector2(width - 98, 18)
	_hint.position = Vector2(left, top + 49)
	_hint.size = Vector2(width, 15)
	_close_button.size = config.close_button_size
	_close_button.position = Vector2(roundf(safe.get_center().x - _close_button.size.x * 0.5), close_y)
	var list_top := top + 64
	_scroll.position = Vector2(left, list_top)
	_scroll.size = Vector2(width, maxf(config.row_height, close_y - 4 - list_top))
	for id: StringName in _rows:
		_layout_row(id)
	_content.queue_redraw()


func _layout_row(id: StringName) -> void:
	var r: Dictionary = _rows[id]
	var row := r["row"] as Control
	var w := row.size.x
	(r["button"] as Button).set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tag := _price_rect(row)
	(r["name"] as Label).position = Vector2(38, 1)
	(r["name"] as Label).size = Vector2(34, 19)
	(r["effect"] as Label).position = Vector2(38, 19)
	(r["effect"] as Label).size = Vector2(maxf(1, w - 42), 16)
	var maxed := TrainingShop.is_maxed(r["entry"], level_of(id))
	var icon_space := 0 if maxed else 11
	(r["price"] as Label).position = tag.position + Vector2(icon_space, 0)
	(r["price"] as Label).size = tag.size - Vector2(icon_space, 0)
	(r["reason"] as Label).position = Vector2(tag.position.x - 47, 3)
	(r["reason"] as Label).size = Vector2(45, 16)


func _price_rect(row: Control) -> Rect2:
	return Rect2(row.size.x - 41, 4, 36, 15)


func _rank_point(index: int) -> Vector2:
	return Vector2(7 + index * 5.5, 33)


func _insignia(ci: Control, dest: Rect2, index: int) -> void:
	var source := Rect2((index % 3) * 192, floori(index / 3.0) * 192, 192, 192)
	ci.draw_texture_rect_region(INSIGNIA, dest, source)


func _draw_cover() -> void:
	var c := _content
	var box := _cover
	c.draw_rect(box, BRASS)
	c.draw_rect(box.grow(-1), DEEP)
	c.draw_rect(box.grow(-3), Color("396058"), false, 1)
	c.draw_line(box.position + Vector2(49, 6), box.position + Vector2(49, 43), BRASS, 1)
	_insignia(c, Rect2(box.position + Vector2(3, 2), Vector2(45, 45)), 5)


func _draw_row(id: StringName) -> void:
	var r: Dictionary = _rows[id]
	var row := r["row"] as Control
	var level := level_of(id)
	var maxed := TrainingShop.is_maxed(r["entry"], level)
	var tag := _price_rect(row)
	var rect := Rect2(Vector2.ZERO, row.size)
	row.draw_rect(rect, Color("967849"))
	row.draw_rect(rect.grow(-1), Color("ecdbb6"))
	row.draw_line(Vector2(3, 2), Vector2(row.size.x - 3, 2), Color("fff0c8"), 1)
	var emblem := EMBLEM_RECT
	_insignia(row, emblem, EMBLEMS.get(id, 5))
	row.draw_line(Vector2(36, 5), Vector2(36, row.size.y - 5), Color("c7ac81"), 1)
	for i in mini(int(r["entry"]["max_level"]), 5):
		var point := _rank_point(i)
		row.draw_circle(point, 2.2, Color("776143"), true, -1, true)
		row.draw_circle(point, 1.4, DEEP if i < level else Color("f4e8cd"), true, -1, true)
	var tag_fill := Color("725132") if maxed else (DEEP if can_buy(id) else Color("595249"))
	row.draw_rect(tag, tag_fill)
	if not maxed:
		row.draw_texture_rect(_snack_icon.texture, Rect2(tag.position + Vector2(3, 2), Vector2(11, 11)), false)
	if _flash.has(id):
		var t := clampf(float(_flash[id]) / maxf(config.flash_sec, 0.01), 0.0, 1.0)
		row.draw_rect(emblem, Color(1, 0.87, 0.49, 0.24 * t))
	if row.has_focus():
		row.draw_rect(rect.grow(-1), DEEP, false, 2)
		row.draw_rect(Rect2(1, 2, 2, row.size.y - 4), Color("bd843b"))
