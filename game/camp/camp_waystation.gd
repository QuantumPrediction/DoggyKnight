extends RefCounted
## A second line belongs to its station button and never takes focus or pointer input.

const DISPLAY := preload("res://assets/fonts/StoryDisplay.tres")
const BODY := preload("res://assets/fonts/StorySans.otf")
const CREAM := Color("fff1cc")
const BRASS := Color("e3bf7e")
const INK := Color("263632")
const NIGHT := Color("1c3333")

static func skin(fill: Color, edge: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(3)
	box.corner_detail = 3
	return box


static func caption(node_name: StringName, size_pt: int, color: Color, alignment: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.name = node_name
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override(&"font", BODY)
	label.add_theme_font_size_override(&"font_size", size_pt)
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_constant_override(&"outline_size", 0)
	label.add_theme_constant_override(&"shadow_outline_size", 0)
	label.add_theme_color_override(&"font_shadow_color", Color.TRANSPARENT)
	return label


static func station(button: Button, wide: bool, paper: bool) -> Label:
	var fill := Color("e8d4a4") if paper else NIGHT
	var foreground := INK if paper else CREAM
	var secondary := Color("53402b") if paper else BRASS
	var edge := Color("a17d48") if paper else Color("96784d")
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled"]:
		var face := fill
		if state in [&"pressed", &"hover_pressed"]:
			face = fill.darkened(0.12)
		elif state == &"hover":
			face = fill.lightened(0.08)
		var box := skin(face, edge)
		box.content_margin_left = 7 if wide else 2
		box.content_margin_right = 7 if wide else 2
		box.content_margin_top = 1
		box.content_margin_bottom = 1 if wide else 11
		button.add_theme_stylebox_override(state, box)
	for key: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color", &"font_disabled_color"]:
		button.add_theme_color_override(key, foreground)
	button.add_theme_font_override(&"font", DISPLAY)
	var title_size := 11
	if not wide and button.text.length() > 4:
		title_size = 8
	elif wide and button.text.length() > 10:
		title_size = 9
	elif wide and button.text.length() > 7:
		title_size = 10
	button.add_theme_font_size_override(&"font_size", title_size)
	if not wide:
		button.clip_text = true
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.add_theme_constant_override(&"outline_size", 0)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT if wide else HORIZONTAL_ALIGNMENT_CENTER
	var detail_size := 10 if (wide and title_size >= 11) else (8 if wide and title_size <= 9 else (9 if wide else (7 if title_size < 11 else 9)))
	var detail := caption(&"Detail", detail_size, secondary, HORIZONTAL_ALIGNMENT_RIGHT if wide else HORIZONTAL_ALIGNMENT_CENTER)
	detail.clip_text = true
	detail.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.add_child(detail)
	detail.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if wide:
		detail.offset_left = 70 if title_size <= 9 else 5
		detail.offset_right = -7
	else:
		detail.anchor_top = 0.5
		detail.offset_left = 2
		detail.offset_right = -2
		detail.offset_top = -1
		detail.offset_bottom = -1
	return detail


static func training_hint(state: Object, entries: Array[Dictionary]) -> String:
	if entries.is_empty():
		return ""
	var affordable := 0
	var cheapest := -1
	var snacks := TrainingShop.snacks_of(state)
	for entry: Dictionary in entries:
		var cost := TrainingShop.cost_for(entry, TrainingShop.level_of(state, entry.id))
		if cost < 0:
			continue
		if cost <= snacks:
			affordable += 1
		if cheapest < 0 or cost < cheapest:
			cheapest = cost
	if cheapest < 0:
		return TranslationServer.translate(&"CAMP_TRAIN_FULL")
	if affordable > 0:
		return TranslationServer.translate(&"CAMP_TRAIN_AVAILABLE") % affordable
	return TranslationServer.translate(&"CAMP_TRAIN_SHORT") % (cheapest - snacks)
