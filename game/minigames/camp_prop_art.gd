class_name CampPropArt
extends RefCounted
## One original painted prop sheet; crop in-engine and retain source alpha.
const SHEET: Texture2D = preload("res://assets/illustrated/camp/pastime_props.png")
static var _cache: Dictionary = {}
const REGIONS: Array[Rect2] = [Rect2(69, 100, 402, 363), Rect2(524, 81, 467, 356), Rect2(1087, 39, 393, 431), Rect2(34, 649, 449, 256), Rect2(614, 515, 308, 492), Rect2(1044, 644, 460, 269)]

static func prop(index: int) -> Texture2D:
	if not _cache.has(index):
		var texture := AtlasTexture.new()
		texture.atlas = SHEET
		texture.region = REGIONS[clampi(index, 0, 5)]
		texture.filter_clip = true
		_cache[index] = texture
	return _cache[index]
