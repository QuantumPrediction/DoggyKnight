extends TestCase
## Sprint 10 (v1.0.0-rc2) Wave 1 Perfection Upgrade regression suite:
## 1. Story lore closure (Ch.3 Avalon scabbard gift, Mordred Doberman crest, zero human wording slips).
## 2. Royal Monthly Blessing 30-day economy, +10% Offline Patrol synergy, 120-Gem Starter Pack & 40/360 Forge balance.
## 3. One-hand ergonomics: ControlsConfig persistence, Left-Handed HUD mirroring, Double-Tap Ultimate gesture.
## 4. Combat feel & prestige: melee 35ms stutter-step commit, Wardrobe combat aura, Round Table co-op ultimate rally.
## 5. FailureScreen non-intrusive GrowthNudge + ShopPanel MonthlyBlessing UI flow.

const TEST_MONTHLY_PATH := "user://test_s10_monthly.cfg"
const TEST_PATROL_PATH := "user://test_s10_patrol.cfg"
const TEST_CONTROLS_PATH := "user://test_s10_controls.cfg"
const TEST_WARDROBE_PATH := "user://test_s10_wardrobe.cfg"

var _cleanup_nodes: Array[Node] = []


func _remove_if_exists(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func before_each() -> void:
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	GameState.select_character(&"golden_knight")
	GameState.reset_run()
	ControlsConfig.reset_cache()
	for p in [TEST_MONTHLY_PATH, TEST_PATROL_PATH, TEST_CONTROLS_PATH, TEST_WARDROBE_PATH]:
		_remove_if_exists(p)


func after_each() -> void:
	for n in _cleanup_nodes:
		if is_instance_valid(n):
			n.queue_free()
	_cleanup_nodes.clear()
	ControlsConfig.set_left_handed(false)
	ControlsConfig.set_double_tap_ult(false)
	ControlsConfig.reset_cache()
	LocaleService.apply_locale("zh_TW", false)
	for p in [TEST_MONTHLY_PATH, TEST_PATROL_PATH, TEST_CONTROLS_PATH, TEST_WARDROBE_PATH]:
		_remove_if_exists(p)
	await wait_frames(2)


func test_story_lore_continuity_and_dog_kingdom_wording_purity() -> void:
	LocaleService.apply_locale("zh_TW", false)
	assert_true(tr("STORY_C3_PROLOGUE_03").contains("白犬"), "Ch.3 explicitly identifies Lady of the Lake as white dog spirit")
	assert_true(tr("STORY_C3L6_AFTER_08").contains("劍鞘"), "Ch.3 coronation establishes the Avalon lake scabbard")
	assert_true(tr("STORY_C4_CAMP2_01").contains("杜賓犬"), "Ch.4 reconciles Mordred Doberman breed with black wolf crest")
	assert_true(tr("STORY_C6L6_AFTER_10").contains("劍鞘"), "Ch.6 ending callbacks to returning both sword and scabbard")
	assert_false(tr("STORY_L1_AFTER_01").contains("被人"), "no human slip in 1-1 after")
	assert_false(tr("STORY_L6_AFTER_02").contains("沒有人"), "no human slip in 1-6 after")
	assert_false(tr("STORY_C2L6_BEFORE_01").contains("何人"), "no human slip in 2-6 before")
	assert_false(tr("UI_CHAR_BUNDLE_ACCESS").contains("稍後開放"), "stale shop-coming-soon copy removed")
	LocaleService.apply_locale("en", false)
	assert_true(tr("STORY_C3_PROLOGUE_03").contains("Samoyed"), "EN Ch.3 identifies Samoyed spirit")
	assert_true(tr("STORY_C4_CAMP2_01").contains("Doberman"), "EN Ch.4 explains Mordred Doberman crest")


func test_monthly_blessing_patrol_synergy_and_rebalanced_economy() -> void:
	# Starter Pack now grants 120 Gems = immediately affords 3 Royal Forge pulls (40 Gems each).
	var starter := CommerceCatalog.product("starter_pack")
	assert_eq(int(starter.gems), 120)
	var forge1 := ForgeExchange.offer("forge_chest_1")
	var forge10 := ForgeExchange.offer("forge_chest_10")
	assert_eq(int(forge1.cost), 40)
	assert_eq(int(forge10.cost), 360)

	# Baseline Patrol coins without Monthly Blessing
	var t0 := 1733400000
	RetentionRewards.ensure_patrol_started(TEST_PATROL_PATH, t0)
	var base_patrol := RetentionRewards.patrol_status(2, TEST_PATROL_PATH, t0 + 43200, TEST_MONTHLY_PATH)
	assert_eq(int(base_patrol.coins), 1200)
	assert_eq(int(base_patrol.patrol_bonus_pct), 0)

	# Activate 30-Day Monthly Blessing (300 Gems -> 30 days, +50 Gems & +120 Coins/day, +10% Patrol)
	GameState.equipment.gems = 360
	var snap := {"profile": GameState.profile, "equipment": GameState.equipment}
	var act := MonthlyBlessing.activate(snap, TEST_MONTHLY_PATH)
	assert_true(act.ok)
	assert_eq(int(snap.equipment.gems), 60)
	assert_true(MonthlyBlessing.is_active(TEST_MONTHLY_PATH))

	var boosted_patrol := RetentionRewards.patrol_status(2, TEST_PATROL_PATH, t0 + 43200, TEST_MONTHLY_PATH)
	assert_eq(int(boosted_patrol.patrol_bonus_pct), 10)
	assert_eq(int(boosted_patrol.coins), 1320, "+10% Patrol Coins while Monthly Blessing is active")

	# Daily UTC claim grants +50 Gems & +120 Coins, blocks second claim same day, unlocks next UTC day
	var c1 := MonthlyBlessing.claim_daily(snap, TEST_MONTHLY_PATH, "2026-12-06")
	assert_true(c1.ok)
	assert_eq(int(snap.equipment.gems), 110)
	assert_eq(int(snap.equipment.coins), EquipmentInventory.RULES.starting_coins + 120)
	assert_eq(int(MonthlyBlessing.status(TEST_MONTHLY_PATH, "2026-12-06").days_left), 29)
	var dup := MonthlyBlessing.claim_daily(snap, TEST_MONTHLY_PATH, "2026-12-06")
	assert_false(dup.ok)
	assert_eq(dup.reason, "already_claimed_today")
	var c2 := MonthlyBlessing.claim_daily(snap, TEST_MONTHLY_PATH, "2026-12-07")
	assert_true(c2.ok)
	assert_eq(int(snap.equipment.gems), 160)


func test_controls_config_left_handed_hud_and_double_tap_ultimate() -> void:
	assert_false(ControlsConfig.is_left_handed(TEST_CONTROLS_PATH))
	assert_true(ControlsConfig.set_left_handed(true, TEST_CONTROLS_PATH))
	assert_true(ControlsConfig.set_double_tap_ult(true, TEST_CONTROLS_PATH))
	assert_true(ControlsConfig.is_left_handed(TEST_CONTROLS_PATH))
	assert_true(ControlsConfig.is_double_tap_ult(TEST_CONTROLS_PATH))

	# Verify HUD mirrors ultimate_button left of combat_readout in left-handed mode
	var hud := preload("res://ui/hud/hud.tscn").instantiate() as Control
	add_child(hud)
	_cleanup_nodes.append(hud)
	var safe := Rect2(0, 0, 180, 320)
	var game := Rect2(0, 0, 180, 320)
	ControlsConfig.set_left_handed(false)
	hud.apply_layout(safe, game)
	var rh_ult_x: float = hud.ultimate_button.position.x
	var rh_readout_x: float = hud.combat_readout.position.x
	assert_true(rh_ult_x > rh_readout_x, "right-handed places ultimate button on the right")

	ControlsConfig.set_left_handed(true)
	hud.apply_layout(safe, game)
	var lh_ult_x: float = hud.ultimate_button.position.x
	var lh_readout_x: float = hud.combat_readout.position.x
	assert_true(lh_ult_x < lh_readout_x, "left-handed mirrors ultimate button to the left")
	assert_true(hud.companion_guard.position.x > lh_ult_x, "companion guard sits right of left-handed ultimate")

	# Verify TouchJoystick double-tap triggers EventBus.ultimate_requested when enabled
	var joy := TouchJoystick.new()
	add_child(joy)
	_cleanup_nodes.append(joy)
	var ult_watch := watch_signal(EventBus.ultimate_requested)
	ControlsConfig.set_double_tap_ult(true)
	for _tap in 2:
		var down := InputEventScreenTouch.new()
		down.index = 0
		down.pressed = true
		down.position = Vector2(90, 200)
		joy.handle_input(down)
		var up := InputEventScreenTouch.new()
		up.index = 0
		up.pressed = false
		up.position = Vector2(90, 200)
		joy.handle_input(up)
	assert_eq(ult_watch.count, 1, "quick double tap emits ultimate_requested when enabled")


func test_melee_commit_forgiveness_wardrobe_aura_and_round_table_coop_rally() -> void:
	WardrobeService.grant_skin("sakura_samurai", TEST_WARDROBE_PATH)
	WardrobeService.equip_skin(&"knight", "sakura_samurai", TEST_WARDROBE_PATH)
	var arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	add_child(arena)
	_cleanup_nodes.append(arena)
	var player := preload("res://game/actors/player/player.tscn").instantiate() as GoldiePlayer
	player.wardrobe_path = TEST_WARDROBE_PATH
	arena.add_child(player)
	player.global_position = Vector2(90, 160)
	var foe := preload("res://game/actors/enemies/scarecrow_elite.tscn").instantiate() as EnemyBase
	foe.setup(preload("res://data/enemies/scarecrow_elite.tres"))
	arena.add_child(foe)
	foe.global_position = Vector2(106, 160)
	foe.set_physics_process(false)
	var ally := preload("res://game/actors/companions/bulldog.tscn").instantiate() as Node2D
	arena.add_child(ally)
	ally.global_position = Vector2(74, 160)
	await wait_frames(2)

	assert_eq(player._equipped_skin_id, "sakura_samurai", "player loads equipped cosmetic skin for combat VFX")

	# Stutter-step forgiveness: within final 35ms of melee windup, moving finishes the swing instead of canceling
	player._attack_target = foe
	player._windup_left = 0.02
	var swings_before := player.swing_count
	var hp_before: int = int(foe.get("hp"))
	player._update_attack(0.016, true)
	assert_eq(player.swing_count, swings_before + 1, "final 35ms melee windup commits cleanly instead of dropping")
	assert_true(int(foe.get("hp")) < hp_before, "committed melee swing deals real damage")

	# Round Table Co-Op Ultimate triggers deterministic rally pulse on active companions
	player.add_loyalty(200.0)
	assert_true(player.use_ultimate())
	assert_true(player.companion_ult_bursts >= 1, "active Round Table companion receives rally burst on Ultimate")


func test_failure_growth_nudge_and_shop_monthly_blessing_ui() -> void:
	GameState.equipment.coins = 250
	var fail := preload("res://ui/screens/failure.tscn").instantiate() as Control
	add_child(fail)
	_cleanup_nodes.append(fail)
	fail.call("setup", {"level_name": "LEVEL_1_2", "time_sec": 22.0, "kills": 8, "snacks": 4, "can_revive": false, "revive_cost": 10, "revive_used": false})
	await wait_frames(2)
	var nudge := fail.find_child("GrowthNudge", true, false) as Label
	assert_not_null(nudge)
	assert_true(nudge.visible and not nudge.text.is_empty(), "FailureScreen shows smart growth nudge when coins/gifts ready")

	var store := CommerceMockSaveStore.new()
	store.delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()
	var service := PurchaseService.new(store, func() -> Dictionary: return {"profile": GameState.profile, "equipment": GameState.equipment}, func(data: Dictionary) -> void:
		GameState.profile = data.profile
		GameState.equipment = data.equipment)
	GameState.equipment.gems = 360
	var shop := ShopPanel.new()
	shop.service = service
	shop.monthly_path = TEST_MONTHLY_PATH
	shop.monthly_day_override = "2026-12-06"
	add_child(shop)
	_cleanup_nodes.append(shop)
	shop.select_group("growth")
	await wait_frames(2)
	var m_btn := shop.find_child("MonthlyBlessingCard", true, false) as Button
	assert_not_null(m_btn, "MonthlyBlessingCard renders in Growth tab")
	m_btn.pressed.emit()
	await wait_frames(2)
	assert_eq(int(GameState.equipment.gems), 360, "Review never spends gems")
	var confirm := shop.find_child("ConfirmBlessing", true, false) as Button
	assert_not_null(confirm)
	confirm.pressed.emit()
	await wait_frames(2)
	assert_eq(int(GameState.equipment.gems), 60, "Monthly Blessing activation deducts 300 Gems")
	assert_true(MonthlyBlessing.is_active(TEST_MONTHLY_PATH))
	store.delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()
