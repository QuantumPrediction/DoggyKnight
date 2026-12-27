extends Node2D
## A single sword over a shrinking gold arc. The boss advances this clock so
## resting, hitstop, slow motion and background pauses never drift apart.
const INK := Color("291c29")
const GOLD := Color("ffce58")
const LIGHT := Color("fffcdb")
const JADE := Color("92ffe2")
@export var damage_cap_fraction: float
@export var confirm_seconds: float
var left := 0.0
var _duration := 0.0
var _confirm := 0.0
var _side := 1.0


func arm(seconds: float, center: Vector2) -> void:
	_side = -1.0 if center.x > Layout.ARENA_RECT.get_center().x else 1.0
	_duration = seconds
	left = seconds
	_confirm = 0.0
	show()
	queue_redraw()


func spend(amount: int, maximum: int) -> int:
	left = 0.0
	_confirm = confirm_seconds
	queue_redraw()
	return mini(amount, maxi(1, roundi(maximum * damage_cap_fraction)))


func clear() -> void:
	left = 0.0
	_confirm = 0.0
	hide()


func advance(delta: float, center: Vector2, radius: float) -> void:
	left = maxf(0.0, left - delta)
	_confirm = maxf(0.0, _confirm - delta)
	if left <= 0.0 and _confirm <= 0.0:
		hide()
		return
	# Keep the seal just outside the silhouette and inside the arena.
	var point := center + Vector2(_side * (radius + 5.0), radius * 0.8)
	position = (CombatMath.clamp_to_arena(point, 11.0) - center).round()
	queue_redraw()


func _draw() -> void:
	if _confirm > 0.0:
		var t := 1.0 - _confirm / confirm_seconds
		var reach := 4.0 if ControlsConfig.reduce_motion() else 4.0 + t * 6.0
		for i in 4:
			var ray := Vector2.from_angle(i * PI * 0.5 + 0.24)
			draw_line(ray * reach, ray * (reach + 5.0), Color(JADE, 1.0 - t), 1.8, true)
		draw_line(Vector2(-4, 1), Vector2(-1, 4), INK, 4, true)
		draw_line(Vector2(-1, 4), Vector2(5, -4), INK, 4, true)
		draw_line(Vector2(-4, 1), Vector2(-1, 4), JADE, 2, true)
		draw_line(Vector2(-1, 4), Vector2(5, -4), JADE, 2, true)
		return
	if left <= 0.0:
		return
	var fraction := left / _duration
	draw_circle(Vector2.ZERO, 9.4, Color(INK, 0.94), true, -1.0, true)
	draw_arc(Vector2.ZERO, 8.0, -PI * 0.5, TAU * fraction - PI * 0.5, 36, GOLD, 1.6, true)
	# Sword tip and guard read at the game's native 180-wide logical resolution.
	draw_colored_polygon(PackedVector2Array([Vector2(-3, 1), Vector2(2, -4), Vector2(5, -5),
		Vector2(4, -2), Vector2(-1, 3)]), LIGHT)
	draw_line(Vector2(-2, 2), Vector2(-4.5, 4.5), GOLD, 1.7, true)
	draw_line(Vector2(-4.5, -0.5), Vector2(0.5, 4.5), GOLD, 1.5, true)
	draw_line(Vector2(-3, -5), Vector2(-3, -1), JADE, 1.0, true)
	draw_line(Vector2(-5, -3), Vector2(-1, -3), JADE, 1.0, true)
