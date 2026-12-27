class_name CampPropArt
extends RefCounted
## One original painted prop sheet; crop in-engine and retain source alpha.
const SHEET: Texture2D = preload("res://assets/illustrated/camp/pastime_props.png")
static var _cache: Dictionary = {}
const REGIONS: Array[Rect2] = [Rect2(69, 100, 402, 363), Rect2(524, 81, 467, 356), Rect2(1087, 39, 393, 431)]

static func prop(index: int) -> Texture2D:
	if index < 0 or index >= REGIONS.size():
		return null
	if not _cache.has(index):
		var texture := AtlasTexture.new()
		texture.atlas = SHEET
		texture.region = REGIONS[index]
		texture.filter_clip = true
		_cache[index] = texture
	return _cache[index]
