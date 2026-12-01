extends SceneTree
## Standalone observational fixture for a shipped game or its source. All player actions
## go through Window.push_input. Fixed 60 Hz advances actual actors; snapshots draw
## only the requested frames. Score, timer, grading and reward state are never set.
const SAFE := preload("res://core/safe_area.gd")
const RETURN_METHODS := ["enter", "space", "pad_a", "mouse", "touch"]
const ACTIVITIES := ["scroll","wake","fish"]
const CHAPTERS := [1,2,4]
const ACTIVE := 2
const RESULTS := 5

var data: Node
var cases: Array = []
var faults: Array = []
var out := OS.get_environment("CAMP_PROOF_OUT")
var edition := OS.get_environment("CAMP_PROOF_EDITION")
var width := OS.get_environment("CAMP_PROOF_WIDTH").to_int()
var limited_run := OS.get_environment("CAMP_PROOF_QUICK") == "1"
var counts: Dictionary
var transitions: Array
var action_count := 0

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await process_frame

func point(p: Vector2) -> Array:
	return [p.x,p.y]

func rect_array(rect: Rect2) -> Array:
	return [rect.position.x,rect.position.y,rect.size.x,rect.size.y]

func focus_name() -> String:
	var target := root.gui_get_focus_owner()
	return str(target.name) if is_instance_valid(target) else ""

func bank() -> Dictionary:
	return {"vigor":data.vigor,"satisfaction":data.satisfaction,"snacks":data.snacks,"bonus":data.next_level_bonus}

func input(kind: String, down: bool, at: Vector2, echo: bool = false) -> void:
	var event: InputEvent
	if kind == "touch":
		var finger := InputEventScreenTouch.new()
		finger.position = at
		finger.index = 0
		finger.pressed = down
		event = finger
	elif kind == "mouse":
		var mouse := InputEventMouseButton.new()
		mouse.position = at
		mouse.global_position = at
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		mouse.pressed = down
		event = mouse
	elif kind == "pad_a":
		var pad := InputEventJoypadButton.new()
		pad.button_index = JOY_BUTTON_A
		pad.pressed = down
		event = pad
	else:
		var key := InputEventKey.new()
		key.keycode = {"enter":KEY_ENTER,"space":KEY_SPACE,"down":KEY_DOWN,"up":KEY_UP}[kind]
		key.physical_keycode = key.keycode
		key.echo = echo
		key.pressed = down
		event = key
	root.push_input(event, true)
	action_count += 1

func click(kind: String, at := Vector2.ZERO) -> void:
	input(kind,true,at)
	await frames(1)
	input(kind,false,at)
	await frames(1)

func tap(at: Vector2) -> void:
	input("touch",true,at)
	input("touch",false,at)

func drag(before: Vector2, after: Vector2) -> void:
	var motion := InputEventScreenDrag.new()
	motion.index = 0
	motion.position = after
	motion.relative = after-before
	motion.screen_relative = motion.relative
	root.push_input(motion, true)
	action_count += 1

func play_input(mini: Node, key: String, tick: int, strength: float) -> void:
	if int(mini.state) != ACTIVE or float(mini.play_elapsed) > float(mini.config.duration_sec)*strength:
		return
	match key:
		"scroll":
			if tick%14 == 0 and int(mini.ink_state) == 0:
				var zone: Rect2 = mini.get("_swipe_zone")
				var start: Vector2 = zone.position + Vector2(zone.size.x*0.5,3)
				input("touch",true,start)
				var prev := start
				for j in range(1, 7):
					var next := start + Vector2(0,70.0*j/6.0)
					drag(prev, next)
					prev = next
				input("touch",false,prev)
		"wake":
			for lane in 3:
				var onset: float = mini.next_note_time(lane)
				if onset > 0 and float(mini.play_elapsed) >= onset-0.014:
					var pad: Rect2 = mini.pad_rect(lane)
					tap(pad.get_center())
		"fish":
			var target: Dictionary = mini.next_catch()
			if not target.is_empty() and tick%5 == 0:
				var zone: Rect2 = mini.touch_zone()
				tap(Vector2(target.x,zone.get_center().y))

func note_open(mini: Node) -> void:
	counts.opened += 1
	if counts.opened > 1: return
	mini.state_changed.connect(func(new_state): transitions.append(int(new_state)))
	mini.finished.connect(func(_score,_grade): counts.finished += 1)

func visible_controls(mini: Node) -> Array:
	var all: Array = []
	var box: Control = mini.get("_results_box")
	for node in mini.find_children("*", "Control", true, false):
		var c := node as Control
		if not c.is_visible_in_tree(): continue
		var evidence: Dictionary = {}
		if c is Label and box.is_ancestor_of(c) and not c.text.is_empty():
			evidence = {"type":"label","text":c.text}
			var f := c.get_theme_font(&"font")
			var line_width := 0.0
			for line in c.text.split("\n"):
				line_width = maxf(line_width,f.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,c.get_theme_font_size(&"font_size")).x)
			evidence["measured_text_width"] = line_width
		elif c is BaseButton:
			evidence = {"type":"button","text":c.text if c is Button else "", "disabled":c.disabled,"focused":c.has_focus()}
		elif c.name == &"Keepsake":
			evidence = {"type":"keepsake","texture":str(c.texture.atlas.resource_path if c.texture is AtlasTexture else c.texture.resource_path) if c is TextureRect and c.texture != null else ""}
			if c is TextureRect and c.texture is AtlasTexture: evidence["region"] = rect_array(c.texture.region)
		else:
			continue
		evidence["name"] = str(c.name)
		evidence["rect"] = rect_array(c.get_global_rect())
		if not c is Label and c.get_parent() is Control:
			evidence["parent"] = str(c.get_parent().name)
		all.append(evidence)
	return all

func screenshot(filename: String) -> Dictionary:
	if DisplayServer.get_name()=="headless": return {}
	RenderingServer.force_draw(false)
	var image := root.get_texture().get_image()
	if image == null or image.get_size() != root.size:
		faults.append("Invalid viewport image " + filename)
		return {}
	var file := out.path_join(filename+".png")
	if image.save_png(file) != OK:
		faults.append("Could not save " + filename)
		return {}
	return {"file":filename+".png","width":image.get_width(),"height":image.get_height(),"sha256":FileAccess.get_sha256(file)}

func persist() -> void:
	var f := FileAccess.open(out.path_join(str(width)+".json"),FileAccess.WRITE)
	f.store_line(JSON.stringify({"seed":461,"width":width,"simulated_notch":width==390,"edition":edition,"version":Engine.get_version_info().string,"driver":DisplayServer.get_name(),"faults":faults,"cases":cases},"",true,true))
	f.close()

func sample_case(activity: int, method_index: int) -> void:
	var key: String = ACTIVITIES[activity]
	var method: String = RETURN_METHODS[method_index]
	var tag := "%d-%s-%s"%[width,key,method]
	var capped: bool = method_index in [1,2]
	var unlimited: bool = method_index in [0,4]
	var strength: float = [1.0,0.40,0.0,1.0,0.0][method_index]
	data.chapter = CHAPTERS[activity]
	data.level_index = 1
	data.vigor = data.player_stats.max_vigor if capped else 95 if method_index==3 else 5
	data.satisfaction = 100 if capped else 97 if method_index==3 else 10
	data.snacks = 11
	data.next_level_bonus = 0.0
	var camp := (load("res://game/camp/camp.tscn") as PackedScene).instantiate()
	if unlimited:
		camp.config = camp.config.duplicate()
		camp.config.minigame_plays_per_visit = 0
	root.add_child(camp)
	await frames(3)
	camp.skip_story()
	for t in 100:
		if not camp.is_story_playing(): break
		await frames(1)
	await frames(48)
	counts = {"opened":0,"finished":0,"closed":0,"event":0,"snack":0}
	transitions = []
	var return_events: Array = []
	camp.minigame_opened.connect(note_open)
	camp.minigame_closed.connect(func(s,g): counts.closed += 1; return_events.append([s,g]))
	var bus := root.get_node("EventBus")
	var pay_event := func(_id,_score,_grade): counts.event += 1
	var snack_event := func(_n): counts.snack += 1
	bus.minigame_finished.connect(pay_event)
	bus.snacks_changed.connect(snack_event)
	var row: Dictionary = {"case":tag,"activity":key,"input":method,"unlimited":unlimited,"capped":capped,"strength":strength,"window":point(root.size),"safe":rect_array(SAFE.get_safe_rect()),"starting":bank(),"start_focus":focus_name(),"screens":{},"early":{}}
	cases.append(row)
	var entrance: Button = camp.get("_minigame_button")
	if not camp.is_menu_visible() or focus_name() != "MinigameButton":
		faults.append(tag+" camp entry not focused")
	var opening: String = ["enter","pad_a","space"][activity]
	await click(opening,entrance.get_global_rect().get_center())
	var mini: Node = camp.get_minigame()
	if mini == null or str(mini.config.minigame_id) != key:
		faults.append(tag+" couldn't enter via "+opening)
		persist()
		quit(2)
		return
	row["entry"] = opening
	var before_actions := action_count
	var play_ticks := 0
	var total_ticks := 0
	while int(mini.state) != RESULTS and total_ticks < 1700:
		if int(mini.state) == ACTIVE:
			if strength>0.0: play_input(mini,key,play_ticks,strength)
			play_ticks += 1
			if method_index==0 and play_ticks==330:
				row.screens["playing"] = screenshot(tag+"-playing")
		total_ticks += 1
		await frames(1)
	if int(mini.state) != RESULTS:
		faults.append(tag+" results timed out")
		persist()
		quit(2)
		return
	row["playing_ticks"] = play_ticks
	row["elapsed_ticks"] = total_ticks
	row["play_inputs"] = action_count-before_actions
	row["result_bank"] = bank()
	row["reward"] = mini.rewards.duplicate()
	row["score"] = mini.score
	row["grade"] = mini.grade
	row["transitions_to_result"] = transitions.duplicate()
	row["result_delay"] = mini.config.results_delay_sec
	row["min_sec"] = mini.config.results_min_sec
	var early_button := mini.find_child("ReturnToCamp",true,false) as BaseButton
	var safe_rect: Rect2 = SAFE.get_safe_rect()
	var outside := safe_rect.position + Vector2(2,3)
	var click_at: Vector2 = early_button.get_global_rect().get_center() if early_button != null else safe_rect.get_center()+Vector2(0,45)
	var held_at: Vector2 = outside if method == "touch" else click_at
	# A press starting before the minimum is held across the gate. A genuine
	# OS-style key echo is also sent after the gate; release must not dismiss.
	input(method,true,held_at)
	await frames(1)
	row.early["after_down_open"] = camp.get_minigame()==mini
	if camp.get_minigame()!=mini:
		faults.append(tag+" closed on early press")
		persist()
		quit(2)
		return
	while mini.get_state_time() < float(mini.config.results_min_sec) + 0.05:
		await frames(1)
	if method in ["enter","space"]:
		input(method,true,held_at,true)
	await frames(1)
	row.early["after_gate_and_echo_open"] = camp.get_minigame()==mini
	input(method,false,held_at)
	await frames(2)
	row.early["after_release_open"] = camp.get_minigame()==mini
	if camp.get_minigame()!=mini:
		faults.append(tag+" held early input dismissed without fresh press")
		persist()
		quit(2)
		return
	while float(mini.get_state_time()) < 1.65: await frames(1)
	row["at_seconds"] = snappedf(mini.get_state_time(),0.0001)
	row["ready_focus"] = focus_name()
	row["controls"] = visible_controls(mini)
	var rr: Rect2 = mini.call("_results_panel_rect")
	row["panel"] = rect_array(rr)
	row["reward_text"] = mini.get("_results_reward_label").text
	row["stars"] = mini.get("_stars_lit")
	row["extra"] = mini.get("_results_extra_label").text
	row["original_rank"] = mini.get("_results_grade_label").text
	if method_index in [0,2]:
		row.screens["result"] = screenshot(tag+"-result")
	var return_button := mini.find_child("ReturnToCamp",true,false) as BaseButton
	if return_button != null: click_at = return_button.get_global_rect().get_center()
	await click(method,outside if method=="touch" else click_at)
	row["accepted"] = camp.get_minigame()==null
	if not row.accepted:
		await click("touch",outside)
	row["fallback_returned"] = camp.get_minigame()==null
	if not row.fallback_returned:
		faults.append(tag+" original touch return did not work")
		persist()
		quit(2)
		return
	await frames(48)
	row["menu_again"] = camp.is_menu_visible()
	row["restored_focus"] = focus_name()
	row["after_close"] = bank()
	row["signals_after_close"] = counts.duplicate()
	row["camp_plays"] = camp.minigame_plays
	row["closed_payload"] = return_events.duplicate()
	row["all_states"] = transitions.duplicate()
	await click("down")
	row["focus_after_down"] = focus_name()
	await click("up")
	row["focus_after_up"] = focus_name()
	# Leave focus exactly where the real menu placed it after navigation.
	await click("enter")
	row["fresh_enter_reopened"] = camp.get_minigame()!=null
	row["after_reentry"] = bank()
	row["signals_after_reentry"] = counts.duplicate()
	row["after_reentry_focus"] = focus_name()
	row["menu_toast"] = camp.get("_toast").text if camp.get("_toast").visible else ""
	bus.minigame_finished.disconnect(pay_event)
	bus.snacks_changed.disconnect(snack_event)
	camp.queue_free()
	await frames(8)
	print("CAMP_ROW ",tag," grade=",row.grade," score=",row.score," accepted=",row.accepted," focus=",row.restored_focus," reenter=",row.fresh_enter_reopened)

func run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME")
	if not out.is_absolute_path() or not profile.is_absolute_path() or not OS.get_user_data_dir().begins_with(profile+"/") or width not in [360,390]:
		push_error("Use run.sh with a fresh isolated profile.")
		quit(2)
		return
	TranslationServer.set_locale("zh_TW")
	root.size = Vector2i(360,640) if width==360 else Vector2i(390,844)
	SAFE.simulate_notch = width==390
	seed(461)
	await frames(3)
	data = root.get_node("GameState")
	data.sound_on = false
	data.music_on = false
	data.haptics_on = false
	node_added.connect(func(n: Node):
		var script := n.get_script() as Script
		if script and script.resource_path.begins_with("res://game/minigames/") and script.resource_path.ends_with("_minigame.gd"):
			var cfg: Resource = n.config.duplicate()
			cfg.rng_seed = 461
			n.config = cfg)
	for game_index in 3:
		for method_index in (1 if limited_run else RETURN_METHODS.size()):
			await sample_case(game_index,method_index)
	persist()
	print("CAMP_OBSERVED ",width," rows=",cases.size()," faults=",faults)
	quit(0 if faults.is_empty() else 2)
