extends SceneTree
## Use production title/class controls, grant paths and selection buttons. Five
## offers are staged at one real opening arena so both versions see the same inputs.

var flow: Node
var state: Node
var safe: Script
var out: String
var width: int
var checks: Array[Dictionary] = []
var actions: Dictionary = {}
var failures: Array[String] = []

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for tick in n:
		await process_frame

func click(button: Button) -> void:
	var at := button.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		e.position = at
		e.global_position = at
		e.pressed = pressed
		root.push_input(e, true)

func wait_guard() -> void:
	var by := Time.get_ticks_msec() + 500
	while Time.get_ticks_msec() < by:
		await process_frame

func rect_data(rect: Rect2) -> Array:
	return [snappedf(rect.position.x, .001), snappedf(rect.position.y, .001),
		snappedf(rect.size.x, .001), snappedf(rect.size.y, .001)]

func target_rects(menu: Control) -> Array:
	var result := []
	for card: Button in menu.get("cards"):
		result.append(rect_data(card.get_global_rect()))
	return result

func inspect_offer(menu: Control, key: String) -> void:
	var opened := target_rects(menu)
	var moved := 0
	for tick in 40:
		await process_frame
		if target_rects(menu) != opened:
			moved += 1
	var snapshot := {}
	for card: Button in menu.get("cards"):
		var words := {}
		for child: String in ["Name", "Description", "Badge/Text", "Rank", "Recipe", "Projection", "Tone"]:
			var label := card.get_node_or_null(child) as Label
			if label == null:
				continue
			words[child] = label.text
			if not card.get_global_rect().grow(1).encloses(label.get_global_rect()) or label.get_visible_line_count() < label.get_line_count():
				failures.append("%s/%s/%s overflows" % [key, card.name, child])
		if not safe.get_safe_rect().encloses(card.get_global_rect()):
			failures.append("%s/%s outside safe area" % [key, card.name])
		var row := {"words": words, "accessible_name": card.accessibility_name,
			"accessible_description": card.accessibility_description, "rect": rect_data(card.get_global_rect())}
		var icon := card.get_node_or_null(^"Icon") as TextureRect
		if icon != null:
			row["option_icon"] = icon.texture.resource_path
		snapshot[words.Name] = row
	var shot := ""
	if DisplayServer.get_name() != "headless":
		RenderingServer.force_draw(false)
		var img := root.get_texture().get_image()
		shot = "%s-%d.png" % [key, width]
		if img == null or img.get_size() != root.size or img.save_png(out.path_join(shot)) != OK:
			failures.append("Capture " + key)
	checks.append({"offer": key, "observed_frames": 40, "frames_different_from_open": moved,
		"paused": paused, "cards": snapshot, "capture": shot})

func offer_tricks() -> void:
	var p: Node = flow.progression
	var deck: RefCounted = p.get_deck()
	for id: StringName in [&"spin", &"spin", &"wag", &"bark", &"roll"]:
		p.apply_trick(deck.get_trick(id))
	if not p.offer_bonus_choice():
		failures.append("Rank offer unavailable")
		return
	await frames(2)
	var menu: Control = flow.get_trick_choice()
	var offered: Array = p.get_current_offer()
	var ids := offered.map(func(t: Resource) -> String: return str(t.id))
	var selected := ids.find("spin")
	if selected < 0:
		failures.append("Registered seed did not offer spin: " + str(ids))
		return
	await inspect_offer(menu, "rank")
	await wait_guard()
	click(menu.get("cards")[selected])
	actions.rank = {"offer_ids": ids, "spin": state.active_tricks.count(&"spin")}
	if actions.rank.spin != 3:
		failures.append("Real spin selection was not applied")
		return
	if not p.offer_bonus_choice():
		failures.append("Evolution offer unavailable")
		return
	await frames(2)
	var evolution := p.get_current_offer() as Array
	if evolution.is_empty() or evolution[0].id != &"tornado_tail":
		failures.append("Evolution did not occupy first slot")
		return
	await inspect_offer(menu, "evolution")
	await wait_guard()
	click(menu.get("cards")[0])
	actions.evolution = {"owned": state.active_tricks.duplicate(), "removed_spin": not state.active_tricks.has(&"spin"), "removed_wag": not state.active_tricks.has(&"wag")}
	if not state.active_tricks.has(&"tornado_tail") or not actions.evolution.removed_spin or not actions.evolution.removed_wag:
		failures.append("Real evolution receipt differs")

func offer_event(event: Resource, key: String, index: int) -> void:
	flow.level_events.offer(event)
	var menu: Control = flow.get_event_ui()
	if not menu.visible or str(menu.get("event_id")) != str(event.id):
		failures.append("Wrong event " + key)
		return
	await inspect_offer(menu, key)
	var before := [state.vigor, state.player_stats.max_vigor, state.snacks]
	await wait_guard()
	click(menu.get("cards")[index])
	actions[key] = {"before": before, "after": [state.vigor, state.player_stats.max_vigor, state.snacks],
		"choice": flow.level_events.last_choice.duplicate()}

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or not OS.get_environment("XDG_DATA_HOME").is_absolute_path():
		quit(2)
		return
	width = int(args[0])
	out = args[1]
	root.size = Vector2i(360, 640) if width == 360 else Vector2i(390, 844)
	safe = load("res://core/safe_area.gd")
	safe.simulate_notch = width == 390
	TranslationServer.set_locale("zh_TW")
	seed(49)
	state = root.get_node("GameState")
	state.sound_on = false
	state.music_on = false
	state.haptics_on = false
	flow = load("res://game/flow/main.tscn").instantiate()
	flow.rng_seed = 49
	flow.save_path = "user://card-fieldbook.json"
	if FileAccess.file_exists(flow.save_path):
		quit(2)
		return
	root.add_child(flow)
	await frames(100)
	var title: Control = flow.get_screen()
	click(title.new_game_button)
	await frames(42)
	var roles: Control = title.get("_class_select")
	if not is_instance_valid(roles) or not roles.visible:
		push_error("Title did not open class choices")
		quit(2)
		return
	click(roles.get("confirm_button"))
	for tick in 1600:
		await process_frame
		for dialog in get_nodes_in_group(&"dialogue_box"):
			if dialog.call(&"is_active"):
				dialog.call(&"skip")
		if is_instance_valid(flow.get_arena()) and flow.progression.accepting_exp and not paused:
			break
	await frames(10)
	flow.progression.rng.seed = 52
	await offer_tricks()
	if failures.is_empty():
		state.vigor = 63
		state.snacks = 12
		var supply: Resource = load("res://data/routes/first_chapter_events.tres").get_event(&"chapter1_supply")
		await offer_event(supply, "supply", 1)
		if actions.get("supply", {}).get("after", []) != [44, 100, 37]:
			failures.append("Supply result differs")
		state.chapter = 3
		var moon: Resource = load("res://data/levels/events.tres").get_event(&"moon_pool")
		await offer_event(moon, "lake", 0)
		if actions.get("lake", {}).get("after", []) != [100, 100, 47]:
			failures.append("Lake result differs")
		state.chapter = 1
		for i in 2:
			flow.progression.apply_trick(flow.progression.get_deck().get_trick(&"bark"))
		var route: Resource = load("res://game/progression/build_routes.gd").event_for(&"knight")
		await offer_event(route, "route", 1)
		actions.route["actual_route"] = str(state.run_route)
		actions.route["bark"] = state.active_tricks.count(&"bark")
		actions.route["pounce"] = state.active_tricks.count(&"pounce")
		if actions.route.actual_route != "vanguard" or actions.route.bark != 3 or actions.route.pounce != 1:
			failures.append("Route starter receipt differs")
	var record := {"width": width, "offers": checks, "actions": actions, "failures": failures,
		"fixture": "One production 1-1 arena. Staged five ranks, bonus selections, supply, third-chapter lake and capped starter route. All five commits use normal viewport clicks."}
	var f := FileAccess.open(out.path_join("cards-%d.json" % width), FileAccess.WRITE)
	f.store_line(JSON.stringify(record, "\t"))
	f.close()
	print("CARD_FIELD_BOOK ", width, " ", checks.size(), " ", actions, " failures ", failures)
	flow.queue_free()
	paused = false
	await frames(4)
	quit(0 if failures.is_empty() else 1)
