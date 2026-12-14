extends Node2D
## The same marks as the three lesson cards. Read the live strike geometry so
## the accent disappears with the volley, including when a room is cancelled.
var volley: TechniqueVolley
var _synergy_chimed: bool = false
var _vfx_sheet: Texture2D

func _ready() -> void:
	volley = get_parent() as TechniqueVolley
	show_behind_parent = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	# Volleys expire between 3-hit triggers; retain the shared VFX sheet on the arena FX layer.
	var holder: CanvasItem = volley.get_parent() as CanvasItem if volley != null else null
	_vfx_sheet = FlagshipArt.retain_for(holder if holder != null else self, FlagshipArt.COMBAT_VFX_PATH)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var age := volley.age
	var has_pair := false
	for arc in volley.arcs:
		var a := to_local(arc.from)
		var b := to_local(arc.to)
		var intensity := clampf((arc.until - age) / TechniqueVolley.ARC_LIFE, 0.0, 1.0)
		var pair_hit: bool = StringName(arc.get("pair", &"")) != &""
		var edge := (b - a).normalized().orthogonal()
		var outer_col := Color(1.0, 0.72, 0.22, 0.56 * intensity) if pair_hit else Color(0.10, 0.52, 0.96, 0.56 * intensity)
		var core_col := Color(1.0, 0.98, 0.80, intensity) if pair_hit else Color(0.84, 0.99, 1.0, intensity)
		for side in [-1.0, 1.0]:
			var bend := edge * float(side)
			var fork := PackedVector2Array([a, a.lerp(b, 0.28) + bend * 7.5, a.lerp(b, 0.52) + bend * 4.0, a.lerp(b, 0.74) + bend * 9.0, b])
			draw_polyline(fork, outer_col, 6.2 if pair_hit else 5.2, true)
			draw_polyline(fork, core_col, 1.8 if pair_hit else 1.4, true)
		_seal(b, Color("ffd45e") if pair_hit else Color("51dbff"), intensity, 26.0 if pair_hit else 23.0, 6)
		if _vfx_sheet != null:
			var bs := 44.0 if pair_hit else 36.0
			draw_texture_rect_region(_vfx_sheet, Rect2(b - Vector2.ONE * (bs * 0.5), Vector2.ONE * bs), FlagshipArt.combat_vfx_region("lightning"), Color(1.0, 0.96 if pair_hit else 1.0, 0.82 if pair_hit else 1.0, 0.82 * intensity))
		if pair_hit:
			has_pair = true
			_synergy_nova(b, intensity, Color("ffe27a"))
	for star in volley.stars:
		var t := clampf(1.0 - (star.due - age) / TechniqueVolley.STAR_DELAY, 0.0, 1.0)
		var at := to_local(star.at)
		var light := 1.0 - clampf((age - star.due) / TechniqueVolley.STAR_FLASH, 0.0, 1.0)
		var pair_star: bool = StringName(star.get("pair", &"")) != &""
		_seal(at, Color("ffcf56"), light, 18.0 + 13.0 * t, 5)
		if t < 1.0:
			var head := volley._star_position(at, t)
			var tail := volley._star_position(at, maxf(t - 0.52, 0.0))
			draw_line(tail, head, Color(0.95, 0.36, 0.14, 0.52), 11.0, true)
			draw_line(tail, head, Color(1.0, 0.78, 0.28, 0.85), 5.2, true)
			draw_line(tail, head, Color("fffbe0"), 2.4, true)
			draw_circle(head, 4.2, Color(1.0, 0.96, 0.78, 0.95), true, -1.0, true)
		else:
			var shock := clampf((age - star.due) / TechniqueVolley.STAR_FLASH, 0.0, 1.0)
			var ring_r := 10.0 + shock * (28.0 if pair_star else 22.0)
			if _vfx_sheet != null:
				var cs := 42.0 + shock * 20.0
				draw_texture_rect_region(_vfx_sheet, Rect2(at - Vector2.ONE * (cs * 0.5), Vector2.ONE * cs), FlagshipArt.combat_vfx_region("comet"), Color(1.0, 1.0, 1.0, (1.0 - shock) * 0.88))
			draw_arc(at, ring_r, 0.0, TAU, 36, Color(1.0, 0.84, 0.36, (1.0 - shock) * 0.92), 3.4, true)
			draw_arc(at, ring_r * 0.72, 0.0, TAU, 28, Color(1.0, 0.97, 0.82, (1.0 - shock) * 0.85), 1.6, true)
			if pair_star:
				has_pair = true
				_synergy_nova(at, 1.0 - shock, Color("ffdf7a"))
	if volley.travel_left > 0.0:
		var at := to_local(volley.blade_at)
		var axis := volley.heading.angle()
		if _vfx_sheet != null:
			draw_set_transform(at, axis + age * 7.5)
			draw_texture_rect_region(_vfx_sheet, Rect2(-24.0, -24.0, 48.0, 48.0), FlagshipArt.combat_vfx_region("gale"), Color(1.0, 1.0, 1.0, 0.84))
			draw_set_transform(Vector2.ZERO)
		for i in 5:
			var origin := at - volley.heading * minf(age * TechniqueVolley.DISC_SPEED, float(i) * 5.8)
			var radius := 22.5 - i * 2.1
			draw_arc(origin, radius, axis - 1.75, axis + 1.75, 28, Color(0.08, 0.68, 0.54, 0.58 - i * 0.09), 6.0, true)
			draw_arc(origin, radius, axis - 1.50, axis + 1.50, 24, Color(0.86, 1.0, 0.88, 0.96 - i * 0.16), 2.0, true)
	if has_pair and not _synergy_chimed:
		_synergy_chimed = true
		Sfx.play_fanfare(&"synergy")

func _seal(at: Vector2, ink: Color, intensity: float, radius: float, tips: int) -> void:
	var points := PackedVector2Array()
	for i in tips * 2:
		var spoke := Vector2.UP.rotated(PI * i / tips + volley.age * 2.4)
		points.append(at + spoke * radius * (1.0 if i % 2 == 0 else 0.50))
	draw_colored_polygon(points, Color(ink, intensity * 0.30))
	points.append(points[0])
	draw_polyline(points, Color(ink, intensity * 0.95), 2.2, true)
	draw_arc(at, radius * 0.90, 0.0, TAU, 32, Color(ink.lightened(0.60), intensity), 1.3, true)

func _synergy_nova(at: Vector2, intensity: float, ink: Color) -> void:
	var r := 24.0 + (1.0 - intensity) * 14.0
	draw_arc(at, r, 0.0, TAU, 40, Color(ink, intensity * 0.95), 2.6, true)
	for i in 8:
		var a := float(i) * PI * 0.25 + volley.age * 3.2
		var dir := Vector2.from_angle(a)
		draw_line(at + dir * (r * 0.55), at + dir * (r + 5.0), Color(1.0, 0.98, 0.85, intensity * 0.9), 1.6, true)
