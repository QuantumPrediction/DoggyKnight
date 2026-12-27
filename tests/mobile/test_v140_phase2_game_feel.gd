extends "res://tests/framework/test_case.gd"
## v1.4.0 Phase 2 手感打磨:地面光暈、六章天氣層、頭目階段轉場、分地形腳步聲、節奏震動、配樂推升。

const ARENA_SCENE: PackedScene = preload("res://game/combat/arena.tscn")
const TMP_CONTROLS := "user://test_v140_controls.cfg"

var _saved_haptics: bool
var _saved_sound: bool
var _saved_music: bool


func before_each() -> void:
	_saved_haptics = GameState.haptics_on
	_saved_sound = GameState.sound_on
	_saved_music = GameState.music_on
	GameState.haptics_on = true
	GameState.sound_on = true
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(false)
	Haptics.reset_for_tests()
	Footsteps.reset_for_tests()


func after_each() -> void:
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(false)
	GameState.haptics_on = _saved_haptics
	GameState.sound_on = _saved_sound
	GameState.music_on = _saved_music
	Haptics.reset_for_tests()
	Footsteps.reset_for_tests()


func _arena() -> CombatArena:
	var arena := ARENA_SCENE.instantiate() as CombatArena
	add_child(arena)
	return arena


# --- 地面光暈 ---------------------------------------------------------------------

func test_light_pools_are_pooled_additive_and_live_under_the_actors() -> void:
	var arena := _arena()
	await wait_frames(1)
	var pools := arena.light_pools
	assert_not_null(pools, "場地要有地面光暈")
	assert_eq(pools.get_parent(), arena.get_ground_layer(), "光暈在地面層(預警與角色之下)")
	var mat := pools.material as CanvasItemMaterial
	assert_not_null(mat)
	assert_eq(mat.blend_mode, CanvasItemMaterial.BLEND_MODE_ADD, "加色混合")
	var children_before := arena.get_ground_layer().get_child_count()
	for i in LightPools.MAX_POOLS + 5:
		assert_true(arena.cast_light(Vector2(90, 180), 30.0, Color("ffe38a"), 0.4, 1.0))
	assert_eq(pools.active_count(), LightPools.MAX_POOLS, "超過上限時汰換最舊的")
	assert_eq(arena.get_ground_layer().get_child_count(), children_before, "施放光暈不建立任何節點")
	assert_true(pools.alpha_of(0) <= LightPools.MAX_ALPHA + 0.0001, "不透明度有上限")
	arena.clear()
	assert_eq(pools.active_count(), 0, "清場時光暈一起清掉")
	arena.queue_free()
	await wait_frames(1)


func test_light_pools_fade_out_and_respect_reduce_flashes() -> void:
	var arena := _arena()
	await wait_frames(1)
	assert_true(CombatFx.light(arena.get_player(), Vector2(90, 200), 24.0, Color.WHITE, 0.05))
	assert_eq(arena.light_pools.active_count(), 1)
	var gone := false
	for i in 30:
		await wait_frames(1)
		if arena.light_pools.active_count() == 0:
			gone = true
			break
	assert_true(gone, "光暈過了壽命就消失")
	ControlsConfig.set_reduce_flashes(true)
	assert_false(arena.cast_light(Vector2(90, 200), 24.0, Color.WHITE, 0.4), "減少閃光時不亮")
	assert_eq(arena.light_pools.active_count(), 0)
	assert_almost_eq(LightPools.envelope(0.0), 0.0, 0.0001)
	assert_almost_eq(LightPools.envelope(LightPools.ATTACK_SHARE), 1.0, 0.0001)
	assert_almost_eq(LightPools.envelope(1.0), 0.0, 0.0001)
	arena.queue_free()
	await wait_frames(1)


func test_knight_swing_casts_a_ground_light() -> void:
	var arena := _arena()
	await wait_frames(1)
	var player := arena.get_player() as GoldiePlayer
	assert_not_null(player)
	player.call(&"_spawn_trail", 30.0, true)
	assert_eq(arena.light_pools.active_count(), 1, "揮劍在地面留下光暈")
	arena.queue_free()
	await wait_frames(1)


# --- 天氣層 -----------------------------------------------------------------------

func test_every_stage_has_weather_and_a_footstep_surface() -> void:
	var kinds := {}
	for chapter in StoryArt.WORLDS.size():
		for stage: String in StoryArt.WORLDS[chapter]:
			var kind := BiomeWeather.kind_for(chapter + 1, stage)
			kinds[kind] = true
			assert_true(BiomeWeather.COUNTS.has(kind), "%s 的天氣要有數量設定" % stage)
			assert_true(int(BiomeWeather.COUNTS[kind]) <= BiomeWeather.MAX_PARTICLES)
			assert_true(Footsteps.SURFACES.has(Footsteps.surface_for(stage)), "%s 的地面要是已知地形" % stage)
	for stage: String in BiomeWeather.STAGE_KIND:
		assert_ne(StoryArt.world_id(stage), Vector2i.ZERO, "天氣表的 %s 要是真的關卡" % stage)
	for stage: String in Footsteps.STAGE_SURFACE:
		assert_ne(StoryArt.world_id(stage), Vector2i.ZERO, "腳步表的 %s 要是真的關卡" % stage)
	assert_true(kinds.size() >= 8, "六章至少有八種不同的天氣")
	assert_eq(BiomeWeather.kind_for(1, "meadow"), BiomeWeather.Kind.PETALS)
	assert_eq(BiomeWeather.kind_for(2, "royal_library"), BiomeWeather.Kind.DUST)
	assert_eq(BiomeWeather.kind_for(3, "misty_lake"), BiomeWeather.Kind.MIST)
	assert_eq(BiomeWeather.kind_for(4, "sunken_palace"), BiomeWeather.Kind.BUBBLES)
	assert_eq(BiomeWeather.kind_for(5, "snowfield"), BiomeWeather.Kind.SNOW)
	assert_eq(BiomeWeather.kind_for(6, "camlann_field"), BiomeWeather.Kind.EMBERS)


func test_weather_is_deterministic_calm_in_the_middle_and_still_when_motion_is_reduced() -> void:
	var field := BiomeWeather.field_rect()
	assert_true(field.encloses(Rect2(Vector2.ZERO, SafeArea.GAME_SIZE)), "天氣鋪滿整個遊戲區")
	for i in 24:
		var a := BiomeWeather.drift(i, 3.7, field, Vector2(9, 13), 5.0)
		assert_eq(a, BiomeWeather.drift(i, 3.7, field, Vector2(9, 13), 5.0), "同一粒同一時間位置固定")
		assert_true(field.grow(0.01).has_point(a), "粒子留在範圍內")
	assert_almost_eq(BiomeWeather.calm(Layout.ARENA_RECT.get_center(), field), BiomeWeather.CENTER_ALPHA, 0.0001,
			"戰鬥區中央調到最淡")
	assert_almost_eq(BiomeWeather.calm(field.position, field), 1.0, 0.0001, "畫面角落不調淡")

	var weather := BiomeWeather.new()
	weather.chapter = 5
	weather.stage = "snowfield"
	add_child(weather)
	await wait_frames(2)
	assert_eq(weather.kind, BiomeWeather.Kind.SNOW)
	var full := weather.particle_count()
	assert_true(float(weather.get("_time")) > 0.0, "平常會動")
	ControlsConfig.set_reduce_motion(true)
	await wait_frames(2)
	var frozen := float(weather.get("_time"))
	await wait_frames(3)
	assert_eq(float(weather.get("_time")), frozen, "減少動態時完全靜止")
	assert_eq(weather.particle_count(), ceili(full * 0.5), "減少動態時數量減半")
	weather.queue_free()
	await wait_frames(1)


func test_world_skin_owns_the_weather_layer_and_sets_the_footstep_surface() -> void:
	var world := Node2D.new()
	world.set_script(load("res://ui/illustrated/world_skin.gd"))
	world.set("chapter", 1)
	world.set("level", 5)
	add_child(world)
	await wait_frames(1)
	var weather := world.get_node_or_null(^"BiomeWeather") as BiomeWeather
	assert_not_null(weather, "場景背景帶著天氣層")
	assert_eq(weather.stage, "bridge")
	assert_eq(Footsteps.surface, &"wood", "橋上是木板的腳步聲")
	world.queue_free()
	await wait_frames(1)


# --- 腳步聲 -----------------------------------------------------------------------

func test_footsteps_have_six_surfaces_throttle_and_obey_the_sound_switch() -> void:
	for kind in Footsteps.SURFACES:
		assert_not_null(Footsteps.stream_for(kind), "%s 的腳步聲音檔" % kind)
	assert_null(Footsteps.stream_for(&"lava"))
	Footsteps.set_stage("snowfield")
	assert_true(Footsteps.step(), "踏一步")
	assert_eq(Footsteps.last_surface, &"snow")
	assert_false(Footsteps.step(), "太密的腳步會合併")
	assert_eq(Footsteps.step_count, 1)
	Footsteps.reset_for_tests()
	GameState.sound_on = false
	assert_false(Footsteps.step(), "關掉音效就沒有腳步聲")
	assert_eq(Footsteps.step_count, 0)


func test_arena_paw_stamp_plays_the_stage_footstep() -> void:
	var arena := _arena()
	await wait_frames(1)
	Footsteps.set_stage("pirate_ship")
	arena.stamp_paw(Vector2(90, 200), Vector2.RIGHT)
	assert_eq(Footsteps.last_surface, &"wood")
	assert_eq(Footsteps.step_count, 1)
	arena.queue_free()
	await wait_frames(1)


# --- 頭目階段轉場 -----------------------------------------------------------------

func test_boss_phase_two_plays_a_presentation_only_beat() -> void:
	var arena := _arena()
	await wait_frames(1)
	EventBus.boss_phase_changed.emit(1)
	assert_false(arena.is_phase_beat_active(), "第一階段(出場)沒有轉場")
	EventBus.boss_phase_changed.emit(2)
	assert_true(arena.is_phase_beat_active(), "第二階段有轉場")
	assert_almost_eq(CombatFx.time_scale, 1.0, 0.0001, "轉場不改戰鬥時間(不影響數值與節奏)")
	var vignettes := 0
	for child in arena.get_children():
		if child is PhaseVignette:
			vignettes += 1
	assert_eq(vignettes, 1, "畫面四邊亮起一圈")
	assert_true(arena.light_pools.active_count() >= 1, "地面亮起一圈光")
	await wait_frames(3)
	assert_true(arena.camera.zoom.x > 1.0, "鏡頭輕輕推近")
	var settled := false
	for i in 90:
		await wait_frames(1)
		if not arena.is_phase_beat_active():
			settled = true
			break
	assert_true(settled, "轉場會結束")
	await wait_frames(1)
	assert_eq(arena.camera.zoom, Vector2.ONE, "鏡頭回到原位")
	arena.queue_free()
	await wait_frames(1)


func test_phase_beat_respects_comfort_settings() -> void:
	var arena := _arena()
	await wait_frames(1)
	ControlsConfig.set_reduce_flashes(true)
	ControlsConfig.set_reduce_motion(true)
	EventBus.boss_phase_changed.emit(2)
	await wait_frames(2)
	assert_eq(arena.camera.zoom, Vector2.ONE, "減少動態時鏡頭不動")
	for child in arena.get_children():
		assert_false(child is PhaseVignette, "減少閃光時畫面邊緣不亮")
	assert_eq(arena.light_pools.active_count(), 0)
	arena.queue_free()
	await wait_frames(1)


# --- 節奏震動 ---------------------------------------------------------------------

func test_haptic_patterns_fire_their_beats_in_order() -> void:
	assert_true(Haptics.PATTERNS.has(&"perfect_dodge"))
	assert_true(Haptics.PATTERNS.has(&"guard_counter"))
	assert_true(Haptics.PATTERNS.has(&"ultimate_charge"))
	for kind: StringName in Haptics.PATTERNS:
		var beats: Array = Haptics.PATTERNS[kind]
		assert_true(beats.size() >= 2, "%s 至少兩拍" % kind)
		var previous := -1
		for beat: Array in beats:
			assert_true(int(beat[0]) > previous, "拍子依時間排列")
			assert_true(float(beat[2]) > 0.0 and float(beat[2]) <= 1.0)
			previous = int(beat[0])
	Haptics.play_pattern(&"perfect_dodge")
	assert_eq(Haptics.last_pattern, &"perfect_dodge")
	assert_eq(Haptics.pattern_beats, 1, "第一拍立刻震")
	var total: int = (Haptics.PATTERNS[&"perfect_dodge"] as Array).size()
	var done := false
	for i in 40:
		await wait_frames(1)
		if Haptics.pattern_beats == total:
			done = true
			break
	assert_true(done, "之後的拍子依序震完")


func test_haptic_patterns_obey_the_switch_and_a_new_pattern_replaces_the_old() -> void:
	GameState.haptics_on = false
	Haptics.play_pattern(&"guard_counter")
	assert_eq(Haptics.pattern_beats, 0, "關掉震動就不震")
	GameState.haptics_on = true
	Haptics.play_pattern(&"ultimate_charge")
	Haptics.play_pattern(&"perfect_dodge")
	assert_eq(Haptics.last_pattern, &"perfect_dodge")
	var expected: int = 2 + (Haptics.PATTERNS[&"perfect_dodge"] as Array).size() - 1
	for i in 40:
		await wait_frames(1)
	assert_eq(Haptics.pattern_beats, expected, "舊節奏剩下的拍子取消,只震完新的")


# --- 配樂推升 ---------------------------------------------------------------------

func test_music_swells_when_a_boss_enters_a_later_phase() -> void:
	GameState.music_on = false       # 只驗狀態,不真的播放
	var saved_track := Music.current
	Music.current = &"camp"
	EventBus.boss_phase_changed.emit(1)
	EventBus.boss_phase_changed.emit(2)
	assert_almost_eq(Music.swell_level(), 0.0, 0.0001, "不是戰鬥曲時不推升")
	Music.current = &"boss"
	EventBus.boss_phase_changed.emit(1)
	assert_almost_eq(Music.swell_level(), 0.0, 0.0001, "第一階段(出場)不推升")
	EventBus.boss_phase_changed.emit(2)
	assert_almost_eq(Music.swell_level(), 1.0, 0.0001, "進入第二階段立刻推升")
	assert_almost_eq(Music.pressure_level(), 1.0, 0.0001, "壓力伴奏推到最滿")
	assert_true(Music.swell_db() > 0.0)
	EventBus.boss_phase_changed.emit(2)
	await wait_frames(3)
	assert_true(Music.swell_level() < 1.0, "同一階段不會重新推升,並隨時間回落")
	Music.play(&"")                  # 換曲(這裡是停止)時推升歸零
	assert_almost_eq(Music.swell_level(), 0.0, 0.0001)
	Music.current = saved_track


# --- 戰敗畫面的戰力評估與對策建議 ---------------------------------------------------

func test_defeat_advisor_needs_no_scrolling_and_the_title_is_never_cut() -> void:
	var saved_locale := TranslationServer.get_locale()
	for lang: String in ["zh_TW", "en", "ja"]:
		TranslationServer.set_locale(lang)
		GameState.reset_run()
		GameState.chapter = 2
		var failure := (load("res://ui/screens/failure.tscn") as PackedScene).instantiate() as Control
		add_child(failure)
		failure.call(&"setup", {
			"mode": &"story", "level_id": &"2-4", "level_name": "LEVEL_2_4", "chapter": 2, "level_index": 3,
			"difficulty": &"normal", "time_sec": 54.0, "kills": 14, "waves_cleared": 2, "waves_total": 3,
			"can_revive": true, "revive_cost": 35,
		})
		await wait_frames(8)
		var view := (failure.get(&"_scroll") as Control).get_global_rect().grow(0.6)
		var power := failure.get(&"_power_box") as Control
		var coach := failure.get(&"_coach_card") as Control
		assert_true(power.is_visible_in_tree(), "%s: 顯示戰力評估" % lang)
		assert_true(coach.is_visible_in_tree(), "%s: 顯示對策建議" % lang)
		assert_true(view.encloses(power.get_global_rect()), "%s: 戰力評估不必捲動就看得到" % lang)
		assert_true(view.encloses(coach.get_global_rect()), "%s: 對策建議與按鈕不必捲動就看得到" % lang)
		var title := failure.get(&"title_label") as Label
		var face := failure.get(&"_cover_face") as Control
		assert_true(face.get_global_rect().grow(0.6).encloses(title.get_global_rect()), "%s: 標題沒有被裁掉" % lang)
		var reason := failure.get(&"_coach_reason") as Label
		var expected_wrap := TextServer.AUTOWRAP_WORD_SMART if lang == "en" else TextServer.AUTOWRAP_ARBITRARY
		assert_eq(reason.autowrap_mode, expected_wrap, "%s: 英文在單字之間換行" % lang)
		failure.queue_free()
		await wait_frames(1)
	TranslationServer.set_locale(saved_locale)


# --- 手把走得到每一顆按鈕 -----------------------------------------------------------

func test_controller_can_reach_and_press_the_defeat_advisor_button() -> void:
	GameState.reset_run()
	GameState.chapter = 2
	var failure := (load("res://ui/screens/failure.tscn") as PackedScene).instantiate() as Control
	add_child(failure)
	failure.call(&"setup", {
		"mode": &"story", "level_id": &"2-6", "level_name": "LEVEL_2_6", "chapter": 2, "level_index": 5,
		"time_sec": 45.0, "kills": 18, "snacks": 0, "can_revive": false,
	})
	await wait_frames(4)
	var cta := failure.find_child("AdvisorActionButton", true, false) as Button
	var retry := failure.get(&"retry_button") as Button
	assert_true(cta.is_visible_in_tree(), "對策按鈕有顯示")
	assert_eq(cta.focus_mode, Control.FOCUS_ALL, "手把可以把焦點放到對策按鈕")
	assert_eq(get_viewport().gui_get_focus_owner(), retry, "一打開仍然停在「再試一次」")
	var pressed: Array = []
	failure.connect(&"advisor_action_pressed", func(kind: StringName, target: StringName) -> void: pressed.append([kind, target]))
	var up := InputEventJoypadButton.new()
	up.button_index = JOY_BUTTON_DPAD_UP
	up.pressed = true
	failure.call(&"_input", up)
	assert_eq(get_viewport().gui_get_focus_owner(), cta, "十字鍵往上走到對策按鈕")
	var accept := InputEventJoypadButton.new()
	accept.button_index = JOY_BUTTON_A
	accept.pressed = true
	failure.call(&"_input", accept)
	var release := InputEventJoypadButton.new()
	release.button_index = JOY_BUTTON_A
	release.pressed = false
	failure.call(&"_input", release)
	assert_eq(pressed.size(), 1, "手把 A 鍵按得到對策按鈕")
	var down := InputEventJoypadButton.new()
	down.button_index = JOY_BUTTON_DPAD_DOWN
	down.pressed = true
	failure.call(&"_input", down)
	assert_eq(get_viewport().gui_get_focus_owner(), retry, "往下回到「再試一次」")
	failure.queue_free()
	await wait_frames(1)


func test_controller_focus_chain_includes_the_round_table_heroes() -> void:
	var saved_cleared := GameState.chapters_cleared
	GameState.chapters_cleared = 2
	var picker := HeroClassSelect.new()
	picker.mock_allowed = true
	picker.rt_state_path = "user://test_v140_round_table.cfg"
	add_child(picker)
	await wait_frames(3)
	var chips: Array[Node] = picker.find_children("RtPick_*", "Button", true, false)
	assert_true(chips.size() >= 1, "有圓桌英雄按鈕")
	for node in chips:
		var chip := node as Button
		assert_false(chip.focus_next.is_empty(), "%s 在手把的焦點順序裡" % chip.name)
		assert_true(chip.get_node_or_null(chip.focus_neighbor_bottom) is Button, "%s 往下有按鈕" % chip.name)
		assert_true(chip.get_node_or_null(chip.focus_neighbor_top) is Button, "%s 往上有按鈕" % chip.name)
	# Follow the visible order through both new style buttons. The original
	# round-table hero must remain reachable, including reverse navigation.
	assert_eq(picker.route_buttons.size(), 2)
	for i in range(3, 6):
		var tab := picker.choices[i]
		assert_eq(tab.get_node_or_null(tab.focus_neighbor_bottom), picker.route_buttons[0])
	var previous: Button = picker.choices[5]
	for next in [picker.route_buttons[0], picker.route_buttons[1], chips[0]]:
		var button := next as Button
		assert_true(button.is_visible_in_tree() and not button.disabled)
		assert_eq(previous.get_node_or_null(previous.focus_neighbor_bottom), button)
		assert_eq(previous.get_node_or_null(previous.focus_next), button)
		assert_eq(button.get_node_or_null(button.focus_neighbor_top), previous)
		assert_eq(button.get_node_or_null(button.focus_previous), previous)
		previous = button
	picker.queue_free()
	await wait_frames(1)
	if FileAccess.file_exists("user://test_v140_round_table.cfg"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_v140_round_table.cfg"))
	GameState.chapters_cleared = saved_cleared
