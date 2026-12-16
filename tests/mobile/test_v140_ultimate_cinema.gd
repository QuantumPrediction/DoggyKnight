extends "res://tests/line_a/combat_test_base.gd"
## v1.4 大招的電影感演出:只改「怎樣畫」。鏡頭推近、能量光效、整個畫面的衝擊波;
## 傷害、出招時間與亂數序列都不變;「減少閃爍」「減少動態」各自關掉對應的部分。


func before_each() -> void:
	UltimateCinema.enabled = true
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(false)
	CombatFx.set_feel(null)


func after_each() -> void:
	UltimateCinema.enabled = true
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(false)
	CombatFx.set_feel(null)
	await super()


func _post(cinema: UltimateCinema, key: StringName) -> float:
	var value: Variant = (cinema._post.material as ShaderMaterial).get_shader_parameter(key)
	assert_eq(typeof(value), TYPE_FLOAT, "整個畫面效果的 %s 有設定" % key)
	return float(value) if typeof(value) == TYPE_FLOAT else -1.0


func _energy(cinema: UltimateCinema, key: StringName) -> Variant:
	return (cinema._energy.material as ShaderMaterial).get_shader_parameter(key)


func _cast() -> UltimateCinema:
	make_arena()
	player.add_loyalty(999.0)
	assert_true(player.use_ultimate())
	return arena.ultimate_cinema


func test_arena_owns_one_idle_cinema_with_data_driven_tuning() -> void:
	make_arena()
	var cinema := arena.ultimate_cinema
	assert_not_null(cinema, "場地有一個大招演出節點")
	assert_false(cinema.is_active(), "平常不動")
	assert_false(cinema._post.visible, "平常不畫整個畫面的效果")
	assert_false(cinema.is_processing(), "平常不佔每幀運算")
	var saved := load(UltimateCinema.TUNING_PATH) as UltimateCinemaTuning
	assert_not_null(saved, "數值在資料檔")
	assert_eq(cinema.tuning, saved)
	assert_true(cinema._post_layer.layer < 10, "整個畫面的效果在 HUD 之下,不會糊掉介面")
	for archetype: StringName in [&"knight", &"mage", &"archer"]:
		assert_true(saved.palettes.has(archetype), "三個職業各有顏色")
		assert_true(UltimateCinema.STYLES.has(archetype))


func test_charge_pushes_the_camera_in_and_strike_releases_it() -> void:
	var cinema := _cast()
	assert_eq(cinema.stage, UltimateCinema.Stage.CHARGE, "按下大招就開始蓄力演出")
	assert_eq(cinema.plays, 1)
	assert_true(cinema._energy.visible and cinema._post.visible)
	assert_eq(float(_energy(cinema, &"burst")), -1.0, "蓄力時還沒有爆發")
	await wait_frames(8)
	assert_true(arena.camera.zoom.x > 1.1, "鏡頭推近")
	assert_true(arena.camera.zoom.x <= cinema.tuning.zoom_in + 0.001)
	assert_true(_post(cinema, &"vignette") > 0.0, "邊緣壓暗")
	assert_eq(_post(cinema, &"flash"), 0.0, "蓄力時不提亮")
	var struck := await wait_until(func() -> bool: return cinema.stage == UltimateCinema.Stage.BURST, 90)
	assert_true(struck, "斬下時進入爆發")
	assert_eq(cinema.strikes, 1)
	assert_true(_post(cinema, &"flash") > 0.0 and _post(cinema, &"wave_power") > 0.0, "提亮與衝擊波")
	assert_eq(cinema._shards.size(), cinema.tuning.shard_count, "飛散的光屑")
	assert_true(float(_energy(cinema, &"burst")) >= 0.0)
	var ended := await wait_until(func() -> bool: return not cinema.is_active(), 120)
	assert_true(ended, "演出會自己結束")
	await wait_frames(2)
	assert_eq(arena.camera.zoom, Vector2.ONE, "鏡頭回到原位")
	assert_eq(arena.camera.position, SafeArea.GAME_CENTER)
	assert_false(cinema._post.visible)
	assert_false(cinema._energy.visible)
	assert_false(cinema.is_processing())


func test_each_class_gets_its_own_style_and_colour() -> void:
	make_arena()
	var cinema := arena.ultimate_cinema
	for archetype: StringName in [&"knight", &"mage", &"archer"]:
		cinema.start(Vector2(90, 160), archetype, 0.3, Vector2.LEFT)
		assert_eq(float(_energy(cinema, &"style")), float(UltimateCinema.STYLES[archetype]), "%s 的光效樣式" % archetype)
		assert_eq(_energy(cinema, &"tint") as Color, cinema.tuning.palettes[archetype][0] as Color)
		assert_eq(_energy(cinema, &"facing") as Vector2, Vector2.LEFT)
		cinema.stop()
	# 尊爵角色用它所屬職業的樣式。
	cinema.start(Vector2(90, 160), &"storm_weaver", 0.3, Vector2.RIGHT)
	assert_eq(float(_energy(cinema, &"style")), float(UltimateCinema.STYLES[UltimateArt.archetype(&"storm_weaver")]))
	cinema.stop()


func test_camera_never_shows_beyond_the_normal_frame() -> void:
	make_arena()
	var cinema := arena.ultimate_cinema
	for at: Vector2 in [Vector2(4, 40), Vector2(176, 300), Vector2(90, 160), Vector2(0, 320)]:
		cinema.start(at, &"knight", 0.01, Vector2.RIGHT)
		cinema._age = 1.0
		cinema._apply(0.0)
		var zoom := cinema.camera_zoom()
		assert_almost_eq(zoom, cinema.tuning.zoom_in, 0.001)
		var half := SafeArea.GAME_CENTER / zoom
		var view := Rect2(cinema.camera_focus() - half, half * 2.0)
		assert_true(Rect2(Vector2.ZERO, SafeArea.GAME_CENTER * 2.0).grow(0.01).encloses(view), "推近後的畫面仍在平常看得到的範圍內:%s" % at)
		cinema.stop()


func test_reduce_motion_keeps_the_camera_still() -> void:
	ControlsConfig.set_reduce_motion(true)
	var cinema := _cast()
	await wait_frames(8)
	assert_eq(arena.camera.zoom, Vector2.ONE, "減少動態:鏡頭不動")
	assert_eq(_post(cinema, &"blur"), 0.0, "減少動態:畫面不模糊")
	var struck := await wait_until(func() -> bool: return cinema.stage == UltimateCinema.Stage.BURST, 90)
	assert_true(struck)
	assert_eq(arena.camera.zoom, Vector2.ONE)
	assert_eq(_post(cinema, &"blur"), 0.0)
	assert_eq(_post(cinema, &"wave_power"), 0.0, "減少動態:畫面不扭曲")
	assert_true(_post(cinema, &"flash") > 0.0, "光效仍在")


func test_reduce_flashes_leaves_only_a_dim_glow() -> void:
	# 專案的約定:「減少閃爍」同時也減少動態。
	ControlsConfig.set_reduce_flashes(true)
	assert_true(ControlsConfig.reduce_motion())
	var cinema := _cast()
	await wait_frames(8)
	assert_false(cinema._post.visible, "減少閃爍:不畫整個畫面的效果(沒有提亮、扭曲、色散、速度線)")
	assert_true(cinema._bolts.is_empty(), "減少閃爍:沒有閃電")
	assert_true(float(_energy(cinema, &"power")) < 0.5, "減少閃爍:光效調暗")
	assert_eq(arena.camera.zoom, Vector2.ONE, "鏡頭不動")
	var struck := await wait_until(func() -> bool: return cinema.stage == UltimateCinema.Stage.BURST, 90)
	assert_true(struck)
	assert_false(cinema._post.visible)
	assert_true(cinema._shards.is_empty(), "減少閃爍:沒有飛散的光屑")
	assert_true(cinema._bolts.is_empty())
	assert_eq(arena.camera.zoom, Vector2.ONE)
	assert_true(cinema._energy.visible, "只剩一圈淡光")


func _ultimate_outcome(with_cinema: bool) -> Array:
	UltimateCinema.enabled = with_cinema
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
	var after := randi()
	var result := [frames, near.hp, far.hp, player.loyalty, after]
	arena.queue_free()
	await wait_frames(2)
	return result


func test_cinema_changes_no_damage_timing_or_random_sequence() -> void:
	var plain := await _ultimate_outcome(false)
	var filmed := await _ultimate_outcome(true)
	assert_eq(filmed, plain, "有沒有演出,出手幀數、傷害、忠誠度與之後的亂數都一樣")
	assert_true(int(plain[0]) > 0 and int(plain[0]) < 200)


func test_disabled_switches_do_nothing() -> void:
	UltimateCinema.enabled = false
	var cinema := _cast()
	assert_false(cinema.is_active(), "總開關關掉:沒有演出")
	assert_eq(cinema.plays, 0)
	await wait_frames(4)
	assert_eq(arena.camera.zoom, Vector2.ONE)
	UltimateCinema.enabled = true
	var off := UltimateCinemaTuning.new()
	off.enabled = false
	cinema.tuning = off
	cinema.start(Vector2(90, 160), &"knight", 0.3, Vector2.RIGHT)
	cinema.release(Vector2(90, 160), 80.0)
	assert_false(cinema.is_active(), "資料檔關掉:沒有演出")


func test_clearing_the_arena_or_a_missed_strike_ends_the_show() -> void:
	var cinema := _cast()
	await wait_frames(4)
	arena.clear()
	assert_false(cinema.is_active(), "清場時演出結束")
	assert_false(cinema._post.visible)
	await wait_frames(2)
	assert_eq(arena.camera.zoom, Vector2.ONE)
	cinema.start(Vector2(90, 160), &"knight", 0.2, Vector2.RIGHT)
	cinema._age = 0.2 + UltimateCinema.CHARGE_TIMEOUT
	cinema._process(0.05)
	assert_false(cinema.is_active(), "一直沒有出手:自己收掉,不會卡住畫面")


func test_strike_without_charge_still_plays_the_burst() -> void:
	make_arena()
	var cinema := arena.ultimate_cinema
	UltimateCinema.strike(player, Vector2(60, 150), 48.0)
	assert_eq(cinema.stage, UltimateCinema.Stage.BURST)
	assert_eq(cinema._energy.size.x, maxf(cinema.tuning.min_reach, 48.0 * cinema.tuning.energy_reach) * 2.0, "光效大小跟著大招範圍")
	assert_almost_eq(cinema._energy.position.x + cinema._energy.size.x * 0.5, 60.0, 0.01, "光效以爆發點為中心")


# --- 大招特寫 -------------------------------------------------------------------

func _band(cinema: UltimateCinema, key: StringName) -> Variant:
	return (cinema._cutin.material as ShaderMaterial).get_shader_parameter(key)


func test_cutin_slides_in_with_the_hd_painting_and_leaves_after_the_strike() -> void:
	var cinema := _cast()
	assert_true(cinema.is_cutin_showing(), "按下大招就滑入角色特寫")
	var art := _band(cinema, &"art") as Texture2D
	assert_not_null(art)
	assert_eq(art.get_size(), Vector2(1440, 480), "騎士用 2 倍高清的圖鑑畫")
	assert_almost_eq(float(_band(cinema, &"art_aspect")), 3.0, 0.001)
	assert_true(cinema._cutin.get_parent() == cinema._post_layer and cinema._cutin.get_index() > cinema._post.get_index(),
			"特寫在整個畫面效果之上、HUD 之下,不會被模糊")
	var top := cinema._cutin.position.y / cinema.get_viewport().get_visible_rect().size.y
	assert_true(top > 0.2, "主角在場地下半部:特寫放在上面(大招名稱牌之下)")
	await wait_frames(10)
	assert_almost_eq(float(_band(cinema, &"open")), 1.0, 0.001, "很快就完全打開")
	assert_true(float(_band(cinema, &"lines")) > 0.0)
	var struck := await wait_until(func() -> bool: return cinema.stage == UltimateCinema.Stage.BURST, 90)
	assert_true(struck)
	assert_true(cinema.is_cutin_showing(), "出手後還停留一下")
	var gone := await wait_until(func() -> bool: return not cinema.is_cutin_showing(), 60)
	assert_true(gone, "之後收起")
	assert_true(cinema.is_active(), "特寫比爆發光效早結束")


func test_cutin_art_for_every_role() -> void:
	for role: StringName in [&"knight", &"mage", &"archer", &"dawn_knight", &"shield_warden", &"storm_weaver"]:
		assert_eq(UltimateArt.cutin_id(role), String(role))
		assert_eq(UltimateArt.cutin(role).get_size(), Vector2(1440, 480), "%s 的高清特寫畫" % role)
	for role: StringName in RoundTableHeroes.HERO_IDS:
		assert_eq(UltimateArt.cutin(role).get_size(), Vector2(1024, 512), "%s 的高清特寫畫" % role)
	assert_eq(UltimateArt.cutin_id(&"golden_knight"), "knight", "沒有自己圖鑑畫的角色用所屬職業的")
	assert_eq(UltimateArt.cutin_id(&"moon_sage"), "mage")
	assert_null(UltimateArt.cutin_clip(&"knight"), "還沒有短片檔:用畫作")


func test_cutin_moves_below_a_hero_near_the_top_and_respects_settings() -> void:
	make_arena()
	var cinema := arena.ultimate_cinema
	var tall := cinema.get_viewport().get_visible_rect().size.y
	cinema.start(Vector2(90, 60), &"mage", 0.3, Vector2.RIGHT)
	assert_true(cinema._cutin.position.y / tall > 0.5, "主角在場地上半部:特寫改放下面,不蓋住主角")
	cinema.stop()
	assert_false(cinema.is_cutin_showing())
	ControlsConfig.set_reduce_motion(true)
	cinema.start(Vector2(90, 200), &"knight", 0.3, Vector2.RIGHT)
	assert_true(cinema.is_cutin_showing(), "減少動態:特寫還在,但不滑動")
	assert_eq(float(_band(cinema, &"open")), 1.0)
	assert_eq(float(_band(cinema, &"lines")), 0.0)
	assert_eq(float(_band(cinema, &"pan")), 0.0)
	assert_eq(float(_band(cinema, &"sweep")), -1.0)
	cinema.stop()
	ControlsConfig.set_reduce_flashes(true)
	cinema.start(Vector2(90, 200), &"knight", 0.3, Vector2.RIGHT)
	assert_false(cinema.is_cutin_showing(), "減少閃爍:沒有特寫")
	cinema.stop()
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(false)
	var plain := cinema.tuning.duplicate() as UltimateCinemaTuning
	plain.cutin_enabled = false
	cinema.tuning = plain
	cinema.start(Vector2(90, 200), &"knight", 0.3, Vector2.RIGHT)
	assert_false(cinema.is_cutin_showing(), "資料檔可以單獨關掉特寫")
	assert_true(cinema.is_active())


# --- 頭目與過關 -----------------------------------------------------------------

func test_boss_phase_change_and_defeat_play_a_pulse() -> void:
	make_arena()
	var cinema := arena.ultimate_cinema
	var boss := spawn(&"black_knight", Vector2(90, 120)) as BossBase
	await wait_physics(2)
	assert_eq(cinema.pulses, 0, "頭目出場(第一階段)沒有脈衝")
	boss.take_damage(int(boss.max_hp * (1.0 - boss.phase2_threshold)) + 1)
	assert_eq(boss.boss_phase, 2)
	assert_eq(cinema.pulses, 1, "進入第二階段:一次脈衝")
	assert_eq(cinema.stage, UltimateCinema.Stage.BURST)
	assert_eq(float(_energy(cinema, &"style")), UltimateCinema.PLAIN_STYLE)
	assert_almost_eq(cinema._energy.position.x + cinema._energy.size.x * 0.5, boss.global_position.x, 0.01, "以頭目為中心")
	assert_false(cinema.is_cutin_showing(), "脈衝沒有特寫")
	assert_eq(cinema._energy.z_index, UltimateCinema.FRONT_Z)
	await wait_frames(6)
	assert_eq(cinema.camera_zoom(), 1.0, "階段轉換的脈衝不另外推鏡頭(場地原本的輕推照舊)")
	assert_true(_post(cinema, &"blur") < cinema.tuning.radial_blur * 0.31, "戰鬥進行中:畫面不能糊到看不清預警")
	boss.hp = 1
	boss.die()
	assert_eq(cinema.pulses, 2, "頭目倒下:再一次脈衝(蓋過上一次)")
	assert_almost_eq(cinema._pulse_zoom, cinema.tuning.boss_defeat_zoom, 0.001)
	await wait_frames(6)
	assert_true(cinema.camera_zoom() > 1.02, "頭目倒下:鏡頭輕推")
	var ended := await wait_until(func() -> bool: return not cinema.is_active(), 240)
	assert_true(ended)
	assert_eq(cinema.camera_zoom(), 1.0, "演出結束:不再推鏡頭")


func test_level_clear_pulses_around_the_hero_with_a_light_push() -> void:
	make_arena()
	var cinema := arena.ultimate_cinema
	player.global_position = Vector2(70, 200)
	EventBus.level_completed.emit(&"1-1")
	assert_eq(cinema.pulses, 1, "過關那一刻:一次脈衝")
	assert_eq(_energy(cinema, &"tint") as Color, cinema.tuning.palettes[&"clear"][0] as Color)
	assert_almost_eq(cinema._energy.position.x + cinema._energy.size.x * 0.5, 70.0, 0.01)
	await wait_frames(8)
	assert_true(arena.camera.zoom.x > 1.02 and arena.camera.zoom.x <= 1.0 + cinema.tuning.clear_zoom + 0.001, "鏡頭輕推一下")
	var ended := await wait_until(func() -> bool: return not cinema.is_active(), 120)
	assert_true(ended)
	ControlsConfig.set_reduce_motion(true)
	EventBus.level_completed.emit(&"1-1")
	await wait_frames(8)
	assert_eq(arena.camera.zoom, Vector2.ONE, "減少動態:鏡頭不動")


func test_pulse_never_interrupts_an_ultimate_and_can_be_switched_off() -> void:
	var cinema := _cast()
	assert_false(cinema.pulse(Vector2(90, 100), 70.0, cinema.tuning.palettes[&"boss"], 1.0, 0.2), "大招進行中不被打斷")
	assert_eq(cinema.stage, UltimateCinema.Stage.CHARGE)
	assert_eq(cinema.pulses, 0)
	cinema.stop()
	assert_false(cinema.pulse(Vector2(90, 100), 70.0, cinema.tuning.palettes[&"boss"], 0.0), "強度設成 0 = 關掉")
	assert_false(cinema.pulse(Vector2(90, 100), 70.0, [], 1.0), "沒有顏色資料就不播")
	UltimateCinema.enabled = false
	assert_false(cinema.pulse(Vector2(90, 100), 70.0, cinema.tuning.palettes[&"boss"], 1.0))


# --- 照在角色身上的光 --------------------------------------------------------------

func test_ultimate_light_reaches_the_actor_shaders_then_goes_out() -> void:
	var cinema := _cast()
	assert_eq(cinema._energy.z_index, UltimateCinema.BEHIND_HERO_Z, "大招的光墊在主角身後")
	assert_true(UltimateCinema.BEHIND_HERO_Z < GoldiePlayer.ULT_Z, "主角的輪廓在光的前面")
	assert_true(cinema._sparks.z_index > GoldiePlayer.ULT_Z, "閃電與光屑在最上面")
	await wait_frames(10)
	assert_true(cinema.light.w > 0.2, "蓄力時光照亮附近的角色")
	assert_almost_eq(cinema.light.x, player.global_position.x, 0.01)
	assert_true(cinema.light.z >= cinema.tuning.min_reach, "照得到的範圍")
	var ended := await wait_until(func() -> bool: return not cinema.is_active(), 240)
	assert_true(ended)
	assert_eq(cinema.light.w, 0.0, "演出結束:光熄掉")


func test_actor_shaders_and_project_share_the_scene_light() -> void:
	for key: String in ["dk_energy_light", "dk_energy_color", "dk_scene_light"]:
		assert_true(ProjectSettings.has_setting("shader_globals/" + key), "全域著色器參數 %s 登記在專案設定" % key)
	for path: String in ["res://game/actors/enemies/hit_flash.gdshader", "res://ui/illustrated/hero_ink.gdshader",
			"res://ui/illustrated/boss_living.gdshader"]:
		var code := (load(path) as Shader).code
		assert_true(code.contains("scene_light.gdshaderinc") and code.contains("energy_lit("), "%s 用場上的光" % path)
	var minion := (load("res://game/actors/enemies/hit_flash.gdshader") as Shader).code
	assert_true(minion.contains("scene_rim") and minion.contains("scene_shade"), "小怪有迎光與背光的邊緣")


func test_companions_get_the_scene_light_material() -> void:
	make_arena()
	var dog := arena.spawn_companion(&"bulldog")
	assert_not_null(dog)
	await wait_frames(3)
	var skin := dog.find_child("IllustratedActor", true, false) as CanvasItem
	assert_not_null(skin, "同伴有繪本外觀")
	assert_false(skin.use_parent_material)
	assert_eq((skin.material as ShaderMaterial).shader, EnemyBase.FLASH_SHADER, "同伴與小怪用同一種受光畫法")
