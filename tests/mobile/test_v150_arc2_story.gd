extends "res://tests/line_b/flow_test_base.gd"
## v1.5.0: 第二部《無劍之王》（第 7–10 章）全流程、文稿、三語對白、舊王頭像、語音音高與六英雄圖鑑來歷回歸測試。

const StoryDoc := preload("res://tests/line_b/story_doc.gd")
const ARC2_DOC := "res://docs/STORY_ARC2.md"
const ARC2_DIR := "res://data/story/arc2/"
const OLD_KINGS: Array[String] = ["crow_king", "moon_wolf", "jellyfish_queen", "azure_salamander"]
const EXPECTED_SCRIPTS: Array[String] = [
	"c7_before", "c7_after",
	"c8_before", "c8_after",
	"c9_before", "c9_after",
	"c10_before", "c10_after",
]


func _forget_trials() -> void:
	if FileAccess.file_exists(KingdomTrials.STATE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(KingdomTrials.STATE_PATH))
	KingdomTrials.clear_active()


func _tr_in(lang: String, key: String) -> String:
	var prev := TranslationServer.get_locale()
	TranslationServer.set_locale(lang)
	var out := TranslationServer.translate(key)
	TranslationServer.set_locale(prev)
	return out


func before_each() -> void:
	_forget_trials()


func after_each() -> void:
	await super()
	_forget_trials()


func test_arc2_manuscript_matches_compiled_tres_and_trilingual_limits() -> void:
	var doc := StoryDoc.parse(ARC2_DOC)
	assert_eq(doc.keys(), EXPECTED_SCRIPTS as Array, "STORY_ARC2.md 應包含第 7–10 章共 8 段腳本")
	var cfg := load("res://ui/dialogue/dialogue_config.tres") as DialogueConfig
	assert_not_null(cfg)

	var total_lines := 0
	for id in EXPECTED_SCRIPTS:
		var path := ARC2_DIR + id + ".tres"
		assert_true(ResourceLoader.exists(path), "%s 存在" % path)
		var script := load(path) as DialogueScript
		assert_not_null(script)
		var expected: Array = doc[id]
		assert_eq(script.id, StringName(id))
		assert_true(script.skippable)
		assert_eq(script.lines.size(), expected.size(), "%s 句數一致" % id)
		for i in script.lines.size():
			var line := script.lines[i]
			var want: Dictionary = expected[i]
			total_lines += 1
			assert_eq(line.text_key, want["key"])
			assert_eq(line.speaker, StringName(want["speaker"]))
			assert_eq(line.expression, StringName(want["expression"]))
			var zh_msg := _tr_in("zh_TW", line.text_key)
			var en_msg := _tr_in("en", line.text_key)
			var ja_msg := _tr_in("ja", line.text_key)
			assert_true(zh_msg != line.text_key and en_msg != line.text_key and ja_msg != line.text_key,
				"%s 三語皆有譯文" % line.text_key)
			assert_true(zh_msg.length() <= 26, "%s 繁中長度 %d <= 26" % [line.text_key, zh_msg.length()])
			var portrait := "res://assets/portraits/%s/%s.png" % [line.speaker, line.expression]
			assert_true(ResourceLoader.exists(portrait), "%s 頭像存在: %s" % [line.text_key, portrait])
			assert_true(cfg.speaker_pitch.has(String(line.speaker)), "%s 有語音音高" % line.speaker)
			var sp_key := "SPEAKER_" + String(line.speaker).to_upper()
			for lang in ["zh_TW", "en", "ja"]:
				assert_ne(_tr_in(lang, sp_key), sp_key, "%s 有 %s 名牌" % [sp_key, lang])
	assert_true(total_lines >= 75, "第二部總句數達標 (%d)" % total_lines)


func test_arc1_four_foreshadowing_lines_are_compiled_and_localized() -> void:
	var expected := {
		"l5_before": "STORY_L5_BEFORE_02B",
		"c3l3_after": "STORY_C3L3_AFTER_04",
		"c4_camp1": "STORY_C4_CAMP1_04B",
		"c4l4_after": "STORY_C4L4_AFTER_02B",
	}
	for script_id: String in expected:
		var script := load("res://data/story/%s.tres" % script_id) as DialogueScript
		assert_not_null(script)
		var key: String = expected[script_id]
		var found := false
		for line in script.lines:
			if line.text_key == key:
				found = true
				break
		assert_true(found, "%s 包含伏筆 %s" % [script_id, key])
		for lang in ["zh_TW", "en", "ja"]:
			assert_ne(_tr_in(lang, key), key, "%s 有 %s 譯文" % [key, lang])


func test_old_king_portraits_resolve_their_own_painted_idle_frames() -> void:
	# The dialogue box reuses one TextureRect when the speaker changes.
	var portrait := UiKit.texture_rect(null)
	portrait.size = Vector2(48, 48)
	add_child(portrait)
	for boss_id in OLD_KINGS:
		var tex := load("res://assets/portraits/%s/normal.png" % boss_id) as Texture2D
		assert_not_null(tex, "%s 頭像可載入" % boss_id)
		if tex == null:
			continue
		assert_eq(tex.get_size(), Vector2(48, 48), "%s 頭像為 48x48" % boss_id)
		portrait.texture = tex
		await wait_frames(2)
		var surface := portrait.get_node_or_null("IllustratedSurface")
		assert_not_null(surface, boss_id)
		if surface == null:
			continue
		assert_eq(surface.get("_kind"), "portrait", boss_id)
		var idle := surface.get("_tex") as AtlasTexture
		assert_not_null(idle, boss_id)
		if idle == null:
			continue
		assert_eq(idle, StoryArt.actor(boss_id, 0), boss_id)
		assert_eq(idle.atlas.resource_path, "res://assets/illustrated/bosses/%s.webp" % boss_id)
		assert_eq(idle.atlas.get_size(), Vector2(1280, 320), boss_id)
		var sharp := StoryArt.fine(idle) as AtlasTexture
		assert_not_null(sharp, boss_id)
		if sharp != null:
			assert_eq(sharp.atlas.resource_path, "res://assets/illustrated/hd/sprites/bosses/%s.webp" % boss_id)
			assert_eq(sharp.region, Rect2(idle.region.position * 2, idle.region.size * 2), boss_id)
	portrait.free()


func test_hero_lore_origins() -> void:
	for cid in Characters.IDS:
		var data := Characters.get_data(cid)
		assert_true(data.lore_key != "", "%s 有圖鑑來歷鍵" % cid)
		for lang in ["zh_TW", "en", "ja"]:
			assert_ne(_tr_in(lang, data.lore_key), data.lore_key, "%s 來歷有 %s 譯文" % [cid, lang])


func test_frontier_levels_wire_arc2_stories_and_canonical_companions() -> void:
	var expected_companions := {
		1: [&"bulldog"],
		2: [&"bulldog", &"lancelot"],
		3: [&"tristan", &"gawain"],
		4: [&"bulldog", &"lancelot", &"tristan", &"gawain"],
	}
	for stage in range(1, 5):
		var level := KingdomTrials.build_frontier_level(stage)
		var ch := 6 + stage
		assert_not_null(level.story_before, "第 %d 章有開打前對白" % ch)
		assert_not_null(level.story_after, "第 %d 章有和解對白" % ch)
		assert_eq(level.story_before.id, StringName("c%d_before" % ch))
		assert_eq(level.story_after.id, StringName("c%d_after" % ch))
		assert_eq(level.companions.size(), (expected_companions[stage] as Array).size())


func test_arc2_chapter_7_plays_story_before_and_story_after_in_flow() -> void:
	make_flow(false, 1234, true)
	await wait_frames(1)
	var seen_scripts: Array[StringName] = []
	var hook := func(id: StringName) -> void: seen_scripts.append(id)
	EventBus.dialogue_started.connect(hook)
	flow._on_title_trial(KingdomTrials.frontier_request(1))
	assert_true(await wait_until(func() -> bool: return flow.state == FlowMain.State.STORY), "進入第 7 章開打前對白")
	var dlg: Node = flow.get_dialogue_box()
	assert_not_null(dlg)
	dlg.call(&"skip")
	assert_true(await wait_until(flow.is_level_running), "略過開場對白後開打")
	assert_true(await wait_until(func() -> bool:
		if flow.state == FlowMain.State.LEVEL:
			_auto_step()
		return flow.state == FlowMain.State.STORY, 20.0), "打贏鴉王後進入和解對白")
	flow.get_dialogue_box().call(&"skip")
	assert_true(await wait_until(func() -> bool: return flow.state == FlowMain.State.RESULTS), "播完和解對白後進入結算")
	EventBus.dialogue_started.disconnect(hook)
	assert_eq(seen_scripts, [&"c7_before", &"c7_after"] as Array[StringName], "完整播完 c7_before 與 c7_after")
	assert_eq(KingdomTrials.frontier_cleared_stages(), [1] as Array[int])
	assert_eq(GameState.CHAPTER_COUNT, 6, "第一部主線章數與 v13 存檔結構維持零更動")
