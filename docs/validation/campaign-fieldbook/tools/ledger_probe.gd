extends SceneTree
## Deterministic final-boss awards in the official result scene, over its actual arena painting.
## This fixes the inputs without simulating combat. Use a separate XDG_DATA_HOME per run.
var output: String
var width: int
var observations: Array[Dictionary] = []


func _initialize() -> void:
	run.call_deferred()


func frames(count: int) -> void:
	for i in count:
		await process_frame


func box(rect: Rect2) -> Array:
	return [snappedf(rect.position.x,.01), snappedf(rect.position.y,.01), snappedf(rect.size.x,.01), snappedf(rect.size.y,.01)]


func read_case(world: Node, kind: String) -> bool:
	var stock = load("res://game/equipment/equipment_inventory.gd")
	var stars = load("res://game/progression/star_rating.gd")
	var rules = load("res://data/equipment/catalog.tres")
	var level = load("res://data/levels/level_6_6.tres")
	var profile: Dictionary = stock.defaults()
	profile.boss_misses = rules.boss_pity - 1
	if kind != "new":
		for item: Dictionary in rules.items:
			profile.owned[item.id] = 1
		profile.first_boss["6"] = true
	if kind == "capped":
		profile.coins = stock.LIMIT - 2
		profile.shards = stock.LIMIT
		profile.gems = stock.LIMIT
	var rng := RandomNumberGenerator.new()
	rng.seed = 49
	var before: Dictionary = profile.duplicate(true)
	var drop: Dictionary = stock.reward_clear(profile, 6, true, false, rng)
	var elapsed := float(level.par_time) + 1.21
	var damage := int(level.damage_budget) + 4
	var goals: Array = stars.goals(level, true, elapsed, damage)
	var result := {"level_id": "6-6", "level_name": level.display_name, "chapter": 6, "level_index": 5, "level_count": 6,
			"is_final": true, "game_complete": true, "next_is_camp": false, "time_sec": elapsed, "damage_taken": damage,
			"victory": true, "difficulty": "normal", "star_goals": goals, "stars": stars.count(goals), "new_best": false,
			"kills": 38, "hero_level": 9, "tricks": [&"arc_rune", &"gale_disc", &"starfall"],
			"landed_pairs": {&"arc_gale": 7, &"arc_star": 8, &"gale_star": 6},
			"snacks_earned": 33, "snack_bonus": 17, "snacks": 65, "equipment_reward": drop}
	var screen = load("res://ui/screens/results.tscn").instantiate()
	world.add_child(screen)
	screen.setup(result)
	var first: Array[Array] = []
	var min_pos := Vector2(INF, INF)
	var max_pos := Vector2(-INF,-INF)
	for frame in 100:
		await process_frame
		var at := (screen.continue_button as Button).get_global_rect().position
		min_pos = min_pos.min(at)
		max_pos = max_pos.max(at)
		if frame < 4:
			first.append([snappedf(at.x,.01), snappedf(at.y,.01)])
	var safe_api = load("res://core/safe_area.gd")
	var safe: Rect2 = safe_api.get_safe_rect()
	var receipt := screen.find_child("RewardReceipt", true, false) as Control
	var labels := {}
	for key in ["EarnedSnacks","SnackBreakdown","SnackBalance","Coins","Gems","Shards","RelicName","RelicStatus"]:
		var node := screen.find_child(key, true, false) as Label
		if node:
			labels[key] = {"text": node.text, "rect": box(node.get_global_rect()),
					"safe": safe.encloses(node.get_global_rect()), "on_receipt": receipt.get_global_rect().encloses(node.get_global_rect())}
	RenderingServer.force_draw(false)
	var image := root.get_texture().get_image()
	var file := "boss-%s-%d.png" % [kind, width]
	if image == null or image.is_empty() or image.get_size() != root.size or image.save_png(output.path_join(file)) != OK:
		return false
	var amounts := {}
	for key in ["coins", "gems", "shards"]:
		amounts[key] = int(profile[key]) - int(before[key])
	var go := (screen.continue_button as Control).get_global_rect()
	var rest := (screen._rest_button as Control).get_global_rect()
	var scroll := screen.find_child("ReportScroll", true, false) as ScrollContainer
	scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)
	await frames(5)
	observations.append({"case":kind,"filename":file,"reported":drop,"deltas":amounts,"owned_before":before.owned.get(drop.item,0),
			"owned_after":profile.owned.get(drop.item,0),"labels":labels,"safe":box(safe),"actions":[box(go),box(rest)],
			"action_safe":safe.encloses(go) and safe.encloses(rest) and not go.intersects(rest),
			"first_four_process_positions":first,"continue_position_span_all_100":box(Rect2(min_pos,max_pos-min_pos)),
			"scroll_bottom":scroll.scroll_vertical,"footer_readable":scroll.get_global_rect().encloses(screen.footer_label.get_global_rect()),
			"continue_stable_while_reading":go==screen.continue_button.get_global_rect(),"footer":screen.footer_label.text})
	screen.queue_free()
	await frames(5)
	return true


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or not args[1].is_absolute_path() or int(args[0]) not in [360,390]:
		quit(2)
		return
	var profile := OS.get_environment("XDG_DATA_HOME")
	if not profile.is_absolute_path() or not OS.get_user_data_dir().begins_with(profile + "/"):
		quit(2)
		return
	width = int(args[0])
	output = args[1]
	DirAccess.make_dir_recursive_absolute(output)
	root.size = Vector2i(360,640) if width == 360 else Vector2i(390,844)
	TranslationServer.set_locale("zh_TW")
	var safe = load("res://core/safe_area.gd")
	safe.simulate_notch = width == 390
	var state := root.get_node("GameState")
	state.sound_on = false
	state.music_on = false
	state.haptics_on = false
	var scene := Node2D.new()
	root.add_child(scene)
	scene.add_child(load("res://data/levels/level_6_6.tres").background.instantiate())
	await frames(8)
	for kind in ["new","duplicate","capped"]:
		if not await read_case(scene, kind):
			quit(1)
			return
	var facts := {"engine":Engine.get_version_info().string,"driver":DisplayServer.get_name(),"physical":[root.size.x,root.size.y],
			"notch_simulated":safe.simulate_notch,"cases":observations}
	var f := FileAccess.open(output.path_join("ledger-%d.json" % width), FileAccess.WRITE)
	f.store_line(JSON.stringify(facts,"  "))
	f.close()
	scene.queue_free()
	await frames(6)
	print("CAPTURED ",width," ",observations.size())
	quit(0)
