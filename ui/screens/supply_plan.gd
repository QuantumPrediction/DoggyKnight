extends VBoxContainer
## Optional orders on an existing victory report, never a combat dialog.

var opener: Button
var shield: Button
var buttons: Array[Button] = []
var _body: VBoxContainer
var _level: StringName
var _event: LevelEvent
var _safe := -1
var _choice := -1


func setup(level: StringName, event: LevelEvent, with_shield: bool) -> void:
	_level = level
	_event = event
	_safe = LevelEvents.safe_option(event)
	add_theme_constant_override(&"separation", 4)
	if level == &"1-6":
		var tactic := UiKit.wrapped_label(tr("UI_THREAT_SWORD_STAR"), 0, &"LabelSoft", HORIZONTAL_ALIGNMENT_CENTER)
		tactic.add_theme_font_size_override(&"font_size", 9)
		add_child(tactic)
	opener = _button()
	opener.name = "NextSupplies"
	opener.toggle_mode = true
	opener.toggled.connect(_expand)
	add_child(opener)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override(&"separation", 4)
	add_child(_body)
	_body.hide()
	if with_shield:
		shield = _button()
		shield.name = "ShieldEcho"
		shield.custom_minimum_size.y = 30
		shield.toggle_mode = true
		shield.toggled.connect(_toggle_shield)
		_toggle_shield(false)
		_body.add_child(shield)
	_note(tr(event.title))
	if _safe < 0:
		_note(tr("UI_SUPPLY_SKIP"))
	for index in event.options.size():
		var option := event.get_option(index)
		var button := _button()
		button.pressed.connect(_select.bind(index))
		buttons.append(button)
		_body.add_child(button)
		_note(tr(option.desc))
	_select(-1)
	show()


func orders() -> Dictionary:
	if _event == null:
		return {}
	return {"level": _level, "event": _event.id, "choice": _choice,
			"shield": shield != null and shield.button_pressed}


func _button() -> Button:
	var button := UiKit.button("", &"ButtonAlt", Vector2(0, 24), true)
	button.add_theme_font_size_override(&"font_size", 8)
	button.clip_text = true
	return button


func _note(copy: String) -> void:
	var text := UiKit.wrapped_label(copy, 0, &"LabelSoft", HORIZONTAL_ALIGNMENT_CENTER)
	text.add_theme_font_size_override(&"font_size", 8)
	_body.add_child(text)


func _expand(open: bool) -> void:
	_body.visible = open
	_refresh()


func _toggle_shield(enabled: bool) -> void:
	shield.text = tr("UI_SHIELD_ECHO_ON" if enabled else "UI_SHIELD_ECHO_OFF")
	shield.theme_type_variation = &"" if enabled else &"ButtonAlt"


func _select(index: int) -> void:
	_choice = -1 if index == _choice or index == _safe else index
	_refresh()


func _refresh() -> void:
	var selected := _choice if _choice >= 0 else _safe
	var status := tr("UI_SUPPLY_MANUAL") if _choice >= 0 else tr("UI_SUPPLY_DEFAULT")
	if selected < 0:
		status = tr("UI_SKIP")
	var prefix := "− " if opener.button_pressed else "+ "
	opener.text = prefix + tr("UI_SUPPLY_NEXT") % String(_level) + " · " + status
	for i in buttons.size():
		var button := buttons[i]
		var option := _event.get_option(i)
		button.text = ("✓ " if i == selected else "") + tr(option.title)
		button.theme_type_variation = &"" if i == selected else &"ButtonAlt"
		button.accessibility_name = button.text + " · " + tr(option.desc)
