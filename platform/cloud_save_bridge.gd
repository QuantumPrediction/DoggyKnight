class_name CloudSaveBridge
extends RefCounted
## Conflict-safe Cloud Save envelope & deterministic merge contract for iCloud KV / Google Play Games.
## Strictly fail-closed (LIVE_CLOUD_ENABLED = false) until native plugins are linked on the release branch.

const LIVE_CLOUD_ENABLED: bool = false
const ENVELOPE_VERSION: int = 1


static func is_available(provider: Object = null) -> bool:
	if not LIVE_CLOUD_ENABLED or provider == null:
		return false
	return provider.has_method(&"upload_snapshot") and provider.has_method(&"download_snapshot")


static func _checksum(payload_json: String) -> String:
	return payload_json.sha256_text()


static func pack_envelope(save_data: Dictionary, now_unix: int = 0) -> Dictionary:
	var ts := now_unix if now_unix > 0 else int(Time.get_unix_time_from_system())
	var payload := save_data.duplicate(true)
	var canonical := JSON.stringify(payload, "", true)
	return {
		"format": ENVELOPE_VERSION,
		"updated_at_utc": ts,
		"sha256": _checksum(canonical),
		"payload": payload,
	}


static func verify_envelope(envelope: Variant) -> bool:
	if not envelope is Dictionary:
		return false
	var env := envelope as Dictionary
	if int(env.get("format", 0)) != ENVELOPE_VERSION:
		return false
	if not env.get("payload", null) is Dictionary:
		return false
	var canonical := JSON.stringify(env.payload, "", true)
	return str(env.get("sha256", "")) == _checksum(canonical)


## Deterministic conflict resolution:
## - Never loses purchased entitlements (union of unlocked heroes, remove_ads, all_heroes, growth_fund).
## - Keeps highest chapters_cleared, union of seen_stages, highest wallet/mastery & owned equipment levels.
static func resolve_conflict(local_env: Dictionary, remote_env: Dictionary) -> Dictionary:
	var local_ok := verify_envelope(local_env)
	var remote_ok := verify_envelope(remote_env)
	if not local_ok and not remote_ok:
		return {"ok": false, "reason": "corrupt_envelopes"}
	if local_ok and not remote_ok:
		return {"ok": true, "source": "local", "envelope": local_env.duplicate(true)}
	if remote_ok and not local_ok:
		return {"ok": true, "source": "remote", "envelope": remote_env.duplicate(true)}

	var a: Dictionary = (local_env.payload as Dictionary).duplicate(true)
	var b: Dictionary = (remote_env.payload as Dictionary).duplicate(true)
	var merged: Dictionary = a if int(local_env.get("updated_at_utc", 0)) >= int(remote_env.get("updated_at_utc", 0)) else b
	var other: Dictionary = b if merged == a else a

	merged["chapters_cleared"] = maxi(int(merged.get("chapters_cleared", 0)), int(other.get("chapters_cleared", 0)))
	merged["snacks"] = maxi(int(merged.get("snacks", 0)), int(other.get("snacks", 0)))

	# Merge equipment wallets & owned ranks monotonically.
	var eq_m: Dictionary = (merged.get("equipment", {}) as Dictionary).duplicate(true)
	var eq_o: Dictionary = other.get("equipment", {}) if other.get("equipment", {}) is Dictionary else {}
	for k in ["coins", "gems", "shards"]:
		eq_m[k] = maxi(int(eq_m.get(k, 0)), int(eq_o.get(k, 0)))
	var owned_m: Dictionary = (eq_m.get("owned", {}) as Dictionary).duplicate(true)
	var owned_o: Dictionary = eq_o.get("owned", {}) if eq_o.get("owned", {}) is Dictionary else {}
	for item_id in owned_o:
		owned_m[item_id] = maxi(int(owned_m.get(item_id, 0)), int(owned_o[item_id]))
	eq_m["owned"] = owned_m
	merged["equipment"] = eq_m

	# Merge profile hero shards, seen stages, and paid non-consumable entitlements monotonically.
	var prof_m: Dictionary = (merged.get("profile", {}) as Dictionary).duplicate(true)
	var prof_o: Dictionary = other.get("profile", {}) if other.get("profile", {}) is Dictionary else {}
	prof_m["hero_shards"] = maxi(int(prof_m.get("hero_shards", 0)), int(prof_o.get("hero_shards", 0)))

	var j_m: Dictionary = (prof_m.get("journey", {}) as Dictionary).duplicate(true)
	var j_o: Dictionary = prof_o.get("journey", {}) if prof_o.get("journey", {}) is Dictionary else {}
	var stages: Array = (j_m.get("seen_stages", []) as Array).duplicate()
	for s in j_o.get("seen_stages", []):
		if not stages.has(s):
			stages.append(s)
	j_m["seen_stages"] = stages
	prof_m["journey"] = j_m

	var c_m: Dictionary = (prof_m.get("commerce", {}) as Dictionary).duplicate(true)
	var c_o: Dictionary = prof_o.get("commerce", {}) if prof_o.get("commerce", {}) is Dictionary else {}
	var ent_m: Dictionary = (c_m.get("entitlements", {}) as Dictionary).duplicate(true)
	var ent_o: Dictionary = c_o.get("entitlements", {}) if c_o.get("entitlements", {}) is Dictionary else {}
	for flag in ["starter_pack", "remove_ads", "all_heroes", "growth_fund"]:
		ent_m[flag] = bool(ent_m.get(flag, false)) or bool(ent_o.get(flag, false))
	var heroes_m: Array = (ent_m.get("heroes", []) as Array).duplicate()
	for h in ent_o.get("heroes", []):
		if not heroes_m.has(h):
			heroes_m.append(h)
	ent_m["heroes"] = heroes_m
	c_m["entitlements"] = ent_m
	prof_m["commerce"] = c_m
	merged["profile"] = prof_m

	var ts := maxi(int(local_env.get("updated_at_utc", 0)), int(remote_env.get("updated_at_utc", 0)))
	return {"ok": true, "source": "merged", "envelope": pack_envelope(merged, ts)}
