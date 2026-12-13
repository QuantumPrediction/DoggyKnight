class_name FlagshipArt
extends RefCounted
## Single Source of Truth (SSOT) runtime auto-wiring for ART_ORDER_04_FLAGSHIP_JUICE.md
## painted deliverables, with crisp heraldic enamel fallbacks until each WebP lands.
## Zero mutation of assets/illustrated/** and zero hard preload failures when optional art is absent.

const BUFF_MEDALLIONS_PATH := "res://assets/illustrated/combat/field_buff_medallions.webp"
const HUD_PLATE_PATH := "res://assets/illustrated/ui/hud_storybook_plate.webp"
const COMBAT_VFX_PATH := "res://assets/illustrated/vfx/flagship_combat_vfx.webp"
const TROPHY_MEDALLIONS_PATH := "res://assets/illustrated/ui/trophy_medallions.webp"

const BUFF_SLOTS := {"power": 0, "shield": 1, "speed": 2, "magnet": 3}
const VFX_QUADRANTS := {
	"slash": Vector2i(0, 0),
	"lightning": Vector2i(1, 0),
	"comet": Vector2i(0, 1),
	"gale": Vector2i(1, 1),
}
const TROPHY_CATEGORY_SLOTS := {
	"story": 0,
	"boss": 1,
	"combat": 2,
	"roster": 3,
	"camp": 4,
	"endless": 5,
}
const TROPHY_PALETTE := {
	"story": {"bg": Color("1e4d42"), "accent": Color("f6d475")},
	"boss": {"bg": Color("542029"), "accent": Color("ff9e70")},
	"combat": {"bg": Color("4f3618"), "accent": Color("ffd766")},
	"roster": {"bg": Color("243c5c"), "accent": Color("a9dcff")},
	"camp": {"bg": Color("4a2d1b"), "accent": Color("ffb76b")},
	"endless": {"bg": Color("372357"), "accent": Color("d5b3ff")},
}


static func _load_optional(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


## Loads a Texture2D once and pins its refcount to `node`'s metadata so its GPU
## RID remains alive while RenderingServer rasterizes queued `_draw()` calls,
## and frees cleanly with zero exit leaks when `node` leaves the tree.
static func retain_for(node: CanvasItem, path: String) -> Texture2D:
	if node == null:
		return _load_optional(path)
	var key := StringName("_flagship_tex_" + path.get_file().get_basename())
	if node.has_meta(key):
		return node.get_meta(key) as Texture2D
	var tex := _load_optional(path)
	if tex != null:
		node.set_meta(key, tex)
	return tex


static func _atlas_cell(path: String, col: int, row: int, cols: int, rows: int) -> AtlasTexture:
	var tex := _load_optional(path)
	if tex == null or cols <= 0 or rows <= 0:
		return null
	var sz := tex.get_size()
	if sz.x <= 0.0 or sz.y <= 0.0:
		return null
	var cw := sz.x / float(cols)
	var ch := sz.y / float(rows)
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = Rect2(float(col) * cw, float(row) * ch, cw, ch)
	atlas.filter_clip = true
	return atlas


static func hud_plate_texture() -> Texture2D:
	return _load_optional(HUD_PLATE_PATH)


static func field_buff_sheet() -> Texture2D:
	return _load_optional(BUFF_MEDALLIONS_PATH)


static func field_buff_region(kind: String) -> Rect2:
	var slot := int(BUFF_SLOTS.get(kind, 0))
	return Rect2(float(slot) * 128.0, 0.0, 128.0, 128.0)


static func field_buff_icon(kind: String) -> AtlasTexture:
	var slot := int(BUFF_SLOTS.get(kind, 0))
	return _atlas_cell(BUFF_MEDALLIONS_PATH, slot, 0, 4, 1)


static func combat_vfx_sheet() -> Texture2D:
	return _load_optional(COMBAT_VFX_PATH)


static func combat_vfx_region(kind: String) -> Rect2:
	var cell: Vector2i = VFX_QUADRANTS.get(kind, Vector2i.ZERO)
	return Rect2(float(cell.x) * 256.0, float(cell.y) * 256.0, 256.0, 256.0)


static func combat_vfx_cell(kind: String) -> AtlasTexture:
	var cell: Vector2i = VFX_QUADRANTS.get(kind, Vector2i.ZERO)
	return _atlas_cell(COMBAT_VFX_PATH, cell.x, cell.y, 2, 2)


static func trophy_medal_sheet() -> Texture2D:
	return _load_optional(TROPHY_MEDALLIONS_PATH)


static func trophy_medal_region(category: String) -> Rect2:
	var slot := int(TROPHY_CATEGORY_SLOTS.get(category, 0))
	return Rect2(float(slot % 4) * 128.0, float(slot / 4) * 128.0, 128.0, 128.0)


static func trophy_medal_texture(category: String) -> AtlasTexture:
	var slot := int(TROPHY_CATEGORY_SLOTS.get(category, 0))
	return _atlas_cell(TROPHY_MEDALLIONS_PATH, slot % 4, slot / 4, 4, 2)


static func art_order_04_status() -> Dictionary:
	return {
		"field_buff_medallions": ResourceLoader.exists(BUFF_MEDALLIONS_PATH),
		"hud_storybook_plate": ResourceLoader.exists(HUD_PLATE_PATH),
		"flagship_combat_vfx": ResourceLoader.exists(COMBAT_VFX_PATH),
		"trophy_medallions": ResourceLoader.exists(TROPHY_MEDALLIONS_PATH),
	}


## Draws a crisp storybook enamel trophy badge for any Game Center achievement category.
## Automatically renders ART_ORDER_04 painted `trophy_medallions.webp` when present.
static func draw_trophy_medal(canvas: CanvasItem, center: Vector2, radius: float, category: String, unlocked: bool) -> void:
	var sheet := retain_for(canvas, TROPHY_MEDALLIONS_PATH)
	if sheet != null:
		var rect := Rect2(center - Vector2.ONE * radius, Vector2.ONE * (radius * 2.0))
		var tint := Color.WHITE if unlocked else Color(0.54, 0.58, 0.60, 0.72)
		canvas.draw_texture_rect_region(sheet, rect, trophy_medal_region(category), tint)
		return

	var pal: Dictionary = TROPHY_PALETTE.get(category, TROPHY_PALETTE["story"])
	var bg: Color = pal.bg if unlocked else Color("1d2b2b")
	var rim: Color = Color("f2cb6d") if unlocked else Color("5c726d")
	var ink: Color = pal.accent if unlocked else Color("8da39d")
	var inner_rim := Color(rim, 0.42 if unlocked else 0.25)

	if unlocked:
		canvas.draw_circle(center, radius + 1.2, Color(rim, 0.22), true, -1.0, true)
	canvas.draw_circle(center, radius, bg, true, -1.0, true)
	canvas.draw_arc(center, radius, 0.0, TAU, 28, rim, 1.4 if unlocked else 1.0, true)
	canvas.draw_arc(center, radius * 0.78, 0.0, TAU, 24, inner_rim, 0.8, true)

	var s := radius * 0.56
	match category:
		"story":
			# Open gilded storybook pages
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(-s, -s * 0.55), center + Vector2(0.0, -s * 0.25),
				center + Vector2(0.0, s * 0.72), center + Vector2(-s, s * 0.48),
			]), ink)
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(s, -s * 0.55), center + Vector2(0.0, -s * 0.25),
				center + Vector2(0.0, s * 0.72), center + Vector2(s, s * 0.48),
			]), ink.darkened(0.15))
			canvas.draw_line(center + Vector2(0.0, -s * 0.25), center + Vector2(0.0, s * 0.75), bg, 1.0, true)
		"boss":
			# Heraldic royal shield + crown peak
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(-s * 0.78, -s * 0.72), center + Vector2(s * 0.78, -s * 0.72),
				center + Vector2(s * 0.70, s * 0.12), center + Vector2(0.0, s * 0.92),
				center + Vector2(-s * 0.70, s * 0.12),
			]), ink)
			canvas.draw_line(center + Vector2(0.0, -s * 0.52), center + Vector2(0.0, s * 0.65), bg, 1.1, true)
			canvas.draw_line(center + Vector2(-s * 0.48, -s * 0.1), center + Vector2(s * 0.48, -s * 0.1), bg, 1.1, true)
		"combat":
			# Crossed blades + bright impact spark
			canvas.draw_line(center + Vector2(-s * 0.75, s * 0.75), center + Vector2(s * 0.75, -s * 0.75), ink, 1.6, true)
			canvas.draw_line(center + Vector2(s * 0.75, s * 0.75), center + Vector2(-s * 0.75, -s * 0.75), ink, 1.6, true)
			canvas.draw_circle(center, s * 0.24, Color("fff7d6") if unlocked else ink, true, -1.0, true)
		"roster":
			# Royal Dog Knight paw crest
			canvas.draw_circle(center + Vector2(0.0, s * 0.26), s * 0.44, ink, true, -1.0, true)
			for off: Vector2 in [Vector2(-0.56, -0.22), Vector2(-0.20, -0.56), Vector2(0.20, -0.56), Vector2(0.56, -0.22)]:
				canvas.draw_circle(center + off * s, s * 0.20, ink, true, -1.0, true)
		"camp":
			# Warm glowing campfire flame
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(0.0, -s * 0.92), center + Vector2(s * 0.62, s * 0.12),
				center + Vector2(s * 0.36, s * 0.78), center + Vector2(-s * 0.36, s * 0.78),
				center + Vector2(-s * 0.62, s * 0.12),
			]), ink)
			canvas.draw_circle(center + Vector2(0.0, s * 0.28), s * 0.26, Color("fff3c4") if unlocked else bg, true, -1.0, true)
		"endless":
			# Starlit endless hourglass
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(-s * 0.68, -s * 0.78), center + Vector2(s * 0.68, -s * 0.78),
				center + Vector2(0.0, 0.0),
			]), ink)
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(0.0, 0.0), center + Vector2(s * 0.68, s * 0.78),
				center + Vector2(-s * 0.68, s * 0.78),
			]), ink.darkened(0.14))
		_:
			var pts := PackedVector2Array()
			for i in 10:
				var a := -PI * 0.5 + float(i) * PI * 0.2
				var r := s * (1.0 if i % 2 == 0 else 0.46)
				pts.append(center + Vector2.from_angle(a) * r)
			canvas.draw_colored_polygon(pts, ink)
