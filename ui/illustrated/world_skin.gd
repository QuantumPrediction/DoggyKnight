extends Node2D
var chapter: int = 1
var level: int = 0
var _time: float = 0.0
var _texture: AtlasTexture
var _oak: Texture2D
var _field: ArrayMesh

# Keep the painted canopy outdoors. Cool occlusion around the edges leaves
# the middle of the arena clear for enemy warnings and movement.
const WOODS := ["sword_stone", "wheat_field", "meadow", "farm_fence", "crow_forest",
	"bridge", "magic_garden", "misty_lake", "fairy_forest", "stone_circle", "avalon_hill"]

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_texture = StoryArt.world(chapter, level) as AtlasTexture
	if StoryArt.WORLDS[chapter - 1][level] in WOODS:
		_oak = StoryArt.texture("combat/oak")
	get_viewport().size_changed.connect(_build_field)
	_build_field()


# Tint the existing background vertices once, avoiding a second full-screen
# transparent layer. Expand the painting uniformly on tall displays.
func _build_field() -> void:
	if _texture == null:
		return
	var screen := SafeArea.get_screen_size()
	var width := maxf(204.0, maxf(screen.x + 8.0, (screen.y + 12.0) * 0.5))
	var size := Vector2(width, width * 2.0)
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	const STEPS := 12
	for y in STEPS + 1:
		for x in STEPS + 1:
			var uv := Vector2(x, y) / float(STEPS)
			var offset := (uv - Vector2(0.5, 0.5)) * size
			points.append(SafeArea.GAME_CENTER + offset)
			uvs.append((_texture.region.position + uv * _texture.region.size) / _texture.atlas.get_size())
			var radius := (offset / (screen * 0.5)).length()
			var shade := smoothstep(0.55, 1.35, radius)
			colors.append(Color(1.025, 1.01, 0.98).lerp(Color(0.50, 0.59, 0.71), shade))
			if x > 0 and y > 0:
				var i := points.size() - 1
				var top := i - STEPS - 1
				indices.append_array(PackedInt32Array([top - 1, top, i, top - 1, i, i - 1]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	_field = ArrayMesh.new()
	_field.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	if _field == null:
		return
	draw_mesh(_field, _texture.atlas)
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
