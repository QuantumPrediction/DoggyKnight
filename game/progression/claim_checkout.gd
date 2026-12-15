class_name ClaimCheckout
extends RefCounted
## Validate the new claim file before charging the main save. Both writes are
## synchronous. This covers I/O errors, not a power loss between the two commits.

static func commit(service: SaveService, original: Dictionary, path: String, change: Callable) -> Dictionary:
	var draft := path + ".checkout"
	var full := ProjectSettings.globalize_path(path)
	var temporary := ProjectSettings.globalize_path(draft)
	var cfg := ConfigFile.new()
	if DirAccess.dir_exists_absolute(full) or (FileAccess.file_exists(path) and cfg.load(path) != OK):
		return {"ok": false, "reason": "save_failed"}
	if cfg.save(draft) != OK:
		return {"ok": false, "reason": "save_failed"}
	var result := service.commit(original, func(candidate: Dictionary) -> Dictionary:
		var prepared: Dictionary = change.call(candidate, draft)
		if not prepared.get("ok", false):
			return prepared
		var written := false
		match prepared.kind:
			"monthly_activate": written = MonthlyBlessing.commit_activate(prepared, draft)
			"monthly_daily": written = MonthlyBlessing.commit_claim_daily(prepared, draft)
			"pass_golden": written = KnightPass.commit_unlock_golden(prepared, draft)
			"pass_tier": written = KnightPass.mark_tier(prepared, draft)
			"quest": written = KnightPass.commit_claim_quest(prepared, draft)
		if not written or ConfigFile.new().load(draft) != OK:
			return {"ok": false, "reason": "save_failed"}
		return prepared)
	if result.get("ok", false):
		if DirAccess.rename_absolute(temporary, full) == OK:
			return result
		if not service.store.write_data(original):
			push_error("Unable to restore the wallet after claim file promotion failed")
			return {"ok": false, "reason": "refund_save_failed"}
		result = {"ok": false, "reason": "save_failed"}
	DirAccess.remove_absolute(temporary)
	return result
