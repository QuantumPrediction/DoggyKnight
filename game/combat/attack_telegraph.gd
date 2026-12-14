class_name AttackTelegraph
extends Node2D
## 攻擊預警(DEV_PLAN 4.9:預警圈與預警線由 A 線用程式畫;AP7:脈動的地面圖案)。
##
## 紅色半透明的地面圖案:外框表示攻擊範圍,裡面的顏色隨 progress(0 至 1)填滿,填滿就是即將命中。
## - 整個圖案一直在「呼吸」(脈動),越接近命中脈動越快;
## - 圓圈:外框是轉動的虛線,還有一圈圈往中心收的波紋;扇形:波紋由攻擊者往外推;
##   直線:箭頭沿著衝鋒方向流動;
## - 接近命中時邊緣漸亮、暖色加深,告訴玩家「現在要閃」。
## 掛在攻擊者身上(z_index -1:畫在角色腳下)。預警永遠是畫面上最顯眼的危險訊號,
## 其他特效放在地面層之下或很快消失,不會蓋住它。

const Art = preload("res://ui/illustrated/fieldcraft_art.gd")
const INK := Color("422623cc")

enum Shape { CIRCLE, SECTOR, LINE }

const DANGER := Color(1.0, 0.2, 0.16)
const DUST := Color(0.93, 0.85, 0.7)
const MAGIC := Color(0.72, 0.42, 1.0)
const FLASH_FROM := 0.82                  ## progress 超過這個值即為即將命中狀態
const HOT := Color(1.0, 0.85, 0.55)       ## 快命中時混進去的亮色

var shape: Shape = Shape.CIRCLE
var radius: float = 16.0
var direction: Vector2 = Vector2.RIGHT
var half_angle: float = PI / 3.0
var length: float = 40.0
var width: float = 12.0
var color: Color = DANGER
## Arrival/summon rings share the renderer but are not damage warnings.
## This annotation is only for presentation; it never changes AI or hit tests.
var damage_warning: bool = true
## Archer-only cue: open moving chevrons while tracking; fixed end brackets at lock.
var show_aim_lock: bool = false
var aim_locked: bool = false
var progress: float = 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		queue_redraw()

var _time: float = 0.0


static func make_circle(r: float, tint: Color = DANGER) -> AttackTelegraph:
	var t := AttackTelegraph.new()
	t.shape = Shape.CIRCLE
	t.radius = r
	t.color = tint
	return t


static func make_arrival_circle(r: float, tint: Color = MAGIC) -> AttackTelegraph:
	var t := make_circle(r, tint)
	t.damage_warning = false
	return t


static func make_sector(r: float, dir: Vector2, half: float) -> AttackTelegraph:
	var t := AttackTelegraph.new()
	t.shape = Shape.SECTOR
	t.radius = r
	t.direction = dir.normalized()
	t.half_angle = half
	return t


static func make_line(dir: Vector2, line_length: float, w: float) -> AttackTelegraph:
	var t := AttackTelegraph.new()
	t.shape = Shape.LINE
	t.direction = dir.normalized()
	t.length = line_length
	t.width = w
	return t


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	z_index = -1
	add_to_group(&"combat_fx")
	add_to_group(WarningFrame.GROUP)
	if damage_warning:
		add_to_group(&"attack_warnings")


func contribute_warning(frame: WarningFrame) -> void:
	if frame.count >= WarningFrame.LIMIT or not is_visible_in_tree() or get_viewport() != frame.viewport:
		return
	var view := frame.screen * get_global_transform_with_canvas()
	var unit := view.x.length()
	var axis := view.basis_xform(direction).normalized()
	var line := shape == Shape.LINE
	var angle := cos(half_angle) if shape == Shape.SECTOR else -1.0
	frame.append(Vector4(view.origin.x, view.origin.y, axis.x, axis.y),
			Vector4((length if line else radius) * unit, width * 0.5 * unit if line else 0.0, angle, 2.0 * unit))


func _process(delta: float) -> void:
	# 脈動越接近命中越快(每秒 3 → 9 次)。
	_time += delta * lerpf(3.0, 9.0, progress)
	queue_redraw()


## 目前的脈動(0 至 1)。
func pulse() -> float:
	return 0.5 + 0.5 * sin(_time * TAU)


func is_hot() -> bool:
	return progress >= FLASH_FROM


## Use the rendered wedge itself, including its straight side edges and polygonal
## arc. A body entirely outside this warning cannot be hit by a marked sweep.
func intersects_sector_body(at: Vector2, body_radius: float) -> bool:
	if shape != Shape.SECTOR:
		return false
	var polygon := _sector_points(radius)
	for i in polygon.size():
		polygon[i] = global_transform * polygon[i]
	if Geometry2D.is_point_in_polygon(at, polygon):
		return true
	var radius_squared := maxf(0.0, body_radius) ** 2
	for i in polygon.size():
		var closest := Geometry2D.get_closest_point_to_segment(at, polygon[i], polygon[(i + 1) % polygon.size()])
		if at.distance_squared_to(closest) <= radius_squared:
			return true
	return false


## Read-only proximity cue. Sector uses the actual hit polygon; circle/line
## padding is conservative under non-uniform scale, not an impact prediction.
func overlaps_body(at: Vector2, body_radius: float) -> bool:
	if shape == Shape.SECTOR:
		return intersects_sector_body(at, body_radius)
	var point := to_local(at)
	var scale_floor := maxf(0.001, minf(global_scale.abs().x, global_scale.abs().y))
	var padding := maxf(0.0, body_radius) / scale_floor
	if shape == Shape.CIRCLE:
		return point.length() <= radius + padding
	var along := point.dot(direction)
	var side := point.dot(direction.orthogonal())
	return along >= -padding and along <= length + padding and absf(side) <= width * 0.5 + padding


## x: overlapping visible damage marks; y: marks whose aim is not tracking.
## No marks means only "no visible warning here", never "safe to attack".
static func warning_counts(tree: SceneTree, at: Vector2, body_radius: float) -> Vector2i:
	var counts := Vector2i.ZERO
	if tree == null:
		return counts
	for node in tree.get_nodes_in_group(&"attack_warnings"):
		var mark := node as AttackTelegraph
		if mark == null or not mark.is_visible_damage_warning():
			continue
		if mark.overlaps_body(at, body_radius):
			counts.x += 1
			if not mark.show_aim_lock or mark.aim_locked:
				counts.y += 1
	return counts


func is_visible_damage_warning() -> bool:
	return damage_warning and not is_queued_for_deletion() and is_visible_in_tree() and modulate.a > 0.0 and self_modulate.a > 0.0 and absf(global_transform.determinant()) >= 0.000001


var _cb_active: bool = false


func _draw() -> void:
	if shape == Shape.CIRCLE and not damage_warning:
		_draw_arrival()
		return
	_cb_active = ControlsConfig.colorblind_safe()
	var heat := smoothstep(0.62, 1.0, progress)
	var active_color := Color("f09a1e") if _cb_active and color == DANGER else color
	var base := active_color.lerp(Color("ffe875") if _cb_active else Color("ff9653"), heat * 0.46)
	var area := Color(base, 0.16 + heat * 0.08)
	var fill := Color(base, 0.25 + progress * 0.18)
	var edge := Color(base.lerp(Color("fff7cc") if _cb_active else Color("ffdb91"), 0.40 + heat * 0.50), 0.98)
	var ripple := Color(edge, 0.42 + 0.20 * progress)
	match shape:
		Shape.CIRCLE:
			_draw_circle(area, fill, edge, ripple)
		Shape.SECTOR:
			_draw_sector(area, fill, edge, ripple)
		Shape.LINE:
			_draw_line(area, fill, edge, ripple)


func _draw_arrival() -> void:
	var r := maxf(1.0, radius)
	var outer := Color("9ac9bc")
	draw_circle(Vector2.ZERO, r, Color(outer, 0.12), true, -1, true)
	draw_arc(Vector2.ZERO, r, 0, TAU, 52, Color("304942"), 1.8, true)
	draw_arc(Vector2.ZERO, r, 0, TAU, 52, outer, 0.8, true)
	for i in 4:
		var a := float(i) * PI * 0.5 + PI * 0.25
		var point := Vector2.from_angle(a) * (r - 2)
		draw_circle(point, 1.1, Color("ffdf9f"), true, -1, true)
	draw_arc(Vector2.ZERO, maxf(1, r * (0.25 + 0.67 * progress)), 0, TAU, 40, Color(outer, 0.7), 0.8, true)

func _draw_circle(area: Color, fill: Color, edge: Color, ripple: Color) -> void:
	draw_circle(Vector2.ZERO, radius, area)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, maxi(24, int(radius * 1.2)), INK, 2.3, true)
	if progress > 0.0:
		draw_circle(Vector2.ZERO, radius * progress, fill)
	if _cb_active and radius >= 6.0:
		var step := maxf(5.0, radius * 0.38)
		var d := -radius + step * 0.5
		while d < radius:
			var span := sqrt(maxf(0.0, radius * radius - d * d))
			var p1 := Vector2(d, -span).rotated(PI * 0.25)
			var p2 := Vector2(d, span).rotated(PI * 0.25)
			draw_line(p1, p2, Color(edge, 0.36), 1.0, true)
			d += step
	# 往中心收的波紋(像在聚力)。
	var wave := 1.0 - fmod(_time * 0.5, 1.0)
	if radius * wave > radius * progress + 1.0:
		draw_arc(Vector2.ZERO, radius * wave, 0.0, TAU, maxi(12, int(radius)), Color(ripple, ripple.a * wave), 1.0)
	# 外框:實線 + 外面一圈轉動的虛線。
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, maxi(16, int(radius * 1.2)), edge, 1.2 if _cb_active else 1.0)
	var stamp := minf(radius * 0.76, 14)
	draw_texture_rect(Art.threat(0), Rect2(-Vector2.ONE * stamp * 0.5, Vector2.ONE * stamp), false)
	var dashes := clampi(int(radius / 3.0), 6, 18)
	var spin := _time * 0.35
	for i in dashes:
		var a := spin + TAU * float(i) / float(dashes)
		draw_arc(Vector2.ZERO, radius + 2.0, a, a + TAU / float(dashes) * 0.45, 3, Color(edge, edge.a * 0.7), 1.0)


func _draw_sector(area: Color, fill: Color, edge: Color, ripple: Color) -> void:
	draw_colored_polygon(_sector_points(radius), area)
	if progress > 0.0:
		draw_colored_polygon(_sector_points(maxf(1.0, radius * progress)), fill)
	# 由攻擊者往外推的波紋。
	var base := direction.angle()
	for k in 2:
		var wave := fmod(_time * 0.6 + float(k) * 0.5, 1.0)
		var r := radius * wave
		if r > radius * progress:
			draw_arc(Vector2.ZERO, r, base - half_angle, base + half_angle, 8, Color(ripple, ripple.a * (1.0 - wave)), 1.0)
	if _cb_active:
		for ring_frac in [0.35, 0.65]:
			draw_arc(Vector2.ZERO, radius * ring_frac, base - half_angle, base + half_angle, 10, Color(edge, 0.48), 1.1, true)
	var outline := _sector_points(radius)
	outline.append(outline[0])
	draw_polyline(outline, INK, 2.3, true)
	draw_polyline(outline, edge, 1.1 if _cb_active else 0.9, true)
	var stamp := minf(radius * sin(half_angle) * 0.75, 13.0)
	draw_set_transform(direction * radius * 0.6, direction.angle())
	draw_texture_rect(Art.threat(1), Rect2(-Vector2.ONE * stamp * 0.5, Vector2.ONE * stamp), false)
	draw_set_transform(Vector2.ZERO)


func _draw_line(area: Color, fill: Color, edge: Color, ripple: Color) -> void:
	draw_set_transform(Vector2.ZERO, direction.angle())
	var half_w := width * 0.5
	if length <= 0.0 or width <= 0.0:
		draw_set_transform(Vector2.ZERO)
		return
	var corners := PackedVector2Array([Vector2(0,-half_w), Vector2(length,-half_w), Vector2(length,half_w), Vector2(0,half_w)])
	draw_polygon(corners, PackedColorArray([area, Color(area, area.a * 0.25), Color(area, area.a * 0.25), area]))
	if progress > 0.0:
		draw_rect(Rect2(0, -half_w, length * progress, width), fill)
	if _cb_active:
		var hatch := 6.0
		var hx := 0.0
		while hx < length:
			var x2 := minf(length, hx + half_w)
			draw_line(Vector2(hx, -half_w), Vector2(x2, half_w), Color(edge, 0.34), 1.0, true)
			hx += hatch
	# 沿著衝鋒方向流動的箭頭(>)。
	var spacing := maxf(8.0, width * 0.9)
	var shift := fmod(_time * spacing * 0.8, spacing)
	var arm := minf(half_w - 1.0, 4.0)
	var x := arm + shift
	while x < length - 2.0:
		var a := Color(ripple, ripple.a * clampf(1.0 - x / maxf(length, 1.0) * 0.5, 0.3, 1.0))
		draw_line(Vector2(x - arm, -arm), Vector2(x, 0), a, 1.3 if _cb_active else 1.0)
		draw_line(Vector2(x - arm, arm), Vector2(x, 0), a, 1.3 if _cb_active else 1.0)
		x += spacing
	draw_rect(Rect2(0, -half_w, length, width), INK, false, 2.1, true)
	draw_rect(Rect2(0, -half_w, length, width), edge, false, 1.1 if _cb_active else 0.85, true)
	var stamp := minf(length * 0.45, width * 1.45)
	draw_texture_rect(Art.threat(2), Rect2(length - stamp - 0.5, -stamp * 0.5, stamp, stamp), false)
	if show_aim_lock:
		var ink := Color("fff0c9")
		var end := minf(length, 20.0)
		if aim_locked:
			# Shape, not colour alone, identifies the lane that no longer tracks.
			for at: float in [2.0, maxf(2.0, length - 2.0)]:
				draw_line(Vector2(at, -half_w - 2), Vector2(at, half_w + 2), Color("302b32"), 3.0)
				draw_line(Vector2(at, -half_w - 2), Vector2(at, half_w + 2), ink, 1.0)
			draw_circle(Vector2(end, 0), 2.5, ink)
		else:
			var y := half_w + 2.0
			for sign_y: float in [-1.0, 1.0]:
				draw_polyline(PackedVector2Array([Vector2(end - 3, sign_y * y), Vector2(end, sign_y * (y + 3)), Vector2(end + 3, sign_y * y)]), ink, 1.0)
	draw_set_transform(Vector2.ZERO)


func _sector_points(r: float) -> PackedVector2Array:
	var points := PackedVector2Array([Vector2.ZERO])
	var base := direction.angle()
	var steps := 10
	for i in steps + 1:
		var a := base - half_angle + 2.0 * half_angle * float(i) / float(steps)
		points.append(Vector2.from_angle(a) * r)
	return points
