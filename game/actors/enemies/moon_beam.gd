class_name MoonBeam
extends Node2D
## v2.6 摩根娜第三階段的旋轉月光束:從摩根娜身上射出的一道月光,
## 由 MorganaBoss 每格更新方向(direction)與長度(length)。只是畫面;打中的判定在 MorganaBoss
## (和畫出來的光束同寬)。放在特效層(在角色之上,最顯眼)。在群組 combat_fx。

var _star := BestiaryArt.subject("relics", &"moonstar")

var direction: Vector2 = Vector2.RIGHT
var length: float = 200.0
var width: float = 10.0
var fade_in: float = 0.1

var _age: float = 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_to_group(&"combat_fx")


func _process(delta: float) -> void:
	_age += delta * CombatFx.time_scale
	queue_redraw()


func _draw() -> void:
	if length <= 0 or width <= 0:
		return
	var k := smoothstep(0.0, maxf(fade_in, 0.001), _age)
	var half_width := width * 0.5
	draw_set_transform(Vector2.ZERO, direction.angle(), Vector2.ONE)
	var rim := Color(Color("a99bdb"), 0.55*k)
	draw_rect(Rect2(0,-half_width,length,width), rim)
	draw_line(Vector2.ZERO, Vector2(length,0), Color(Color("fff1d9"),0.86*k), width*0.31, true)
	for side: float in [-1.0, 1.0]:
		var points := PackedVector2Array()
		var count := maxi(2, ceili(length / 6.0))
		for i in count+1:
			var x := length*float(i)/count
			points.append(Vector2(x, side*half_width*(0.62 + 0.18*sin(x*0.13 - _age*4.5))))
		draw_polyline(points, Color(Color("e8d6ff"),0.88*k), 0.8, true)
	for at: float in [0.0, length]:
		var size := Vector2.ONE * width * (2.0 if at == 0.0 else 1.45)
		draw_texture_rect(_star, Rect2(Vector2(at,0)-size*0.5,size), false, Color(1,1,1,k))
	draw_set_transform(Vector2.ZERO)
