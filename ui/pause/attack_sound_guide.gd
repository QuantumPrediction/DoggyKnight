extends VBoxContainer
## The same three poses and committed sounds as the live enemies. Only plays on request.
signal closed

var _preview: AudioStreamPlayer
var _buttons: Array[Button] = []
var _plates: Array[TextureRect] = []
var _muted: Label
var _caption: Label
var _back: Button
var _selected: StringName = &"straw_windup"


func _ready() -> void:
	add_theme_constant_override(&"separation", 4)
	_preview = AudioStreamPlayer.new()
	add_child(_preview)
	_preview.finished.connect(_describe)
	var title := UiKit.label(tr("UI_DESK_CUES"), &"LabelHeading")
	add_child(title)
	var plates := HBoxContainer.new()
	plates.name = "CuePlates"
	plates.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(plates)
	for beat in 3:
		var plate := TextureRect.new()
		plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		plate.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate.custom_minimum_size.y = 36
		plate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		plates.add_child(plate)
		_plates.append(plate)
	var phases := UiKit.label(tr("UI_DESK_PHASES"), &"LabelSoft")
	phases.add_theme_font_size_override(&"font_size", 9)
	add_child(phases)
	_caption = UiKit.wrapped_label("", 0, &"LabelSoft", HORIZONTAL_ALIGNMENT_CENTER)
	_caption.name = "CueCaption"
	_caption.add_theme_font_size_override(&"font_size", 10)
	_caption.custom_minimum_size = Vector2(130, 28)
	add_child(_caption)
	for id: StringName in [&"straw_windup", &"bow_lock"]:
		var is_club := id == &"straw_windup"
		var title_key := "UI_DESK_CLUB" if is_club else "UI_DESK_BOW"
		var button := UiKit.button(tr(title_key), &"ButtonAlt", Vector2(130, 24), true)
		button.name = String(id)
		button.toggle_mode = true
		button.pressed.disconnect(UiKit.tap_feedback)
		button.pressed.connect(_select.bind(id, true))
		add_child(button)
		_buttons.append(button)
	var counter := UiKit.wrapped_label(tr("UI_THREAT_SWORD_STAR"), 0, &"LabelSoft", HORIZONTAL_ALIGNMENT_CENTER)
	counter.name = "SwordStar"
	counter.add_theme_font_size_override(&"font_size", 8)
	add_child(counter)
	_muted = UiKit.label(tr("UI_DESK_MUTED"), &"LabelSoft")
	_muted.add_theme_font_size_override(&"font_size", 9)
	add_child(_muted)
	_back = UiKit.button(tr("UI_DESK_BACK_PAUSE"), &"", Vector2(130, 24), true)
	_back.pressed.connect(func() -> void: closed.emit())
	add_child(_back)
	UiKit.focus_ring([_buttons[0], _buttons[1], _back])
	visibility_changed.connect(func() -> void:
		if not is_visible_in_tree():
			_preview.stop())


func _select(id: StringName, listen: bool) -> void:
	_selected = id
	var is_club := id == &"straw_windup"
	for i in _plates.size():
		var pose: int = [0, 1, 3][i]
		_plates[i].texture = StoryArt.scarecrow_swing(Vector2.RIGHT, pose) if is_club else StoryArt.cell("motion/archer_draw", pose, 0, 4, 3)
	for button in _buttons:
		button.set_pressed_no_signal(StringName(button.name) == id)
	_preview.stop()
	if listen and GameState.sound_on and not AppLifecycle.is_quitting():
		_preview.stream = load("res://assets/sfx/%s.wav" % id)
		_preview.volume_db = Sfx.ATTACK_CUE_GAIN_DB[id]
		_preview.play()
	_describe()


func _describe() -> void:
	var tactic := tr("UI_THREAT_CLUB_STEP") if _selected == &"straw_windup" else tr("UI_THREAT_BOW_STEP")
	_caption.text = (tr("UI_DESK_LISTENING") + "\n" if _preview.playing else "") + tactic
	_caption.accessibility_name = _caption.text


func open() -> void:
	_muted.visible = not GameState.sound_on
	_select(&"straw_windup", false)
	show()
	if UiKit.uses_keyboard_hints():
		_buttons[0].grab_focus()
