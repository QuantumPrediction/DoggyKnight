extends Node
## Matched movement input in the real rooms. The starting enemy formation is staged.
const START := Vector2(77, 212)
const GATE := Vector2(106, 119)
const WEST := Vector2(55, 166)
const EAST := Vector2(125, 192)
const EXPECTED := {"walk":"FIELD_WALK_DONE","call":"FIELD_CALL_DONE","relay":"FIELD_RELAY_DONE","lure":"FIELD_WEIGHT_DONE"}

func _ready() -> void:
	run.call_deferred()

func run() -> void:
	var notched := OS.get_environment("SCREEN_WIDTH") == "390"
	SafeArea.simulate_notch = notched
	get_window().size = Vector2i(390, 844) if notched else Vector2i(360, 640)
	TranslationServer.set_locale("zh_TW")
	for method: String in EXPECTED:
		if not await fight(method):
			get_tree().quit(2)
			return
	get_tree().quit(0)

func snap(tag: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var path := OS.get_environment("CAPTURE_DIR").path_join(OS.get_environment("SCREEN_WIDTH") + "-" + tag + ".png")
	if get_viewport().get_texture().get_image().save_png(path) != OK:
		get_tree().quit(3)

func fight(method: String) -> bool:
	var forest := method in ["walk", "call"]
	var chapter := 3 if forest else 4
	seed(703)
	GameState.select_character(&"knight")
	GameState.reset_run()
	GameState.chapter = chapter
	GameState.level_index = 1
	var session := LevelSession.new()
	add_child(session)
	var rng := RandomNumberGenerator.new()
	rng.seed = 703
	var room := load("res://data/levels/level_%d_2.tres" % chapter) as LevelData
	session.setup(room, 1, preload("res://game/progression/difficulty.tres"), FlowParts.arena_for(room), rng)
	session.start(null)
	# Keep the same chapter scenery and session. Substitute a reproducible formation for random waves.
	session.spawner.hold()
	session._on_wave_began(1)
	var arena := session.arena as CombatArena
	for actor in arena.entities.get_children():
		if actor.is_in_group(&"companion"):
			actor.free()
	var hero := session.get_player() as GoldiePlayer
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(preload("res://ui/hud/hud.tscn").instantiate())
	hero._refresh_combat_readiness()
	hero.set_move_override(Vector2.ZERO)
	var foe: EnemyBase
	arena.entities.child_entered_tree.connect(func(actor: Node) -> void:
		if actor is EnemyBase:
			actor.rng_seed_override = 703)
	if method == "lure":
		arena.spawn_telegraph_time = 0.0
		foe = arena.spawn_enemy(&"jellyfish", Vector2(24, 158)) as EnemyBase
	if method == "call":
		arena.spawn_telegraph_time = 0.0
		foe = arena.spawn_enemy(&"shadow_wolf", GATE + Vector2(0, 11)) as EnemyBase
		foe.set_physics_process(false)
		foe.state = EnemyBase.State.ACTIVE
		foe.hp = 12
	var foe_start := foe.global_position if foe != null else Vector2.ZERO
	var escorted := START
	var task: Node = arena.get_node_or_null(^"FieldObjective")
	var crossed := false
	var west_dwell := 0
	var blocked := false
	var assisted := false
	var travel := 0.0
	var previous := hero.global_position
	var fight_tick := 0
	var gain := 0
	var outcome := ""
	var success_seen := false
	await snap(method + "-start")
	for tick in 460:
		var target := GATE
		match method:
			"walk":
				if hero.global_position.distance_to(escorted) <= 21:
					escorted = escorted.move_toward(GATE, 22.0 / 60)
				target = escorted
			"relay":
				target = EAST if crossed else WEST
				if hero.global_position.distance_to(WEST) < 4:
					west_dwell += 1
					if west_dwell >= 48:
						crossed = true
			"lure":
				target = EAST
		var diff := target - hero.global_position
		hero.set_move_override(diff.normalized() if diff.length() > 2.0 else Vector2.ZERO)
		await get_tree().physics_frame
		travel += hero.global_position.distance_to(previous)
		previous = hero.global_position
		if method == "lure" and is_instance_valid(foe) and foe.global_position.distance_to(WEST) <= 17:
			assisted = true
		if task != null:
			blocked = blocked or task.get("blocked")
			outcome = str(task.get("outcome"))
			gain = int(task.get("gained"))
		if tick == (135 if forest else 80):
			await snap(method + "-action")
		var reference_end := int({"walk":270,"call":370,"relay":200,"lure":85}[method])
		if not success_seen and (not outcome.is_empty() or (task == null and tick == reference_end)):
			fight_tick = tick
			success_seen = true
			await snap(method + "-finish")
		if success_seen and tick >= maxi(140, fight_tick + 2):
			break
	var foe_moved := foe_start.distance_to(foe.global_position) if is_instance_valid(foe) else 0.0
	print("FIELD_RUN ", JSON.stringify({"method":method,"room":str(room.id),"outcome":outcome,"loyalty":gain,
			"release_tick":fight_tick,"travel":snappedf(travel,0.1),"blocked":blocked,"west_occupied":assisted,"foe_travel":snappedf(foe_moved,0.1)}))
	layer.free()
	session.teardown()
	session.free()
	await get_tree().process_frame
	if OS.get_environment("BASELINE") == "1":
		return outcome.is_empty()
	return outcome == EXPECTED[method] and gain > 0 and (method != "lure" or (assisted and foe_moved > 15))
