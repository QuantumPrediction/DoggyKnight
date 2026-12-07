class_name CampWorkshopArt
extends RefCounted
## The camp games share one set of painted objects and one set of portrait poses.
const ROOT := "camp/workshop/"
const TOOLS := preload("res://assets/illustrated/camp/workshop/tools.webp")
const REGIONS: Array[Rect2] = [
	Rect2(6, 71, 211, 81),
	Rect2(254, 6, 163, 211),
	Rect2(454, 34, 211, 156),
	Rect2(702, 6, 164, 211),
	Rect2(14, 230, 195, 211),
	Rect2(245, 230, 182, 211),
	Rect2(454, 283, 211, 106),
	Rect2(678, 272, 211, 128),
	Rect2(42, 454, 139, 211),
	Rect2(230, 459, 211, 201),
	Rect2(470, 454, 180, 211),
	Rect2(711, 454, 145, 211),
]
static var _props: Dictionary = {}

static func texture(id: String) -> Texture2D:
	return StoryArt.texture(ROOT + id)

static func prop(index: int) -> Texture2D:
	if not _props.has(index):
		var tile := AtlasTexture.new()
		tile.atlas = TOOLS
		tile.region = REGIONS[index]
		tile.filter_clip = true
		_props[index] = tile
	return _props[index]

static func portrait(lane: int, pose: int) -> Texture2D:
	return StoryArt.cell(ROOT + "knights", pose, lane, 3, 3)

## Scale to contain, preserving painted silhouettes and their transparent edges.
static func fit(canvas: CanvasItem, tex: Texture2D, rect: Rect2, tint := Color.WHITE) -> void:
	var scale_by := minf(rect.size.x / tex.get_width(), rect.size.y / tex.get_height())
	var extent := tex.get_size() * scale_by
	canvas.draw_texture_rect(tex, Rect2(rect.get_center() - extent * 0.5, extent), false, tint)

## Crop excess sky or side foliage at different aspect ratios without stretching actors.
static func background(canvas: CanvasItem, id: String, rect: Rect2) -> void:
	var art := texture(id)
	var scale_by := maxf(rect.size.x / art.get_width(), rect.size.y / art.get_height())
	var source := rect.size / scale_by
	canvas.draw_texture_rect_region(art, rect, Rect2((art.get_size() - source) * 0.5, source))
