extends SceneTree
## Read-only comparison harness for #46. Uses full game scenes and an isolated test profile.

var report: Dictionary
var state: Node
var bus: Node
var host: Node
var training: Control
var spent: Array = []
var upgraded: Array = []
var errors: Array = []

func _initialize() -> void:
	run.call_deferred()

func wait_frames(n: int) -> void:
	for i in n:
		await process_frame

func focus() -> String:
	var own := root.gui_get_focus_owner()
	return str(own.get_path()) if own != null else ""

func ui_input(kind: String, point := Vector2.ZERO) -> void:
	for down in [true, false]:
		var event: InputEvent
		if kind == "click":
			var m := InputEventMouseButton.new()
			m.button_index = MOUSE_BUTTON_LEFT
			m.position = point
			m.global_position = point
			m.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
			m.pressed = down
			event = m
		elif kind.begins_with("pad_"):
			var p := InputEventJoypadButton.new()
			p.button_index = JOY_BUTTON_A if kind == "pad_a" else JOY_BUTTON_DPAD_DOWN
			p.pressed = down
			event = p
		else:
			var k := InputEventKey.new()
			k.keycode = {"down":KEY_DOWN,"up":KEY_UP,"tab":KEY_TAB,"enter":KEY_ENTER,"space":KEY_SPACE,"back":KEY_ESCAPE}[kind]
			k.physical_keycode = k.keycode
			k.pressed = down
			event = k
		root.push_input(event,true)
		await wait_frames(2)

func enter_through_button(launch: Button) -> void:
	var traversed: Array = [focus()]
	for i in 18:
		if root.gui_get_focus_owner() == launch:
			break
		await ui_input("tab")
		traversed.append(focus())
	report["launcher_focus_path"] = traversed
	if root.gui_get_focus_owner() != launch:
		report["opened_with"] = "mouse (launcher not reached by Tab)"
		await ui_input("click", launch.get_global_rect().get_center())
	else:
		report["opened_with"] = "keyboard"
		await ui_input("enter")

func open_from_title() -> void:
	var save := FileAccess.open("user://training-probe.json",FileAccess.WRITE)
	save.store_line(JSON.stringify({"version":11,"chapter":1,"level_index":1,"hero_class":"knight","snacks":25,"difficulty":"normal","tutorial_done":true,"guard_lesson_done":true,"sound_on":false,"music_on":false,"haptics_on":false}))
	save.close()
	host = load("res://game/flow/main.tscn").instantiate()
	host.save_path = "user://training-probe.json"
	host.rng_seed = 47
	root.add_child(host)
	await wait_frames(72)
	var title: Node = host.get_screen()
	var launch := title.get("training_button") as Button
	report["launcher"] = str(launch.get_path())
	await enter_through_button(launch)
	await wait_frames(72)
	training = host.get_training()

func open_from_camp() -> void:
	state.chapter = 1
	state.snacks = 25
	state.meta_upgrades = {}
	host = load("res://game/camp/camp.tscn").instantiate()
	root.add_child(host)
	await wait_frames(2)
	host.skip_story()
	await wait_frames(100)
	var launch := host.find_child("TrainingButton",true,false) as Button
	report["launcher"] = str(launch.get_path())
	await enter_through_button(launch)
	await wait_frames(72)
	training = host.get_training()

func row_state() -> Array:
	var rows: Array = []
	for entry in training.entries:
		var id: StringName = entry.id
		var button: Button = training.get_buy_button(id)
		var label: Label = button.get_parent().get_node("Effect")
		var ink := label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x
		rows.append({"id":str(id),"level":training.level_of(id),"text":label.text,"price":training.get_price_text(id),"enabled":not button.disabled,"focus_mode":button.focus_mode,"effect_width":roundi(ink),"label_width":roundi(label.size.x)})
	return rows

func next_key(kind: String) -> Dictionary:
	var start := focus()
	var bank_before: int = state.snacks
	await ui_input(kind)
	return {"kind":kind,"before":start,"after":focus(),"snacks_before":bank_before,"snacks_after":state.snacks,"inside_training":root.gui_get_focus_owner()!=null and training.is_ancestor_of(root.gui_get_focus_owner()),"training_open":is_instance_valid(training) and training.is_visible_in_tree() and not training.is_closed}

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=3:
		quit(2)
		return
	var which: String = args[0]
	var width := int(args[1])
	var profile := OS.get_environment("XDG_DATA_HOME")
	if which not in ["title","camp"] or width not in [360,390] or not OS.get_user_data_dir().begins_with(profile+"/") or not profile.is_absolute_path():
		quit(2)
		return
	TranslationServer.set_locale("zh_TW")
	root.size = Vector2i(360,640) if width == 360 else Vector2i(390,844)
	load("res://core/safe_area.gd").simulate_notch = width==390
	await wait_frames(3)
	state = root.get_node("GameState")
	bus = root.get_node("EventBus")
	report={"engine":Engine.get_version_info().string,"entry":which,"physical":[root.size.x,root.size.y],"notch":width==390,"traversal":[]}
	if which == "title": await open_from_title()
	else: await open_from_camp()
	if training == null:
		push_error("Real training did not open through launcher: " + JSON.stringify([errors, report]))
		quit(2)
		return
	training.upgraded.connect(func(id,level): upgraded.append([str(id),level]))
	bus.snacks_changed.connect(func(total): spent.append(total))
	report["snacks_on_entry"] = state.snacks
	report["focus_on_open"] = focus()
	report["return_focus_mode"] = training.get_close_button().focus_mode
	report["initial_rows"] = row_state()
	for kind in ["tab","enter","down","up","pad_down","enter","pad_a"]:
		var snap := await next_key(kind)
		if which == "title":
			var base: Node = host.get_screen()
			snap["title_journal_open"] = is_instance_valid(base.get("_journal"))
			snap["title_class_page_open"] = is_instance_valid(base.get("_class_select"))
		report.traversal.append(snap)
		if training.is_closed:
			break
	if which == "title":
		var title: Node = host.get_screen()
		var journal: Node = title.get("_journal")
		var cls: Node = title.get("_class_select")
		report["background_title_menu"]={"journal":is_instance_valid(journal),"class_select":is_instance_valid(cls)}
	var b: Button = training.get_buy_button(&"strength")
	if not is_instance_valid(training) or training.is_closed:
		errors.append("training unexpectedly closed during traversal")
	else:
		await ui_input("click",b.get_global_rect().get_center())
		await wait_frames(43)
		report["after_strength_click"] = {"balance":state.snacks,"shown_balance":training.find_child("Snacks",true,false).text,"levels":state.meta_upgrades.duplicate(),"rows":row_state(),"spend_events":spent.duplicate(true),"upgrades":upgraded.duplicate(true)}
		# Repeat the unaffordable purchase to detect erroneous charges or duplicated signals.
		await ui_input("click",b.get_global_rect().get_center())
		report["blocked_second_click"]={"balance":state.snacks,"levels":state.meta_upgrades.duplicate(),"spend_events":spent.duplicate(true),"upgrades":upgraded.duplicate(true)}
		var back := training.get_close_button() as Button
		await ui_input("click",back.get_global_rect().get_center())
		await wait_frames(75)
		report["returned"] = host.get_training() == null
		report["focus_after_return"] = focus()
	report["faults"] = errors
	host.queue_free()
	await wait_frames(4)
	var f := FileAccess.open(args[2],FileAccess.WRITE)
	f.store_line(JSON.stringify(report,"  "))
	f.close()
	print("TRAINING_REVIEW ",which," ",width," ",report.get("after_strength_click",{}).get("balance")," bank, ",report.get("focus_after_return"))
	quit(0 if errors.is_empty() else 2)
