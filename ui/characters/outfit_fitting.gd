class_name OutfitFitting
extends Control
## Selecting an outfit changes only this panel. Only a fresh confirmation may spend.
signal dismissed
signal confirmed(buy: bool)
var _hero: StringName
var _sid: String
var _owned: bool
var _worn: String
var _panel := PanelContainer.new()
var _read := ScrollContainer.new()
var _cancel: Button
var _confirm: Button
var _message: Label
var _balance := 0
var _busy := false

func _init(hero: StringName, sid: String, path: String) -> void:
	name = "OutfitFitting"
	_hero = Characters.valid_id(hero)
	_sid = sid
	_owned = WardrobeLedger.owns(sid, path)
	_worn = WardrobeLedger.worn(hero, path)
	_balance = int(GameState.equipment.gems)


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(UiKit.dim(Color("0b182ac7")))
	add_child(_panel)
	_panel.add_theme_stylebox_override("panel", _paper(Color("102d34"), Color("e2b767"), 6))
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 4)
	_panel.add_child(page)
	var item := WardrobeService.skin_data(_sid)
	_label(page, tr(item.name_key), 12, Color("ffe4a0"))
	_read.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_read.size_flags_vertical = SIZE_EXPAND_FILL
	page.add_child(_read)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 3)
	_read.add_child(body)
	var art := TextureRect.new()
	art.name = "OutfitArt"
	art.texture = WardrobeService.custom_art_texture(_sid)
	if art.texture == null:
		art.texture = HeroClassSelect._codex_banner(StringName(Characters.equipment_key(_hero)))
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	art.mouse_filter = MOUSE_FILTER_IGNORE
	art.custom_minimum_size.y = 72
	body.add_child(art)
	var row := HBoxContainer.new()
	row.name = "Compare"
	row.add_theme_constant_override("separation", 4)
	body.add_child(row)
	_pose(row, _worn, tr("UI_SKIN_EQUIPPED"), false)
	_pose(row, _sid, tr("UI_FIT_PREVIEW"), true)
	_label(body, tr("UI_FIT_NO_STATS"), 8, Color("bde2d6"))
	if not item.pass_hint_key.is_empty():
		_label(body, tr(item.pass_hint_key) % int(item.gems), 8, Color("ffde90"))
		_label(body, tr("UI_FIT_DUPLICATE"), 8)
	_message = _label(page, "", 9, Color("ffdf99"))
	_message.name = "OutfitBalance"
	var actions := HBoxContainer.new()
	page.add_child(actions)
	_cancel = UiKit.button(tr("UI_BACK"), &"ButtonAlt", Vector2(0, 26))
	_cancel.name = "CancelOutfit"
	_confirm = UiKit.button(tr("UI_SKIN_EQUIP" if _owned else "UI_FIT_BUY"), &"", Vector2(0, 26))
	_confirm.name = "ConfirmOutfit"
	for btn in [_cancel, _confirm]:
		btn.size_flags_horizontal = SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 8)
		actions.add_child(btn)
	_cancel.pressed.connect(close)
	_confirm.pressed.connect(_submit)
	_terms()
	_cancel.grab_focus()
	get_viewport().size_changed.connect(_layout)
	get_tree().process_frame.connect(_layout, CONNECT_ONE_SHOT)
	_layout()


func _paper(bg: Color, edge: Color, padding: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(padding)
	return style


func _label(parent: Control, copy: String, points: int, color := Color("eef3df")) -> Label:
	var label := UiKit.wrapped_label(copy, 0, &"LabelLight")
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label


func _pose(row: Control, sid: String, title: String, highlighted: bool) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _paper(Color("24494b"), Color("eac579") if highlighted else Color("528385"), 2))
	row.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	card.add_child(col)
	var actor := OutfitPose.new(_hero, sid)
	actor.custom_minimum_size.y = 53
	col.add_child(actor)
	_label(col, title, 8, Color("ffde90") if highlighted else Color("eef3df"))


func _terms() -> void:
	var cost := int(WardrobeService.skin_data(_sid).gems)
	if _owned:
		_message.text = tr("UI_SKIN_EQUIPPED" if _worn == _sid else "UI_FIT_OWNED")
	else:
		_message.text = tr("UI_VALUE_BALANCE" if _balance >= cost else "UI_VALUE_SHORT") % [cost, absi(_balance - cost)]
	_confirm.disabled = (_owned and _worn == _sid) or (not _owned and _balance < cost)
	var buttons: Array[Button] = [_cancel]
	if not _confirm.disabled:
		buttons.append(_confirm)
	UiKit.focus_ring(buttons)


func _submit() -> void:
	if _busy or _confirm.disabled or not is_visible_in_tree() or is_queued_for_deletion():
		return
	if not _owned and _balance != int(GameState.equipment.gems):
		_balance = int(GameState.equipment.gems)
		_terms()
		_cancel.grab_focus()
		return
	_busy = true
	confirmed.emit(not _owned)


func show_error(reason: String) -> void:
	_busy = false
	_message.text = tr("UI_VALUE_SAVE") if reason == "save_failed" else ShopPanel.message({"reason": reason})
	_cancel.grab_focus()


func close() -> void:
	if is_visible_in_tree() and not _busy:
		dismissed.emit()


func _layout() -> void:
	var safe := UiKit.safe_rect().grow(-5)
	_panel.size = Vector2(minf(safe.size.x, 190), minf(safe.size.y, 330))
	_panel.position = (safe.get_center() - _panel.size * 0.5).floor()
