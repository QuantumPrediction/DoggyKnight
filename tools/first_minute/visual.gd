extends Node
## Same real arena, camera and simulation clock on both sides of each cast.
var out := OS.get_environment("FIRST_OUT")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	run.call_deferred()

func snap(name_: String) -> void:
	RenderingServer.force_draw(false, 0.0)
	get_viewport().get_texture().get_image().save_png(out + "/" + name_ + ".png")

func run() -> void:
	RenderingServer.render_loop_enabled = false
	SafeArea.simulate_notch = true
	TranslationServer.set_locale("zh_TW")
	seed(7)
	var flow := load("res://game/flow/main.tscn").instantiate() as FlowMain
	flow.rng_seed = 7
	flow.use_stand_ins = false
	add_child(flow)
	for i in 8:
		await get_tree().process_frame
	var part := OS.get_cmdline_user_args()[0]
	if part.is_valid_int():
		var chapter := int(part)
		GameState.chapters_cleared = chapter - 1
		flow._use_chapter(chapter)
		flow._start_level(5, false)
		var visible_ticks := 0
		for i in 1200:
			await get_tree().process_frame
			if flow.is_choice_open():
				flow.get_trick_choice().call("choose", 0)
			if not get_tree().get_nodes_in_group("enemy").is_empty():
				visible_ticks += 1
			var mark := false
			for fx in flow.get_arena().find_children("*", "Node2D", true, false):
				if fx is AttackTelegraph and fx.is_visible_in_tree():
					mark = true
					break
			if (mark and visible_ticks >= 75) or visible_ticks >= 240:
				print("BOSS ", chapter, " tick ", i, " telegraph ", mark)
				snap("boss" + part)
				get_tree().quit()
				return
		get_tree().quit(2)
		return

	var stage := int(OS.get_cmdline_user_args()[1]) if OS.get_cmdline_user_args().size() > 1 else 1
	if stage > 1:
		GameState.run_route = &"bulwark"
	flow._start_level(stage - 1, false)
	var arena := flow.get_arena() as CombatArena
	flow.get_session().spawner.stop()
	arena.spawn_telegraph_time = 0.0
	var player := arena.get_player() as GoldiePlayer
	var field := get_viewport().get_final_transform() * arena.get_global_transform_with_canvas() * Layout.ARENA_RECT
	print("FIELD ", JSON.stringify([field.position.x, field.position.y, field.size.x, field.size.y]))
	player.global_position = Vector2(53, 183)
	player.facing = Vector2.RIGHT
	player.set_physics_process(false)
	for at in [Vector2(78,183),Vector2(104,178),Vector2(125,196),Vector2(100,212)]:
		var target := arena.spawn_enemy(&"scarecrow", at) as EnemyBase
		target.set_physics_process(false)
		target.hp = 1000
	for i in 45:
		await get_tree().process_frame
	if part != "before":
		flow.progression.apply_trick(TrickDeck.load_trick(StringName(part)))
		EventBus.trick_chosen.emit(StringName(part))
	for i in 3:
		player._swing()
		if i < 2:
			for tick in 32:
				await get_tree().process_frame
	for tick in 36:
		await get_tree().process_frame
		if tick % 2 == 1:
			continue
		snap(part + "-%02d" % tick)
	print("CAST ", part, " ", player.abilities.triggers(StringName(part)))
	get_tree().quit()
