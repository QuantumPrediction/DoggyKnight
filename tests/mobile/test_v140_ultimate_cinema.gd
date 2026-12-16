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
