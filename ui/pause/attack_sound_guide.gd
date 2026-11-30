extends VBoxContainer
## Optional practice while combat is paused. Only the selected sample plays.

signal closed

var _preview: AudioStreamPlayer
var _buttons: Array[Button] = []
var _muted: Label
var _back: Button


func _ready() -> void:
	add_theme_constant_override(&"separation", 4)
	_preview = AudioStreamPlayer.new()
	add_child(_preview)
	var title := UiKit.label(tr("UI_THREAT_GUIDE"), &"LabelTitle")
	title.add_theme_color_override(&"font_color", Color("302b24"))
	title.add_theme_font_size_override(&"font_size", 20)
	add_child(title)
	_add_cue(&"straw_windup", tr("UI_THREAT_CLUB"), tr("UI_THREAT_CLUB_STEP"),
			StoryArt.scarecrow_swing(Vector2.RIGHT, 0))
	_add_cue(&"bow_lock", tr("UI_THREAT_BOW"), tr("UI_THREAT_BOW_STEP"),
			StoryArt.cell("motion/archer_draw", 1, 0, 4, 3))
	_muted = UiKit.label(tr("UI_THREAT_MUTED"), &"LabelSoft")
	add_child(_muted)
	_back = UiKit.button(tr("UI_BACK"))
	_back.pressed.connect(func() -> void: closed.emit())
	add_child(_back)
	visibility_changed.connect(func() -> void:
		if not is_visible_in_tree():
			_preview.stop())


func _add_cue(id: StringName, title: String, response: String, portrait: Texture2D) -> void:
	var button := UiKit.button(title, &"ButtonAlt", Vector2(130, 32))
	button.name = String(id)
	button.icon = portrait
	button.expand_icon = true
	button.add_theme_constant_override(&"icon_max_width", 28)
	button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	# The menu tap would mask the first few milliseconds of a sample.
	button.pressed.disconnect(UiKit.tap_feedback)
	button.pressed.connect(func() -> void:
		if GameState.sound_on:
			_preview.stream = load("res://assets/sfx/%s.wav" % id)
			_preview.volume_db = Sfx.ATTACK_CUE_GAIN_DB[id]
			_preview.play())
	add_child(button)
	_buttons.append(button)
	var label := UiKit.label(response, &"LabelSoft")
	label.add_theme_font_size_override(&"font_size", 9)
	add_child(label)


func open() -> void:
	_muted.visible = not GameState.sound_on
	for button in _buttons:
		button.disabled = not GameState.sound_on
	show()
	if UiKit.uses_keyboard_hints():
		(_back if _muted.visible else _buttons[0]).grab_focus()
