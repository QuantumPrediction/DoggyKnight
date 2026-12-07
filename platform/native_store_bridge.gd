class_name NativeStoreBridge
extends RefCounted
## Native Godot 4 Android (Google Play Billing) + iOS (StoreKit / InAppStore) adapter contract.
## Strictly fail-closed (LIVE_BILLING_ENABLED = false) until owner authorizes live store launch
## and configures real Play Console / App Store Connect product IDs & server receipt verification.

const LIVE_BILLING_ENABLED: bool = false
const BUNDLE_PREFIX := "com.quantumprediction.doggyknight."

## Canonical 1-to-1 store SKU mapping matching CommerceCatalog.RULES.products.
const SKU_MAP := {
	"starter_pack": BUNDLE_PREFIX + "starter_pack",
	"remove_ads": BUNDLE_PREFIX + "remove_ads",
	"hero_moon_sage": BUNDLE_PREFIX + "hero_moon_sage",
	"hero_forest_ranger": BUNDLE_PREFIX + "hero_forest_ranger",
	"hero_shield_warden": BUNDLE_PREFIX + "hero_shield_warden",
	"hero_storm_weaver": BUNDLE_PREFIX + "hero_storm_weaver",
	"all_heroes": BUNDLE_PREFIX + "all_heroes",
	"growth_fund": BUNDLE_PREFIX + "growth_fund",
	"gems_120": BUNDLE_PREFIX + "gems_120",
	"gems_360": BUNDLE_PREFIX + "gems_360",
	"gems_800": BUNDLE_PREFIX + "gems_800",
	"gems_1800": BUNDLE_PREFIX + "gems_1800",
}

const ANDROID_SINGLETON := "GodotGooglePlayBilling"
const IOS_SINGLETON := "InAppStore"


static func sku_for(product_id: String) -> String:
	return str(SKU_MAP.get(product_id, ""))


static func product_id_for_sku(sku: String) -> String:
	for id: String in SKU_MAP.keys():
		if str(SKU_MAP[id]) == sku:
			return id
	return ""


static func catalog_sku_gaps() -> Array[String]:
	var missing: Array[String] = []
	for entry in CommerceCatalog.RULES.products:
		var id := str(entry.get("id", ""))
		if not SKU_MAP.has(id):
			missing.append(id)
	return missing


static func detect_native_plugin() -> String:
	if Engine.has_singleton(ANDROID_SINGLETON):
		return ANDROID_SINGLETON
	if Engine.has_singleton(IOS_SINGLETON):
		return IOS_SINGLETON
	return ""


static func is_live_ready() -> bool:
	return LIVE_BILLING_ENABLED and not detect_native_plugin().is_empty() and catalog_sku_gaps().is_empty()


static func readiness_report() -> Dictionary:
	return {
		"live_enabled": LIVE_BILLING_ENABLED,
		"platform": OS.get_name(),
		"native_plugin": detect_native_plugin(),
		"sku_count": SKU_MAP.size(),
		"missing_skus": catalog_sku_gaps(),
		"ready": is_live_ready(),
	}


static func normalize_native_offer(sku: String, localized_price: String, currency_code: String = "") -> Dictionary:
	var product_id := product_id_for_sku(sku)
	if product_id.is_empty():
		return {}
	return {
		"id": product_id,
		"sku": sku,
		"localized_price": localized_price,
		"currency_code": currency_code,
		"mock": false,
	}


func query_offerings() -> Dictionary:
	if not is_live_ready():
		return {"status": "unavailable", "products": [], "mock": false}
	return {"status": "unavailable", "products": [], "mock": false}
