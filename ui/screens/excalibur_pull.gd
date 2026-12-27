class_name ExcaliburPullOverlay
extends Control
## Interactive 15-second Storybook Sword-in-the-Stone Pull Moment (Sprint 13 / S13-2).
## Player holds or taps the glowing Excalibur medallion (or presses Space/Enter)
## to draw the legendary sword free from the mossy stone before Chapter 1-1.

signal pulled()
signal skipped()

const TAP_GAIN: float = 0.24
const HOLD_RATE: float = 0.48
const DECAY_RATE: float = 0.14

var progress: float = 0.0
var completed: bool = false
var _holding: bool = false
var _time: float = 0.0
var _finish_timer: float = -1.0
var _last_milestone: int = 0
var achievement_state_path: String = GameCenterService.STATE_PATH

var _panel: PanelContainer
var _art_frame: Panel
var _art_rect: TextureRect
var _title: Label
var _hint: Label
var _pull_button: Button
var _skip_button: Button
var _gauge_canvas: Control
var _flash: ColorRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	UiKit.setup_root(self)
	set_anchors_preset(Control.PRESET_TOP_LEFT)

	var bg := UiKit.dim(Color(0.05, 0.09, 0.11, 0.96))
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_panel = PanelContainer.new()
	_panel.name = "ExcaliburPullPanel"
	add_child(_panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 5)
	_panel.add_child(col)

	var top_bar := HBoxContainer.new()
	col.add_child(top_bar)
	_title = UiKit.wrapped_label(tr("UI_EXCALIBUR_PULL_TITLE"), 0, &"LabelHeading")
	# Reserve the skip action even when the localized heading is longer.
	_title.add_theme_font_size_override(&"font_size", 12)
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(_title)
	_skip_button = UiKit.button(tr("UI_SKIP"), &"ButtonAlt", Vector2(44, 22))
	_skip_button.name = "SkipPullButton"
	_skip_button.add_theme_font_size_override(&"font_size", 8)
	_skip_button.pressed.connect(_on_skip)
	top_bar.add_child(_skip_button)

	_art_frame = Panel.new()
	_art_frame.name = "ExcaliburArtFrame"
	# Let artwork take the remaining height after both action rows and the hint.
	_art_frame.custom_minimum_size = Vector2(0, 64)
	_art_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var af := StyleBoxFlat.new()
	af.bg_color = Color("132a2e")
	af.border_color = Color("e2b968")
	af.set_border_width_all(2)
	af.set_corner_radius_all(3)
	_art_frame.add_theme_stylebox_override(&"panel", af)
	col.add_child(_art_frame)

	_art_rect = TextureRect.new()
	_art_rect.name = "ExcaliburArt"
	_art_rect.texture = StoryArt.story("prologue_2")
	_art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_art_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 2)
	_art_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_art_frame.add_child(_art_rect)

	_gauge_canvas = Control.new()
	_gauge_canvas.name = "ExcaliburGauge"
	_gauge_canvas.custom_minimum_size = Vector2(0, 56)
	_gauge_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gauge_canvas.draw.connect(_draw_gauge)
	col.add_child(_gauge_canvas)

	_hint = UiKit.wrapped_label(tr("UI_EXCALIBUR_PULL_HINT"), 0, &"LabelSoft", HORIZONTAL_ALIGNMENT_CENTER)
	_hint.name = "ExcaliburHint"
	_hint.add_theme_font_size_override(&"font_size", 8)
	col.add_child(_hint)

	_pull_button = UiKit.button(tr("UI_EXCALIBUR_PULL_BTN"), &"", Vector2(0, 30))
	_pull_button.name = "PullExcaliburButton"
	_pull_button.add_theme_font_size_override(&"font_size", 10)
	_pull_button.button_down.connect(_on_pull_down)
	_pull_button.button_up.connect(_on_pull_up)
	col.add_child(_pull_button)

	_flash = ColorRect.new()
	_flash.name = "PullFlash"
	_flash.color = Color(1.0, 0.94, 0.72, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Wrapped labels temporarily request many lines before VBox assigns their
	# width. Fit the panel again once the translated text has its final width.
	_panel.minimum_size_changed.connect(_layout, CONNECT_DEFERRED)
	get_viewport().size_changed.connect(_layout)
	_layout()
	_pull_button.grab_focus()


func _layout() -> void:
	size = SafeArea.get_screen_size()
	var safe := DisplayProfile.storybook_panel_rect(UiKit.safe_rect(), 6.0, 212.0)
	var w := minf(200.0 if DisplayProfile.is_tablet_aspect(SafeArea.get_screen_size()) else 168.0, safe.size.x)
	var h := minf(302.0, safe.size.y)
	_panel.position = Vector2(floorf(safe.get_center().x - w * 0.5), floorf(safe.get_center().y - h * 0.5))
	_panel.size = Vector2(w, h)


func _on_pull_down() -> void:
	if completed:
		return
	_holding = true
	apply_pull_step(TAP_GAIN)


func _on_pull_up() -> void:
	_holding = false


func _on_skip() -> void:
	if completed:
		return
	completed = true
	skipped.emit()
	queue_free()


## Deterministic helper for both interactive taps and automated tests / visual audits.
func apply_pull_step(amount: float) -> void:
	if completed:
		return
	progress = clampf(progress + amount, 0.0, 1.0)
	UiKit.play_sfx(&"ui_tap")
	Haptics.play_scaled(&"excalibur_tick", 0.55 + progress * 0.75)
	_check_tension_milestone()
	_gauge_canvas.queue_redraw()
	if progress >= 1.0:
		_complete_pull()


func _check_tension_milestone() -> void:
	var step := int(floorf(progress * 4.0))
	if step > _last_milestone and step < 4:
		_last_milestone = step
		Sfx.play(&"star", -6.0, 0.92 + float(step) * 0.16)
		Haptics.play_scaled(&"excalibur_tick", 0.65 + float(step) * 0.2)


func set_preview_progress(value: float) -> void:
	progress = clampf(value, 0.0, 1.0)
	if progress >= 1.0:
		completed = true
		_hint.text = tr("UI_EXCALIBUR_PULL_DONE")
		_pull_button.text = tr("UI_EXCALIBUR_PULL_DONE")
		_pull_button.disabled = true
	else:
		_hint.text = tr("UI_EXCALIBUR_PULL_HINT")
	_gauge_canvas.queue_redraw()


func _complete_pull() -> void:
	if completed:
		return
	completed = true
	_holding = false
	progress = 1.0
	_hint.text = tr("UI_EXCALIBUR_PULL_DONE")
	_pull_button.text = tr("UI_EXCALIBUR_PULL_DONE")
	_pull_button.disabled = true
	UiKit.play_fanfare(&"epic")
	CanineVoice.play(&"cheer", &"", -3.5)
	Haptics.play(&"excalibur_burst")
	GameCenterService.unlock("excalibur_drawn", achievement_state_path)
	_flash.color.a = 0.0 if ControlsConfig.reduce_flashes() else 0.78
	_finish_timer = 0.85
	_gauge_canvas.queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if _flash.color.a > 0.0:
		_flash.color.a = maxf(0.0, _flash.color.a - delta * 1.4)
	if completed:
		if _finish_timer >= 0.0:
			_finish_timer -= delta
			if _finish_timer < 0.0:
				pulled.emit()
				queue_free()
		_gauge_canvas.queue_redraw()
		return
	if _holding:
		progress = clampf(progress + HOLD_RATE * delta, 0.0, 1.0)
		_check_tension_milestone()
		if progress >= 1.0:
			_complete_pull()
	elif progress > 0.0:
		progress = maxf(0.0, progress - DECAY_RATE * delta)
	# Subtle trembling feedback on the art window while pulling!
	if _art_rect != null:
		var shake := progress * (1.8 if _holding else 0.7)
		_art_rect.position = Vector2(2.0 + sin(_time * 42.0) * shake, 2.0 - progress * 2.5)
	_gauge_canvas.queue_redraw()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or is_queued_for_deletion():
		return
	if event.is_action_pressed(&"ui_accept") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_on_pull_down()
	elif event.is_action_released(&"ui_accept"):
		_on_pull_up()
	elif event.is_action_released(&"back") or event.is_action_released(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_skip()


func _draw_gauge() -> void:
	var c := _gauge_canvas.size * 0.5
	var radius := minf(_gauge_canvas.size.x, _gauge_canvas.size.y) * 0.42
	var quiet := ControlsConfig.reduce_flashes()
	# Rotating golden sunburst god-rays scaling with pull tension
	if progress > 0.05 and not quiet:
		var ray_count := 12
		var ray_len := radius + 6.0 + progress * 16.0
		for i in ray_count:
			var a := _time * (0.65 + progress * 0.9) + TAU * float(i) / float(ray_count)
			var w := 0.07 + progress * 0.04
			var ray := PackedVector2Array([
				c,
				c + Vector2.from_angle(a - w) * ray_len,
				c + Vector2.from_angle(a + w) * ray_len,
			])
			_gauge_canvas.draw_colored_polygon(ray, Color(1.0, 0.87, 0.44, 0.08 + progress * 0.16))
	# Soft golden outer halo pulsing with pull progress
	var pulse := 0.35 + 0.25 * sin(_time * 5.0)
	_gauge_canvas.draw_circle(c, radius + 5.0 + progress * 3.0, Color(0.96, 0.80, 0.38, 0.16 + progress * 0.36 * pulse))
	_gauge_canvas.draw_circle(c, radius, Color("143230"))
	_gauge_canvas.draw_arc(c, radius, 0.0, TAU, 36, Color("8a6a38"), 2.0, true)
	if progress > 0.005:
		_gauge_canvas.draw_arc(c, radius - 2.0, -PI * 0.5, -PI * 0.5 + TAU * progress, 44,
			Color("ffef9e") if completed else Color("f3c969"), 4.2, true)
	# Rising golden ember sparks around the stone
	if progress > 0.1 and not quiet:
		for i in 6:
			var phase := fmod(_time * 1.1 + float(i) * 0.17, 1.0)
			var sx := c.x + sin(float(i) * 2.1 + _time * 2.0) * (radius * 0.72)
			var sy := c.y + radius * 0.55 - phase * (radius * 1.45)
			_gauge_canvas.draw_circle(Vector2(sx, sy), 1.4 * (1.0 - phase * 0.5),
				Color(1.0, 0.94, 0.65, (1.0 - phase) * progress * 0.9), true, -1.0, true)
	# Crisp rising golden Excalibur silhouette!
	var lift := -progress * 8.5
	var tip := c + Vector2(0.0, -radius * 0.58 + lift)
	var guard_y := c.y + radius * 0.20 + lift
	var pommel := c + Vector2(0.0, radius * 0.48 + lift)
	_gauge_canvas.draw_line(tip, Vector2(c.x, guard_y), Color("fff9dc"), 3.5, true)
	_gauge_canvas.draw_line(Vector2(c.x - 9.5, guard_y), Vector2(c.x + 9.5, guard_y), Color("f0c464"), 3.0, true)
	_gauge_canvas.draw_line(Vector2(c.x, guard_y), pommel, Color("c28f3c"), 2.4, true)
	_gauge_canvas.draw_circle(pommel, 2.7, Color("72cbff"))
