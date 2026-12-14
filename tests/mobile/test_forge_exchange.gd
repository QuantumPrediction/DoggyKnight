extends TestCase
## Validates ForgeExchange gem/hero-shard sinks, deterministic 10-pull pity, wallet limits, and ShopPanel integration.

var shop: ShopPanel
var service: PurchaseService
var store: CommerceMockSaveStore


func before_each() -> void:
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	store = CommerceMockSaveStore.new()
	store.delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()
	service = PurchaseService.new(store, func() -> Dictionary: return {"profile": GameState.profile, "equipment": GameState.equipment}, func(data: Dictionary) -> void:
		GameState.profile = data.profile
		GameState.equipment = data.equipment)


func after_each() -> void:
	if is_instance_valid(shop):
		shop.queue_free()
	shop = null
	store.delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	await wait_frames(2)


func test_ten_pull_forge_chest_breaks_1500_gem_ceiling_with_pity_and_persists() -> void:
	GameState.equipment.gems = 2400
	var snap := {"profile": GameState.profile, "equipment": GameState.equipment}
	var first := ForgeExchange.transact(snap, "forge_chest_10")
	assert_true(first.ok)
	assert_eq(int(snap.equipment.gems), 2040)
	assert_true(int(first.epic_hits) >= 1, "ten-pull always hits at least one epic/pity reward")
	assert_true(int(first.shards) > 0 and int(first.coins) > 0)
	assert_eq(ForgeExchange.pulls_to_pity(snap.equipment), ForgeExchange.PITY_INTERVAL)
	# Spend well past the old 1,500-gem ceiling cleanly (total spent: 1,800 gems across 5 ten-pulls).
	for _i in 4:
		var more := ForgeExchange.transact(snap, "forge_chest_10")
		assert_true(more.ok)
	assert_eq(int(snap.equipment.gems), 600)
	assert_true(int(snap.equipment.shards) > 100)


func test_direct_gem_and_hero_shard_conversions_and_insufficient_balance_guards() -> void:
	GameState.equipment.gems = 90
	GameState.profile.hero_shards = 15
	var snap := {"profile": GameState.profile, "equipment": GameState.equipment}
	var crate := ForgeExchange.transact(snap, "star_iron_crate")
	assert_true(crate.ok)
	assert_eq(int(snap.equipment.gems), 40)
	assert_eq(int(snap.equipment.shards), 18)
	var pouch := ForgeExchange.transact(snap, "royal_coin_pouch")
	assert_true(pouch.ok)
	assert_eq(int(snap.equipment.gems), 0)
	assert_eq(int(snap.equipment.coins), EquipmentInventory.RULES.starting_coins + 600)
	var denied := ForgeExchange.transact(snap, "star_iron_crate")
	assert_false(denied.ok)
	assert_eq(denied.reason, "insufficient_balance")
	var refine := ForgeExchange.transact(snap, "shard_refine")
	assert_true(refine.ok)
	assert_eq(int(snap.profile.hero_shards), 5)
	assert_eq(int(snap.equipment.shards), 26)
	var denied_refine := ForgeExchange.transact(snap, "shard_refine")
	assert_false(denied_refine.ok)
	assert_eq(denied_refine.reason, "insufficient_balance")


func test_shop_currency_tab_executes_forge_exchange_and_updates_wallet() -> void:
	GameState.equipment.gems = 420
	GameState.profile.hero_shards = 20
	shop = ShopPanel.new()
	shop.service = service
	add_child(shop)
	shop.select_group("currency")
	await wait_frames(3)
	var ten_btn := shop.find_child("Forge_forge_chest_10", true, false) as Button
	assert_not_null(ten_btn, "ten-pull forge chest card exists in currency tab")
	ten_btn.pressed.emit()
	await wait_frames(2)
	assert_eq(int(GameState.equipment.gems), 60)
	assert_true(int(GameState.equipment.shards) > 0)
	assert_true(shop._wallet.text.contains("60"))
	assert_false(shop._feedback.text.is_empty())


func _roll(snapshot: Dictionary, id: String = "forge_chest_1") -> Dictionary:
	return SaveService.new(store).commit(snapshot, ForgeExchange.transact.bind(id))


func _clear(snapshot: Dictionary) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	EquipmentInventory.reward_clear(snapshot.equipment, 1, false, false, rng)
	return {"ok": true}


func _funded(position: int = 0) -> Dictionary:
	var data := SaveStore.defaults()
	data.equipment.gems = 800
	data.equipment.forge.position = position
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	data.equipment.forge.rng = str(rng.state)
	return data


func _write_raw(path: String, data: Dictionary) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	assert_not_null(file)
	file.store_string(JSON.stringify(data))
	file.close()


func test_clear_after_ninth_single_cannot_consume_the_guarantee() -> void:
	assert_true(store.write_data(_funded()))
	for i in 9:
		assert_true(_roll(store.read()).ok)
	var ninth := store.read()
	assert_eq(ForgeExchange.pulls_to_pity(ninth.equipment), 1)
	assert_true(SaveService.new(store).commit(ninth, _clear).ok)
	var after := store.read()
	assert_eq(after.equipment.forge, ninth.equipment.forge)
	assert_eq(after.equipment.reward_serial, 1)
	assert_eq(ForgeExchange.pulls_to_pity(after.equipment), 1)
	assert_eq(_roll(after).epic_hits, 1)
	assert_eq(ForgeExchange.pulls_to_pity(store.read().equipment), 10)
	assert_eq(store.read().equipment.gems, 400)


func test_ten_initial_clears_and_interleaved_rewards_preserve_every_draw() -> void:
	var data := _funded()
	for i in 10:
		_clear(data)
	assert_true(store.write_data(data))
	for i in 10:
		var current := store.read()
		assert_eq(ForgeExchange.pulls_to_pity(current.equipment), 10 - i)
		var result := _roll(current)
		assert_true(result.ok)
		if i < 9:
			assert_true(SaveService.new(store).commit(store.read(), _clear).ok)
		else:
			assert_eq(result.epic_hits, 1)
	assert_eq(store.read().equipment.reward_serial, 19)
	assert_eq(store.read().equipment.gems, 400)


func test_v13_preserves_each_displayed_remainder_once_including_backup() -> void:
	for offset in 10:
		store.delete()
		var old := _funded()
		old.version = 13
		old.equipment.erase("forge")
		old.equipment.reward_serial = 100 + offset
		_write_raw(store.backup_path() if offset == 9 else store.path, old)
		var migrated := store.read()
		assert_eq(ForgeExchange.pulls_to_pity(migrated.equipment), 10 - offset)
		assert_eq(migrated.equipment.reward_serial, 100 + offset)
		assert_eq(migrated.equipment.gems, 800)
		assert_true(SaveService.new(store).commit(migrated, _clear).ok)
		var reloaded := CommerceMockSaveStore.new().read()
		assert_eq(reloaded.equipment.forge, migrated.equipment.forge)
		assert_eq(reloaded.equipment.reward_serial, 101 + offset)
		assert_true(_roll(reloaded).ok)
		var final := store.read()
		assert_eq(final.equipment.forge.position, (offset + 1) % 10)
		assert_eq(final.equipment.reward_serial, 101 + offset)
		assert_eq(final.equipment.gems, 760)
	var missing := SaveStore.sanitize({"version": 13, "equipment": {"gems": 40}})
	assert_eq(ForgeExchange.pulls_to_pity(missing.equipment), 10)
	var older := SaveStore.sanitize({"version": 12, "equipment": {"reward_serial": 9}})
	assert_eq(ForgeExchange.pulls_to_pity(older.equipment), 10)


func test_bad_forge_marker_never_resets_position_or_overwrites_original() -> void:
	for broken in [null, {}, {"version": 2, "position": 9, "rng": ""},
			{"version": 1, "position": 9.5, "rng": ""}, {"version": 1, "position": 10, "rng": ""},
			{"version": 1, "position": 9, "rng": "abc"}]:
		var data := _funded()
		data.version = 13
		data.equipment.reward_serial = 9
		data.equipment.forge = broken
		_write_raw(store.path, data)
		var original := FileAccess.get_file_as_string(store.path)
		var saved := store.read()
		assert_eq(ForgeExchange.pulls_to_pity(saved.equipment), 0)
		assert_false(_roll(saved).ok)
		assert_false(store.write_data(saved))
		assert_eq(FileAccess.get_file_as_string(store.path), original)


func test_ten_pack_matches_ten_saved_singles_from_every_offset() -> void:
	for offset in 10:
		var data := _funded(offset)
		var pack := data.duplicate(true)
		var bulk := ForgeExchange.transact(pack, "forge_chest_10")
		assert_true(bulk.ok)
		assert_true(bulk.epic_hits >= 1)
		assert_eq(bulk.pity_hits, 1)
		assert_eq(pack.equipment.gems, 440)
		assert_eq(pack.equipment.forge.position, offset)
		assert_true(store.write_data(data))
		var hits := 0
		for i in 10:
			var single := _roll(store.read())
			assert_true(single.ok)
			hits += int(single.epic_hits)
			assert_eq(single.pity_hits, int(i == 9 - offset))
			if i == 9 - offset:
				assert_eq(single.epic_hits, 1, "guarantee must be on the exact promised draw")
		var wallet: Dictionary = store.read().equipment
		assert_eq(wallet.gems, 400)
		assert_eq(hits, bulk.epic_hits)
		for key in ["forge", "coins", "shards", "owned", "elements", "reward_serial"]:
			assert_eq(wallet[key], pack.equipment[key], key)


func test_non_chest_exchanges_and_rejected_transactions_do_not_spend_pity() -> void:
	var data := _funded(9)
	data.profile.hero_shards = 10
	var original: Dictionary = data.equipment.forge.duplicate(true)
	for id in ["star_iron_crate", "royal_coin_pouch", "shard_refine"]:
		assert_true(ForgeExchange.transact(data, id).ok)
		assert_eq(data.equipment.forge, original)
	for field in ["gems", "coins", "shards"]:
		var denied := data.duplicate(true)
		denied.equipment[field] = 39 if field == "gems" else EquipmentInventory.LIMIT
		for offer in ["forge_chest_1", "forge_chest_10"]:
			var before := denied.duplicate(true)
			var tx := ForgeExchange.transact(denied, offer)
			assert_eq(tx.reason, "insufficient_balance" if field == "gems" else "wallet_full")
			assert_eq(denied, before)


func test_full_collection_guarantee_converts_once_without_losing_items() -> void:
	var data := _funded(9)
	for item in EquipmentInventory.RULES.items:
		if item.quality == "epic":
			data.equipment.owned[item.id] = 2
	assert_true(store.write_data(data))
	var original := store.read()
	var tx := _roll(original)
	assert_eq(tx.epic_hits, 1)
	assert_eq(tx.items, [])
	var after := store.read()
	assert_eq(after.equipment.owned, original.equipment.owned)
	assert_eq(after.equipment.shards, original.equipment.shards + 35)
	assert_eq(after.equipment.coins, original.equipment.coins + 250)
	assert_eq(after.equipment.gems, 760)
	assert_eq(ForgeExchange.pulls_to_pity(after.equipment), 10)


func test_interrupted_migration_and_ten_pack_preserve_last_committed_wallet() -> void:
	for id in ["forge_chest_1", "forge_chest_10"]:
		var old := _funded()
		old.version = 13
		old.equipment.erase("forge")
		old.equipment.reward_serial = 29
		_write_raw(store.path, old)
		var original := FileAccess.get_file_as_string(store.path)
		var current := store.read()
		store.simulate_crash_during_write = true
		var failed := _roll(current, id)
		assert_eq(failed.reason, "save_failed")
		assert_false(failed.has("saved"))
		assert_eq(FileAccess.get_file_as_string(store.path), original)
		store.simulate_crash_during_write = false
		assert_eq(store.read(), current)
		assert_false(FileAccess.file_exists(store.temp_path()))
		var retry := _roll(store.read(), id)
		assert_true(retry.epic_hits >= 1)
		var saved := store.read()
		assert_eq(saved.equipment.gems, 800 - int(ForgeExchange.offer(id).cost))
		assert_eq(saved.equipment.forge.position, 0 if id == "forge_chest_1" else 9)
		assert_eq(saved.equipment.reward_serial, 29)
		assert_eq(saved.equipment, retry.saved.equipment)


func test_failed_shop_write_retries_once_and_ignores_retired_card() -> void:
	GameState.equipment = _funded(9).equipment
	shop = ShopPanel.new()
	shop.service = service
	add_child(shop)
	shop.select_group("currency")
	var single := shop.find_child("Forge_forge_chest_1", true, false) as Button
	var ten := shop.find_child("Forge_forge_chest_10", true, false) as Button
	store.simulate_crash_during_write = true
	single.pressed.emit()
	assert_eq(shop._feedback.text, tr("UI_FORGE_SAVE_FAILED"))
	assert_true(shop._last_forge_reveal.is_empty())
	assert_eq(GameState.equipment.gems, 800)
	assert_eq(ForgeExchange.pulls_to_pity(GameState.equipment), 1)
	store.simulate_crash_during_write = false
	single.pressed.emit()
	single.pressed.emit()
	ten.pressed.emit()
	assert_eq(shop._last_forge_reveal.epic_hits, 1)
	assert_eq(GameState.equipment.gems, 760)
	assert_eq(store.read().equipment.gems, 760)
	assert_eq(ForgeExchange.pulls_to_pity(GameState.equipment), 10)
	var next := shop.find_child("Forge_forge_chest_1", true, false) as Button
	next.pressed.emit()
	assert_eq(store.read().equipment.gems, 720)


func test_missing_shop_store_never_spends_in_memory_only() -> void:
	GameState.equipment = _funded(9).equipment
	shop = ShopPanel.new()
	shop.service = service
	add_child(shop)
	shop.select_group("currency")
	service.store = null
	shop._redeem_forge("forge_chest_1")
	assert_true(shop._last_forge_reveal.is_empty())
	assert_eq(GameState.equipment.gems, 800)
	assert_eq(ForgeExchange.pulls_to_pity(GameState.equipment), 1)


func test_base_rate_uses_independent_rolls_and_early_epics_do_not_reset() -> void:
	assert_almost_eq(ForgeExchange.BASE_EPIC_RATE, 0.20)
	var data := _funded()
	var rng := RandomNumberGenerator.new()
	var early := 0
	for sample in 512:
		rng.seed = sample
		var offset := sample % 9
		data.equipment.forge.position = offset
		data.equipment.forge.rng = str(rng.state)
		data.equipment.gems = 40
		var expected := int(rng.randf() < 0.20)
		var result := ForgeExchange.transact(data, "forge_chest_1")
		assert_eq(result.epic_hits, expected)
		assert_eq(result.pity_hits, 0)
		assert_eq(ForgeExchange.pulls_to_pity(data.equipment), 9 - offset)
		early += expected
	assert_true(early > 0 and early < 512, "exercise both outcomes outside the guaranteed slot")


func test_only_an_actual_guarantee_gets_the_pity_label() -> void:
	GameState.equipment = _funded().equipment
	shop = ShopPanel.new()
	shop.service = service
	add_child(shop)
	shop.select_group("currency")
	for guaranteed in [false, true]:
		shop._last_forge_reveal = {"epic_hits": 1, "pity_hits": int(guaranteed)}
		shop.render()
		var card := shop.find_child("ForgeLootReveal", true, false)
		var found := false
		for label: Label in card.find_children("*", "Label", true, false):
			if label.text == tr("UI_FORGE_REVEAL_PITY"):
				found = true
		assert_eq(found, guaranteed)
