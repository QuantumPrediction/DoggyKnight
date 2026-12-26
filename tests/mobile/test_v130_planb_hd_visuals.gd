extends "res://tests/framework/test_case.gd"
## v1.3.0 Plan B Batch 1 Ultra-HD Storybook Overhaul regression tests.


func test_hd_title_and_ch1_arenas_resolve_at_2k_resolution() -> void:
	StoryArt._textures.clear()
	StoryArt._cells.clear()
	HdArt.clear_cache()

	var title := StoryArt.texture("title_art")
	assert_not_null(title, "HD title_art must load")
	assert_eq(title.get_size(), Vector2(1080, 1920), "Title art must resolve Plan B 1080x1920")

	for ch in range(1, 7):
		for lvl in 6:
			var world_tex := StoryArt.world(ch, lvl) as AtlasTexture
			assert_not_null(world_tex, "Ch.%d stage %d arena must load as AtlasTexture" % [ch, lvl])
			assert_eq(world_tex.region.size, Vector2(1080, 1920), "Ch.%d stage %d must use Plan B 1080x1920 HD arena" % [ch, lvl])

	# Fallback guard: unknown arena IDs must safely return null without crashing.
	assert_null(HdArt.arena("nonexistent_arena_guard"), "Unknown HD arena ID must return null")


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

	# All 6 main selection heroes must now resolve at 1440x810 2K with aspect-preserved portrait crops.
	for hid: StringName in HeroClassSelect.SELECTION_IDS:
		var banner := HeroClassSelect._codex_banner(hid)
		assert_not_null(banner, "Hero banner %s must load" % hid)
		assert_eq(banner.get_size(), Vector2(1440, 810), "Hero %s codex must resolve at 1440x810" % hid)
		var region := HeroClassSelect._scaled_portrait_crop(hid, banner)
		assert_true(region.size.x > 400.0, "Hero %s portrait crop must scale proportionally to HD" % hid)
		assert_true(region.size.x > region.size.y * 1.4, "Hero %s portrait crop must stay wide (no pillarbox)" % hid)
		assert_true(Rect2(Vector2.ZERO, banner.get_size()).encloses(region), "Scaled portrait crop for %s must stay within bounds" % hid)

	# Both Round Table legendary heroes (Lancelot Shiba & Tristan Corgi) must also resolve at 1440x810 2K.
	for rtid: StringName in [&"lancelot_shiba", &"tristan_corgi"]:
		var rt_banner := RoundTableHeroes.banner_texture(rtid)
		assert_not_null(rt_banner, "Round Table banner %s must load" % rtid)
		assert_eq(rt_banner.get_size(), Vector2(1440, 810), "Round Table %s banner must resolve at 1440x810" % rtid)
		var rt_portrait := RoundTableHeroes.portrait_texture(rtid) as AtlasTexture
		assert_not_null(rt_portrait, "Round Table %s portrait must build AtlasTexture" % rtid)
		assert_true(Rect2(Vector2.ZERO, rt_banner.get_size()).encloses(rt_portrait.region), "Round Table %s portrait crop in bounds" % rtid)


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
	var batch_2b := assets.filter(func(asset: Dictionary) -> bool: return String(asset.get("batch", "")) == "planb_batch_2b_v151")
	assert_eq(batch_2b.size(), 12, "Batch 2B must ship 12 verified 2K heroes + Ch.4 arenas")
	var batch_3 := assets.filter(func(asset: Dictionary) -> bool: return String(asset.get("batch", "")) == "planb_batch_3_v152")
	assert_eq(batch_3.size(), 12, "Batch 3 must ship 12 verified final Ch.4-6 2K arenas (36/36 complete)")


func test_art_order_05_spec_and_installed_hd_story_panels() -> void:
	assert_true(FileAccess.file_exists("res://docs/collab/art_order_05_spec.json"), "Art Order 05 spec JSON must exist")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://docs/collab/art_order_05_spec.json"))
	assert_true(parsed is Dictionary, "art_order_05_spec.json must parse as Dictionary")
	var panels: Array = (parsed as Dictionary).get("panels", [])
	assert_eq(panels.size(), 39, "Art Order 05 spec must cover all 38 StoryArt.STORY panels + round_table_homecoming")

	var manifest_parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://docs/HD_ART_MANIFEST.json"))
	var manifest_files: Dictionary = {}
	for entry in (manifest_parsed as Dictionary).get("assets", []):
		if entry is Dictionary:
			manifest_files[String(entry.get("file", ""))] = entry

	var spec_ids: Dictionary = {}
	var installed_count := 0
	for item in panels:
		assert_true(item is Dictionary)
		var p: Dictionary = item
		var pid := String(p.get("id", ""))
		assert_false(pid.is_empty(), "Every Art Order 05 panel must have an id")
		spec_ids[pid] = true
		var hd_rel := "assets/illustrated/hd/story/%s.webp" % pid
		if FileAccess.file_exists("res://" + hd_rel):
			installed_count += 1
			var tex := StoryArt.story(pid)
			assert_not_null(tex, "Installed HD story panel %s must load via StoryArt.story()" % pid)
			assert_eq(tex.get_size(), Vector2(1344, 1008), "Installed HD story panel %s must be exact 1344x1008" % pid)
			assert_true(manifest_files.has(hd_rel), "Installed HD story panel %s must be registered in HD_ART_MANIFEST.json" % hd_rel)
	assert_true(installed_count >= 1, "At least ending_3 style anchor must be installed")

	# Every panel declared in StoryArt.STORY plus round_table_homecoming must be in art_order_05_spec.json
	for chapter_panels in StoryArt.STORY:
		for pid in chapter_panels:
			assert_true(spec_ids.has(String(pid)), "StoryArt.STORY panel %s must appear in art_order_05_spec.json" % String(pid))
	assert_true(spec_ids.has("round_table_homecoming"), "Grand epilogue round_table_homecoming must appear in art_order_05_spec.json")


func test_hidden_title_cast_does_not_request_combat_art() -> void:
	var title := preload("res://ui/screens/title.tscn").instantiate()
	add_child(title)
	await wait_frames(3) # ArtDirector installs skins on a deferred call.
	assert_true(title.get("new_game_button").is_visible_in_tree())
	for role: String in ["Goldie", "Bulldog", "Merlin"]:
		var sprite := title.get_node_or_null(role + "/Sprite") as AnimatedSprite2D
		if sprite != null and not sprite.is_visible_in_tree():
			assert_false(sprite.has_node("IllustratedActor"), role + " is hidden behind the cover")
	title.free()
