extends Node2D
## Optional accents follow the live contacts in TechniqueVolley. The painted
## cores still show complete strikes when reduced flashes disable this layer.
var volley: TechniqueVolley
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
	if ControlsConfig.reduce_motion():
		return
	for arc in volley.arcs:
		_lightning(arc)
	for mark in volley.stars:
		_comet(mark)
	if volley.travel_left > 0.0:
		_wake()


func _lightning(arc: Dictionary) -> void:
	var a := to_local(arc.from)
	var b := to_local(arc.to)
	var light := clampf((arc.until - volley.age) / TechniqueVolley.ARC_LIFE, 0.0, 1.0)
	var paired: bool = arc.pair != &""
	var ink := Color("ffca56") if paired else Color("51dbff")
	var edge := (b - a).normalized().orthogonal()
	# One extra filament per rank. Each returns to the same struck body.
	for i in volley.ranks.x - 1:
		var bend := edge * (1.0 if i == 0 else -1.0)
		var fork := PackedVector2Array([a, a.lerp(b, 0.3) + bend * 6.0,
				a.lerp(b, 0.53) + bend * 3.0, a.lerp(b, 0.72) + bend * 7.0, b])
		draw_polyline(fork, Color(ink, light * 0.54), 3.2, true)
		draw_polyline(fork, Color(ink.lightened(0.75), light), 1.1, true)
	var radius := 8.0 + volley.ranks.x * 2.0 + (2.0 if paired else 0.0)
	_seal(b, ink, light, radius, 6)
	if _vfx_sheet != null:
		var extent := Vector2.ONE * (radius + 4.0)
		draw_texture_rect_region(_vfx_sheet, Rect2(b - extent, extent * 2.0),
				FlagshipArt.combat_vfx_region("lightning"), Color(1.0, 1.0, 1.0, 0.85 * light))
	if paired:
		_synergy_nova(b, light, ink)


func _comet(mark: Dictionary) -> void:
	var t := clampf(1.0 + (volley.age - mark.due) / TechniqueVolley.STAR_DELAY, 0.0, 1.0)
	var at := to_local(mark.at)
	var shock := clampf((volley.age - mark.due) / TechniqueVolley.STAR_FLASH, 0.0, 1.0)
	var light := 1.0 - shock
	var radius := volley.star_radius(mark.echo)
	var scale_factor := radius / 18.0
	var ink := Color("a6edff") if mark.echo else Color("ffcf56")
	# Keep the smaller echo distinct from the primary star and its larger burst.
	if t < 1.0:
		_seal(at, ink, 0.8, radius * (0.4 + 0.6 * t), 5)
		var head := volley._star_position(at, t)
		var tail := volley._star_position(at, maxf(t - 0.52, 0.0))
		draw_line(tail, head, Color(ink, 0.54), 6.0 * scale_factor, true)
		draw_line(tail, head, Color("fffbe0"), 1.6 * scale_factor, true)
		return
	if _vfx_sheet != null:
		var extent := Vector2.ONE * radius * (0.8 + shock * 0.4)
		draw_texture_rect_region(_vfx_sheet, Rect2(at - extent, 2.0 * extent),
				FlagshipArt.combat_vfx_region("comet"), Color(1.0, 1.0, 1.0, light * 0.85))
	draw_arc(at, radius * (0.45 + 0.55 * sqrt(shock)), 0.0, TAU, 28, Color(ink, light), 2.0, true)
	if mark.get("pair", &"") != &"":
		_synergy_nova(at, light, ink)


func _wake() -> void:
	var at := to_local(volley.blade_at)
	var axis := volley.heading.angle()
	var reach := 8.0 + 1.5 * volley.ranks.z
	if _vfx_sheet != null:
		var extent := Vector2.ONE * (reach + 4.0)
		draw_set_transform(at, axis + volley.age * 7.5)
		draw_texture_rect_region(_vfx_sheet, Rect2(-extent, 2.0 * extent),
				FlagshipArt.combat_vfx_region("gale"), Color(1.0, 1.0, 1.0, 0.78))
		draw_set_transform(Vector2.ZERO)
	# Anchor the leading edge to the collision path. Higher ranks lengthen
	# the wake behind the disc without painting extra blades in front of it.
	for i in volley.ranks.z:
		var radius := reach - i * 1.5
		var trail := minf(volley.age * TechniqueVolley.DISC_SPEED, i * 5.0)
		var origin := at - volley.heading * (reach - 3.0 + trail)
		draw_arc(origin, radius, axis - 1.85, axis + 1.85, 18, Color(0.08, 0.68, 0.54, 0.7 - i * 0.19), 3.8, true)
		draw_arc(origin, radius, axis - 1.60, axis + 1.60, 16, Color(0.86, 1.0, 0.88, 0.96 - i * 0.25), 1.4, true)


func _seal(at: Vector2, ink: Color, intensity: float, radius: float, tips: int) -> void:
	var points := PackedVector2Array()
	for i in tips * 2:
		var spoke := Vector2.UP.rotated(PI * i / tips + volley.age * 2.4)
		points.append(at + spoke * radius * (1.0 if i % 2 == 0 else 0.50))
	draw_colored_polygon(points, Color(ink, intensity * 0.18))
	points.append(points[0])
	draw_polyline(points, Color(ink, intensity * 0.95), 1.4, true)
	draw_arc(at, radius, 0.0, TAU, 24, Color(ink.lightened(0.60), intensity * 0.92), 1.0, true)


func _synergy_nova(at: Vector2, intensity: float, ink: Color) -> void:
	var r := 12.0 + (1.0 - intensity) * 10.0
	draw_arc(at, r, 0.0, TAU, 28, Color(ink, intensity * 0.95), 1.8, true)
	for i in 6:
		var a := float(i) * PI / 3.0 + volley.age * 3.2
		var dir := Vector2.from_angle(a)
		draw_line(at + dir * (r * 0.75), at + dir * (r + 4.0), Color(1.0, 0.98, 0.85, intensity * 0.9), 1.2, true)
