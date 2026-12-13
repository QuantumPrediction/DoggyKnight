class_name AchievementToast
extends Control
## Non-intrusive gilded storybook trophy toast displayed at the top safe margin
## whenever a Game Center achievement unlocks. Zero combat input interception.

const HOLD_SEC: float = 2.6
const CARD_WIDTH: float = 152.0
const CARD_HEIGHT: float = 30.0

var _panel: PanelContainer
var _badge: Control
var _heading: Label
var _title: Label
var _pts: Label
var _queue: Array[Dictionary] = []
var _tween: Tween
var _active: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(CARD_WIDTH, CARD_HEIGHT)

	_panel = PanelContainer.new()
	_panel.name = "ToastPanel"
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("132d2ae8")
	style.border_color = Color("e8bf68")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	_panel.add_theme_stylebox_override(&"panel", style)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel)

	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 5)
	_panel.add_child(row)

	_badge = Control.new()
	_badge.custom_minimum_size = Vector2(18, 18)
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.draw.connect(_draw_medal)
	row.add_child(_badge)

	var text_col := VBoxContainer.new()
	text_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override(&"separation", 0)
	row.add_child(text_col)

	_heading = UiKit.label(tr("UI_ACH_UNLOCKED"), &"LabelLight", HORIZONTAL_ALIGNMENT_LEFT)
	_heading.add_theme_font_size_override(&"font_size", 6)
	_heading.add_theme_color_override(&"font_color", Color("f4cc72"))
	text_col.add_child(_heading)

	_title = UiKit.label("", &"LabelLight", HORIZONTAL_ALIGNMENT_LEFT)
	_title.name = "ToastTitle"
	_title.add_theme_font_size_override(&"font_size", 8)
	_title.add_theme_color_override(&"font_color", Color("fff6df"))
	_title.clip_text = true
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text_col.add_child(_title)

	_pts = UiKit.label("", &"LabelLight", HORIZONTAL_ALIGNMENT_RIGHT)
	_pts.add_theme_font_size_override(&"font_size", 7)
	_pts.add_theme_color_override(&"font_color", Color("ffe28a"))
	row.add_child(_pts)

	visible = false


func enqueue(spec: Dictionary) -> void:
	if spec.is_empty():
		return
	_queue.append(spec)
	if not _active:
		_show_next()


func is_showing() -> bool:
	return _active and visible


func _show_next() -> void:
	if _queue.is_empty():
		_active = false
		visible = false
		return
	_active = true
	var spec: Dictionary = _queue.pop_front()
	_heading.text = "★ " + tr("UI_ACH_UNLOCKED")
	_title.text = tr(String(spec.get("title_key", "")))
	_pts.text = "+%d" % int(spec.get("pts", 0))
	var safe := SafeArea.get_safe_rect()
	var w := minf(CARD_WIDTH, safe.size.x - 10.0)
	size = Vector2(w, CARD_HEIGHT)
	var rest := Vector2(floorf(safe.get_center().x - w * 0.5), floorf(safe.position.y + 44.0))
	position = rest - Vector2(0, 10.0)
	modulate.a = 0.0
	visible = true
	_badge.queue_redraw()
	Sfx.play_fanfare(&"achievement")
	Haptics.play(&"achievement")
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_ignore_time_scale(true)
	_tween.tween_property(self, "position", rest, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(self, "modulate:a", 1.0, 0.18)
	_tween.tween_interval(HOLD_SEC)
	_tween.tween_property(self, "modulate:a", 0.0, 0.25)
	_tween.tween_callback(_show_next)


func _draw_medal() -> void:
	var c := _badge.size * 0.5
	_badge.draw_circle(c, 8.2, Color("204b44"), true, -1.0, true)
	_badge.draw_arc(c, 8.2, 0.0, TAU, 28, Color("f2cb6d"), 1.6, true)
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI * 0.5 + float(i) * PI * 0.2
		var r := 5.2 if i % 2 == 0 else 2.4
		pts.append(c + Vector2.from_angle(a) * r)
	_badge.draw_colored_polygon(pts, Color("ffe799"))
