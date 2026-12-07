class_name ChapterStrip
extends Control
## 結算地圖跟隨本次所在關卡，沿線依序加上封蠟、提燈、繩結與城門。
const Art = preload("res://ui/illustrated/fieldcraft_art.gd")
var count := 6
var current := 0
var best_stars: Array[int] = []
var _time := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	custom_minimum_size = Vector2(0, 14)

func set_progress(index: int, total: int) -> void:
	count = maxi(1, total)
	current = clampi(index, 0, count - 1)
	queue_redraw()

func _process(delta: float) -> void:
	if is_visible_in_tree():
		_time += delta
		queue_redraw()

func _draw() -> void:
	var extent := maxf(0.0, size.x - 16)
	var gap := extent / maxi(1, count - 1)
	var side := minf(minf(13.0, size.y), gap * 0.87) if count > 1 else minf(minf(13, size.y), size.x)
	if side < 1:
		return
	var first := Vector2(8 if count > 1 else size.x * 0.5, size.y * 0.5)
	var here := first + Vector2(gap * current, 0)
	if current > 0:
		draw_line(first, here, Color("624529"), 2.1, true)
		draw_line(first - Vector2(0, 0.4), here - Vector2(0, 0.4), Color("dcb875"), 0.7, true)
	if current < count - 1:
		draw_dashed_line(here, first + Vector2(extent, 0), Color("8b7559"), 0.9, 2.2, true, true)
	for i in count:
		var pos := first + Vector2(gap * i, 0)
		var icon := Art.GATE if i == count - 1 else (Art.SEAL if i < current else (Art.LANTERN if i == current else Art.KNOT))
		var dim := side if i == current or i == count - 1 else side * 0.78
		if i == current:
			draw_circle(pos, side * 0.48, Color(Color("dca644"), 0.19 + 0.09 * sin(_time * 3.6)), true, -1, true)
		var tint := Color("c1b298") if i > current else Color.WHITE
		draw_texture_rect(Art.mark(icon), Rect2(pos - Vector2.ONE * dim * 0.5, Vector2.ONE * dim), false, tint)
