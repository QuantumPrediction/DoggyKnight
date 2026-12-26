class_name RunAccess
extends RefCounted
static func can_start(profile: Dictionary, id: Variant, round_table_id: StringName = &"") -> bool:
	# The six regular character cards never inherit a vanguard's permission.
	if round_table_id != &"":
		return RoundTableHeroes.can_deploy(round_table_id, id, RoundTableHeroes.STATE_PATH, profile)
	if EntitlementResolver.owns(profile, id):
		return true
	if EntitlementResolver.offline_ios():
		return false
	var trial: Dictionary = profile.daily_trial
	return trial.state == "reserved" and str(trial.character_id) == str(id) and str(id) in DailyTrials.CANDIDATES

static func begin(profile: Dictionary, id: Variant, mode: String, chapter: int, run_id: String,
		round_table_id: StringName = &"") -> Dictionary:
	if not can_start(profile, id, round_table_id) or mode not in ["story", "endless"] or run_id.is_empty():
		return {"ok": false, "reason": "locked"}
	profile.endless_checkpoint = {}
	var trial := round_table_id == &"" and not EntitlementResolver.owns(profile, id)
	# Only one uncompleted trial can exist; a paid/earned run may keep its story checkpoint.
	if trial:
		profile.daily_trial.state = "active"
		profile.daily_trial.run_id = run_id
	profile.active_run = {"id": run_id, "character_id": str(id), "mode": mode, "chapter": clampi(chapter, 1, 6), "trial": trial, "status": "active", "cleared": [], "rewards": 0, "endless_wave": 0}
	if round_table_id != &"":
		profile.active_run.round_table_id = String(round_table_id)
	if mode == "story":
		profile.story_run = profile.active_run.duplicate(true)
	profile.journey.runs_started = mini(9999999, int(profile.journey.runs_started) + 1)
	profile.selected_character = str(id)
	return {"ok": true, "run_id": run_id}

static func can_resume(profile: Dictionary, run: Dictionary) -> bool:
	if run.is_empty() or run.get("status") != "active":
		return false
	if run.has("round_table_id"):
		var vanguard := StringName(str(run.round_table_id))
		return vanguard != &"" and not run.get("trial", false) and can_start(profile, run.character_id, vanguard)
	if EntitlementResolver.owns(profile, run.character_id):
		return true
	var trial: Dictionary = profile.daily_trial
	return run.get("trial", false) and trial.state == "active" and trial.get("run_id", "") == run.id and trial.character_id == run.character_id and str(run.character_id) in DailyTrials.CANDIDATES

static func finish(profile: Dictionary, run_id: String) -> void:
	for key in ["active_run", "story_run"]:
		var run: Dictionary = profile[key]
		if not run.is_empty() and run.id == run_id:
			run.status = "finished"
			if run.trial and profile.daily_trial.get("run_id", "") == run.id:
				profile.daily_trial.state = "finished"
