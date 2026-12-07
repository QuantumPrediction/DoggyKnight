extends SceneTree
## Isolated UI fixture. Counters are staged; damage, results, spending and navigation use production code.

var destination := OS.get_environment("RECOVERY_OUT")
var native := DisplayServer.get_name() != "headless"
var safe := load("res://core/safe_area.gd")
var main_scene: PackedScene
var main: Node
var game: Node
var records: Array = []
var failures: Array = []
var label := ""
var device := ""
var controls_clicked: Array = []

func _initialize() -> void:
	call_deferred("go")

func frames(n: int) -> void:
	for _i in n:
		await process_frame

func expect(value: bool, detail: String) -> void:
	if not value:
		failures.append([device, label, detail])

func wait_state(wanted: String) -> bool:
	for _i in 240:
		var active: Node = main.get_screen()
		if wanted == "failure" and active != null and active.scene_file_path == "res://ui/screens/failure.tscn":
			return true
		if wanted == "title" and active != null and active.scene_file_path == "res://ui/screens/title.tscn" and not main.is_switching():
			return true
		if wanted == "playing" and main.get_session() != null and not main.is_switching() and main.get_session().state == main.get_session().State.PLAYING:
			return true
		await process_frame
	expect(false, "State timeout: " + wanted)
	return false

func px(rect: Rect2) -> Array:
	var r: Rect2 = root.get_stretch_transform() * rect
	return [r.position.x,r.position.y,r.size.x,r.size.y]

func click(name: String) -> void:
	var screen: Control = main.get_screen()
	var button := screen.get(name) as Button
	expect(button != null and button.is_visible_in_tree() and not button.disabled, "click unavailable " + name)
	var at := button.get_global_rect().get_center()
	var point := root.get_stretch_transform() * at
	controls_clicked.append({"device":device,"case":label,"action":name,"point_px":[point.x,point.y]})
	var motion := InputEventMouseMotion.new()
	motion.position = at
	motion.global_position = at
	root.push_input(motion,true)
	for down in [true,false]:
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.position = at
		press.global_position = at
		press.pressed = down
		root.push_input(press,true)
	await frames(2)

func defeat(waves: int) -> bool:
	var session: Node = main.get_session()
	session.waves_cleared = waves
	session.kills = 11
	session.time_sec = 68.0
	session.get_player().take_damage(99999)
	if not await wait_state("failure"):
		return false
	var screen: Control = main.get_screen()
	# Fix Merlin's ordinary tip and decorative phase across the paired takes.
	screen.set_tip(2)
	await frames(8)
	return true

func key(code: Key, down: bool, echo := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	event.echo = echo
	root.push_input(event,true)

func pad(index: JoyButton, down: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 1
	event.button_index = index
	event.pressed = down
	root.push_input(event,true)

func touch(button: Button) -> void:
	for down in [true,false]:
		var event := InputEventScreenTouch.new()
		event.pressed = down
		event.index = 0
		event.position = root.get_final_transform() * button.get_global_rect().get_center()
		Input.parse_input_event(event)
		Input.flush_buffered_events()

func shoot() -> void:
	var page: Control = main.get_screen()
	var focus := root.gui_get_focus_owner()
	var r := {"device":device,"case":label,"result":main.get_last_result(),"wallet":int(game.snacks),
		"focus":str(focus.name) if focus != null else "", "buttons":{}, "notes":{}, "steady":0}
	var area: Rect2 = safe.get_safe_rect()
	r.panel = px((page.get("_panel") as Control).get_global_rect())
	r.safe = px(area)
	var buttons: Array[Button] = []
	for k in ["revive_button","retry_button","title_button"]:
		var b := page.get(k) as Button
		if b.is_visible_in_tree():
			buttons.append(b)
			r.buttons[b.name] = {"text":b.text,"rect":px(b.get_global_rect())}
			expect(area.grow(0.02).encloses(b.get_global_rect()), "action outside safe area")
	for k in ["RestLocation","WalletNow","StoryWaves","ReviveHint","RecordStatus","WavesCleared","Tip"]:
		var line := page.find_child(k,true,false) as Label
		if line != null and line.is_visible_in_tree():
			r.notes[k] = line.text
	var scroll := page.find_child("RestNotes",true,false) as ScrollContainer
	if scroll != null:
		r.notes_scroll = scroll.get_v_scroll_bar().max_value - scroll.get_v_scroll_bar().page
		expect(r.notes_scroll == 0, "common recovery page needs scrolling")
		expect(r.focus == "RetryButton", "unpaid retry should own initial focus")
		expect(r.notes.WalletNow == tr("UI_RECOVERY_POUCH") % int(game.snacks),"on-hand balance")
		var result: Dictionary = r.result
		if result.can_revive:
			expect(r.notes.ReviveHint == tr("UI_RECOVERY_AFTER") % (int(game.snacks)-int(result.revive_cost)),"post-spend balance")
		elif label.ends_with("spent"):
			expect(r.notes.ReviveHint == tr("UI_RECOVERY_USED_ENDLESS" if result.mode == "endless" else "UI_RECOVERY_USED_STORY"), "used life")
		else:
			expect(r.notes.ReviveHint == tr("UI_RECOVERY_SHORT") % [result.revive_cost,int(result.revive_cost)-int(game.snacks)],"affordability")
		if result.mode == "story":
			expect(r.notes.RestLocation == tr(str(result.level_name)),"true room")
			expect(r.notes.StoryWaves == tr("UI_RECOVERY_WAVES") % [main.get_session().waves_cleared,main.get_session().spawner.total_waves()],"waves")
		if label == "story-short":
			expect(r.buttons.RetryButton.text == tr("UI_RECOVERY_RETRY_WALLET") % 7,"correct checkpoint")
			expect(int(main.save_store.read().snacks) == 7 and result.snacks_earned==5,"the extra five are unbanked")
	if native:
		RenderingServer.force_draw(false)
		var frame := root.get_texture().get_image()
		expect(frame != null and frame.get_size()==root.size, "native viewport")
		var path := destination.path_join(device+"-"+label+".png")
		expect(frame.save_png(path)==OK,"PNG write")
		r.sha256 = FileAccess.get_sha256(path)
	for n in 30:
		await frames(1)
		var stationary := true
		for button in buttons:
			if px(button.get_global_rect()) != r.buttons[button.name].rect:
				stationary = false
		r.steady += int(stationary)
	if scroll != null:
		expect(r.steady == 30,"button hit area moves while idle")
	records.append(r)

func run_case(endless: bool, funded: bool) -> void:
	label = ("trial" if endless else "story") + ("-funded" if funded else "-short")
	seed(7490)
	main = main_scene.instantiate()
	main.rng_seed = 7490
	main.save_path = "user://recovery-%s-%s.json" % [device,label]
	root.add_child(main)
	if not await wait_state("title"):
		return
	game.snacks = 64 if funded else 7
	game.chapters_cleared = 2
	game.chapter_cleared = true
	game.tutorial_done = true
	game.guard_lesson_done = true
	game.endless_best = 5
	if endless:
		main.start_endless()
	else:
		game.mode = &"story"
		main.call("_start_level",0,false)
	if not await wait_state("playing"):
		return
	if not endless and not funded:
		var session: Node = main.get_session()
		session.arena.spawn_snack(session.get_player().global_position, 5)
		for i in 180:
			if int(game.snacks)==12:
				break
			await process_frame
		expect(int(game.snacks)==12,"physical snack pickup")
	if not await defeat(2 if endless else 1): return
	await shoot()
	var page: Control = main.get_screen()
	var candidate := page.find_child("WalletNow",true,false) != null
	var cost := int(main.get_last_result().revive_cost)
	if candidate:
		key(KEY_ENTER,false)
		await frames(1)
		expect(main.get_screen()==page,"orphaned confirm release")
	if funded:
		if candidate:
			if device == "notch390":
				pad(JOY_BUTTON_DPAD_UP,true)
				pad(JOY_BUTTON_DPAD_UP,false)
				pad(JOY_BUTTON_A,true)
				pad(JOY_BUTTON_A,false)
			else:
				key(KEY_UP,true)
				key(KEY_UP,false)
				key(KEY_ENTER,true)
				key(KEY_ENTER,true,true)
				key(KEY_ENTER,false)
		else:
			await click("revive_button")
		if not await wait_state("playing"): return
		expect(game.snacks==64-cost,"single revive debit")
		expect(main.get_session().waves_cleared==(2 if endless else 1),"same wave after revive")
		records.back().outcome = ["revive",game.snacks,main.get_session().waves_cleared]
		var player: Node = main.get_session().get_player()
		for i in 320:
			if player.invuln_left<=0: break
			await process_frame
		label = ("trial" if endless else "story") + "-spent"
		if not await defeat(3 if endless else 1): return
		await shoot()
		if device=="notch390":
			touch(main.get_screen().get("title_button"))
		else:
			await click("title_button")
		if not await wait_state("title"): return
		records.back().outcome = ["title",game.snacks,main.save_store.read().get("endless_best",-1)]
	else:
		if candidate:
			key(KEY_ENTER,true)
			key(KEY_ENTER,false)
		else:
			await click("retry_button")
		if not await wait_state("playing"): return
		expect(game.snacks==7 and main.get_session().waves_cleared==0,"entry checkpoint")
		records.back().outcome = ["retry",game.snacks,main.get_session().waves_cleared]
	main.queue_free()
	await frames(5)

func go() -> void:
	main_scene = load("res://game/flow/main.tscn")
	game = root.get_node("GameState")
	TranslationServer.set_locale("zh_TW")
	for size: Vector2i in [Vector2i(360,640),Vector2i(390,844)]:
		root.size = size
		safe.simulate_notch = size.x==390
		device = "notch390" if safe.simulate_notch else "base360"
		await frames(3)
		for endless in [false,true]:
			for funded in [false,true]:
				await run_case(endless,funded)
	var file := FileAccess.open(destination.path_join("recovery.json"),FileAccess.WRITE)
	file.store_line(JSON.stringify({"native":native,"screens":records,"failures":failures},"  "))
	file.close()
	print("RECOVERY_PAGES ",records.size()," failures ",failures)
	quit(int(not failures.is_empty() or records.size()!=12))
