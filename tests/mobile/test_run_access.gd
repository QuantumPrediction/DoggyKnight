extends TestCase
func trial_profile() -> Dictionary:
	var p := ProfileState.defaults()
	DailyTrials.reserve(p, &"shield_warden", 86400, {"source": "mock", "rewarded": true, "request_id": "test"}, true)
	return p

func test_only_same_active_trial_can_resume_after_midnight_and_roundtrip() -> void:
	var p := trial_profile()
	assert_true(RunAccess.begin(p, &"shield_warden", "story", 2, "trial-run").ok)
	p = ProfileState.sanitize(p)
	assert_true(RunAccess.can_resume(p, p.story_run))
	assert_eq(DailyTrials.status(p, &"shield_warden", 86400 * 9), "active")
	assert_false(RunAccess.can_start(p, &"shield_warden"))
	var forged: Dictionary = p.story_run.duplicate(true)
	forged.id = "another-run"
	assert_false(RunAccess.can_resume(p, forged))
	assert_false(RunAccess.begin(p, &"shield_warden", "story", 3, "next-chapter").ok)
	RunAccess.finish(p, "trial-run")
	assert_false(RunAccess.can_resume(p, p.story_run))
	assert_eq(p.daily_trial.state, "finished")

func test_owned_and_trial_permissions_are_distinct_in_both_modes() -> void:
	for mode in ["story", "endless"]:
		var p := ProfileState.defaults()
		assert_false(RunAccess.begin(p, &"dawn_knight", mode, 1, "locked").ok)
		assert_true(RunAccess.begin(p, &"golden_knight", mode, 1, "free").ok)
		assert_true(RunAccess.can_resume(p, p.active_run))
		var trial := trial_profile()
		assert_true(RunAccess.begin(trial, &"shield_warden", mode, 1, "trial").ok)
		assert_false(EntitlementResolver.resolve(trial).unlocked_characters.has("shield_warden"))

func test_first_clear_repeat_and_mastery_rewards_are_idempotent() -> void:
	var p := ProfileState.defaults()
	RunAccess.begin(p, &"golden_knight", "story", 1, "first")
	for stage in ["1-1", "1-2", "1-3"]:
		assert_eq(JourneyProgression.award_clear(p, "first", stage).shards, 10)
	assert_eq(p.hero_shards, 30)
	assert_eq(p.journey.mastery.golden_knight, 3)
	assert_true(p.journey.last_reward.rank_up)
	assert_true(JourneyProgression.award_clear(p, "first", "1-3").is_empty())
	assert_true(JourneyProgression.award_clear(p, "forged", "1-4").is_empty())
	assert_true(JourneyProgression.award_clear(p, "first", "2-1").is_empty())
	RunAccess.begin(p, &"golden_knight", "story", 1, "second")
	assert_eq(JourneyProgression.award_clear(p, "second", "1-1").shards, 2)
	assert_eq(p.hero_shards, 32)
	assert_eq(p.journey.seen_stages.size(), 3)
