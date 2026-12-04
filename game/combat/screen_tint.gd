class_name ScreenTint
extends Node2D
## World-space dimmer. An ultimate gathers a short ink stroke at the caster.
const GROUP: StringName = &"combat_fx"
const COVER := Rect2(-240, -260, 660, 840)
var color := Color(0, 0, 0, 0.5)
var duration := 0.8
var fade_in := 0.08
var fade_out := 0.3
var charge_role: StringName
var charge_at := Vector2.ZERO
var charge_facing := Vector2.RIGHT
var charge_seconds := 0.0
var _age := 0.0

func _ready() -> void:
	add_to_group(GROUP)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func _process(delta: float) -> void:
	_age += delta
	if _age >= duration:
		queue_free()
		return
	queue_redraw()

func strength() -> float:
	if _age < fade_in:
		return _age / maxf(fade_in, 0.001)
	return clampf((duration - _age) / maxf(fade_out, 0.001), 0.0, 1.0)

func _draw() -> void:
	draw_rect(COVER, Color(color, color.a * strength()))
	if charge_role == &"" or _age >= charge_seconds:
		return
	var t := clampf(_age / charge_seconds, 0.0, 1.0)
	var alpha := smoothstep(0.0, 0.19, t) * (1.0 - 0.35 * smoothstep(0.8, 1.0, t))
	var side := -1.0 if charge_facing.x < 0.0 else 1.0
	var at := charge_at + Vector2(side * 6, -8)
	var dim := Vector2(24, 24)
	var angle := 0.0
	match Characters.archetype(charge_role):
		&"knight":
			angle = (t - 1.0) * 1.2 * side
			dim *= lerpf(0.55, 1.12, t)
		&"mage":
			at += Vector2(side * 2.0, -7.0 * t)
			dim *= lerpf(0.35, 1.12, t)
		&"archer":
			angle = charge_facing.angle()
			at -= charge_facing * 9.0 * t
			dim = Vector2(24.0, 14.0) * lerpf(0.4, 1.0, t)
	draw_set_transform(at, angle)
	draw_texture_rect(UltimateArt.stroke(charge_role), Rect2(-dim * 0.5, dim), false, Color(Color.WHITE, alpha))
