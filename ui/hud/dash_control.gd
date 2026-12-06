class_name DashControl
extends Control
## Signal-driven, touch-safe universal Quick-Dash HUD control; zero combat-node reads.
## Remains hidden until a live GoldiePlayer publishes player_tactics_changed (preserving
## standalone HUD unit-test touch-blocker invariants).

const TOUCH_BLOCKER_GROUP: StringName = &"ui_touch_blocker"
const READY_COLOR := Color("6be3b5")
const ACTIVE_COLOR := Color("ffe28a")
const COOLDOWN_COLOR := Color("7d9c96")

var button: Button
var status_label: Label

var dash_left: float = 0.0
var dash_total: float = 2.2
var dash_active: bool = false
var _seen_player: bool = false
var _ended: bool = false
var _downed: bool = false
var _btn_style_ready: StyleBoxFlat
var _btn_style_cd: StyleBoxFlat


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(30, 38)
	_btn_style_ready = _make_style(Color("163d40"), Color("e2b968"), 1)
	_btn_style_cd = _make_style(Color("102427"), Color("5b7874"), 1)

	button = Button.new()
	button.name = "DashButton"
	button.text = ""
	button.custom_minimum_size = Vector2(26, 26)
	button.size = Vector2(26, 26)
	button.position = Vector2(2, 0)
	button.focus_mode = Control.FOCUS_NONE
	button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	button.add_theme_stylebox_override(&"normal", _btn_style_ready)
	button.add_theme_stylebox_override(&"hover", _btn_style_ready)
	button.add_theme_stylebox_override(&"pressed", _make_style(Color("24595c"), Color("ffe39b"), 2))
	button.add_theme_stylebox_override(&"disabled", _btn_style_cd)
	button.add_to_group(TOUCH_BLOCKER_GROUP)
	button.pressed.connect(_on_pressed)
	button.draw.connect(_on_button_draw)
	add_child(button)

	status_label = UiKit.label("", &"LabelLight")
	status_label.name = "DashLabel"
	status_label.add_theme_font_size_override(&"font_size", 7)
	status_label.add_theme_color_override(&"font_outline_color", Color("112520"))
	status_label.add_theme_constant_override(&"outline_size", 2)
	status_label.position = Vector2(-6, 27)
	status_label.size = Vector2(42, 11)
	status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(status_label)

	EventBus.player_tactics_changed.connect(_on_status)
	EventBus.level_completed.connect(_on_ended)
	EventBus.level_failed.connect(_on_ended)
	EventBus.player_downed.connect(_on_downed)
	EventBus.vigor_changed.connect(_on_vigor)
	hide()


func _make_style(bg: Color, border: Color, border_w: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(13)
	return s


func _on_pressed() -> void:
	if button.disabled or _ended or _downed or get_tree().paused:
		return
	UiKit.tap_sound()
	Haptics.play(&"light")
	ControlsConfig.emit_dash_requested()


func _on_status(value: Dictionary) -> void:
	if not value.has("dash_total"):
		return
	var phase: StringName = value.get("phase", &"unavailable")
	if phase == &"unavailable":
		hide()
		return
	_seen_player = true
	dash_left = maxf(0.0, float(value.get("dash_left", 0.0)))
	dash_total = maxf(0.1, float(value.get("dash_total", 2.2)))
	dash_active = bool(value.get("dash_active", false))
	_refresh()


func _refresh() -> void:
	visible = _seen_player and not _ended and not _downed
	var ready := dash_left <= 0.01 and not dash_active
	button.disabled = not ready or _ended or _downed
	if dash_active:
		status_label.text = tr("UI_DASH_ACTIVE")
		status_label.add_theme_color_override(&"font_color", ACTIVE_COLOR)
	elif ready:
		status_label.text = tr("UI_DASH_READY")
		status_label.add_theme_color_override(&"font_color", Color("fff1cc"))
	else:
		status_label.text = "%.1fs" % (ceilf(dash_left * 10.0) / 10.0)
		status_label.add_theme_color_override(&"font_color", Color("c9dbd3"))
	button.queue_redraw()


func _on_ended(_id: StringName) -> void:
	_ended = true
	hide()


func _on_downed() -> void:
	_downed = true
	hide()


func _on_vigor(current: int, _maximum: int) -> void:
	if current > 0 and _downed:
		_downed = false
	if _seen_player:
		_refresh()


func resume_after_revive() -> void:
	_ended = false
	_downed = false
	EventBus.player_combat_status_requested.emit()


func _on_button_draw() -> void:
	var center := button.size * 0.5
	var ready := dash_left <= 0.01 and not dash_active
	var glyph_col := ACTIVE_COLOR if dash_active else (Color("ffe9ad") if ready else COOLDOWN_COLOR)
	for dx: float in [-3.5, 1.5]:
		var pts := PackedVector2Array([
			center + Vector2(dx - 2.0, -4.5),
			center + Vector2(dx + 2.5, 0.0),
			center + Vector2(dx - 2.0, 4.5),
		])
		button.draw_polyline(pts, glyph_col, 1.8, true)
	var ratio := 1.0 if ready else clampf(1.0 - dash_left / dash_total, 0.0, 1.0)
	if ratio > 0.02:
		var arc_col := ACTIVE_COLOR if dash_active else (READY_COLOR if ready else Color("d8b263"))
		button.draw_arc(center, 11.8, -PI * 0.5, -PI * 0.5 + TAU * ratio, 24, arc_col, 1.5, true)
