extends Node2D
var chapter: int = 1
var level: int = 0
var _time: float = 0.0
var _texture: Texture2D
var _oak: Texture2D
var _shade: GradientTexture2D

# Keep the painted canopy outdoors. Cool occlusion around the edges leaves
# the middle of the arena clear for enemy warnings and movement.
const WOODS := ["sword_stone", "wheat_field", "meadow", "farm_fence", "crow_forest",
	"bridge", "magic_garden", "misty_lake", "fairy_forest", "stone_circle", "avalon_hill"]

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_texture = StoryArt.world(chapter, level)
	if StoryArt.WORLDS[chapter - 1][level] in WOODS:
		_oak = StoryArt.texture("combat/oak")
	_shade = GradientTexture2D.new()
	_shade.width = 128
	_shade.height = 192
	_shade.fill = GradientTexture2D.FILL_RADIAL
	_shade.fill_from = Vector2(0.52, 0.49)
	_shade.fill_to = Vector2(1.16, 0.49)
	_shade.gradient = Gradient.new()
	_shade.gradient.offsets = PackedFloat32Array([0.0, 0.48, 0.79, 1.0])
	_shade.gradient.colors = PackedColorArray([
		Color("ffe8a00a"), Color("11253306"), Color("0e20334a"), Color("081525ab")])
	queue_redraw()

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	if _texture == null:
		return
	# The playable rectangle is 0..180 / 52..304. Illustration props sit outside it.
	draw_rect(Rect2(-220, -240, 620, 800), Color("172726"))
	draw_texture_rect(_texture, Rect2(-12, -44, 204, 408), false)
	draw_texture_rect(_shade, Rect2(-6, -16, 192, 372), false)
	if _oak != null:
		var sway := sin(_time * 0.82) * 1.4
		draw_texture_rect(_oak, Rect2(-26, 22 + sway, 49, 73.5), false)
		draw_texture_rect(_oak, Rect2(162, 267 - sway, -42, -63), false, Color("c0d5bf"))
	var tint := StoryArt.CHAPTER_COLORS[chapter - 1]
	# Sparse atmospheric motes; never cover the central danger indicators.
	for i in 12:
		var x := fmod(float(i * 37) + _time * (1.5 if chapter != 5 else 4.0), 208.0) - 14.0
		var y := fmod(float(i * 53) + _time * (8.0 if chapter == 5 else -2.0) + 4000.0, 352.0) - 16.0
		var alpha := 0.12 + 0.18 * (sin(_time * 1.6 + float(i)) * 0.5 + 0.5)
		if chapter == 5:
			draw_circle(Vector2(x, y), 0.5, Color(0.85, 0.95, 1.0, alpha), true, -1, true)
		else:
			draw_circle(Vector2(x, y), 0.4, Color(tint, alpha), true, -1, true)
