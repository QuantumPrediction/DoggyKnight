class_name BoltLineFx
extends Node2D
## 水母女皇雷鏈的樣子(程式畫的):一道沿直線的電光,亮一下就收掉。
## 只是畫面;打中的判定在 JellyfishQueenBoss(和預警線同一個範圍)。放在特效層,在群組 combat_fx。

const CORE := Color(1.0, 0.97, 0.75)

var direction: Vector2 = Vector2.RIGHT
var length: float = 100.0
var glow: Color = Color(0.6, 0.9, 1.0)
var lifetime: float = 0.3

var _age: float = 0.0
var _points: PackedVector2Array = PackedVector2Array()


static func strike(host: Node, from: Vector2, dir: Vector2, p_length: float, p_glow: Color) -> BoltLineFx:
	if host == null or not host.is_inside_tree():
		return null
	var fx := BoltLineFx.new()
	fx.direction = dir.normalized()
	fx.length = p_length
	fx.glow = p_glow
	CombatFx.layer_for(host).add_child(fx)
	fx.global_position = from
	return fx


func _ready() -> void:
	add_to_group(&"combat_fx")
	var rng := RandomNumberGenerator.new()
	rng.seed = randi()
	var steps := maxi(3, int(length / 9.0))
	var side := direction.orthogonal()
	for i in steps + 1:
		var t := float(i) / float(steps)
		var wobble := 0.0 if i == 0 or i == steps else rng.randf_range(-3.0, 3.0)
		_points.append(direction * length * t + side * wobble)


func _process(delta: float) -> void:
	_age += delta * CombatFx.time_scale
	if _age >= lifetime:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t := clampf(_age / maxf(lifetime, 0.001), 0.0, 1.0)
	var alpha := 1.0 - smoothstep(0.25, 1.0, t)
	draw_polyline(_points, Color(glow, 0.35 * alpha), 6.0, true)
	draw_polyline(_points, Color(glow, 0.7 * alpha), 2.6, true)
	draw_polyline(_points, Color(CORE, alpha), 1.0, true)
