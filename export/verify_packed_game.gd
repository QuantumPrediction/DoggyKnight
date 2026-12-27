extends SceneTree
## Run outside the source project with --main-pack pointing to the exported game.
## Validates the delivered pack with the matching Godot engine on the build host.
## Browser and native rendering are exercised separately.

func _initialize() -> void:
	_check.call_deferred()


func _check_pastimes() -> bool:
	var visit := load("res://game/camp/pastime_visit.tscn") as PackedScene
	var keepsakes := load("res://assets/illustrated/camp/pastime_keepsakes.webp") as Texture2D
	var config: Resource = load("res://game/camp/camp_config.tres")
	var captions := PackedStringArray(["UI_CAMP_MINIGAME", "UI_CAMP_MINIGAME_WAKE", "UI_CAMP_MINIGAME_FISH"])
	if visit == null or keepsakes == null or keepsakes.get_size() != Vector2(768, 256) or config == null:
		return false
	if PackedStringArray(config.minigame_rotation_keys) != captions:
		return false
	for id in ["coast", "winter", "autumn", "hall", "scriptorium", "tools", "knights", "vellum", "cloth", "medal", "pause_page"]:
		var artwork := load("res://assets/illustrated/camp/workshop/" + id + ".webp") as Texture2D
		if artwork == null or artwork.get_width() <= 0:
			push_error("Missing workshop painting in release: " + id)
			return false
	var angler := load("res://game/minigames/fish/fish_goldie.tres") as SpriteFrames
	var fish_props := load("res://assets/illustrated/camp/pastime_props.png") as Texture2D
	if angler == null or fish_props == null or fish_props.get_size() != Vector2(1536, 512):
		return false
	for pose in [&"idle", &"ready", &"catch", &"run", &"victory"]:
		if not angler.has_animation(pose) or angler.get_frame_count(pose) != (4 if pose == &"run" else 1):
			return false
	var release_locale := TranslationServer.get_locale()
	var translated_vows := {"zh_TW": "守護同伴", "en": "Guard friends", "ja": "仲間を守る"}
	for language: String in translated_vows:
		TranslationServer.set_locale(language)
		var vow := String(TranslationServer.translate("CAMP_WORK_VOW_1"))
		if vow != translated_vows[language]:
			push_error("Missing packed workshop translation for " + String(language))
			return false
	TranslationServer.set_locale(release_locale)
	var file := "user://save.json"
	var before := FileAccess.get_sha256(file) if FileAccess.file_exists(file) else ""
	for id: String in ["scroll", "wake", "fish"]:
		var scene := visit.instantiate()
		scene.set("activity", id)
		root.add_child(scene)
		await process_frame
		var flow = scene.get_node("Main")
		var camp = flow.get_camp()
		var game = camp.get_minigame() if camp != null else null
		if game == null or game.config.minigame_id != StringName(id):
			scene.free()
			return false
		game.step(game.config.countdown_sec + 0.01)
		game.step(game.config.duration_sec + 0.01)
		game.step(game.config.results_delay_sec + 0.01)
		game.step(game.config.results_min_sec + 0.01)
		var back := game.find_child("ReturnToCamp", true, false) as Button
		var entry := camp.find_child("MinigameButton", true, false) as Button
		var stamp := game.find_child("Keepsake", true, false) as TextureRect
		var title := game.find_child("Activity", true, false) as Label
		var expected: String = {"scroll": "王室卷軸", "wake": "叫醒騎士", "fish": "跳跳魚"}[id]
		if back == null or title == null or stamp == null or back.text != "返回營地" or back.disabled or title.text != expected or stamp.texture.atlas != keepsakes:
			scene.free()
			return false
		if id == "fish" and stamp.texture.region != Rect2(512, 0, 256, 256):
			scene.free()
			return false
		back.pressed.emit()
		var menu_text: String = {"scroll": "拉扯王室卷軸", "wake": "叫醒打瞌睡的騎士", "fish": "接住跳跳魚"}[id]
		if entry == null or entry.text != menu_text or camp.get_minigame() != null or not flow.save_now() or not flow.save_store.read().camp_pending:
			scene.free()
			return false
		scene.free()
		await process_frame
	var after := FileAccess.get_sha256(file) if FileAccess.file_exists(file) else ""
	if before != after:
		return false
	print("PASTIMES_OK 3 packed activities, 11 workshop textures, trilingual captions, return and isolated camp saves")
	return true


func _check_training_visit() -> bool:
	var atlas := load("res://assets/illustrated/camp/training_insignia.webp") as Texture2D
	var scene: Node = load("res://game/camp/pastime_visit.tscn").instantiate()
	if atlas == null or atlas.get_size() != Vector2(576, 384):
		scene.free()
		return false
	var file := "user://save.json"
	var before := FileAccess.get_sha256(file) if FileAccess.file_exists(file) else ""
	scene.set("activity", "training")
	root.add_child(scene)
	await process_frame
	var flow = scene.get_node("Main")
	var camp = flow.get_camp()
	var training = camp.get_training()
	var valid: bool = training != null and training.snacks() == 25
	if valid:
		var row: Button = training.get_buy_button(&"strength")
		valid = not row.disabled and training.buy(&"strength") and training.snacks() == 15
		valid = valid and row.disabled and training.level_of(&"strength") == 1
		valid = valid and row.get_parent().get_node("Reason").text == "還差 5"
		valid = valid and flow.save_store.read().snacks == 15 and flow.save_store.read().meta_upgrades.get("strength") == 1
		training.close()
		valid = valid and camp.get_training() == null and root.gui_get_focus_owner() == camp.find_child("TrainingButton", true, false)
	scene.free()
	var after := FileAccess.get_sha256(file) if FileAccess.file_exists(file) else ""
	if valid and before == after:
		print("TRAINING_OK packed five-stat manual, 25 to 15, one permanent rank, isolated visit and return")
		return true
	return false


func _check_field_visits() -> bool:
	var art = load("res://ui/illustrated/campaign_field_art.gd")
	var cells: Array[Rect2] = []
	for name: StringName in [&"victory", &"provisions", &"camp", &"recovery", &"tactics", &"crossroads"]:
		var picture: AtlasTexture = art.icon(name)
		if picture == null or picture.get_size() != Vector2(192, 192) or cells.has(picture.region):
			return false
		cells.append(picture.region)
	var file := "user://save.json"
	var before := FileAccess.get_sha256(file) if FileAccess.file_exists(file) else ""
	for role: String in ["knight", "mage", "archer"]:
		var visit: Node = load("res://game/flow/field_visit.tscn").instantiate()
		visit.set("profession", role)
		root.add_child(visit)
		await process_frame
		var adventure = visit.get_node("Main")
		var started: bool = adventure.get_level_index() == 1 and str(root.get_node("GameState").get("hero_class")) == role
		var written: bool = adventure.save_now() and adventure.save_store.read().get("hero_class") == role
		visit.free()
		await process_frame
		if not started or not written:
			return false
	var after := FileAccess.get_sha256(file) if FileAccess.file_exists(file) else ""
	if before != after:
		return false
	print("FIELD_VISITS_OK three real room 1-2 departures, six emblems and isolated saves")
	return true


func _check_mobile_roster() -> bool:
	var characters = load("res://core/characters.gd")
	var profiles = load("res://game/profile/profile_state.gd")
	var access = load("res://game/profile/entitlement_resolver.gd")
	var store_type = load("res://game/flow/save_store.gd")
	if characters == null or profiles == null or access == null or store_type == null or store_type.VERSION != 13:
		return false
	var profile: Dictionary = profiles.defaults()
	if access.resolve(profile).unlocked_characters != ["golden_knight"]:
		return false
	for id in characters.IDS:
		var sequence := load("res://assets/illustrated/motion/revive_%s.webp" % id) as Texture2D
		if sequence == null or sequence.get_size() != Vector2(768, 192):
			push_error("Missing equipped revival poses in release: " + id)
			return false
		var data = characters.get_data(id)
		if data == null or data.id != id or tr(data.name_key) == data.name_key:
			return false
		if characters.IDS.find(id) >= 3:
			for part in ["portrait", "motion", "ultimate"]:
				if not load("res://assets/illustrated/characters/%s_%s.webp" % [id, part]) is Texture2D:
					return false
	var path := "user://mobile-profile-verification.json"
	var disk = store_type.new(path)
	profile.hero_shards = 31
	if not disk.write_data({"profile": profile}) or disk.read().profile.hero_shards != 31:
		return false
	disk.delete()
	var before := FileAccess.get_sha256("user://save.json") if FileAccess.file_exists("user://save.json") else ""
	var visit = load("res://game/flow/roster_visit.tscn").instantiate()
	root.add_child(visit)
	await process_frame
	var flow = visit.get_node("Main")
	var title = flow.get_screen()
	title.new_game_button.pressed.emit()
	var picker = title.get_class_select()
	var valid: bool = picker != null and picker.choices.size() == 6
	if valid:
		picker.select(&"storm_weaver")
		valid = picker.confirm_button.disabled and picker._portrait.texture != null
		var result: Dictionary = flow._character_transaction("unlock", &"moon_sage", "hero_shards")
		valid = valid and result.ok and flow.save_store.read().profile.hero_shards == 60
	visit.free()
	await process_frame
	var after := FileAccess.get_sha256("user://save.json") if FileAccess.file_exists("user://save.json") else ""
	if not valid or before != after:
		return false
	print("MOBILE_ROSTER_OK six characters, nine premium artworks and six equipped revival sheets, v13 disk roundtrip, earned unlock and isolated preview")
	return true


func _check() -> void:
	TranslationServer.set_locale("zh_TW")
	if not await _check_mobile_roster():
		push_error("Packed mobile roster or profile failed")
		quit(1)
		return
	if not await _check_mobile_shop():
		push_error("Packed mobile commerce failed")
		quit(1)
		return
	var source := ConfigFile.new()
	var settings_path: String = get_script().resource_path.get_base_dir().get_base_dir().path_join("project.godot")
	if source.load(settings_path) != OK or ProjectSettings.get_setting("application/config/version") != source.get_value("application", "config/version"):
		push_error("Unexpected packed game version")
		quit(1)
		return
	for path: String in ["res://ui/hints/guard_coach.gd", "res://assets/illustrated/combat/guard_lesson_atlas.png", "res://game/equipment/equipment_inventory.gd"]:
		if load(path) == null:
			push_error("Missing current production feature: " + path)
			quit(1)
			return
	if load("res://game/combat/arena.tscn") == null:
		push_error("Missing production arena")
		quit(1)
		return
	var score_layers := 0
	var source_root := settings_path.get_base_dir()
	for cue: String in ["straw_windup", "bow_lock"]:
		var path := "assets/sfx/%s.wav" % cue
		var packaged := load("res://" + path) as AudioStreamWAV
		var reference := AudioStreamWAV.load_from_file(source_root.path_join(path), {"compress/mode": 2})
		if packaged == null or reference == null or packaged.format != AudioStreamWAV.FORMAT_QOA or packaged.data != reference.data or packaged.mix_rate != reference.mix_rate or packaged.stereo or packaged.loop_mode != AudioStreamWAV.LOOP_DISABLED:
			push_error("Packed enemy cue differs from the original: " + path)
			quit(1)
			return
	for location: String in ["title", "camp", "story"]:
		var cue_file := "assets/music/%s.ogg" % location
		var included := load("res://" + cue_file) as AudioStreamOggVorbis
		var reference_cue := AudioStreamOggVorbis.load_from_file(source_root.path_join(cue_file))
		if included == null or reference_cue == null or not _same_audio(included, reference_cue):
			push_error("Packed rest music differs from the master: " + cue_file)
			quit(1)
			return
		score_layers += 1
	for chapter in range(1, 7):
		var suffix := "" if chapter == 1 else "_%d" % chapter
		for kind: String in ["field", "boss"]:
			for layer: String in ["", "_pressure"]:
				var relative := "assets/music/%s%s%s.ogg" % [kind, suffix, layer]
				var packed := load("res://" + relative) as AudioStreamOggVorbis
				var original := AudioStreamOggVorbis.load_from_file(source_root.path_join(relative))
				if packed == null or original == null or not _same_audio(packed, original):
					push_error("Packed chapter music differs from the master: " + relative)
					quit(1)
					return
				score_layers += 1
	var checked: int = 0
	for chapter: int in range(1, 7):
		var episode: Resource = load("res://data/levels/chapter_%d.tres" % chapter)
		if episode == null or episode.level_count() != 6 or episode.prologue == null or episode.teaser == null:
			push_error("Incomplete story chapter %d" % chapter)
			quit(1)
			return
		for level: int in range(1, 7):
			var resource: Resource = load("res://data/levels/level_%d_%d.tres" % [chapter, level])
			if resource == null or resource.get("background") == null or resource.story_before == null or resource.story_after == null or episode.get_level(level - 1) != resource:
				push_error("Missing level or background %d-%d" % [chapter, level])
				quit(1)
				return
			if chapter == 1 and level <= 2:
				var reserve_count := 0
				for wave in resource.get("waves"):
					for entry in wave.reinforcements:
						if entry.pattern == &"line_top":
							reserve_count += int(entry.count)
				if reserve_count != 4:
					push_error("Missing opening reinforcement groups")
					quit(1)
					return
			checked += 1
	for companion: String in ["bulldog", "lancelot", "tristan", "gawain", "shield_echo"]:
		var resource: Resource = load("res://data/companions/%s.tres" % companion)
		if resource == null or resource.get("scene") == null:
			push_error("Missing companion " + companion)
			quit(1)
			return
	var ending: Resource = load("res://data/story/c6_teaser.tres")
	var painting: Texture2D = load("res://assets/story/round_table_homecoming.webp")
	TranslationServer.set_locale("zh_TW")
	if tr("STORY_C6_TEASER_02") != "《黃金騎士》全劇終。謝謝你和金毛一起走到這裡。" or tr("UI_CAMPAIGN_REST") != "回標題":
		push_error("Missing final campaign translations")
		quit(1)
		return
	if painting == null or ending.lines.size() != 2 or ending.lines[0].illustration != painting or ending.lines[1].illustration != painting:
		push_error("Missing final illustrated homecoming")
		quit(1)
		return
	var icon_path := String(ProjectSettings.get_setting("application/config/icon", ""))
	if icon_path.is_empty() or not load(icon_path) is Texture2D:
		push_error("Missing configured app icon: " + icon_path)
		quit(1)
		return
	var art_count := 1
	for name: String in ["bosses_avalon", "bosses_royal", "camp_sheet", "chapter_1", "chapter_2", "chapter_3", "chapter_4", "chapter_5", "chapter_6", "extra_cast", "foes_elements", "foes_magic", "foes_meadow", "fx_sheet", "hero_sheet", "minigame_worlds", "party_sheet", "story_1", "story_2", "story_3", "story_4", "story_5", "story_6", "story_cast", "title_art", "trick_icons", "ui_icons", "combat/shield_echo"]:
		if load("res://assets/illustrated/%s.png" % name) == null:
			push_error("Missing illustrated asset: " + name)
			quit(1)
			return
		art_count += 1
	for motion: String in ["knight", "mage", "archer", "companion_guard", "scarecrow_swing", "archer_draw",
			"stride_knight", "stride_mage", "stride_archer", "vertical_knight", "vertical_mage", "vertical_archer",
			"settle_knight", "settle_mage", "settle_archer"]:
		if load("res://assets/illustrated/motion/%s.png" % motion) == null:
			push_error("Missing motion atlas " + motion)
			quit(1)
			return
	for asset: String in ["class_codex/knight.webp", "class_codex/mage.webp", "class_codex/archer.webp",
			"equipment/atelier_cabinets.webp", "equipment/atelier_emblems.webp", "equipment/worn_gear.png",
			"equipment/worn_blade.png", "equipment/worn_cape.png", "equipment/worn_rank.png"]:
		if not load("res://assets/illustrated/" + asset) is Texture2D:
			push_error("Missing class or workshop artwork: " + asset)
			quit(1)
			return
	if not _check_morgana_spells():
		push_error("Packed Morgana spell captions or artwork do not match their casts")
		quit(1)
		return
	var portraits := load("res://assets/illustrated/camp/fireside_portraits.webp") as Texture2D
	var visit := load("res://game/camp/fireside_visit.tscn") as PackedScene
	if portraits == null or portraits.get_size() != Vector2(768, 384) or visit == null:
		push_error("Missing fireside visit or camp portraits")
		quit(1)
		return
	var visit_scene := visit.instantiate()
	root.add_child(visit_scene)
	var book := visit_scene.find_child("CampCompany", true, false)
	if book == null or PackedStringArray(book.get("members")) != PackedStringArray(["merlin", "bulldog", "tristan"]):
		push_error("Packed camp visit cannot reach its real cast")
		quit(1)
		return
	var camp = visit_scene.get_node("Camp")
	var greetings := {
		"tristan": ["CAMP_TRISTAN_01", "CAMP_TRISTAN_02", "CAMP_TRISTAN_03", "CAMP_TRISTAN_04"],
		"gawain": ["CAMP_GAWAIN_01", "CAMP_GAWAIN_02", "CAMP_GAWAIN_03", "CAMP_GAWAIN_04"],
		"morgana": [],
		"lady_lake": ["CAMP_LADY_01", "CAMP_LADY_02", "CAMP_LADY_04"],
	}
	for friend in camp.config.friends:
		if not greetings.has(friend.id) or PackedStringArray(friend.lines) != PackedStringArray(greetings[friend.id]):
			push_error("Packed camp dialogue differs for " + String(friend.id))
			quit(1)
			return
		greetings.erase(friend.id)
	if not greetings.is_empty():
		push_error("Packed camp cast incomplete")
		quit(1)
		return
	var replies: Array[String] = []
	camp.friend_spoke.connect(func(_id: StringName, line: String): replies.append(line))
	book.find_child("tristan", true, false).pressed.emit()
	var words := book.find_child("Words", true, false) as Label
	if replies.size() != 1 or replies[0].is_empty() or words.text != tr(replies[0]):
		push_error("The exported harpist animates without a matching caption")
		quit(1)
		return
	visit_scene.free()
	if not await _check_field_visits():
		push_error("Packed field visits or emblems failed")
		quit(1)
		return
	if not await _check_training_visit():
		push_error("Packed training visit, ledger or launcher focus failed")
		quit(1)
		return
	if not await _check_pastimes():
		push_error("Packed camp games, localized results or isolated save failed")
		quit(1)
		return
	if not _check_journal():
		push_error("The packed chapter journal differs from the campaign")
		quit(1)
		return
	var folio := load("res://assets/illustrated/endless/trial_folio.webp") as Texture2D
	if folio == null or folio.get_size() != Vector2(600, 270) or tr("UI_TRIAL_IMPROVED_RECORD") % 2 != "突破紀錄 · 多 2 波":
		push_error("Missing endless trial artwork or localized record comparison")
		quit(1)
		return
	var alcoves := load("res://assets/illustrated/equipment/fitting_gallery.webp") as Texture2D
	if alcoves == null or alcoves.get_size() != Vector2(720, 320):
		push_error("Missing twin fitting gallery")
		quit(1)
		return
	for technique: String in ["arc_rune", "starfall", "gale_disc"]:
		var card: Resource = load("res://data/tricks/%s.tres" % technique)
		if card == null or card.icon == null or card.max_level != 3:
			push_error("Missing playable attack card: " + technique)
			quit(1)
			return
	for sheet: String in ["folios", "relics"]:
		var plate := load("res://assets/illustrated/ultimates/%s.png" % sheet) as Texture2D
		var expected := Vector2(480, 480) if sheet == "folios" else Vector2(384, 256)
		if plate == null or plate.get_size() != expected:
			push_error("Missing ultimate artwork: " + sheet)
			quit(1)
			return
	var marks := load("res://assets/illustrated/techniques/combination_marks.webp") as Texture2D
	if marks == null or marks.get_size() != Vector2(288, 96) or tr("UI_LANDED_PAIRS") != "本關連攜":
		push_error("Missing pair impact marks or room recap")
		quit(1)
		return
	var figures := load("res://assets/fonts/QuillFigures.ttf") as Font
	if figures == null or load("res://assets/fonts/StoryDisplay.tres") == null:
		push_error("Missing combat figures or display typeface")
		quit(1)
		return
	for glyph in "0123456789":
		if not figures.has_char(glyph.unicode_at(0)):
			push_error("Missing damage digit " + glyph)
			quit(1)
			return
	if ResourceLoader.exists("res://tests/framework/test_runner.tscn"):
		push_error("Test scene incorrectly included in playtest")
		quit(1)
		return
	var pause := (load("res://ui/pause/pause.tscn") as PackedScene).instantiate() as Control
	root.add_child(pause)
	pause.visible = true
	await process_frame
	await process_frame
	var panel := pause.get("_panel") as PanelContainer
	if panel.size.x > 180 or panel.size.y > 320:
		push_error("Desktop pause menu exceeds the base game viewport")
		quit(1)
		return
	var planb_hd_specs := {
		"res://assets/illustrated/hd/title_art.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/sword_stone.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/wheat_field.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/meadow.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/farm_fence.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/crow_forest.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/bridge.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/castle_town.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/castle_courtyard.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/royal_library.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/castle_wall.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/magic_garden.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/green_chapel.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/misty_lake.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/fairy_forest.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/stone_circle.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/crystal_cave.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/morgana_tower.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/tower_top.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/arenas/throne_hall.webp": Vector2(1080, 1920),
		"res://assets/illustrated/hd/story/ending_3.webp": Vector2(1344, 1008),
		"res://assets/illustrated/hd/skins/royal_coronation.webp": Vector2(1536, 768),
		"res://assets/illustrated/hd/skins/sakura_samurai.webp": Vector2(1536, 768),
		"res://assets/illustrated/hd/skins/starlight_astral.webp": Vector2(1536, 768),
		"res://assets/illustrated/hd/heroes/knight.webp": Vector2(1440, 810),
	}
	for hd_path: String in planb_hd_specs:
		var hd_tex := load(hd_path) as Texture2D
		if hd_tex == null or hd_tex.get_size() != planb_hd_specs[hd_path]:
			push_error("Missing or mis-sized Plan B HD asset in PCK: " + hd_path)
			quit(1)
			return
	print("PLANB_HD_PCK_OK: 25/25 Batch 1 + Batch 2A Ultra-HD assets verified in packed mobile PCK")
	# v1.4 Phase 2:六種地面的腳步聲、地面光暈、天氣層與節奏震動都要在手機包裡。
	# 這幾支腳本會用到 autoload(GameState、Sfx),所以在這裡才載入,不能在檔案開頭直接寫類別名稱。
	var footsteps := load("res://ui/audio/footsteps.gd") as GDScript
	var light_pools := load("res://game/combat/light_pools.gd") as GDScript
	var weather := load("res://ui/illustrated/biome_weather.gd") as GDScript
	var haptics := load("res://core/haptics.gd") as GDScript
	if footsteps == null or light_pools == null or weather == null or haptics == null:
		push_error("Phase 2 game-feel scripts are missing from PCK")
		quit(1)
		return
	var surfaces: Array = footsteps.get_script_constant_map().get("SURFACES", [])
	if surfaces.size() != 6:
		push_error("Expected 6 footstep surfaces in PCK, found %d" % surfaces.size())
		quit(1)
		return
	for surface: StringName in surfaces:
		if footsteps.call(&"stream_for", surface) == null:
			push_error("Missing footstep foley in PCK: %s" % surface)
			quit(1)
			return
	var worlds: Array = (load("res://ui/illustrated/art_catalog.gd") as GDScript).get_script_constant_map().get("WORLDS", [])
	var stages_checked := 0
	for stage_row: Array in worlds:
		for stage_id: String in stage_row:
			stages_checked += 1
			if not surfaces.has(footsteps.call(&"surface_for", stage_id)):
				push_error("Stage without a footstep surface: " + stage_id)
				quit(1)
				return
	var weather_consts := weather.get_script_constant_map()
	var weather_kinds: Dictionary = weather_consts.get("Kind", {})
	var weather_counts: Dictionary = weather_consts.get("COUNTS", {})
	var patterns: Dictionary = haptics.get_script_constant_map().get("PATTERNS", {})
	if stages_checked != 36 or light_pools.call(&"glow_texture") == null or weather_kinds.size() != 10 \
			or weather_counts.size() != weather_kinds.size() or patterns.size() != 3:
		push_error("Phase 2 game-feel layer is incomplete in PCK")
		quit(1)
		return
	print("PHASE2_FEEL_PCK_OK: 6 footstep surfaces across 36 stages, light pools, 10 weather kinds and 3 haptic patterns verified")
	# v1.4:戰鬥角色的 2 倍高清圖。每一張都要在手機包裡,而且剛好是原圖的 2 倍,格子才對得上。
	var art_catalog := load("res://ui/illustrated/art_catalog.gd") as GDScript
	var hd_art := load("res://ui/illustrated/hd_art.gd") as GDScript
	var sharp_ids: Array[String] = ["bosses_royal", "bosses_avalon",
			"bosses/crow_king", "bosses/moon_wolf", "bosses/jellyfish_queen", "bosses/azure_salamander"]
	for sheet: String in ["knight", "mage", "archer", "stride_knight", "stride_mage", "stride_archer",
			"vertical_knight", "vertical_mage", "vertical_archer", "settle_knight", "settle_mage", "settle_archer",
			"reactions", "diagonal_bulldog", "diagonal_scarecrow", "diagonal_scarecrow_archer",
			"scarecrow_swing", "archer_draw", "bridge_knight", "round_table_strikes"]:
		sharp_ids.append("motion/" + sheet)
	for character: String in ["golden_knight", "moon_sage", "forest_ranger", "dawn_knight", "shield_warden", "storm_weaver"]:
		for move: String in ["diagonal_", "revive_", "wake_"]:
			sharp_ids.append("motion/" + move + character)
	for sharp_id: String in sharp_ids:
		var plain := art_catalog.call(&"texture", sharp_id) as Texture2D
		var sharp := hd_art.call(&"sprite_sheet", sharp_id) as Texture2D
		if plain == null or sharp == null or sharp.get_size() != plain.get_size() * 2.0:
			push_error("Missing or mis-sized HD combat sprite sheet in PCK: " + sharp_id)
			quit(1)
			return
	var hero_cell := art_catalog.call(&"cell", "motion/knight", 0, 0, 3, 3) as Texture2D
	var sharp_cell := art_catalog.call(&"fine", hero_cell) as AtlasTexture
	if sharp_cell == null or sharp_cell == hero_cell or sharp_cell.region.size != (hero_cell as AtlasTexture).region.size * 2.0 \
			or load("res://ui/illustrated/actor_motion.gd") == null:
		push_error("HD combat sprites or the motion rig are not wired up in PCK")
		quit(1)
		return
	print("CHARACTER_HD_PCK_OK: %d combat sprite sheets at exactly 2x, sharp cells and motion rig verified" % sharp_ids.size())
	# v1.4:順暢動作圖(姿勢之間補上的中間畫格)。每張都要有 1 倍底圖與剛好 2 倍的高清版,格子才對得上。
	var flow_grids: Dictionary = {}
	for role: String in ["knight", "mage", "archer"]:
		flow_grids["motion/flow_stride_" + role] = Vector2(6, 4)
		flow_grids["motion/flow_vertical_" + role] = Vector2(4, 4)
		flow_grids["motion/flow_attack_" + role] = Vector2(3, 2)
	for character: String in ["golden_knight", "moon_sage", "forest_ranger", "dawn_knight", "shield_warden", "storm_weaver"]:
		flow_grids["motion/flow_diagonal_" + character] = Vector2(5, 2)
	for flow_id: String in flow_grids:
		var plain_flow := art_catalog.call(&"texture", flow_id) as Texture2D
		var sharp_flow := hd_art.call(&"sprite_sheet", flow_id) as Texture2D
		if plain_flow == null or sharp_flow == null or sharp_flow.get_size() != plain_flow.get_size() * 2.0 \
				or plain_flow.get_size() != Vector2(256, 192) * (flow_grids[flow_id] as Vector2):
			push_error("Missing or mis-sized motion-flow sheet in PCK: " + flow_id)
			quit(1)
			return
	var flow_cell := art_catalog.call(&"flow_stride", &"knight", 13) as AtlasTexture
	var flow_sharp := art_catalog.call(&"fine", flow_cell) as AtlasTexture
	var sockets := load("res://ui/illustrated/worn_gear_sockets.gd") as GDScript
	if flow_cell == null or flow_sharp == null or flow_sharp == flow_cell or flow_sharp.region.size != flow_cell.region.size * 2.0 \
			or (sockets.call(&"locate", "knight", flow_cell) as Array).size() != 7 or int(art_catalog.call(&"flow_attack_step", 2.0)) != 3:
		push_error("Motion-flow cells, their sharp twins or equipment sockets are not wired up in PCK")
		quit(1)
		return
	print("MOTION_FLOW_PCK_OK: %d motion-flow sheets (24-phase side run, 8-phase front/rear run, diagonal and attack in-betweens) verified" % flow_grids.size())
	# v1.4:同伴、小怪、尊爵角色的順暢跑步圖(兩個跑步姿勢之間的補間)。
	var cast_flow: Dictionary = {"motion/flow_party_sheet": Vector2(1536, 1536), "motion/flow_foes_meadow": Vector2(1536, 1536),
		"motion/flow_foes_magic": Vector2(1536, 1536), "motion/flow_foes_elements": Vector2(1536, 1536),
		"motion/flow_extra_cast": Vector2(2048, 512)}
	for character: String in ["shield_warden", "storm_weaver", "dawn_knight"]:
		cast_flow["motion/flow_run_" + character] = Vector2(1536, 1152)
	for cast_id: String in cast_flow:
		var cast_sheet := art_catalog.call(&"texture", cast_id) as Texture2D
		if cast_sheet == null or cast_sheet.get_size() != (cast_flow[cast_id] as Vector2):
			push_error("Missing or mis-sized cast-flow sheet in PCK: " + cast_id)
			quit(1)
			return
	for walker: String in ["bulldog", "scarecrow", "scarecrow_archer"]:
		var plain_walk := art_catalog.call(&"texture", "motion/flow_walk_" + walker) as Texture2D
		var sharp_walk := hd_art.call(&"sprite_sheet", "motion/flow_walk_" + walker) as Texture2D
		if plain_walk == null or sharp_walk == null or plain_walk.get_size() != Vector2(1024, 384) or sharp_walk.get_size() != Vector2(2048, 768):
			push_error("Missing or mis-sized walker-flow sheet in PCK: " + walker)
			quit(1)
			return
	var cast_cell := art_catalog.call(&"flow_actor", "shadow_wolf", 1.1) as AtlasTexture
	var premium_cell := art_catalog.call(&"flow_run", &"dawn_knight", 1, 1.5) as AtlasTexture
	if cast_cell == null or premium_cell == null or not cast_cell.has_meta(&"registration") or not premium_cell.has_meta(&"registration") \
			or cast_cell.region != Rect2(768, 384, 384, 384) or premium_cell.region != Rect2(1152, 384, 384, 384) \
			or art_catalog.call(&"flow_actor", "crow_king", 0.5) != null:
		push_error("Cast-flow cells or their registration are not wired up in PCK")
		quit(1)
		return
	print("CAST_FLOW_PCK_OK: %d cast-flow sheets (4 companions, 13 minions, 3 premium characters, 3 diagonal walkers) verified" % (cast_flow.size() + 3))
	# v1.4:大招的電影感演出。兩個著色器、數值資料檔與演出腳本都要在手機包裡。
	var cinema_script := load("res://game/combat/ultimate_cinema.gd") as GDScript
	var cinema_tuning := load("res://data/player/ultimate_cinema.tres") as Resource
	var energy_shader := load("res://game/combat/ult_energy.gdshader") as Shader
	var post_shader := load("res://game/combat/ult_post.gdshader") as Shader
	if cinema_script == null or cinema_tuning == null or energy_shader == null or post_shader == null \
			or not bool(cinema_tuning.get(&"enabled")) or (cinema_tuning.get(&"palettes") as Dictionary).size() < 3 \
			or float(cinema_tuning.get(&"zoom_in")) <= 1.0:
		push_error("Ultimate cinema script, shaders or tuning are missing from PCK")
		quit(1)
		return
	# 大招特寫的 8 張高清畫、特寫著色器、場上的光(共用片段與三個全域參數)。
	var cutin_shader := load("res://game/combat/ult_cutin.gdshader") as Shader
	var scene_light := load("res://ui/illustrated/scene_light.gdshaderinc") as ShaderInclude
	var cutin_count := 0
	for cutin_id: String in ["knight", "mage", "archer", "dawn_knight", "shield_warden", "storm_weaver", "lancelot_shiba", "tristan_corgi"]:
		var cutin_art := load("res://assets/illustrated/hd/cutins/%s.webp" % cutin_id) as Texture2D
		var legacy_art := load("res://assets/illustrated/class_codex/%s.webp" % cutin_id) as Texture2D
		if cutin_art == null or legacy_art == null or cutin_art.get_size() != legacy_art.get_size() * 2.0:
			push_error("Missing or mis-sized ultimate cut-in painting in PCK: " + cutin_id)
			quit(1)
			return
		cutin_count += 1
	if cutin_shader == null or scene_light == null or not ProjectSettings.has_setting("shader_globals/dk_energy_light") \
			or not ProjectSettings.has_setting("shader_globals/dk_energy_color") or not ProjectSettings.has_setting("shader_globals/dk_scene_light") \
			or (cinema_tuning.get(&"palettes") as Dictionary).size() < 6 or not bool(cinema_tuning.get(&"cutin_enabled")):
		push_error("Ultimate cut-in shader, scene light include, shader globals or pulse palettes are missing from PCK")
		quit(1)
		return
	print("ULTIMATE_CINEMA_PCK_OK: energy + screen + cut-in shaders, %d HD cut-in paintings, scene light globals, tuning (zoom %.2f, 6 palettes) verified" % [cutin_count, float(cinema_tuning.get(&"zoom_in"))])
	# v1.4:立體受光。每張戰鬥角色圖的受光圖(與原圖同版面)、數值資料檔、三個全域參數,繪製時包成帶受光圖的格子。
	var form_tuning := load("res://data/levels/form_light.tres") as Resource
	var form_ids: Array[String] = ["hero_sheet", "extra_cast", "party_sheet", "foes_meadow", "foes_magic", "foes_elements",
		"bosses_royal", "bosses_avalon", "bosses/crow_king", "bosses/moon_wolf", "bosses/jellyfish_queen", "bosses/azure_salamander",
		"motion/knight", "motion/mage", "motion/archer", "motion/reactions", "motion/flow_stride_knight", "motion/flow_stride_mage",
		"motion/flow_stride_archer", "motion/flow_party_sheet", "motion/flow_foes_meadow", "motion/flow_foes_magic",
		"motion/flow_foes_elements", "motion/companion_guard", "motion/round_table_strikes"]
	for form_id in form_ids:
		var form_map := HdArt.form(form_id)
		var form_sheet := StoryArt.texture(form_id)
		if form_map == null or form_sheet == null or form_map.get_size() != form_sheet.get_size():
			push_error("Missing or mis-sized form-light map in PCK: " + form_id)
			quit(1)
			return
	var lit_cell := StoryArt.lit(StoryArt.cell("motion/knight", 0, 0, 4, 3)) as AtlasTexture
	var lit_sheet := lit_cell.atlas as CanvasTexture if lit_cell != null else null
	var hero_ink := load("res://ui/illustrated/hero_ink.gdshader") as Shader
	if form_tuning == null or not bool(form_tuning.get(&"enabled")) or (form_tuning.get(&"chapter_rims") as Array).size() != 6 \
			or lit_sheet == null or lit_sheet.normal_texture == null or lit_sheet.diffuse_texture == null \
			or hero_ink == null or not hero_ink.code.contains("NORMAL_TEXTURE") \
			or not ProjectSettings.has_setting("shader_globals/dk_form_key") or not ProjectSettings.has_setting("shader_globals/dk_form_shadow") \
			or not ProjectSettings.has_setting("shader_globals/dk_form_rim"):
		push_error("Form-light tuning, lit cells, shader or shader globals are missing from PCK")
		quit(1)
		return
	print("FORM_LIGHT_PCK_OK: %d form-light maps match their sheets, lit cells carry them, 6 chapter lights and shader globals verified" % form_ids.size())
	# v1.4:頭目「活畫」。部位資料、著色器與氣場都要在手機包裡,而且每隻頭目四個姿勢都有資料。
	var boss_paint := load("res://ui/illustrated/boss_paint.gd") as GDScript
	var boss_presence := load("res://ui/illustrated/boss_presence.gd") as GDScript
	var living_shader := load("res://ui/illustrated/boss_living.gdshader") as Shader
	if boss_paint == null or boss_presence == null or living_shader == null:
		push_error("Boss living-paint scripts or shader are missing from PCK")
		quit(1)
		return
	var living: Dictionary = boss_paint.call(&"data")
	var living_bosses: Dictionary = living.get("bosses", {})
	var living_poses := 0
	for boss_code: String in ["black_knight", "green_knight", "morgana", "kraken", "red_dragon", "white_dragon", "mordred", "scarecrow_captain",
			"crow_king", "moon_wolf", "jellyfish_queen", "azure_salamander"]:
		var boss_profile: Dictionary = living_bosses.get(boss_code, {})
		var boss_poses: Array = boss_profile.get("poses", [])
		var boss_cell := art_catalog.call(&"actor", boss_code, 0) as Texture2D
		if boss_poses.size() != 4 or not boss_profile.has("aura") or boss_cell == null or art_catalog.call(&"fine", boss_cell) == boss_cell:
			push_error("Boss living-paint data is incomplete in PCK: " + boss_code)
			quit(1)
			return
		for boss_pose: Dictionary in boss_poses:
			if (boss_pose.get("bones", []) as Array).is_empty():
				push_error("Boss pose without a moving part in PCK: " + boss_code)
				quit(1)
				return
			living_poses += 1
	print("BOSS_LIVING_PCK_OK: %d bosses, %d poses with sway data, living-paint shader and presence layer verified" % [living_bosses.size(), living_poses])
	# v1.4:邊境討伐。四個關卡的頭目(場景、數值、三語名字)與關卡組成都要在手機包裡。
	var trials := load("res://game/progression/kingdom_trials.gd") as GDScript
	var frontier_stages: Array = trials.get_script_constant_map().get("FRONTIER_STAGES", [])
	var frontier_base := load("res://game/actors/enemies/frontier_boss.gd") as GDScript
	if frontier_stages.size() != 4 or frontier_base == null:
		push_error("Frontier Hunt stages are missing from PCK")
		quit(1)
		return
	for frontier_def: Dictionary in frontier_stages:
		var hunt_boss := String(frontier_def.boss)
		var hunt_data := load("res://data/enemies/%s.tres" % hunt_boss) as Resource
		var hunt_scene := hunt_data.get(&"scene") as PackedScene if hunt_data != null else null
		var hunt_level := trials.call(&"build_frontier_level", int(frontier_def.stage)) as Resource
		var hunt_node: Node = hunt_scene.instantiate() if hunt_scene != null else null
		var hunt_script := hunt_node.get_script() as Script if hunt_node != null else null
		while hunt_script != null and hunt_script != frontier_base:
			hunt_script = hunt_script.get_base_script()
		var hunt_ok: bool = hunt_node != null and hunt_script == frontier_base and hunt_level != null \
				and (hunt_level.get(&"waves") as Array).size() == 2 and hunt_level.get(&"background") != null
		if hunt_node != null:
			hunt_node.free()
		for hunt_key: String in ["ENEMY_" + hunt_boss.to_upper(), String(frontier_def.title_key)]:
			for hunt_locale: String in ["zh_TW", "en", "ja"]:
				var hunt_words := TranslationServer.get_translation_object(hunt_locale)
				if hunt_words == null or String(hunt_words.get_message(hunt_key)).is_empty():
					hunt_ok = false
		if not hunt_ok:
			push_error("Frontier Hunt stage is incomplete in PCK: " + hunt_boss)
			quit(1)
			return
	print("FRONTIER_HUNT_PCK_OK: 4 stages, 4 new bosses with scenes, data, HD art, living paint and trilingual names verified")
	print("PACK_OK: 6 chapters, %d levels with opening and aftermath, illustrated epilogue, 4 companions and shield echo, %d illustrated textures, production UI, %d music layers match the source audio packets; tests excluded" % [checked, art_count, score_layers])
	pause.queue_free()
	await process_frame
	# Packed visits leave music and short effects playing. Like the actual game,
	# let the mixer retire the last voices before tearing down the SceneTree.
	root.get_node("AppLifecycle").call(&"request_quit", 0)

func _check_offline_ios_shop() -> bool:
	var flow = load("res://game/flow/main.tscn").instantiate()
	root.add_child(flow)
	await process_frame
	var valid: bool = not flow.purchases.is_mock()
	for launcher in ["ShopButton", "SettingsButton"]:
		var button := flow.get_screen().find_child(launcher, true, false) as Button
		if button == null or button.disabled:
			valid = false
			break
		button.pressed.emit()
		await process_frame
		var panel: Control = flow._commerce_panel
		if panel == null:
			valid = false
			break
		for name in ["RestorePurchases", "MockOutcome", "Tab_featured", "Tab_heroes", "Product_*"]:
			if panel.find_child(name, true, false) != null:
				push_error("Unexpected offline control: " + name)
				valid = false
		for child in panel.find_children("*", "Button", true, false):
			if child.text == tr("UI_SHOP_TRY_MOCK"):
				valid = false
		if launcher == "ShopButton":
			for tab in ["Tab_currency", "Tab_growth"]:
				var option := panel.find_child(tab, true, false) as Button
				if option == null or not option.visible:
					valid = false
					break
				option.pressed.emit()
				await process_frame
				valid = valid and panel.find_child("Product_*", true, false) == null
		else:
			var policy := panel.find_child("PrivacyPolicyButton", true, false) as Button
			if policy == null:
				valid = false
				break
			policy.pressed.emit()
			await process_frame
			for name in ["PrivacyInfoCard", "OnlinePrivacyPolicy", "PublicSupport"]:
				valid = valid and panel.find_child(name, true, false) != null
		flow._close_commerce()
		await process_frame
		valid = valid and flow._commerce_panel == null
	flow.free()
	await process_frame
	if valid:
		print("MOBILE_SHOP_OK offline iOS, earned exchanges, policy and support, no mock or purchase UI")
	return valid


func _check_mobile_shop() -> bool:
	if OS.has_feature("ios") or OS.has_feature("offline_ios"):
		return await _check_offline_ios_shop()
	var catalog = load("res://game/commerce/commerce_catalog.gd")
	var mock_store = load("res://game/flow/commerce_mock_save_store.gd")
	var store_type = load("res://game/flow/save_store.gd")
	var scene := load("res://game/flow/shop_visit.tscn") as PackedScene
	var art := load("res://assets/illustrated/shop/royal_outfitter.webp") as Texture2D
	if scene == null or art == null or art.get_size() != Vector2(1024, 1536) or catalog.RULES.products.size() != 12 or catalog.RULES.milestones.size() != 10:
		return false
	for entry in catalog.RULES.products:
		if tr(entry.description) == entry.description:
			return false
	mock_store.new().delete()
	store_type.new(mock_store.ACCOUNT_PATH).delete()
	var before := FileAccess.get_sha256("user://save.json") if FileAccess.file_exists("user://save.json") else ""
	var visit := scene.instantiate()
	root.add_child(visit)
	await process_frame
	var flow = visit.get_node("Main")
	var valid: bool = flow.purchases.is_mock() and flow._commerce_panel.restore_button.visible
	flow._close_commerce()
	await process_frame
	flow.get_screen().find_child("SettingsButton", true, false).pressed.emit()
	valid = valid and flow._commerce_panel != null and flow._commerce_panel.restore_button.visible
	flow._close_commerce()
	await process_frame
	flow.get_screen().find_child("ShopButton", true, false).pressed.emit()
	valid = valid and flow._commerce_panel != null and flow._commerce_panel.restore_button.visible
	flow.purchases.backend.next_outcome = "cancelled"
	var cancelled: Dictionary = await flow.purchases.purchaseProduct("gems_360")
	valid = valid and not cancelled.ok and root.get_node("GameState").equipment.gems == 0
	var bought: Dictionary = await flow.purchases.purchaseProduct("gems_120")
	var fund: Dictionary = await flow.purchases.purchaseProduct("growth_fund")
	valid = valid and bought.ok and fund.ok and root.get_node("GameState").equipment.gems == 160
	flow._mock_next_milestone()
	valid = valid and root.get_node("GameState").equipment.gems == 220
	var restored: Dictionary = await flow.purchases.restorePurchases()
	valid = valid and restored.ok and flow.purchases.getEntitlements().unlocked_characters.has("dawn_knight")
	visit.free()
	await process_frame
	visit = scene.instantiate()
	root.add_child(visit)
	await process_frame
	valid = valid and root.get_node("GameState").equipment.gems == 220
	visit.free()
	await process_frame
	var after := FileAccess.get_sha256("user://save.json") if FileAccess.file_exists("user://save.json") else ""
	mock_store.new().delete()
	store_type.new(mock_store.ACCOUNT_PATH).delete()
	if not valid or before != after:
		return false
	print("MOBILE_SHOP_OK 12 products, 10 milestones, original art, cancel/buy/restore/reload, protected normal save")
	return true

func _same_audio(packed: AudioStreamOggVorbis, source: AudioStreamOggVorbis) -> bool:
	var a := packed.packet_sequence
	var b := source.packet_sequence
	return a.get("sampling_rate") == b.get("sampling_rate") and a.get("granule_positions") == b.get("granule_positions") and a.get("packet_data") == b.get("packet_data")

## The optional web index is projected from the same packed UI that players open.
func _check_journal() -> bool:
	var scene := load("res://ui/illustrated/chapter_journal.tscn") as PackedScene
	if scene == null or tr("UI_JOURNAL_FIRST_WAVE") != "一般首波":
		return false
	var book = scene.instantiate()
	root.add_child(book)
	var chapters := []
	for c in range(1, 7):
		var data: Resource = load("res://data/levels/chapter_%d.tres" % c)
		book.select_chapter(c)
		var title: String = book._caption.text
		if title != tr(data.display_name) or title == data.display_name:
			return false
		var record := {"title": title, "rooms": []}
		for slot in data.level_count():
			var room: Resource = data.get_level(slot)
			book.select_level(slot)
			var place: String = book._place.text
			var enemies := PackedStringArray()
			var ids := []
			for spawn in room.waves[0].spawns:
				if spawn.count > 0 and not ids.has(spawn.enemy_id):
					ids.append(spawn.enemy_id)
					var enemy: Resource = load("res://data/enemies/%s.tres" % spawn.enemy_id)
					if enemy == null or tr(enemy.display_name) == enemy.display_name:
						return false
					enemies.append(tr(enemy.display_name))
			if place != tr(room.display_name) or place == room.display_name or enemies.is_empty() or book._enemy_names.text != "\n".join(enemies):
				return false
			var images := []
			if book._figures.get_child_count() != enemies.size():
				return false
			for figure in book._figures.get_children():
				images.append(_journal_region(figure.texture))
			record.rooms.append({"title": place, "enemies": enemies, "figures": images, "world": _journal_region(book._locations.texture)})
		chapters.append(record)
	book.free()
	var output := OS.get_environment("JOURNAL_WEB_INDEX")
	if not output.is_empty():
		var file := FileAccess.open(output, FileAccess.WRITE)
		if file == null:
			return false
		file.store_string(JSON.stringify(chapters, "\t"))
	print("JOURNAL_OK: 36 packed chapter names, locations and first waves")
	return true

func _journal_region(tex: AtlasTexture) -> Dictionary:
	var r := tex.region
	# Preserve the exact subdirectory of HD paintings in the web journal.
	var sheet := tex.atlas.resource_path.trim_prefix("res://assets/illustrated/")
	return {"sheet": sheet, "box": [r.position.x, r.position.y, r.end.x, r.end.y]}

func _check_morgana_spells() -> bool:
	var sign_art := load("res://assets/illustrated/bosses/morgana_spell_seals.webp") as Texture2D
	if sign_art == null or sign_art.get_size() != Vector2(384, 192):
		return false
	var hud = load("res://ui/hud/hud.tscn").instantiate()
	root.add_child(hud)
	var bus := root.get_node("EventBus")
	bus.boss_appeared.emit(&"morgana")
	bus.boss_hp_changed.emit(650, 1950)
	var sign = hud.get_node("BossBar/SpellSign")
	var valid := true
	var expected := {&"clone":"鏡像・一擊打散", &"beam":"月光・避開扇面"}
	for intent: StringName in expected:
		bus.boss_intent_changed.emit(&"morgana", intent, 1.0)
		var icon: AtlasTexture = sign.get_node("Seal").texture
		var region := Rect2(0 if intent == &"clone" else 192, 0, 192, 192)
		valid = valid and sign.visible and sign.get_node("Words").text == expected[intent]
		valid = valid and icon.atlas == sign_art and icon.region == region
	bus.boss_intent_changed.emit(&"morgana", &"", 0.0)
	valid = valid and not sign.visible
	hud.free()
	if valid:
		print("SPELL_OK: two distinct translated cues and atlas cells, then a clean dismissal")
	return valid
