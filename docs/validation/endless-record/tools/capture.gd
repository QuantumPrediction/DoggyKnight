extends SceneTree
## Isolated UI fixture. Counters are staged; damage, results, spending and navigation use production code.

var destination := OS.get_environment("TRIAL_CAPTURE_OUT")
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

func shoot() -> void:
	var screen: Control = main.get_screen()
	var area: Rect2 = safe.get_safe_rect()
	var r := {"case":label, "device":device, "safe_px":px(area), "result":main.get_last_result(), "buttons":{}, "labels":[], "record_labels":[], "record_px":[], "disk_best":main.save_store.read().get("endless_best",-1)}
	var panel := screen.get("_panel") as Control
	var folio := screen.find_child("EndlessRecord",true,false) as Control
	r.panel_px = px(panel.get_global_rect())
	expect(area.grow(1).encloses(panel.get_global_rect()), "panel extends outside safe area")
	if folio != null and folio.is_visible_in_tree():
		r.record_px = px(folio.get_global_rect())
	for child in screen.find_children("*","Label",true,false):
		var line := child as Label
		if line.is_visible_in_tree():
			r.labels.append(line.text)
			if folio != null and folio.is_ancestor_of(line):
				r.record_labels.append({"text":line.text,"path":str(folio.get_path_to(line)),"rect_px":px(line.get_global_rect())})
				expect(area.grow(1).encloses(line.get_global_rect()), "record text outside safe area")
	var rects: Array[Rect2] = []
	for name in ["retry_button","title_button","revive_button"]:
		var b := screen.get(name) as Button
		if b.is_visible_in_tree():
			var rect := b.get_global_rect()
			r.buttons[name] = {"text":b.text,"rect_px":px(rect)}
			expect(area.grow(1).encloses(rect) and not b.disabled, "unsafe or inactive " + str(name))
			expect(rect.size.y>=22, "short button " + str(name))
			for other in rects:
				expect(not rect.intersects(other),"overlapping buttons")
			rects.append(rect)
	if native:
		await RenderingServer.frame_post_draw
		var path := destination.path_join(device+"-"+label+".png")
		var frame := root.get_texture().get_image()
		expect(frame != null and frame.get_size() == root.size,"invalid physical capture size")
		if frame != null:
			expect(frame.save_png(path)==OK, "PNG write")
			r.png_sha256 = FileAccess.get_sha256(path)
	records.append(r)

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
	screen.set_tip(1)
	await frames(8)
	return true

func trial(id: String, prior: int, waves: int, snacks: int, action: String) -> void:
	label = id
	seed(663)
	main = main_scene.instantiate()
	main.rng_seed = 663
	main.save_path = "user://record-%s-%s.json" % [device,id]
	root.add_child(main)
	if not await wait_state("title"):
		await dispose()
		return
	game.endless_best = prior
	game.snacks = snacks
	game.tutorial_done = true
	game.guard_lesson_done = true
	game.chapters_cleared = 2
	game.chapter_cleared = true
	if id == "story":
		game.mode = &"story"
		main.call("_start_level",0,false)
	else:
		main.start_endless()
	if not await wait_state("playing") or not await defeat(waves):
		await dispose()
		return
	var result: Dictionary = main.get_last_result()
	expect(result.kills == 11 and int(result.time_sec) == 68,"elapsed or kills")
	if id != "story":
		expect(result.endless_wave == waves and result.endless_best == maxi(prior,waves),"wave or personal best")
		expect(result.endless_new_best == (waves>prior),"new record flag")
		expect(main.save_store.read().endless_best==maxi(prior,waves),"saved personal best")
	expect(result.can_revive == (snacks>0),"revive eligibility")
	await shoot()
	await click(action)
	if action == "revive_button":
		expect(await wait_state("playing"),"revive did not resume")
		expect(game.snacks==snacks-int(result.revive_cost),"revive debit")
		var player: Node = main.get_session().get_player()
		for i in 260:
			if player.invuln_left<=0: break
			await process_frame
		label = "second-down"
		if await defeat(waves+1):
			var next: Dictionary = main.get_last_result()
			expect(not next.can_revive and next.endless_wave == waves+1,"second down / revive availability")
			await shoot()
			await click("title_button")
			expect(await wait_state("title"),"title after second down")
	elif action == "retry_button":
		expect(await wait_state("playing"),"retry did not enter play")
		expect(main.get_session().waves_cleared==0,"retry failed to reset wave count")
	else:
		expect(await wait_state("title"),"return to title")
	if action != "revive_button":
		expect(game.snacks==snacks,"unexpected spending")
	await dispose()

func dispose() -> void:
	main.queue_free()
	await frames(6)
	paused = false

func go() -> void:
	main_scene = load("res://game/flow/main.tscn")
	game = root.get_node("GameState")
	TranslationServer.set_locale("zh_TW")
	for size in [Vector2i(360,640), Vector2i(390,844)]:
		root.size = size
		safe.simulate_notch = size.x == 390
		device = "notch390" if safe.simulate_notch else "base360"
		await frames(3)
		for c in [["below",41,37,0,"title_button"],["record",41,43,0,"retry_button"],["tie",41,41,0,"title_button"],["first",0,1,0,"title_button"],["zero",0,0,0,"title_button"],["zero-prior",41,0,0,"title_button"],["revive-offer",41,43,500,"revive_button"],["story",0,0,0,"title_button"]]:
			await trial(c[0],c[1],c[2],c[3],c[4])
	safe.simulate_notch = false
	var out := FileAccess.open(destination.path_join("observations.json"),FileAccess.WRITE)
	out.store_string(JSON.stringify({"engine":Engine.get_version_info().string,"display":DisplayServer.get_name(),"native":native,"records":records,"clicks":controls_clicked,"failures":failures},"\t")+"\n")
	out.close()
	print("NATIVE_RECORD_RESULT ",records.size()," / ", failures)
	quit(0 if failures.is_empty() else 1)
