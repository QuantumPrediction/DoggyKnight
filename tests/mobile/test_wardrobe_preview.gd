extends "res://tests/line_b/flow_test_base.gd"

const W := CommerceMockSaveStore.WARDROBE_PATH
const PASS := CommerceMockSaveStore.PASS_PATH
const SKY := "starlight_astral"
const GOLD := "royal_coronation"
const PINK := "sakura_samurai"
var mock: CommerceMockSaveStore
var picker: HeroClassSelect

func before_each() -> void:
	reset_settings()
	GameState.sound_on = false
	mock = CommerceMockSaveStore.new()
	_clear()

func _clear() -> void:
	mock.delete()
	for path in [W, PASS, PASS + ".checkout", "user://outfit-broken.cfg"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)

func after_each() -> void:
	if is_instance_valid(picker):
		picker.queue_free()
	picker = null
	_clear()
	await super()

func _open() -> void:
	flow = load(MAIN_SCENE).instantiate() as FlowMain
	flow.save_store = mock
	music_log = MusicRecorder.new()
	flow.music = music_log
	add_child(flow)
	await wait_frames(2)
	GameState.equipment.gems = 600
	picker = HeroClassSelect.new()
	picker.wardrobe_state_path = W
	picker.transact = flow._character_transaction
	add_child(picker)
	await wait_frames(2)

func _click(id: String) -> void:
	var btn := picker.find_child(id, true, false) as Button
	assert_not_null(btn, id)
	if btn != null:
		assert_true(btn.is_visible_in_tree() and not btn.disabled, id)
		btn.pressed.emit()

func test_try_cancel_compare_reprice_and_retired_confirmation_never_bill() -> void:
	await _open()
	var before := mock.read()
	var profile := GameState.profile.duplicate(true)
	_click("Skin_" + PINK)
	var dialog := picker.fitting
	await wait_frames(3)
	assert_true(dialog._cancel.has_focus())
	var poses := dialog.find_children("*", "OutfitPose", true, false)
	assert_eq(poses.size(), 2)
	if poses.size() == 2:
		assert_eq(poses[0].hero, poses[1].hero)
		assert_eq(poses[0].painting(), poses[1].painting())
		assert_ne(poses[0].outfit, poses[1].outfit)
	_click("CancelOutfit")
	dialog._confirm.pressed.emit()
	assert_eq(mock.read(), before)
	assert_eq(GameState.profile, profile)
	assert_eq(GameState.equipment.gems, 600)
	_click("Skin_" + PINK)
	GameState.equipment.gems -= 50
	_click("ConfirmOutfit")
	assert_eq(GameState.equipment.gems, 550)
	assert_true(picker.fitting._message.text.contains("310"))
	var once := picker.fitting._confirm
	_click("ConfirmOutfit")
	once.pressed.emit()
	assert_eq(GameState.equipment.gems, 310)
	assert_eq(WardrobeLedger.worn(&"knight", W), PINK)
	assert_eq(mock.read().equipment.gems, 310)

func test_failed_purchase_and_failed_equip_can_retry_without_partial_state() -> void:
	await _open()
	_click("Skin_" + SKY)
	mock.simulate_crash_during_write = true
	_click("ConfirmOutfit")
	assert_false(WardrobeLedger.owns(SKY, W))
	assert_eq(GameState.equipment.gems, 600)
	assert_true(is_instance_valid(picker.fitting))
	mock.simulate_crash_during_write = false
	_click("ConfirmOutfit")
	assert_eq(mock.read().equipment.gems, 280)
	assert_eq(WardrobeLedger.worn(&"knight", W), SKY)
	assert_false(flow._character_transaction("skin_unlock", &"knight:starlight_astral").ok)
	assert_eq(GameState.equipment.gems, 280)
	mock.simulate_crash_during_write = true
	assert_false(flow._character_transaction("skin_equip", &"knight:default").ok)
	assert_eq(WardrobeLedger.worn(&"knight", W), SKY)
	mock.simulate_crash_during_write = false
	assert_true(flow._character_transaction("skin_equip", &"knight:default").ok)
	assert_true(flow._character_transaction("skin_equip", &"mage:starlight_astral").ok)
	flow._load_save()
	assert_eq(WardrobeLedger.worn(&"knight", W), "default")
	assert_eq(WardrobeLedger.worn(&"moon_sage", W), SKY)
	assert_eq(GameState.equipment.gems, 280)

func test_pass_first_then_buy_and_profile_only_restore_prevent_duplicate_tier() -> void:
	await _open()
	KnightPass.grant_xp(3000, PASS)
	assert_true(flow._retention_transaction("pass_golden", PASS).ok)
	mock.simulate_crash_during_write = true
	assert_false(flow._retention_transaction("pass_tier:golden:30", PASS).ok)
	assert_false(WardrobeLedger.owns(SKY, W))
	assert_eq(GameState.equipment.gems, 320)
	mock.simulate_crash_during_write = false
	var tier := flow._retention_transaction("pass_tier:golden:30", PASS)
	assert_true(tier.ok)
	assert_false(tier.duplicate_skin)
	assert_eq(GameState.equipment.gems, 440)
	assert_eq(WardrobeLedger.worn(&"knight", W), "default")
	assert_true(flow._character_transaction("skin_equip", &"knight:starlight_astral").ok)
	assert_false(flow._character_transaction("skin_unlock", &"knight:starlight_astral").ok)
	var restored := mock.read()
	_clear()
	assert_true(mock.write_data(restored))
	flow._load_save()
	assert_eq(WardrobeLedger.worn(&"knight", W), SKY)
	assert_eq(GameState.equipment.gems, 440)
	KnightPass.grant_xp(3000, PASS)
	var cfg := ConfigFile.new()
	assert_eq(cfg.load(PASS), OK)
	cfg.set_value("season", "golden", true)
	assert_eq(cfg.save(PASS), OK)
	assert_true(30 in KnightPass.pass_status(PASS).golden_claimed)
	assert_false(flow._retention_transaction("pass_tier:golden:30", PASS).ok)
	assert_eq(mock.read().equipment.gems, 440)

func test_direct_then_free_and_late_golden_only_credit_remaining_rewards_once() -> void:
	await _open()
	GameState.equipment.gems = 900
	assert_true(flow._character_transaction("skin_unlock", &"knight:royal_coronation").ok)
	assert_true(flow._character_transaction("skin_unlock", &"knight:starlight_astral").ok)
	KnightPass.grant_xp(3000, PASS)
	assert_false(flow._retention_transaction("pass_tier:golden:30", PASS).ok)
	var free := flow._retention_transaction("pass_tier:free:15", PASS)
	assert_true(free.ok and free.duplicate_skin)
	assert_eq(GameState.equipment.gems, 430)
	assert_true(flow._retention_transaction("pass_golden", PASS).ok)
	var gold := flow._retention_transaction("pass_tier:golden:30", PASS)
	assert_true(gold.ok and gold.duplicate_skin)
	assert_eq(GameState.equipment.gems, 270)
	assert_eq(GameState.profile.hero_shards, 20)
	assert_false(flow._retention_transaction("pass_tier:golden:30", PASS).ok)
	assert_false(flow._retention_transaction("pass_tier:free:15", PASS).ok)
	assert_eq(mock.read().profile.wardrobe.owned.size(), 3)
	assert_eq(WardrobeLedger.worn(&"knight", W), SKY)

func test_legacy_wardrobe_and_orphaned_pass_import_are_independent_of_normal_profile() -> void:
	var normal := FileAccess.get_sha256(WardrobeService.STATE_PATH) if FileAccess.file_exists(WardrobeService.STATE_PATH) else ""
	assert_true(WardrobeService.grant_skin(PINK, W))
	assert_true(WardrobeService.equip_skin(&"mage", PINK, W).ok)
	KnightPass.grant_xp(1500, PASS)
	assert_true(KnightPass.mark_tier({"tier":15, "track":"free", "day":KnightPass.today_key(), "week":KnightPass.week_key()}, PASS))
	await _open()
	assert_eq(WardrobeLedger.worn(&"moon_sage", W), PINK)
	assert_true(WardrobeLedger.owns(GOLD, W))
	assert_false(flow._character_transaction("skin_unlock", &"knight:royal_coronation").ok)
	assert_true(flow._character_transaction("skin_equip", &"knight:royal_coronation").ok)
	var snapshot := mock.read()
	assert_eq(snapshot.equipment.gems, 600)
	assert_eq(snapshot.profile.wardrobe.equipped.knight, GOLD)
	assert_eq(FileAccess.get_sha256(WardrobeService.STATE_PATH) if FileAccess.file_exists(WardrobeService.STATE_PATH) else "", normal)

func test_invalid_ids_wallet_and_bad_migration_do_not_spend() -> void:
	var data := SaveStore.defaults()
	data.profile.wardrobe = WardrobeLedger.clean({"owned":[PINK, PINK, "invented", 2], "equipped":{"knight":SKY, "unknown":PINK}})
	assert_eq(data.profile.wardrobe.owned, ["default", PINK])
	assert_eq(data.profile.wardrobe.equipped, {})
	data.equipment.gems = 179
	var before := data.duplicate(true)
	for pair in [["bad", SKY], ["knight", "invented"], ["knight", GOLD]]:
		assert_false(WardrobeLedger.change(data, pair[0], pair[1], true).ok)
	assert_false(WardrobeLedger.change(data, &"mage", SKY, false).ok)
	assert_eq(before, data)
	var broken := ConfigFile.new()
	broken.set_value("wardrobe", "owned", "corrupt")
	assert_eq(broken.save("user://outfit-broken.cfg"), OK)
	var profile := ProfileState.defaults()
	assert_false(WardrobeLedger.import_legacy(profile, "user://outfit-broken.cfg", PASS))
	assert_false(profile.has("wardrobe"))

func test_legacy_standalone_failure_keeps_claim_and_wallet_untouched() -> void:
	var data := SaveStore.defaults()
	var before := data.duplicate(true)
	var path := "user://outfit-broken.cfg"
	var cfg := ConfigFile.new()
	cfg.set_value("wardrobe", "owned", false)
	assert_eq(cfg.save(path), OK)
	KnightPass.grant_xp(1500, PASS)
	assert_false(KnightPass.claim_tier(data, 15, "free", PASS, path).ok)
	assert_eq(data, before)
	assert_false(15 in KnightPass.pass_status(PASS).free_claimed)
	assert_true(KnightPass.claim_tier(data, 15, "free", PASS, W).ok)
	assert_eq(data.equipment.gems, before.equipment.gems + 30)
	assert_true(WardrobeService.owns(GOLD, W))


func test_six_heroes_have_matching_motion_and_independent_equipment() -> void:
	var data := SaveStore.defaults()
	data.profile.wardrobe = WardrobeLedger.clean({"owned": [GOLD, PINK, SKY]})
	for hero in Characters.IDS:
		for sid in WardrobeService.skin_ids():
			var pose := OutfitPose.new(hero, sid)
			for frame in [0, 8, 16, 18, 20, 21]:
				pose._frame = frame
				assert_not_null(pose.painting(), "%s %s %d" % [hero, sid, frame])
			pose.free()
			var victory := OutfitPose.new(hero, sid, true)
			assert_not_null(victory.painting())
			victory.free()
			var original := data.profile.wardrobe.equipped.duplicate() as Dictionary
			assert_true(WardrobeLedger.change(data, hero, sid, false).ok)
			original[Characters.equipment_key(hero)] = sid
			assert_eq(original, data.profile.wardrobe.equipped)


func test_corrupt_saved_ownership_never_turns_into_another_purchase() -> void:
	var store := SaveStore.new(SAVE_PATH)
	var data := SaveStore.defaults()
	data.equipment.gems = 600
	for broken in [null, {"owned": "bad"}, {"owned": ["default", "future_costume"], "season": KnightPass.SEASON_ID, "claimed": [], "equipped": {}}]:
		data.profile.wardrobe = broken
		var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		file.store_string(JSON.stringify(data))
		file.close()
		var before := FileAccess.get_sha256(SAVE_PATH)
		var loaded := store.read()
		assert_true(loaded.profile.wardrobe.has("blocked"))
		assert_false(WardrobeLedger.import_legacy(loaded.profile, W, PASS))
		assert_false(WardrobeLedger.change(loaded, &"knight", SKY, true).ok)
		assert_eq(loaded.equipment.gems, 600)
		assert_false(store.write_data(loaded))
		assert_eq(FileAccess.get_sha256(SAVE_PATH), before)
