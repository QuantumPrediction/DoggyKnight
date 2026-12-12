extends Control
## Battle notebook. The pause menu owns presentation, FlowMain owns pause and saves.

const AttackSoundGuide := preload("res://ui/pause/attack_sound_guide.gd")
const TravelHeading := preload("res://ui/illustrated/travel_heading.gd")
const SIGNS: Texture2D = preload("res://assets/art/comfort/settings_signs.webp")

var resume_button: Button
var sound_button: Button
var music_button: Button
var haptics_button: Button
var flash_button: Button
var title_button: Button
var lesson_button: Button
var _panel: PanelContainer
var _menu: VBoxContainer
var _guide_button: Button
var _guide: AttackSoundGuide
var _heading: TravelHeading
var _controls: Label
var _guard_help: Label
var _last_input: StringName
var _ink: Tween
var _signs: Array[AtlasTexture] = []


func _ready() -> void:
	UiKit.setup_root(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(UiKit.dim())
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_panel)
	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override(&"separation", 4)
	_panel.add_child(_menu)
	_heading = TravelHeading.new(tr("UI_PAUSED"), "PauseLocation")
	_menu.add_child(_heading)
	_controls = UiKit.label("", &"LabelSoft")
	_controls.name = "ControlHint"
	_controls.add_theme_font_size_override(&"font_size", 9)
	_menu.add_child(_controls)
	_guard_help = UiKit.label("", &"LabelSoft")
	_guard_help.add_theme_font_size_override(&"font_size", 9)
	_menu.add_child(_guard_help)
	lesson_button = _button("GuardLessonButton", tr("UI_GUARD_LESSON_REPLAY"), _menu)
	lesson_button.pressed.connect(_replay_lesson)
	lesson_button.hide()
	_guard_help.hide()
	EventBus.companion_guard_state.connect(_on_guard_state)
	EventBus.companion_guard_status_requested.emit()
	resume_button = _button("ResumeButton", tr("UI_RESUME"), _menu)
	resume_button.theme_type_variation = &""
	resume_button.pressed.connect(func() -> void: EventBus.resume_requested.emit())

	var audio_switches := HBoxContainer.new()
	audio_switches.add_theme_constant_override(&"separation", 4)
	_menu.add_child(audio_switches)
	sound_button = _button("SoundButton", "", audio_switches)
	sound_button.pressed.disconnect(UiKit.tap_feedback)
	sound_button.pressed.connect(toggle_sound)
	music_button = _button("MusicButton", "", audio_switches)
	music_button.pressed.connect(toggle_music)
	_guide_button = _button("GuideButton", tr("UI_THREAT_GUIDE"), _menu)
	_guide_button.pressed.connect(func() -> void:
		_menu.hide()
		_guide.open()
		_settle_layout())
	haptics_button = _button("HapticsButton", "", _menu)
	haptics_button.pressed.disconnect(UiKit.tap_feedback)
	haptics_button.pressed.connect(toggle_haptics)
	flash_button = _button("ReduceFlashes", "", _menu)
	flash_button.toggle_mode = true
	flash_button.pressed.connect(func() -> void:
		ControlsConfig.set_reduce_flashes(not ControlsConfig.reduce_flashes())
		_refresh_sound())
	if PlayLog.first_visit:
		var receipt := _button("ReceiptButton", tr("UI_FIRST_RECEIPT"), _menu)
		_menu.add_theme_constant_override(&"separation", 2)
		receipt.text = tr("UI_FIRST_RECEIPT")
		receipt.pressed.connect(func() -> void: preload("res://ui/pause/first_receipt.gd").present(self, "pause"))
	title_button = _button("TitleButton", tr("UI_BACK_TO_TITLE"), _menu)
	title_button.pressed.connect(func() -> void: EventBus.quit_to_title_requested.emit())
	_guide = AttackSoundGuide.new()
	_guide.hide()
	_panel.add_child(_guide)
	_guide.closed.connect(back_from_guide)
	for y in 2:
		for x in 3:
			var sign_art := AtlasTexture.new()
			sign_art.atlas = SIGNS
			sign_art.region = Rect2(x * 96, y * 96, 96, 96)
			sign_art.filter_clip = true
			_signs.append(sign_art)
	for button: Button in [sound_button, music_button, haptics_button]:
		button.toggle_mode = true
		button.expand_icon = true
		button.add_theme_constant_override(&"icon_max_width", 14)
		button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_refresh_sound()
	_last_input = &"keys" if UiKit.uses_keyboard_hints() else &"touch"
	hide()
	EventBus.game_paused.connect(_on_game_paused)
	get_viewport().size_changed.connect(_layout)
	_layout()


func _button(id: String, caption: String, parent: Container) -> Button:
	var button := UiKit.button(caption, &"ButtonAlt", Vector2(0, 24), true)
	button.name = id
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(button)
	return button


func _input(event: InputEvent) -> void:
	if has_node("FirstReceipt"):
		return
	var device := _last_input
	if event is InputEventJoypadButton:
		device = &"pad"
	elif event is InputEventKey:
		device = &"keys"
	elif event is InputEventScreenTouch and event.device != InputEvent.DEVICE_ID_EMULATION:
		device = &"touch"
	if device != _last_input:
		_last_input = device
		if visible:
			_refresh_controls()
	if visible and event is InputEventJoypadButton and event.button_index == JOY_BUTTON_B:
		get_viewport().set_input_as_handled()
		if event.is_released():
			EventBus.back_requested.emit()
	elif visible and event is InputEventJoypadButton:
		UiKit.forward_menu_pad(event, get_viewport())


func _on_game_paused(paused: bool) -> void:
	_guide.hide()
	_menu.show()
	visible = paused
	if not paused:
		return
	_refresh_sound()
	_refresh_controls()
	var role := tr(HeroClasses.get_data(GameState.hero_class).display_name)
	if GameState.mode == &"endless":
		_heading.present("%s · %s" % [tr("UI_ENDLESS"), role], 1, 0, true)
	else:
		var room_key := "LEVEL_%d_%d" % [GameState.chapter, GameState.level_index + 1]
		_heading.present("%s · %s" % [tr(room_key), role], GameState.chapter, GameState.level_index)
	_focus_menu()
	_settle_layout()
	if UiKit.uses_keyboard_hints():
		resume_button.grab_focus()
	if _ink:
		_ink.kill()
	_panel.modulate.a = 0.82
	_ink = create_tween()
	_ink.tween_property(_panel, "modulate:a", 1.0, 0.12)


func _refresh_controls() -> void:
	var key := "UI_DESK_CONTROL_" + String(_last_input).to_upper()
	_controls.text = tr(key)
	_guard_help.text = tr("UI_DESK_GUARD_" + String(_last_input).to_upper())


func back_from_guide() -> bool:
	if not is_visible_in_tree() or not _guide.visible:
		return false
	_guide.hide()
	_menu.show()
	_focus_menu()
	if UiKit.uses_keyboard_hints():
		_guide_button.grab_focus()
	_settle_layout()
	return true


func _focus_menu() -> void:
	var order: Array[Button] = [resume_button, sound_button, music_button, _guide_button, haptics_button, flash_button, title_button]
	if lesson_button.visible:
		order.append(lesson_button)
	UiKit.focus_ring(order)


func toggle_sound() -> void:
	GameState.sound_on = not GameState.sound_on
	if GameState.sound_on:
		UiKit.tap_sound()
	else:
		Sfx.stop_all()
	Haptics.play(&"light")
	_refresh_sound()


func toggle_music() -> void:
	GameState.music_on = not GameState.music_on
	Music.refresh()
	_refresh_sound()


func toggle_haptics() -> void:
	GameState.haptics_on = not GameState.haptics_on
	UiKit.tap_feedback()
	_refresh_sound()


func _refresh_sound() -> void:
	var quiet := ControlsConfig.reduce_flashes()
	flash_button.set_pressed_no_signal(quiet)
	flash_button.text = tr("UI_CTRL_FLASH_LOW" if quiet else "UI_CTRL_FLASH_FULL")
	flash_button.accessibility_name = flash_button.text
	_set_switch(sound_button, 0, GameState.sound_on, "UI_SOUND")
	_set_switch(music_button, 1, GameState.music_on, "UI_MUSIC")
	_set_switch(haptics_button, 2, GameState.haptics_on, "UI_HAPTICS")


func _set_switch(button: Button, column: int, on: bool, key: String) -> void:
	button.text = tr(key + ("_ON" if on else "_OFF"))
	button.icon = _signs[column if on else column + 3]
	button.set_pressed_no_signal(on)
	button.accessibility_name = button.text


func _process(_delta: float) -> void:
	if visible:
		_layout()


func _layout() -> void:
	if not is_inside_tree():
		return
	var safe := SafeArea.get_safe_rect()
	var width := minf(166.0, safe.size.x - 6.0)
	_panel.custom_minimum_size.x = width
	_panel.size = Vector2(width, _panel.get_combined_minimum_size().y)
	_panel.position = UiKit.center_in(safe, _panel.size)


func _settle_layout() -> void:
	# Hidden Godot containers normally sort next frame. First input already uses these rects.
	_layout()
	_panel.notification(Container.NOTIFICATION_SORT_CHILDREN)
	var page: Container = _guide if _guide.visible else _menu
	page.notification(Container.NOTIFICATION_SORT_CHILDREN)
	for child in page.get_children():
		if child is Container and child.visible:
			child.notification(Container.NOTIFICATION_SORT_CHILDREN)


func _on_guard_state(value: StringName, _cooldown: float, _duration: float) -> void:
	_guard_help.visible = value != &"unavailable"
	lesson_button.visible = _guard_help.visible and GameState.mode != &"endless"
	if visible and title_button != null and _menu.visible:
		_focus_menu()


func _replay_lesson() -> void:
	EventBus.resume_requested.emit()
	EventBus.guard_lesson_requested.emit()
