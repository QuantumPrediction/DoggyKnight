class_name ChapterJournal
extends CanvasLayer
## Read-only travel journal. Its chapter and page are independent of adventure progress.

signal closed

const SEALS: Texture2D = preload("res://assets/illustrated/journal/chapter_seals.webp")
const DISPLAY: Font = preload("res://assets/fonts/StoryDisplay.tres")
const INK := Color("132d30")
const DEEP := Color("0d2024")
const GOLD := Color("f3cf87")
const PAPER := Color("fff1d6")
const BRASS := Color("90764e")
const PAD_ACTIONS := {
	JOY_BUTTON_A: &"ui_accept",
	JOY_BUTTON_DPAD_LEFT: &"ui_left", JOY_BUTTON_DPAD_RIGHT: &"ui_right",
	JOY_BUTTON_DPAD_UP: &"ui_up", JOY_BUTTON_DPAD_DOWN: &"ui_down",
}

var chapter: int = 1
var level: int = 0
var _data: ChapterData
var _root: Control
var _caption: Label
var _place: Label
var _locations: TextureRect
var _seal: TextureRect
var _enemy_names: Label
var _encounter: Label
var _figures: GridContainer
var _level_buttons: Array[Button] = []
var _previous: Button
var _next: Button
var _back: Button
var _closing := false

func _ready() -> void:
	layer = 110
	process_mode = Node.PROCESS_MODE_ALWAYS
	var shade := ColorRect.new()
	shade.color = DEEP
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	_root = Control.new()
	_root.name = "Page"
	_root.size = SafeArea.GAME_SIZE
	_root.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_root)
	_root.draw.connect(_draw_binding)

	_previous = _button("‹", Rect2(8, 7, 25, 26))
	_previous.name = "PreviousChapter"
	_previous.accessibility_name = tr("UI_JOURNAL_PREVIOUS")
	_previous.pressed.connect(func() -> void: select_chapter(wrapi(chapter - 1, 1, GameState.CHAPTER_COUNT + 1)))
	_next = _button("›", Rect2(147, 7, 25, 26))
	_next.name = "NextChapter"
	_next.accessibility_name = tr("UI_JOURNAL_NEXT")
	_next.pressed.connect(func() -> void: select_chapter(wrapi(chapter + 1, 1, GameState.CHAPTER_COUNT + 1)))
	_caption = _label(Rect2(34, 7, 112, 26), 13, GOLD, true)
	_caption.name = "ChapterHeading"

	_locations = _image(Rect2(10, 44, 83, 206))
	_locations.name = "Landscape"
	_seal = _image(Rect2(112, 47, 48, 48))
	_seal.name = "ChapterSeal"
	_place = _label(Rect2(101, 101, 71, 36), 11, PAPER, true)
	_place.name = "LocationName"
	_place.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_encounter = _label(Rect2(100, 141, 72, 17), 9, GOLD)
	_encounter.text = tr("UI_JOURNAL_FIRST_WAVE")
	_figures = GridContainer.new()
	_figures.name = "FirstWavePortraits"
	_figures.columns = 2
	_figures.add_theme_constant_override(&"h_separation", 2)
	_figures.add_theme_constant_override(&"v_separation", 1)
	_figures.position = Vector2(101, 163)
	_figures.size = Vector2(70, 31)
	_figures.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_figures)
	_enemy_names = _label(Rect2(101, 196, 70, 54), 9, PAPER)
	_enemy_names.name = "FirstWaveNames"
	_enemy_names.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_enemy_names.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	for i in 6:
		var tab := _button(str(i + 1), Rect2(8 + 28 * i, 256, 24, 31))
		tab.name = "Room%d" % (i + 1)
		tab.toggle_mode = true
		tab.expand_icon = true
		tab.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tab.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		tab.add_theme_font_size_override(&"font_size", 9)
		tab.add_theme_constant_override(&"h_separation", 0)
		tab.pressed.connect(select_level.bind(i))
		_level_buttons.append(tab)
	_back = _button(tr("UI_BACK"), Rect2(50, 292, 80, 24))
	_back.name = "Back"
	_back.pressed.connect(close)
	_bind_focus()
	get_viewport().size_changed.connect(_layout)
	EventBus.back_requested.connect(close)
	_layout()
	select_chapter(chapter)
	_level_buttons[level].grab_focus(true)

func _draw_binding() -> void:
	_root.draw_rect(Rect2(2, 1, 176, 318), INK)
	_root.draw_rect(Rect2(2, 1, 176, 318), BRASS, false, 0.75)
	_root.draw_line(Vector2(7, 38), Vector2(173, 38), BRASS)
	_root.draw_rect(Rect2(8, 42, 87, 210), BRASS)
	_root.draw_rect(Rect2(9, 43, 85, 208), DEEP)
	_root.draw_line(Vector2(108, 139), Vector2(164, 139), BRASS)

func _image(rect: Rect2) -> TextureRect:
	var art := TextureRect.new()
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.position = rect.position
	art.size = rect.size
	_root.add_child(art)
	return art

func _label(rect: Rect2, points: int, ink: Color, display: bool = false) -> Label:
	var label := UiKit.label("")
	label.position = rect.position
	label.size = rect.size
	label.add_theme_font_size_override(&"font_size", points)
	label.add_theme_color_override(&"font_color", ink)
	label.add_theme_constant_override(&"line_spacing", 0)
	if display:
		label.add_theme_font_override(&"font", DISPLAY)
	_root.add_child(label)
	return label

static func _skin(fill: Color, edge: Color) -> StyleBoxFlat:
	var skin := StyleBoxFlat.new()
	skin.bg_color = fill
	skin.border_color = edge
	skin.set_border_width_all(1)
	skin.set_corner_radius_all(2)
	skin.set_content_margin_all(2)
	return skin

func _button(words: String, rect: Rect2) -> Button:
	var button := Button.new()
	button.text = words
	button.position = rect.position
	button.custom_minimum_size = rect.size
	button.size = rect.size
	button.add_theme_font_size_override(&"font_size", 11)
	button.add_theme_stylebox_override(&"normal", _skin(Color("203b3c"), BRASS))
	button.add_theme_stylebox_override(&"hover", _skin(Color("30494a"), GOLD))
	for state: StringName in [&"pressed", &"hover_pressed"]:
		button.add_theme_stylebox_override(state, _skin(Color("bc995d"), GOLD))
	for state: StringName in [&"font_color", &"font_focus_color", &"font_hover_color"]:
		button.add_theme_color_override(state, PAPER)
	for state: StringName in [&"font_pressed_color", &"font_hover_pressed_color"]:
		button.add_theme_color_override(state, DEEP)
	var ring := _skin(Color.TRANSPARENT, Color("fff0b2"))
	ring.draw_center = false
	ring.set_expand_margin_all(1)
	button.add_theme_stylebox_override(&"focus", ring)
	button.pressed.connect(UiKit.tap_feedback)
	_root.add_child(button)
	return button

func _layout() -> void:
	var safe := SafeArea.get_safe_rect()
	var factor := minf(safe.size.x / SafeArea.GAME_SIZE.x, safe.size.y / SafeArea.GAME_SIZE.y)
	_root.scale = Vector2.ONE * factor
	_root.position = safe.get_center() - SafeArea.GAME_SIZE * factor * 0.5

static func seal_for(number: int) -> AtlasTexture:
	var cell := ChapterLooks.of(number) - 1   # 第二部沿用同一套外觀的章印
	var seal := AtlasTexture.new()
	seal.atlas = SEALS
	seal.region = Rect2(cell % 3 * 192, floori(cell / 3.0) * 192, 192, 192)
	seal.filter_clip = true
	return seal

## The miniature crops the decorated entrance from this exact room's illustration.
## The facing page always shows the entire painting in its original proportions.
static func _thumbnail(world: AtlasTexture) -> AtlasTexture:
	var mini := AtlasTexture.new()
	mini.atlas = world.atlas
	mini.region = Rect2(world.region.position, Vector2(world.region.size.x, world.region.size.x * 0.64))
	mini.filter_clip = true
	return mini

func select_chapter(value: int) -> void:
	chapter = clampi(value, 1, GameState.CHAPTER_COUNT)
	_data = load(FlowMain.CHAPTER_PATH % chapter) as ChapterData
	_caption.text = tr(_data.display_name)
	_seal.texture = seal_for(chapter)
	for i in _level_buttons.size():
		var tab := _level_buttons[i]
		tab.visible = i < _data.level_count()       # 第二部每章 4 關
		if not tab.visible:
			continue
		tab.icon = _thumbnail(StoryArt.world(chapter, i) as AtlasTexture)
		tab.accessibility_name = tr(_data.get_level(i).display_name)
	select_level(level)

func select_level(value: int) -> void:
	level = clampi(value, 0, _data.level_count() - 1)
	var room := _data.get_level(level)
	_place.text = tr(room.display_name)
	_locations.texture = StoryArt.world(chapter, level)
	for i in _level_buttons.size():
		_level_buttons[i].set_pressed_no_signal(i == level)
	_show_wave(room)

func _show_wave(room: LevelData) -> void:
	for child in _figures.get_children():
		_figures.remove_child(child)
		child.queue_free()
	var ids: Array[StringName] = []
	var names := PackedStringArray()
	if not room.waves.is_empty():
		for group: SpawnEntry in room.waves[0].spawns:
			if group.count > 0 and not ids.has(group.enemy_id):
				ids.append(group.enemy_id)
				names.append(tr("ENEMY_" + String(group.enemy_id).to_upper()))
	_enemy_names.text = "\n".join(names)
	var crowded := ids.size() > 2
	_seal.position = Vector2(116, 44) if crowded else Vector2(112, 47)
	_seal.size = Vector2(40, 40) if crowded else Vector2(48, 48)
	_place.position.y = 84 if crowded else 101
	_encounter.position.y = 121 if crowded else 141
	_figures.position = Vector2(120 if ids.size() == 1 else 103, 140 if crowded else 163)
	_figures.size = Vector2.ZERO
	_figures.add_theme_constant_override(&"v_separation", 27 if crowded else 1)
	_enemy_names.visible = not crowded
	for id in ids:
		var texture := portrait_for(id)
		if texture != null:
			var figure := TextureRect.new()
			figure.texture = texture
			figure.name = String(id)
			figure.accessibility_name = tr("ENEMY_" + String(id).to_upper())
			figure.custom_minimum_size = Vector2(32, 26 if crowded else 31)
			figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			figure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_figures.add_child(figure)
			if crowded:
				var label := UiKit.label(figure.accessibility_name)
				label.name = "PortraitCaption"
				if id == &"scarecrow_archer":
					label.text = tr("UI_JOURNAL_ARCHER_CAPTION")
				label.accessibility_name = figure.accessibility_name
				label.position = Vector2(0, 27)
				label.custom_minimum_size = Vector2(32, 14)
				label.add_theme_font_size_override(&"font_size", 8)
				label.add_theme_color_override(&"font_color", PAPER)
				if label.get_theme_font(&"font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x > 32:
					label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
					label.add_theme_font_size_override(&"font_size", 7)
					label.add_theme_constant_override(&"line_spacing", 0)
				figure.add_child(label)


static func portrait_for(id: StringName) -> AtlasTexture:
	var cell := StoryArt.actor(String(id).trim_suffix("_elite")) as AtlasTexture
	if cell == null or id not in [&"shadow_wolf", &"foxfire"]:
		return cell
	# These two first-column portraits pick up the next painting at the sheet edge.
	# Preserve their original footprint in the game and never mutate the combat atlas.
	var crop := cell.duplicate() as AtlasTexture
	var source := crop.region
	var kept := source.size
	if id == &"shadow_wolf":
		kept.x = minf(kept.x, 284.0)
	else:
		kept.y = minf(kept.y, 276.0)
	crop.region = Rect2(source.position, kept)
	crop.margin = Rect2(Vector2.ZERO, source.size - kept)
	return crop


func _bind_focus() -> void:
	var order: Array[Button] = [_previous, _next]
	order.append_array(_level_buttons)
	order.append(_back)
	for i in order.size():
		var b := order[i]
		b.focus_previous = b.get_path_to(order[posmod(i - 1, order.size())])
		b.focus_next = b.get_path_to(order[(i + 1) % order.size()])
		b.focus_neighbor_left = b.focus_previous
		b.focus_neighbor_right = b.focus_next
	for i in _level_buttons.size():
		var tab := _level_buttons[i]
		tab.focus_neighbor_top = tab.get_path_to(_previous if i < 3 else _next)
		tab.focus_neighbor_bottom = tab.get_path_to(_back)
	_previous.focus_neighbor_bottom = _previous.get_path_to(_level_buttons[0])
	_next.focus_neighbor_bottom = _next.get_path_to(_level_buttons[-1])
	_back.focus_neighbor_top = _back.get_path_to(_level_buttons[0])

func close() -> void:
	if _closing:
		return
	_closing = true
	hide()
	closed.emit()
	if get_tree().current_scene == self:
		get_tree().quit()
	else:
		queue_free()

func _input(event: InputEvent) -> void:
	if _closing:
		return
	if event.is_action_pressed(&"back") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
	elif event is InputEventJoypadButton:
		var pad := event as InputEventJoypadButton
		if pad.button_index == JOY_BUTTON_B:
			get_viewport().set_input_as_handled()
			if pad.pressed:
				close()
		else:
			var action: StringName = PAD_ACTIONS.get(pad.button_index, &"")
			if action != &"" and not pad.is_action(action):
				var mapped := InputEventAction.new()
				mapped.action = action
				mapped.pressed = pad.pressed
				get_viewport().push_input(mapped, true)
				get_viewport().set_input_as_handled()
