extends TestCase
## Comprehensive verification suite for v1.2 "Soul & Depth Leap":
## - 13 Live Combat Synergies, 4 Elemental Resonance Procs, 4-Slot Grand Seal & 18 Royal Codex Relics
## - Daily Seeded Run (determinism, mutators, medals, streaks) & 6-Boss Rush Gauntlet (6 bosses, PB)
## - 8-Breed CanineVoice engine, Boss Entrance 1.2s Cinematic Zoom, Pooled PawTrail, 2.5D Ken Burns
## - Camp Living Trophy Hall, JourneyPanel Trials & Codex tab, iPad Panoramic Framing & Cloud Sidecar Merge

const TMP_TRIALS := "user://test_v12_trials.cfg"
const TMP_GC := "user://test_v12_gc.cfg"
const TMP_CTRL := "user://test_v12_controls.cfg"
const ARENA_SCENE: PackedScene = preload("res://game/combat/arena.tscn")
const CAMP_SCENE: PackedScene = preload("res://game/camp/camp.tscn")
const DIALOGUE_SCENE: PackedScene = preload("res://ui/dialogue/dialogue_box.tscn")


func _cleanup_files() -> void:
	for p: String in [TMP_TRIALS, TMP_GC, TMP_CTRL]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func before_each() -> void:
	_cleanup_files()
	KingdomTrials.clear_active()
	GameState.equipment = EquipmentInventory.defaults()
	GameState.select_character(&"golden_knight")
	GameState.reset_run()
	GameState.sound_on = true


func after_each() -> void:
	KingdomTrials.clear_active()
	ControlsConfig.set_reduce_motion(false)
	GameState.sound_on = true
	GameState.equipment = EquipmentInventory.defaults()
	GameState.select_character(&"golden_knight")
	GameState.reset_run()
	_cleanup_files()


func test_royal_synergies_all_ten_cross_trick_and_triforce_rules() -> void:
	assert_eq(RoyalSynergies.CROSS_SYNERGIES.size(), 10)
	assert_eq(RoyalSynergies.total_synergy_count(), 13)
	assert_eq(RoyalSynergies.RELICS.size(), 18)

	# Standard pairs + evolved trick fallbacks
	assert_true(RoyalSynergies.has_synergy([&"arc_rune", &"pounce"], &"thunder_pounce"))
	assert_true(RoyalSynergies.has_synergy([&"arc_rune", &"meteor_pounce"], &"thunder_pounce"))
	assert_true(RoyalSynergies.has_synergy([&"starfall", &"lion_roar"], &"solar_howl"))
	assert_true(RoyalSynergies.has_synergy([&"gale_disc", &"roll"], &"cyclone_counter"))
	assert_true(RoyalSynergies.has_synergy([&"arc_rune", &"tornado_tail"], &"storm_orbit"))
	assert_true(RoyalSynergies.has_synergy([&"starfall", &"high_five"], &"comet_quake"))
	assert_true(RoyalSynergies.has_synergy([&"gale_disc", &"zoomies"], &"tempest_trail"))
	assert_true(RoyalSynergies.has_synergy([&"arc_rune", &"fetch"], &"volt_magnet"))
	assert_true(RoyalSynergies.has_synergy([&"starfall", &"sit"], &"sanctuary_star"))
	assert_true(RoyalSynergies.has_synergy([&"gale_disc", &"wag"], &"tailwind_blessing"))
	assert_true(RoyalSynergies.has_synergy([&"arc_rune", &"starfall", &"gale_disc"], &"avalon_overdrive"))
	assert_false(RoyalSynergies.has_synergy([&"arc_rune", &"starfall"], &"avalon_overdrive"))

	var agg := RoyalSynergies.aggregate_relic_bonuses([&"excalibur_shard", &"crown_of_camelot", &"lady_lake_mirror"])
	assert_almost_eq(float(agg.damage_mult), 0.24, 0.0001)
	assert_almost_eq(float(agg.ult_damage_mult), 0.18, 0.0001)
	assert_almost_eq(float(agg.dodge_cd_mult), 0.80, 0.0001)


func test_elemental_resonance_combat_procs_and_full_kit_seal_preserve_base_inventory() -> void:
	var p := EquipmentInventory.defaults()
	p.owned = {"training_sword": 1, "quilted_vest": 1, "pack_bell": 1, "hearth_heart": 1}
	p.loadouts = {"knight": {"weapon": "training_sword", "armor": "quilted_vest", "treasure_a": "pack_bell", "treasure_b": "hearth_heart"}}
	assert_true(RoyalSynergies.has_full_kit_seal(p, "knight"))

	for elem: String in ["earth", "water", "fire", "wind"]:
		p.elements = {"training_sword": elem, "quilted_vest": elem}
		var proc := RoyalSynergies.active_element_proc(p, "knight")
		assert_eq(str(proc.get("element", "")), elem)
		assert_true(not str(proc.get("title_key", "")).is_empty())

	# Base EquipmentInventory.bonuses() remains strictly locked for fire/fire
	p.elements = {"training_sword": "fire", "quilted_vest": "fire"}
	var b := EquipmentInventory.bonuses(p, "knight")
	assert_almost_eq(float(b.mods.attack_damage), 0.24, 0.0001)

	p.loadouts.knight.erase("treasure_b")
	assert_false(RoyalSynergies.has_full_kit_seal(p, "knight"))


func test_live_player_cross_synergy_and_elemental_procs_in_arena() -> void:
	var arena := ARENA_SCENE.instantiate() as CombatArena
	add_child(arena)
	var player := arena.get_player() as GoldiePlayer
	assert_not_null(player)

	# Equip water resonance + full kit
	var p := EquipmentInventory.defaults()
	p.owned = {"training_sword": 1, "quilted_vest": 1, "pack_bell": 1, "hearth_heart": 1}
	p.loadouts = {"knight": {"weapon": "training_sword", "armor": "quilted_vest", "treasure_a": "pack_bell", "treasure_b": "hearth_heart"}}
	p.elements = {"training_sword": "water", "quilted_vest": "water"}
	GameState.run_equipment = EquipmentInventory.loadout(p, "knight")

	# Activate cross-trick synergies
	GameState.active_tricks = [&"arc_rune", &"starfall", &"gale_disc", &"pounce", &"bark", &"roll", &"spin", &"fetch", &"sit", &"wag"] as Array[StringName]
	var foe := arena.spawn_enemy(&"scarecrow", player.global_position + Vector2(20, 0))
	assert_not_null(foe)
	# Force enemy out of spawning state so it is targetable
	foe.set(&"state", 1)

	# Trigger Sanctuary Star (3 starfall hits -> heal 2) & Tailwind Blessing (+3 loyalty)
	GameState.vigor = maxi(1, GameState.player_stats.max_vigor - 10)
	var v_before := GameState.vigor
	player.trigger_sanctuary_star()
	player.trigger_sanctuary_star()
	player.trigger_sanctuary_star()
	assert_eq(GameState.vigor, v_before + 2)
	assert_true(int(player.synergy_triggers.get(&"sanctuary_star", 0)) >= 1)

	var l_before := player.loyalty
	player.trigger_tailwind_blessing()
	assert_true(player.loyalty > l_before)
	assert_true(int(player.synergy_triggers.get(&"tailwind_blessing", 0)) >= 1)

	# Trigger Water Tidal Renewal on perfect dodge
	var v_dodge := GameState.vigor
	player._perfect_dodge_triggered = false
	player._trigger_perfect_dodge()
	assert_true(GameState.vigor > v_dodge)
	assert_true(int(player.synergy_triggers.get(&"tidal_renewal", 0)) >= 1)

	# Trigger Storm Orbit & Solar Howl via ability_visual
	player.ability_visual(&"spin", 32.0)
	player.ability_visual(&"bark", 38.0)
	assert_true(int(player.synergy_triggers.get(&"storm_orbit", 0)) >= 1)
	assert_true(int(player.synergy_triggers.get(&"solar_howl", 0)) >= 1)

	# Trigger Wind Tempest Step on perfect dodge
	p.elements = {"training_sword": "wind", "quilted_vest": "wind"}
	GameState.run_equipment = EquipmentInventory.loadout(p, "knight")
	player._dash_cooldown = 2.0
	player._perfect_dodge_triggered = false
	player._trigger_perfect_dodge()
	assert_true(player._dash_cooldown < 1.5)
	assert_true(int(player.synergy_triggers.get(&"tempest_step", 0)) >= 1)

	arena.queue_free()
	await wait_frames(2)


func test_daily_seeded_trial_determinism_medals_and_streak() -> void:
	var s1 := KingdomTrials.daily_spec("2026-12-14")
	var s2 := KingdomTrials.daily_spec("2026-12-14")
	var s3 := KingdomTrials.daily_spec("2026-12-15")
	assert_eq(int(s1.seed), int(s2.seed))
	assert_eq(str(s1.code), str(s2.code))
	assert_eq(s1.mutators.size(), 2)
	assert_ne(str(s1.mutators[0].id), str(s1.mutators[1].id))
	assert_ne(int(s1.seed), int(s3.seed))

	var level := KingdomTrials.build_daily_level("2026-12-14")
	assert_eq(level.waves.size(), 6)
	assert_eq(level.id, &"daily_trial")

	assert_eq(KingdomTrials.daily_medal_for(true, 110.0, 10), "crown")
	assert_eq(KingdomTrials.daily_medal_for(true, 150.0, 40), "gold")
	assert_eq(KingdomTrials.daily_medal_for(true, 200.0, 80), "silver")
	assert_eq(KingdomTrials.daily_medal_for(true, 250.0, 90), "bronze")
	assert_eq(KingdomTrials.daily_medal_for(false, 80.0, 5), "none")

	var r1 := KingdomTrials.record_daily_result("2026-12-14", true, 150.0, 30, TMP_TRIALS)
	assert_eq(str(r1.medal), "gold")
	assert_eq(int(r1.streak), 1)
	var r2 := KingdomTrials.record_daily_result("2026-12-15", true, 112.0, 12, TMP_TRIALS)
	assert_eq(str(r2.medal), "crown")
	assert_eq(int(r2.streak), 2)
	assert_eq(int(r2.best_streak), 2)
	# Skipped day resets streak to 1 while preserving best_streak = 2
	var r3 := KingdomTrials.record_daily_result("2026-12-18", true, 180.0, 20, TMP_TRIALS)
	assert_eq(int(r3.streak), 1)
	assert_eq(int(r3.best_streak), 2)


func test_six_boss_rush_gauntlet_stages_and_pb_persistence() -> void:
	var level := KingdomTrials.build_boss_rush_level()
	assert_eq(level.waves.size(), 6)
	assert_eq(level.waves[0].spawns[0].enemy_id, &"black_knight")
	assert_eq(level.waves[1].spawns[0].enemy_id, &"green_knight")
	assert_eq(level.waves[2].spawns[0].enemy_id, &"morgana")
	assert_eq(level.waves[3].spawns[0].enemy_id, &"kraken")
	assert_eq(level.waves[4].spawns.size(), 2) # Red Dragon + White Dragon
	assert_eq(level.waves[5].spawns[0].enemy_id, &"mordred")

	KingdomTrials.begin_boss_rush()
	var initial_count := KingdomTrials.active_relics.size()
	var granted := KingdomTrials.grant_next_relic(17)
	assert_false(granted.is_empty())
	assert_eq(KingdomTrials.active_relics.size(), initial_count + 1)

	var p1 := KingdomTrials.record_boss_rush_result(6, 185.5, TMP_TRIALS)
	assert_true(bool(p1.new_pb))
	assert_almost_eq(float(p1.best_time_sec), 185.5, 0.01)
	var p2 := KingdomTrials.record_boss_rush_result(6, 142.2, TMP_TRIALS)
	assert_true(bool(p2.new_pb))
	assert_almost_eq(float(p2.best_time_sec), 142.2, 0.01)
	var p3 := KingdomTrials.record_boss_rush_result(6, 199.0, TMP_TRIALS)
	assert_false(bool(p3.new_pb))
	assert_almost_eq(float(p3.best_time_sec), 142.2, 0.01)


func test_canine_voice_eight_breed_pitches_wav_assets_and_mute_guard() -> void:
	CanineVoice.clear_cache()
	for cue: StringName in [&"attack", &"cheer", &"pet", &"alert", &"sleepy"]:
		var stream := CanineVoice.stream_for(cue)
		assert_not_null(stream, "WAV cue must load: %s" % String(cue))

	# Distinct breed pitches across Golden, Shiba, Corgi, Bulldog, and Shield Warden
	assert_true(CanineVoice.pitch_for_breed(&"tristan_corgi") > CanineVoice.pitch_for_breed(&"lancelot_shiba"))
	assert_true(CanineVoice.pitch_for_breed(&"lancelot_shiba") > CanineVoice.pitch_for_breed(&"golden_knight"))
	assert_true(CanineVoice.pitch_for_breed(&"golden_knight") > CanineVoice.pitch_for_breed(&"bulldog"))

	GameState.sound_on = false
	assert_false(CanineVoice.play(&"cheer", &"golden_knight"))
	GameState.sound_on = true
	assert_true(CanineVoice.play(&"cheer", &"tristan_corgi"))


func test_boss_entrance_cinema_zoom_and_reduce_motion_bypass() -> void:
	var arena := ARENA_SCENE.instantiate() as CombatArena
	add_child(arena)
	ControlsConfig.set_reduce_motion(false)
	assert_true(arena.play_boss_entrance_cinema(Vector2(90, 60), 1.2))
	assert_true(arena.is_boss_cinema_active())
	arena._update_camera(0.6)
	assert_true(arena.camera.zoom.x > 1.10, "Camera should zoom smoothly mid boss entrance")
	arena._update_camera(0.7)
	assert_false(arena.is_boss_cinema_active())
	arena._update_camera(0.05)
	assert_almost_eq(arena.camera.zoom.x, 1.0, 0.001)

	ControlsConfig.set_reduce_motion(true)
	assert_false(arena.play_boss_entrance_cinema(Vector2(90, 60), 1.2))
	arena.queue_free()
	await wait_frames(2)


func test_paw_trail_pooled_stamps_and_biome_tints() -> void:
	var trail := PawTrail.new()
	add_child(trail)
	ControlsConfig.set_reduce_motion(false)
	for i in 30:
		trail.stamp(Vector2(20 + i * 3, 120), Vector2.RIGHT, 5)
	assert_eq(trail.active_count(), PawTrail.MAX_PRINTS)
	assert_ne(PawTrail.biome_tint(1), PawTrail.biome_tint(5))
	trail._process(PawTrail.PRINT_LIFE + 0.1)
	assert_eq(trail.active_count(), 0)
	trail.queue_free()
	await wait_frames(1)


func test_dialogue_box_ken_burns_motion_and_reduce_motion_bypass() -> void:
	var dlg := DIALOGUE_SCENE.instantiate()
	add_child(dlg)
	var script := DialogueScript.new()
	script.id = &"v12_kb_test"
	var line := DialogueLine.new()
	line.speaker = &"narrator"
	line.text_key = "GAME_TITLE"
	line.illustration = StoryArt.story("prologue_1")
	script.lines = [line] as Array[DialogueLine]

	ControlsConfig.set_reduce_motion(false)
	dlg.play(script)
	dlg._process(3.0)
	assert_true(dlg.ken_burns_scale() > 1.01, "2.5D Ken Burns zoom should advance smoothly")

	ControlsConfig.set_reduce_motion(true)
	dlg._process(0.1)
	assert_almost_eq(dlg.ken_burns_scale(), 1.0, 0.001)
	dlg.skip()
	dlg.queue_free()
	await wait_frames(2)


func test_camp_living_trophy_hall_and_journey_trials_tab() -> void:
	GameCenterService.unlock("campfire_pats", TMP_GC)
	GameCenterService.unlock("ch1_clear", TMP_GC)
	var camp := CAMP_SCENE.instantiate() as Camp
	add_child(camp)
	var cats := camp.living_trophy_categories(TMP_GC)
	assert_true(cats.has("camp"))
	assert_true(cats.has("story"))
	camp.refresh_trophy_hall(TMP_GC)
	camp.queue_free()

	var jp := JourneyPanel.new()
	jp.trials_state_path = TMP_TRIALS
	jp.day_override = "2026-12-14"
	var requested: Array[StringName] = []
	jp.trial_requested.connect(func(m: StringName) -> void: requested.append(m))
	add_child(jp)
	jp.select_tab("trials")
	assert_not_null(jp.find_child("DailyTrialCard", true, false))
	assert_not_null(jp.find_child("BossRushCard", true, false))
	assert_not_null(jp.find_child("RoyalCodexCard", true, false))
	var daily_btn := jp.find_child("PlayDailyTrialButton", true, false) as Button
	assert_not_null(daily_btn)
	daily_btn.pressed.emit()
	assert_eq(requested, [KingdomTrials.MODE_DAILY])
	jp.queue_free()
	await wait_frames(2)


func test_ipad_storybook_panel_rect_and_phone_pixel_preservation() -> void:
	# Phone viewport: strictly identical to safe.grow(-5.0), tablet_hud_inset = 0
	var phone_safe := Rect2(Vector2(0, 24), Vector2(195, 388))
	assert_eq(DisplayProfile.storybook_panel_rect(phone_safe, 5.0, 228.0), phone_safe.grow(-5.0))
	assert_almost_eq(DisplayProfile.tablet_hud_inset(phone_safe), 0.0, 0.0001)

	# iPad panoramic viewport (e.g. 320x240 / 4:3 landscape or 240x320 portrait)
	var ipad_land := Rect2(Vector2.ZERO, Vector2(320, 240))
	var panel := DisplayProfile.storybook_panel_rect(ipad_land, 5.0, 228.0)
	assert_true(panel.size.x <= 228.0)
	assert_almost_eq(panel.get_center().x, ipad_land.get_center().x, 1.0)
	assert_true(DisplayProfile.tablet_hud_inset(ipad_land) >= 4.0)


func test_cloud_save_bridge_sidecar_merge_and_fail_closed() -> void:
	assert_false(CloudSaveBridge.LIVE_CLOUD_ENABLED)
	var local_sc := {
		"game_center": {"unlocked": ["ch1_clear", "campfire_pats"], "scores": {"endless_alltime": 12}},
		"kingdom_trials": {
			"medals": {"2026-12-14": "silver"},
			"streak": 2, "best_streak": 3, "daily_clears": 2,
			"rush_best_bosses": 4, "rush_clears": 0, "rush_best_time_sec": 0.0,
			"discovered_synergies": ["thunder_pounce"],
		},
	}
	var remote_sc := {
		"game_center": {"unlocked": ["ch2_clear", "campfire_pats"], "scores": {"endless_alltime": 25}},
		"kingdom_trials": {
			"medals": {"2026-12-14": "crown", "2026-12-15": "gold"},
			"streak": 1, "best_streak": 5, "daily_clears": 4,
			"rush_best_bosses": 6, "rush_clears": 1, "rush_best_time_sec": 148.0,
			"discovered_synergies": ["solar_howl", "thunder_pounce"],
		},
	}
	var merged := CloudSaveBridge.merge_sidecars(local_sc, remote_sc)
	assert_eq((merged.game_center.unlocked as Array).size(), 3)
	assert_eq(int(merged.game_center.scores.endless_alltime), 25)
	assert_eq(str(merged.kingdom_trials.medals["2026-12-14"]), "crown")
	assert_eq(str(merged.kingdom_trials.medals["2026-12-15"]), "gold")
	assert_eq(int(merged.kingdom_trials.best_streak), 5)
	assert_eq(int(merged.kingdom_trials.rush_best_bosses), 6)
	assert_almost_eq(float(merged.kingdom_trials.rush_best_time_sec), 148.0, 0.01)
	assert_eq((merged.kingdom_trials.discovered_synergies as Array).size(), 2)
