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
var holding_turn := false
var aim_loadout: HeroClassData
var aim_point := Vector2.ZERO
var aim_reach := 0.0
var _age := 0.0

func _ready() -> void:
	add_to_group(GROUP)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func _process(delta: float) -> void:
	_age += delta * CombatFx.time_scale if aim_loadout != null else delta
	if _age >= duration:
		queue_free()
		return
	queue_redraw()

func strength() -> float:
	if _age < fade_in:
		return _age / maxf(fade_in, 0.001)
	return clampf((duration - _age) / maxf(fade_out, 0.001), 0.0, 1.0)

func cover_alpha() -> float:
	if ControlsConfig.reduce_flashes():
		# Suppress white impact washes. Keep a faint dark backing under the aim guide.
		return minf(color.a, 0.10) * strength() if color.get_luminance() < 0.1 else 0.0
	return color.a * strength()


func _draw() -> void:
	var opacity := cover_alpha()
	if opacity > 0.0:
		draw_rect(COVER, Color(color, opacity))
	if aim_loadout != null:
		_draw_cast_guide()
	if charge_role == &"" or (not holding_turn and _age >= charge_seconds):
		return
	var t := clampf(_age / charge_seconds, 0.0, 1.0)
	var alpha := smoothstep(0.0, 0.19, t) * (1.0 - 0.35 * smoothstep(0.8, 1.0, t))
	var side := -1.0 if charge_facing.x < 0.0 else 1.0
	var at := charge_at + Vector2(side * 6, -8)
	var dim := Vector2(24, 24)
	var angle := 0.0
	if ControlsConfig.reduce_flashes():
		dim = Vector2(18, 18)
		alpha = 0.85
	else:
		match charge_role:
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
			&"shield_warden":
				at.y -= 5.0 * t
				dim *= Vector2(lerpf(0.35, 1.0, t), 1.0)
			&"storm_weaver":
				at += Vector2(-side * 5.0, -10.0 * t)
				angle = -side * (1.0 - t) * 0.65
			&"dawn_knight":
				at.y += 7.0 * (1.0 - t)
				angle = side * lerpf(-0.45, 0.18, t)
			&"lancelot_shiba":
				angle = charge_facing.angle()
				at -= charge_facing * (3.0 + 6.0 * t)
			&"tristan_corgi":
				at += Vector2(side * sin(t * PI) * 6.0, -4.0 * t)
	draw_set_transform(at, angle)
	draw_texture_rect(UltimateArt.seal(charge_role), Rect2(-dim * 0.5, dim), false, Color(Color.WHITE, alpha))


func _draw_cast_guide() -> void:
	var ink := Color("172d42bf")
	var light := Color("d1f5ebdd")
	if aim_loadout.id == &"archer":
		for i in aim_loadout.ultimate_projectiles:
			var dir := charge_facing.rotated(aim_loadout.ultimate_arrow_angle(i))
			var start := charge_at + dir * 15.0
			var end := charge_at + dir * aim_reach
			draw_dashed_line(start, end, ink, 1.5, 5.0, true, true)
			draw_dashed_line(start, end, light, 0.65, 5.0, true, true)
		return
	for quadrant in 4:
		var angle := quadrant * PI * 0.5
		draw_arc(aim_point, aim_loadout.ultimate_radius, angle - 0.51, angle + 0.51, 18, ink, 2.1, true)
		draw_arc(aim_point, aim_loadout.ultimate_radius, angle - 0.51, angle + 0.51, 18, light, 0.85, true)
