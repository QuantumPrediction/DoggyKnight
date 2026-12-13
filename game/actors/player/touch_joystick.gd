class_name TouchJoystick
extends Node2D
## 浮動虛擬搖桿(A1)。放在 CanvasLayer 之下,所以畫在螢幕座標。
##
## - 按住任意位置 → 搖桿在手指下出現;拖曳 → 移動方向;放手 → 角色立刻停下，底座短暫淡出。
## - 只認第一根手指:搖桿使用中時,其他手指按下或放開都不影響。
## - 手指拉出底座時,底座跟著手指走(轉向不必把手指拉回來)。
## - 在群組 "ui_touch_blocker" 的可見 Control 範圍內「開始」的觸控一律不理會
##   (必殺技按鈕、暫停按鈕等)。觸控座標與 Control 的全域範圍都是畫面座標。
## - 遊戲暫停或失去焦點時自動放開,避免恢復後角色自己走。

const BLOCKER_GROUP: StringName = &"ui_touch_blocker"
const Art = preload("res://ui/illustrated/fieldcraft_art.gd")
const RELEASE_TIME := 0.12
var _afterglow := 0.0

var radius: float = 18.0
var deadzone: float = 2.5
var full_speed_ratio: float = 0.85
var follow: bool = true
var enabled: bool = true:
	set(value):
		enabled = value
		if not value:
			release()

const DOUBLE_TAP_MAX_MSEC: int = 280
const DOUBLE_TAP_MAX_DIST: float = 24.0
var _index: int = -1
var _origin: Vector2 = Vector2.ZERO
var _current: Vector2 = Vector2.ZERO
var _last_tap_msec: int = 0
var _last_tap_pos: Vector2 = Vector2.ZERO
var _press_dragged: bool = false
var _press_msec := 0
var _press_pos := Vector2.ZERO


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	set_process(false)

func configure(tuning: PlayerTuning) -> void:
	radius = tuning.joystick_radius
	deadzone = tuning.joystick_deadzone
	full_speed_ratio = tuning.joystick_full_speed_ratio
	follow = tuning.joystick_follow


## 拖距決定移速。外圈提前到達全速，拇指不用一直壓在底座最外緣。
func get_vector() -> Vector2:
	if _index < 0:
		return Vector2.ZERO
	var drag := _current - _origin
	var distance := drag.length()
	if distance <= deadzone:
		return Vector2.ZERO
	var full_speed_distance := radius * full_speed_ratio
	if distance >= full_speed_distance:
		return drag.normalized()
	var strength := inverse_lerp(deadzone, full_speed_distance, distance)
	return drag.normalized() * strength


func aim_travel() -> Vector2:
	return ((_current - _origin) / maxf(radius, 1.0)).limit_length() if is_active() else Vector2.ZERO


func is_active() -> bool:
	return _index >= 0


func get_touch_index() -> int:
	return _index


func release(linger: bool = false) -> void:
	if not linger:
		_last_tap_msec = 0
	_afterglow = RELEASE_TIME if linger and _index >= 0 else 0.0
	_index = -1
	set_process(_afterglow > 0.0)
	queue_redraw()

func _process(delta: float) -> void:
	_afterglow = maxf(0.0, _afterglow - delta)
	if _afterglow <= 0:
		set_process(false)
	queue_redraw()

## 這個畫面座標是否在擋住搖桿的介面元件之內。
static func is_blocked(tree: SceneTree, screen_pos: Vector2) -> bool:
	for node in tree.get_nodes_in_group(BLOCKER_GROUP):
		var control := node as Control
		if control != null and control.is_visible_in_tree() and control.get_global_rect().has_point(screen_pos):
			return true
	return false


# A drag can end over a HUD control. Deliver the owning finger's motion and release
# before GUI dispatch; other fingers still reach the dash and ultimate buttons.
func _input(event: InputEvent) -> void:
	if _index < 0:
		return
	if (event is InputEventScreenDrag and event.index == _index) or (event is InputEventScreenTouch and event.index == _index and (not event.pressed or event.canceled)):
		handle_input(event)
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	handle_input(event)


## 處理一個觸控事件(測試可直接呼叫)。
func handle_input(event: InputEvent) -> void:
	if not enabled:
		return
	var touch := event as InputEventScreenTouch
	if touch != null:
		if touch.pressed and not touch.canceled:
			if _index >= 0:
				return
			if is_inside_tree() and is_blocked(get_tree(), touch.position):
				return
			_afterglow = 0.0
			set_process(false)
			_index = touch.index
			_press_msec = Time.get_ticks_msec()
			_press_pos = touch.position
			_origin = touch.position
			_current = touch.position
			_press_dragged = false
			queue_redraw()
		elif touch.index == _index:
			var now_ms := Time.get_ticks_msec()
			var was_tap := not touch.canceled and not _press_dragged and now_ms - _press_msec <= DOUBLE_TAP_MAX_MSEC and touch.position.distance_to(_press_pos) <= deadzone * 2.0
			release(not touch.canceled)
			if was_tap and ControlsConfig.is_double_tap_ult():
				if _last_tap_msec > 0 and (now_ms - _last_tap_msec) <= DOUBLE_TAP_MAX_MSEC and touch.position.distance_to(_last_tap_pos) <= DOUBLE_TAP_MAX_DIST:
					_last_tap_msec = 0
					EventBus.ultimate_requested.emit()
				else:
					_last_tap_msec = now_ms
					_last_tap_pos = touch.position
			else:
				_last_tap_msec = 0
		return
	var drag := event as InputEventScreenDrag
	if drag != null and drag.index == _index:
		_current = drag.position
		var offset := _current - _origin
		if offset.length() > deadzone * 1.5:
			_press_dragged = true
		if follow and offset.length() > radius:
			_origin = _current - offset.normalized() * radius
		queue_redraw()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_PAUSED, NOTIFICATION_UNPAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			release()


func _draw() -> void:
	if _index < 0 and _afterglow <= 0.0:
		return
	var opacity := 1.0 if _index >= 0 else _afterglow / RELEASE_TIME
	var offset := (_current - _origin).limit_length(radius)
	var knob := _origin + offset * opacity
	var angle := offset.angle()
	var strength := get_vector().length()
	var r := maxf(2.0, radius)
	draw_circle(_origin, r - 1, Color(0.06, 0.12, 0.11, opacity * 0.50), true, -1.0, true)
	draw_texture_rect(Art.mark(Art.COMPASS), Rect2(_origin - Vector2.ONE * r, Vector2.ONE * (2 * r)), false, Color(Color.WHITE, opacity * 0.94))
	if strength > 0.0:
		draw_line(_origin, knob, Color(Color("312a25"), opacity), 2.1, true)
		draw_line(_origin, knob, Color(Color("ead19b"), opacity), 0.8, true)
		var reach := 0.25 + strength * 0.24
		draw_arc(_origin, r - 2, angle - reach, angle + reach, 12, Color(Color("ffe69d"), opacity), 1.5 if strength >= 0.99 else 0.85, true)
	var cap_radius := r * 0.47
	draw_texture_rect(Art.mark(Art.THUMB), Rect2(knob - Vector2.ONE * cap_radius, Vector2.ONE * (2 * cap_radius)), false, Color(Color.WHITE, opacity))
