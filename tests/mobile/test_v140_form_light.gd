extends "res://tests/line_a/combat_test_base.gd"
## v1.4 立體受光:角色帶著由既有的畫推算出的受光圖,光順著身體的形狀打上去。
## 只改「怎樣畫」:格子的位置與大小、高清圖、數值與亂數都不變;關掉之後畫面回到原樣。

const SHADERS: Array[String] = [
	"res://game/actors/enemies/hit_flash.gdshader",
	"res://ui/illustrated/hero_ink.gdshader",
	"res://ui/illustrated/boss_living.gdshader",
]


func before_each() -> void:
	FormLight.muted = false
	HdArt.form_enabled = true
	HdArt.sprites_enabled = true


func after_each() -> void:
	FormLight.muted = false
	HdArt.form_enabled = true
	HdArt.sprites_enabled = true
	FormLight.apply(0)
	await super()


func test_every_combat_sheet_has_a_form_map_matching_its_layout() -> void:
	var ids: Array[String] = ["hero_sheet", "extra_cast", "party_sheet", "foes_meadow", "foes_magic", "foes_elements",
		"bosses_royal", "bosses_avalon", "bosses/crow_king", "bosses/moon_wolf", "bosses/jellyfish_queen",
		"bosses/azure_salamander", "motion/knight", "motion/mage", "motion/archer", "motion/reactions",
		"motion/flow_stride_knight", "motion/flow_party_sheet", "motion/flow_foes_meadow", "motion/companion_guard"]
	for id in ids:
		assert_true(HdArt.has_form(id), "%s 有受光圖" % id)
		var map := HdArt.form(id)
		var sheet := StoryArt.texture(id)
		assert_not_null(map, "%s 的受光圖載得進來" % id)
		assert_not_null(sheet)
		if map != null and sheet != null:
			assert_eq(map.get_size(), sheet.get_size(), "%s 的受光圖與原圖同版面" % id)
	for id: String in ["motion/effects", "motion/objects", "fx_sheet", "ui_icons"]:
		assert_false(HdArt.has_form(id), "%s 不是角色,不需要受光圖" % id)


func test_form_map_is_flat_outside_the_body_and_thick_inside() -> void:
	var image := HdArt.form("motion/knight").get_image()
	if image.is_compressed():
		image.decompress()
	var corner := image.get_pixel(2, 2)
	assert_almost_eq(corner.r, 0.5, 0.03, "身體以外正對鏡頭")
	assert_almost_eq(corner.g, 0.5, 0.03)
	assert_true(corner.b < 0.05, "身體以外厚度是 0")
	var thick := 0.0
	var tilted := 0.0
	for y in range(0, image.get_height(), 3):
		for x in range(0, image.get_width(), 3):
			var p := image.get_pixel(x, y)
			thick = maxf(thick, p.b)
			tilted = maxf(tilted, Vector2(p.r - 0.5, p.g - 0.5).length() * 2.0)
	assert_true(thick > 0.9, "身體中央是厚的")
	assert_true(tilted > 0.7, "輪廓附近有明顯的斜度,輪廓光才打得上去")


func test_lit_cell_carries_the_form_map_without_moving_the_painting() -> void:
	var cell := StoryArt.cell("motion/knight", 0, 0, 4, 3)
	var sharp := StoryArt.fine(cell) as AtlasTexture
	var drawn := StoryArt.lit(cell) as AtlasTexture
	assert_not_null(drawn)
	assert_ne(drawn, sharp, "戰鬥繪製用的是另外包好的一格")
	assert_eq(drawn.region, sharp.region, "格子的位置與大小不變")
	var canvas := drawn.atlas as CanvasTexture
	assert_not_null(canvas, "這一格帶著受光圖")
	assert_eq(canvas.diffuse_texture, sharp.atlas, "畫本身仍是同一張高清圖")
	assert_eq(canvas.normal_texture, HdArt.form("motion/knight"))
	assert_eq(canvas.get_size(), sharp.atlas.get_size())
	assert_eq(StoryArt.lit(cell), drawn, "同一格只建立一次")
	assert_true((StoryArt.fine(cell) as AtlasTexture).atlas is CompressedTexture2D, "fine() 的合約不變")
	# 沒有高清版的圖(小怪)一樣帶得到受光圖。
	var foe := StoryArt.actor("scarecrow", 0)
	var foe_drawn := StoryArt.lit(foe) as AtlasTexture
	assert_true(foe_drawn.atlas is CanvasTexture, "小怪也有受光圖")
	assert_eq(foe_drawn.region, (StoryArt.fine(foe) as AtlasTexture).region)


func test_lit_falls_back_to_the_plain_cell() -> void:
	var cell := StoryArt.cell("motion/mage", 1, 0, 4, 3)
	HdArt.form_enabled = false
	assert_eq(StoryArt.lit(cell), StoryArt.fine(cell), "關掉受光時與 fine() 完全相同")
	HdArt.form_enabled = true
	assert_true((StoryArt.lit(cell) as AtlasTexture).atlas is CanvasTexture)
	HdArt.sprites_enabled = false
	var base := StoryArt.lit(cell) as AtlasTexture
	assert_eq(base.region, (cell as AtlasTexture).region, "關掉高清圖時包的是原圖那一格")
	assert_eq((base.atlas as CanvasTexture).diffuse_texture, (cell as AtlasTexture).atlas)
	HdArt.sprites_enabled = true
	var spark := StoryArt.actor("fx:spark", 0)
	assert_eq(StoryArt.lit(spark), StoryArt.fine(spark), "特效沒有受光圖,原樣傳回")
	assert_null(StoryArt.lit(null))


func test_each_chapter_has_its_own_light_and_unknown_chapters_use_the_default() -> void:
	var tuning := FormLight.TUNING
	assert_true(tuning.enabled)
	assert_eq(tuning.chapter_rims.size(), 6)
	assert_eq(tuning.chapter_shadows.size(), 6)
	var seen: Dictionary = {}
	for chapter in range(1, 7):
		FormLight.apply(chapter)
		assert_eq(FormLight.rim, tuning.chapter_rims[chapter - 1])
		assert_eq(FormLight.shadow, tuning.chapter_shadows[chapter - 1])
		seen[FormLight.rim] = true
	assert_eq(seen.size(), 6, "六章的輪廓光各不相同")
	FormLight.apply(0)
	assert_eq(FormLight.rim, tuning.rim, "不在 1 至 6 章時用預設")
	assert_eq(FormLight.key, Vector4(tuning.key_direction.x, tuning.key_direction.y, tuning.shade, tuning.highlight))
	assert_true(tuning.key_direction.y < 0.0, "主光從上方來")


func test_arena_applies_the_light_of_its_chapter() -> void:
	var before := GameState.chapter
	GameState.chapter = 5
	make_arena()
	assert_eq(FormLight.rim, FormLight.TUNING.chapter_rims[4], "進場時套用這一章的光")
	arena.setup_stage_props(2, 0)
	assert_eq(FormLight.rim, FormLight.TUNING.chapter_rims[1], "換關時跟著換")
	GameState.chapter = before


func test_switching_it_off_in_data_or_for_comparison_removes_the_maps() -> void:
	var off := FormLight.TUNING.duplicate() as FormLightTuning
	off.enabled = false
	FormLight.apply(1, off)
	assert_false(HdArt.form_enabled, "資料檔關掉後不帶受光圖")
	var cell := StoryArt.cell("motion/archer", 0, 0, 4, 3)
	assert_eq(StoryArt.lit(cell), StoryArt.fine(cell))
	FormLight.apply(1)
	assert_true(HdArt.form_enabled)
	FormLight.muted = true
	FormLight.apply(1)
	assert_false(HdArt.form_enabled, "對照用的開關也關得掉")


func test_actor_shaders_read_the_form_map_and_the_project_registers_the_light() -> void:
	for key: String in ["dk_form_key", "dk_form_shadow", "dk_form_rim"]:
		assert_true(ProjectSettings.has_setting("shader_globals/" + key), "全域著色器參數 %s 登記在專案設定" % key)
	for path in SHADERS:
		var code := (load(path) as Shader).code
		assert_true(code.contains("NORMAL_TEXTURE") and code.contains("form_lit(") and code.contains("form_energy("),
			"%s 用受光圖打光" % path)
		assert_true(code.contains("energy_lit("), "%s 對沒有受光圖的東西保留原本的畫法" % path)
	var shared := (load("res://ui/illustrated/scene_light.gdshaderinc") as ShaderInclude).code
	assert_true(shared.contains("dk_scene_light"), "受光與場上的光共用同一個總開關")


func test_fighters_are_drawn_with_lit_cells_and_combat_is_untouched() -> void:
	make_arena()
	var foe := spawn(&"scarecrow", player.global_position + Vector2(40, 0))
	await wait_frames(4)
	for body: Node in [player, foe]:
		var skin := body.find_child("IllustratedActor", true, false)
		assert_not_null(skin, "%s 有繪本外觀" % body.name)
		if skin != null:
			var tex: Texture2D = skin.get(&"_tex")
			assert_not_null(tex)
			assert_true((StoryArt.lit(tex) as AtlasTexture).atlas is CanvasTexture, "%s 畫出來時帶著受光圖" % body.name)
	arena.queue_free()
	await wait_frames(2)
	# 同一個場面,開與關受光:傷害與之後的亂數完全相同(先跑兩次開著的,確認場面本身是可重現的)。
	var first := await _duel(true)
	var again := await _duel(true)
	var flat := await _duel(false)
	assert_eq(again, first, "同樣的場面重跑,結果相同")
	assert_eq(flat, first, "開關受光,出手、傷害、忠誠度與之後的亂數都一樣")


func _duel(lit: bool) -> Array:
	FormLight.muted = not lit
	make_arena()
	seed(20261216)
	var near := spawn(&"scarecrow_elite", player.global_position + Vector2(40, 0))
	var far := spawn(&"scarecrow_elite", player.global_position + Vector2(0, -130))
	player.add_loyalty(999.0)
	player.use_ultimate()
	var frames := 0
	while player._ult_left >= 0.0 and frames < 200:
		await wait_physics(1)
		frames += 1
	var result := [frames, near.hp, far.hp, player.loyalty, randi(), HdArt.form_enabled]
	arena.queue_free()
	await wait_frames(2)
	result[5] = result[5] == lit
	return result
