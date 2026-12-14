class_name SwingTrail
extends Node2D
## 揮劍拖尾(AP3):以金毛為中心的弧形光帶,在 sweep_time 內由一端掃到另一端,尾巴漸漸變淡。
## clockwise 決定由上往下還是由下往上揮(金毛會上下交替)。用 1 像素的線畫,保持像素風。

const GROUP: StringName = &"combat_fx"
const SEGMENTS := 14

var facing_angle: float = 0.0
var arc: float = deg_to_rad(150.0)
var inner_radius: float = 8.0
var outer_radius: float = 26.0
var clockwise: bool = true
var color: Color = Color(1.0, 0.97, 0.85)
var sweep_time: float = 0.13
var fade_time: float = 0.12

var _age: float = 0.0
var _vfx_sheet: Texture2D


func _ready() -> void:
	add_to_group(GROUP)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	# Trails expire between swings. Keep the shared art on the arena FX layer
	# so another strike can reuse it without extending its life past the room.
	_vfx_sheet = FlagshipArt.retain_for(get_parent() as CanvasItem, FlagshipArt.COMBAT_VFX_PATH)


func _process(delta: float) -> void:
	_age += delta * CombatFx.time_scale
	if _age >= sweep_time + fade_time:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var head := clampf(_age / maxf(sweep_time, 0.001), 0.0, 1.0)
	var fade := clampf((_age - sweep_time) / maxf(fade_time, 0.001), 0.0, 1.0)
	var alpha_scale := (1.0 - fade) * (0.65 if ControlsConfig.reduce_flashes() else 1.0)
	if alpha_scale <= 0.01 or head <= 0.02:
		return
	var start := facing_angle - arc * 0.5
	var direction := 1.0 if clockwise else -1.0
	if not clockwise:
		start = facing_angle + arc * 0.5
	# Tapered painted crescent ribbon fill (outer rim -> inner wake)
	var outer_pts := PackedVector2Array()
	var inner_pts := PackedVector2Array()
	var rim_pts := PackedVector2Array()
	var rim_cols := PackedColorArray()
	var warm_tint := color.lerp(Color("ffbe55"), 0.42)
	for i in SEGMENTS + 1:
		var u := float(i) / float(SEGMENTS) * head
		var a := start + direction * arc * u
		var along := u / maxf(head, 0.001)
		var dir_v := Vector2.from_angle(a)
		var r_out := outer_radius + sin(along * PI) * 1.8
		var r_in := lerpf(outer_radius - 1.5, inner_radius, pow(along, 0.72))
		outer_pts.append(dir_v * r_out)
		inner_pts.append(dir_v * r_in)
		rim_pts.append(dir_v * r_out)
		rim_cols.append(Color(color.lightened(0.25), color.a * along * along * alpha_scale))
	var poly := PackedVector2Array()
	for p in outer_pts:
		poly.append(p)
	for i in range(inner_pts.size() - 1, -1, -1):
		poly.append(inner_pts[i])
	if poly.size() >= 3:
		draw_colored_polygon(poly, Color(warm_tint, 0.34 * alpha_scale))
	if _vfx_sheet != null:
		var diam := outer_radius * 2.15
		draw_set_transform(Vector2.ZERO, facing_angle, Vector2(1.0, 1.0 if clockwise else -1.0))
		draw_texture_rect_region(_vfx_sheet, Rect2(-diam * 0.5, -diam * 0.5, diam, diam), FlagshipArt.combat_vfx_region("slash"), Color(color.lightened(0.15), 0.72 * alpha_scale * head))
		draw_set_transform(Vector2.ZERO)
	if rim_pts.size() >= 2:
		draw_polyline(rim_pts, Color(warm_tint, 0.55 * alpha_scale), 3.6, true)
		draw_polyline_colors(rim_pts, rim_cols, 1.8, true)
	# Bright leading-edge sparkle motes
	var tip_angle := start + direction * arc * head
	var tip := Vector2.from_angle(tip_angle) * (outer_radius + 0.8)
	draw_circle(tip, 2.4 * (1.0 - fade * 0.6), Color(1.0, 0.98, 0.86, 0.9 * alpha_scale), true, -1.0, true)
	if not ControlsConfig.reduce_flashes():
		var mid_tip := Vector2.from_angle(tip_angle - direction * 0.16) * (outer_radius - 3.0)
		draw_circle(mid_tip, 1.4, Color(1.0, 0.86, 0.48, 0.75 * alpha_scale), true, -1.0, true)
