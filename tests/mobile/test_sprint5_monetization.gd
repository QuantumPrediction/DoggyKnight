extends TestCase
## Sprint 5 commercial monetization & global EN Armory verification:
## - RewardedAdService fail-closed revive & 2x victory coins (3/day cap + Ad-Free VIP synergy + anti-tamper + wallet cap)
## - Failure screen Free Revive button & Results screen Double Victory Coins button
## - 100% pure English EquipmentScreen (Armory) with zero CJK bleed


func _vip_profile(verified: bool = true) -> Dictionary:
	var profile := ProfileState.defaults()
	profile.store.ad_free = true
	profile.store.verified = verified
	return profile


func _temp_ad_path(tag: String) -> String:
	var path := "user://test_sprint5_ads_%s.cfg" % tag
	var abs_path := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		DirAccess.remove_absolute(abs_path)
	return path


func _cleanup_file(path: String) -> void:
	var abs_path := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		DirAccess.remove_absolute(abs_path)


func test_can_offer_revive_respects_vip_tamper_and_once_per_stage() -> void:
	var plain := ProfileState.defaults()
	assert_false(RewardedAdService.can_offer_revive(plain, false, false), "Non-VIP with ads disabled must stay hidden")
	assert_true(RewardedAdService.can_offer_revive(plain, false, true), "Non-VIP with ads enabled may opt in")
	assert_false(RewardedAdService.can_offer_revive(plain, true, true), "Already revived once this stage must block")

	var tampered := _vip_profile(false)
	assert_false(RewardedAdService.can_offer_revive(tampered, false, false), "Unverified store ad_free flag must be rejected")

	var vip := _vip_profile(true)
	assert_true(RewardedAdService.can_offer_revive(vip, false, false), "Verified Ad-Free VIP gets free revive even when ads disabled")
	assert_false(RewardedAdService.can_offer_revive(vip, true, false), "Verified Ad-Free VIP is still capped at 1 revive per stage")


func test_claim_double_victory_enforces_daily_cap_vip_and_wallet_limit() -> void:
	var path := _temp_ad_path("double")
	var day := "2026-12-04"

	# 1. Fail closed for non-VIP when ads unavailable or incomplete
	var plain_snap := {"profile": ProfileState.defaults(), "equipment": EquipmentInventory.defaults()}
	var r_unavail := RewardedAdService.claim_double_victory(plain_snap, 40, false, true, path, day)
	assert_false(r_unavail.ok)
	assert_eq(r_unavail.reason, "unavailable")

	var r_incomp := RewardedAdService.claim_double_victory(plain_snap, 40, true, false, path, day)
	assert_false(r_incomp.ok)
	assert_eq(r_incomp.reason, "ad_not_completed")

	# 2. Tampered VIP rejected
	var bad_vip := {"profile": _vip_profile(false), "equipment": EquipmentInventory.defaults()}
	var r_tamper := RewardedAdService.claim_double_victory(bad_vip, 40, false, false, path, day)
	assert_false(r_tamper.ok)
	assert_eq(r_tamper.reason, "unavailable")

	# 3. Verified VIP claims instantly up to 3/day cap
	var vip_snap := {"profile": _vip_profile(true), "equipment": EquipmentInventory.defaults()}
	vip_snap.equipment.coins = 100
	for i in range(3):
		var ok_res := RewardedAdService.claim_double_victory(vip_snap, 45, false, false, path, day)
		assert_true(ok_res.ok, "VIP claim #%d should succeed" % (i + 1))
		assert_true(ok_res.ad_free_skip)
		assert_eq(ok_res.coins, 45)
		assert_eq(ok_res.remaining, 2 - i)
	assert_eq(vip_snap.equipment.coins, 235)

	var capped := RewardedAdService.claim_double_victory(vip_snap, 45, false, false, path, day)
	assert_false(capped.ok)
	assert_eq(capped.reason, "daily_cap_reached")

	# 4. Resets next UTC day & enforces wallet cap
	var next_day := "2026-12-05"
	vip_snap.equipment.coins = EquipmentInventory.LIMIT - 10
	var partial := RewardedAdService.claim_double_victory(vip_snap, 45, false, false, path, next_day)
	assert_true(partial.ok)
	assert_eq(partial.coins, 10, "Bonus coins must clamp cleanly to EquipmentInventory.LIMIT")
	assert_eq(vip_snap.equipment.coins, EquipmentInventory.LIMIT)

	var full := RewardedAdService.claim_double_victory(vip_snap, 45, false, false, path, next_day)
	assert_false(full.ok)
	assert_eq(full.reason, "wallet_full")
	_cleanup_file(path)


func test_failure_screen_shows_vip_free_revive_and_emits_once() -> void:
	var prev_profile := GameState.profile.duplicate(true)
	var failure := preload("res://ui/screens/failure.tscn").instantiate() as Control
	add_child(failure)
	var free_emits := [0]
	failure.connect(&"free_revive_pressed", func() -> void: free_emits[0] += 1)

	# Non-VIP: free_revive_button hidden, paid revive_button shown when can_revive=true
	GameState.profile = ProfileState.defaults()
	failure.call("setup", {"snacks": 25, "revive_cost": 10, "revive_used": false, "can_revive": true, "can_free_revive": false})
	assert_false(failure.free_revive_button.visible)
	assert_true(failure.revive_button.visible)

	# Verified VIP even with 0 snacks: free_revive_button visible, paid revive_button hidden
	GameState.profile = _vip_profile(true)
	failure.call("setup", {"snacks": 0, "revive_cost": 10, "revive_used": false, "can_revive": false, "can_free_revive": true})
	assert_true(failure.free_revive_button.visible)
	assert_false(failure.revive_button.visible)
	failure.free_revive_button.pressed.emit()
	failure.free_revive_button.pressed.emit()
	assert_eq(free_emits[0], 1, "Free revive button must guard against double-click")

	failure.free()
	GameState.profile = prev_profile


func test_results_screen_shows_vip_double_coins_and_claims_once() -> void:
	var prev_profile := GameState.profile.duplicate(true)
	var prev_eq := GameState.equipment.duplicate(true)
	var res_screen := preload("res://ui/screens/results.tscn").instantiate() as Control
	add_child(res_screen)

	# Non-VIP: button hidden
	GameState.profile = ProfileState.defaults()
	res_screen.call("setup", {"victory": true, "equipment_reward": {"coins": 60}, "stars": 3, "star_goals": []})
	assert_false(res_screen.double_coins_button.visible)

	# Verified VIP: button visible & invokes callback cleanly
	GameState.profile = _vip_profile(true)
	var called := [0]
	res_screen.double_victory_action = func(base: int) -> Dictionary:
		called[0] += base
		return {"ok": true, "coins": base, "ad_free_skip": true, "remaining": 2}
	res_screen.call("setup", {"victory": true, "equipment_reward": {"coins": 60}, "stars": 3, "star_goals": []})
	assert_true(res_screen.double_coins_button.visible)
	assert_false(res_screen.double_coins_button.disabled)
	res_screen.double_coins_button.pressed.emit()
	res_screen.double_coins_button.pressed.emit()
	assert_eq(called[0], 60, "Double coins action should fire exactly once with base stage coins")
	assert_true(res_screen.double_coins_button.disabled)

	res_screen.free()
	GameState.profile = prev_profile
	GameState.equipment = prev_eq


func _has_cjk(text: String) -> bool:
	for i in range(text.length()):
		var cp := text.unicode_at(i)
		if cp >= 0x4E00 and cp <= 0x9FFF:
			return true
	return false


func test_english_armory_has_zero_cjk_bleed() -> void:
	var prev_locale := TranslationServer.get_locale()
	var prev_eq := GameState.equipment.duplicate(true)
	LocaleService.apply_locale("en", false)
	GameState.equipment = EquipmentInventory.defaults()
	GameState.equipment.coins = 500
	GameState.equipment.gems = 200
	GameState.equipment.shards = 12
	var armory := EquipmentScreen.new()
	add_child(armory)
	await wait_frames(2)

	var leaks: Array[String] = []
	for node in armory.find_children("*", "", true, false):
		if node is Label and node.is_visible_in_tree():
			if _has_cjk(node.text):
				leaks.append("Label[%s]=%s" % [node.name, node.text])
		elif node is Button and node.is_visible_in_tree():
			if _has_cjk(node.text):
				leaks.append("Button[%s]=%s" % [node.name, node.text])

	armory.free()
	GameState.equipment = prev_eq
	LocaleService.apply_locale(prev_locale, false)
	assert_eq(leaks.size(), 0, "English Armory leaked CJK strings: %s" % ", ".join(leaks))
