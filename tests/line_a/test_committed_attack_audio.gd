extends "res://tests/line_a/combat_test_base.gd"

var previous_sound: bool
var heard: SignalWatcher


func before_each() -> void:
	previous_sound = GameState.sound_on
	GameState.reset_run()
	GameState.sound_on = true
	Sfx.stop_all()
	make_arena()
	player.set_physics_process(false)
	player.global_position = Vector2(130, 180)
	heard = watch_signal(Sfx.attack_cue_played)


func after_each() -> void:
	Sfx.stop_all()
	GameState.sound_on = previous_sound
	await super()


func archer_at_range() -> ArcherEnemy:
	var enemy := spawn(&"scarecrow_archer", Vector2(60, 180)) as ArcherEnemy
	enemy.set_physics_process(false)
	enemy.target = player
	return enemy


func prepare_swing() -> ScarecrowEnemy:
	var enemy := spawn(&"scarecrow", player.global_position - Vector2(18, 0)) as ScarecrowEnemy
	enemy.set_physics_process(false)
	enemy.target = player
	enemy._start_telegraph(Vector2.RIGHT, false)
	return enemy


func test_sweep_warns_once_at_committed_origin_before_contact() -> void:
	var enemy := prepare_swing()
	assert_eq(heard.calls, [[&"straw_windup", enemy]])
	assert_eq(enemy.phase, ScarecrowEnemy.Phase.TELEGRAPH)
	enemy._swing()
	assert_eq(heard.count, 1)


func test_bow_waits_for_lock_and_keeps_its_release_sound_separate() -> void:
	var archer := archer_at_range()
	archer._start_aim()
	archer._ai(archer._aim_total * 0.25)
	assert_eq(heard.count, 0)
	archer._ai(archer._aim_total * 0.3)
	assert_true(archer._telegraph.aim_locked)
	assert_eq(heard.calls, [[&"bow_lock", archer]])
	archer._ai(archer._aim_total * 0.5)
	assert_eq(archer.shots_fired, 1)
	assert_eq(heard.count, 1)


func test_instant_lock_warns_but_lock_at_release_has_no_advance_cue() -> void:
	var late := archer_at_range()
	late.aim_track_ratio = 1.0
	late._start_aim()
	late._ai(late._aim_total)
	assert_eq(late.shots_fired, 1)
	assert_eq(heard.count, 0)
	var instant := archer_at_range()
	instant.aim_track_ratio = 0.0
	instant._start_aim()
	instant._ai(instant._aim_total * 0.2)
	assert_eq(heard.calls, [[&"bow_lock", instant]])


func test_cancelled_tracking_and_hidden_marks_stay_quiet() -> void:
	var archer := archer_at_range()
	archer._start_aim()
	archer.stun(0.3)
	archer._release()
	assert_eq(archer.shots_fired, 0)
	var hidden := archer_at_range()
	hidden._start_aim()
	hidden._telegraph.hide()
	hidden._ai(hidden._aim_total * 0.6)
	assert_eq(heard.count, 0)


func test_harmless_arrival_and_distant_lane_are_quiet() -> void:
	var archer := archer_at_range()
	archer._start_aim()
	archer._telegraph.damage_warning = false
	archer._ai(archer._aim_total * 0.6)
	var distant := archer_at_range()
	distant._start_aim()
	player.global_position.y += 45
	distant._ai(distant._aim_total * 0.6)
	assert_eq(heard.count, 0)


func test_near_edge_counts_outside_the_body_and_without_an_aimed_at_hero() -> void:
	var archer := archer_at_range()
	archer._start_aim()
	archer.target = null
	player.global_position.y += archer._telegraph.width * 0.5 + 1.5 * player.tuning.body_radius
	assert_false(archer._telegraph.overlaps_body(player.global_position, player.tuning.body_radius))
	archer._ai(archer._aim_total * 0.6)
	assert_eq(heard.calls, [[&"bow_lock", archer]])


func test_same_family_coalesces_but_a_simultaneous_second_family_plays() -> void:
	var first := prepare_swing()
	prepare_swing()
	var archer := archer_at_range()
	archer.aim_track_ratio = 0.0
	archer._start_aim()
	assert_eq(heard.calls, [[&"straw_windup", first], [&"bow_lock", archer]])
	for i in Sfx.VOICES + 1:
		Sfx.play(Sfx.IDS[i])
	assert_true(Sfx._attack_voices[&"straw_windup"].playing)
	assert_true(Sfx._attack_voices[&"bow_lock"].playing)
	await wait_physics(ceili(Sfx.SAME_CUE_INTERVAL * Engine.physics_ticks_per_second) + 1)
	prepare_swing()
	assert_eq(heard.count, 3)


func test_mute_pause_and_downed_never_replay_a_stale_warning() -> void:
	GameState.sound_on = false
	prepare_swing()
	assert_eq(heard.count, 0)
	GameState.sound_on = true
	prepare_swing()
	EventBus.game_paused.emit(true)
	assert_false(Sfx._attack_voices[&"straw_windup"].playing)
	EventBus.game_paused.emit(false)
	assert_eq(heard.count, 1)
	prepare_swing()
	EventBus.player_downed.emit()
	assert_false(Sfx._attack_voices[&"straw_windup"].playing)
	assert_eq(heard.count, 2)
