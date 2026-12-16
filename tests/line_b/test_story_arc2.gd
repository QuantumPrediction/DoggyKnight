extends "res://tests/line_b/flow_test_base.gd"
## v1.4 第二部《無劍之王》第 1 批(docs/requests/20261216-INT-story-arc2.md):
## 章數 7、外觀沿用表、存檔 v14、第七章「鴉王的帳本」4 關、第六章 = 第一部完。

const ARC2_FIRST: int = ChapterLooks.PAINTED + 1


func test_chapter_count_and_look_table_cover_every_chapter() -> void:
	assert_true(GameState.CHAPTER_COUNT >= ARC2_FIRST, "第二部至少做好第七章")
	var looks := ChapterLooks.get_default()
	assert_eq(looks.look_of_chapter.size(), GameState.CHAPTER_COUNT, "每一章都寫明沿用哪一章的外觀")
	assert_eq(looks.rooms_of_chapter.size(), GameState.CHAPTER_COUNT, "每一章都寫明關數")
	for n in range(1, GameState.CHAPTER_COUNT + 1):
		var data := load(CHAPTER_PATH % n) as ChapterData
		assert_not_null(data, "第 %d 章的資料檔" % n)
		if data == null:
			continue
		assert_eq(data.number, n)
		assert_eq(ChapterLooks.rooms(n), data.level_count(), "第 %d 章:關數表和資料檔一致" % n)
		var look := ChapterLooks.of(n)
		assert_true(look >= 1 and look <= ChapterLooks.PAINTED, "第 %d 章的外觀在前六章之內" % n)
		if n <= ChapterLooks.PAINTED:
			assert_eq(look, n, "第一部用自己的外觀")
			assert_eq(data.level_count(), 6)
			assert_eq(data.camp_after, [1, 3] as Array[int])
		else:
			assert_eq(data.level_count(), 4, "第二部每章 4 關")
			assert_eq(data.camp_after, [1] as Array[int], "第二部每章一次營地(第 2 關之後)")
		assert_eq((StoryArt.WORLDS[n - 1] as Array).size(), data.level_count(), "第 %d 章的場景表" % n)
		for m in data.level_count():
			var level := data.get_level(m)
			assert_eq(level.id, StringName("%d-%d" % [n, m + 1]))
			assert_eq(level.background.resource_path.get_file().get_basename(), StoryArt.world_name(n, m),
					"%s 的背景和場景表一致" % level.id)
			assert_not_null(StoryArt.world(n, m), "%s 有場景畫" % level.id)
			assert_ne(tr(level.display_name), level.display_name, "%s 有關名" % level.id)
		assert_ne(tr(data.display_name), data.display_name, "第 %d 章有章名" % n)
		assert_ne(tr("UI_CHAPTER_SHORT_%d" % n), "UI_CHAPTER_SHORT_%d" % n)
	assert_eq(ChapterLooks.total_rooms(GameState.CHAPTER_COUNT), 36 + 4 * (GameState.CHAPTER_COUNT - ChapterLooks.PAINTED))
	assert_eq(ChapterLooks.of(0), 1, "不合法的章號用第一章的外觀")


func test_chapter_7_is_four_stages_ending_with_the_crow_king() -> void:
	var data := load(CHAPTER_PATH % 7) as ChapterData
	assert_eq(data.display_name, "CHAPTER_7")
	assert_false(data.part_finale)
	var boss := data.get_level(3)
	assert_true(boss.is_boss, "7-4 是頭目關")
	assert_eq(boss.waves.size(), 1)
	assert_eq(boss.waves[0].spawns[0].enemy_id, &"crow_king")
	assert_true(ResourceLoader.exists("res://data/enemies/crow_king.tres"))
	for m in 3:
		var level := data.get_level(m)
		assert_false(level.is_boss)
		assert_true(level.waves.size() >= 3, "%s 至少三波" % level.id)
		for wave in level.waves:
			for entry in wave.spawns:
				assert_true(ResourceLoader.exists("res://data/enemies/%s.tres" % entry.enemy_id), "%s 的敵人 %s" % [level.id, entry.enemy_id])
		assert_true(level.companions.has(&"bulldog"), "貝德維爾同行")
	assert_eq(data.prologue.id, &"c7_prologue")
	assert_eq(data.teaser.id, &"c7_teaser")
	assert_true(ResourceLoader.exists("res://data/story/c7_camp1.tres"), "第七章營地的對白")
	assert_false(ResourceLoader.exists("res://data/story/c7_camp2.tres"), "第二部每章只有一次營地")
	var events := load(LevelEventTable.DEFAULT_PATH) as LevelEventTable
	for m in range(1, 5):
		assert_not_null(events.event_for_level(StringName("7-%d" % m)), "7-%d 有抉擇事件" % m)


func test_chapter_7_lines_fit_the_dialogue_box_in_three_languages() -> void:
	var ids: Array[String] = ["c7_prologue", "c7l1_before", "c7l1_after", "c7l2_before", "c7l2_after", "c7_camp1",
			"c7l3_before", "c7l3_after", "c7l4_before", "c7l4_after", "c7_teaser"]
	var total := 0
	var saved := TranslationServer.get_locale()
	for id in ids:
		var script := load("res://data/story/%s.tres" % id) as DialogueScript
		assert_not_null(script, id)
		for line in script.lines:
			total += 1
			for locale: String in ["zh_TW", "en", "ja"]:
				TranslationServer.set_locale(locale)
				var text := tr(line.text_key)
				assert_ne(text, line.text_key, "%s 有 %s 文字" % [line.text_key, locale])
				var limit: int = {"zh_TW": 26, "en": 110, "ja": 46}[locale]
				assert_true(text.length() <= limit, "%s(%s)%d 字,上限 %d" % [line.text_key, locale, text.length(), limit])
	TranslationServer.set_locale(saved)
	assert_eq(total, 55, "第七章 55 句")
	for expression: String in ["normal", "angry", "surprised", "happy"]:
		assert_true(ResourceLoader.exists("res://assets/portraits/crow_king/%s.png" % expression), "鴉王的頭像:" + expression)
	assert_ne(tr("SPEAKER_CROW_KING"), "SPEAKER_CROW_KING")


func test_the_four_foreshadowing_lines_are_in_part_one() -> void:
	var expected := {"l5_before": "STORY_L5_BEFORE_04", "c3l3_after": "STORY_C3L3_AFTER_04",
			"c4_camp1": "STORY_C4_CAMP1_06", "c4_camp2": "STORY_C4_CAMP2_06"}
	for id: String in expected:
		var script := load("res://data/story/%s.tres" % id) as DialogueScript
		var keys: Array[String] = []
		for line in script.lines:
			keys.append(line.text_key)
		assert_true(keys.has(expected[id]), "%s 有伏筆 %s" % [id, expected[id]])
		assert_ne(tr(expected[id]), expected[id])


func test_part_two_reuses_the_look_of_its_mapped_chapter() -> void:
	assert_eq(ChapterLooks.of(7), 1, "第七章沿用第一章的外觀")
	assert_eq(StoryArt.chapter_color(7), StoryArt.chapter_color(1))
	assert_eq(FieldcraftArt.chapter(7), FieldcraftArt.chapter(1), "章徽")
	assert_eq(BiomeWeather.kind_for(7, ""), BiomeWeather.kind_for(1, ""), "天氣")
	assert_eq(ChapterJournal.seal_for(7).region, ChapterJournal.seal_for(1).region, "旅行日誌的章印")
	var boss_room := ArenaProp.layout_for(7, 3, true)
	assert_eq(boss_room, ArenaProp.layout_for(1, 5), "7-4 用頭目關的掩體配置(中間留空)")
	assert_eq(ArenaProp.layout_for(7, 2), ArenaProp.layout_for(1, 2), "7-3 有治療泉")
	FormLight.apply(7)
	var rim := FormLight.rim
	FormLight.apply(1)
	assert_eq(rim, FormLight.rim, "立體受光的光色")
	assert_eq(ConversionAdvisor.chapter_counter(7), ConversionAdvisor.chapter_counter(1))
	var failure: GDScript = load("res://ui/screens/failure.gd")
	assert_eq(failure.call(&"tips_for_chapter", 7) as Array, failure.call(&"tips_for_chapter", 1) as Array)


## 節奏規則(和第一部相同):每章從 1 級開始,一般關升 1 至 2 級,頭目關 0 至 2 級。經驗值讀真正的敵人資料。
func test_part_two_levels_give_one_or_two_level_ups() -> void:
	var curve := load("res://data/difficulty.tres") as DifficultyData
	for n in range(ChapterLooks.PAINTED + 1, GameState.CHAPTER_COUNT + 1):
		var chapter := load("res://data/levels/chapter_%d.tres" % n) as ChapterData
		var hero := 1
		var progress := 0
		for level in chapter.levels:
			var gained := 0
			for wave in level.waves:
				for entry in wave.spawns:
					var enemy := load("res://data/enemies/%s.tres" % entry.enemy_id) as EnemyData
					assert_not_null(enemy, "%s 的敵人 %s 有資料" % [level.id, entry.enemy_id])
					if enemy != null:
						gained += entry.count * enemy.exp_value
			progress += gained
			var ups := 0
			while progress >= curve.exp_to_next(hero):
				progress -= curve.exp_to_next(hero)
				hero += 1
				ups += 1
			print("    %s  經驗 %d  升 %d 級 → 第 %d 級" % [level.id, gained, ups, hero])
			var fewest := 0 if level.is_boss else 1
			assert_true(ups >= fewest and ups <= 2, "%s 估計升 %d 級,目標 %d 至 2 級" % [level.id, ups, fewest])
			assert_true(level.par_time >= 45.0 and level.par_time <= 130.0, "%s 的三星時間合理" % level.id)


func test_chapter_7_is_stronger_than_chapter_6_but_not_a_wall() -> void:
	var scaling := load(DifficultyScaling.PATH) as DifficultyScaling
	assert_eq(scaling.chapter_hp_mult.size(), GameState.CHAPTER_COUNT, "每章一個生命倍率")
	assert_eq(scaling.chapter_damage_mult.size(), GameState.CHAPTER_COUNT, "每章一個傷害倍率")
	assert_true(scaling.chapter_hp(7) > scaling.chapter_hp(6))
	assert_true(scaling.chapter_damage(7) > scaling.chapter_damage(6))
	assert_true(scaling.chapter_hp(7) <= scaling.chapter_hp(6) * 1.35, "倍率的增幅和前幾章相若")
	# 鴉王在 7-4 的實際生命不高過最終頭目莫德雷德在 6-6 的:第七章是續篇的開頭,不是難度牆。
	var crow_king := (load("res://data/enemies/crow_king.tres") as EnemyData).max_hp * scaling.chapter_hp(7) \
			* scaling.hp_ramp_by_level[3] * scaling.boss_room_hp(7)
	var mordred := (load("res://data/enemies/mordred.tres") as EnemyData).max_hp * scaling.chapter_hp(6) * scaling.hp_ramp_by_level[5]
	assert_true(crow_king < mordred, "鴉王 %d < 莫德雷德 %d" % [crow_king, mordred])
	assert_true(crow_king > mordred * 0.5)
	# 第二部每章只有四關:頭目關另有一組倍率(資料檔),只影響那一章的最後一關;第一部不受影響。
	assert_true(scaling.boss_room_hp(7) < 1.0 and scaling.boss_room_damage(7) < 1.0, "7-4 的頭目另外調低")
	for n in range(1, ChapterLooks.PAINTED + 1):
		assert_almost_eq(scaling.boss_room_hp(n), 1.0, 0.001, "第 %d 章的頭目關不變" % n)
		assert_almost_eq(scaling.boss_room_damage(n), 1.0, 0.001)
	assert_almost_eq(scaling.boss_room_hp(99), 1.0, 0.001, "沒有寫的章 = 1.0")
	var was_mode := GameState.mode
	var was_chapter := GameState.chapter
	var was_index := GameState.level_index
	GameState.mode = &"story"
	GameState.chapter = 7
	GameState.level_index = 3
	var base := scaling.mode(GameState.difficulty)
	var boss_mode := DifficultyScaling.current_mode()
	assert_almost_eq(boss_mode.boss_hp_mult / base.boss_hp_mult,
			scaling.chapter_hp(7) * scaling.hp_ramp_by_level[3] * scaling.boss_room_hp(7), 0.01, "7-4 的頭目生命")
	assert_almost_eq(boss_mode.damage_mult / base.damage_mult,
			scaling.chapter_damage(7) * scaling.damage_ramp_by_level[3] * scaling.boss_room_damage(7), 0.01, "7-4 的傷害")
	GameState.level_index = 2
	assert_almost_eq(DifficultyScaling.current_mode().damage_mult / base.damage_mult,
			scaling.chapter_damage(7) * scaling.damage_ramp_by_level[2], 0.01, "7-3 不是頭目關")
	GameState.chapter = 6
	GameState.level_index = 5
	assert_almost_eq(DifficultyScaling.current_mode().boss_hp_mult / base.boss_hp_mult,
			scaling.chapter_hp(6) * scaling.hp_ramp_by_level[5], 0.01, "6-6 和之前一樣")
	GameState.mode = was_mode
	GameState.chapter = was_chapter
	GameState.level_index = was_index


func test_stage_ids_and_journey_totals_follow_the_room_table() -> void:
	assert_true(ProfileState.valid_stage("6-6"))
	assert_true(ProfileState.valid_stage("7-1"))
	assert_true(ProfileState.valid_stage("7-4"))
	assert_false(ProfileState.valid_stage("7-5"), "第七章只有 4 關")
	assert_false(ProfileState.valid_stage("%d-1" % (GameState.CHAPTER_COUNT + 1)))
	var run := ProfileState.clean_run({"id": "r", "character_id": "golden_knight", "mode": "story", "chapter": 7})
	assert_eq(run.get("chapter", 0), 7, "第七章的冒險不會被記成第六章")


func test_save_v14_keeps_old_saves_and_opens_chapter_7() -> void:
	assert_eq(SaveStore.VERSION, 14)
	var store := SaveStore.new(SAVE_PATH)
	# 第 13 版、已全破第一部、沒有進行中的關卡:標題預設選第七章;進度原樣保留。
	_write_raw({"version": 13, "chapter": 6, "chapters_cleared": 6, "chapter_cleared": true, "snacks": 88,
			"best_stars": {"6-6": 3}})
	var data := store.read()
	assert_eq(data["version"], 13)
	assert_eq(data["chapters_cleared"], 6)
	assert_eq(data["chapter"], 7, "第一部全破:預設選第七章")
	assert_eq(data["snacks"], 88)
	assert_eq(data["best_stars"].get("6-6", 0), 3)
	# 還在等片尾的第 13 版存檔:原樣保留(繼續時先播完第一部的片尾)。
	_write_raw({"version": 13, "chapter": 6, "chapters_cleared": 6, "chapter_cleared": true, "chapter_departure": 6})
	data = store.read()
	assert_eq(data["chapter"], 6)
	assert_eq(data["chapter_departure"], 6)
	# 第六章打到一半的存檔不動。
	_write_raw({"version": 13, "chapter": 6, "chapters_cleared": 5, "chapter_cleared": true, "level_index": 3})
	data = store.read()
	assert_eq(data["chapter"], 6)
	assert_eq(data["level_index"], 3)
	# 第 14 版記得第七章的進度。
	_write_raw({"version": 14, "chapter": 7, "chapters_cleared": 7, "chapter_cleared": true, "level_index": 2})
	data = store.read()
	assert_eq(data["chapter"], 7)
	assert_eq(data["chapters_cleared"], 7)
	assert_eq(data["level_index"], 2)
	store.delete()


func _write_raw(raw: Dictionary) -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(raw))
	file.close()


## 第六章 = 第一部完:不是全劇終;預告之後播製作名單,回到標題時第七章已經開放。
func test_chapter_6_ends_part_one_with_credits_and_unlocks_chapter_7() -> void:
	SaveStore.new(SAVE_PATH).write_data({"level_index": 5, "chapter": 6, "chapters_cleared": 5,
			"chapter_cleared": true})
	make_flow(true, 1234, true)
	await wait_frames(1)
	assert_true(flow.is_part_finale(6))
	assert_false(flow.is_part_finale(7), "最後一章是全劇終,不是一部的結尾")
	assert_false(flow.is_part_finale(5))
	flow.get_screen().emit_signal(&"continue_pressed")
	assert_true(await wait_until(func() -> bool:
		if flow.state == FlowMain.State.STORY:
			skip_dialogue()
		elif flow.state == FlowMain.State.LEVEL:
			_auto_step()
		return flow.state == FlowMain.State.RESULTS, 10.0))
	var result := flow.get_last_result()
	assert_eq(result["level_id"], &"6-6")
	assert_true(result["is_final"])
	assert_false(result["game_complete"], "還有第二部")
	assert_true(result["part_complete"], "第一部完")
	assert_true(result["next_chapter_unlocked"], "第七章開放")
	flow.get_screen().emit_signal(&"continue_pressed")
	assert_true(await wait_until(func() -> bool: return flow.is_story_playing() and flow.get_story_id() == &"c6_teaser"))
	skip_dialogue()
	assert_true(await wait_until(func() -> bool: return flow.get_credits() != null and not flow.is_switching()),
			"第一部完:播製作名單")
	flow.get_credits().emit_signal(&"closed")
	assert_true(await wait_until(func() -> bool: return flow.state == FlowMain.State.TITLE and flow.get_credits() == null))
	assert_eq(flow.max_selectable_chapter(), 7)
	assert_eq(read_save()["chapters_cleared"], 6)


## 第七章從開場繪本玩到鴉王:4 關、一次營地(7-2 之後)、打完是全劇終(目前的最後一章)。
func test_chapter_7_plays_from_prologue_to_the_crow_king() -> void:
	SaveStore.new(SAVE_PATH).write_data({"chapter": 6, "chapters_cleared": 6, "chapter_cleared": true})
	make_flow(true, 77, true)
	await wait_frames(1)
	var stories: Array[StringName] = []
	var levels: Array[StringName] = []
	var camps: Array[int] = []
	var pressed: Array[StringName] = []
	EventBus.level_started.connect(func(id: StringName) -> void: levels.append(id))
	GameState.chapter = 7
	flow.get_screen().emit_signal(&"new_game_pressed")
	var done := await wait_until(func() -> bool:
		if flow.state == FlowMain.State.STORY:
			var id := flow.get_story_id()
			if id != &"" and not stories.has(id):
				stories.append(id)
			skip_dialogue()
		elif flow.state == FlowMain.State.LEVEL:
			_auto_step()
		elif flow.state == FlowMain.State.CAMP:
			if not camps.has(flow.get_level_index()):
				camps.append(flow.get_level_index())
				EventBus.camp_left.emit()
		elif flow.state == FlowMain.State.RESULTS:
			var shown := flow.get_last_result()
			if shown.get("is_final", false):
				return true
			if not pressed.has(shown["level_id"]):
				pressed.append(shown["level_id"])
				flow.get_screen().emit_signal(&"continue_pressed")
		return false, 60.0)
	assert_true(done, "第七章可以玩到最後(停在 %s,已過 %s)" % [FlowMain.State.keys()[flow.state], str(levels)])
	assert_eq(levels, [&"7-1", &"7-2", &"7-3", &"7-4"] as Array[StringName])
	assert_eq(camps, [1] as Array[int], "一次營地(7-2 之後)")
	var result := flow.get_last_result()
	assert_eq(result["level_id"], &"7-4")
	assert_eq(result["level_count"], 4)
	assert_true(result["game_complete"], "目前的最後一章")
	assert_false(result["part_complete"])
	assert_eq(GameState.chapters_cleared, 7)
	for id: StringName in [&"c7_prologue", &"c7l1_before", &"c7l1_after", &"c7l2_before", &"c7l2_after", &"c7l3_before",
			&"c7l3_after", &"c7l4_before", &"c7l4_after"]:
		assert_true(stories.has(id), "播了 %s" % id)
	assert_true(GameState.profile.journey.seen_stages.has("7-4"), "旅途紀錄記下 7-4")
