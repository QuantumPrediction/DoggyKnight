class_name StoryArt
extends RefCounted
## High-resolution presentation resources. Logical combat dimensions remain unchanged.

const ROOT := "res://assets/illustrated/"
const HERO_TILE := Vector2(256, 192)
const HERO_HIP_X := 120.0
const HERO_SOLE_Y := 176.0
const MOTION_OBJECTS := {
	"training_sword": 0, "apprentice_staff": 1, "ash_bow": 2,
	"pack_bell": 3, "hearth_heart": 4, "leaf_compass": 5,
	"hero_arrow": 6, "fx:exp_orb": 7, "fx:snack": 8,
}
const WORLDS: Array = [
	["sword_stone", "wheat_field", "meadow", "farm_fence", "crow_forest", "bridge"],
	["castle_town", "castle_courtyard", "royal_library", "castle_wall", "magic_garden", "green_chapel"],
	["misty_lake", "fairy_forest", "stone_circle", "crystal_cave", "morgana_tower", "tower_top"],
	["golden_beach", "sea_cliffs", "pirate_ship", "coral_reef", "sunken_city", "sunken_palace"],
	["snowfield", "ice_cave", "hot_springs", "avalanche_pass", "volcano", "dragon_nest"],
	["camlann_field", "shadow_camp", "occupied_town", "throne_hall", "avalon_gate", "avalon_hill"],
	# 第二部:每章 4 關,沿用既有的場景畫(docs/STORY.md 第 19 節)。
	["wheat_field", "crow_forest", "meadow", "sword_stone"],
	["misty_lake", "fairy_forest", "morgana_tower", "stone_circle"],
	["golden_beach", "coral_reef", "sunken_city", "sunken_palace"],
	["castle_courtyard", "royal_library", "avalon_gate", "crystal_cave"],
]
const CHAPTER_COLORS: Array[Color] = [Color("d7ba65"), Color("92aeaa"), Color("80bdc3"), Color("dca77c"), Color("a5c7d7"), Color("c98b66")]
const CAST: Dictionary = {
	"bulldog": ["party_sheet", 0], "lancelot": ["party_sheet", 1],
	"tristan": ["party_sheet", 2], "gawain": ["party_sheet", 3],
	"scarecrow": ["foes_meadow", 0], "scarecrow_archer": ["foes_meadow", 0],
	"crow": ["foes_meadow", 1], "armored_husk": ["foes_meadow", 2], "gargoyle": ["foes_meadow", 3],
	"spellbook": ["foes_magic", 0], "shadow_wolf": ["foes_magic", 1],
	"foxfire": ["foes_magic", 2], "jellyfish": ["foes_magic", 3],
	"crab": ["foes_elements", 0], "snowman": ["foes_elements", 1],
	"salamander": ["foes_elements", 2], "shadow_knight": ["foes_elements", 3],
	"black_knight": ["bosses_royal", 0], "green_knight": ["bosses_royal", 1],
	"morgana": ["bosses_royal", 2], "kraken": ["bosses_royal", 3],
	"red_dragon": ["bosses_avalon", 0], "white_dragon": ["bosses_avalon", 1],
	"mordred": ["bosses_avalon", 2], "scarecrow_captain": ["bosses_avalon", 3],
	# 邊境討伐的四隻頭目:每隻一張橫排四格的圖(第三個數字是那張圖的列數)。
	"crow_king": ["bosses/crow_king", 0, 1], "moon_wolf": ["bosses/moon_wolf", 0, 1],
	"jellyfish_queen": ["bosses/jellyfish_queen", 0, 1],
	"azure_salamander": ["bosses/azure_salamander", 0, 1],
	"merlin": ["story_cast", 0], "lady_lake": ["story_cast", 1],
	"lantern_wisp": ["story_cast", 2], "chest": ["story_cast", 3],
}
const TRICKS: Array[String] = ["fetch", "sit", "shake", "wag", "bark", "spin", "pounce", "roll", "dig", "sniff", "play_dead", "zoomies", "high_five", "tornado_tail", "lion_roar", "meteor_pounce"]
const FX: Dictionary = {"slash": 0, "ultimate_slash": 1, "hit_spark": 2, "exp_orb": 3, "arrow": 4, "pitchfork": 4, "fireball": 5, "ice_shard": 6, "music_note": 7, "magic_orb": 8, "moon_orb": 8, "fox_flame": 9, "snowball": 10, "bubble": 11, "ink_blob": 12, "thorn": 13, "snack": 14, "shadow_slash": 15}
const UI: Dictionary = {"icon_heart": 0, "icon_paw": 1, "icon_exp": 2, "icon_snack": 3, "icon_pause": 4, "star_full": 5, "star_empty": 6, "ultimate": 7, "icon_sound_on": 8, "icon_sound_off": 8, "icon_music_on": 9, "icon_music_off": 9, "icon_vibrate_on": 10, "icon_vibrate_off": 10, "next_arrow": 11, "icon_wave": 12, "icon_boss": 13, "icon_trophy": 14}
const STORY: Array = [
	["prologue_1", "prologue_2", "prologue_3", "prologue_4", "ending_1", "ending_2", "ending_3", "teaser_1"],
	["c2_prologue_1", "c2_prologue_2", "c2_ending_1", "c2_ending_2", "c2_ending_3", "teaser_2"],
	["c3_prologue_1", "c3_prologue_2", "c3_ending_1", "c3_ending_2", "c3_ending_3", "teaser_3"],
	["c4_prologue_1", "c4_prologue_2", "c4_ending_1", "c4_ending_2", "c4_ending_3", "teaser_4"],
	["c5_prologue_1", "c5_prologue_2", "c5_ending_1", "c5_ending_2", "c5_ending_3", "teaser_5"],
	["c6_prologue_1", "c6_prologue_2", "c6_ending_1", "c6_ending_2", "c6_ending_3", "c6_ending_4"],
]
# Registration uses the original drawing coordinate system, even after a move.
const ROW_CUTS := {"bosses_avalon": [0.0, 0.235, 0.47, 0.715, 1.0]}
const FIXED_CUTS := {
	"ui_icons": {Vector2i(2, 1): Rect2(642.5, 331.5, 318.75, 280.5)},
	"combat/class_light": {
		Vector2i(0, 0): Rect2(41, 47, 114, 114),
		Vector2i(1, 0): Rect2(209, 9, 190, 190),
		Vector2i(2, 0): Rect2(416, 1, 206, 201),
		Vector2i(0, 1): Rect2(41, 247, 116, 116),
		Vector2i(1, 1): Rect2(190, 244, 224, 122),
		Vector2i(2, 1): Rect2(418, 203, 206, 206),
		Vector2i(0, 2): Rect2(29, 441, 136, 136),
		Vector2i(1, 2): Rect2(190, 456, 224, 106),
		Vector2i(2, 2): Rect2(425, 409, 202, 202),
	},
}
# atlas_bounds.py generates [x, y, width, height, horizontal translation].
const CAST_CUTS := {
	"party_sheet": [
		[48, 23, 227, 266, 0], [339, 37, 250, 245, 0], [645, 43, 262, 235, 0], [940, 41, 296, 241, 0],
		[36, 311, 208, 296, 0], [314, 334, 293, 267, 0], [633, 335, 287, 257, 0], [933, 334, 313, 266, 0],
		[33, 638, 225, 278, 0], [321, 642, 269, 268, 0], [634, 644, 260, 270, 0], [950, 637, 248, 277, 0],
		[8, 947, 282, 290, 0], [315, 967, 293, 264, 0], [630, 982, 293, 250, 0], [938, 927, 294, 312, 0],
	],
	"foes_meadow": [
		[48, 9, 207, 294, 0], [355, 25, 238, 276, 0], [653, 13, 256, 268, 0], [954, 37, 300, 259, 0],
		[27, 390, 268, 215, 0], [317, 422, 305, 177, 0], [640, 313, 285, 276, 0], [953, 348, 286, 244, 0],
		[39, 625, 242, 295, 0], [339, 635, 268, 280, 0], [651, 630, 239, 253, 0], [956, 648, 301, 259, 0],
		[13, 961, 263, 257, 0], [318, 971, 279, 239, 0], [639, 945, 282, 232, 0], [947, 946, 307, 278, 0],
	],
	"foes_magic": [
		[50, 39, 202, 248, 0], [335, 35, 211, 244, 0], [629, 36, 257, 242, 0], [944, 32, 311, 239, 0],
		[16, 340, 256, 221, 0], [292, 374, 287, 183, 0], [601, 365, 290, 174, 0], [905, 374, 351, 184, 0],
		[28, 627, 238, 211, 0], [305, 650, 274, 187, 0], [601, 654, 291, 157, 0], [925, 645, 332, 192, 0],
		[42, 909, 198, 271, 0], [311, 915, 247, 234, 0], [607, 914, 290, 209, 0], [917, 911, 332, 258, 0],
	],
	"foes_elements": [
		[43, 61, 260, 203, 0], [354, 59, 277, 205, 0], [675, 66, 269, 190, 0], [978, 73, 309, 196, 0],
		[26, 324, 270, 266, 0], [341, 323, 278, 269, 0], [674, 323, 255, 265, 0], [970, 333, 314, 256, 0],
		[21, 634, 273, 219, 0], [337, 657, 278, 189, 0], [648, 659, 290, 186, 0], [957, 650, 336, 203, -1],
		[21, 906, 267, 259, 0], [337, 910, 284, 247, 0], [659, 911, 269, 232, 0], [959, 922, 330, 237, 0],
	],
	"bosses_royal": [
		[5, 0, 219, 292, 0], [295, 34, 267, 258, 0], [589, 39, 280, 254, 0], [884, 16, 354, 276, 0],
		[2, 306, 281, 307, 0], [292, 320, 278, 293, 0], [593, 321, 269, 293, 0], [883, 304, 357, 309, 0],
		[4, 621, 226, 274, 0], [231, 636, 315, 263, -15], [546, 636, 312, 262, -10], [858, 645, 376, 254, 0],
		[4, 904, 270, 293, 0], [293, 919, 280, 271, 0], [583, 928, 293, 258, 0], [880, 939, 358, 251, 0],
	],
	"bosses_avalon": [
		[14, 8, 255, 265, 0], [320, 52, 283, 215, 0], [627, 68, 297, 189, 0], [943, 4, 325, 266, -1],
		[6, 302, 252, 265, 0], [290, 348, 310, 217, 0], [618, 357, 301, 185, 0], [934, 302, 334, 265, -1],
		[21, 589, 204, 282, 0], [309, 623, 261, 249, 0], [624, 622, 264, 237, 0], [906, 628, 355, 244, 0],
		[22, 893, 225, 322, 0], [293, 917, 304, 281, 0], [623, 925, 292, 261, 0], [929, 933, 335, 271, 0],
	],
	# tools/art/build_frontier_bosses.py 產生(每格 320×320,地面線在第 312 列;切割框四邊各留 1 px 透明;第 5 個數字把緊排的圖移回格子中線)。
	"bosses/crow_king": [[26, 96, 270, 217, -3], [321, 128, 307, 179, -3], [653, 19, 287, 278, 1], [965, 54, 288, 246, -5]],
	"bosses/moon_wolf": [[18, 90, 258, 223, 1], [293, 124, 289, 185, -3], [599, 115, 292, 176, -9], [908, 124, 353, 186, -7]],
	"bosses/jellyfish_queen": [[41, 40, 200, 273, -2], [281, 46, 249, 236, -34], [570, 45, 292, 211, -44], [902, 42, 334, 260, -25]],
	"bosses/azure_salamander": [[19, 92, 275, 221, 0], [312, 115, 280, 191, -20], [610, 117, 292, 188, -30], [920, 108, 338, 205, -26]],
	"story_cast": [
		[7, 3, 264, 282, 0], [310, 3, 273, 282, 0], [633, 3, 269, 274, 0], [940, 12, 321, 276, 0],
		[3, 311, 255, 283, 0], [306, 316, 268, 277, 0], [616, 315, 286, 277, 0], [919, 321, 342, 274, 0],
		[23, 623, 202, 265, 0], [305, 625, 237, 256, 0], [618, 639, 267, 242, 0], [931, 615, 319, 259, 0],
		[14, 967, 274, 237, 0], [329, 950, 267, 254, 0], [641, 929, 276, 275, 0], [945, 918, 297, 286, 0],
	],
	"extra_cast": [
		[53, 13, 321, 424, 0], [462, 39, 362, 394, 0], [934, 25, 359, 409, 0], [1349, 11, 405, 429, 0],
		[42, 580, 372, 221, 0], [461, 512, 399, 299, 0], [914, 463, 315, 384, 0], [1353, 459, 335, 387, 0],
	],
	"hero_sheet": [
		[38, 30, 296, 391, 0], [487, 17, 288, 406, 0], [925, 44, 360, 352, 0], [1372, 48, 364, 365, 0],
		[34, 464, 314, 391, 0], [430, 523, 479, 331, 0], [931, 448, 317, 415, 0], [1339, 662, 390, 190, 0],
	],
}

static var _textures: Dictionary = {}
static var _cells: Dictionary = {}

static func texture(id: String) -> Texture2D:
	if not _textures.has(id):
		if id == "title_art":
			var hd_title := HdArt.title_art()
			if hd_title != null:
				_textures[id] = hd_title
				return hd_title
		if id.begins_with("motion/"):
			HdArt.sprite_sheet(id)      # 連同高清版一起預先載入,第一次出招才不會卡一下
		var webp := ROOT + id + ".webp"
		var png := ROOT + id + ".png"
		var path := webp if (id.begins_with("characters/") or ResourceLoader.exists(webp)) else png
		_textures[id] = load(path) if ResourceLoader.exists(path) else null
	return _textures[id] as Texture2D

static func cell(id: String, column: int, row: int, columns: int = 4, rows: int = 4) -> Texture2D:
	var key := Vector4i(column, row, columns, rows)
	if not _cells.has(id):
		_cells[id] = {}
	var cells: Dictionary = _cells[id]
	if not cells.has(key):
		var sheet := texture(id)
		if sheet == null:
			return null
		var dim := sheet.get_size() / Vector2(columns, rows)
		var tex := AtlasTexture.new()
		tex.atlas = sheet
		# Fractional grid dimensions are intentional: generated PNG sizes need not divide evenly.
		var inset := Vector2.ZERO if id.begins_with("motion/") else Vector2.ONE
		tex.region = Rect2(Vector2(column, row) * dim + inset, dim - inset * 2)
		var row_bounds: Array = ROW_CUTS.get(id, [])
		if not row_bounds.is_empty():
			tex.region.position.y = sheet.get_height() * row_bounds[row] + inset.y
			tex.region.size.y = sheet.get_height() * (row_bounds[row+1] - row_bounds[row]) - 2 * inset.y
		if CAST_CUTS.has(id):
			var cut: Array = CAST_CUTS[id][row * columns + column]
			var grid := tex.region
			tex.region = Rect2(cut[0], cut[1], cut[2], cut[3])
			tex.set_meta(&"atlas_shift", float(cut[4]))
			var delta := tex.region.position - Vector2(cut[4], 0) - grid.position
			tex.set_meta(&"registration", Rect2(delta / grid.size, tex.region.size / grid.size))
		elif FIXED_CUTS.has(id):
			tex.region = FIXED_CUTS[id].get(Vector2i(column, row), tex.region)
		tex.filter_clip = true
		# 有 2 倍高清版時記下來;真正要畫的時候才用 fine() 取出高清的那一格。
		# 這一格本身仍指向原圖:格子大小、掛點、腳底基準線與既有合約都不變。
		if HdArt.has_sprite_sheet(id):
			tex.set_meta(&"fine_id", id)
		if HdArt.has_form(id):
			tex.set_meta(&"form_id", id)
		cells[key] = tex
	return cells[key] as Texture2D


## 繪製用:有高清版就傳回高清的那一格,否則傳回原圖。畫進同一個矩形,位置完全相同。
## 高清圖在第一次要畫的時候才載入(戰鬥角色另外在進場時預先載入),只看縮圖的畫面不會多佔記憶體。
static func fine(tex: Texture2D) -> Texture2D:
	if tex == null or not tex.has_meta(&"fine_id"):
		return tex
	if not HdArt.sprites_enabled:
		return tex
	if not tex.has_meta(&"fine"):
		var cell_tex := tex as AtlasTexture
		var sharp_sheet := HdArt.sprite_sheet(String(tex.get_meta(&"fine_id")))
		if cell_tex == null or cell_tex.atlas == null or sharp_sheet == null:
			tex.remove_meta(&"fine_id")
			return tex
		var grow := sharp_sheet.get_size() / cell_tex.atlas.get_size()
		var sharp := AtlasTexture.new()
		sharp.atlas = sharp_sheet
		sharp.region = Rect2(cell_tex.region.position * grow, cell_tex.region.size * grow)
		sharp.filter_clip = true
		tex.set_meta(&"fine", sharp)
	return tex.get_meta(&"fine") as Texture2D


## 戰鬥繪製用(v1.4):與 fine() 相同的那一格,另外帶著立體受光圖,角色的著色器才能讓光順著形狀打上去。
## 沒有受光圖、或關掉受光時,結果與 fine() 完全相同。格子的位置與大小不變。
static func lit(tex: Texture2D) -> Texture2D:
	var drawn := fine(tex)
	if tex == null or not tex.has_meta(&"form_id") or not HdArt.form_enabled:
		return drawn
	var cell_tex := drawn as AtlasTexture
	if cell_tex == null or cell_tex.atlas == null:
		return drawn
	var slot := &"lit" if drawn != tex else &"lit_base"
	if not tex.has_meta(slot):
		var sheet := HdArt.lit_sheet(String(tex.get_meta(&"form_id")), cell_tex.atlas)
		if sheet == cell_tex.atlas:
			tex.remove_meta(&"form_id")
			return drawn
		var wrapped := AtlasTexture.new()
		wrapped.atlas = sheet
		wrapped.region = cell_tex.region
		wrapped.filter_clip = cell_tex.filter_clip
		tex.set_meta(slot, wrapped)
	return tex.get_meta(slot) as Texture2D


static func actor(code: String, pose: int = 0) -> Texture2D:
	if code == "camp_goldie" or code == "scarecrow_archer":
		return cell("extra_cast", clampi(pose, 0, 3), 1 if code == "camp_goldie" else 0, 4, 2)
	if code.begins_with("fx:"):
		if MOTION_OBJECTS.has(code):
			return object_icon(code)
		var i: int = FX.get(code.trim_prefix("fx:"), 0)
		return cell("fx_sheet", i % 4, i / 4)
	if code == "goldie":
		return cell("hero_sheet", pose % 4, pose / 4, 4, 2)
	if not CAST.has(code):
		return null
	var entry: Array = CAST[code]
	return cell(entry[0], clampi(pose, 0, 3), entry[1], 4, int(entry[2]) if entry.size() > 2 else 4)

static func world(chapter: int, level: int) -> Texture2D:
	var c := clampi(chapter, 1, WORLDS.size())
	var rooms: Array = WORLDS[c - 1]
	var l := clampi(level, 0, rooms.size() - 1)
	var hd_key := "hd_world:%d:%d" % [c, l]
	if _cells.has(hd_key):
		return _cells[hd_key] as Texture2D
	var hd_sheet := HdArt.arena(String(rooms[l]))
	if hd_sheet != null:
		var wrapped := AtlasTexture.new()
		wrapped.atlas = hd_sheet
		wrapped.region = Rect2(Vector2.ZERO, hd_sheet.get_size())
		wrapped.filter_clip = true
		_cells[hd_key] = wrapped
		return wrapped
	if c > ChapterLooks.PAINTED:
		# 第二部沒有自己的舊版場景圖集:用同一個場景在前六章的那一格。
		for painted in ChapterLooks.PAINTED:
			var at: int = (WORLDS[painted] as Array).find(rooms[l])
			if at >= 0:
				return cell("chapter_%d" % (painted + 1), at % 3, at / 3, 3, 2)
		c = ChapterLooks.of(c)
		l = clampi(l, 0, 5)
	return cell("chapter_%d" % c, l % 3, l / 3, 3, 2)

const HUD_EMBLEMS: Dictionary = {
	"icon_heart": 0, "level_shield": 1, "icon_exp": 2, "icon_paw": 3,
	"icon_snack": 4, "icon_wave": 5, "icon_trophy": 6, "camp_heart_bubble": 7,
}

static func ui_icon(id: String) -> Texture2D:
	var normalized := id.replace("star_big_", "star_").replace("star_small_", "star_")
	if HUD_EMBLEMS.has(normalized) and ResourceLoader.exists(ROOT + "ui/hud_emblems.webp"):
		var idx: int = HUD_EMBLEMS[normalized]
		return cell("ui/hud_emblems", idx % 4, idx / 4, 4, 2)
	if not UI.has(normalized):
		return null
	var i: int = UI[normalized]
	return cell("ui_icons", i % 4, i / 4)

## 第 chapter 章有幾個場景(第一部 6 個,第二部 4 個)。
static func world_count(chapter: int) -> int:
	return (WORLDS[clampi(chapter, 1, WORLDS.size()) - 1] as Array).size()


## 第 chapter 章第 level 關(0 起算)的場景 id。
static func world_name(chapter: int, level: int) -> String:
	var rooms: Array = WORLDS[clampi(chapter, 1, WORLDS.size()) - 1]
	return String(rooms[clampi(level, 0, rooms.size() - 1)])


## 這一章的代表色(第二部沿用 ChapterLooks 指定的那一章)。
static func chapter_color(chapter: int) -> Color:
	return CHAPTER_COLORS[ChapterLooks.of(chapter) - 1]


static func world_id(id: String) -> Vector2i:
	for c in WORLDS.size():
		var i: int = WORLDS[c].find(id)
		if i >= 0:
			return Vector2i(c + 1, i)
	return Vector2i.ZERO

static func story(id: String) -> Texture2D:
	var hd_panel := HdArt.story(id)
	if hd_panel != null:
		return hd_panel
	for c in STORY.size():
		var index: int = STORY[c].find(id)
		if index >= 0:
			return cell("story_%d" % (c + 1), index % 4, index / 4, 4, 2)
	return null

static func actor_id(frames: SpriteFrames) -> String:
	if frames == null:
		return ""
	var path := frames.resource_path
	if path.is_empty():
		var names := frames.get_animation_names()
		if not names.is_empty() and frames.get_frame_count(names[0]) > 0:
			var tex := frames.get_frame_texture(names[0], 0) as AtlasTexture
			if tex != null and tex.atlas != null:
				path = tex.atlas.resource_path
	if path.contains("camp_goldie_tail"):
		return "hide_tail"
	if path.contains("camp_goldie"):
		return "camp_goldie"
	if path.begins_with("res://assets/sprites/"):
		return path.trim_prefix("res://assets/sprites/").get_slice("/", 0)
	if path.begins_with("res://assets/fx/"):
		var code := path.trim_prefix("res://assets/fx/").get_slice("/", 0)
		if FX.has(code):
			return "fx:" + code
	return ""

static func pose(code: String, anim: StringName, frame: int) -> int:
	if code == "goldie":
		if anim in [&"down", &"sleep", &"rest", &"blink"]:
			return 7
		if anim in [&"victory", &"happy", &"celebrate"]:
			return 6
		if anim == &"run":
			return 2 + frame % 2
		if anim in [&"attack", &"ultimate"]:
			return 4 + mini(1, frame)
		return frame % 2
	if anim == &"run" or anim == &"dash":
		return 1 + frame % 2
	if anim in [&"attack", &"guard", &"slam", &"cast", &"play", &"throw", &"breath", &"roar", &"slash", &"heal", &"zap", &"ink", &"summon", &"open"]:
		return 3
	return 0


static func hero(id: StringName, pose_index: int = 0) -> Texture2D:
	if id == &"knight":
		return actor("goldie", pose_index)
	var row := (0 if id == &"mage" else 2) + pose_index / 4
	return cell("hero_classes", pose_index % 4, row, 4, 4)


static func motion_pose(id: StringName, index: int) -> Texture2D:
	return cell("motion/" + String(id), index % 3, index / 3, 3, 3)


static func stride_phase(sprite: AnimatedSprite2D, frame_count: int, poses: int) -> int:
	# The existing movement clock also owns slow motion, hit-stop and pause.
	var cycle := (sprite.frame + sprite.frame_progress) / frame_count
	return clampi(floori(poses * cycle), 0, poses - 1)


static func hero_stride(id: StringName, phase: int) -> Texture2D:
	return cell("motion/stride_" + String(id), phase % 4, phase / 4, 4, 2)


## v1.4 順暢動作圖(flow):既有姿勢之間補上的中間畫格,由 tools/art/build_motion_flow.py 產生。
## 每三格(或每兩格)的第一格就是原本的姿勢;沒有這張圖時傳回 null,呼叫端改用原本的姿勢。
const FLOW_STRIDE_PHASES := 24
const FLOW_VERTICAL_PHASES := 8
const FLOW_DIAGONAL_CELLS: Array[int] = [0, 1, 2, 3, 4, 3, 2, 1]
const FLOW_ATTACK_STEPS := 6
## 出手的姿勢先停住這麼多格動畫,之後每 FLOW_ATTACK_PACE 格換一張,一路順到收招。
const FLOW_ATTACK_HOLD := 1.2
const FLOW_ATTACK_PACE := 0.4

static func flow_stride(id: StringName, phase: int) -> Texture2D:
	var step := posmod(phase, FLOW_STRIDE_PHASES)
	return cell("motion/flow_stride_" + String(id), step % 6, step / 6, 6, 4)


## view:0 是正面(往下跑),1 是背面(往上跑)。
static func flow_vertical(id: StringName, view: int, phase: int) -> Texture2D:
	var step := posmod(phase, FLOW_VERTICAL_PHASES)
	return cell("motion/flow_vertical_" + String(id), step % 4, clampi(view, 0, 1) * 2 + step / 4, 4, 4)


static func flow_diagonal(character: StringName, rear: bool, beat: int) -> Texture2D:
	return cell("motion/flow_diagonal_" + String(character), FLOW_DIAGONAL_CELLS[posmod(beat, 8)], int(rear), 5, 2)


static func flow_attack(id: StringName, step: int) -> Texture2D:
	var index := clampi(step, 0, FLOW_ATTACK_STEPS - 1)
	return cell("motion/flow_attack_" + String(id), index % 3, index / 3, 3, 2)


## 出招動畫的進度(第幾格加上格內進度)換成 flow_attack 的第幾張。
static func flow_attack_step(beat: float) -> int:
	if beat < FLOW_ATTACK_HOLD:
		return 0
	return clampi(1 + floori((beat - FLOW_ATTACK_HOLD) / FLOW_ATTACK_PACE), 1, FLOW_ATTACK_STEPS - 1)


## 同伴、小怪、尊爵角色的順暢跑步圖(tools/art/build_cast_flow.py):這些角色只有兩個跑步姿勢,
## 每列四格是「姿勢一、補間、補間、姿勢二」,來回播放。沒有這張圖時傳回 null,呼叫端改用原本的姿勢。
const FLOW_PAIR_CELLS: Array[int] = [0, 1, 2, 3, 2, 1]
## 有順暢跑步圖的圖集 → 圖裡有幾列角色。
const FLOW_CAST_SHEETS := {"party_sheet": 4, "foes_meadow": 4, "foes_magic": 4, "foes_elements": 4, "extra_cast": 1}
## 尊爵角色圖(4×4)的跑步列:側面、正面、背面 → 順暢圖的第幾列。
const FLOW_RUN_VIEWS := {0: 0, 2: 1, 3: 2}

## beat 是動畫時鐘(第幾格 + 這一格播到哪):原本偶數格畫姿勢一、奇數格畫姿勢二,
## 這裡把兩個原姿勢留在各自那一格的正中間,前後各讓出三分之一給補間。
static func flow_pair_step(beat: float) -> int:
	return FLOW_PAIR_CELLS[posmod(floori((beat - 1.0 / 3.0) * 3.0), 6)]

## 補間圖的每一格都是「原格子置中、四周留邊」的畫布:記下它相對於原格子的位置,畫的時候腳底才會對在同一處。
static func _flow_registered(id: String, column: int, row: int, rows: int, grid: Vector2) -> Texture2D:
	var tex := cell(id, column, row, 4, rows)
	if tex != null and not tex.has_meta(&"registration"):
		var side := tex.get_size()
		var pad := ((side - grid.round()) * 0.5).floor()
		tex.set_meta(&"registration", Rect2(-pad / grid, side / grid))
	return tex

static func flow_actor(code: String, beat: float) -> Texture2D:
	var sheet := ""
	var row := 0
	var source_rows := 4
	if code == "scarecrow_archer":
		sheet = "extra_cast"
		source_rows = 2
	elif CAST.has(code):
		var entry: Array = CAST[code]
		sheet = entry[0]
		row = entry[1]
	if not FLOW_CAST_SHEETS.has(sheet):
		return null
	var id := "motion/flow_" + sheet
	var source := texture(sheet)
	if source == null or texture(id) == null:
		return null
	return _flow_registered(id, flow_pair_step(beat), row, int(FLOW_CAST_SHEETS[sheet]), source.get_size() / Vector2(4, source_rows))

static func flow_run(character: StringName, view: int, beat: float) -> Texture2D:
	var id := "motion/flow_run_" + String(character)
	var source := texture("characters/%s_motion" % character)
	if source == null or texture(id) == null:
		return null
	return _flow_registered(id, flow_pair_step(beat), clampi(view, 0, 2), 3, source.get_size() / 4.0)

## 走位角色(鬥牛犬、稻草人、稻草人弓兵)斜向兩步之間的順暢圖:正面一列、背面一列。
static func flow_walk(code: String, rear: bool, beat: float) -> Texture2D:
	var id := "motion/flow_walk_" + code
	if texture(id) == null:
		return null
	return cell(id, flow_pair_step(beat), int(rear), 4, 2)

static func companion_guard_pose(index: int) -> Texture2D:
	return cell("motion/companion_guard", clampi(index, 0, 3), 0, 4, 1)


static func scarecrow_swing(facing: Vector2, beat: int) -> Texture2D:
	return cell("motion/scarecrow_swing", beat, _facing_row(facing), 4, 3)


static func archer_draw_view(facing: Vector2) -> int:
	# Normalizing a diagonal between two world positions may round only one axis.
	if is_equal_approx(absf(facing.x), absf(facing.y)):
		return 0
	return _facing_row(facing)


static func _facing_row(facing: Vector2) -> int:
	if absf(facing.y) > absf(facing.x):
		return 1 if facing.y > 0.0 else 2
	return 0


static func field_chest(tier: int, animation: StringName, frame: int) -> Texture2D:
	var column := 1 + clampi(frame, 0, 2) if animation == &"open" else 0
	return cell("motion/field_chests", column, clampi(tier, 0, 2), 4, 3)


static func prepare_combat_paint(id: StringName) -> void:
	# Load at actor setup so the first impact or pickup doesn't open a new sheet.
	texture("motion/" + String(id))
	texture("motion/stride_" + String(id))
	texture("motion/flow_stride_" + String(id))
	texture("motion/flow_attack_" + String(id))
	texture("motion/reactions")
	texture("motion/effects")
	texture("combat/class_light")
	texture("motion/objects")


## Rows are prepared as registered drawings with a common baseline in each cell.
## flow:用補了中間畫格的順暢動作圖(「減少動態」開著時不用,維持原本的姿勢)。
static func hero_motion(id: StringName, sprite: AnimatedSprite2D, frame_count: int, flow: bool = false) -> Texture2D:
	var index: int
	match sprite.animation:
		&"idle":
			if sprite.frame == 3:
				return cell("motion/reactions", 0, HeroClasses.IDS.find(id), 3, 3)
			index = 0
		&"run":
			if flow:
				var smooth := flow_stride(id, stride_phase(sprite, frame_count, FLOW_STRIDE_PHASES))
				if smooth != null:
					return smooth
			return hero_stride(id, stride_phase(sprite, frame_count, 8))
		&"attack":
			# GoldiePlayer pauses on frame zero during windup and resumes it on the real release.
			if sprite.frame == 0 and not sprite.is_playing():
				index = 5
			else:
				if flow:
					var follow := flow_attack(id, flow_attack_step(sprite.frame + sprite.frame_progress))
					if follow != null:
						return follow
				index = 6 + clampi(sprite.frame - 1, 0, 2)
		&"hurt", &"victory", &"sleep":
			var column := [&"hurt", &"victory", &"sleep"].find(sprite.animation)
			return cell("motion/reactions", column, HeroClasses.IDS.find(id), 3, 3)
		_:
			return hero(id, pose("goldie", sprite.animation, sprite.frame))
	return motion_pose(id, index)


enum Light { CHARGE, TRAIL, IMPACT }

# Hand-painted columns have uneven gutters. Keep each flash centred at the
# actual point of contact, excluding neighbouring strokes and stray sparks.
static func class_light(role: StringName, phase: Light) -> Texture2D:
	var row := HeroClasses.IDS.find(HeroClasses.valid_id(role))
	return cell("combat/class_light", phase, row, 3, 3)


static func action_effect(row: int, frame: int) -> Texture2D:
	return cell("motion/effects", clampi(frame, 0, 3), row, 4, 3)


static func object_icon(id: String) -> Texture2D:
	if not MOTION_OBJECTS.has(id):
		return null
	var index: int = MOTION_OBJECTS[id]
	return cell("motion/objects", index % 3, index / 3, 3, 3)


static func character_pose(id: StringName, pose_index: int) -> Texture2D:
	return cell("characters/%s_motion" % id, pose_index % 4, pose_index / 4, 4, 4)

static func character_motion_pose(sprite: AnimatedSprite2D, facing: Vector2) -> int:
	var anim := sprite.animation
	if anim in [&"sleep", &"down", &"rest", &"blink"]:
		return 11
	if anim in [&"victory", &"happy", &"celebrate"]:
		return 7
	if anim == &"ultimate":
		return 6
	if anim == &"attack":
		return 3 + mini(2, sprite.frame)
	if absf(facing.y) > absf(facing.x) * 1.4:
		var row := 8 if facing.y > 0.0 else 12
		return row + (1 + sprite.frame % 2 if anim == &"run" else 0)
	return 1 + sprite.frame % 2 if anim == &"run" else 0
