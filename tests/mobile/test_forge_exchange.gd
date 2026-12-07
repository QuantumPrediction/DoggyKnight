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
