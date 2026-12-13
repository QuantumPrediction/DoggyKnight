class_name VineLash
extends Node2D
## v2.6 綠騎士的藤鞭:沿著預警線很快地甩出去(extend_time 秒)、停一下,再縮回淡出。
## 只是畫面;打中的判定在 GreenKnightBoss._lash()(和預警線同一個範圍)。在群組 combat_fx。

var _sprig := BestiaryArt.subject("relics", &"sprig")

var direction: Vector2 = Vector2.RIGHT
var length: float = 100.0
var width: float = 10.0
var extend_time: float = 0.1
var hold_time: float = 0.12
var fade_time: float = 0.25

var _age: float = 0.0
var driven_by_boss := false
var _snagged := false


static func lash(host: Node, from: Vector2, dir: Vector2, p_length: float, p_width: float) -> VineLash:
	if host == null or not host.is_inside_tree():
		return null
	var vine := VineLash.new()
	vine.direction = dir.normalized()
	vine.length = p_length
	vine.width = p_width
	CombatFx.layer_for(host).add_child(vine)
	vine.global_position = from
	return vine


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_to_group(&"combat_fx")
	z_index = 1


func snag_tip() -> void:
	_snagged = true
	driven_by_boss = true
	queue_redraw()


func set_unfurled(fraction: float) -> void:
	_age = clampf(fraction, 0.0, 1.0) * extend_time
	driven_by_boss = fraction < 1.0
	queue_redraw()


func _process(delta: float) -> void:
	if driven_by_boss:
		return
	_age += delta * CombatFx.time_scale
	if _age >= extend_time + hold_time + fade_time:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	if _snagged:
		# The remaining snag has no hitbox. Remove the long striking silhouette.
		draw_set_transform(direction * length, direction.angle())
		draw_arc(Vector2(-6, 0), 4.5, -0.4, TAU - 1.0, 15, Color("514234"), 2.0, true)
		draw_texture_rect(_sprig, Rect2(-16, -6, 18, 12), false)
		draw_set_transform(Vector2.ZERO)
		return
	var unfurl := clampf(_age / maxf(extend_time, 0.001), 0.0, 1.0)
	var retract := smoothstep(0.0, maxf(fade_time, 0.001), _age - extend_time - hold_time)
	var reach := length * unfurl * (1.0 - retract)
	if reach <= 0.1:
		return
	var sections := maxi(1, ceili(length / 19.0))
	var segment := length / sections
	var fade := 1.0 - retract
	draw_set_transform(Vector2.ZERO, direction.angle(), Vector2.ONE)
	var stem := PackedVector2Array()
	var steps := maxi(2, ceili(reach / 5.0))
	for i in steps + 1:
		var x := reach * float(i) / steps
		stem.append(Vector2(x, sin(x * 0.11 - _age * 11.0) * width * 0.14))
	draw_polyline(stem, Color(Color("313521"), fade), width * 0.48, true)
	draw_polyline(stem, Color(Color("788343"), fade), width * 0.26, true)
	for i in sections:
		var x := i*segment
		var span := minf(segment, reach - x)
		if span <= 0.0:
			break
		var wave := sin(float(i)*0.9 - _age*12.0) * width*0.1
		var y := -width*0.55 + wave
		var rect := Rect2(x, y, span + minf(0.7, reach-x-span), width)
		var source := Rect2(2.0, 21.0, 122.0*span/segment, 82.0)
		draw_texture_rect_region(_sprig, rect, source, Color(1,1,1,fade))
	var tip := stem[-1]
	var barb := PackedVector2Array([tip, tip - Vector2(minf(reach, 4.5), width*0.34), tip - Vector2(minf(reach, 2.5), 0.0)])
	if reach > 2.0:
		draw_colored_polygon(barb, Color(Color("d8ba71"), fade))
	draw_set_transform(Vector2.ZERO)
