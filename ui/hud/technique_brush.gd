extends Node2D
## The same marks as the three lesson cards. Read the live strike geometry so
## the accent disappears with the volley, including when a room is cancelled.
var volley: TechniqueVolley

func _ready() -> void:
	volley = get_parent() as TechniqueVolley
	show_behind_parent = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var age := volley.age
	for arc in volley.arcs:
		var a := to_local(arc.from)
		var b := to_local(arc.to)
		var intensity := clampf((arc.until - age) / TechniqueVolley.ARC_LIFE, 0.0, 1.0)
		var edge := (b - a).normalized().orthogonal()
		for side in [-1.0, 1.0]:
			var bend := edge * float(side)
			var fork := PackedVector2Array([a, a.lerp(b, 0.3) + bend * 6.0, a.lerp(b, 0.52) + bend * 3.5, a.lerp(b, 0.7) + bend * 8.0, b])
			draw_polyline(fork, Color(0.06, 0.32, 0.65, 0.42 * intensity), 4.5, true)
			draw_polyline(fork, Color(0.6, 0.98, 1, intensity), 1.1, true)
		_seal(b, Color("51cefa"), intensity, 22.5, 6)
	for star in volley.stars:
		var t := clampf(1.0 - (star.due - age) / TechniqueVolley.STAR_DELAY, 0, 1)
		var at := to_local(star.at)
		var light := 1.0 - clampf((age - star.due) / TechniqueVolley.STAR_FLASH, 0.0, 1.0)
		_seal(at, Color("ffbd51"), light, 16.0 + 10.0 * t, 5)
		if t < 1.0:
			var head := volley._star_position(at, t)
			var tail := volley._star_position(at, maxf(t - 0.43, 0.0))
			draw_line(tail, head, Color(1.0, 0.57, 0.18, 0.45), 8.0, true)
			draw_line(tail, head, Color("fff3ac"), 2.0, true)
	if volley.travel_left > 0.0:
		var at := to_local(volley.blade_at)
		var axis := volley.heading.angle()
		for i in 4:
			var origin := at - volley.heading * minf(age * TechniqueVolley.DISC_SPEED, float(i) * 6.0)
			var radius := 19.5 - i * 2.0
			draw_arc(origin, radius, axis - 1.65, axis + 1.65, 24, Color(0.06, 0.57, 0.49, 0.48 - i * 0.08), 5.0, true)
			draw_arc(origin, radius, axis - 1.45, axis + 1.45, 22, Color(0.78, 1, 0.85, 0.92 - i * 0.2), 1.5, true)

func _seal(at: Vector2, ink: Color, intensity: float, radius: float, tips: int) -> void:
	var points := PackedVector2Array()
	for i in tips * 2:
		var spoke := Vector2.UP.rotated(PI * i / tips + volley.age * 2.0)
		points.append(at + spoke * radius * (1.0 if i % 2 == 0 else 0.52))
	draw_colored_polygon(points, Color(ink, intensity * 0.25))
	points.append(points[0])
	draw_polyline(points, Color(ink, intensity * 0.9), 1.8, true)
	draw_arc(at, radius * 0.89, 0.0, TAU, 32, Color(ink.lightened(0.55), intensity), 1.0, true)
