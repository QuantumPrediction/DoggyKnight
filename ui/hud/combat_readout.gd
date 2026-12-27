class_name CombatReadout
extends Control
## Boss instructions can precede contact. Never add them to the player's physical mark count.
signal warning_changed(active: bool)
var _evasion := ""
var _downed := false

const WIDTH := 70.0
const HEIGHT := 32.0
const METER_Y := 20.0
var action: Label
var detail: Label
var dodge: Label
var status: Dictionary = {}
var meter: float = 0.0
var accent := Color("b8ddcd")
var warning_active: bool = false
var counter_active: bool = false
var _ended: bool = false
var _tutorial: Control
var _hero: StringName = &""
var _panel := StyleBoxFlat.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(WIDTH, HEIGHT)
	_panel.bg_color = Color("122b29d4")
	_panel.border_color = Color("cfa65ecc")
	_panel.set_border_width_all(1)
	_panel.set_corner_radius_all(4)
	action = _label(Vector2(4, 2), 6, 9)
	detail = _label(Vector2(4, 11), 6, 8)
	dodge = _label(Vector2(4, 22), 5, 7)
	EventBus.player_tactics_changed.connect(_on_status)
	EventBus.level_completed.connect(_on_ended)
	EventBus.level_failed.connect(_on_ended)
	EventBus.player_downed.connect(_on_downed)
	hide()
	EventBus.player_combat_status_requested.emit()

func _label(at: Vector2, font_size: int = 6, row_height: float = 8.0) -> Label:
	var label := UiKit.label("", &"LabelLight")
	label.position = at
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("fff0cf"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	# Apply the compact row size after its font/theme; the default font minimum
	# otherwise leaves a taller control even after the font is made smaller.
	label.size = Vector2(WIDTH - 8, row_height)
	return label

# The movement lesson uses the same space as the routine attack readout.
# Urgent warnings and counters must still be shown, even with a compact HUD.
func follow_tutorial(prompt: Control) -> void:
	_tutorial = prompt
	prompt.tree_exiting.connect(_end_tutorial, CONNECT_ONE_SHOT)
	if not status.is_empty():
		_render()


func _end_tutorial() -> void:
	_tutorial = null
	if not status.is_empty():
		_render()


func _on_status(value: Dictionary) -> void:
	status = value.duplicate()
	_render()


func set_boss_evasion(key: String) -> void:
	if _evasion != key:
		_evasion = key
		if not status.is_empty():
			_render()


func _render() -> void:
	var unavailable: bool = _ended or _downed or status.phase == &"unavailable"
	if unavailable:
		visible = false
		return
	var hero := String(status.hero)
	if _hero != status.hero:
		_hero = status.hero
		accent = HeroClasses.get_data(_hero).accent.lightened(0.3)
	var key := "UI_TACTIC_%s" % String(status.phase).to_upper()
	if status.phase in [&"windup", &"ready"]:
		key += "_" + hero.to_upper()
	var warning_count := int(status.get("warning_count", 0))
	var was_warning := warning_active
	warning_active = warning_count > 0 or not _evasion.is_empty()
	if warning_count > 1:
		key = "UI_TACTIC_WARNING_OVERLAP"
	elif warning_count > 0:
		key = "UI_TACTIC_WARNING_LOCKED" if int(status.get("locked_warning_count", 0)) > 0 else "UI_TACTIC_WARNING_TRACKING"
	elif warning_active:
		key = _evasion
	action.add_theme_color_override("font_color", Color("ffe0ae") if warning_active else Color("fff0cf"))
	_panel.border_color = Color("edb779") if warning_active else Color("cfa65ecc")
	_panel.set_border_width_all(2 if warning_active else 1)
	action.text = tr(key)
	if status.hero == &"archer":
		meter = float(status.focus)
		detail.text = tr("UI_TACTIC_FOCUS_FULL") % float(status.focus_bonus) if meter >= 1.0 else tr("UI_TACTIC_FOCUS") % roundi(meter * 100.0)
	else:
		meter = 1.0 - clampf(float(status.attack_left) / float(status.attack_total), 0.0, 1.0)
		detail.text = tr("UI_TACTIC_ATTACK_WAIT") % (ceilf(float(status.attack_left) * 10.0) / 10.0) if status.phase == &"recovering" else tr("UI_TACTIC_STOP_" + hero.to_upper())
	var character: Dictionary = status.get("character", {})
	if not character.is_empty():
		detail.text = tr(character.key)
		meter = clampf(float(character.fraction), 0.0, 1.0)
	# Preserve clocks and passive information, but never coach a stop, guard or
	# attack during an evade. A completed archer focus / ready skill is informative.
	var passive: bool = character.get("key", "") in ["UI_CHAR_STORM_READY", "UI_CHAR_COUNTER_READY", "UI_CHAR_DAWN_ACTIVE"]
	if warning_active and not passive and not (character.is_empty() and status.hero == &"archer" and meter >= 1.0):
		detail.text = tr("UI_EVADE_PATH" if _evasion == "UI_EVADE_SIDE" and warning_count <= 1 else "UI_EVADE_ZONE")
	var counter_key := String(status.get("counter_key", ""))
	var show_counter := not warning_active and not counter_key.is_empty()
	if counter_active != show_counter:
		counter_active = show_counter
		action.add_theme_font_size_override("font_size", 7 if counter_active else 6)
		action.position.x = 15.0 if counter_active else 4.0
		detail.position.x = action.position.x
		detail.size.x = WIDTH - detail.position.x - 4.0
	action.size.x = WIDTH - action.position.x - (14.0 if warning_active else 4.0)
	if counter_active:
		action.text = tr(counter_key)
		detail.text = tr("UI_COUNTER_WINDOW") % (ceilf(float(status.counter_left) * 10.0) / 10.0)
		meter = clampf(float(status.counter_left) / float(status.counter_window), 0.0, 1.0)
		_panel.border_color = Color("efc171")
		action.add_theme_color_override("font_color", Color("ffe5a3"))
	match status.roll:
		&"absent": dodge.text = tr("UI_TACTIC_DODGE")
		&"rolling": dodge.text = tr("UI_TACTIC_ROLL_ACTIVE") % (ceilf(float(status.roll_active_left) * 10.0) / 10.0)
		&"cooldown": dodge.text = tr("UI_TACTIC_ROLL_WAIT") % (ceilf(float(status.roll_left) * 10.0) / 10.0)
		&"moving": dodge.text = tr("UI_TACTIC_ROLL_STOP")
		&"busy": dodge.text = tr("UI_TACTIC_ROLL_BUSY")
		_: dodge.text = tr("UI_TACTIC_ROLL_READY")
	if warning_active and status.roll in [&"absent", &"moving"]:
		dodge.text = tr("UI_EVADE_RESUME")
	var urgent := warning_active or counter_active
	if is_instance_valid(_tutorial):
		_tutorial.visible = not urgent
	visible = urgent or (not is_instance_valid(_tutorial) and not ControlsConfig.compact_hud())
	queue_redraw()
	if was_warning != warning_active:
		warning_changed.emit(warning_active)

func _on_ended(_id: StringName) -> void:
	_ended = true
	hide()

func _on_downed() -> void:
	_downed = true
	hide()

func resume_after_revive() -> void:
	_ended = false
	_downed = false
	EventBus.player_combat_status_requested.emit()

func _draw() -> void:
	draw_style_box(_panel, Rect2(Vector2.ZERO, size))
	if counter_active:
		draw_texture_rect(CompanionGuardControl.ICON, Rect2(2, 4, 12, 12), false)
	if warning_active:
		# A steady shape + words, not colour or flashing alone. No extra HUD area.
		var center := Vector2(WIDTH - 7, 6)
		var triangle := PackedVector2Array([center + Vector2(0, -3.5), center + Vector2(3.5, 3.5), center + Vector2(-3.5, 3.5), center + Vector2(0, -3.5)])
		draw_polyline(triangle, Color("ffe0ae"), 1.0, true)
		draw_line(center + Vector2(0, -1), center + Vector2(0, 1), Color("ffe0ae"), 1.0)
		draw_circle(center + Vector2(0, 2.2), 0.5, Color("ffe0ae"))
	draw_rect(Rect2(4, METER_Y, size.x - 8, 1.5), Color("45615db8"))
	draw_rect(Rect2(4, METER_Y, (size.x - 8) * meter, 1.5), Color("f5cf81") if counter_active else accent)
