extends SceneTree

var results := {}
var counts := {"finished": 0, "closed": 0}
var states: Node

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await process_frame

func focus_name() -> String:
	var owner := root.gui_get_focus_owner()
	return str(owner.name) if owner else ""

func click(kind: String, point := Vector2(90, 160)) -> void:
	for down in [true, false]:
		var ev: InputEvent
		if kind == "touch":
			var t := InputEventScreenTouch.new()
			t.position = point
			t.index = 0
			t.pressed = down
			ev = t
		elif kind == "mouse":
			var m := InputEventMouseButton.new()
			m.position = point
			m.global_position = point
			m.button_index = MOUSE_BUTTON_LEFT
			m.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
			m.pressed = down
			ev = m
		elif kind == "pad_a":
			var j := InputEventJoypadButton.new()
			j.button_index = JOY_BUTTON_A
			j.pressed = down
			ev = j
		else:
			var k := InputEventKey.new()
			k.keycode = {"enter":KEY_ENTER, "space":KEY_SPACE, "down":KEY_DOWN, "up":KEY_UP, "tab":KEY_TAB}[kind]
			k.physical_keycode = k.keycode
			k.pressed = down
			ev = k
		root.push_input(ev, true)
		await frames(1)

func bank() -> Dictionary:
	return {"vigor":states.vigor,"satisfaction":states.satisfaction,"snacks":states.snacks,"bonus":states.next_level_bonus}

func check_camp(ch: int, capped: bool) -> void:
	states.chapter = ch
	states.level_index = 1
	states.vigor = states.player_stats.max_vigor if capped else 5
	states.satisfaction = 100 if capped else 10
	states.snacks = 0
	states.next_level_bonus = 0.0
	var camp = load("res://game/camp/camp.tscn").instantiate()
	root.add_child(camp)
	await frames(3)
	camp.skip_story()
	for i in 100:
		if not camp.is_story_playing():
			break
		await frames(1)
	await frames(50)
	var game_key: String = camp.current_minigame_scene().resource_path.get_file().get_basename()
	var row := {"chapter":ch,"which":game_key,"capped":capped,"menu_before":camp.is_menu_visible(),"focus_before":focus_name(),"starting_bank":bank()}
	counts = {"finished":0,"closed":0}
	camp.minigame_closed.connect(func(_score: int, _grade: int) -> void: counts.closed += 1)
	var button: Button = camp.get("_minigame_button")
	await click("down")
	row["focus_on_arrow_before_entry"] = focus_name()
	await click("up")
	row["focus_on_reverse_arrow_before_entry"] = focus_name()
	var opening: String = {1:"enter",2:"pad_a",4:"space"}[ch]
	row["entry_control"] = opening
	await click(opening)
	if camp.get_minigame() == null:
		row["entry_control_opened"] = false
		await click("mouse", button.get_global_rect().get_center())
	else:
		row["entry_control_opened"] = true
	var mini = camp.get_minigame()
	if mini == null:
		row["error"] = "cannot open minigame via focus or button"
		results.camps.append(row)
		camp.queue_free()
		await frames(4)
		return
	mini.finished.connect(func(_score: int, _grade: int) -> void: counts.finished += 1)
	var begin := Engine.get_physics_frames()
	while mini.state != 5 and Engine.get_physics_frames()-begin < 3000:
		await frames(1)
	row["reached_results"] = mini.state == 5
	row["early_wait_sec"] = snappedf(mini.get_state_time(), 0.001)
	await click("touch")
	row["early_touch_closed"] = camp.get_minigame() == null
	if row.early_touch_closed:
		row["error"] = "early dismissal"
		results.camps.append(row)
		camp.queue_free()
		await frames(4)
		return
	while mini.get_state_time() < mini.config.results_min_sec + 0.15:
		await frames(1)
	row["minimum_seconds"] = mini.config.results_min_sec
	row["first_test_seconds"] = snappedf(mini.get_state_time(),0.001)
	row["result_bank"] = bank()
	row["award"] = mini.rewards.duplicate()
	row["display"] = mini.get("_results_reward_label").text
	row["grade"] = mini.grade
	var labels: Array[String] = []
	var visible_actions: Array[String] = []
	for control in mini.get("_results_box").get_children():
		if control is Label and control.is_visible_in_tree() and not control.text.is_empty():
			labels.append(control.text)
	for child in mini.find_children("*","BaseButton",true,false):
		if child.is_visible_in_tree():
			visible_actions.append(str(child.name))
	row["result_labels"] = labels
	row["visible_buttons"] = visible_actions
	var inputs := {}
	for method in ["enter","space","pad_a","touch"]:
		if camp.get_minigame() == null:
			break
		await click(method)
		inputs[method] = {"dismissed":camp.get_minigame() == null, "focus":focus_name()}
	row["after_input"] = inputs
	await frames(60)
	row["menu_after"] = camp.is_menu_visible()
	row["focus_after_animation"] = focus_name()
	row["bank_after"] = bank()
	await click("down")
	row["focus_after_arrow"] = focus_name()
	await click("up")
	row["focus_after_reverse_arrow"] = focus_name()
	await click("tab")
	row["focus_after_tab"] = focus_name()
	await click("enter")
	row["enter_reopens_from_returned_menu"] = camp.get_minigame() != null
	row["signal_count"] = counts.duplicate()
	results.camps.append(row)
	camp.queue_free()
	await frames(8)

func pause_state(ui: Node, key: String) -> Dictionary:
	var b: Button = ui.get(key + "_button")
	var t := b.icon as AtlasTexture
	var r := t.region
	return {"flag":states.get(key + "_on"),"label":b.text,"atlas_rect":[r.position.x,r.position.y,r.size.x,r.size.y]}

func check_pause() -> void:
	var bus := root.get_node("EventBus")
	var pause_scene = load("res://ui/pause/pause.tscn").instantiate()
	root.add_child(pause_scene)
	await frames(4)
	bus.game_paused.emit(true)
	await frames(30)
	var p := {"focus_on_open":focus_name(),"changes":{}}
	for key: String in ["sound","music","haptics"]:
		var button: Button = pause_scene.get(key+"_button")
		var original := pause_state(pause_scene,key)
		await click("mouse", button.get_global_rect().get_center())
		var after := pause_state(pause_scene,key)
		await click("enter")
		var again := pause_state(pause_scene,key)
		p.changes[key] = {"start":original,"mouse":after,"focus":focus_name(),"enter":again}
	results["pause"] = p
	bus.game_paused.emit(false)
	pause_scene.queue_free()
	await frames(8)

func run() -> void:
	root.size = Vector2i(360,640)
	TranslationServer.set_locale("zh_TW")
	await frames(3)
	states = root.get_node("GameState")
	node_added.connect(func(n: Node) -> void:
		var script := n.get_script() as Script
		if script != null and script.resource_path.begins_with("res://game/minigames/") and script.resource_path.ends_with("_minigame.gd"):
			var cfg: Resource = n.get("config").duplicate()
			cfg.set("rng_seed",461)
			n.set("config",cfg))
	results={"minigame_rng_seed":461,"version":Engine.get_version_info().string,"viewport":str(root.get_visible_rect().size),"camps":[],"method":"Three real camp stops, fresh isolated profile, no game actions during the 15-second minigame. Root viewport receives key, virtual gamepad, mouse and touch events. No physical controller or screen."}
	for ch in [1,2,4]:
		await check_camp(ch,true)
	await check_camp(1,false)
	await check_pause()
	if OS.get_cmdline_user_args().size() == 1:
		var f := FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
		f.store_string(JSON.stringify(results,"  ")+"\n")
		f.close()
	print("SURFACE_AUDIT_DONE ",results.camps.size())
	quit()
