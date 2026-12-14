extends "res://tests/line_b/flow_test_base.gd"

const TROPHIES := GameCenterService.STATE_PATH
var previous := PackedByteArray()


func before_each() -> void:
	previous = PackedByteArray()
	if FileAccess.file_exists(TROPHIES):
		previous = FileAccess.get_file_as_bytes(TROPHIES)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TROPHIES))


func after_each() -> void:
	await super()
	if not previous.is_empty():
		var f := FileAccess.open(TROPHIES, FileAccess.WRITE)
		f.store_buffer(previous)
		f.close()
	elif FileAccess.file_exists(TROPHIES):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TROPHIES))


func test_epic_forge_waits_for_commit() -> void:
	make_flow()
	await wait_frames(1)
	GameState.equipment = EquipmentInventory.defaults()
	GameState.equipment.owned["sunblade"] = 1
	GameState.equipment.coins = 10000
	GameState.equipment.shards = 100
	assert_false(GameCenterService.is_unlocked("epic_forge"))
	flow.save_store.simulate_crash_during_write = true
	assert_false(flow._equipment_transaction("upgrade", "sunblade", "knight", "", "coins").ok)
	assert_false(GameCenterService.is_unlocked("epic_forge"))
	flow.save_store.simulate_crash_during_write = false
	assert_true(flow._equipment_transaction("upgrade", "sunblade", "knight", "", "coins").ok)
	assert_true(GameCenterService.is_unlocked("epic_forge"))


func test_early_recruit_refunds_persisted_debit_if_hero_file_fails() -> void:
	make_flow()
	await wait_frames(1)
	GameState.equipment.gems = 1000
	var result := flow._retention_transaction("rt_unlock:lancelot_shiba", "user://")
	assert_false(result.ok)
	assert_eq(result.reason, "save_failed")
	assert_eq(GameState.equipment.gems, 1000)
	assert_eq(flow.save_store.read().equipment.gems, 1000)
	assert_false(GameCenterService.is_unlocked("recruit_lancelot"))
