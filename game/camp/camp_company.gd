class_name CampCompany
extends ColorRect
## A visitor book at the foot of the camp. Camp owns the characters and their reactions.

signal visit_requested(id: StringName)
signal closed

const ATLAS: Texture2D = preload("res://assets/illustrated/camp/fireside_portraits.webp")
const DISPLAY_FACE: Font = preload("res://assets/fonts/StoryDisplay.tres")
const PORTRAITS: Array[StringName] = [&"merlin", &"bulldog", &"lancelot", &"tristan", &"gawain", &"lady_lake", &"morgana"]
const INK := Color("142a2c")
const PAPER := Color("fff2d7")
const GOLD := Color("edc783")

var members: Array[StringName] = []
var selected: StringName = &""
var _slot: VBoxContainer
var _body: VBoxContainer
var _heading: Label
var _back: Button
var _page: VBoxContainer
var _words: Label
var _last_visited: StringName = &""
var _last_responses: Dictionary[StringName, String] = {}

func _ready() -> void:
	name = "CampCompany"
	color = Color(0.025, 0.055, 0.065, 0.17)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_slot = VBoxContainer.new()
	_slot.alignment = BoxContainer.ALIGNMENT_END
	_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_slot)
	var panel := PanelContainer.new()
	panel.name = "Folio"
	var skin := _box(INK, Color("b18a51"))
	skin.set_content_margin_all(5)
	skin.shadow_color = Color(0.04, 0.06, 0.07, 0.7)
	skin.shadow_size = 2
	panel.add_theme_stylebox_override(&"panel", skin)
	_slot.add_child(panel)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override(&"separation", 4)
	panel.add_child(_body)
	var top := HBoxContainer.new()
	top.add_theme_constant_override(&"separation", 4)
	_body.add_child(top)
	var ember := _picture(7, 16)
	ember.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(ember)
	_heading = UiKit.label("", &"", HORIZONTAL_ALIGNMENT_LEFT)
	_heading.name = "Heading"
	_heading.add_theme_font_override(&"font", DISPLAY_FACE)
	_heading.add_theme_font_size_override(&"font_size", 13)
	_heading.add_theme_color_override(&"font_color", GOLD)
	_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_heading)
	_back = _button(tr("UI_BACK"), Vector2(33, 24))
	_back.name = "Back"
	_back.pressed.connect(back)
	top.add_child(_back)
	var rule := ColorRect.new()
	rule.color = Color("866e48")
	rule.custom_minimum_size.y = 1
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body.add_child(rule)
	_page = VBoxContainer.new()
	_page.add_theme_constant_override(&"separation", 4)
	_body.add_child(_page)
	resized.connect(_layout)
	EventBus.back_requested.connect(back)
	_layout()

func present(ids: Array[StringName]) -> void:
	members.assign(ids)
	if members.size() == 1:
		_detail(members[0], false)
	else:
		_picker()

func _layout() -> void:
	var safe := SafeArea.get_safe_rect().grow(-4)
	var width := minf(196, safe.size.x)
	_slot.position = Vector2(roundf(safe.get_center().x - width * 0.5), safe.position.y)
	_slot.size = Vector2(width, safe.size.y)

func _picker() -> void:
	selected = &""
	_clear_page()
	_heading.text = tr("UI_CAMP_COMPANY_TITLE")
	var row: HBoxContainer
	var first: Button
	for i in members.size():
		if i % 4 == 0:
			row = HBoxContainer.new()
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override(&"separation", 4)
			_page.add_child(row)
		var id := members[i]
		var small := members.size() >= 4
		var tile := _button(_speaker(id), Vector2(37, 47) if small else Vector2(45, 54))
		tile.name = String(id)
		tile.icon = _portrait(_cell(id))
		tile.expand_icon = true
		tile.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tile.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		tile.add_theme_font_size_override(&"font_size", 8 if small else 10)
		tile.add_theme_constant_override(&"h_separation", 0)
		tile.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		tile.pressed.connect(_detail.bind(id, true))
		row.add_child(tile)
		if first == null or id == _last_visited:
			first = tile
	if first != null:
		first.grab_focus()
	else:
		_back.grab_focus()

func _detail(id: StringName, greet: bool) -> void:
	_clear_page()
	selected = id
	_last_visited = id
	_heading.text = _speaker(id)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 6)
	_page.add_child(row)
	row.add_child(_picture(_cell(id), 57))
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_theme_constant_override(&"separation", 3)
	row.add_child(right)
	var known := PORTRAITS.has(id)
	var about := tr("UI_CAMP_ABOUT_" + String(id).to_upper()) if known else tr("UI_CAMP_COMPANY_TITLE")
	_words = UiKit.label(_last_responses.get(id, about), &"", HORIZONTAL_ALIGNMENT_LEFT)
	_words.name = "Words"
	_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_words.custom_minimum_size.y = 37
	_words.add_theme_font_size_override(&"font_size", 10)
	_words.add_theme_constant_override(&"line_spacing", 0)
	_words.add_theme_color_override(&"font_color", PAPER)
	right.add_child(_words)
	var verb := tr("UI_CAMP_VISIT_" + String(id).to_upper()) if known else tr("UI_CAMP_VISIT_BULLDOG")
	var action := _button(verb, Vector2(32, 24), true)
	action.name = "Visit"
	action.pressed.connect(visit_requested.emit.bind(id))
	right.add_child(action)
	action.grab_focus()
	if greet:
		visit_requested.emit(id)

func show_response(id: StringName, response: String) -> void:
	if id == selected and _words != null and not response.is_empty():
		_last_responses[id] = response
		_words.text = response

func back() -> void:
	if not is_visible_in_tree() or is_queued_for_deletion():
		return
	if selected != &"" and members.size() > 1:
		_picker()
	else:
		closed.emit()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") and is_visible_in_tree():
		get_viewport().set_input_as_handled()
		back()

func _clear_page() -> void:
	_words = null
	for child in _page.get_children():
		_page.remove_child(child)
		child.queue_free()

static func _speaker(id: StringName) -> String:
	var key := "SPEAKER_MORGANA_TRUE" if id == &"morgana" else "SPEAKER_" + String(id).to_upper()
	var name_text := TranslationServer.translate(key)
	return String(id).capitalize() if name_text == key else String(name_text)

static func _cell(id: StringName) -> int:
	var index := PORTRAITS.find(id)
	return 7 if index < 0 else index

static func _portrait(index: int) -> AtlasTexture:
	var tex := AtlasTexture.new()
	tex.atlas = ATLAS
	tex.region = Rect2((index % 4) * 192, (index / 4) * 192, 192, 192)
	tex.filter_clip = true
	return tex

static func _picture(index: int, side: int) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = _portrait(index)
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(side, side)
	return picture

static func _box(fill: Color, edge: Color) -> StyleBoxFlat:
	var skin := StyleBoxFlat.new()
	skin.bg_color = fill
	skin.border_color = edge
	skin.set_border_width_all(1)
	skin.set_corner_radius_all(2)
	skin.set_content_margin_all(2)
	return skin

static func focus_outline() -> StyleBoxFlat:
	var ring := _box(Color.TRANSPARENT, Color("ffe7a2"))
	ring.draw_center = false
	ring.set_border_width_all(1)
	ring.set_expand_margin_all(1)
	return ring

static func _button(caption: String, minimum: Vector2, primary: bool = false) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = minimum
	button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var fill := Color("e4bf7e") if primary else Color("20383a")
	var edge := Color("996f39") if primary else Color("6a7764")
	var ink := INK if primary else PAPER
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
		var tone := fill if state == &"normal" else fill.lightened(0.12)
		button.add_theme_stylebox_override(state, _box(tone, edge))
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		button.add_theme_color_override(state, ink)
	button.add_theme_stylebox_override(&"focus", focus_outline())
	button.add_theme_font_size_override(&"font_size", 10)
	button.pressed.connect(UiKit.tap_sound)
	return button
