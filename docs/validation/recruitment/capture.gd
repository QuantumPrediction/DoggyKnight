extends Node
## Replay the same two-clear checkpoint. Only the combat waves are fast-forwarded.
const Store := preload("res://game/flow/visit_save_store.gd")
var width := 360
var captures := OS.get_environment("CAPTURE_DIR")

func _ready() -> void:
	run.call_deferred()

func run() -> void:
	if OS.has_environment("SCREEN_WIDTH"):
		width = int(OS.get_environment("SCREEN_WIDTH"))
	get_window().size = Vector2i(width, 844 if width == 390 else 640)
	SafeArea.simulate_notch = width == 390
	TranslationServer.set_locale("zh_TW")
	var before := FileAccess.get_sha256("user://save.json")
	var flow_script: Script = load("res://game/flow/flow_main.gd")
	var candidate := flow_script.get_script_method_list().any(
		func(method: Dictionary) -> bool: return method.name == &"_recruit_from_report")
	var flow: FlowMain
	if candidate:
		var visit: Node = preload("res://game/flow/field_visit.tscn").instantiate()
		add_child(visit)
		flow = visit.get_node("Main")
	else:
		var store := Store.new()
		var profile := ProfileState.defaults()
		RunAccess.begin(profile, &"golden_knight", "story", 1, "guest-recruit")
		for stage in ["1-1", "1-2"]:
			JourneyProgression.award_clear(profile, "guest-recruit", stage)
		store.write_data({"profile":profile,"chapter":1,"level_index":2,"hero_class":"knight","tutorial_done":true,"guard_lesson_done":true})
		flow = preload("res://game/flow/main.tscn").instantiate()
		flow.save_store = store
		add_child(flow)
		flow.continue_game()
	for t in 4800:
		await get_tree().process_frame
		for box in get_tree().get_nodes_in_group(&"dialogue_box"):
			if box.is_active():
				box.skip()
		if flow.is_event_open():
			EventBus.event_chosen.emit(flow.get_open_event_id(), 0)
		elif flow.is_trick_choice_open():
			var offer := flow.progression.get_current_offer()
			if not offer.is_empty():
				EventBus.trick_chosen.emit(offer[0].id)
		elif flow.state == FlowMain.State.LEVEL:
			for enemy in get_tree().get_nodes_in_group(&"enemy"):
				if enemy is EnemyBase:
					enemy.take_damage(9999)
		if flow.state == FlowMain.State.RESULTS and not flow.is_switching():
			var screen := flow.get_screen()
			for frame in 165:
				await get_tree().process_frame
			var report := flow.get_last_result()
			var ok: bool = report.level_id == &"1-3" and int(GameState.profile.hero_shards) == 30
			await frame_at("ready")
			if candidate:
				var button := screen.find_child("RecruitHero", true, false) as Button
				var scroll := screen.find_child("ReportScroll", true, false) as ScrollContainer
				if button == null or not button.is_visible_in_tree():
					get_tree().quit(2)
					return
				var region := button.get_global_rect()
				ok = ok and scroll.get_global_rect().encloses(region) and SafeArea.get_safe_rect().encloses(region)
				await tap(button)
				var cancel := screen.find_child("CancelRecruit", true, false) as Button
				ok = ok and cancel.is_visible_in_tree() and GameState.profile.hero_shards == 30
				await frame_at("confirm")
				await tap(cancel)
				ok = ok and GameState.profile.hero_shards == 30 and not cancel.is_visible_in_tree()
				await tap(button)
				await tap(button)
				var saved: Dictionary = flow.save_store.read().profile
				ok = ok and saved.hero_shards == 0 and saved.ownership.earned == ["moon_sage"] and saved.active_run.character_id == "golden_knight"
				ok = ok and not button.is_visible_in_tree() and screen.journey_receipt.text.contains(Characters.display_name(&"moon_sage"))
				await frame_at("joined")
			ok = ok and before.length() == 64 and FileAccess.get_sha256("user://save.json") == before
			print("RECRUIT ", JSON.stringify({"candidate":candidate,"level":report.level_id,"ok":ok,"shards":GameState.profile.hero_shards,"regular_save_unchanged":FileAccess.get_sha256("user://save.json")==before,"receipt":screen.journey_receipt.text}))
			get_tree().quit(0 if ok else 2)
			return
	get_tree().quit(3)

func frame_at(label: String) -> void:
	if captures.is_empty():
		return
	RenderingServer.force_draw(false)
	var path := captures.path_join("%d-%s.png" % [width,label])
	if get_viewport().get_texture().get_image().save_png(path) != OK:
		push_error("Capture write failed")
		get_tree().quit(3)

func tap(button: Button) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = button.get_global_rect().get_center()
		event.pressed = pressed
		get_viewport().push_input(event, true)
	for f in 6:
		await get_tree().process_frame
