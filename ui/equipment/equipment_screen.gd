class_name EquipmentScreen
extends Control
## Illustrated armory. Preview never mutates a profile; every purchase is confirmed.
signal closed()
var commit: Callable
var hero: String = "knight"
var tab: String = "owned"
var selected: String = "training_sword"
var _root: VBoxContainer
var _classes: GridContainer
var _tabs: HBoxContainer
var _banner_title: Label
var _banner_meta: Label
var _wallet: HBoxContainer
var _list: VBoxContainer
var _details: VBoxContainer
var _actions: VBoxContainer
var _body_scroll: ScrollContainer
var _showing_details: bool = false
var _choosing_element: bool = false
var _element_choice: String = ""
var _message: Label
var _confirm: Dictionary = {}
var _class_buttons: Dictionary = {}
var _tab_buttons: Dictionary = {}
var _preview_slot: String = "weapon"
var _fitting_mode := "try"
var slot_filter := "all"
var _filters: HBoxContainer
var _filter_buttons: Dictionary = {}
var _return_scroll := 0
var _return_item := ""
var _focus_target := ""
var _help_button: Button
var _receipt := ""
const ITEM_ATLAS: Texture2D = preload("res://assets/illustrated/equipment/equipment_cutout.png")
const AtelierArt := preload("res://ui/equipment/atelier_art.gd")
const FittingFigure := preload("res://ui/illustrated/worn_gear_preview.gd")
const BANNER: Texture2D = preload("res://assets/illustrated/equipment/armory_forge.png")
const BODY_FONT: Font = preload("res://assets/fonts/StorySans.otf")
const TITLE_FONT: Font = preload("res://assets/fonts/StorySerif.otf")
const INK := Color("122a2d")
const GOLD := Color("edc778")
const CREAM := Color("f6edd8")
const MUTED := Color("b7c8bc")
const GREEN := Color("a9dfb1")
const RED := Color("f2ad98")
const HERO_NAMES := {"knight": "騎士", "mage": "法師", "archer": "弓手"}
const SLOT_NAMES := {"weapon": "武器", "armor": "護甲", "treasure_a": "寶物一", "treasure_b": "寶物二"}
const SET_NAMES := {"guardian": "守誓", "ranger": "林行", "scholar": "星學"}
const SET_EFFECTS := {"guardian": "活力 +8%", "ranger": "移速 +6%", "scholar": "經驗 +8%"}
const STAT_NAMES := {"attack_damage": "攻擊", "attack_range": "攻擊範圍", "attack_interval": "攻擊間隔", "max_vigor": "活力", "move_speed": "移速", "damage_taken_mult": "承傷倍率", "pickup_radius": "拾取", "exp_mult": "經驗倍率"}

func _ready() -> void:
	UiKit.setup_root(self)
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	theme = theme.duplicate()
	theme.default_font = BODY_FONT
	hero = GameState.equipment_identity()
	if not GameState.equipment.owned.keys().any(func(id: String) -> bool:
		return EquipmentInventory.item(id).get("hero", "") in [String(Characters.archetype(hero)), "all"] and int(GameState.equipment.owned[id]) > 0):
		tab = "common"
	var bg := ColorRect.new()
	bg.color = INK
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_root = VBoxContainer.new()
	_root.add_theme_constant_override("separation", 2)
	add_child(_root)
	_root.minimum_size_changed.connect(_layout.call_deferred)
	var banner := Control.new()
	banner.custom_minimum_size.y = 26
	_root.add_child(banner)
	var painting := _picture(BANNER, Vector2.ZERO)
	painting.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	painting.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	banner.add_child(painting)
	_banner_title = _label(tr("UI_SHOP_ARMORY"), 14, GOLD)
	_banner_title.add_theme_font_override("font", TITLE_FONT)
	_banner_title.position = Vector2(5, 2)
	_banner_title.size = Vector2(130, 18)
	banner.add_child(_banner_title)
	_banner_meta = _label("", 6, CREAM)
	_banner_meta.position = Vector2(5, 16)
	_banner_meta.size = Vector2(140, 10)
	_banner_meta.add_theme_constant_override("outline_size", 2)
	banner.add_child(_banner_meta)
	_wallet = HBoxContainer.new()
	_wallet.add_theme_constant_override("separation", 3)
	_root.add_child(_wallet)
	var classes := GridContainer.new()
	classes.columns = 3
	_classes = classes
	classes.add_theme_constant_override("h_separation", 2)
	classes.add_theme_constant_override("v_separation", 2)
	_root.add_child(classes)
	for id in EquipmentInventory.HEROES:
		var button := _button(Characters.display_name(id), func() -> void: _choose_hero(id))
		button.clip_text = true
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		button.add_theme_font_size_override("font_size", 7)
		_class_buttons[id] = button
		classes.add_child(button)
	var tabs := HBoxContainer.new()
	_tabs = tabs
	tabs.add_theme_constant_override("separation", 2)
	_root.add_child(tabs)
	for id in ["owned", "common", "epic"]:
		var tab_key: String = {"owned": "UI_ARMORY_TAB_OWNED", "common": "UI_ARMORY_TAB_COMMON", "epic": "UI_ARMORY_TAB_EPIC"}[id]
		var button := _button(tr(tab_key), func() -> void: _choose_tab(id))
		button.clip_text = true
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_tab_buttons[id] = button
		tabs.add_child(button)
	_filters = HBoxContainer.new()
	_filters.add_theme_constant_override("separation", 2)
	_root.add_child(_filters)
	for id: String in ["all", "weapon", "armor", "treasure"]:
		var filter_key: String = {"all": "UI_ARMORY_FILTER_ALL", "weapon": "UI_ARMORY_FILTER_WEAPON", "armor": "UI_ARMORY_FILTER_ARMOR", "treasure": "UI_ARMORY_FILTER_TREASURE"}[id]
		var button := _button(tr(filter_key), _choose_filter.bind(id))
		button.name = "Filter_" + id
		button.clip_text = true
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_filter_buttons[id] = button
		_filters.add_child(button)
	_body_scroll = ScrollContainer.new()
	_body_scroll.custom_minimum_size.y = 48
	_body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body_scroll.follow_focus = true
	_root.add_child(_body_scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_scroll.add_child(content)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 5)
	content.add_child(_list)
	_details = VBoxContainer.new()
	_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_details.add_theme_constant_override("separation", 5)
	content.add_child(_details)
	_actions = VBoxContainer.new()
	_actions.add_theme_constant_override("separation", 4)
	_root.add_child(_actions)
	_message = _label(tr("UI_ARMORY_FOOTER_NOTE"), 7, MUTED)
	_root.add_child(_message)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 4)
	_root.add_child(footer)
	_help_button = _button(tr("UI_ARMORY_RULES"), _help)
	_help_button.clip_text = true
	_help_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_help_button.add_theme_font_size_override("font_size", 7)
	footer.add_child(_help_button)
	var shop_btn := _button(tr("UI_SHOP_TITLE"), func() -> void: EventBus.shop_requested.emit())
	shop_btn.clip_text = true
	shop_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	shop_btn.add_theme_font_size_override("font_size", 7)
	footer.add_child(shop_btn)
	var back_btn := _button(tr("UI_ARMORY_BACK"), func() -> void:
		if not back():
			closed.emit())
	back_btn.clip_text = true
	back_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	back_btn.add_theme_font_size_override("font_size", 7)
	footer.add_child(back_btn)
	get_viewport().size_changed.connect(_layout)
	_layout()
	refresh()

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var pad := event as InputEventJoypadButton
	if event.is_pressed() and not event.is_echo() and (event.is_action_pressed("back") or (pad != null and pad.button_index == JOY_BUTTON_B)):
		get_viewport().set_input_as_handled()
		if not back():
			closed.emit()
		return
	if pad != null:
		UiKit.forward_menu_pad(pad, get_viewport())

func _sync_navigation() -> void:
	var buttons: Array[Button] = []
	for node: Node in _root.find_children("*", "Button", true, false):
		var button := node as Button
		if button.is_visible_in_tree() and not button.disabled:
			buttons.append(button)
	UiKit.focus_ring(buttons)
	var current := get_viewport().gui_get_focus_owner()
	if not _focus_target.is_empty() or current not in buttons:
		var preferred: Button
		for button: Button in buttons:
			if button.name == _focus_target:
				preferred = button
		if preferred == null and not buttons.is_empty():
			preferred = buttons[0]
		if preferred != null:
			preferred.grab_focus()
	_focus_target = ""

func _choose_filter(id: String) -> void:
	if id not in ["all", "weapon", "armor", "treasure"]:
		return
	slot_filter = id
	_body_scroll.scroll_vertical = 0
	_focus_target = "Filter_" + id
	refresh()

func _layout() -> void:
	size = SafeArea.get_screen_size()
	var safe := DisplayProfile.storybook_panel_rect(SafeArea.get_safe_rect(), 6.0, 232.0)
	_root.position = safe.position
	_root.size = safe.size

func _label(text: String, size_px: int = 9, color: Color = CREAM) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", BODY_FONT)
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("outline_size", 0)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _style(fill: Color, border: Color, padding: int = 4) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = padding
	style.content_margin_right = padding
	style.content_margin_top = padding
	style.content_margin_bottom = padding
	return style

func _skin(button: Button, active: bool = false) -> void:
	button.add_theme_stylebox_override("normal", _style(Color("33483e") if active else Color("1b3739"), GOLD if active else Color("52645c")))
	button.add_theme_stylebox_override("hover", _style(Color("34514b"), GOLD))
	button.add_theme_stylebox_override("pressed", _style(Color("625431"), GOLD))
	button.add_theme_stylebox_override("focus", _style(Color(0, 0, 0, 0), Color("fff0ac"), 0))
	button.add_theme_stylebox_override("disabled", _style(Color("233636"), Color("4b5b55")))
	button.add_theme_color_override("font_color", GOLD if active else CREAM)
	button.add_theme_color_override("font_hover_color", CREAM)
	button.add_theme_color_override("font_pressed_color", CREAM)
	button.add_theme_color_override("font_disabled_color", MUTED)
	button.add_theme_constant_override("outline_size", 0)
	button.add_theme_font_override("font", BODY_FONT)

func _button(text: String, action: Callable, width: float = 0) -> Button:
	var button := UiKit.button(text, &"ButtonAlt", Vector2(width, 24))
	button.add_theme_font_size_override("font_size", 8)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_skin(button)
	button.pressed.connect(action)
	return button

func _picture(texture: Texture2D, minimum: Vector2) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = minimum
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return picture

static func icon(entry: Dictionary) -> Texture2D:
	var painted := StoryArt.object_icon(String(entry.get("id", "")))
	if painted != null:
		return painted
	var atlas := AtlasTexture.new()
	atlas.atlas = ITEM_ATLAS
	var cell := Vector2(ITEM_ATLAS.get_width() / 6.0, ITEM_ATLAS.get_height() / 3.0)
	var index := int(entry.icon)
	atlas.region = Rect2(Vector2(index % 6, floori(index / 6.0)) * cell, cell)
	atlas.filter_clip = true
	return atlas

func _clear(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

func _choose_hero(id: String) -> void:
	_choosing_element = false
	hero = id
	selected = {"knight": "training_sword", "mage": "apprentice_staff", "archer": "ash_bow"}[String(Characters.archetype(id))]
	_confirm.clear()
	_showing_details = false
	_body_scroll.scroll_vertical = 0
	refresh()

func _choose_tab(id: String) -> void:
	_choosing_element = false
	tab = id
	_confirm.clear()
	_showing_details = false
	_body_scroll.scroll_vertical = 0
	refresh()

func _currency_name(key: String) -> String:
	match key:
		"coins": return tr("UI_ARMORY_COINS")
		"gems": return tr("UI_ARMORY_GEMS")
		"shards": return tr("UI_ARMORY_SHARDS")
		_: return key

func _slot_name(slot: String) -> String:
	match slot:
		"weapon": return tr("UI_ARMORY_SLOT_WEAPON")
		"armor": return tr("UI_ARMORY_SLOT_ARMOR")
		"treasure_a": return tr("UI_ARMORY_SLOT_TREASURE_A")
		"treasure_b": return tr("UI_ARMORY_SLOT_TREASURE_B")
		_: return SLOT_NAMES.get(slot, slot)

func _set_name(group: String) -> String:
	match group:
		"guardian": return tr("UI_ARMORY_SET_GUARDIAN")
		"ranger": return tr("UI_ARMORY_SET_RANGER")
		"scholar": return tr("UI_ARMORY_SET_SCHOLAR")
		_: return SET_NAMES.get(group, group)

func _set_effect(group: String) -> String:
	match group:
		"guardian": return tr("UI_ARMORY_SET_FX_GUARDIAN")
		"ranger": return tr("UI_ARMORY_SET_FX_RANGER")
		"scholar": return tr("UI_ARMORY_SET_FX_SCHOLAR")
		_: return SET_EFFECTS.get(group, group)

func _stat_name(key: String) -> String:
	var tr_key := "UI_ARMORY_STAT_" + key.to_upper()
	var val := tr(tr_key)
	return val if val != tr_key else STAT_NAMES.get(key, key)

func _quality_name(quality: String) -> String:
	return tr("UI_ARMORY_QUALITY_COMMON") if quality == "common" else tr("UI_ARMORY_QUALITY_EPIC")

func refresh() -> void:
	var profile := GameState.equipment
	_clear(_wallet)
	var wide_balance := maxi(int(profile.coins), maxi(int(profile.gems), int(profile.shards))) >= 10000
	for key in ["coins", "gems", "shards"]:
		var box := PanelContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_theme_stylebox_override("panel", _style(Color("1a3335"), Color("42554d"), 2))
		_wallet.add_child(box)
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 2)
		box.add_child(row)
		row.add_child(_picture(AtelierArt.emblem(key), Vector2(11, 11)))
		var currency: String = _currency_name(key)
		var text := "%s\n%d" if wide_balance else "%s %d"
		var label := _label(text % [currency, profile[key]], 7, GOLD if key == "coins" else CREAM)
		label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(label)
	for id in _class_buttons:
		_skin(_class_buttons[id], id == hero)
	for id in _tab_buttons:
		_skin(_tab_buttons[id], id == tab)
	for id in _filter_buttons:
		_skin(_filter_buttons[id], id == slot_filter)
	_clear(_list)
	var entries: Array[Dictionary] = []
	var featured: Dictionary = {}
	for entry in EquipmentInventory.RULES.items:
		if entry.hero != "all" and entry.hero != String(Characters.archetype(hero)):
			continue
		if slot_filter != "all" and entry.slot != slot_filter:
			continue
		if tab == "owned":
			if int(profile.owned.get(entry.id, 0)) == 0:
				continue
		elif entry.quality != tab:
			continue
		entries.append(entry)
		if featured.is_empty() or selected == entry.id:
			featured = entry
	var count := _label(tr("UI_ARMORY_SHELF_COUNT") % [Characters.display_name(hero), entries.size(), tr("UI_ARMORY_EQUIPPED_FIRST") if tab == "owned" else ""], 7, MUTED)
	count.name = "ShelfCount"
	_list.add_child(count)
	if tab == "owned":
		if slot_filter == "all":
			_loadout_display(profile)
			_loadout_strip(profile)
			_resonance_summary(_list, profile)
		entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			var worn: Array = profile.loadouts.get(hero, {}).values()
			if worn.has(a.id) != worn.has(b.id):
				return worn.has(a.id)
			return str(a.id) < str(b.id))
	elif not featured.is_empty():
		_list.add_child(_featured_item(featured, profile))
		entries.erase(featured)
	if featured.is_empty():
		_list.add_child(_label(tr("UI_ARMORY_EMPTY_OWNED") if tab == "owned" else tr("UI_ARMORY_EMPTY_SHELF"), 9, MUTED))
		var browse := _button(tr("UI_ARMORY_GO_TREASURE") if slot_filter == "treasure" else tr("UI_ARMORY_BROWSE_COMMON") if tab == "owned" else tr("UI_ARMORY_SHOW_ALL"), func() -> void:
			if slot_filter == "treasure" and tab != "epic":
				_choose_tab("epic")
			elif tab == "owned":
				_choose_tab("common")
			else:
				_choose_filter("all"))
		browse.name = "BrowseEmptyShelf"
		_list.add_child(browse)
	if not entries.is_empty():
		var grid := GridContainer.new()
		grid.columns = 2
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", 4)
		grid.add_theme_constant_override("v_separation", 4)
		_list.add_child(grid)
		for entry in entries:
			grid.add_child(_item_card(entry, profile))
	_list.visible = not _showing_details
	_details.visible = _showing_details
	_details_refresh()
	_layout.call_deferred()

func _piece_type(entry: Dictionary) -> String:
	match str(entry.slot):
		"weapon": return tr("UI_ARMORY_FILTER_WEAPON")
		"armor": return tr("UI_ARMORY_FILTER_ARMOR")
		"treasure": return tr("UI_ARMORY_FILTER_TREASURE")
		_: return str(entry.slot)

func _price(entry: Dictionary) -> String:
	if entry.quality == "epic":
		return tr("UI_ARMORY_PRICE_EPIC") % [int(entry.coins), int(entry.gems)]
	return tr("UI_ARMORY_PRICE_COINS") % int(entry.coins)

func _availability(entry: Dictionary, profile: Dictionary) -> String:
	var level := int(profile.owned.get(entry.id, 0))
	if level == 0:
		if int(entry.chapter) > mini(GameState.chapters_cleared + 1, GameState.CHAPTER_COUNT):
			return tr("UI_ARMORY_CHAPTER_OPEN") % int(entry.chapter)
		return tr("UI_ARMORY_UNOWNED")
	if level >= EquipmentInventory.cap(entry):
		return tr("UI_ARMORY_MAXED")
	var cost := EquipmentInventory.upgrade_cost(entry, level)
	var needs_coins := int(profile.coins) < int(cost.coins)
	var needs_shards := int(profile.shards) < int(cost.shards)
	if needs_coins and needs_shards:
		return tr("UI_ARMORY_NEED_BOTH")
	if needs_coins or needs_shards:
		return tr("UI_ARMORY_NEED_COINS") if needs_coins else tr("UI_ARMORY_NEED_SHARDS")
	return tr("UI_ARMORY_CAN_FORGE")

func _owned_rank(entry: Dictionary, profile: Dictionary) -> String:
	var equipped: bool = profile.loadouts.get(hero, {}).values().has(entry.id)
	return "%s Lv.%d/%d" % [tr("UI_ARMORY_EQUIPPED") if equipped else tr("UI_ARMORY_OWNED"), int(profile.owned[entry.id]), EquipmentInventory.cap(entry)]

func _case_text(copy: VBoxContainer, text: String, size_px: int, color: Color, title: bool = false) -> Label:
	var label := _label(text, size_px, color)
	if title:
		label.add_theme_font_override("font", TITLE_FONT)
	label.add_theme_color_override("font_outline_color", Color("1a211f"))
	label.add_theme_constant_override("outline_size", 2)
	label.add_theme_constant_override("line_spacing", 0)
	copy.add_child(label)
	return label

func _featured_item(entry: Dictionary, profile: Dictionary) -> Button:
	var button := _button("", func() -> void: show_item(entry.id))
	button.name = "Item_" + entry.id
	button.tooltip_text = tr("UI_ARMORY_VIEW_ITEM") % EquipmentInventory.display_name(entry.id)
	button.accessibility_name = _accessible_item_name(entry, profile)
	button.custom_minimum_size.y = 68
	_skin(button, true)
	var display := AtelierArt.case_art(entry.quality)
	button.add_child(display)
	display.offset_left = 1
	display.offset_right = -1
	display.offset_top = 1
	display.offset_bottom = -1
	_display_item(display, entry, profile)
	return button

func _accessible_item_name(entry: Dictionary, profile: Dictionary) -> String:
	var status := _owned_rank(entry, profile) if int(profile.owned.get(entry.id, 0)) > 0 else _price(entry)
	return "%s · %s · %s · %s" % [EquipmentInventory.display_name(entry.id), _piece_type(entry), status, _availability(entry, profile)]

func _display_item(display: TextureRect, entry: Dictionary, profile: Dictionary) -> void:
	var specimen := _picture(icon(entry), Vector2.ZERO)
	specimen.name = "Specimen"
	AtelierArt.place_exhibit(display, specimen)
	var copy := AtelierArt.caption(display)
	var meta := _case_text(copy, tr("UI_ARMORY_MAX_LV") % [_quality_name(entry.quality), _piece_type(entry), EquipmentInventory.cap(entry)], 7, GOLD)
	meta.autowrap_mode = TextServer.AUTOWRAP_OFF
	meta.clip_text = true
	meta.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var title := _case_text(copy, EquipmentInventory.display_name(entry.id), 9, CREAM, true)
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if int(profile.owned.get(entry.id, 0)) > 0:
		_case_text(copy, _owned_rank(entry, profile), 7, GREEN)
	else:
		_case_text(copy, _price(entry), 8, GOLD)
	_case_text(copy, _availability(entry, profile), 7, MUTED)

func _loadout_display(profile: Dictionary) -> void:
	var display := _dressing_case(_list)
	(display.get_node("Hero") as WornGearPreview).set_appearance(StringName(hero), profile)
	var copy := AtelierArt.caption(display)
	var stats := EquipmentPreview.stats(profile, hero)
	_case_text(copy, tr("UI_ARMORY_CURRENT_LOADOUT") % Characters.display_name(hero), 10, CREAM, true)
	_case_text(copy, tr("UI_ARMORY_ATK_VIGOR") % [stats.attack_damage, stats.max_vigor], 8, GOLD)
	_case_text(copy, tr("UI_ARMORY_ATK_INTERVAL") % stats.attack_interval, 7, MUTED)

func _dressing_case(parent: VBoxContainer) -> TextureRect:
	var display := AtelierArt.case_art("owned")
	display.name = "FittingRoom"
	display.custom_minimum_size.y = 58
	parent.add_child(display)
	var figure := FittingFigure.new()
	figure.name = "Hero"
	AtelierArt.place_exhibit(display, figure)
	return display

func _loadout_strip(profile: Dictionary) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	_list.add_child(row)
	for slot in EquipmentInventory.SLOTS:
		var id: String = profile.loadouts.get(hero, {}).get(slot, "")
		var button := _button("", func() -> void:
			if id != "":
				show_item(id)
			else:
				slot_filter = "treasure" if slot.begins_with("treasure") else slot
				_choose_tab("epic" if slot.begins_with("treasure") else "common"))
		button.name = "Loadout_" + slot
		button.custom_minimum_size.y = 40
		row.add_child(button)
		var box := VBoxContainer.new()
		box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		box.offset_left = 2
		box.offset_right = -2
		box.offset_top = 2
		box.offset_bottom = -2
		box.add_theme_constant_override("separation", 1)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(box)
		if id != "":
			button.accessibility_name = _slot_name(slot) + " · " + EquipmentInventory.display_name(id)
			box.add_child(_picture(icon(EquipmentInventory.item(id)), Vector2(24, 24)))
		else:
			button.tooltip_text = tr("UI_ARMORY_SLOT_EMPTY") % _slot_name(slot)
			button.accessibility_name = button.tooltip_text
			box.add_child(_picture(AtelierArt.emblem(slot), Vector2(24, 24)))
		var label := _label(_slot_name(slot), 7, MUTED if id == "" else GOLD)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(label)

func _item_card(entry: Dictionary, profile: Dictionary) -> Button:
	var level := int(profile.owned.get(entry.id, 0))
	var equipped: bool = profile.loadouts.get(hero, {}).values().has(entry.id)
	var button := _button("", func() -> void: show_item(entry.id))
	button.name = "Item_" + entry.id
	button.custom_minimum_size = Vector2(65, 71)
	button.tooltip_text = EquipmentInventory.display_name(entry.id) + " · " + _availability(entry, profile)
	button.accessibility_name = _accessible_item_name(entry, profile)
	_skin(button, equipped)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 3
	box.offset_right = -3
	box.offset_top = 2
	box.offset_bottom = -2
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(box)
	var shelf := AtelierArt.shelf(entry.quality)
	shelf.custom_minimum_size.y = 28
	box.add_child(shelf)
	var exhibit := _picture(icon(entry), Vector2.ZERO)
	shelf.add_child(exhibit)
	exhibit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	exhibit.offset_top = 1
	exhibit.offset_bottom = -1
	var element := EquipmentInventory.element_of(profile, entry.id)
	if element != "":
		var rune := _picture(ElementArt.icon(element), Vector2(11, 11))
		button.add_child(rune)
		rune.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		rune.offset_left = -15
		rune.offset_right = -3
		rune.offset_top = 3
		rune.offset_bottom = 15
	var name_label := _label(EquipmentInventory.display_name(entry.id), 8)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	box.add_child(name_label)
	var status := _label(_owned_rank(entry, profile) if level > 0 else _price(entry), 7, GREEN if level > 0 else GOLD)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(status)
	var availability := _availability(entry, profile)
	var info := _piece_type(entry)
	if element != "":
		info += " · " + EquipmentInventory.element_name(element)
	if availability != tr("UI_ARMORY_UNOWNED"):
		info = availability
	var type_label := _label(info, 7, MUTED)
	type_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(type_label)
	return button

func _set_banner(entry: Dictionary = {}) -> void:
	_banner_meta.visible = not entry.is_empty()
	if entry.is_empty():
		_banner_title.text = tr("UI_SHOP_ARMORY")
		_banner_title.add_theme_font_size_override("font_size", 14)
		_banner_title.position.y = 3
	else:
		_banner_title.text = EquipmentInventory.display_name(entry.id)
		_banner_title.add_theme_font_size_override("font_size", 12)
		_banner_title.position.y = 1
		_banner_meta.text = _quality_name(entry.quality) + _piece_type(entry) + " · " + _set_name(entry.group)

func _fitting_room(entry: Dictionary, profile: Dictionary) -> void:
	var owned := int(profile.owned.get(entry.id, 0))
	var maximum := EquipmentInventory.cap(entry)
	_set_banner(entry)
	var display := AtelierArt.fitting_gallery()
	_details.add_child(display)
	(display.get_node("EquippedHero") as WornGearPreview).set_appearance(StringName(hero), profile)
	var captions := HBoxContainer.new()
	captions.name = "FittingCaptions"
	captions.add_theme_constant_override("separation", 0)
	_details.add_child(captions)
	var equipped: String = profile.loadouts.get(hero, {}).get(_preview_slot, "")
	for side in ["Equipped", "Preview"]:
		var caption := _label("", 8, CREAM if side == "Equipped" else GOLD)
		caption.name = side
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		captions.add_child(caption)
		if side == "Equipped":
			caption.text = tr("UI_ARMORY_WORN_LV") % int(profile.owned[equipped]) if equipped != "" else tr("UI_ARMORY_WORN_BASE")
			caption.accessibility_name = caption.text + " " + (EquipmentInventory.display_name(equipped) if equipped != "" else "")
	var row := HBoxContainer.new()
	row.name = "FittingOptions"
	row.add_theme_constant_override("separation", 2)
	_details.add_child(row)
	var modes := {"try": (tr("UI_ARMORY_TRY_OWNED") % owned if owned > 0 else tr("UI_ARMORY_TRY_BUY"))}
	if owned > 0 and owned + 1 < maximum:
		modes["next"] = tr("UI_ARMORY_TRY_NEXT") % (owned + 1)
	if owned < maximum:
		modes["max"] = tr("UI_ARMORY_TRY_MAX") % maximum
	if not modes.has(_fitting_mode):
		_fitting_mode = "try"
	for mode: String in modes:
		var button := _button(modes[mode], _choose_fitting.bind(mode))
		button.name = StringName(mode)
		button.toggle_mode = true
		button.accessibility_name = tr("UI_ARMORY_TRY_PREFIX") + modes[mode]
		row.add_child(button)
	var stats := VBoxContainer.new()
	stats.name = "FittingStats"
	stats.add_theme_constant_override("separation", 1)
	_details.add_child(stats)
	_choose_fitting(_fitting_mode)

func _choose_fitting(mode: String) -> void:
	_fitting_mode = mode
	var profile := GameState.equipment
	var level := maxi(1, int(profile.owned.get(selected, 0)))
	if mode == "max":
		level = EquipmentInventory.cap(EquipmentInventory.item(selected))
	elif mode == "next":
		level += 1
	var projected := EquipmentPreview.candidate(profile, hero, selected, _preview_slot, level)
	(_details.get_node("FittingRoom/Hero") as WornGearPreview).set_appearance(StringName(hero), projected)
	(_details.get_node("FittingCaptions/Preview") as Label).text = tr("UI_ARMORY_PREVIEW_LV") % level
	for button: Button in _details.get_node("FittingOptions").get_children():
		button.set_pressed_no_signal(button.name == mode)
		_skin(button, button.name == mode)
	var stats := _details.get_node("FittingStats") as VBoxContainer
	_clear(stats)
	_comparison_rows(EquipmentPreview.compare_loadouts(profile, projected, hero), stats)
	var effect := EquipmentInventory.effect_text(EquipmentInventory.item(selected), level)
	if not effect.is_empty():
		stats.add_child(_label(tr("UI_ARMORY_PREVIEW_EFFECT") % effect, 8, CREAM))

func _details_refresh() -> void:
	_sync_navigation.call_deferred()
	_clear(_details)
	_clear(_actions)
	_set_banner()
	_actions.visible = _showing_details
	_classes.visible = not _showing_details
	_tabs.visible = not _showing_details
	_filters.visible = not _showing_details
	_help_button.disabled = not _confirm.is_empty()
	if not _showing_details:
		return
	var entry := EquipmentInventory.item(selected)
	if entry.is_empty():
		return
	var profile := GameState.equipment
	var level := int(profile.owned.get(selected, 0))
	if _choosing_element:
		_elements_refresh(entry, profile)
		return
	if entry.slot == "treasure":
		var case_art := AtelierArt.case_art(entry.quality)
		case_art.name = "TreasureDisplay"
		case_art.custom_minimum_size.y = 65
		_details.add_child(case_art)
		_display_item(case_art, entry, profile)
	else:
		_fitting_room(entry, profile)
	var element := EquipmentInventory.element_of(profile, selected)
	if element != "":
		_details.add_child(_element_badge(element))
		_details.add_child(_label(str(EquipmentInventory.RULES.elements[element][entry.slot + "_text"]), 8, ElementArt.color(element)))
	if entry.slot == "treasure":
		var slots := HBoxContainer.new()
		_details.add_child(slots)
		for slot: String in ["treasure_a", "treasure_b"]:
			var choose := _button(tr("UI_ARMORY_COMPARE_SLOT") % _slot_name(slot), func() -> void:
				_preview_slot = slot
				_confirm.clear()
				_details_refresh())
			_skin(choose, slot == _preview_slot)
			slots.add_child(choose)
	var can_forge := level > 0 and level < EquipmentInventory.cap(entry)
	var equipped: bool = profile.loadouts.get(hero, {}).get(_preview_slot, "") == selected
	if entry.slot == "treasure":
		var upgrading := can_forge and equipped
		_details.add_child(_label(tr("UI_ARMORY_FORGE_STEP") % [level, level + 1] if upgrading else tr("UI_ARMORY_SWAP_COMPARE") % _slot_name(_preview_slot), 9, GOLD))
		var comparison := EquipmentPreview.compare(profile, hero, selected, _preview_slot, upgrading)
		_comparison_rows(comparison)
		if can_forge and not equipped:
			_details.add_child(_label(tr("UI_ARMORY_AFTER_FORGE_SLOT"), 9, GOLD))
			_comparison_rows(EquipmentPreview.compare(profile, hero, selected, _preview_slot, true))
	_details.add_child(_label(entry.desc, 8))
	if entry.slot == "treasure":
		var effects := EquipmentInventory.effect_text(entry, maxi(1, level))
		if not effects.is_empty():
			_details.add_child(_label(effects, 8, CREAM))
			if can_forge:
				_details.add_child(_label(tr("UI_ARMORY_NEXT_LV") % EquipmentInventory.effect_text(entry, level + 1), 8, GREEN))
	_details.add_child(_label(tr("UI_ARMORY_PREVIEW_DISCLAIMER"), 7, MUTED))
	if not _confirm.is_empty():
		_confirmation_actions(tr("UI_ARMORY_CONFIRM"))
		return
	if level == 0:
		var unlocked := int(entry.chapter) <= mini(GameState.chapters_cleared + 1, GameState.CHAPTER_COUNT)
		var buy := HBoxContainer.new()
		_actions.add_child(buy)
		for currency: String in (["coins", "gems"] if entry.quality == "epic" else ["coins"]):
			var price := int(entry[currency])
			var affordable := int(profile[currency]) >= price
			var button := _button("%d %s" % [price, _currency_name(currency)], _ask.bind("buy", "", currency))
			button.name = "Buy_" + currency
			button.disabled = not unlocked or not affordable
			buy.add_child(button)
		var note := _purchase_note(entry, profile) if unlocked else tr("UI_ARMORY_CHAPTER_OPEN") % int(entry.chapter)
		_actions.add_child(_label(note + (tr("UI_ARMORY_GET_LV1") if unlocked else ""), 7, MUTED))
	else:
		if can_forge:
			var cost := EquipmentInventory.upgrade_cost(entry, level)
			var shard_part := tr("UI_ARMORY_FORGE_SHARD_ADD") % cost.shards if int(cost.shards) > 0 else ""
			var button := _button(tr("UI_ARMORY_FORGE_BTN") % [cost.coins, shard_part], _ask.bind("upgrade", "", "coins"))
			button.name = "ForgeItem"
			button.disabled = int(profile.coins) < int(cost.coins) or int(profile.shards) < int(cost.shards)
			_actions.add_child(button)
			if button.disabled:
				_actions.add_child(_label(tr("UI_ARMORY_FORGE_SHORT") % [maxi(0, int(cost.coins) - int(profile.coins)), maxi(0, int(cost.shards) - int(profile.shards))], 7, MUTED))
		else:
			_actions.add_child(_label(tr("UI_ARMORY_FORGE_DONE") % EquipmentInventory.cap(entry), 8, GOLD))
		var loadout_actions := HBoxContainer.new()
		loadout_actions.add_theme_constant_override("separation", 3)
		_actions.add_child(loadout_actions)
		var equip := _button((tr("UI_ARMORY_UNEQUIP_SLOT") if equipped else tr("UI_ARMORY_EQUIP_SLOT")) % _slot_name(_preview_slot), _execute.bind("unequip" if equipped else "equip", _preview_slot, "coins"))
		equip.name = "EquipItem"
		loadout_actions.add_child(equip)
		if element != "":
			loadout_actions.add_child(_button(tr("UI_ARMORY_ELEMENT_FREE"), _open_elements))

func _purchase_note(entry: Dictionary, profile: Dictionary) -> String:
	var coins := maxi(0, int(entry.coins) - int(profile.coins))
	if entry.quality == "common":
		return tr("UI_ARMORY_NOTE_COINS_SHORT") % coins if coins > 0 else tr("UI_ARMORY_NOTE_BUY_COINS")
	var gems := maxi(0, int(entry.gems) - int(profile.gems))
	if coins > 0 and gems > 0:
		return tr("UI_ARMORY_NOTE_BOTH_SHORT") % [coins, gems]
	if coins == 0 and gems == 0:
		return tr("UI_ARMORY_NOTE_BUY_EITHER")
	return tr("UI_ARMORY_NOTE_CAN_COINS") if coins == 0 else tr("UI_ARMORY_NOTE_BUY_GEMS")

func _element_badge(element: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_picture(ElementArt.icon(element), Vector2(14, 14)))
	row.add_child(_label(tr("UI_ARMORY_RUNE_LABEL") % EquipmentInventory.element_name(element), 8, ElementArt.color(element)))
	return row

func _resonance_summary(parent: VBoxContainer, profile: Dictionary) -> void:
	var active := EquipmentInventory.resonance(profile, hero)
	var slots: Dictionary = profile.loadouts.get(hero, {})
	var weapon := EquipmentInventory.element_name(EquipmentInventory.element_of(profile, str(slots.get("weapon", ""))))
	var armor := EquipmentInventory.element_name(EquipmentInventory.element_of(profile, str(slots.get("armor", ""))))
	parent.add_child(_label(tr("UI_ARMORY_WEAPON_ARMOR_RUNE") % [weapon, armor], 8, MUTED))
	if active == "":
		parent.add_child(_label(tr("UI_ARMORY_RESONANCE_NONE"), 8, MUTED))
	else:
		var data: Dictionary = EquipmentInventory.RULES.elements[active]
		var row := _element_badge(active)
		(row.get_child(1) as Label).text = tr("UI_ARMORY_RESONANCE_ACTIVE") % str(data.title)
		parent.add_child(row)
		parent.add_child(_label(str(data.resonance_text), 7, ElementArt.color(active)))
		var proc := RoyalSynergies.active_element_proc(profile, hero)
		if not proc.is_empty():
			parent.add_child(_label("★ %s — %s" % [tr(str(proc.title_key)), tr(str(proc.desc_key))], 7, GOLD))
	if RoyalSynergies.has_full_kit_seal(profile, hero):
		parent.add_child(_label("✦ %s" % tr("UI_ARMORY_FULL_KIT_SEAL"), 7, GREEN))

func _open_elements() -> void:
	if int(GameState.equipment.owned.get(selected, 0)) <= 0:
		return
	_element_choice = EquipmentInventory.element_of(GameState.equipment, selected)
	if _element_choice == "":
		return
	_choosing_element = true
	_confirm.clear()
	_body_scroll.scroll_vertical = 0
	_details_refresh()

func _choose_element(element: String) -> void:
	if not EquipmentInventory.ELEMENTS.has(element):
		return
	_element_choice = element
	_focus_target = "Element_" + element
	_confirm.clear()
	_details_refresh()

func _shared_element_notice(id: String) -> String:
	var users: Array[String] = []
	for class_id in EquipmentInventory.HEROES:
		if GameState.equipment.loadouts.get(class_id, {}).values().has(id):
			users.append(Characters.display_name(class_id))
	var joiner := "、" if TranslationServer.get_locale().begins_with("zh") else ", "
	return tr("UI_ARMORY_SHARED_USERS") % joiner.join(users) if not users.is_empty() else tr("UI_ARMORY_SHARED_ALL")

func _elements_refresh(entry: Dictionary, profile: Dictionary) -> void:
	_details.add_child(_label(tr("UI_ARMORY_ELEM_TITLE") % EquipmentInventory.display_name(entry.id), 12, GOLD))
	_details.add_child(_label(tr("UI_ARMORY_ELEM_DESC"), 8))
	_details.add_child(_label(_shared_element_notice(entry.id), 7, MUTED))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_details.add_child(grid)
	for id in EquipmentInventory.ELEMENTS:
		var data: Dictionary = EquipmentInventory.RULES.elements[id]
		var button := _button("", _choose_element.bind(id))
		button.name = "Element_" + id
		button.custom_minimum_size = Vector2(74, 45)
		_skin(button, id == _element_choice)
		grid.add_child(button)
		var box := VBoxContainer.new()
		box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		box.offset_left = 3
		box.offset_right = -3
		box.offset_top = 2
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_theme_constant_override("separation", 0)
		button.add_child(box)
		var badge := _element_badge(id)
		(badge.get_child(0) as TextureRect).custom_minimum_size = Vector2(19, 19)
		box.add_child(badge)
		box.add_child(_label(str(data[entry.slot + "_text"]), 7, ElementArt.color(id)))
	var data: Dictionary = EquipmentInventory.RULES.elements[_element_choice]
	_details.add_child(_label(tr("UI_ARMORY_TWO_PIECE_RES") % str(data.title), 10, ElementArt.color(_element_choice)))
	_details.add_child(_label(str(data.resonance_text), 8))
	var equipped: bool = profile.loadouts.get(hero, {}).get(entry.slot, "") == entry.id
	_details.add_child(_label(tr("UI_ARMORY_ELEM_COMPARE_EQ") if equipped else tr("UI_ARMORY_ELEM_COMPARE_HYP"), 9, GOLD))
	_comparison_rows(EquipmentPreview.compare_element(profile, hero, entry.id, _element_choice))
	_details.add_child(_label(tr("UI_ARMORY_ELEM_RULES"), 7, MUTED))
	if not _confirm.is_empty():
		_confirmation_actions(tr("UI_ARMORY_CONFIRM_ATTUNE"))
	else:
		var current := EquipmentInventory.element_of(profile, selected)
		var apply := _button(tr("UI_ARMORY_ALREADY_ATTUNED") % EquipmentInventory.element_name(current) if current == _element_choice else tr("UI_ARMORY_ATTUNE_FREE") % EquipmentInventory.element_name(_element_choice), _ask.bind("attune", _element_choice, "coins"))
		apply.disabled = current == _element_choice
		_actions.add_child(apply)

func _confirmation_actions(caption: String) -> void:
	_actions.add_child(_label(str(_confirm.message), 8, GOLD))
	var row := HBoxContainer.new()
	_actions.add_child(row)
	var accept := _button(caption, _confirm_transaction)
	accept.name = "ConfirmTransaction"
	row.add_child(accept)
	var cancel := _button(tr("UI_ARMORY_CANCEL"), _cancel_confirmation)
	cancel.name = "CancelTransaction"
	row.add_child(cancel)
	for node: Node in _details.find_children("*", "Button", true, false):
		(node as Button).disabled = true

func _cancel_confirmation() -> void:
	var action := str(_confirm.get("action", ""))
	_focus_target = "Buy_" + str(_confirm.get("currency", "coins")) if action == "buy" else "ForgeItem" if action == "upgrade" else "Element_" + _element_choice
	_confirm.clear()
	_details_refresh()

func _stat_text(key: String, value: float) -> String:
	match key:
		"attack_damage", "max_vigor": return "%d" % roundi(value)
		"attack_interval": return tr("UI_ARMORY_SECONDS_FMT") % value
		"damage_taken_mult", "exp_mult": return "%.1f%%" % (value * 100)
		_: return "%.1f" % value

func _comparison_rows(comparison: Dictionary, parent: VBoxContainer = null) -> void:
	if parent == null:
		parent = _details
	if comparison.is_empty():
		return
	var before: StatBlock = comparison.before
	var after: StatBlock = comparison.after
	var changed := 0
	for key in EquipmentPreview.STAT_KEYS:
		var old := float(before.get(key))
		var value := float(after.get(key))
		if is_equal_approx(old, value):
			continue
		changed += 1
		var better := value < old if key in ["attack_interval", "damage_taken_mult"] else value > old
		parent.add_child(_label("%s  %s → %s" % [_stat_name(key), _stat_text(key, old), _stat_text(key, value)], 8, GREEN if better else RED))
	if changed == 0:
		parent.add_child(_label(tr("UI_ARMORY_SAME_STATS"), 8, MUTED))
	var old_effects: Dictionary = comparison.before_bonuses.effects
	var new_effects: Dictionary = comparison.after_bonuses.effects
	var effect_keys: Array = old_effects.keys()
	for key: String in new_effects:
		if not effect_keys.has(key):
			effect_keys.append(key)
	for key: String in effect_keys:
		var old := float(old_effects.get(key, 0.0))
		var value := float(new_effects.get(key, 0.0))
		if is_equal_approx(old, value):
			continue
		var before_text := EquipmentInventory.effect_text({"effects": {key: old}}, 1)
		var after_text := EquipmentInventory.effect_text({"effects": {key: value}}, 1)
		parent.add_child(_label(before_text + " → " + after_text, 8, GREEN if value > old else RED))
	var previous: Dictionary = comparison.before_bonuses.sets
	var next: Dictionary = comparison.after_bonuses.sets
	var old_element: String = comparison.before_bonuses.resonance
	var next_element: String = comparison.after_bonuses.resonance
	if old_element != next_element:
		if old_element != "":
			parent.add_child(_label(tr("UI_ARMORY_RES_LOST") % str(EquipmentInventory.RULES.elements[old_element].title), 8, RED))
		if next_element != "":
			parent.add_child(_label(tr("UI_ARMORY_RES_GAIN") % str(EquipmentInventory.RULES.elements[next_element].title), 8, GREEN))
	elif next_element != "":
		parent.add_child(_label(tr("UI_ARMORY_RES_KEEP") % str(EquipmentInventory.RULES.elements[next_element].title), 7, ElementArt.color(next_element)))
	for group: String in SET_NAMES:
		var old_active := int(previous.get(group, 0)) >= 2
		var active := int(next.get(group, 0)) >= 2
		if old_active != active:
			parent.add_child(_label(tr("UI_ARMORY_SET_CHANGE") % [tr("UI_ARMORY_ACTIVATE_PREFIX") if active else tr("UI_ARMORY_LOSE_PREFIX"), _set_name(group), _set_effect(group)], 8, GREEN if active else RED))
		elif int(next.get(group, 0)) > 0:
			parent.add_child(_label(tr("UI_ARMORY_SET_PROGRESS") % [_set_name(group), mini(2, int(next[group])), _set_effect(group) if active else tr("UI_ARMORY_SET_NEED_ONE")], 7, GOLD if active else MUTED))

func _ask(action: String, slot: String, currency: String) -> void:
	var entry := EquipmentInventory.item(selected)
	var level := int(GameState.equipment.owned.get(selected, 0))
	var cost := EquipmentInventory.upgrade_cost(entry, level)
	var text := tr("UI_ARMORY_ASK_BUY") % [EquipmentInventory.display_name(entry.id), int(entry.get(currency, 0)), _currency_name(currency)]
	if action == "upgrade":
		var shard_part := tr("UI_ARMORY_FORGE_SHARD_ADD") % cost.shards if int(cost.shards) > 0 else ""
		text = tr("UI_ARMORY_ASK_FORGE") % [level + 1, cost.coins, shard_part]
	elif action == "attune":
		text = tr("UI_ARMORY_ASK_ATTUNE") % [EquipmentInventory.display_name(entry.id), EquipmentInventory.element_name(slot)]
	if action in ["buy", "upgrade"]:
		var balance := int(GameState.equipment[currency])
		var price := int(entry[currency]) if action == "buy" else int(cost.coins)
		text += tr("UI_ARMORY_ASK_BALANCE") % [_currency_name(currency), balance, maxi(0, balance - price)]
		if action == "upgrade" and int(cost.shards) > 0:
			text += tr("UI_ARMORY_ASK_SHARD_BAL") % [int(GameState.equipment.shards), maxi(0, int(GameState.equipment.shards) - int(cost.shards))]
	_confirm = {"action": action, "id": selected, "hero": hero, "slot": slot, "currency": currency, "message": text}
	_focus_target = "CancelTransaction"
	_details_refresh()

func _confirm_transaction() -> void:
	if _confirm.is_empty():
		return
	var pending := _confirm.duplicate()
	_confirm.clear()
	_execute(pending.action, pending.slot, pending.currency, pending.id, pending.hero)

func _execute(action: String, slot: String, currency: String, id: String = "", class_id: String = "") -> void:
	if not commit.is_valid():
		_message.text = tr("UI_ARMORY_SAVE_FAIL")
		return
	var before := GameState.equipment.duplicate(true)
	var result: Dictionary = commit.call(action, selected if id == "" else id, hero if class_id == "" else class_id, slot, currency)
	_message.text = str(result.message) + (tr("UI_ARMORY_NEXT_STAGE_TAG") if result.ok else "")
	_receipt = ""
	if result.ok:
		var parts: PackedStringArray = []
		for key: String in ["coins", "gems", "shards"]:
			if int(before[key]) != int(GameState.equipment[key]):
				parts.append("%s %d → %d" % [_currency_name(key), before[key], GameState.equipment[key]])
		_receipt = " · ".join(parts)
		if not _receipt.is_empty():
			_message.text += "\n" + _receipt
	_message.add_theme_color_override("font_color", GREEN if result.ok else RED)
	if result.ok:
		Sfx.play(&"level_up" if action == "upgrade" else &"pickup")
	_focus_target = "ForgeItem" if action == "upgrade" else "Element_" + _element_choice if action == "attune" else "EquipItem"
	refresh()

func _help() -> void:
	if not _showing_details:
		_remember_shelf()
	_set_banner()
	_choosing_element = false
	_showing_details = true
	_confirm.clear()
	_list.hide()
	_details.show()
	_actions.hide()
	_classes.hide()
	_tabs.hide()
	_filters.hide()
	_body_scroll.scroll_vertical = 0
	_clear(_details)
	_details.add_child(_label(tr("UI_ARMORY_HELP_TITLE"), 14, GOLD))
	_details.add_child(_label(tr("UI_ARMORY_HELP_1"), 9))
	_details.add_child(_label(tr("UI_ARMORY_HELP_2"), 8))
	_details.add_child(_label(tr("UI_ARMORY_HELP_3"), 9))
	_details.add_child(_label(tr("UI_ARMORY_HELP_4"), 9))
	var gem_hint := tr("UI_ARMORY_HELP_OFFLINE") % EquipmentInventory.RULES.first_clear_gems if EntitlementResolver.offline_ios() else tr("UI_ARMORY_HELP_5")
	_details.add_child(_label(gem_hint, 9))
	_details.add_child(_label(tr("UI_ARMORY_HELP_6"), 9))
	_sync_navigation.call_deferred()

func show_item(id: String) -> void:
	var entry := EquipmentInventory.item(id)
	if entry.is_empty():
		return
	if not _showing_details:
		_remember_shelf()
		_return_item = id
	selected = id
	_choosing_element = false
	_fitting_mode = "try"
	_preview_slot = entry.slot if entry.slot != "treasure" else "treasure_a"
	for slot: String in EquipmentInventory.SLOTS:
		if GameState.equipment.loadouts.get(hero, {}).get(slot, "") == id:
			_preview_slot = slot
	var owned := int(GameState.equipment.owned.get(id, 0))
	if entry.slot != "treasure" and GameState.equipment.loadouts.get(hero, {}).get(_preview_slot, "") == id and owned < EquipmentInventory.cap(entry):
		_fitting_mode = "max" if owned + 1 == EquipmentInventory.cap(entry) else "next"
	_confirm.clear()
	_showing_details = true
	_list.hide()
	_details.show()
	_body_scroll.scroll_vertical = 0
	_details_refresh()
	_layout.call_deferred()

func back() -> bool:
	if not _confirm.is_empty():
		_cancel_confirmation()
		return true
	if not _showing_details:
		return false
	if _choosing_element:
		_choosing_element = false
		_confirm.clear()
		_body_scroll.scroll_vertical = 0
		_details_refresh()
		return true
	_showing_details = false
	_confirm.clear()
	_body_scroll.scroll_vertical = 0
	refresh()
	_restore_shelf.call_deferred()
	return true

func _remember_shelf() -> void:
	_return_scroll = _body_scroll.scroll_vertical
	_return_item = selected

func _restore_shelf() -> void:
	_body_scroll.follow_focus = false
	var card := _list.find_child("Item_" + _return_item, true, false) as Button
	if card != null:
		card.grab_focus()
	_body_scroll.scroll_vertical = _return_scroll
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(_body_scroll):
		_body_scroll.scroll_vertical = _return_scroll
		_body_scroll.follow_focus = true
