class_name HdArt
extends RefCounted
## Single Source of Truth for the Plan B Ultra-HD Storybook Presentation Tier.
## Resolves optional 2K/HD painted assets under res://assets/illustrated/hd/
## while preserving 100% fallback compatibility with legacy ART_ORDER_01-04 sheets.

const HD_ROOT := "res://assets/illustrated/hd/"
const LEGACY_SKIN_SIZE := Vector2(512.0, 256.0)
const LEGACY_CORE_HERO_SIZE := Vector2(720.0, 240.0)
const LEGACY_PHASE_HERO_SIZE := Vector2(512.0, 256.0)

const RECENT_PAGE_LIMIT := 2

static var _arenas: Dictionary = {}
static var _stories: Dictionary = {}
static var _cache: Dictionary = {}
static var _known: Dictionary = {}
## 對照用:設成 false 之後建立的角色格子不帶高清版(前後對比截圖與測試使用)。
static var sprites_enabled: bool = true
## 對照用:設成 false 之後畫出來的角色不帶立體受光圖。
static var form_enabled: bool = true
static var _lit: Dictionary = {}


static func _load_hd(rel_path: String) -> Texture2D:
	if _cache.has(rel_path):
		return _cache[rel_path] as Texture2D
	var full := HD_ROOT + rel_path
	var tex: Texture2D = load(full) as Texture2D if ResourceLoader.exists(full) else null
	_cache[rel_path] = tex
	return tex


static func title_art() -> Texture2D:
	return _load_hd("title_art.webp")


## The arena wrapper and its atlas share one cache entry. Eviction drops only
## our reference, so screens still displaying an older page keep it alive.
static func _recent_page(path: String, pages: Dictionary, wrap: bool = false) -> Texture2D:
	var page := pages.get(path) as Texture2D
	if page != null:
		# Dictionaries preserve insertion order. Move a hit to the newest slot.
		pages.erase(path)
	else:
		var full := HD_ROOT + path
		page = load(full) as Texture2D if ResourceLoader.exists(full) else null
		if page == null:
			return null
		if wrap:
			var wrapped := AtlasTexture.new()
			wrapped.atlas = page
			wrapped.region = Rect2(Vector2.ZERO, page.get_size())
			wrapped.filter_clip = true
			page = wrapped
		if pages.size() >= RECENT_PAGE_LIMIT:
			pages.erase(pages.keys()[0])
	pages[path] = page
	return page


static func arena_page(world_id: String) -> AtlasTexture:
	if world_id.is_empty():
		return null
	return _recent_page("arenas/%s.webp" % world_id, _arenas, true) as AtlasTexture


static func arena(world_id: String) -> Texture2D:
	var page := arena_page(world_id)
	return page.atlas if page != null else null


static func story(panel_id: String) -> Texture2D:
	if panel_id.is_empty():
		return null
	return _recent_page("story/%s.webp" % panel_id, _stories)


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


## 這張角色圖有沒有立體受光圖(只查檔案在不在,不載入)。
static func has_form(id: String) -> bool:
	if id.is_empty():
		return false
	var key := "form:" + id
	if not _known.has(key):
		_known[key] = ResourceLoader.exists(HD_ROOT + "form/%s.webp" % id)
	return bool(_known[key])


## 立體受光圖(v1.4):由既有的畫推算出的表面朝向與厚度,版面與角色圖相同。沒有時傳回 null。
static func form(id: String) -> Texture2D:
	if id.is_empty() or not form_enabled:
		return null
	return _load_hd("form/%s.webp" % id)


## 把角色圖與它的受光圖包成一張畫布貼圖:著色器用 NORMAL_TEXTURE 就讀得到受光圖。
## sheet 可以是原圖或 2 倍高清圖(受光圖以比例取樣,兩者通用)。沒有受光圖時原樣傳回 sheet。
static func lit_sheet(id: String, sheet: Texture2D) -> Texture2D:
	if sheet == null:
		return null
	var map := form(id)
	if map == null:
		return sheet
	var key := sheet.get_instance_id()
	if not _lit.has(key):
		var wrapped := CanvasTexture.new()
		wrapped.diffuse_texture = sheet
		wrapped.normal_texture = map
		_lit[key] = wrapped
	return _lit[key] as Texture2D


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
	_arenas.clear()
	_stories.clear()
	_cache.clear()
	_known.clear()
	_lit.clear()
