extends "res://tests/line_b/flow_test_base.gd"
## v1.4 第二部《無劍之王》(docs/requests/20261216-INT-story-arc2.md):
## 章數、外觀沿用表、存檔 v14、第六章 = 第一部完,以及第二部每一章(4 關、一次營地、一位舊王)。

const ARC2_FIRST: int = ChapterLooks.PAINTED + 1
## 第二部每一章:頭目、名牌鍵、頭目頭像的表情、對白句數、沿用哪一章的外觀。新增一章時在這裡加一行。
const ARC2: Dictionary = {
	7: {"boss": "crow_king", "speaker": "SPEAKER_CROW_KING", "moods": ["normal", "angry", "surprised", "happy"], "lines": 65, "look": 1},
	8: {"boss": "moon_wolf", "speaker": "SPEAKER_MOON_WOLF", "moods": ["normal", "angry", "happy"], "lines": 58, "look": 3},
	9: {"boss": "jellyfish_queen", "speaker": "SPEAKER_JELLYFISH_QUEEN", "moods": ["normal", "angry", "sleepy"], "lines": 63, "look": 4},
	10: {"boss": "azure_salamander", "speaker": "SPEAKER_AZURE_SALAMANDER", "moods": ["normal", "surprised", "happy"], "lines": 76, "look": 2},
}


func test_every_part_two_chapter_is_listed_here() -> void:
	for n in range(ARC2_FIRST, GameState.CHAPTER_COUNT + 1):
		assert_true(ARC2.has(n), "第 %d 章要寫進這個測試的 ARC2 表" % n)
	assert_eq(ARC2.size(), GameState.CHAPTER_COUNT - ChapterLooks.PAINTED)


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


func test_each_part_two_chapter_is_four_stages_ending_with_its_old_king() -> void:
	var events := load(LevelEventTable.DEFAULT_PATH) as LevelEventTable
	for n: int in ARC2:
		var data := load(CHAPTER_PATH % n) as ChapterData
		assert_eq(data.display_name, "CHAPTER_%d" % n)
		assert_false(data.part_finale)
		var boss := data.get_level(3)
		assert_true(boss.is_boss, "%d-4 是頭目關" % n)
		assert_eq(boss.waves.size(), 1)
		assert_eq(String(boss.waves[0].spawns[0].enemy_id), ARC2[n]["boss"])
		assert_true(ResourceLoader.exists("res://data/enemies/%s.tres" % ARC2[n]["boss"]))
		for m in 3:
			var level := data.get_level(m)
			assert_false(level.is_boss)
			assert_true(level.waves.size() >= 3, "%s 至少三波" % level.id)
			for wave in level.waves:
				for entry in wave.spawns:
					assert_true(ResourceLoader.exists("res://data/enemies/%s.tres" % entry.enemy_id), "%s 的敵人 %s" % [level.id, entry.enemy_id])
			assert_true(level.companions.has(&"bulldog"), "貝德維爾同行")
		assert_eq(data.prologue.id, StringName("c%d_prologue" % n))
		assert_eq(data.teaser.id, StringName("c%d_teaser" % n))
		assert_true(ResourceLoader.exists("res://data/story/c%d_camp1.tres" % n), "第 %d 章營地的對白" % n)
		assert_false(ResourceLoader.exists("res://data/story/c%d_camp2.tres" % n), "第二部每章只有一次營地")
		for m in range(1, 5):
			assert_not_null(events.event_for_level(StringName("%d-%d" % [n, m])), "%d-%d 有抉擇事件" % [n, m])


func test_part_two_lines_fit_the_dialogue_box_in_three_languages() -> void:
	var saved := TranslationServer.get_locale()
	for n: int in ARC2:
		var ids: Array[String] = ["c%d_prologue" % n, "c%d_camp1" % n, "c%d_teaser" % n]
		for m in range(1, 5):
			ids.append("c%dl%d_before" % [n, m])
			ids.append("c%dl%d_after" % [n, m])
		var total := 0
		for id in ids:
			var script := load("res://data/story/%s.tres" % id) as DialogueScript
			assert_not_null(script, id)
			if script == null:
				continue
			for line in script.lines:
				total += 1
				for locale: String in ["zh_TW", "en", "ja"]:
					TranslationServer.set_locale(locale)
					var text := tr(line.text_key)
					assert_ne(text, line.text_key, "%s 有 %s 文字" % [line.text_key, locale])
					var limit: int = {"zh_TW": 26, "en": 110, "ja": 46}[locale]
					assert_true(text.length() <= limit, "%s(%s)%d 字,上限 %d" % [line.text_key, locale, text.length(), limit])
		TranslationServer.set_locale(saved)
		assert_eq(total, ARC2[n]["lines"], "第 %d 章的句數" % n)
		for expression: String in ARC2[n]["moods"]:
			assert_true(ResourceLoader.exists("res://assets/portraits/%s/%s.png" % [ARC2[n]["boss"], expression]),
					"%s 的頭像:%s" % [ARC2[n]["boss"], expression])
		assert_ne(tr(ARC2[n]["speaker"]), ARC2[n]["speaker"])


## 2026-12-17 故事重編(docs/requests/20261217-INT-story-recompose.md):十章每一句都要放得進對白框。
func test_every_chapter_line_fits_the_dialogue_box_in_three_languages() -> void:
	var saved := TranslationServer.get_locale()
	var total := 0
	for file: String in DirAccess.get_files_at("res://data/story/"):
		var name := file.trim_suffix(".remap")
		if not name.ends_with(".tres"):
			continue
		var script := load("res://data/story/" + name) as DialogueScript
		assert_not_null(script, name)
		if script == null:
			continue
		for line in script.lines:
			total += 1
			for locale: String in ["zh_TW", "en", "ja"]:
				TranslationServer.set_locale(locale)
				var text := tr(line.text_key)
				assert_ne(text, line.text_key, "%s 有 %s 文字" % [line.text_key, locale])
				var limit: int = {"zh_TW": 26, "en": 110, "ja": 46}[locale]
				assert_true(text.length() <= limit, "%s(%s)%d 字,上限 %d" % [line.text_key, locale, text.length(), limit])
	TranslationServer.set_locale(saved)
	assert_eq(total, 747, "十章 140 段共 747 句")


## 貫穿十章的線索:每一條都要「先埋、後收」。[段落, 鍵, 繁中裡一定要有的字]
func test_the_through_lines_are_planted_and_paid_off() -> void:
	var saved := TranslationServer.get_locale()
	TranslationServer.set_locale("zh_TW")
	var beats: Array = [
		["l1_after", "STORY_L1_AFTER_08", "樹枝是誰丟的"],       # 謎題:樹枝是誰丟的
		["l1_after", "STORY_L1_AFTER_11", "青苔"],               # 石頭上的第二行字
		["l5_before", "STORY_L5_BEFORE_03", "我們大王"],         # 烏鴉的大王(第七章)
		["l6_after", "STORY_L6_AFTER_06", "樹枝是誰丟的"],       # 摩根娜把問題丟回來
		["c3l3_after", "STORY_C3L3_AFTER_04", "圓桌底下"],       # 圓桌底下(第十章)
		["c4_camp1", "STORY_C4_CAMP1_06", "擋著海"],             # 水母女皇(第九章)
		["c4_camp2", "STORY_C4_CAMP2_03", "不是你"],             # 老國王的那兩個字
		["c4_camp2", "STORY_C4_CAMP2_05", "紋章"],               # 月狼王(第八章)
		["c6l4_before", "STORY_C6L4_BEFORE_05", "老夫"],         # 梅林承認是他丟的
		["c6l6_after", "STORY_C6L6_AFTER_04", "放得下此劍者"],   # 第二行字揭曉
		["c6l6_after", "STORY_C6L6_AFTER_20", "四盞光"],         # 第二部的引子
		["c7l2_after", "STORY_C7L2_AFTER_03", "月光、海、火"],   # 四筆舊帳
		["c10l3_after", "STORY_C10L3_AFTER_05", "丟樹枝"],       # 老國王的信
		["c10l3_after", "STORY_C10L3_AFTER_06", "不是你"],       # 「不是你」的真正意思
		["c10_teaser", "STORY_C10_TEASER_05", "是誰丟的"],       # 全劇最後一句
	]
	for beat: Array in beats:
		var script := load("res://data/story/%s.tres" % beat[0]) as DialogueScript
		var keys: Array[String] = []
		for line in script.lines:
			keys.append(line.text_key)
		assert_true(keys.has(beat[1]), "%s 有 %s" % [beat[0], beat[1]])
		assert_true(tr(beat[1]).contains(beat[2]), "%s 要提到「%s」,實際:%s" % [beat[1], beat[2], tr(beat[1])])
	TranslationServer.set_locale(saved)


## 第二部一共四位舊王;最後一章是蒼焰蜥王,最後一關四位同伴到齊(全劇只有這一關和 6-6)。
func test_part_two_is_complete_at_ten_chapters() -> void:
	assert_eq(GameState.CHAPTER_COUNT, 10, "第一部 6 章 + 第二部 4 章")
	assert_eq(ARC2.size(), 4, "四位舊王")
	var last := load("res://data/levels/level_10_4.tres") as LevelData
	assert_eq(last.companions.size(), 4, "全劇最後一關四位同伴到齊")
	for who: StringName in [&"bulldog", &"lancelot", &"tristan", &"gawain"]:
		assert_true(last.companions.has(who), "%s 在最後一關" % who)
	var story := load("res://data/story/c10l4_after.tres") as DialogueScript
	var speakers: Array[StringName] = []
	for line: DialogueLine in story.lines:
		speakers.append(line.speaker)
	for king: String in ["azure_salamander", "crow_king", "moon_wolf", "jellyfish_queen"]:
		assert_true(speakers.has(StringName(king)), "結局裡 %s 入座" % king)


func test_part_two_reuses_the_look_of_its_mapped_chapter() -> void:
	var failure: GDScript = load("res://ui/screens/failure.gd")
	for n: int in ARC2:
		var look: int = ARC2[n]["look"]
		assert_eq(ChapterLooks.of(n), look, "第 %d 章沿用第 %d 章的外觀" % [n, look])
		assert_eq(StoryArt.chapter_color(n), StoryArt.chapter_color(look))
		assert_eq(FieldcraftArt.chapter(n), FieldcraftArt.chapter(look), "章徽")
		assert_eq(BiomeWeather.kind_for(n, ""), BiomeWeather.kind_for(look, ""), "天氣")
		assert_eq(ChapterJournal.seal_for(n).region, ChapterJournal.seal_for(look).region, "旅行日誌的章印")
		assert_eq(ArenaProp.layout_for(n, 3, true), ArenaProp.layout_for(look, 5), "%d-4 用頭目關的掩體配置(中間留空)" % n)
		assert_eq(ArenaProp.layout_for(n, 2), ArenaProp.layout_for(look, 2), "%d-3 的掩體配置" % n)
		FormLight.apply(n)
		var rim := FormLight.rim
		FormLight.apply(look)
		assert_eq(rim, FormLight.rim, "立體受光的光色")
		assert_eq(ConversionAdvisor.chapter_counter(n), ConversionAdvisor.chapter_counter(look))
		assert_eq(failure.call(&"tips_for_chapter", n) as Array, failure.call(&"tips_for_chapter", look) as Array)
	FormLight.apply(1)


## 節奏規則(和第一部相同):每章從 1 級開始,一般關升 1 至 2 級,頭目關 0 至 2 級。經驗值讀真正的敵人資料。
func test_part_two_levels_give_one_or_two_level_ups() -> void:
	var curve := load("res://game/progression/difficulty.tres") as DifficultyData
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


func test_part_two_is_stronger_each_chapter_but_never_a_wall() -> void:
	var scaling := load(DifficultyScaling.PATH) as DifficultyScaling
	assert_eq(scaling.chapter_hp_mult.size(), GameState.CHAPTER_COUNT, "每章一個生命倍率")
	assert_eq(scaling.chapter_damage_mult.size(), GameState.CHAPTER_COUNT, "每章一個傷害倍率")
	var mordred := (load("res://data/enemies/mordred.tres") as EnemyData).max_hp * scaling.chapter_hp(6) * scaling.hp_ramp_by_level[5]
	var was_mode := GameState.mode
	var was_chapter := GameState.chapter
	var was_index := GameState.level_index
	GameState.mode = &"story"
	var base := scaling.mode(GameState.difficulty)
	for n: int in ARC2:
		assert_true(scaling.chapter_hp(n) > scaling.chapter_hp(n - 1))
		assert_true(scaling.chapter_damage(n) > scaling.chapter_damage(n - 1))
		assert_true(scaling.chapter_hp(n) <= scaling.chapter_hp(n - 1) * 1.35, "倍率的增幅和前幾章相若")
		# 舊王在第 4 關的實際生命不高過最終頭目莫德雷德在 6-6 的:第二部每章從 1 級開始、只有四關,不是難度牆。
		var boss := (load("res://data/enemies/%s.tres" % ARC2[n]["boss"]) as EnemyData).max_hp * scaling.chapter_hp(n) \
				* scaling.hp_ramp_by_level[3] * scaling.boss_room_hp(n)
		assert_true(boss < mordred, "%s %d < 莫德雷德 %d" % [ARC2[n]["boss"], boss, mordred])
		assert_true(boss > mordred * 0.5)
		# 第二部每章只有四關:頭目關另有一組倍率(資料檔),只影響那一章的最後一關。
		# 傷害倍率可以剛好是 1.0（第九章：水母女皇慢，機器人校準後不用再減傷害），但不會加碼。
		assert_true(scaling.boss_room_hp(n) < 1.0 and scaling.boss_room_damage(n) <= 1.0, "%d-4 的頭目另外調低" % n)
		GameState.chapter = n
		GameState.level_index = 3
		var boss_mode := DifficultyScaling.current_mode()
		assert_almost_eq(boss_mode.boss_hp_mult / base.boss_hp_mult,
				scaling.chapter_hp(n) * scaling.hp_ramp_by_level[3] * scaling.boss_room_hp(n), 0.01, "%d-4 的頭目生命" % n)
		assert_almost_eq(boss_mode.damage_mult / base.damage_mult,
				scaling.chapter_damage(n) * scaling.damage_ramp_by_level[3] * scaling.boss_room_damage(n), 0.01, "%d-4 的傷害" % n)
		GameState.level_index = 2
		assert_almost_eq(DifficultyScaling.current_mode().damage_mult / base.damage_mult,
				scaling.chapter_damage(n) * scaling.damage_ramp_by_level[2], 0.01, "%d-3 不是頭目關" % n)
	# 第一部不受影響。
	for n in range(1, ChapterLooks.PAINTED + 1):
		assert_almost_eq(scaling.boss_room_hp(n), 1.0, 0.001, "第 %d 章的頭目關不變" % n)
		assert_almost_eq(scaling.boss_room_damage(n), 1.0, 0.001)
	assert_almost_eq(scaling.boss_room_hp(99), 1.0, 0.001, "沒有寫的章 = 1.0")
	GameState.chapter = 6
	GameState.level_index = 5
	assert_almost_eq(DifficultyScaling.current_mode().boss_hp_mult / base.boss_hp_mult,
			scaling.chapter_hp(6) * scaling.hp_ramp_by_level[5], 0.01, "6-6 和之前一樣")
	GameState.mode = was_mode
	GameState.chapter = was_chapter
	GameState.level_index = was_index


func test_stage_ids_and_journey_totals_follow_the_room_table() -> void:
	assert_true(ProfileState.valid_stage("6-6"))
	for n: int in ARC2:
		assert_true(ProfileState.valid_stage("%d-1" % n))
		assert_true(ProfileState.valid_stage("%d-4" % n))
		assert_false(ProfileState.valid_stage("%d-5" % n), "第 %d 章只有 4 關" % n)
		var run := ProfileState.clean_run({"id": "r", "character_id": "golden_knight", "mode": "story", "chapter": n})
		assert_eq(run.get("chapter", 0), n, "第 %d 章的冒險不會被記成別的章" % n)
	assert_false(ProfileState.valid_stage("%d-1" % (GameState.CHAPTER_COUNT + 1)))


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
	# 第 14 版記得第二部每一章的進度。
	for n: int in ARC2:
		_write_raw({"version": 14, "chapter": n, "chapters_cleared": n, "chapter_cleared": true, "level_index": 2})
		data = store.read()
		assert_eq(data["chapter"], n)
		assert_eq(data["chapters_cleared"], n)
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
	assert_false(flow.is_part_finale(7), "第二部的章不是一部的結尾")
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


## 第二部每一章從開場繪本玩到舊王:4 關、一次營地(第 2 關之後)。最後一章打完是全劇終;
## 其他章打完播下一章的預告,再直接接下一章的開場繪本(和第一部的章與章之間相同)。
func test_each_part_two_chapter_plays_from_prologue_to_its_old_king() -> void:
	var levels: Array[StringName] = []
	EventBus.level_started.connect(func(id: StringName) -> void: levels.append(id))
	for n: int in ARC2:
		var last := n == GameState.CHAPTER_COUNT
		reset_settings()
		SaveStore.new(SAVE_PATH).write_data({"chapter": n - 1, "chapters_cleared": n - 1, "chapter_cleared": true})
		make_flow(true, 70 + n, true)
		await wait_frames(1)
		var stories: Array[StringName] = []
		var camps: Array[int] = []
		var pressed: Array[StringName] = []
		levels.clear()
		GameState.chapter = n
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
		assert_true(done, "第 %d 章可以玩到最後(停在 %s,已過 %s)" % [n, FlowMain.State.keys()[flow.state], str(levels)])
		var want: Array[StringName] = []
		for m in range(1, 5):
			want.append(StringName("%d-%d" % [n, m]))
		assert_eq(levels, want)
		assert_eq(camps, [1] as Array[int], "一次營地(%d-2 之後)" % n)
		var result := flow.get_last_result()
		assert_eq(result["level_id"], StringName("%d-4" % n))
		assert_eq(result["level_count"], 4)
		assert_eq(result["game_complete"], last, "全劇終只在目前的最後一章")
		assert_eq(result["next_chapter_unlocked"], not last)
		assert_false(result["part_complete"])
		assert_eq(GameState.chapters_cleared, n)
		for part: String in ["_prologue", "l1_before", "l1_after", "l2_before", "l2_after", "l3_before", "l3_after",
				"l4_before", "l4_after"]:
			assert_true(stories.has(StringName("c%d%s" % [n, part])), "播了 c%d%s" % [n, part])
		assert_true(GameState.profile.journey.seen_stages.has("%d-4" % n), "旅途紀錄記下 %d-4" % n)
		if not last:
			flow.get_screen().emit_signal(&"continue_pressed")
			assert_true(await wait_until(func() -> bool:
				return flow.is_story_playing() and flow.get_story_id() == StringName("c%d_teaser" % n)), "第 %d 章的預告" % n)
			skip_dialogue()
			assert_true(await wait_until(func() -> bool:
				return flow.is_story_playing() and flow.get_story_id() == StringName("c%d_prologue" % (n + 1))),
					"預告之後接第 %d 章的開場繪本" % (n + 1))
			assert_eq(GameState.chapter, n + 1)
		else:
			# 最後一章(全劇的結局):結算 → 終幕 cN_teaser → 製作名單 → 標題;沒有下一章可以去。
			flow.get_screen().emit_signal(&"continue_pressed")
			assert_true(await wait_until(func() -> bool:
				return flow.is_story_playing() and flow.get_story_id() == StringName("c%d_teaser" % n)), "第 %d 章的終幕" % n)
			skip_dialogue()
			assert_true(await wait_until(func() -> bool: return flow.get_credits() != null and not flow.is_switching()),
					"終幕之後播製作名單")
			flow.get_credits().emit_signal(&"closed")
			assert_true(await wait_until(func() -> bool:
				return flow.state == FlowMain.State.TITLE and flow.get_credits() == null), "製作名單關掉後回到標題")
			assert_eq(flow.max_selectable_chapter(), GameState.CHAPTER_COUNT)
			assert_eq(read_save()["chapters_cleared"], GameState.CHAPTER_COUNT)
		flow.queue_free()
		flow = null
		await wait_frames(2)
