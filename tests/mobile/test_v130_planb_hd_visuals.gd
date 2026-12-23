extends "res://tests/framework/test_case.gd"
## v1.3.0 Plan B Batch 1 Ultra-HD Storybook Overhaul regression tests.


func test_hd_title_and_ch1_arenas_resolve_at_2k_resolution() -> void:
	StoryArt._textures.clear()
	StoryArt._cells.clear()
	HdArt.clear_cache()

	var title := StoryArt.texture("title_art")
	assert_not_null(title, "HD title_art must load")
	assert_eq(title.get_size(), Vector2(1080, 1920), "Title art must resolve Plan B 1080x1920")

	for ch in [1, 2, 3]:
		for lvl in 6:
			var world_tex := StoryArt.world(ch, lvl) as AtlasTexture
			assert_not_null(world_tex, "Ch.%d stage %d arena must load as AtlasTexture" % [ch, lvl])
			assert_eq(world_tex.region.size, Vector2(1080, 1920), "Ch.%d stage %d must use Plan B 1080x1920 HD arena" % [ch, lvl])

	var throne := StoryArt.world(6, 3) as AtlasTexture
	assert_not_null(throne, "Ch.6 throne_hall must load as AtlasTexture")
	assert_eq(throne.region.size, Vector2(1080, 1920), "Ch.6 throne_hall must use Plan B 1080x1920 HD arena")

	# Non-upgraded arenas (Ch.4-5) must seamlessly fall back to legacy atlas cells.
	var legacy_ch4 := StoryArt.world(4, 0) as AtlasTexture
	assert_not_null(legacy_ch4, "Ch.4-1 must gracefully fall back to legacy chapter_4.png")
	assert_true(legacy_ch4.region.size.x > 200.0 and legacy_ch4.region.size.y > 500.0)


func test_hd_story_skins_and_knight_codex_resolve_with_scaled_crops() -> void:
	var ending := StoryArt.story("ending_3")
	assert_not_null(ending, "HD ending_3 storybook illustration must load")
	assert_eq(ending.get_size(), Vector2(1344, 1008), "ending_3 must resolve at 1344x1008")

	for sid: String in ["royal_coronation", "sakura_samurai", "starlight_astral"]:
		var skin := WardrobeService.custom_art_texture(sid)
		assert_not_null(skin, "HD skin %s must load" % sid)
		assert_eq(skin.get_size(), Vector2(1536, 768), "Skin %s must resolve at 1536x768 (3x exact)" % sid)
		var portrait := WardrobeService.portrait_texture(sid) as AtlasTexture
		assert_not_null(portrait, "Skin %s portrait must build AtlasTexture" % sid)
		assert_true(portrait.region.size.x >= 500.0, "Skin %s portrait crop must scale proportionally to HD" % sid)
		assert_true(Rect2(Vector2.ZERO, skin.get_size()).encloses(portrait.region), "Scaled portrait crop must stay within HD bounds")

	var knight := HeroClassSelect._codex_banner(&"knight")
	assert_not_null(knight, "HD knight codex splash must load")
	assert_eq(knight.get_size(), Vector2(1440, 810), "Knight codex must resolve at 1440x810")
	var scaled_crop := HeroClassSelect._scaled_portrait_crop(&"knight", knight)
	assert_true(scaled_crop.size.x > 400.0, "Knight portrait crop must scale proportionally to HD")
	assert_true(Rect2(Vector2.ZERO, knight.get_size()).encloses(scaled_crop), "Knight crop must stay within HD bounds")

	# All 6 main selection heroes must scale from 720x240 base without exceeding texture bounds.
	for hid: StringName in HeroClassSelect.SELECTION_IDS:
		var banner := HeroClassSelect._codex_banner(hid)
		assert_not_null(banner, "Hero banner %s must load" % hid)
		var region := HeroClassSelect._scaled_portrait_crop(hid, banner)
		assert_true(Rect2(Vector2.ZERO, banner.get_size()).encloses(region), "Scaled portrait crop for %s must stay within bounds" % hid)


func test_world_skin_installs_atmosphere_shader_and_mipmap_filtering() -> void:
	var world := Node2D.new()
	world.set_script(load("res://ui/illustrated/world_skin.gd"))
	world.set("chapter", 1)
	world.set("level", 0)
	add_child(world)
	await get_tree().process_frame

	assert_eq(world.texture_filter, CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, "WorldSkin must use LINEAR_WITH_MIPMAPS")
	var mat := world.material as ShaderMaterial
	assert_not_null(mat, "WorldSkin must install Plan B atmosphere ShaderMaterial")
	assert_not_null(mat.shader, "Atmosphere shader must compile cleanly")
	assert_true(float(mat.get_shader_parameter(&"ray_strength")) > 0.05, "Volumetric sunbeams must be active")

	EventBus.ultimate_used.emit()
	await get_tree().process_frame
	assert_true(float(mat.get_shader_parameter(&"combat_glow")) > 0.1, "Ultimate must trigger arena combat light pulse")
	world.queue_free()
	await get_tree().process_frame


func test_ios_120hz_and_hd_manifest_integrity() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/ios/allow_high_refresh_rate"), true)
	assert_true(FileAccess.file_exists("res://docs/HD_ART_MANIFEST.json"), "HD_ART_MANIFEST.json must exist")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://docs/HD_ART_MANIFEST.json"))
	assert_true(parsed is Dictionary, "HD_ART_MANIFEST.json must be valid JSON")
	var assets: Array = (parsed as Dictionary).get("assets", [])
	var batch_one := assets.filter(func(asset: Dictionary) -> bool: return String(asset.get("batch", "")) == "planb_batch_1_v130")
	assert_eq(batch_one.size(), 13, "Batch 1 must ship 13 verified Ultra-HD assets")
	var batch_2a := assets.filter(func(asset: Dictionary) -> bool: return String(asset.get("batch", "")) == "planb_batch_2a_v141_arenas")
	assert_eq(batch_2a.size(), 12, "Batch 2A must ship 12 verified Ch.2-Ch.3 2K arenas")
