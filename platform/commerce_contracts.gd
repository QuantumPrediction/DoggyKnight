class_name CommerceContracts
extends RefCounted
## Phase 1 domain vocabulary. No SDK, purchase or ad completion is simulated here.
const PLACEMENTS: Array[String] = ["revive", "stage_double", "upgrade_reroll", "hero_trial"]
const PURCHASE_METHODS: Array[String] = ["init", "getOfferings", "purchaseProduct", "restorePurchases", "getEntitlements"]
const ANALYTICS: Array[String] = ["session_start", "stage_start", "stage_complete", "ad_reward_claimed", "iap_view", "iap_purchase_success"]
