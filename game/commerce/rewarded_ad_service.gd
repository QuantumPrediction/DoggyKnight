class_name RewardedAdService
extends RefCounted
## Opt-in rewarded-ad placement controller with Ad-Free VIP instant-claim synergy.
## - Never shows forced interstitials or banners.
## - Permanent Ad-Free owners (EntitlementResolver.resolve(profile).ad_free) claim capped
##   rewarded perks instantaneously with zero video wait.
## - Non-Ad-Free players only see opt-in placements when PlatformAds is enabled & available.
## - Daily usage counts persist in user://rewarded_ads.cfg without altering v13 save schema.

const PLACEMENT_REVIVE: StringName = &"revive"
const PLACEMENT_DOUBLE_VICTORY: StringName = &"double_victory"
const PLACEMENT_DAILY_SUPPLY: StringName = &"daily_supply"

const DAILY_CAPS := {
	PLACEMENT_DOUBLE_VICTORY: 3,
	PLACEMENT_DAILY_SUPPLY: 2,
}
const DAILY_SUPPLY_GEMS: int = 15
const STATE_PATH := "user://rewarded_ads.cfg"


static func today_key() -> String:
	var d := Time.get_date_dict_from_system(true)
	return "%04d-%02d-%02d" % [int(d.year), int(d.month), int(d.day)]


static func is_ad_free(profile: Dictionary) -> bool:
	return bool(EntitlementResolver.resolve(profile).get("ad_free", false))


static func used_today(placement: StringName, path: String = STATE_PATH, day_override: String = "") -> int:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return 0
	var day := day_override if not day_override.is_empty() else today_key()
	if str(cfg.get_value("meta", "day", "")) != day:
		return 0
	return maxi(0, int(cfg.get_value("counts", String(placement), 0)))


static func remaining_today(placement: StringName, path: String = STATE_PATH, day_override: String = "") -> int:
	var cap := int(DAILY_CAPS.get(placement, 0))
	return maxi(0, cap - used_today(placement, path, day_override))


static func _record_use(placement: StringName, path: String = STATE_PATH, day_override: String = "") -> int:
	var day := day_override if not day_override.is_empty() else today_key()
	var cfg := ConfigFile.new()
	if cfg.load(path) == OK and str(cfg.get_value("meta", "day", "")) != day:
		cfg = ConfigFile.new()
	cfg.set_value("meta", "day", day)
	var next_count := maxi(0, int(cfg.get_value("counts", String(placement), 0))) + 1
	cfg.set_value("counts", String(placement), next_count)
	cfg.save(path)
	return next_count


static func can_offer(profile: Dictionary, placement: StringName, ads_available: bool = PlatformAds.ENABLED,
		path: String = STATE_PATH, day_override: String = "") -> bool:
	if DAILY_CAPS.has(placement) and remaining_today(placement, path, day_override) <= 0:
		return false
	return not EntitlementResolver.offline_ios() and (is_ad_free(profile) or ads_available)


static func can_offer_daily_supply(profile: Dictionary, ads_available: bool = PlatformAds.ENABLED,
		path: String = STATE_PATH, day_override: String = "") -> bool:
	# Show daily supply card when player is Ad-Free VIP (even if remaining=0 so they see Done Today)
	# OR when live rewarded ads are enabled.
	return not EntitlementResolver.offline_ios() and (is_ad_free(profile) or ads_available)


static func claim_daily_supply(snapshot: Dictionary, ads_available: bool = PlatformAds.ENABLED,
		ad_completed: bool = false, path: String = STATE_PATH, day_override: String = "") -> Dictionary:
	if EntitlementResolver.offline_ios():
		return {"ok": false, "reason": "unavailable"}
	var profile: Dictionary = snapshot.get("profile", {})
	var equipment: Dictionary = snapshot.get("equipment", {})
	if remaining_today(PLACEMENT_DAILY_SUPPLY, path, day_override) <= 0:
		return {"ok": false, "reason": "daily_cap_reached"}
	var vip := is_ad_free(profile)
	if not vip:
		if not ads_available:
			return {"ok": false, "reason": "unavailable"}
		if not ad_completed:
			return {"ok": false, "reason": "ad_not_completed"}
	if int(equipment.get("gems", 0)) + DAILY_SUPPLY_GEMS > EquipmentInventory.LIMIT:
		return {"ok": false, "reason": "wallet_full"}
	equipment["gems"] = int(equipment.get("gems", 0)) + DAILY_SUPPLY_GEMS
	_record_use(PLACEMENT_DAILY_SUPPLY, path, day_override)
	return {
		"ok": true,
		"gems": DAILY_SUPPLY_GEMS,
		"ad_free_skip": vip,
		"remaining": remaining_today(PLACEMENT_DAILY_SUPPLY, path, day_override),
	}


static func can_offer_revive(profile: Dictionary, revive_used: bool,
		ads_available: bool = PlatformAds.ENABLED) -> bool:
	if revive_used:
		return false
	return not EntitlementResolver.offline_ios() and (is_ad_free(profile) or ads_available)


static func claim_double_victory(snapshot: Dictionary, base_coins: int,
		ads_available: bool = PlatformAds.ENABLED, ad_completed: bool = false,
		path: String = STATE_PATH, day_override: String = "") -> Dictionary:
	if base_coins <= 0:
		return {"ok": false, "reason": "no_reward"}
	if EntitlementResolver.offline_ios():
		return {"ok": false, "reason": "unavailable"}
	var profile: Dictionary = snapshot.get("profile", {})
	var equipment: Dictionary = snapshot.get("equipment", {})
	if remaining_today(PLACEMENT_DOUBLE_VICTORY, path, day_override) <= 0:
		return {"ok": false, "reason": "daily_cap_reached"}
	var vip := is_ad_free(profile)
	if not vip:
		if not ads_available:
			return {"ok": false, "reason": "unavailable"}
		if not ad_completed:
			return {"ok": false, "reason": "ad_not_completed"}
	var current := int(equipment.get("coins", 0))
	var bonus := mini(base_coins, maxi(0, EquipmentInventory.LIMIT - current))
	if bonus <= 0:
		return {"ok": false, "reason": "wallet_full"}
	equipment["coins"] = current + bonus
	_record_use(PLACEMENT_DOUBLE_VICTORY, path, day_override)
	return {
		"ok": true,
		"coins": bonus,
		"ad_free_skip": vip,
		"remaining": remaining_today(PLACEMENT_DOUBLE_VICTORY, path, day_override),
	}

