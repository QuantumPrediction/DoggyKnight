extends Node
## Standalone planning evidence. No regular save, store backend, or live purchase.
## Run after project import. See README.md for the baseline and exit codes.

const SINGLE := "forge_chest_1"
const DRAWS := 10
var _rng := RandomNumberGenerator.new()
var _store: SaveStore
var _service: SaveService


func _ready() -> void:
	# A script error must not be mistaken for a successful observation.
	get_tree().quit(2)
	_store = SaveStore.new("user://forge-probe-%d-%d.json" % [OS.get_process_id(), Time.get_ticks_usec()])
	_service = SaveService.new(_store)
	var report := _measure()
	_store.delete()
	if report.is_empty():
		printerr("Forge probe incomplete. Check the fixture, catalogue and save writes.")
		return
	print("FORGE_PROBE ", JSON.stringify(report))
	get_tree().quit(1 if report.blocked else 0)


func _measure() -> Dictionary:
	var cost := int(ForgeExchange.offer(SINGLE).get("cost", 0))
	if cost <= 0:
		return {}
	var controls: Array[Dictionary] = []
	for start: int in [0, 10]:
		var row := _ten_singles(start, 0, cost)
		if row.is_empty():
			return {}
		controls.append(row)
	var interrupted := _ten_singles(0, 0, cost, true)
	if interrupted.is_empty():
		return {}
	var cases := 0
	var zero_epics: Array[Array] = []
	var countdown_errors := 0
	var example: Dictionary = {}
	for start in range(21):
		for gap in range(1, 4):
			var row := _ten_singles(start, gap, cost)
			if row.is_empty():
				return {}
			cases += 1
			if row.epics == 0:
				zero_epics.append([start, gap])
			if not row.countdown_ok:
				countdown_errors += 1
			if start == 10 and gap == 1:
				example = row
	var blocked := countdown_errors > 0 or not zero_epics.is_empty()
	for row: Dictionary in [controls[0], controls[1], interrupted]:
		if row.epics == 0 or not row.countdown_ok:
			blocked = true
	return {
		"single_cost": cost, "controls": controls, "one_clear_after_ninth": interrupted,
		"grid_cases": cases, "grid_countdown_errors": countdown_errors,
		"grid_no_epic_start_gap": zero_epics, "grid_example": example, "blocked": blocked,
	}


func _ten_singles(start: int, gap: int, cost: int, after_ninth: bool = false) -> Dictionary:
	_rng.seed = 7
	var fresh := SaveStore.defaults()
	fresh.equipment.gems = DRAWS * cost
	if not _store.write_data(fresh):
		return {}
	var countdown: Array[int] = []
	var hits: Array[int] = []
	var countdown_ok := true
	var epics := 0
	var clears := start
	for i in range(DRAWS):
		for j in range(clears):
			var previous := _store.read()
			if previous.is_empty() or not _service.commit(previous, _clear).get("ok", false):
				return {}
		var snapshot := _store.read()
		if snapshot.is_empty() or int(snapshot.equipment.gems) != (DRAWS - i) * cost:
			return {}
		var remaining := ForgeExchange.pulls_to_pity(snapshot.equipment)
		countdown.append(remaining)
		var tx := _service.commit(snapshot, _single)
		if not tx.get("ok", false) or tx.get("pulls") != 1 or not tx.has("epic_hits"):
			return {}
		hits.append(int(tx.epic_hits))
		epics += hits[i]
		# Fixed groups of ten. A normal stage reward must never use up a guaranteed draw.
		if remaining != DRAWS - i or (remaining == 1 and hits[i] == 0):
			countdown_ok = false
		clears = 1 if after_ninth and i == DRAWS - 2 else gap
	var saved := _store.read()
	if saved.is_empty() or int(saved.equipment.gems) != 0:
		return {}
	if ForgeExchange.pulls_to_pity(saved.equipment) != DRAWS:
		countdown_ok = false
	return {
		"initial_clears": start, "gap": gap, "before": countdown,
		"hits": hits, "epics": epics,
		"countdown_ok": countdown_ok,
	}


func _clear(snapshot: Dictionary) -> Dictionary:
	EquipmentInventory.reward_clear(snapshot.equipment, 1, false, false, _rng)
	return {"ok": true}


func _single(snapshot: Dictionary) -> Dictionary:
	return ForgeExchange.transact(snapshot, SINGLE)
