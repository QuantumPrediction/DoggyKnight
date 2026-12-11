extends PanelContainer
## Gross earnings and the current snack balance can differ after a revive or roadside purchase.
const FieldArt := preload("res://ui/illustrated/campaign_field_art.gd")
const AtelierArt := preload("res://ui/equipment/atelier_art.gd")
const CREAM := Color("fff0c9")
const FOIL := Color("edce8c")
const PALE := Color("d1e3cc")

var _lines: VBoxContainer


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cover := StyleBoxFlat.new()
	cover.bg_color = Color("294440")
	cover.border_color = Color("98784b")
	cover.set_border_width_all(1)
	cover.set_corner_radius_all(3)
	cover.set_content_margin(SIDE_TOP, 5)
	cover.set_content_margin(SIDE_BOTTOM, 4)
	cover.set_content_margin(SIDE_LEFT, 4)
	cover.set_content_margin(SIDE_RIGHT, 4)
	add_theme_stylebox_override(&"panel", cover)
	_lines = VBoxContainer.new()
	_lines.add_theme_constant_override(&"separation", 2)
	add_child(_lines)
	hide()


func present(result: Dictionary) -> void:
	for child in _lines.get_children():
		_lines.remove_child(child)
		child.queue_free()
	var equipment: Dictionary = result.get("equipment_reward", {})
	visible = result.has("snacks_earned") or not equipment.is_empty()
	if not visible:
		return
	var header := HBoxContainer.new()
	header.add_theme_constant_override(&"separation", 4)
	_lines.add_child(header)
	header.add_child(_picture(FieldArt.icon(&"victory"), 21))
	var heading := _text(tr("UI_LEDGER_REWARDS"), "Heading", 12, FOIL)
	heading.add_theme_font_override(&"font", preload("res://assets/fonts/StoryDisplay.tres"))
	header.add_child(heading)
	if result.has("snacks"):
		var wallet := _text(tr("UI_LEDGER_BALANCE") % int(result.snacks), "SnackBalance", 9, PALE)
		wallet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wallet.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		header.add_child(wallet)
	if result.has("snacks_earned"):
		var snacks := HBoxContainer.new()
		snacks.add_theme_constant_override(&"separation", 4)
		_lines.add_child(snacks)
		snacks.add_child(_picture(FieldArt.icon(&"provisions"), 18))
		var totals := VBoxContainer.new()
		totals.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		totals.add_theme_constant_override(&"separation", -1)
		snacks.add_child(totals)
		var earned := int(result.snacks_earned)
		totals.add_child(_text(tr("UI_LEDGER_SNACKS") % earned, "EarnedSnacks", 12, CREAM))
		if result.has("snack_bonus"):
			var bonus := int(result.snack_bonus)
			totals.add_child(_text(tr("UI_LEDGER_BREAKDOWN") % [earned - bonus, bonus], "SnackBreakdown", 9, PALE))
	var outcome := String(result.get("field_outcome", ""))
	if not outcome.is_empty():
		var line := "%s · %s" % [tr(outcome), tr("UI_FIELD_GAIN") % int(result.get("field_loyalty", 0))]
		_lines.add_child(_text(line, "FieldOutcome", 9, PALE))
	if not equipment.is_empty():
		_add_currency(equipment)
		_add_relic(equipment)


func _add_currency(reward: Dictionary) -> void:
	var currencies := HFlowContainer.new()
	currencies.name = "Currencies"
	currencies.add_theme_constant_override(&"h_separation", 2)
	currencies.add_theme_constant_override(&"v_separation", 1)
	_lines.add_child(currencies)
	for key: String in ["coins", "shards", "gems"]:
		var amount := int(reward.get(key, 0))
		if amount <= 0 and (key != "coins" or not reward.has(key)):
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 0)
		row.add_child(_picture(AtelierArt.emblem(key), 10))
		var value := "%s +%d" % [tr("UI_LEDGER_" + key.to_upper()), amount]
		if key == "coins" and amount == 0:
			value = tr("UI_LEDGER_FULL")
		row.add_child(_text(value, key.capitalize(), 9, CREAM))
		currencies.add_child(row)
	currencies.visible = currencies.get_child_count() > 0


func _add_relic(reward: Dictionary) -> void:
	var entry := EquipmentInventory.item(str(reward.get("item", "")))
	if entry.is_empty():
		return
	var row := HBoxContainer.new()
	row.name = "Relic"
	row.add_theme_constant_override(&"separation", 4)
	_lines.add_child(row)
	row.add_child(_picture(EquipmentScreen.icon(entry), 23))
	var detail := VBoxContainer.new()
	detail.add_theme_constant_override(&"separation", -1)
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(detail)
	detail.add_child(_text(EquipmentInventory.display_name(str(entry.id)), "RelicName", 11, FOIL))
	var status := tr("UI_LEDGER_NEW_RELIC")
	if reward.get("duplicate", false):
		status = tr("UI_LEDGER_DUPLICATE") if int(reward.get("shards", 0)) > 0 else tr("UI_LEDGER_DUPLICATE_FULL")
	detail.add_child(_text(status, "RelicStatus", 9, PALE))


static func _picture(texture: Texture2D, side: int) -> TextureRect:
	var art := UiKit.texture_rect(null)
	art.texture = texture
	art.custom_minimum_size = Vector2(side, side)
	art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	art.set_meta(&"illustrated", true)
	return art


static func _text(value: String, node_name: String, font_size: int, color: Color) -> Label:
	var label := UiKit.label(value, &"", HORIZONTAL_ALIGNMENT_LEFT)
	label.name = node_name
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	return label
