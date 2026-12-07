extends TestCase
const NOW := 20000 * 86400 + 43
func reserve(p: Dictionary, id: StringName = &"shield_warden", now: int = NOW, request: String = "r1") -> Dictionary:
	return DailyTrials.reserve(p, id, now, {"source": "mock", "rewarded": true, "request_id": request}, true)

func test_preview_and_cancel_do_not_consume_and_reserved_survives_midnight() -> void:
	var p := ProfileState.defaults()
	assert_eq(DailyTrials.status(p, &"shield_warden", NOW), "available")
	assert_eq(p.daily_trial.day, -1)
	assert_true(reserve(p).ok)
	p = ProfileState.sanitize(p)
	assert_eq(DailyTrials.status(p, &"shield_warden", NOW + 86400), "reserved")
	assert_eq(DailyTrials.status(p, &"storm_weaver", NOW + 86400), "occupied")
	assert_false(EntitlementResolver.owns(p, &"shield_warden"))

func test_reward_sources_fail_closed_and_adfree_still_has_shared_quota() -> void:
	var p := ProfileState.defaults()
	for source in ["ad_free", "native", "mock"]:
		assert_false(DailyTrials.reserve(p, &"storm_weaver", NOW, {"source": source, "rewarded": true, "request_id": source}).ok)
	EntitlementResolver.reconcile(p, {"status": "verified", "entitlements": {"ad_free": true}})
	assert_true(DailyTrials.reserve(p, &"storm_weaver", NOW, {"source": "ad_free", "request_id": "free"}).ok)
	assert_false(DailyTrials.reserve(p, &"shield_warden", NOW, {"source": "ad_free", "request_id": "free2"}).ok)
	assert_false(reserve(p, &"dawn_knight").ok)

func test_daily_reset_rollback_and_callback_replay() -> void:
	var p := ProfileState.defaults()
	assert_true(reserve(p).ok)
	RunAccess.begin(p, &"shield_warden", "story", 1, "run")
	RunAccess.finish(p, "run")
	assert_eq(DailyTrials.status(p, &"storm_weaver", NOW), "used")
	assert_eq(DailyTrials.status(p, &"storm_weaver", NOW - 86400), "clock_changed")
	assert_false(reserve(p, &"storm_weaver", NOW + 86400, "r1").ok)
	assert_true(reserve(p, &"storm_weaver", NOW + 86400, "r2").ok)
	assert_eq(DailyTrials.seconds_to_reset(NOW), 86400 - 43)
