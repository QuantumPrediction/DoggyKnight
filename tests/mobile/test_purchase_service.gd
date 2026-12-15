extends TestCase
const ACCOUNT := "user://test-commerce-account.json"
var saved: Dictionary
var store: CommerceMockSaveStore
var provider: MockPurchaseBackend
var service: PurchaseService

func before_each() -> void:
	store = CommerceMockSaveStore.new()
	store.delete()
	SaveStore.new(ACCOUNT).delete()
	saved = SaveStore.defaults()
	provider = MockPurchaseBackend.new(SaveStore.new(ACCOUNT))
	provider.delay_frames = 0
	service = PurchaseService.new(store, func() -> Dictionary: return saved, func(data: Dictionary) -> void: saved = data, provider)

func after_each() -> void:
	store.delete()
	SaveStore.new(ACCOUNT).delete()
	service = null
	provider = null

func test_catalog_value_ladder_and_ten_real_room_milestones() -> void:
	assert_eq(service.getOfferings().products.size(), 12)
	assert_eq(CommerceCatalog.RULES.milestones.size(), 10)
	var gems := 0
	for milestone in CommerceCatalog.RULES.milestones:
		assert_true(ProfileState.valid_stage(milestone.stage))
		gems += int(milestone.gems)
	assert_eq(gems, 1000)
	assert_eq(CommerceCatalog.product("all_heroes").usd_cents, 1199)

func test_normal_save_cannot_accept_a_mock_provider() -> void:
	var normal := PurchaseService.new(SaveStore.new("user://commerce-normal-guard.json"), func() -> Dictionary: return saved, func(data: Dictionary) -> void: saved = data, provider)
	assert_false(normal.is_mock())
	assert_eq(normal.getOfferings().products, [])
	assert_false((await normal.purchaseProduct("remove_ads")).ok)
	assert_false((await normal.restorePurchases()).ok)
	assert_false(FileAccess.file_exists("user://commerce-normal-guard.json"))
	store.path = SaveStore.DEFAULT_PATH
	assert_false(store.write_data(saved))
	store.path = CommerceMockSaveStore.MOCK_PATH

func test_cancel_failed_and_pending_do_not_grant_or_create_receipts() -> void:
	for status in ["cancelled", "failed", "pending"]:
		provider.next_outcome = status
		var result := await service.purchaseProduct("gems_120")
		assert_false(result.ok)
		assert_eq(result.reason, status)
		assert_eq(saved.equipment.gems, 0)
		assert_true(provider.pending_receipts().is_empty())
	assert_false((await service.purchaseProduct("unknown")).ok)

func test_currency_purchase_reload_duplicate_receipt_and_restore() -> void:
	var result := await service.purchaseProduct("gems_120")
	assert_true(result.ok)
	assert_eq(saved.equipment.gems, 120)
	var receipt := provider.customer_info()
	receipt.merge({"transaction_id": result.receipt.transaction_id, "product_id": "gems_120"})
	assert_true(service._deliver(receipt).ok)
	assert_eq(saved.equipment.gems, 120)
	saved = store.read()
	assert_true(service.init().ok)
	assert_true((await service.restorePurchases()).ok)
	assert_eq(saved.equipment.gems, 120)
	assert_eq(saved.profile.commerce.transactions.size(), 1)
	assert_true((await service.purchaseProduct("gems_120")).ok)
	assert_eq(saved.equipment.gems, 240)

func test_wallet_write_failure_keeps_receipt_pending_until_recovery() -> void:
	store.simulate_crash_during_write = true
	var result := await service.purchaseProduct("gems_360")
	assert_false(result.ok)
	assert_eq(result.reason, "save_failed")
	assert_eq(saved.equipment.gems, 0)
	assert_eq(provider.pending_receipts().size(), 1)
	assert_eq((await service.purchaseProduct("gems_360")).reason, "pending_delivery")
	store.simulate_crash_during_write = false
	provider = MockPurchaseBackend.new(SaveStore.new(ACCOUNT))
	service = PurchaseService.new(store, func() -> Dictionary: return saved, func(data: Dictionary) -> void: saved = data, provider)
	assert_true(service.init().ok)
	assert_eq(saved.equipment.gems, 360)
	assert_true(provider.pending_receipts().is_empty())
	assert_true(service.init().ok)
	assert_eq(saved.equipment.gems, 360)

func test_acknowledgement_failure_replays_the_same_receipt_without_double_credit() -> void:
	var receipt := await provider.purchaseProduct("gems_120")
	provider.account_store.simulate_crash_during_write = true
	var delivery := service._deliver(receipt)
	assert_true(delivery.ok)
	assert_false(delivery.acknowledged)
	assert_eq(saved.equipment.gems, 120)
	assert_eq(provider.pending_receipts().size(), 1)
	provider.account_store.simulate_crash_during_write = false
	saved = store.read()
	assert_true(service.init().ok)
	assert_eq(saved.equipment.gems, 120)
	assert_true(provider.pending_receipts().is_empty())

func test_corrupt_provider_journal_neither_revokes_rights_nor_overwrites_evidence() -> void:
	assert_true((await service.purchaseProduct("remove_ads")).ok)
	for path in [provider.account_store.path, provider.account_store.backup_path()]:
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string("{ interrupted receipt")
		file.close()
	var fingerprint := FileAccess.get_sha256(provider.account_store.path)
	assert_false(service.init().ok)
	assert_false((await service.restorePurchases()).ok)
	assert_true(service.getEntitlements().ad_free)
	assert_false((await service.purchaseProduct("gems_120")).ok)
	assert_eq(saved.equipment.gems, 0)
	assert_eq(FileAccess.get_sha256(provider.account_store.path), fingerprint)

func test_parseable_corrupt_provider_journal_preserves_rights_and_receipt_evidence() -> void:
	assert_true((await service.purchaseProduct("remove_ads")).ok)
	var original := FileAccess.get_file_as_string(provider.account_store.path)
	var malformed: Array = [{}, {"profile": []}, {"profile": {"commerce": {}}}, {"profile": {"commerce": {"mock_receipts": []}}}]
	for invalid_receipt in [{"product_id": "unknown", "acknowledged": true}, {"product_id": "remove_ads", "acknowledged": "yes"}, {"product_id": "remove_ads"}, 123]:
		malformed.append({"profile": {"commerce": {"mock_receipts": {"mock:broken": invalid_receipt}}}})
	for raw in malformed:
		var file := FileAccess.open(provider.account_store.path, FileAccess.WRITE)
		file.store_string(JSON.stringify(raw))
		file.close()
		var fingerprint := FileAccess.get_sha256(provider.account_store.path)
		assert_false(service.init().ok)
		assert_false((await service.restorePurchases()).ok)
		assert_true(service.getEntitlements().ad_free)
		assert_false((await service.purchaseProduct("gems_120")).ok)
		assert_eq(saved.equipment.gems, 0)
		assert_eq(FileAccess.get_sha256(provider.account_store.path), fingerprint)
		# Recover the exact provider account; no duplicate currency or ownership grant.
		file = FileAccess.open(provider.account_store.path, FileAccess.WRITE)
		file.store_string(original)
		file.close()
		assert_true(service.init().ok)
		assert_true(service.getEntitlements().ad_free)

func test_provider_write_failure_and_full_wallet_do_not_lose_awards() -> void:
	provider.account_store.simulate_crash_during_write = true
	assert_eq((await service.purchaseProduct("gems_120")).reason, "provider_save_failed")
	assert_eq(saved.equipment.gems, 0)
	provider.account_store.simulate_crash_during_write = false
	saved.equipment.gems = EquipmentInventory.LIMIT - 50
	assert_eq((await service.purchaseProduct("gems_120")).reason, "wallet_full")
	assert_eq(saved.equipment.gems, EquipmentInventory.LIMIT - 50)
	saved.equipment.gems -= 100
	assert_true(service.init().ok)
	assert_eq(saved.equipment.gems, EquipmentInventory.LIMIT - 30)

func test_provider_valid_backup_recovers_without_replaying_currency() -> void:
	assert_true((await service.purchaseProduct("gems_120")).ok)
	assert_true((await service.purchaseProduct("remove_ads")).ok)
	assert_eq(DirAccess.copy_absolute(provider.account_store.path, provider.account_store.backup_path()), OK)
	var file := FileAccess.open(provider.account_store.path, FileAccess.WRITE)
	file.store_string("{ interrupted")
	file.close()
	assert_true(service.init().ok)
	assert_true(service.getEntitlements().ad_free)
	assert_eq(saved.equipment.gems, 120)
	assert_true((await service.purchaseProduct("gems_120")).ok)
	assert_eq(saved.equipment.gems, 240)
	assert_eq(saved.profile.commerce.transactions.size(), 3)

func test_starter_requires_victory_and_never_regrants_after_restore() -> void:
	assert_eq((await service.purchaseProduct("starter_pack")).reason, "not_eligible")
	saved.profile.journey.seen_stages.append("1-1")
	assert_true((await service.purchaseProduct("starter_pack")).ok)
	assert_eq(saved.equipment.coins, 650)
	assert_eq(saved.equipment.gems, 120)
	assert_eq(saved.equipment.owned.leaf_compass, 1)
	assert_true(service.getEntitlements().starter_pack_claimed)
	assert_eq((await service.purchaseProduct("starter_pack")).reason, "already_owned")
	assert_true((await service.restorePurchases()).ok)
	assert_eq(saved.equipment.coins, 650)
	assert_eq(saved.equipment.gems, 120)
	# A restored non-consumable receipt never reproduces spent starter/currency rewards.
	saved = SaveStore.defaults()
	assert_true((await service.restorePurchases()).ok)
	assert_true(service.getEntitlements().starter_pack_claimed)
	assert_eq(saved.equipment.gems, 0)
	assert_eq(saved.equipment.coins, 250)
	assert_eq((await service.purchaseProduct("starter_pack")).reason, "already_owned")

func test_late_fund_purchase_and_future_clear_grant_each_milestone_once() -> void:
	saved.profile.journey.seen_stages = ["1-1", "1-3", "1-6"]
	saved.equipment.owned.oathplate = 5
	var result := await service.purchaseProduct("growth_fund")
	assert_true(result.ok)
	assert_true(service.getEntitlements().unlocked_characters.has("dawn_knight"))
	assert_eq(saved.equipment.gems, 180)
	assert_eq(saved.equipment.owned.oathplate, 5)
	assert_eq(saved.equipment.shards, 8)
	assert_eq(result.fund_rewards.size(), 3)
	saved.profile.journey.seen_stages.append("2-3")
	assert_true(service.init().ok)
	assert_eq(saved.equipment.gems, 260)
	assert_true((await service.restorePurchases()).ok)
	assert_eq(saved.equipment.gems, 260)
	assert_eq(saved.profile.growth_fund_milestones.size(), 4)

func test_restore_error_retains_rights_and_verified_empty_revokes_only_store() -> void:
	saved.profile.ownership.earned = ["moon_sage"]
	assert_true((await service.purchaseProduct("remove_ads")).ok)
	provider.next_outcome = "failed"
	assert_false((await service.restorePurchases()).ok)
	assert_true(service.getEntitlements().ad_free)
	provider.account_store.delete()
	assert_true((await service.restorePurchases()).ok)
	assert_false(service.getEntitlements().ad_free)
	assert_true(service.getEntitlements().unlocked_characters.has("moon_sage"))

func test_owned_heroes_are_not_sold_twice_and_bundle_is_complete() -> void:
	saved.profile.ownership.earned = ["moon_sage"]
	assert_eq((await service.purchaseProduct("hero_moon_sage")).reason, "already_owned")
	assert_true((await service.purchaseProduct("hero_shield_warden")).ok)
	assert_true(service.getEntitlements().unlocked_characters.has("shield_warden"))
	assert_true((await service.purchaseProduct("all_heroes")).ok)
	assert_eq(service.getEntitlements().unlocked_characters.size(), 6)
	assert_eq((await service.purchaseProduct("all_heroes")).reason, "already_owned")

func test_receipt_missing_matching_entitlement_or_conflicting_id_is_rejected() -> void:
	var receipt := provider.customer_info()
	receipt.merge({"transaction_id": "wrong", "product_id": "remove_ads"})
	assert_false(service._deliver(receipt).ok)
	assert_false(service.getEntitlements().ad_free)
	var result := await service.purchaseProduct("gems_120")
	receipt.merge({"transaction_id": result.receipt.transaction_id, "product_id": "gems_360"}, true)
	assert_false(service._deliver(receipt).ok)
	assert_eq(saved.equipment.gems, 120)

func _delayed_purchase() -> void:
	await service.purchaseProduct("gems_120")

func test_purchase_events_distinguish_mock_and_emit_success_only_after_first_commit() -> void:
	var events: Array = []
	service.analytics_event.connect(func(name: StringName, properties: Dictionary) -> void: events.append({"name": name, "properties": properties}))
	service.recordProductView("gems_120")
	provider.next_outcome = "cancelled"
	await service.purchaseProduct("gems_120")
	assert_eq(events.size(), 1)
	var result := await service.purchaseProduct("gems_120")
	assert_eq(events.size(), 2)
	assert_eq(events[0].name, &"iap_view")
	assert_eq(events[1].name, &"iap_purchase_success")
	assert_eq(events[1].properties, {"product_id": "gems_120", "mock": true})
	var receipt := provider.customer_info()
	receipt.merge({"transaction_id": result.receipt.transaction_id, "product_id": "gems_120"})
	service._deliver(receipt)
	await service.restorePurchases()
	assert_eq(events.size(), 2)

func test_overlapping_calls_are_rejected_until_purchase_finishes() -> void:
	provider.delay_frames = 4
	_delayed_purchase.call_deferred()
	await wait_frames(2)
	assert_true(service.is_busy())
	assert_eq((await service.purchaseProduct("gems_120")).reason, "busy")
	assert_eq((await service.restorePurchases()).reason, "busy")
	await wait_frames(6)
	assert_eq(saved.equipment.gems, 120)
	assert_false(service.is_busy())


func test_replayed_mock_receipt_and_restore_cannot_undo_a_committed_forge() -> void:
	saved.equipment.forge.position = 9
	var purchase := await service.purchaseProduct("gems_120")
	assert_true(purchase.ok)
	var receipt := provider.customer_info()
	receipt.merge({"transaction_id": purchase.receipt.transaction_id, "product_id": "gems_120"})
	var tx := SaveService.new(store).commit(saved, ForgeExchange.transact.bind("forge_chest_1"))
	assert_eq(tx.epic_hits, 1)
	saved = tx.saved
	var after: Dictionary = saved.equipment.duplicate(true)
	assert_eq(after.gems, 80)
	assert_eq(ForgeExchange.pulls_to_pity(after), 10)
	assert_true(service._deliver(receipt).get("duplicate", false))
	assert_true((await service.restorePurchases()).ok)
	assert_eq(store.read().equipment, after)
	assert_eq(saved.equipment, after)
