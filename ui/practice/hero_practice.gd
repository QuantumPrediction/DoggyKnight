class_name HeroPractice
extends Control
## A transient child of the class picker. The only output is a request to dismiss.
signal closed()
enum Page { INTRO, ORDER, FIGHT, PAUSED, NEXT, REPLAY, REVIEW, PRICES, RECEIPT }
const Round = preload("res://game/practice/hero_practice_round.gd")
const GOLD := Color("ffe197")

var page := Page.INTRO
var candidate: StringName
var order: Array[StringName] = []
var results: Array[Dictionary] = []
var replay_choice: StringName
var price_choice := ""
var field := PracticeField.new()
var menu := PanelContainer.new()
var buttons: Array[Button] = []
var _list := VBoxContainer.new()
var _scroll := ScrollContainer.new()
var _veil := ColorRect.new()
var _generation := 0
var _closed := false

func _ready() -> void:
	UiKit.setup_root(self)
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var backdrop := TextureRect.new()
	backdrop.texture = StoryArt.world(1, 3)
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(field)
	field.hide()
	field.paused.connect(pause_round)
	field.completed.connect(_complete)
	_veil.color = Color("10201e77")
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_veil)
	_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(menu)
	var style := PracticeField.panel_style()
	style.set_content_margin_all(8)
	menu.add_theme_stylebox_override("panel", style)
	menu.add_child(_scroll)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.add_child(_list)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list.alignment = BoxContainer.ALIGNMENT_CENTER
	_list.add_theme_constant_override("separation", 4)
	get_viewport().size_changed.connect(layout)
	EventBus.app_backgrounded.connect(pause_round)
	layout()
	intro()

func layout() -> void:
	size = SafeArea.get_screen_size()
	var safe := SafeArea.get_safe_rect().grow(-6)
	menu.size = Vector2(minf(178, safe.size.x), minf(282, safe.size.y))
	menu.position = (safe.get_center() - menu.size / 2).floor()
	field.layout()

func _start_page(next: int, heading: String) -> void:
	_generation += 1
	page = next
	field.play(false)
	_veil.show()
	menu.show()
	for control in _list.get_children():
		_list.remove_child(control)
		control.queue_free()
	buttons.clear()
	_scroll.scroll_vertical = 0
	_note(heading, 13, GOLD)
	var rule := ColorRect.new()
	rule.color = Color("c59049")
	rule.custom_minimum_size.y = 1
	_list.add_child(rule)

func _note(copy: String, points := 9, ink := Color("fff2d8")) -> void:
	var label := UiKit.wrapped_label(copy, 0, &"LabelLight", HORIZONTAL_ALIGNMENT_CENTER)
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", ink)
	_list.add_child(label)

func _button(tag: String, copy: String, action: Callable, primary := false) -> Button:
	var button := UiKit.button(copy, &"" if primary else &"ButtonAlt", Vector2(0, 26), true)
	button.name = tag
	button.add_theme_font_size_override("font_size", 9)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var token := _generation
	button.pressed.connect(func() -> void:
		if token == _generation and not _closed and is_visible_in_tree() and not is_queued_for_deletion():
			action.call())
	_list.add_child(button)
	buttons.append(button)
	UiKit.focus_ring(buttons)
	if buttons.size() == 1:
		button.grab_focus()
	return button

func _card(id: StringName, action: Callable, title := "") -> void:
	var button := _button(String(id), "", action)
	button.accessibility_name = Characters.display_name(id) if title.is_empty() else title
	button.custom_minimum_size.y = 46
	var icon := TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture = StoryArt.texture("characters/%s_portrait" % id) if Round.PAIRS.has(id) else StoryArt.motion_pose(Characters.archetype(id), 0)
	button.add_child(icon)
	icon.position = Vector2(4, 3)
	icon.size = Vector2(40, 40)
	var caption := UiKit.wrapped_label(Characters.display_name(id) if title.is_empty() else title, 0, &"LabelLight", HORIZONTAL_ALIGNMENT_CENTER)
	caption.add_theme_font_size_override("font_size", 9)
	caption.add_theme_color_override("font_color", Color("fff1cc"))
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	button.add_child(caption)
	caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caption.offset_left = 44
	caption.offset_right = -5

func intro() -> void:
	candidate = &""
	field.drill = null
	results.clear()
	order.clear()
	replay_choice = &""
	price_choice = ""
	_start_page(Page.INTRO, tr("UI_DRILL_TITLE"))
	_note(tr("UI_DRILL_EXPLAIN"))
	_card(&"shield_warden", _pair.bind(&"shield_warden"), tr("UI_DRILL_SHIELD"))
	_card(&"storm_weaver", _pair.bind(&"storm_weaver"), tr("UI_DRILL_STORM"))
	_note(tr("UI_DRILL_OFFLINE" if EntitlementResolver.offline_ios() else "UI_DRILL_LOCAL"), 8)
	_button("Return", tr("UI_BACK"), close)

func _pair(id: StringName) -> void:
	candidate = id
	_start_page(Page.ORDER, tr("UI_DRILL_FIRST"))
	_note(tr("UI_DRILL_RULE"))
	_card(Round.PAIRS[id], _first.bind(Round.PAIRS[id]))
	_card(id, _first.bind(id))
	_note(tr("UI_DRILL_MOVE"), 8)
	_button("Return", tr("UI_BACK"), intro)


func open_candidate(id: StringName) -> void:
	if Round.PAIRS.has(id):
		_pair(id)
	else:
		intro()

func _first(id: StringName) -> void:
	order.assign([id, candidate if id != candidate else Round.PAIRS[candidate]])
	_begin(id)

func _begin(id: StringName) -> void:
	_generation += 1
	page = Page.FIGHT
	menu.hide()
	_veil.hide()
	field.begin(Round.new(id))

func pause_round() -> void:
	if page != Page.FIGHT or _closed:
		return
	_start_page(Page.PAUSED, tr("UI_PAUSED"))
	_note(Characters.display_name(field.drill.id))
	_note(tr("UI_DRILL_OFFLINE" if EntitlementResolver.offline_ios() else "UI_DRILL_LOCAL"), 8)
	_button("Resume", tr("UI_RESUME"), _resume, true)
	_button("Leave", tr("UI_DRILL_EXIT"), close)

func _resume() -> void:
	_generation += 1
	page = Page.FIGHT
	menu.hide()
	_veil.hide()
	field.play(true)

func _complete() -> void:
	if page != Page.FIGHT or not field.drill.finished():
		return
	var sample := field.drill.record.duplicate()
	sample.id = field.drill.id
	results.append(sample)
	if results.size() == 1:
		_start_page(Page.NEXT, tr("UI_DRILL_HALF"))
		_note(tr("UI_DRILL_SAME"))
		_card(order[1], _begin.bind(order[1]))
		_button("Leave", tr("UI_DRILL_EXIT"), close)
	elif results.size() == 2:
		_start_page(Page.REPLAY, tr("UI_DRILL_REPLAY"))
		_note(tr("UI_DRILL_THINK"))
		for id in order:
			_card(id, _pick_replay.bind(id))
		_button("Stop", tr("UI_DRILL_STOP"), _pick_replay.bind(&"none"))
	else:
		_review()

func _pick_replay(id: StringName) -> void:
	if page != Page.REPLAY or replay_choice != &"":
		return
	replay_choice = id
	if id == &"none":
		_review()
	else:
		_begin(id)

func _review() -> void:
	_start_page(Page.REVIEW, tr("UI_DRILL_REVIEW"))
	for i in results.size():
		var r := results[i]
		var hero := Characters.display_name(r.id)
		_note(tr("UI_DRILL_REPLAYED") % hero if i == 2 else hero, 10, GOLD)
		match r.id:
			&"shield_warden": _note(tr("UI_DRILL_WARDEN_STATS") % [r.blocks, r.counters])
			&"storm_weaver": _note(tr("UI_DRILL_STORM_STATS") % [r.charges, r.turns, r.multi, r.jumps], 8)
			&"moon_sage": _note(tr("UI_DRILL_ARC_STATS") % [r.attacks, r.jumps])
			_: _note(tr("UI_DRILL_BASE_STATS") % [r.attacks, r.dodges])
	if not EntitlementResolver.offline_ios():
		_button("Info", tr("UI_DRILL_VIEW"), _prices)
	_button("Again", tr("UI_DRILL_AGAIN"), intro)
	_button("Leave", tr("UI_DRILL_EXIT"), close)

func _prices() -> void:
	if EntitlementResolver.offline_ios() or results.size() < 2 or replay_choice == &"" or not price_choice.is_empty():
		return
	_start_page(Page.PRICES, tr("UI_DRILL_STUDY"))
	_note(tr("UI_DRILL_NO_CHARGE"), 8)
	for key in ["hero_" + String(candidate), "starter_pack"]:
		var entry := CommerceCatalog.product(key)
		var owned := CommerceCatalog.owned(GameState.profile, entry)
		var price := tr("UI_DRILL_OWNED") if owned else "US$%.2f" % (int(entry.usd_cents) / 100.0)
		_note(CommerceCatalog.title(entry) + "  " + price, 9, GOLD)
		if key == "starter_pack":
			_note(tr("UI_DRILL_PACK") % [entry.coins, entry.gems, tr("EQUIP_" + String(entry.item).to_upper())], 8)
		else:
			_note(tr("UI_DRILL_FULL"), 8)
		var choice := _button(key, tr("UI_DRILL_PICK_PACK" if key == "starter_pack" else "UI_DRILL_PICK_HERO"), _choose.bind(key))
		choice.disabled = owned
	_button("Free", tr("UI_DRILL_FREE"), _choose.bind("free"))
	_button("Leave", tr("UI_DRILL_EXIT"), close)
	buttons[-2].grab_focus()
	var available: Array[Button] = buttons.filter(func(b: Button) -> bool: return not b.disabled)
	UiKit.focus_ring(available)

func _choose(key: String) -> void:
	if page != Page.PRICES or not price_choice.is_empty():
		return
	if key != "free" and (key not in ["hero_" + String(candidate), "starter_pack"] or CommerceCatalog.owned(GameState.profile, CommerceCatalog.product(key))):
		return
	price_choice = key
	_start_page(Page.RECEIPT, tr("UI_DRILL_DONE"))
	_note(tr("UI_DRILL_REPLAYED") % (tr("UI_DRILL_STOP") if replay_choice == &"none" else Characters.display_name(replay_choice)))
	_note(tr("UI_DRILL_PREFERENCE") % (tr("UI_DRILL_FREE") if key == "free" else CommerceCatalog.title(CommerceCatalog.product(key))))
	_note(tr("UI_DRILL_NO_CHARGE"), 8)
	_button("Again", tr("UI_DRILL_AGAIN"), intro)
	_button("Leave", tr("UI_DRILL_EXIT"), close)

func close() -> void:
	if _closed:
		return
	_closed = true
	field.play(false)
	hide()
	closed.emit()

func back() -> void:
	match page:
		Page.FIGHT: pause_round()
		Page.PAUSED: _resume()
		Page.ORDER: intro()
		Page.PRICES: _review()
		_: close()

func _input(event: InputEvent) -> void:
	if _closed or not is_visible_in_tree():
		return
	var pad := event as InputEventJoypadButton
	if event.is_action(&"back") or event.is_action(&"ui_cancel") or (pad and pad.button_index == JOY_BUTTON_B):
		get_viewport().set_input_as_handled()
		if event.is_released():
			back()
	elif page == Page.FIGHT and field.motion(event):
		get_viewport().set_input_as_handled()
	elif pad:
		UiKit.forward_menu_pad(pad, get_viewport())
