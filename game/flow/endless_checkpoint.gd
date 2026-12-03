class_name EndlessCheckpoint
extends RefCounted
## Resume at the last cleared wave, preserving the run permit and the next encounter.
## Permanent ownership and the equipment wallet remain outside this snapshot.
const RULES: EndlessData = preload("res://data/levels/endless.tres")

static func pack_wave(wave: WaveData) -> Array:
	var result: Array = []
	for entry in wave.spawns:
		result.append({"enemy": String(entry.enemy_id), "count": entry.count, "delay": entry.delay, "pattern": String(entry.pattern)})
	return result

static func unpack_wave(raw: Array) -> WaveData:
	var wave := WaveData.new()
	for value: Dictionary in raw:
		var entry := SpawnEntry.new()
		entry.enemy_id = StringName(value.enemy)
		entry.count = int(value.count)
		entry.delay = float(value.delay)
		entry.pattern = StringName(value.pattern)
		wave.spawns.append(entry)
	return wave

static func sanitize(raw: Variant) -> Dictionary:
	if not raw is Dictionary or not raw.get("next_wave") is Array:
		return {}
	var run_id := str(raw.get("run_id", ""))
	var progress := AdventureCheckpoint.sanitize(raw.get("progress", {}))
	if run_id.is_empty() or run_id.length() > 96 or progress.is_empty():
		return {}
	var enemies: Array[StringName] = RULES.enemy_ids.duplicate()
	enemies.append_array(RULES.extra_bosses)
	enemies.append_array(RULES.extra_mini_bosses)
	enemies.append_array([RULES.boss_id, RULES.mini_boss_id])
	var next: Array = []
	for entry: Variant in raw.next_wave.slice(0, 64):
		if not entry is Dictionary or not enemies.has(StringName(str(entry.get("enemy", "")))):
			return {}
		var delay: Variant = entry.get("delay", 0.0)
		if not (delay is int or delay is float) or not is_finite(float(delay)):
			return {}
		next.append({"enemy": str(entry.enemy), "count": clampi(EquipmentInventory.number(entry.get("count", 1)), 1, 64), "delay": clampf(float(delay), 0, 300), "pattern": str(entry.get("pattern", "edges")) if StringName(str(entry.get("pattern", ""))) in WaveSpawner.PATTERNS else "edges"})
	if next.is_empty():
		return {}
	var background := 0
	var requested := str(raw.get("background", ""))
	for i in RULES.backgrounds.size():
		if RULES.backgrounds[i].resource_path == requested:
			background = i
	var elapsed: Variant = raw.get("elapsed", 0.0)
	return {"run_id": run_id, "progress": progress, "completed": EquipmentInventory.number(raw.get("completed", 0), 0, 2000),
		"next_wave": next, "background": RULES.backgrounds[background].resource_path,
		"revive_used": ProfileState.flag(raw.get("revive_used", false)), "downed": ProfileState.flag(raw.get("downed", false)),
		"elapsed": clampf(float(elapsed), 0, 864000) if (elapsed is int or elapsed is float) and is_finite(float(elapsed)) else 0.0}

static func resumable(profile: Dictionary) -> bool:
	var saved: Dictionary = profile.get("endless_checkpoint", {})
	var run: Dictionary = profile.get("active_run", {})
	return not saved.is_empty() and not saved.get("downed", false) and not run.is_empty() and run.get("mode") == "endless" and saved.run_id == run.id and RunAccess.can_resume(profile, run)
