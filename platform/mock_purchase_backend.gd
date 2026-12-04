class_name MockPurchaseBackend
extends RefCounted
## Local simulated receipts, never a validator for Apple/Google purchases.
var account_store: SaveStore
var next_outcome: String = "verified"
var delay_frames: int = 1

func _init(journal: SaveStore = null) -> void:
	account_store = journal if journal != null else SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH)

func getOfferings() -> Dictionary:
	var offers: Array[Dictionary] = []
	for product in CommerceCatalog.RULES.products:
		offers.append({"id": product.id, "localized_price": "US$%.2f" % (float(product.usd_cents) / 100.0), "mock": true})
	return {"status": "available", "products": offers, "mock": true}

func customer_info() -> Dictionary:
	var loaded := _account()
	if not loaded.ok:
		return {"status": "failed", "mock": true}
	var account: Dictionary = loaded.saved
	var ent := {"ad_free": false, "growth_fund_owned": false, "all_heroes": false, "starter_pack_owned": false, "characters": [], "verified_at": int(Time.get_unix_time_from_system())}
	for receipt in account.profile.commerce.mock_receipts.values():
		var product := CommerceCatalog.product(receipt.product_id)
		match product.kind:
			"ad_free": ent.ad_free = true
			"fund": ent.growth_fund_owned = true
			"bundle": ent.all_heroes = true
			"starter": ent.starter_pack_owned = true
			"hero":
				if not ent.characters.has(product.character):
					ent.characters.append(product.character)
	return {"status": "verified", "entitlements": ent, "mock": true}

func pending_receipts() -> Array[Dictionary]:
	var receipts: Array[Dictionary] = []
	var loaded := _account()
	if not loaded.ok:
		return receipts
	var account: Dictionary = loaded.saved
	for id in account.profile.commerce.mock_receipts:
		var receipt: Dictionary = account.profile.commerce.mock_receipts[id]
		if not receipt.acknowledged:
			var result := customer_info()
			result.merge({"transaction_id": id, "product_id": receipt.product_id})
			receipts.append(result)
	return receipts

func purchaseProduct(product_id: String) -> Dictionary:
	var outcome := next_outcome
	next_outcome = "verified"
	for frame in delay_frames:
		await (Engine.get_main_loop() as SceneTree).process_frame
	if outcome != "verified":
		return {"status": outcome, "mock": true}
	var product := CommerceCatalog.product(product_id)
	if product.is_empty():
		return {"status": "invalid_product", "mock": true}
	var loaded := _account()
	if not loaded.ok:
		return {"status": "failed", "mock": true}
	var account: Dictionary = loaded.saved
	if product.kind != "currency":
		for old in account.profile.commerce.mock_receipts.values():
			if old.product_id == product_id:
				return {"status": "already_owned", "mock": true}
	var id := "mock:" + Crypto.new().generate_random_bytes(16).hex_encode()
	account.profile.commerce.mock_receipts[id] = {"product_id": product_id, "acknowledged": false}
	if not account_store.write_data(account):
		return {"status": "provider_save_failed", "mock": true}
	var result := customer_info()
	result.merge({"transaction_id": id, "product_id": product_id})
	return result

func restorePurchases() -> Dictionary:
	var outcome := next_outcome
	next_outcome = "verified"
	for frame in delay_frames:
		await (Engine.get_main_loop() as SceneTree).process_frame
	return customer_info() if outcome == "verified" else {"status": outcome, "mock": true}

func acknowledge(id: String) -> bool:
	var loaded := _account()
	if not loaded.ok:
		return false
	var account: Dictionary = loaded.saved
	if not account.profile.commerce.mock_receipts.has(id):
		return false
	account.profile.commerce.mock_receipts[id].acknowledged = true
	return account_store.write_data(account)

func _account() -> Dictionary:
	var read := account_store.read()
	if read.is_empty() and (FileAccess.file_exists(account_store.path) or FileAccess.file_exists(account_store.backup_path())):
		return {"ok": false}
	if not read.is_empty():
		# read() sanitizes ordinary progress. Validate the provider's raw receipt
		# journal first so parseable damage cannot masquerade as an empty account.
		var raw: Variant = SaveStore._read_raw(account_store.path)
		if not raw is Dictionary:
			raw = SaveStore._read_raw(account_store.backup_path())
		if not _valid_journal(raw):
			return {"ok": false}
	return {"ok": true, "saved": SaveStore.sanitize(read)}

static func _valid_journal(raw: Variant) -> bool:
	if not raw is Dictionary or not raw.get("profile") is Dictionary:
		return false
	var commerce: Variant = raw.profile.get("commerce")
	if not commerce is Dictionary or not commerce.get("mock_receipts") is Dictionary:
		return false
	for id: Variant in commerce.mock_receipts:
		var receipt: Variant = commerce.mock_receipts[id]
		if not CommerceState.valid_transaction_id(id) or not receipt is Dictionary:
			return false
		if not receipt.get("product_id") is String or CommerceCatalog.product(receipt.product_id).is_empty() or not receipt.get("acknowledged") is bool:
			return false
	return true
