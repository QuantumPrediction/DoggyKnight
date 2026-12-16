extends TestCase
## v1.4.0:戰鬥角色的 2 倍高清圖與動作補間(ActorMotion、跑步姿勢交融)。

const ARENA_SCENE: PackedScene = preload("res://game/combat/arena.tscn")
const HD_SHEETS: Array[String] = [
	"knight", "mage", "archer", "stride_knight", "stride_mage", "stride_archer",
	"vertical_knight", "vertical_mage", "vertical_archer", "settle_knight", "settle_mage", "settle_archer",
	"reactions", "scarecrow_swing", "archer_draw", "bridge_knight", "round_table_strikes",
	"diagonal_bulldog", "diagonal_scarecrow", "diagonal_scarecrow_archer",
]
const CHARACTER_SHEETS: Array[String] = ["diagonal_", "revive_", "wake_"]

var _saved_class: StringName


func before_each() -> void:
	_saved_class = GameState.hero_class
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(false)
	HdArt.sprites_enabled = true


func after_each() -> void:
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(false)
	GameState.hero_class = _saved_class
	GameState.reset_run()
	HdArt.sprites_enabled = true


func _settle(motion: ActorMotion, seconds: float) -> void:
	for i in int(seconds * 120.0):
		motion.step(1.0 / 120.0)


func _hero(role: StringName) -> GoldiePlayer:
	GameState.hero_class = role
	GameState.reset_run()
	var arena := ARENA_SCENE.instantiate() as CombatArena
	add_child(arena)
	await wait_frames(2)
	return arena.get_player() as GoldiePlayer


# --- 高清角色圖 ---------------------------------------------------------------------

func test_every_combat_sheet_has_an_exact_double_size_version() -> void:
	var names: Array[String] = HD_SHEETS.duplicate()
	for prefix in CHARACTER_SHEETS:
		for id: StringName in Characters.IDS:
			names.append(prefix + String(id))
	assert_eq(names.size(), 38, "20 張共用圖,加上 6 位角色各 3 張")
	for sheet_name in names:
		var id := "motion/" + sheet_name
		var legacy := StoryArt.texture(id)
		var sharp := HdArt.sprite_sheet(id)
		assert_not_null(legacy, "%s 原圖還在" % id)
		assert_not_null(sharp, "%s 有高清版" % id)
		if legacy != null and sharp != null:
			assert_eq(sharp.get_size(), legacy.get_size() * 2.0, "%s 高清版剛好是 2 倍" % id)
			assert_true(sharp.resource_path.begins_with("res://assets/illustrated/hd/sprites/motion/"), "高清版放在 hd 資料夾,不覆蓋原圖")


func test_cells_keep_the_legacy_contract_and_carry_a_sharp_twin() -> void:
	for role: StringName in HeroClasses.IDS:
		for phase in 8:
			var cell := StoryArt.hero_stride(role, phase) as AtlasTexture
			assert_eq(cell.get_size(), StoryArt.HERO_TILE, "格子大小不變(掛點與腳底基準線沿用)")
			assert_true(cell.atlas.resource_path.ends_with("motion/stride_%s.png" % role), "格子仍指向原圖")
			var sharp := StoryArt.fine(cell) as AtlasTexture
			assert_true(sharp != cell, "繪製時改用高清格")
			assert_eq(sharp.region, Rect2(cell.region.position * 2.0, cell.region.size * 2.0), "高清格對準同一個姿勢")
			assert_false(WornGear.SOCKETS.locate(String(role), cell).is_empty(), "裝備掛點照舊找得到")
	# 沒有高清版的圖(例如特效)原樣傳回。
	var spark := StoryArt.action_effect(0, 0)
	assert_eq(StoryArt.fine(spark), spark)
	assert_null(StoryArt.fine(null))


func test_bosses_draw_from_their_sharp_sheets_only_when_painted() -> void:
	for code: String in ["black_knight", "green_knight", "morgana", "kraken", "red_dragon", "white_dragon", "mordred"]:
		var cell := StoryArt.actor(code, 0) as AtlasTexture
		assert_not_null(cell, "%s 有圖" % code)
		assert_true(cell.atlas.resource_path.ends_with(".png"), "%s 的格子仍指向原圖(畫冊縮圖等照舊)" % code)
		# 別的測試可能已經畫過這一格;清掉之後重新取格子,確認「取格子」本身不會載入高清圖。
		if cell.has_meta(&"fine"):
			cell.remove_meta(&"fine")
		assert_false((StoryArt.actor(code, 0) as AtlasTexture).has_meta(&"fine"), "還沒畫之前不載入高清圖")
		var sharp := StoryArt.fine(cell) as AtlasTexture
		assert_true(sharp != cell and sharp.atlas.resource_path.begins_with("res://assets/illustrated/hd/sprites/bosses_"), "%s 繪製時用高清圖" % code)
		assert_eq(sharp.region, Rect2(cell.region.position * 2.0, cell.region.size * 2.0), "%s 高清格對準同一個姿勢" % code)
		assert_eq(StoryArt.fine(cell), sharp, "同一格只建立一次")
	HdArt.sprites_enabled = false
	assert_eq(StoryArt.fine(StoryArt.actor("mordred", 0)), StoryArt.actor("mordred", 0), "關掉高清圖時原樣傳回")
	HdArt.sprites_enabled = true


func test_hd_sheets_are_listed_in_the_manifest() -> void:
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://docs/HD_ART_MANIFEST.json"))
	var listed: Dictionary = {}
	for asset: Dictionary in manifest.assets:
		listed[String(asset.file)] = asset
	var files: Array[String] = ["bosses_royal", "bosses_avalon"]
	for sheet_name in HD_SHEETS:
		files.append("motion/" + sheet_name)
	for file_name in files:
		var path := "assets/illustrated/hd/sprites/%s.webp" % file_name
		assert_true(listed.has(path), "%s 記在 HD_ART_MANIFEST.json" % path)
		if listed.has(path):
			assert_eq(float(listed[path].pixel_multiplier), 4.0, "像素數是原圖的 4 倍")


# --- 動作補間 -----------------------------------------------------------------------

func test_motion_is_identity_at_rest_and_keeps_the_feet_planted() -> void:
	var motion := ActorMotion.new()
	var anchor := Vector2(3.0, 14.0)
	assert_true(motion.is_still())
	assert_eq(motion.matrix(anchor), Transform2D.IDENTITY, "靜止時完全不變形")
	motion.aim(ActorMotion.FULL_SPEED, 0.25)
	_settle(motion, 0.15)
	assert_false(motion.is_still())
	var rig := motion.matrix(anchor)
	assert_true((rig * anchor).is_equal_approx(anchor + Vector2(0.0, motion.lift)), "腳底不會左右滑,只隨踏步起伏")
	assert_true(motion.lift < 0.0, "踏步時身體往上")
	# 頭頂往行進方向傾。
	var head := anchor + Vector2(0.0, -40.0)
	assert_true((rig * head).x > head.x, "往右跑時上半身往右傾")
	assert_true((motion.matrix(anchor, -1.0) * head).x < head.x, "節點被鏡像時,局部的傾斜方向相反(畫面上仍朝行進方向)")


func test_motion_leans_into_a_run_and_settles_after_stopping() -> void:
	var motion := ActorMotion.new()
	motion.aim(ActorMotion.FULL_SPEED, -1.0)
	_settle(motion, 1.0)
	assert_almost_eq(motion.lean, ActorMotion.LEAN_RUN, 0.004, "全速時穩定在設定的前傾角度")
	motion.aim(-ActorMotion.FULL_SPEED, -1.0)
	_settle(motion, 1.0)
	assert_almost_eq(motion.lean, -ActorMotion.LEAN_RUN, 0.004, "往左跑就往左傾")
	# 急停:會晃過頭一點(跟隨動作),最後完全回正。
	motion.aim(0.0, -1.0)
	var overshoot := 0.0
	for i in 240:
		motion.step(1.0 / 120.0)
		overshoot = maxf(overshoot, motion.lean)
	assert_true(overshoot > 0.002, "停下時身體往反方向晃一下")
	assert_true(motion.is_still(), "兩秒內完全靜止(不再重畫)")
	motion.aim(ActorMotion.FULL_SPEED * 3.0, -1.0, true)
	_settle(motion, 1.0)
	assert_almost_eq(motion.lean, ActorMotion.LEAN_DASH, 0.006, "衝刺時傾得更多,但速度再快也不超過設定值")


func test_wind_up_squashes_release_stretches_and_limits_hold() -> void:
	var motion := ActorMotion.new()
	motion.wind_up(1.0)
	_settle(motion, 0.5)
	assert_almost_eq(motion.stretch, -ActorMotion.WINDUP_SQUASH, 0.004, "蓄力時身體下壓")
	assert_true(motion.lean < 0.0, "蓄力時往後收")
	motion.aim(0.0, -1.0)
	motion.release(1.0)
	var tallest := -1.0
	var furthest := -1.0
	for i in 240:
		motion.step(1.0 / 120.0)
		tallest = maxf(tallest, motion.stretch)
		furthest = maxf(furthest, motion.lean)
	assert_true(tallest > 0.02, "放出去的那一下往上伸展")
	assert_true(furthest > 0.01, "並且往前衝")
	assert_true(motion.is_still(), "之後回到原狀")
	for i in 30:
		motion.kick(50.0, 50.0)
		motion.step(1.0 / 60.0)
		assert_true(absf(motion.stretch) <= ActorMotion.MAX_STRETCH + 0.0001)
		assert_true(absf(motion.lean) <= ActorMotion.MAX_LEAN + 0.0001)
	# 很長的一幀(卡頓)也不會爆掉。
	motion.reset()
	motion.aim(ActorMotion.FULL_SPEED, 0.3)
	motion.step(5.0)
	assert_true(absf(motion.lean) <= ActorMotion.MAX_LEAN and is_finite(motion.stretch))


func test_running_hero_leans_without_touching_the_contract() -> void:
	var player := await _hero(&"knight")
	var skin := player.sprite.get_node("IllustratedActor") as Node2D
	player.set(&"_override_active", true)
	player.set(&"_override_vector", Vector2.RIGHT)
	var leaned := false
	for i in 40:
		await wait_frames(1)
		# 姿勢之間現在是真正的中間畫格(test_v140_motion_flow.gd),不再把兩張疊在一起。
		assert_eq(float(skin.get(&"_mix")), 0.0, "有順暢動作圖的角色不做交融")
		if skin.call(&"motion_matrix") != Transform2D.IDENTITY:
			leaned = true
		assert_eq(skin.scale.x, 1.0, "節點的鏡像值仍然剛好是 1(既有合約)")
		assert_eq(skin.skew, 0.0)
	assert_true(player.velocity.x > 10.0, "角色真的在跑")
	assert_true(leaned, "跑步時有前傾與起伏")
	assert_eq(CombatFx.time_scale, 1.0, "不改戰鬥時間")
	# 停下來之後回到原本的畫法。
	player.set(&"_override_vector", Vector2.ZERO)
	await wait_frames(150)
	assert_eq(skin.call(&"motion_matrix"), Transform2D.IDENTITY, "停下後不再變形")
	assert_eq(float(skin.get(&"_mix")), 0.0)
	player.get_parent().queue_free()
	await wait_frames(1)


func test_stride_mix_still_rounds_off_poses_for_sheets_without_in_betweens() -> void:
	# 沒有順暢動作圖時的後備:姿勢的前段不動,最後一小段才換成下一個。
	var skin_script := load("res://ui/illustrated/actor_skin.gd") as GDScript
	assert_eq(float(skin_script.call(&"_stride_mix", 3.2, 0.7)), 0.0)
	assert_true(float(skin_script.call(&"_stride_mix", 3.9, 0.7)) > 0.5)
	assert_almost_eq(float(skin_script.call(&"_stride_mix", 3.999, 0.7)), 1.0, 0.01)


func test_reduce_motion_keeps_the_original_drawing() -> void:
	ControlsConfig.set_reduce_motion(true)
	var player := await _hero(&"mage")
	var skin := player.sprite.get_node("IllustratedActor") as Node2D
	player.set(&"_override_active", true)
	player.set(&"_override_vector", Vector2(1, 1).normalized())
	for i in 30:
		await wait_frames(1)
		assert_eq(skin.call(&"motion_matrix"), Transform2D.IDENTITY, "減少動態:沒有前傾與起伏")
		assert_eq(float(skin.get(&"_mix")), 0.0, "減少動態:姿勢直接切換")
	player.get_parent().queue_free()
	await wait_frames(1)


func test_enemies_squash_before_they_act_and_recover() -> void:
	var player := await _hero(&"knight")
	player.invuln_left = 60.0
	var arena := player.get_parent() as CombatArena
	if arena == null:
		arena = CombatFx.find_arena(player) as CombatArena
	var foe := arena.spawn_enemy(&"scarecrow", Vector2(150, 120)) as EnemyBase
	await wait_frames(3)
	var skin := foe.sprite.get_node("IllustratedActor") as Node2D
	assert_not_null(skin.get(&"_motion"), "敵人也有動作補間")
	var motion := skin.get(&"_motion") as ActorMotion
	motion.reset()
	skin.set(&"_motion_anim", &"idle")
	foe.sprite.play(&"attack")
	var lowest := 0.0
	for i in 20:
		await wait_frames(1)
		lowest = minf(lowest, motion.stretch)
	assert_true(lowest < -0.01, "敵人出招前先縮一下(更容易看出牠要出手)")
	arena.queue_free()
	await wait_frames(1)
