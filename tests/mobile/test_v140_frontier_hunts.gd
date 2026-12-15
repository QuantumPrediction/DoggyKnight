extends TestCase
## v1.4.0:「邊境討伐」——四隻新頭目(鴉王、月狼王、水母女皇、蒼焰蜥王)與四個可選關卡。
## 頭目的圖由既有小怪插畫放大、調色而來(不是新畫);這裡檢查的是資料、戰鬥規則、選關與紀錄。

const TMP_TRIALS := "user://test_v140_frontier.cfg"
const ARENA_SCENE: PackedScene = preload("res://game/combat/arena.tscn")
const BOSSES: Array[String] = ["crow_king", "moon_wolf", "jellyfish_queen", "azure_salamander"]
const MOVES: Dictionary = {
	"crow_king": [&"dive", &"fan", &"call"],
	"moon_wolf": [&"pounce", &"howl", &"shards"],
	"jellyfish_queen": [&"cross", &"rain", &"field"],
	"azure_salamander": [&"breath", &"meteor", &"charge"],
}


func _cleanup() -> void:
	if FileAccess.file_exists(TMP_TRIALS):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TMP_TRIALS))


func before_each() -> void:
	_cleanup()
	KingdomTrials.clear_active()
	ControlsConfig.set_reduce_motion(false)
	HdArt.sprites_enabled = true
	BossPaint.enabled = true


func after_each() -> void:
	_cleanup()
	KingdomTrials.clear_active()
	GameState.reset_run()


func _arena() -> CombatArena:
	GameState.reset_run()
	var arena := ARENA_SCENE.instantiate() as CombatArena
	add_child(arena)
	await wait_frames(2)
	(arena.get_player() as GoldiePlayer).invuln_left = 600.0
	return arena


func _spawn(arena: CombatArena, id: String, at: Vector2 = Vector2(90, 110)) -> FrontierBoss:
	return arena.spawn_enemy(StringName(id), at) as FrontierBoss


func _wait_mode(boss: FrontierBoss, mode: FrontierBoss.Mode, frames: int = 900) -> bool:
	for i in frames:
		if not is_instance_valid(boss):
			return false
		if boss.mode == mode:
			return true
		await wait_frames(1)
	return false


func _close(arena: CombatArena) -> void:
	arena.queue_free()
	await wait_frames(2)


# --- 資料與圖 -----------------------------------------------------------------------

func test_data_files_and_difficulty_lists() -> void:
	var difficulty := load("res://game/progression/difficulty.tres") as DifficultyData
	var previous_hp := 0
	for id in BOSSES:
		var data := load("res://data/enemies/%s.tres" % id) as EnemyData
		assert_not_null(data, "%s 有數值資料檔" % id)
		if data == null:
			continue
		assert_eq(String(data.id), id)
		assert_not_null(data.scene, "%s 有場景" % id)
		assert_true(data.max_hp > previous_hp, "四關的頭目一關比一關耐打")
		previous_hp = data.max_hp
		assert_true(data.max_hp >= 600 and data.max_hp <= 1000, "%s 的生命在劇情頭目的範圍內" % id)
		assert_true(data.contact_damage >= 8 and data.contact_damage <= 18)
		assert_true(difficulty.boss_music_enemies.has(StringName(id)), "%s 登場時換頭目音樂" % id)
		assert_true(difficulty.hard_extra_exempt.has(StringName(id)), "%s 不會被困難模式多加一隻" % id)
		for lang in ["zh_TW", "en", "ja"]:
			var translation := TranslationServer.get_translation_object(lang)
			var key := "ENEMY_" + id.to_upper()
			assert_true(translation != null and String(translation.get_message(key)) != "", "%s 有 %s 名字" % [id, lang])


func test_art_is_registered_sharp_and_alive() -> void:
	var bosses: Dictionary = BossPaint.data().get("bosses", {})
	for id in BOSSES:
		assert_true(StoryArt.CAST.has(id), "%s 在畫冊裡" % id)
		var sheet := String(StoryArt.CAST[id][0])
		var plain := StoryArt.texture(sheet)
		var sharp := HdArt.sprite_sheet(sheet)
		assert_not_null(plain, "%s 有 1 倍圖" % id)
		assert_not_null(sharp, "%s 有高清圖" % id)
		if plain == null or sharp == null:
			continue
		assert_eq(sharp.get_size(), plain.get_size() * 2.0, "%s 的高清圖剛好 2 倍" % id)
		assert_eq(plain.get_width(), plain.get_height() * 4, "%s 是一排四格的正方格子(不會被拉扁)" % id)
		var cuts: Array = StoryArt.CAST_CUTS[sheet]
		assert_eq(cuts.size(), 4)
		for pose in 4:
			var cell := StoryArt.actor(id, pose) as AtlasTexture
			assert_not_null(cell, "%s 第 %d 個姿勢取得到" % [id, pose])
			var region := cell.region
			assert_true(Rect2(Vector2.ZERO, plain.get_size()).encloses(region), "%s 的切割框在圖內" % id)
			assert_true(cell.has_meta(&"registration") and cell.has_meta(&"fine_id"))
			# 四個姿勢的腳底(水母是觸手末端)落在同一條地面線附近,換姿勢時不會上下跳。
			var mapping: Rect2 = cell.get_meta(&"registration")
			# (水母游動時觸手往後飄,末端會離地面線高一點。)
			assert_true(mapping.end.y <= 1.0 and mapping.end.y > (0.75 if id == "jellyfish_queen" else 0.9), "%s 第 %d 個姿勢貼近地面線" % [id, pose])
			# 身體大致以格子中線為中心(出招往前伸的姿勢可以偏一點)。
			assert_true(absf(mapping.get_center().x - 0.5) < 0.2, "%s 第 %d 個姿勢左右置中" % [id, pose])
		# 切割框互不重疊:一個姿勢不會畫到隔壁姿勢的邊。
		for a in 4:
			for b in range(a + 1, 4):
				var ra := Rect2(cuts[a][0], cuts[a][1], cuts[a][2], cuts[a][3])
				var rb := Rect2(cuts[b][0], cuts[b][1], cuts[b][2], cuts[b][3])
				assert_false(ra.intersects(rb), "%s 的姿勢 %d 與 %d 不重疊" % [id, a, b])
		assert_true(bosses.has(id) and (bosses[id].poses as Array).size() == 4, "%s 四個姿勢都有活畫資料" % id)


func test_bosses_wear_the_painted_skin_living_paint_and_presence() -> void:
	var arena := await _arena()
	for id in BOSSES:
		var boss := _spawn(arena, id)
		assert_not_null(boss, "%s 能出場" % id)
		if boss == null:
			continue
		await wait_frames(4)
		assert_true(boss is BossBase)
		assert_eq(boss.hp, boss.data.max_hp)
		var skin := boss.sprite.get_node_or_null(^"IllustratedActor") as Node2D
		assert_not_null(skin, "%s 披上插畫" % id)
		if skin != null:
			var material := skin.material as ShaderMaterial
			assert_true(material != null and material.shader == BossPaint.SHADER, "%s 用活畫著色器" % id)
		assert_true(boss.has_meta(&"soft_shadow"), "%s 有柔邊陰影" % id)
		assert_true(boss.get_node_or_null(^"BossPresence") is BossPresence and boss.get_node_or_null(^"BossPresenceFront") is BossPresence,
				"%s 有前後兩層氣場" % id)
		# 腳底在判定圈中心下方不遠(圖沒有掉到圈外)。
		var feet := boss._sprite_base_offset.y + boss._frame_size.y * 0.5
		assert_true(feet > boss.body_radius and feet < boss.body_radius + 22.0, "%s 的腳離判定圈中心 %.1f" % [id, feet])
		boss.queue_free()
		await wait_frames(2)
	await _close(arena)


func test_the_jellyfish_floats_but_her_shadow_stays_on_the_ground() -> void:
	var arena := await _arena()
	var boss := _spawn(arena, "jellyfish_queen")
	await wait_frames(6)
	assert_true(boss.hover_height > 0.0 and boss.has_meta(&"hover_height"))
	var presence := boss.get_node_or_null(^"BossPresence") as BossPresence
	assert_not_null(presence)
	await wait_frames(90)          # 出場動畫結束後才量
	var ground_feet := -boss.art_lift + boss._frame_size.y * 0.5 - 2.0
	assert_almost_eq(presence._feet.y, ground_feet, 0.6, "影子在地面線上")
	assert_true(boss.sprite.position.y < -boss.art_lift - boss.hover_height + 2.0, "身體飄在半空")
	await _close(arena)


# --- 戰鬥規則 -----------------------------------------------------------------------

func test_every_boss_uses_all_its_moves_in_a_fixed_order() -> void:
	for id in BOSSES:
		var arena := await _arena()
		var boss := _spawn(arena, id)
		var order: Array[StringName] = []
		var last := &""
		for i in 60 * 24:
			await wait_frames(1)
			if not is_instance_valid(boss):
				break
			if boss.mode == FrontierBoss.Mode.TELL and boss.move != last:
				order.append(boss.move)
			last = boss.move if boss.mode != FrontierBoss.Mode.ROAM else &""
			if order.size() >= 4:
				break
		assert_true(is_instance_valid(boss), "%s 還在場上" % id)
		for wanted: StringName in MOVES[id]:
			assert_true(order.has(wanted), "%s 用過 %s(實際:%s)" % [id, wanted, order])
		# 招式照表輪流出:頭四招就是第一階段的招式表(鴉王的「呼喚」在小烏鴉太多時才會換招)。
		var cycle := boss._move_cycle()
		assert_eq(order.slice(0, 3), cycle.slice(0, 3), "%s 的出招次序固定" % id)
		await _close(arena)


func test_no_damage_lands_before_the_telegraph_fills() -> void:
	for id in BOSSES:
		var arena := await _arena()
		var player := arena.get_player() as GoldiePlayer
		var boss := _spawn(arena, id)
		assert_true(await _wait_mode(boss, FrontierBoss.Mode.TELL), "%s 進入預警" % id)
		# 預警一出現就站到頭目面前並解除無敵:預警填滿之前不會受傷。
		player.global_position = boss.global_position + boss._aim() * 30.0
		player.invuln_left = 0.0
		var before := GameState.vigor
		var marks := 0
		while is_instance_valid(boss) and boss.mode == FrontierBoss.Mode.TELL:
			marks = maxi(marks, boss._marks.size())
			assert_eq(GameState.vigor, before, "%s 預警期間沒有傷害" % id)
			if boss._mode_left < 0.05:
				break
			await wait_frames(1)
		if boss.move != &"rain":
			assert_true(marks >= 1, "%s 的 %s 有預警圖形" % [id, boss.move])
		player.invuln_left = 600.0
		await _close(arena)


func test_first_moves_hit_a_hero_who_stands_still_and_miss_one_who_steps_out() -> void:
	# 第一招(俯衝/連撲/雷鏈/吐息)都是有方向的:站著不動會中,每次預警都往旁邊走開就不會中。
	for dodge: bool in [false, true]:
		for id in BOSSES:
			var arena := await _arena()
			var player := arena.get_player() as GoldiePlayer
			var boss := _spawn(arena, id, Vector2(90, 110))
			player.global_position = Vector2(90, 170)
			assert_true(await _wait_mode(boss, FrontierBoss.Mode.TELL))
			player.set_physics_process(false)        # 不讓自動攻擊或輸入移動牠
			if id == "jellyfish_queen":
				player.global_position = boss.global_position + Vector2(0, 50)
			player.invuln_left = 0.0
			var before := GameState.vigor
			for i in 260:
				if not is_instance_valid(boss) or boss.mode == FrontierBoss.Mode.REST or boss.mode == FrontierBoss.Mode.ROAM:
					break
				if dodge and boss.mode == FrontierBoss.Mode.TELL:
					player.global_position = _safe_spot(boss, id)
				await wait_frames(1)
			var hurt: bool = GameState.vigor < before
			assert_eq(hurt, not dodge, "%s 的第一招:%s" % [id, "走開就不會中" if dodge else "站著不動會中"])
			await _close(arena)


## 這一下預警的安全位置:雷鏈是十字形,站斜角 45 度;其他招站到招式方向的側面(挑靠場地中間的那一側)。
func _safe_spot(boss: FrontierBoss, id: String) -> Vector2:
	if id == "jellyfish_queen":
		return CombatMath.clamp_to_arena(boss.global_position + Vector2.DOWN.rotated(PI * 0.25) * 50.0, 8.0)
	var dir: Vector2 = boss.get(&"_aim_dir")
	var centre := Layout.ARENA_RECT.get_center()
	var best := boss.global_position
	var best_distance := INF
	for side: float in [-1.0, 1.0]:
		var spot := boss.global_position + dir * 40.0 + dir.orthogonal() * side * 46.0
		if spot.distance_to(centre) < best_distance and Layout.ARENA_RECT.grow(-8.0).has_point(spot):
			best = spot
			best_distance = spot.distance_to(centre)
	if best_distance == INF:
		best = boss.global_position - dir * 40.0          # 兩側都出界:站到背後
	return best


func test_half_health_roar_is_invulnerable_and_switches_the_move_list() -> void:
	for id in BOSSES:
		var arena := await _arena()
		var boss := _spawn(arena, id)
		assert_true(await _wait_mode(boss, FrontierBoss.Mode.ROAM))
		var first := boss._move_cycle()
		boss.take_damage(boss.hp - int(boss.data.max_hp * boss.phase2_threshold) + 1)
		await wait_frames(2)
		assert_eq(boss.boss_phase, 2, "%s 半血進入第二階段" % id)
		assert_eq(boss.mode, FrontierBoss.Mode.ROAR)
		assert_true(boss.is_invulnerable() and not boss.is_targetable(), "%s 怒吼時無敵" % id)
		var hp := boss.hp
		boss.take_damage(50)
		assert_eq(boss.hp, hp)
		assert_eq(boss._marks.size(), 0, "怒吼時場上沒有殘留的預警")
		assert_ne(boss._move_cycle(), first, "%s 第二階段換招式表" % id)
		assert_true(await _wait_mode(boss, FrontierBoss.Mode.ROAM, 240), "%s 吼完繼續打" % id)
		assert_false(boss.is_invulnerable())
		assert_true(boss._tell_time(1.0) < 1.0, "第二階段預警變短")
		await _close(arena)


func test_defeat_is_gentle_clears_hazards_and_sends_the_little_crows_home() -> void:
	var arena := await _arena()
	var boss := _spawn(arena, "crow_king") as CrowKingBoss
	assert_true(await _wait_mode(boss, FrontierBoss.Mode.ROAM))
	# 直接出「呼喚」,等小烏鴉出現。
	boss._begin_move(&"call")
	assert_true(await _wait_mode(boss, FrontierBoss.Mode.REST, 300))
	await wait_frames(4)
	assert_eq(boss.alive_summons(), boss.summon_count, "叫出兩隻小烏鴉")
	boss._begin_move(&"dive")
	await wait_frames(3)
	assert_true(boss._marks.size() > 0)
	var died: Array[StringName] = []
	var on_died := func(enemy_id: StringName, _at: Vector2, _exp: int) -> void: died.append(enemy_id)
	EventBus.enemy_died.connect(on_died)
	boss.take_damage(boss.hp)
	await wait_frames(2)
	assert_true(boss.defeated, "倒下演出開始")
	assert_eq(boss._marks.size(), 0, "倒下時預警立刻消失")
	for i in 240:
		if not is_instance_valid(boss):
			break
		await wait_frames(1)
	EventBus.enemy_died.disconnect(on_died)
	assert_false(is_instance_valid(boss), "頭目離場")
	assert_true(died.has(&"crow_king"), "發出 enemy_died")
	await wait_frames(30)
	var crows := 0
	for enemy in get_tree().get_nodes_in_group(&"enemy"):
		if arena.is_ancestor_of(enemy) and enemy is EnemyBase and (enemy as EnemyBase).state != EnemyBase.State.DYING:
			crows += 1
	assert_eq(crows, 0, "小烏鴉跟著散掉")
	await _close(arena)


func test_dropped_hazards_fizzle_when_the_boss_falls() -> void:
	for id in ["jellyfish_queen", "azure_salamander", "moon_wolf"]:
		var arena := await _arena()
		var boss := _spawn(arena, id)
		assert_true(await _wait_mode(boss, FrontierBoss.Mode.ROAM))
		if id == "moon_wolf":
			boss.take_damage(boss.hp - int(boss.data.max_hp * 0.4))      # 第二階段的嚎叫才有月光
			assert_true(await _wait_mode(boss, FrontierBoss.Mode.ROAM, 240))
		boss._begin_move({"jellyfish_queen": &"rain", "azure_salamander": &"meteor", "moon_wolf": &"howl"}[id])
		for i in 200:
			await wait_frames(1)
			if boss._hazards.size() > 0:
				break
		assert_true(boss._hazards.size() > 0, "%s 丟出了東西" % id)
		var hazards := boss._hazards.duplicate()
		var player := arena.get_player() as GoldiePlayer
		boss.take_damage(boss.hp)
		await wait_frames(2)
		player.invuln_left = 0.0
		var before := GameState.vigor
		for i in 150:
			await wait_frames(1)
		assert_eq(GameState.vigor, before, "%s 倒下後,還在半空的東西不會再傷人" % id)
		for hazard: Variant in hazards:
			assert_false(is_instance_valid(hazard) and (hazard as Node).is_inside_tree() and (hazard as Node).is_physics_processing(), "%s 的東西已經消失" % id)
		await _close(arena)


# --- 選關、解鎖與紀錄 ----------------------------------------------------------------

func test_stage_requests_round_trip_and_reject_nonsense() -> void:
	for stage in range(1, 5):
		assert_eq(KingdomTrials.frontier_stage_of(KingdomTrials.frontier_request(stage)), stage)
	for bad: StringName in [&"frontier_hunt", &"frontier_hunt:0", &"frontier_hunt:5", &"frontier_hunt:x", &"boss_rush", &"daily_trial:1", &""]:
		assert_eq(KingdomTrials.frontier_stage_of(bad), 0, "%s 不是有效的關卡" % bad)


func test_each_stage_is_an_escort_wave_then_its_boss() -> void:
	assert_eq(KingdomTrials.FRONTIER_STAGES.size(), 4)
	for index in 4:
		var def: Dictionary = KingdomTrials.FRONTIER_STAGES[index]
		assert_eq(int(def.stage), index + 1)
		assert_eq(String(def.boss), BOSSES[index])
		assert_true(ResourceLoader.exists(String(def.bg)), "第 %d 關的背景存在" % (index + 1))
		var level := KingdomTrials.build_frontier_level(index + 1)
		assert_true(level.is_boss)
		assert_not_null(level.background)
		assert_eq(level.waves.size(), 2, "先一波小怪,再一波頭目")
		for entry in level.waves[0].spawns:
			assert_true(ResourceLoader.exists("res://data/enemies/%s.tres" % entry.enemy_id), "%s 存在" % entry.enemy_id)
			assert_false(BOSSES.has(String(entry.enemy_id)))
		assert_eq(level.waves[1].spawns.size(), 1)
		assert_eq(String(level.waves[1].spawns[0].enemy_id), BOSSES[index])
		assert_eq(level.waves[1].spawns[0].count, 1)
		for lang in ["zh_TW", "en", "ja"]:
			assert_true(String(TranslationServer.get_translation_object(lang).get_message(String(def.title_key))) != "")


func test_stages_unlock_in_order_and_records_persist() -> void:
	assert_true(KingdomTrials.frontier_unlocked(1, TMP_TRIALS))
	for stage in [0, 2, 3, 4, 5]:
		assert_false(KingdomTrials.frontier_unlocked(stage, TMP_TRIALS), "第 %d 關一開始是鎖著的" % stage)
	# 打輸不算。
	var lost := KingdomTrials.record_frontier_result(1, false, 80.0, TMP_TRIALS)
	assert_false(lost.cleared or lost.first_clear or lost.new_pb)
	assert_false(KingdomTrials.frontier_unlocked(2, TMP_TRIALS))
	var won := KingdomTrials.record_frontier_result(1, true, 95.5, TMP_TRIALS)
	assert_true(won.first_clear and won.new_pb and won.unlocked_next)
	assert_almost_eq(float(won.best_time_sec), 95.5, 0.001)
	assert_true(KingdomTrials.frontier_unlocked(2, TMP_TRIALS))
	assert_false(KingdomTrials.frontier_unlocked(3, TMP_TRIALS))
	# 再打一次比較慢:不是新紀錄,也不是第一次通關。
	var slower := KingdomTrials.record_frontier_result(1, true, 120.0, TMP_TRIALS)
	assert_false(slower.first_clear or slower.new_pb)
	assert_almost_eq(float(slower.best_time_sec), 95.5, 0.001)
	var faster := KingdomTrials.record_frontier_result(1, true, 70.25, TMP_TRIALS)
	assert_true(faster.new_pb and not faster.first_clear)
	for stage in [2, 3, 4]:
		KingdomTrials.record_frontier_result(stage, true, 100.0 + stage, TMP_TRIALS)
	var last := KingdomTrials.record_frontier_result(4, true, 90.0, TMP_TRIALS)
	assert_false(last.unlocked_next, "最後一關之後沒有下一關")
	var sum := KingdomTrials.summary("2026-12-15", TMP_TRIALS)
	assert_eq(sum.frontier_cleared, [1, 2, 3, 4] as Array[int])
	assert_almost_eq(float(sum.frontier_best_times[1]), 70.25, 0.001)
	assert_almost_eq(float(sum.frontier_best_times[4]), 90.0, 0.001)
	assert_eq(int(sum.frontier_clears), 7)
	# 不影響其他模式的紀錄。
	assert_eq(int(sum.rush_clears), 0)
	assert_eq(int(sum.daily_clears), 0)


func test_begin_and_clear_keep_the_run_context_tidy() -> void:
	var def := KingdomTrials.begin_frontier(3)
	assert_eq(String(def.boss), "jellyfish_queen")
	assert_true(KingdomTrials.is_trial_active())
	assert_eq(KingdomTrials.active_mode, KingdomTrials.MODE_FRONTIER)
	assert_eq(KingdomTrials.active_frontier_stage, 3)
	assert_true(KingdomTrials.active_relics.is_empty() and KingdomTrials.active_mutators.is_empty())
	assert_eq(float(KingdomTrials.active_modifiers().get("damage_taken_mult", 0.0)), 0.0)
	KingdomTrials.clear_active()
	assert_false(KingdomTrials.is_trial_active())
	assert_eq(KingdomTrials.active_frontier_stage, 0)


func test_journey_panel_offers_the_four_hunts_and_locks_the_later_ones() -> void:
	KingdomTrials.record_frontier_result(1, true, 83.0, TMP_TRIALS)
	var panel := JourneyPanel.new()
	panel.trials_state_path = TMP_TRIALS
	panel.day_override = "2026-12-15"
	var requested: Array[StringName] = []
	panel.trial_requested.connect(func(mode: StringName) -> void: requested.append(mode))
	add_child(panel)
	panel.select_tab("trials")
	assert_not_null(panel.find_child("FrontierHuntCard", true, false))
	assert_not_null(panel.find_child("BossRushCard", true, false), "原有的卡片還在")
	var buttons: Array[Button] = []
	for stage in range(1, 5):
		var button := panel.find_child("FrontierStage%dButton" % stage, true, false) as Button
		assert_not_null(button, "第 %d 關有按鈕" % stage)
		buttons.append(button)
		assert_true(button.custom_minimum_size.y >= 24.0, "按鈕夠高,手指按得到")
		assert_true(button.text.contains(tr("ENEMY_" + BOSSES[stage - 1].to_upper())))
	assert_false(buttons[0].disabled or buttons[1].disabled, "第 1 關打贏後,第 2 關開放")
	assert_true(buttons[2].disabled and buttons[3].disabled, "第 3、4 關還鎖著")
	assert_true(buttons[0].text.contains(UiKit.format_time(83.0)), "打贏過的關卡顯示最佳時間")
	assert_true(buttons[2].text.contains(tr("UI_FRONTIER_LOCKED")))
	assert_true(panel._cards.has(buttons[1]) and not panel._cards.has(buttons[2]), "鎖著的關卡不在手把的焦點順序裡")
	buttons[1].pressed.emit()
	assert_eq(requested, [KingdomTrials.frontier_request(2)])
	panel.queue_free()
	await wait_frames(2)
