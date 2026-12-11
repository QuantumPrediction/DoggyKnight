extends AttackTelegraph
## Buds emerge along the locked lane. Twin leaves mark the returning lash.
var returning := false

func _draw_line(area: Color, fill: Color, edge: Color, ripple: Color) -> void:
	super(area, fill, edge, ripple)
	draw_set_transform(Vector2.ZERO, direction.angle())
	var lead := length * progress
	for i in range(1, 7):
		var x := length * float(i) / 8.0
		var grown := smoothstep(x - 6.0, x + 4.0, lead)
		if grown <= 0.0:
			break
		var base := Vector2(x, 0)
		var side := -1.0 if i % 2 == 0 else 1.0
		_draw_leaf(base, side, grown)
		if returning:
			_draw_leaf(base + Vector2(1, 0), -side, grown)
	draw_set_transform(Vector2.ZERO)

func _draw_leaf(base: Vector2, side: float, grown: float) -> void:
	var tip := base + Vector2(5, side * minf(4.0, width * 0.35)) * grown
	var middle := base.lerp(tip, 0.5)
	var edge := Vector2(1.0, side * 1.65) * grown
	draw_colored_polygon(PackedVector2Array([base, middle + edge, tip, middle - edge]), Color("f4d184"))
	draw_line(base, tip, Color("494327"), 0.8, true)
