extends TestCase

var requests := 0
var original_quiet: bool
var original_haptics: bool
var original_double_tap: bool
var original_round_table: StringName

func before_each() -> void:
	original_quiet = ControlsConfig.reduce_flashes()
	original_haptics = GameState.haptics_on
	original_double_tap = ControlsConfig.is_double_tap_ult()
	original_round_table = RoundTableHeroes.active_hero()
	requests = 0

func after_each() -> void:
	ControlsConfig.set_reduce_flashes(original_quiet)
	ControlsConfig.set_double_tap_ult(original_double_tap)
	GameState.haptics_on = original_haptics
	RoundTableHeroes.set_active_hero(original_round_table, 6)
	GameState.select_character(&"golden_knight")
	GameState.reset_run()
	Haptics.reset_for_tests()

func touch(stick: TouchJoystick, down: bool, at: Vector2, canceled := false) -> void:
	var e := InputEventScreenTouch.new()
	e.pressed = down
	e.canceled = canceled
	e.position = at
	stick.handle_input(e)

func tap(stick: TouchJoystick, at: Vector2) -> void:
	touch(stick, true, at)
	touch(stick, false, at)

func test_only_two_consecutive_short_taps_request_an_ultimate() -> void:
	ControlsConfig.set_double_tap_ult(true)
	var stick := TouchJoystick.new()
	add_child(stick)
	var callback := func() -> void: requests += 1
	EventBus.ultimate_requested.connect(callback)
	var at := Vector2(44, 122)
	for cause in ["focus", "pause", "disabled", "cancel", "long", "missing_drag", "drag_back"]:
		stick.release()
		tap(stick, at)
		match cause:
			"focus": stick.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
			"pause": stick.notification(NOTIFICATION_PAUSED)
			"disabled":
				stick.enabled = false
				stick.enabled = true
			"cancel":
				touch(stick, true, at)
				touch(stick, false, at, true)
			"long":
				touch(stick, true, at)
				stick._press_msec -= TouchJoystick.DOUBLE_TAP_MAX_MSEC + 1
				touch(stick, false, at)
			"missing_drag":
				touch(stick, true, at)
				touch(stick, false, at + Vector2(12, 0))
			"drag_back":
				touch(stick, true, at)
				var drag := InputEventScreenDrag.new()
				drag.position = at + Vector2(32, 0)
				stick.handle_input(drag)
				touch(stick, false, at)
		tap(stick, at)
		assert_eq(requests, 0, cause)
		tap(stick, at)
		assert_eq(requests, 1, "fresh double tap after " + cause)
		requests = 0
	EventBus.ultimate_requested.disconnect(callback)
	stick.free()

func test_stick_releases_over_a_gui_that_consumes_input() -> void:
	var stick := TouchJoystick.new()
	add_child(stick)
	var blocker := Button.new()
	add_child(blocker)
	blocker.position = Vector2(40, 70)
	blocker.size = Vector2(50, 30)
	blocker.add_to_group(TouchJoystick.BLOCKER_GROUP)
	var lifted := InputEventScreenTouch.new()
	lifted.index = 0
	lifted.pressed = true
	lifted.position = Vector2(10, 80)
	get_viewport().push_input(lifted, true)
	assert_true(stick.is_active())
	lifted = lifted.duplicate()
	lifted.pressed = false
	lifted.position = blocker.get_global_rect().get_center()
	get_viewport().push_input(lifted, true)
	assert_false(stick.is_active())
	assert_eq(stick.get_vector(), Vector2.ZERO)
	blocker.free()
	stick.free()

func test_comfort_combinations_preserve_each_heroes_ultimate() -> void:
	var identities := Characters.IDS.duplicate()
	identities.append_array([&"lancelot_shiba", &"tristan_corgi"])
	for id: StringName in identities:
		var expected: Array = []
		for reduced in [false, true]:
			for haptic in [false, true]:
				var result := cast_once(id, reduced, haptic)
				if expected.is_empty():
					expected = result
				assert_eq(result, expected, "%s has the same release, direction and outcome" % id)
		assert_true(expected[2] > 0, "%s hits the target" % id)

func cast_once(id: StringName, reduced: bool, haptic: bool) -> Array:
	RoundTableHeroes.clear_active()
	GameState.select_character(RoundTableHeroes.archetype(id) if RoundTableHeroes.known(id) else id)
	if RoundTableHeroes.known(id):
		assert_true(RoundTableHeroes.set_active_hero(id, 6).ok)
	GameState.reset_run()
	assert_true(ControlsConfig.set_reduce_flashes(reduced))
	GameState.haptics_on = haptic
	var arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	add_child(arena)
	arena.spawn_telegraph_time = 0.0
	var hero := arena.player as GoldiePlayer
	hero.global_position = Vector2(60, 160)
	assert_eq(hero.loadout.id, UltimateArt.archetype(UltimateArt.active_role()))
	var foe := arena.spawn_enemy(&"scarecrow", Vector2(90, 160)) as EnemyBase
	foe.state = EnemyBase.State.ACTIVE
	foe.hp = 1000
	hero.add_loyalty(hero.tuning.loyalty_max)
	Haptics.reset_for_tests()
	assert_true(hero.use_ultimate())
	var overlay := hero._ult_overlay
	assert_eq(overlay.charge_role, UltimateArt.active_role())
	overlay._age = overlay.fade_in
	assert_almost_eq(overlay.cover_alpha(), 0.10 if reduced else hero.feel.ultimate_dark_alpha)
	if hero.loadout.id != &"knight":
		assert_eq(overlay.aim_loadout, hero.loadout)
	var expected_mark := overlay.aim_point if hero.loadout.id == &"mage" else hero.global_position
	var ticks := 0
	while hero.is_ultimate_charging() and ticks < 60:
		hero._tick_ultimate(1.0 / 60.0)
		ticks += 1
	assert_false(hero.is_ultimate_charging())
	assert_eq(Haptics.play_count > 0, haptic)
	var marks := get_tree().get_nodes_in_group(&"combat_fx").filter(func(node: Node) -> bool:
		return node is UltimateImprint and arena.is_ancestor_of(node))
	assert_eq(marks.size(), 1, "%s leaves one field mark" % id)
	if marks.size() == 1:
		assert_eq(marks[0].role, UltimateArt.active_role())
		assert_eq(marks[0].global_position, expected_mark, "%s uses the resolved cast location" % id)
	for shot: HeroProjectile in get_tree().get_nodes_in_group(&"hero_projectile"):
		if arena.is_ancestor_of(shot):
			assert_eq(shot.has_node("WindWake"), not reduced)
			shot._physics_process(0.3)
	var result := [ticks, hero.facing, 1000 - foe.hp, hero.ultimate_count]
	arena.free()
	return result

func test_settings_persist_and_can_be_changed_while_paused() -> void:
	ControlsConfig.set_reduce_flashes(false)
	var pause := preload("res://ui/pause/pause.tscn").instantiate()
	add_child(pause)
	pause.flash_button.pressed.emit()
	assert_true(ControlsConfig.reduce_flashes())
	assert_true(pause.flash_button.button_pressed)
	ControlsConfig.reset_cache()
	assert_true(ControlsConfig.reduce_flashes())
	pause.flash_button.pressed.emit()
	assert_false(ControlsConfig.reduce_flashes())
	pause.free()

func test_white_boss_flash_is_suppressed_while_dark_aim_overlay_is_retained() -> void:
	var tint := ScreenTint.new()
	tint.color = Color(1, 1, 1, 0.85)
	tint._age = tint.fade_in
	ControlsConfig.set_reduce_flashes(false)
	assert_almost_eq(tint.cover_alpha(), 0.85)
	ControlsConfig.set_reduce_flashes(true)
	assert_almost_eq(tint.cover_alpha(), 0.0)
	tint.color = Color(0, 0, 0, 0.5)
	assert_almost_eq(tint.cover_alpha(), 0.10)
	tint.free()


func test_advanced_heroes_show_their_own_folio_in_the_live_cutin() -> void:
	RoundTableHeroes.clear_active()
	var cutin := CutIn.new()
	add_child(cutin)
	for id: StringName in Characters.IDS.slice(3):
		GameState.select_character(id)
		GameState.reset_run()
		cutin.play()
		assert_eq(cutin._painting, StoryArt.texture("class_codex/%s" % id))
		assert_eq(cutin.active_label, Characters.ultimate_name(id))
	cutin.free()
