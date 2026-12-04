class_name ZapFx
extends Node2D
## v2.7 電電水母放電的樣子(程式畫的):電枝從中心展開，沿同一道紋理收光。
## 只是畫面;打中的判定在 JellyfishEnemy(和預警圈同一個範圍)。放在特效層,在群組 combat_fx。

const BOLT := Color(1.0, 0.95, 0.5)
const GLOW := Color(0.6, 0.9, 1.0)

var radius: float = 22.0
var lifetime: float = 0.28
var bolts: int = 7

var _age: float = 0.0
var _branches: Array[PackedVector2Array] = []
var _star := BestiaryArt.subject("relics", &"moonstar")


static func zap(host: Node, at: Vector2, p_radius: float) -> ZapFx:
	if host == null or not host.is_inside_tree():
		return null
	var fx := ZapFx.new()
	fx.radius = p_radius
	CombatFx.layer_for(host).add_child(fx)
	fx.global_position = at
	return fx


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_to_group(&"combat_fx")
	var rng := RandomNumberGenerator.new()
	rng.seed = randi()
	for i in bolts:
		var axis := Vector2.from_angle(TAU * float(i) / bolts + rng.randf_range(-0.22, 0.22))
		var points := PackedVector2Array([Vector2.ZERO])
		for j in range(1,5):
			var step := j*0.25
			points.append(axis*radius*step + axis.orthogonal()*rng.randf_range(-2.4,2.4)*(1.0-step))
		_branches.append(points)


func _process(delta: float) -> void:
	_age += delta * CombatFx.time_scale
	if _age >= lifetime:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t := clampf(_age / maxf(lifetime, 0.001),0.0,1.0)
	var alpha := 1.0 - smoothstep(0.30,1.0,t)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * lerpf(0.48,1.0,smoothstep(0.0,0.35,t)))
	for points in _branches:
		draw_polyline(points, Color(GLOW,0.46*alpha),2.4,true)
		draw_polyline(points, Color(BOLT,alpha),0.8,true)
	var side := Vector2.ONE * radius * (0.85 - 0.35*t)
	draw_texture_rect(_star,Rect2(-side*0.5,side),false,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)
