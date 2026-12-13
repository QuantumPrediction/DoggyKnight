extends TestCase
## Sprint 13 (v1.0.0-rc5) Verification:
## 1. Playable Multi-Breed Round Table Heroes (Sir Lancelot Shiba Lancer & Sir Tristan Corgi Bard):
##    - Chapter auto-unlock & atomic early Gem unlock, isolated persistence, zero Characters.IDS mutation.
##    - Real in-battle party_sheet.png rendering via ActorSkin, Lancelot extended piercing silver lance,
##      Tristan brisk tempo & Sea-Breeze Ballad +10 Vigor ultimate heal, duplicate companion prevention.
##    - HUD identity, solo CutIn banner/title, Victory Share Card PNG, HeroClassSelect RoundTableBar,
##      and JourneyPanel interactive equip/toggle back to Goldie.
## 2. Interactive ExcaliburPullOverlay hold/tap/skip lifecycle.
## 3. Direct Title PassShortcutButton opening JourneyPanel straight to "pass" tab.

const TEST_RT_STATE := "user://test_s13_rt_heroes.cfg"
const TEST_SHARE_PNG := "user://test_s13_lancelot_share.png"
const RESULTS_SCRIPT := preload("res://ui/screens/results.gd")


func before_each() -> void:
	_cleanup_files()
	RoundTableHeroes.clear_cache()
	RoundTableHeroes.clear_active()
	GameState.select_character(&"golden_knight")
	GameState.chapters_cleared = 0
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	GameState.reset_run()


func after_each() -> void:
	RoundTableHeroes.clear_active()
	_cleanup_files()
	RoundTableHeroes.clear_cache()
	GameState.select_character(&"golden_knight")
	GameState.chapters_cleared = 0
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	GameState.reset_run()


func _cleanup_files() -> void:
	for p in [TEST_RT_STATE, TEST_SHARE_PNG, RoundTableHeroes.STATE_PATH]:
		var abs_p := ProjectSettings.globalize_path(p)
		if FileAccess.file_exists(abs_p):
			DirAccess.remove_absolute(abs_p)


func test_round_table_unlock_persistence_and_early_gem_purchase() -> void:
	assert_eq(Characters.IDS.size(), 6, "Launch 6-character roster invariant untouched")
	assert_false(RoundTableHeroes.is_unlocked(&"lancelot_shiba", 0, TEST_RT_STATE))
	assert_false(RoundTableHeroes.is_unlocked(&"tristan_corgi", 2, TEST_RT_STATE))
	assert_true(RoundTableHeroes.is_unlocked(&"lancelot_shiba", 2, TEST_RT_STATE), "Lancelot unlocks free at Ch.2 clear")
	assert_true(RoundTableHeroes.is_unlocked(&"tristan_corgi", 4, TEST_RT_STATE), "Tristan unlocks free at Ch.4 clear")

	# Insufficient gems rejected cleanly
	var snap := {"profile": ProfileState.defaults(), "equipment": {"coins": 0, "gems": 100, "shards": 0, "owned": [], "equipped": {}}}
	var fail := RoundTableHeroes.unlock_early(snap, &"lancelot_shiba", 0, TEST_RT_STATE)
	assert_false(bool(fail.get("ok", false)))
	assert_eq(str(fail.get("reason", "")), "insufficient_gems")

	# Early unlock with sufficient gems persists & activates cleanly
	snap.equipment.gems = 300
	var ok := RoundTableHeroes.unlock_early(snap, &"lancelot_shiba", 0, TEST_RT_STATE)
	assert_true(bool(ok.get("ok", false)), "Early Gem unlock succeeds for Lancelot")
	assert_eq(int(snap.equipment.gems), 120, "Deducts 180 Gems for Lancelot")
	assert_true(RoundTableHeroes.is_unlocked(&"lancelot_shiba", 0, TEST_RT_STATE))
	var act := RoundTableHeroes.set_active_hero(&"lancelot_shiba", 0, TEST_RT_STATE)
	assert_true(bool(act.get("ok", false)))
	assert_eq(RoundTableHeroes.active_hero(TEST_RT_STATE), &"lancelot_shiba")
	RoundTableHeroes.clear_active(TEST_RT_STATE)
	assert_eq(RoundTableHeroes.active_hero(TEST_RT_STATE), &"")


func test_playable_lancelot_shiba_piercing_lance_render_hud_and_share_card() -> void:
	GameState.chapters_cleared = 2
	GameState.select_character(&"golden_knight")
	assert_true(bool(RoundTableHeroes.set_active_hero(&"lancelot_shiba", 2).get("ok", false)))

	var arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	add_child(arena)
	await wait_frames(2)
	var player := arena.player as GoldiePlayer
	assert_not_null(player)
	player.global_position = Vector2(56, 160)
	player.facing = Vector2.RIGHT

	# IllustratedActor (ActorSkin) switches cleanly to party_sheet.png Shiba Inu Lancelot pose
	var skin := player.sprite.get_node_or_null("IllustratedActor")
	assert_not_null(skin)
	await wait_frames(1)
	var drawn_tex := skin.get("_tex") as AtlasTexture
	assert_not_null(drawn_tex, "IllustratedActor renders painted Lancelot Shiba sprite")
	assert_eq(drawn_tex.atlas, StoryArt.texture("party_sheet"), "Lancelot uses party_sheet.png Row 1")

	# Lancelot extended lance reach + piercing hits a second enemy lined up behind the primary arc
	var e1 := preload("res://game/actors/enemies/scarecrow.tscn").instantiate()
	var e2 := preload("res://game/actors/enemies/scarecrow.tscn").instantiate()
	e1.global_position = Vector2(78, 160)
	e2.global_position = Vector2(104, 160)
	arena.add_child(e1)
	arena.add_child(e2)
	await wait_frames(1)
	player._attack_target = e1
	player._swing()
	assert_true(player.last_swing_hits >= 2, "Lancelot piercing lance hits front + aligned rear enemy")
	assert_true(player.lance_pierce_hits >= 1, "Lancelot lance_pierce_hits counter increments")

	# HUD & CutIn show Sir Lancelot identity, signature ultimate & PR #62 banner
	var hud := preload("res://ui/hud/hud.tscn").instantiate() as Control
	add_child(hud)
	await wait_frames(1)
	assert_eq(hud.character_label.text, RoundTableHeroes.short_name(&"lancelot_shiba"))
	assert_eq(hud.ultimate_label.text, RoundTableHeroes.ultimate_name(&"lancelot_shiba"))
	var no_obs: Array[Control] = []
	hud.cut_in.play(0.5, no_obs, false)
	assert_eq(hud.cut_in.active_label, RoundTableHeroes.ultimate_name(&"lancelot_shiba"))
	assert_eq(hud.cut_in.get("_painting"), RoundTableHeroes.banner_texture(&"lancelot_shiba"))

	# Victory Share Card PNG uses Lancelot Shiba banner
	var card := RESULTS_SCRIPT.export_share_card_png(
		{"level_id": "2-6", "level_name": "LEVEL_2_6", "stars": 3, "time_sec": 62.0, "kills": 29},
		TEST_SHARE_PNG
	)
	assert_true(bool(card.get("ok", false)), "Lancelot Victory Share Card PNG succeeds")

	remove_child(hud)
	hud.queue_free()
	remove_child(arena)
	arena.queue_free()
	await wait_frames(1)


func test_playable_tristan_corgi_ballad_ultimate_heal_and_ui_selection() -> void:
	GameState.chapters_cleared = 4
	GameState.select_character(&"moon_sage")
	assert_true(bool(RoundTableHeroes.set_active_hero(&"tristan_corgi", 4).get("ok", false)))

	var arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	add_child(arena)
	await wait_frames(2)
	var player := arena.player as GoldiePlayer
	GameState.vigor = maxi(1, GameState.player_stats.max_vigor - 20)
	var vigor_before := GameState.vigor
	player.loyalty = player.tuning.loyalty_max
	player._ultimate_strike()
	assert_eq(player.ballad_ult_heals, 1, "Tristan Sea-Breeze Ballad triggers ultimate heal")
	assert_eq(GameState.vigor, vigor_before + 10, "Sea-Breeze Ballad restores +10 Vigor")
	remove_child(arena)
	arena.queue_free()
	await wait_frames(1)

	# HeroClassSelect RoundTableBar previews PR #62 banner and departs cleanly
	var picker := HeroClassSelect.new()
	picker.rt_state_path = TEST_RT_STATE
	add_child(picker)
	await wait_frames(2)
	var pick_tristan := picker.find_child("RtPick_tristan_corgi", true, false) as Button
	assert_not_null(pick_tristan, "HeroClassSelect displays Tristan RoundTableBar chip")
	pick_tristan.pressed.emit()
	await wait_frames(1)
	assert_eq(RoundTableHeroes.active_hero(TEST_RT_STATE), &"tristan_corgi")
	assert_false(picker.confirm_button.disabled, "Unlocked Tristan can depart immediately")
	remove_child(picker)
	picker.queue_free()
	await wait_frames(1)

	# JourneyPanel RoundTableShowcaseCard equips and toggles back to Goldie cleanly
	var journey := JourneyPanel.new()
	journey.rt_state_path = TEST_RT_STATE
	add_child(journey)
	await wait_frames(2)
	var rt_btn := journey.find_child("RtAction_tristan_corgi", true, false) as Button
	assert_not_null(rt_btn, "JourneyPanel displays interactive RtAction button")
	rt_btn.pressed.emit()
	await wait_frames(1)
	assert_eq(RoundTableHeroes.active_hero(TEST_RT_STATE), &"", "Clicking active Round Table hero restores Goldie cleanly")
	remove_child(journey)
	journey.queue_free()
	await wait_frames(1)


func test_excalibur_pull_overlay_and_title_pass_shortcut() -> void:
	# 1. Interactive ExcaliburPullOverlay hold/tap reaches 100% and emits pulled
	var pull := ExcaliburPullOverlay.new()
	add_child(pull)
	await wait_frames(2)
	var pulled_count := [0]
	pull.pulled.connect(func() -> void: pulled_count[0] += 1)
	for _i in 5:
		pull.apply_pull_step(ExcaliburPullOverlay.TAP_GAIN)
	assert_true(pull.completed, "5 taps draw Excalibur completely free")
	assert_eq(pull.progress, 1.0)
	pull._process(1.0)
	assert_eq(pulled_count[0], 1, "ExcaliburPullOverlay emits pulled after triumph flash")
	if is_instance_valid(pull):
		remove_child(pull)
		pull.queue_free()
		await wait_frames(1)

	# 2. Skip path works cleanly without softlock
	var pull2 := ExcaliburPullOverlay.new()
	add_child(pull2)
	await wait_frames(1)
	var skipped_count := [0]
	pull2.skipped.connect(func() -> void: skipped_count[0] += 1)
	var skip_btn := pull2.find_child("SkipPullButton", true, false) as Button
	assert_not_null(skip_btn)
	skip_btn.pressed.emit()
	assert_eq(skipped_count[0], 1, "Skip button dismisses ExcaliburPullOverlay cleanly")
	await wait_frames(1)

	# 3. Direct Title PassShortcutButton opens JourneyPanel directly to "pass" tab
	var title := preload("res://ui/screens/title.tscn").instantiate()
	add_child(title)
	await wait_frames(2)
	var pass_btn := title.find_child("PassShortcutButton", true, false) as Button
	assert_not_null(pass_btn, "Title screen shows direct PassShortcutButton")
	pass_btn.pressed.emit()
	await wait_frames(2)
	var jp := title.get("_journey") as JourneyPanel
	assert_not_null(jp, "PassShortcutButton opens JourneyPanel")
	assert_eq(jp.active_tab, "pass", "PassShortcutButton lands directly on Knight's Pass tab")
	remove_child(title)
	title.queue_free()
	await wait_frames(1)

func test_round_table_relics_and_strikes_have_independent_cells() -> void:
	for id in RoundTableHeroes.HERO_IDS:
		var column := RoundTableHeroes.HERO_IDS.find(id)
		var seal := UltimateArt.seal(id) as AtlasTexture
		var stroke := UltimateArt.stroke(id) as AtlasTexture
		assert_eq(seal.atlas.resource_path, "res://assets/illustrated/ultimates/round_table.webp")
		assert_eq(stroke.atlas, seal.atlas)
		assert_eq(seal.region.position, Vector2(column * 320 + 1, 1))
		assert_eq(stroke.region.position, Vector2(column * 320 + 1, 321))
		assert_eq(UltimateArt.index(id), HeroClasses.IDS.find(RoundTableHeroes.archetype(id)))
