extends Node
## 第二部的實拍工具(不是測試):在指定的場景上播幾句對白(第二部各章,以及 2026-12-17 重編後十章的關鍵句)、開一次「第一部 完」的結算,各存一張圖。
## 用法:xvfb-run -a -s "-screen 0 1200x2000x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy \
##       res://tests/integration/story_arc2_capture.tscn -- --out=<資料夾>
## 只讀遊戲資料;不寫存檔。

const DIALOGUE := "res://ui/dialogue/dialogue_box.tscn"
const RESULTS := "res://ui/screens/results.tscn"
## [檔名, 背景場景, 對白段, 第幾句(從 1 起)]
const SHOTS: Array = [
	["c7_prologue_02", "wheat_field", "c7_prologue", 2],
	["c7_prologue_05", "wheat_field", "c7_prologue", 5],
	["c7l2_after_01", "crow_forest", "c7l2_after", 1],
	["c7l4_before_crow_king", "sword_stone", "c7l4_before", 2],
	["c7l4_before_goldie", "sword_stone", "c7l4_before", 6],
	["c7l4_after_crow_king", "sword_stone", "c7l4_after", 6],
	["c7_teaser_02", "sword_stone", "c7_teaser", 2],
	["c8_prologue_02", "misty_lake", "c8_prologue", 2],
	["c8l2_before_moon_wolf", "fairy_forest", "c8l2_before", 1],
	["c8l4_before_goldie", "stone_circle", "c8l4_before", 6],
	["c8l4_after_moon_wolf", "stone_circle", "c8l4_after", 5],
	["c8l4_after_mordred", "stone_circle", "c8l4_after", 7],
	["c8_teaser_01", "stone_circle", "c8_teaser", 1],
	["c9_prologue_02", "golden_beach", "c9_prologue", 2],
	["c9l2_before_queen", "coral_reef", "c9l2_before", 3],
	["c9_camp1_goldie", "coral_reef", "c9_camp1", 5],
	["c9l4_before_goldie", "sunken_palace", "c9l4_before", 5],
	["c9l4_after_queen", "sunken_palace", "c9l4_after", 7],
	["c9l4_after_goldie", "sunken_palace", "c9l4_after", 10],
	["c10l3_before_armour", "avalon_gate", "c10l3_before", 4],
	["c10l3_after_letter", "avalon_gate", "c10l3_after", 5],
	["c10l4_before_azure", "crystal_cave", "c10l4_before", 4],
	["c10l4_after_azure", "crystal_cave", "c10l4_after", 2],
	["c10l4_after_goldie", "crystal_cave", "c10l4_after", 18],
	["c10_teaser_03", "crystal_cave", "c10_teaser", 3],
	# 2026-12-17 十章故事重編的關鍵句(--only=re)
	["re01_c1_who_threw_the_stick", "sword_stone", "l1_after", 8],
	["re02_c1_second_line_under_moss", "sword_stone", "l1_after", 11],
	["re03_c1_morgana_question", "bridge", "l6_after", 6],
	["re04_c2_lancelot_saw_no_one", "castle_courtyard", "c2l2_after", 4],
	["re05_c3_morgana_crown", "tower_top", "c3l6_before", 3],
	["re06_c4_forgotten_ship", "pirate_ship", "c4l3_after", 4],
	["re07_c4_bowl_stays", "sunken_palace", "c4l6_after", 6],
	["re08_c5_gate_opened_from_inside", "dragon_nest", "c5l6_after", 10],
	["re09_c6_merlin_confesses", "throne_hall", "c6l4_before", 5],
	["re10_c6_second_line", "avalon_hill", "c6l6_after", 4],
	["re11_c7_citizens_lamps", "sword_stone", "c7l4_after", 4],
	["re12_c10_last_line", "sword_stone", "c10_teaser", 5],
]

var out_dir: String = ""
## --only=c9:只拍檔名以這段文字開頭的樣本(不拍結算畫面)。
var only: String = ""


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out_dir = arg.trim_prefix("--out=")
		elif arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
	if out_dir.is_empty() or DisplayServer.get_name() == "headless":
		push_error("需要畫面與 --out=<資料夾>")
		get_tree().quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(1080, 1920)
	get_tree().root.size = Vector2i(1080, 1920)
	TranslationServer.set_locale("zh_TW")
	await _run()
	get_tree().quit(0)


func _run() -> void:
	for shot: Array in SHOTS:
		if not only.is_empty() and not String(shot[0]).begins_with(only):
			continue
		var backdrop := (load("res://assets/backgrounds/%s.tscn" % shot[1]) as PackedScene).instantiate()
		add_child(backdrop)
		var box := (load(DIALOGUE) as PackedScene).instantiate()
		add_child(box)
		await _frames(2)
		box.call(&"play", load("res://data/story/%s.tres" % shot[2]))
		for i in int(shot[3]) - 1:
			await _frames(20)
			box.call(&"advance")
		await _frames(170)          # 等這一句逐字顯示完
		await _save(String(shot[0]))
		box.queue_free()
		backdrop.queue_free()
		await _frames(2)
	if not only.is_empty():
		return
	GameState.chapter = 6
	var results := (load(RESULTS) as PackedScene).instantiate() as Control
	add_child(results)
	results.call(&"setup", {"level_id": &"6-6", "level_name": "LEVEL_6_6", "victory": true, "time_sec": 118.0, "kills": 1,
			"tricks": [], "hero_level": 9, "is_final": true, "chapter": 6, "chapter_name": "CHAPTER_6",
			"chapter_count": GameState.CHAPTER_COUNT, "chapters_cleared": 6, "next_chapter_unlocked": true,
			"game_complete": false, "part_complete": true, "level_index": 5, "level_count": 6,
			"stars": 3, "best_stars": 3, "new_best": true, "star_goals": []})
	await _frames(240)
	await _save("part_one_end_results")


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _save(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out_dir.path_join(file_name + ".png"))
	print("saved ", file_name)
