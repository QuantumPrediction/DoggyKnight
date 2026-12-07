class_name CommerceState
extends RefCounted

static func defaults() -> Dictionary:
	return {"starter_offer_seen": false, "completed_play_seconds": 0, "transactions": {}, "last_receipt": {}, "mock_receipts": {}}

static func sanitize(raw: Variant) -> Dictionary:
	var out := defaults()
	if not raw is Dictionary:
		return out
	out.starter_offer_seen = ProfileState.flag(raw.get("starter_offer_seen", false))
	out.completed_play_seconds = ProfileState.number(raw.get("completed_play_seconds", 0), CommerceCatalog.RULES.starter_offer_min_seconds)
	var transactions: Variant = raw.get("transactions", {})
	if transactions is Dictionary:
		for id in transactions:
			if valid_transaction_id(id) and transactions[id] is String and not CommerceCatalog.product(transactions[id]).is_empty():
				out.transactions[id] = transactions[id]
	var receipts: Variant = raw.get("mock_receipts", {})
	if receipts is Dictionary:
		for id in receipts:
			var receipt: Variant = receipts[id]
			if valid_transaction_id(id) and receipt is Dictionary and not CommerceCatalog.product(str(receipt.get("product_id", ""))).is_empty():
				out.mock_receipts[id] = {"product_id": str(receipt.product_id), "acknowledged": ProfileState.flag(receipt.get("acknowledged", false))}
	var last: Variant = raw.get("last_receipt", {})
	if last is Dictionary and out.transactions.has(last.get("transaction_id", "")):
		out.last_receipt = {"transaction_id": str(last.transaction_id), "product_id": out.transactions[last.transaction_id], "coins": ProfileState.number(last.get("coins", 0)), "gems": ProfileState.number(last.get("gems", 0)), "shards": ProfileState.number(last.get("shards", 0)), "item": str(last.get("item", "")) if not EquipmentInventory.item(str(last.get("item", ""))).is_empty() else ""}
	return out

static func valid_transaction_id(value: Variant) -> bool:
	return value is String and value.length() > 0 and value.length() <= 128 and not value.contains("\n")
