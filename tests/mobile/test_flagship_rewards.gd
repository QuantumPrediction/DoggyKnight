extends "res://tests/line_a/combat_test_base.gd"

var previous: Dictionary
var saved_files: Dictionary
var notices: Array[String] = []

func before_each() -> void:
	previous = {"profile": GameState.profile, "equipment": GameState.equipment,
			"chapters_cleared": GameState.chapters_cleared, "satisfaction": GameState.satisfaction,
			"hero_class": GameState.hero_class, "character_id": GameState.character_id}
	saved_files = {}
	for path: String in [GameCenterService.STATE_PATH, WardrobeService.STATE_PATH]:
		if FileAccess.file_exists(path):
			saved_files[path] = FileAccess.get_file_as_bytes(path)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	notices.clear()
	GameCenterService.connect_unlocked(_notice)
	GameState.chapters_cleared = 0
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()

func _notice(item: Dictionary) -> void:
	notices.append(item.id)

func after_each() -> void:
	GameCenterService.disconnect_unlocked(_notice)
	await super()
	for path: String in [GameCenterService.STATE_PATH, WardrobeService.STATE_PATH]:
		if saved_files.has(path):
			var f := FileAccess.open(path, FileAccess.WRITE)
			f.store_buffer(saved_files[path])
			f.close()
		elif FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	for k: String in previous:
		GameState.set(k, previous[k])

func test_pet_counts_once_and_is_queued_once() -> void:
	GameState.satisfaction = 28
	var camp := preload("res://game/camp/camp.tscn").instantiate() as Camp
	camp.story_override = DialogueScript.new()
	add_child(camp)
	await wait_frames(2)
	assert_false(GameCenterService.is_unlocked("campfire_pats"))
	assert_true(camp.pet_goldie())
	assert_eq(GameState.satisfaction, 30)
	camp.call("_update_effects", 1.5)
	camp.pet_goldie()
	assert_eq(notices.count("campfire_pats"), 1)
	assert_eq(GameCenterService.load_state().pending.count("campfire_pats"), 1)
	camp.free()

func test_roster_uses_both_round_table_and_permanent_entitlements() -> void:
	GameCenterService.sync_from_state(2, 0)
	assert_true(GameCenterService.is_unlocked("recruit_lancelot"))
	assert_false(GameCenterService.is_unlocked("recruit_tristan"))
	GameCenterService.sync_from_state(4, 0)
	assert_true(GameCenterService.is_unlocked("recruit_tristan"))
	assert_false(GameCenterService.is_unlocked("full_roster"))
	GameState.profile.store.all_heroes = true
	GameCenterService.sync_from_state(4, 0)
	assert_false(GameCenterService.is_unlocked("full_roster"))
	assert_true(EntitlementResolver.reconcile(GameState.profile, {"status": "verified", "entitlements": {"all_heroes": true}}))
	GameCenterService.sync_from_state(4, 0)
	GameCenterService.sync_from_state(4, 0)
	assert_eq(notices.count("full_roster"), 1)
	assert_eq(notices.count("recruit_lancelot"), 1)

func test_actual_equipment_of_a_non_default_skin_is_required() -> void:
	assert_false(WardrobeService.equip_skin(&"golden_knight", "royal_coronation").ok)
	assert_true(WardrobeService.equip_skin(&"golden_knight", "default").ok)
	assert_true(WardrobeService.grant_skin("royal_coronation"))
	assert_false(GameCenterService.is_unlocked("royal_wardrobe"))
	assert_true(WardrobeService.equip_skin(&"golden_knight", "royal_coronation").ok)
	assert_true(GameCenterService.is_unlocked("royal_wardrobe"))

func test_riposte_requires_damage_and_guard_requires_interception() -> void:
	GameState.select_character(&"golden_knight")
	GameState.reset_run()
	make_arena()
	player.set_physics_process(false)
	player.global_position = Vector2(80, 200)
	player._trigger_perfect_dodge()
	player._swing()
	assert_false(GameCenterService.is_unlocked("perfect_dodge_counter"))
	var target := spawn(&"scarecrow", Vector2(60, 200))
	target.set_physics_process(false)
	target.hp = 1000
	player._swing()
	assert_true(target.hp < 1000)
	assert_true(GameCenterService.is_unlocked("perfect_dodge_counter"))
	var dog := arena.spawn_companion(&"bulldog") as BulldogCompanion
	dog.set_physics_process(false)
	assert_true(dog.request_rally())
	dog.global_position = dog.rally_destination
	dog._physics_process(1.0 / 60.0)
	assert_false(GameCenterService.is_unlocked("shield_guard_hero"))
	assert_true(dog.protect_player(player.global_position, 20) < 20)
	assert_true(GameCenterService.is_unlocked("shield_guard_hero"))

func test_pair_only_after_landing_the_extra_hit() -> void:
	GameState.select_character(&"golden_knight")
	GameState.reset_run()
	make_arena()
	player.set_physics_process(false)
	player.global_position = Vector2(40, 150)
	var foes: Array[EnemyBase] = []
	for offset: int in [0, 32, 64]:
		var enemy := spawn(&"scarecrow", Vector2(65, 150 + offset))
		enemy.set_physics_process(false)
		enemy.hp = 1000
		foes.append(enemy)
	for ranks in [Vector3i(1, 0, 0), Vector3i(1, 0, 1)]:
		TechniqueVolley.launch(player, foes[0].global_position, foes[0].get_instance_id(), Vector2.RIGHT, ranks)
		assert_eq(GameCenterService.is_unlocked("synergy_spark"), ranks.z == 1)

func test_failed_achievement_write_does_not_report_success() -> void:
	var r := GameCenterService.unlock("epic_forge", "user://no-such-trophy-folder/missing.cfg")
	assert_false(r.ok)
	assert_false(r.newly_unlocked)
	assert_true(notices.is_empty())


func test_ranged_riposte_waits_for_projectile_damage() -> void:
	GameState.select_character(&"forest_ranger")
	GameState.reset_run()
	make_arena()
	player.set_physics_process(false)
	var target := spawn(&"scarecrow", player.global_position + Vector2(30, 0))
	target.set_physics_process(false)
	target.hp = 1000
	var arrow := HeroProjectile.launch(player, Vector2.RIGHT, 1.0, false, true)
	assert_false(GameCenterService.is_unlocked("perfect_dodge_counter"))
	arrow._hit(player, target, 10, target.global_position)
	assert_true(target.hp < 1000)
	assert_true(GameCenterService.is_unlocked("perfect_dodge_counter"))


func test_early_recruit_requires_saved_state_and_preserves_gems_on_failure() -> void:
	var snapshot := {"equipment": {"gems": 1000}}
	var path := "user://flagship_recruit.cfg"
	var bad := RoundTableHeroes.unlock_early(snapshot, &"lancelot_shiba", 0, "user://")
	assert_false(bad.ok)
	assert_eq(snapshot.equipment.gems, 1000)
	assert_true(notices.is_empty())
	var ok := RoundTableHeroes.unlock_early(snapshot, &"lancelot_shiba", 0, path)
	assert_true(ok.ok)
	assert_eq(snapshot.equipment.gems, 1000 - int(ok.cost_gems))
	assert_eq(GameCenterService.sync_roster(0, GameState.profile, GameCenterService.STATE_PATH, path), 1)
	assert_eq(GameCenterService.sync_roster(0, GameState.profile, GameCenterService.STATE_PATH, path), 0)
	assert_true(GameCenterService.is_unlocked("recruit_lancelot"))
	assert_false(GameCenterService.is_unlocked("recruit_tristan"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
