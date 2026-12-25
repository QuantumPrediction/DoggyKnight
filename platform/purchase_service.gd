class_name PurchaseService
extends RefCounted
## Game-facing API. Phase 4 supplies the native bridge; ordinary saves fail closed today.
signal analytics_event(event_name: StringName, properties: Dictionary)
var store: SaveStore
var snapshot: Callable
var adopt: Callable
var backend: MockPurchaseBackend
var _busy := false

func _allows_mock_save() -> bool:
	return (not EntitlementResolver.offline_ios() and store is CommerceMockSaveStore
			and store.path == CommerceMockSaveStore.MOCK_PATH)

func _init(save: SaveStore, read_snapshot: Callable, adopt_snapshot: Callable, provider: MockPurchaseBackend = null) -> void:
	store = save
	snapshot = read_snapshot
	adopt = adopt_snapshot
	# Both the type AND fixed namespace must match. No mock override for a normal save.
	if _allows_mock_save():
		backend = provider if provider != null else MockPurchaseBackend.new()

func is_mock() -> bool:
	return backend != null and _allows_mock_save()

func is_busy() -> bool:
	return _busy

func getOfferings() -> Dictionary:
	return backend.getOfferings() if is_mock() else {"status": "unavailable", "products": [], "mock": false}

func recordProductView(product_id: String) -> void:
	if not CommerceCatalog.product(product_id).is_empty():
		analytics_event.emit(&"iap_view", {"product_id": product_id, "mock": is_mock()})

func getEntitlements() -> Dictionary:
	if not snapshot.is_valid():
		return EntitlementResolver.resolve(ProfileState.defaults())
	return EntitlementResolver.resolve(snapshot.call().profile)

func init() -> Dictionary:
	if _busy:
		return {"ok": false, "reason": "busy"}
	if not is_mock():
		return {"ok": false, "reason": "unavailable"}
	_busy = true
	var delivered := 0
	for receipt in backend.pending_receipts():
		var result := _deliver(receipt)
		if not result.get("ok", false):
			_busy = false
			return result
		delivered += int(not result.get("duplicate", false))
	var result := _reconcile(backend.customer_info())
	result["delivered"] = delivered
	_busy = false
	return result

func purchaseProduct(product_id: String) -> Dictionary:
	if _busy:
		return {"ok": false, "reason": "busy"}
	if not is_mock() or not snapshot.is_valid():
		return {"ok": false, "reason": "unavailable"}
	var entry := CommerceCatalog.product(product_id)
	if entry.is_empty():
		return {"ok": false, "reason": "invalid_product"}
	var current: Dictionary = snapshot.call()
	if CommerceCatalog.owned(current.profile, entry):
		return {"ok": false, "reason": "already_owned"}
	if entry.kind == "starter" and not CommerceCatalog.starter_eligible(current.profile):
		return {"ok": false, "reason": "not_eligible"}
	if not backend.pending_receipts().is_empty():
		return {"ok": false, "reason": "pending_delivery"}
	_busy = true
	var receipt := await backend.purchaseProduct(product_id)
	var result: Dictionary
	if str(receipt.get("status", "")) == "verified":
		result = _deliver(receipt) if receipt.get("product_id", "") == product_id else {"ok": false, "reason": "invalid_receipt"}
	else:
		result = {"ok": false, "reason": str(receipt.get("status", "failed"))}
	_busy = false
	return result

func restorePurchases() -> Dictionary:
	if _busy:
		return {"ok": false, "reason": "busy"}
	if not is_mock():
		return {"ok": false, "reason": "unavailable"}
	_busy = true
	var result := _reconcile(await backend.restorePurchases())
	_busy = false
	return result

func _deliver(receipt: Dictionary) -> Dictionary:
	if not snapshot.is_valid() or not adopt.is_valid() or not ProfileState.flag(receipt.get("mock", false)) or not is_mock():
		return {"ok": false, "reason": "unavailable"}
	var result := SaveService.new(store).commit(snapshot.call(), func(candidate: Dictionary) -> Dictionary:
		return PurchaseGrants.apply(candidate, receipt))
	if result.get("ok", false):
		adopt.call(result.saved)
		result.erase("saved")
		result["acknowledged"] = backend.acknowledge(str(receipt.transaction_id))
		if not result.get("duplicate", false):
			analytics_event.emit(&"iap_purchase_success", {"product_id": str(receipt.product_id), "mock": true})
	return result

func _reconcile(info: Dictionary) -> Dictionary:
	# Recheck the save after a pending restore before applying any rights.
	if not is_mock():
		return {"ok": false, "reason": "unavailable"}
	if str(info.get("status", "")) != "verified" or not snapshot.is_valid() or not adopt.is_valid():
		return {"ok": false, "reason": str(info.get("status", "failed"))}
	var result := SaveService.new(store).commit(snapshot.call(), func(candidate: Dictionary) -> Dictionary:
		if not EntitlementResolver.reconcile(candidate.profile, info):
			return {"ok": false, "reason": "invalid_receipt"}
		# Restore rights and earned fund milestones, never currency/starter consumables.
		return PurchaseGrants.grant_growth(candidate))
	if result.get("ok", false):
		adopt.call(result.saved)
		var rights: Dictionary = result.saved.profile.store
		result["restored"] = rights.ad_free or rights.growth_fund_owned or rights.all_heroes or not rights.characters.is_empty() or rights.starter_pack_owned
		result.erase("saved")
	return result
