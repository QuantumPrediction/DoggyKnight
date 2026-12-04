extends TestCase

func test_verified_store_union_and_explicit_refund_preserve_earned_rights() -> void:
	var p := ProfileState.defaults()
	p.ownership.earned.append("moon_sage")
	assert_true(EntitlementResolver.reconcile(p, {"status": "verified", "entitlements": {"characters": ["moon_sage", "storm_weaver"], "ad_free": true}}))
	assert_true(EntitlementResolver.owns(p, &"storm_weaver"))
	for status in ["error", "timeout", "unverified", "cancelled"]:
		assert_false(EntitlementResolver.reconcile(p, {"status": status, "entitlements": {}}))
		assert_true(EntitlementResolver.resolve(p).ad_free)
	assert_true(EntitlementResolver.reconcile(p, {"status": "verified", "entitlements": {}}))
	assert_true(EntitlementResolver.owns(p, &"moon_sage"))
	assert_false(EntitlementResolver.owns(p, &"storm_weaver"))
	assert_false(EntitlementResolver.resolve(p).ad_free)

func test_fund_unlocks_only_anchor_and_bundle_all_six() -> void:
	var p := ProfileState.defaults()
	EntitlementResolver.reconcile(p, {"status": "verified", "entitlements": {"growth_fund_owned": true}})
	assert_eq(EntitlementResolver.resolve(p).unlocked_characters.size(), 2)
	assert_true(EntitlementResolver.owns(p, &"dawn_knight"))
	EntitlementResolver.reconcile(p, {"status": "verified", "entitlements": {"all_heroes": true}})
	assert_eq(EntitlementResolver.resolve(p).unlocked_characters.size(), 6)

func test_consumable_grant_ledger_rejects_replay_after_restore() -> void:
	var p := ProfileState.defaults()
	assert_true(GrantLedger.claim_once(p, "starter_pack"))
	assert_false(GrantLedger.claim_once(p, "starter_pack"))
	assert_true(GrantLedger.claim_once(p, "growth:1-3"))
	p = ProfileState.sanitize(p)
	EntitlementResolver.reconcile(p, {"status": "verified", "entitlements": {"growth_fund_owned": true}})
	assert_false(GrantLedger.claim_once(p, "growth:1-3"))
	assert_true(EntitlementResolver.resolve(p).starter_pack_claimed)
	assert_false(GrantLedger.claim_once(p, "unknown"))

func test_malformed_verified_values_preserve_all_cached_and_earned_rights() -> void:
	var p := ProfileState.defaults()
	p.ownership.earned.append("moon_sage")
	assert_true(EntitlementResolver.reconcile(p, {"status": "verified", "entitlements": {"ad_free": true, "characters": ["storm_weaver"]}}))
	var before := p.duplicate(true)
	for invalid in [{"ad_free": "true"}, {"adfree": true}, {"growth_fund_owned": 1}, {"all_heroes": null}, {"starter_pack_owned": []}, {"characters": "storm_weaver"}, {"characters": ["unknown"]}, {"characters": [123]}, {"verified_at": "today"}, {"verified_at": -1}, {"verified_at": INF}, {"verified_at": 1.5}]:
		assert_false(EntitlementResolver.reconcile(p, {"status": "verified", "entitlements": invalid}), str(invalid))
		assert_eq(p, before, "Malformed provider data must not erase ownership")
	# A deliberately verified empty snapshot is still an explicit revocation.
	assert_true(EntitlementResolver.reconcile(p, {"status": "verified", "entitlements": {}}))
	assert_false(EntitlementResolver.resolve(p).ad_free)
	assert_true(EntitlementResolver.owns(p, "moon_sage"))
