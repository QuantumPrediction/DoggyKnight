extends Node
## v1.4 Phase 2 手感打磨的實機 OpenGL 截圖(六章天氣、地面光暈、必殺技、頭目階段轉場)。
## 用法:PHASE2_CAPTURE_DIR=/tmp/out xvfb-run -a godot --rendering-driver opengl3 --windowed \
##       --resolution 540x960 --path . res://tools/capture_phase2_feel.tscn

const WEATHER_STAGES: Array = [
	[1, "meadow"], [2, "royal_library"], [3, "misty_lake"], [3, "fairy_forest"],
	[4, "sunken_palace"], [5, "snowfield"], [5, "hot_springs"], [6, "camlann_field"],
]

var out := OS.get_environment("PHASE2_CAPTURE_DIR")
## 只拍部分內容(除錯用):PHASE2_CAPTURE_ONLY=weather 或 light 或 boss 或 calm。
var only := OS.get_environment("PHASE2_CAPTURE_ONLY")


func _ready() -> void:
	if out.is_empty():
		out = ProjectSettings.globalize_path("res://export/build/phase2-capture")
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(out.path_join(label + ".png"))
	print("PHASE2_CAPTURE ", label, " ", img.get_size())


func _arena(chapter: int, stage: String) -> CombatArena:
	GameState.reset_run()
	GameState.chapter = chapter
	GameState.level_index = (StoryArt.WORLDS[chapter - 1] as Array).find(stage)
	var arena := (load("res://game/combat/arena.tscn") as PackedScene).instantiate() as CombatArena
	add_child(arena)
	arena.set_background(load("res://assets/backgrounds/%s.tscn" % stage))
	(arena.get_player() as GoldiePlayer).invuln_left = 60.0
	return arena


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	TranslationServer.set_locale("zh_TW")
	get_window().size = Vector2i(540, 960)
	get_tree().root.size = Vector2i(540, 960)
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(false)
	await _frames(6)

	if _wants("weather"):
		# 1. 六章天氣層(每一關各等 2 秒,讓粒子散開)。
		for entry: Array in WEATHER_STAGES:
			var arena := _arena(int(entry[0]), String(entry[1]))
			await _frames(120)
			await _shot("weather_%d_%s" % [int(entry[0]), String(entry[1])])
			arena.queue_free()
			await _frames(3)

	if _wants("light"):
		# 2. 揮劍的地面光暈(強力一擊)。
		var swing := _arena(1, "meadow")
		swing.spawn_enemy(&"scarecrow", Vector2(110, 214))
		await _frames(70)
		var knight := swing.get_player() as GoldiePlayer
		knight.call(&"_spawn_trail", 30.0, true)
		await _frames(2)
		await _shot("light_swing")
		await _frames(40)

		# 3. 必殺技:蓄力時腳下聚光,斬下時整片地面亮起。
		knight.loyalty = knight.tuning.loyalty_max
		knight.use_ultimate()
		await _frames(6)
		await _shot("light_ultimate_charge")
		# 軟體算繪的幀率不固定:等到真的斬下(必殺技計時結束)再拍。
		var guard := 0
		while float(knight.get(&"_ult_left")) >= 0.0 and guard < 240:
			await _frames(1)
			guard += 1
		await _frames(2)
		await _shot("light_ultimate_strike")
		swing.queue_free()
		await _frames(3)

		# 3b. 法師的法術命中:濺射範圍的地面亮起。
		var cast := _arena(3, "fairy_forest")
		await _frames(30)
		cast.cast_light(Vector2(96, 170), 34.0, Color("9fd8ff"), 0.3, 0.9)
		cast.cast_light(Vector2(60, 226), 30.0, Color("99f3ff"), 0.4, 0.8)
		await _frames(3)
		await _shot("light_spell_and_dodge")
		cast.queue_free()
		await _frames(3)

	if _wants("boss"):
		# 4. 頭目進入第二階段的轉場(第一章黑騎士、第六章莫德雷德)。
		for entry: Array in [[1, "bridge", &"black_knight"], [6, "throne_hall", &"mordred"]]:
			var boss_arena := _arena(int(entry[0]), String(entry[1]))
			boss_arena.spawn_enemy(entry[2] as StringName, Vector2(90, 150))
			await _frames(150)
			EventBus.boss_phase_changed.emit(2)
			await _frames(4)
			await _shot("boss_phase_beat_%d" % int(entry[0]))
			boss_arena.queue_free()
			await _frames(3)

	if _wants("calm"):
		# 5. 減少動態:天氣靜止、數量減半。
		ControlsConfig.set_reduce_motion(true)
		var calm := _arena(5, "snowfield")
		await _frames(60)
		await _shot("weather_5_snowfield_reduce_motion")
		calm.queue_free()
		ControlsConfig.set_reduce_motion(false)
		await _frames(3)
	get_tree().quit()


func _wants(section: String) -> bool:
	return only.is_empty() or only.split(",").has(section)
