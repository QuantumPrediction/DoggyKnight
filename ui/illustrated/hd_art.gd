class_name HdArt
extends RefCounted
## Single Source of Truth for the Plan B Ultra-HD Storybook Presentation Tier.
## Resolves optional 2K/HD painted assets under res://assets/illustrated/hd/
## while preserving 100% fallback compatibility with legacy ART_ORDER_01-04 sheets.

const HD_ROOT := "res://assets/illustrated/hd/"
const LEGACY_SKIN_SIZE := Vector2(512.0, 256.0)
const LEGACY_CORE_HERO_SIZE := Vector2(720.0, 240.0)
const LEGACY_PHASE_HERO_SIZE := Vector2(512.0, 256.0)

static var _cache: Dictionary = {}
static var _known: Dictionary = {}
## 對照用:設成 false 之後建立的角色格子不帶高清版(前後對比截圖與測試使用)。
static var sprites_enabled: bool = true


static func _load_hd(rel_path: String) -> Texture2D:
	if _cache.has(rel_path):
		return _cache[rel_path] as Texture2D
	var full := HD_ROOT + rel_path
	var tex: Texture2D = load(full) as Texture2D if ResourceLoader.exists(full) else null
	_cache[rel_path] = tex
	return tex


static func title_art() -> Texture2D:
	return _load_hd("title_art.webp")


static func arena(world_id: String) -> Texture2D:
	if world_id.is_empty():
		return null
	return _load_hd("arenas/%s.webp" % world_id)


static func story(panel_id: String) -> Texture2D:
	if panel_id.is_empty():
		return null
	return _load_hd("story/%s.webp" % panel_id)


static func skin(skin_id: String) -> Texture2D:
	if skin_id.is_empty() or skin_id == "default":
		return null
	return _load_hd("skins/%s.webp" % skin_id)


static func hero_codex(hero_id: StringName) -> Texture2D:
	var key := String(hero_id)
	if key.is_empty():
		return null
	return _load_hd("heroes/%s.webp" % key)


## 大招特寫用的角色畫(職業圖鑑的畫重建成 2 倍)。沒有高清版時傳回 null。
static func cutin(id: String) -> Texture2D:
	if id.is_empty():
		return null
	return _load_hd("cutins/%s.webp" % id)


## 戰鬥角色的 2 倍高清圖(v1.4)。id 例如 "motion/knight";沒有高清版時傳回 null。
## 高清圖的每一格剛好是原圖的整數倍,所以原圖的格子、掛點與腳底基準線全部沿用。
static func sprite_sheet(id: String) -> Texture2D:
	if id.is_empty() or not sprites_enabled:
		return null
	return _load_hd("sprites/%s.webp" % id)


## 有沒有這張圖的高清版(只查檔案在不在,不載入)。
static func has_sprite_sheet(id: String) -> bool:
	if id.is_empty():
		return false
	if not _known.has(id):
		_known[id] = ResourceLoader.exists(HD_ROOT + "sprites/%s.webp" % id)
	return bool(_known[id])


static func scale_region(legacy_region: Rect2, legacy_size: Vector2, texture: Texture2D) -> Rect2:
	if texture == null or legacy_size.x <= 0.0 or legacy_size.y <= 0.0:
		return legacy_region
	var tex_size := texture.get_size()
	if tex_size.x <= 0.0 or tex_size.y <= 0.0:
		return legacy_region
	var sx := tex_size.x / legacy_size.x
	var sy := tex_size.y / legacy_size.y
	var scaled := Rect2(
		legacy_region.position.x * sx,
		legacy_region.position.y * sy,
		legacy_region.size.x * sx,
		legacy_region.size.y * sy
	)
	return scaled.intersection(Rect2(Vector2.ZERO, tex_size))


static func clear_cache() -> void:
	_cache.clear()
	_known.clear()
