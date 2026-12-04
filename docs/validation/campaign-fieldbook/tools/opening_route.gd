extends SceneTree
## Reuse the v23 title/class, two real results, targetable-enemy and bank observations.
## Supply -- width seed absolute-output-directory. Empty XDG profile for every case.

const OLD := "res://docs/validation/training-manual/tools/opening-rewards.gd"
var width: int
var start_seed: int
var out: String
var flow: Node
var state: Node
var notes: Array[String] = []
var chosen: Array = []
var offers: Array = []
var presses: Array = []
var rooms: Array = []
var kills: int = 0
const FIELDS := ["EarnedSnacks", "SnackBalance", "SnackBreakdown", "Coins", "Gems", "Shards", "RelicStatus", "RelicName"]

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n: await process_frame

func mouse(at: Vector2, button_id: MouseButton) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = at
		event.global_position = at
		event.button_index = button_id
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if down and button_id == MOUSE_BUTTON_LEFT else 0
		event.pressed = down
		root.push_input(event, true)
		await frames(2)

func click(button: Button) -> void:
	await mouse(button.get_global_rect().get_center(), MOUSE_BUTTON_LEFT)

func finger(at: Vector2, down: bool) -> void:
	var touch := InputEventScreenTouch.new()
	touch.index = 0
	touch.pressed = down
	touch.position = at
	Input.parse_input_event(touch)
	Input.flush_buffered_events()

func swipe(area: Rect2) -> void:
	var transform := root.get_final_transform()
	var a := transform * (area.position + area.size * Vector2(.55,.85))
	var b := transform * (area.position + area.size * Vector2(.55,.15))
	var previous := a
	finger(a,true)
	await frames(2)
	for step in range(1,13):
		var p := a.lerp(b,float(step)/12.0)
		var move := InputEventScreenDrag.new()
		move.index = 0
		move.position = p
		move.relative = p - previous
		move.screen_relative = move.relative
		move.velocity = move.relative * 60.0
		move.screen_velocity = move.velocity
		Input.parse_input_event(move)
		Input.flush_buffered_events()
		await frames(1)
		previous = p
	finger(b,false)
	await frames(30)

func box(rect: Rect2) -> Array:
	return [snappedf(rect.position.x,.01),snappedf(rect.position.y,.01),snappedf(rect.size.x,.01),snappedf(rect.size.y,.01)]

func snap(id: String) -> void:
	if DisplayServer.get_name() == "headless":
		notes.append("Renderer missing")
		return
	RenderingServer.force_draw(false)
	var picture := root.get_texture().get_image()
	if not picture or picture.get_size() != root.size or picture.save_png(out.path_join(id + ".png")) != OK:
		notes.append("Missing capture " + id)

func observe_choices() -> void:
	var bus := root.get_node("EventBus")
	bus.trick_offered.connect(func(options: Array) -> void:
		var ids: Array = []
		for opt in options: ids.append(str(opt.id))
		offers.append(["trick",ids]))
	bus.event_offered.connect(func(id: StringName, options: Array) -> void: offers.append(["event",str(id),options.duplicate(true)]))
	bus.trick_chosen.connect(func(id: StringName) -> void: chosen.append(["trick",str(id)]))
	bus.event_chosen.connect(func(id: StringName, idx: int) -> void: chosen.append(["event",str(id),idx]))

func clear_to(id: String) -> bool:
	for tick in 14000:
		await process_frame
		var screen: Control = flow.get_screen()
		if is_instance_valid(screen) and screen.scene_file_path == "res://ui/screens/results.tscn" and flow.get_last_result().get("level_id","") == id:
			return true
		var skipped := false
		for dialog in get_nodes_in_group(&"dialogue_box"):
			if dialog.is_active():
				dialog.skip()
				skipped = true
				break
		if skipped: continue
		if flow.is_choice_open():
			var picker: Node = flow.get_trick_choice()
			if is_instance_valid(picker) and picker.visible and not picker.cards.is_empty():
				await frames(38)
				OS.delay_msec(450)
				var first: Button = picker.cards[0]
				var marker := chosen.size()
				var expected: Array = ["event",str(picker.event_id),0] if flow.is_event_open() else ["trick",str(picker.get("_ids")[0])]
				if presses.size() < 2: snap("offer-%d" % presses.size())
				await click(first)
				var emitted := chosen.slice(marker)
				presses.append({"requested":expected,"emitted":emitted})
				if emitted.count(expected) != 1:
					notes.append("Unexpected first choice at " + id)
					return false
			continue
		for enemy in get_nodes_in_group(&"enemy"):
			if enemy.has_method(&"is_targetable") and enemy.is_targetable():
				enemy.take_damage(9999)
				kills += 1
	notes.append("Room did not finish " + id)
	return false

func observe_room(id: String, entry: int) -> void:
	var screen: Control = flow.get_screen()
	var raw: Dictionary = flow.get_last_result()
	var scroll := screen.find_child("ReportScroll",true,false) as ScrollContainer
	var bank: Dictionary = flow.save_store.read()
	var safe: Rect2 = load("res://core/safe_area.gd").get_safe_rect()
	var area := scroll.get_global_rect()
	var action: Button = screen.continue_button
	var foot: Label = screen.footer_label
	var initial := action.get_global_rect()
	var receipt: Dictionary = {}
	for key in FIELDS:
		var label := screen.find_child(key,true,false) as Label
		if label != null and label.is_visible_in_tree():
			var r := label.get_global_rect()
			receipt[key] = {"text":label.text,"rect":box(r),"first_view":safe.encloses(r) and (not scroll.is_ancestor_of(label) or area.encloses(r))}
	var row := {"level":id,"entry_balance":entry,"in_memory_balance":state.snacks,"result":raw.duplicate(true),"save":bank,"receipt":receipt,
		"action_text":action.text,"action_rect":box(initial),"footer_first_view":area.encloses(foot.get_global_rect()),
		"action_in_safe":safe.encloses(initial),"scroll_rect":box(area)}
	if raw.snacks_earned + entry != state.snacks or bank.get("snacks",-1) != state.snacks or raw.snacks != state.snacks:
		notes.append("Unbalanced settlement " + id)
	snap(id + "-first")
	var fired: Array = []
	var observer := func() -> void: fired.append(true)
	screen.connect("continue_pressed",observer)
	await swipe(area)
	if not is_instance_valid(screen) or flow.get_screen() != screen:
		notes.append("Swipe caused departure at " + id)
		return
	screen.disconnect("continue_pressed",observer)
	row["finger_scroll_offset"] = scroll.scroll_vertical
	row["footer_after_finger"] = area.encloses(foot.get_global_rect())
	row["accidental_departures"] = fired.size()
	row["button_after_finger"] = box(action.get_global_rect())
	for i in 8: await mouse(area.get_center(), MOUSE_BUTTON_WHEEL_UP)
	row["offset_reset_by_wheel"] = scroll.scroll_vertical
	for i in 8: await mouse(area.get_center(), MOUSE_BUTTON_WHEEL_DOWN)
	row["footer_after_wheel"] = area.encloses(foot.get_global_rect())
	row["button_after_wheel"] = box(action.get_global_rect())
	snap(id + "-scroll")
	rooms.append(row)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 3: quit(2); return
	width = int(args[0])
	start_seed = int(args[1])
	out = args[2]
	var profile := OS.get_environment("XDG_DATA_HOME")
	if width not in [360,390] or not out.is_absolute_path() or not profile.is_absolute_path() or not OS.get_user_data_dir().begins_with(profile + "/"): quit(2);return
	seed(start_seed)
	load("res://game/combat/loot.gd").seed_rng(start_seed + 200)
	TranslationServer.set_locale("zh_TW")
	root.size = Vector2i(360,640) if width == 360 else Vector2i(390,844)
	var safe = load("res://core/safe_area.gd")
	safe.simulate_notch = width == 390
	await frames(3)
	state = root.get_node("GameState")
	state.sound_on = false
	state.music_on = false
	state.haptics_on = false
	flow = load("res://game/flow/main.tscn").instantiate()
	flow.rng_seed = start_seed
	flow.save_path = "user://fieldbook-opening.json"
	if FileAccess.file_exists(flow.save_path): quit(2);return
	root.add_child(flow)
	observe_choices()
	await frames(80)
	var title: Control = flow.get_screen()
	await click(title.new_game_button)
	await frames(40)
	var classes: Node = title.get("_class_select")
	if not is_instance_valid(classes): push_error("No actual class selector");quit(2);return
	await click(classes.confirm_button)
	var balance: int = state.snacks
	for id: String in ["1-1","1-2"]:
		if not await clear_to(id): break
		await frames(180)
		await observe_room(id,balance)
		balance = state.snacks
		await click(flow.get_screen().continue_button)
	await frames(130)
	var camp: Node = flow.get_camp()
	var arrived := is_instance_valid(camp) and camp.scene_file_path == "res://game/camp/camp.tscn"
	if arrived:
		for dialog in get_nodes_in_group(&"dialogue_box"):
			if dialog.is_active(): dialog.skip()
		await frames(150)
		snap("camp")
	else: notes.append("Camp not reached")
	var result := {"seed":start_seed,"loot_seed":start_seed + 200,"resolution":[root.size.x,root.size.y],"safe":box(safe.get_safe_rect()),"notch":safe.simulate_notch,
		"engine":Engine.get_version_info().string,"display":DisplayServer.get_name(),"renderer":RenderingServer.get_video_adapter_name(),"rooms":rooms,
		"offers":offers,"chosen":chosen,"presses":presses,"accelerated_kills":kills,"reached_camp":arrived,"notes":notes}
	var file := FileAccess.open(out.path_join("run.json"),FileAccess.WRITE)
	file.store_line(JSON.stringify(result,"  "))
	file.close()
	flow.queue_free()
	await frames(8)
	print("OPENING_ROUTE ",width," ",start_seed," ",rooms.size()," ",notes)
	quit(0 if notes.is_empty() else 2)
