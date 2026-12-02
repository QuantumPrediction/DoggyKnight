extends SceneTree
## Loads each real camp checkpoint, returns from a pastime six times, and clicks through to its actual next room.
const BUTTONS := ["MinigameButton", "TrainingButton", "CompanionButton", "EquipmentButton", "ContinueButton"]
const TRAINING := ["vitality", "strength", "agility", "loyalty", "luck"]
var out := OS.get_environment("CAMP_FIELD_OUT")
var safe := load("res://core/safe_area.gd")
var rows: Array[Dictionary] = []
var failures: Array[String] = []
var rejected_wake_pairs: Array[String] = []
var state: Node
var left := 0

func _initialize() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await process_frame

func box(rect: Rect2) -> Array:
	return [snappedf(rect.position.x,0.01),snappedf(rect.position.y,0.01),snappedf(rect.size.x,0.01),snappedf(rect.size.y,0.01)]

func read_label(parent: Node, id: String) -> String:
	var label := parent.find_child(id,true,false) as Label
	return label.text if label != null and label.is_visible_in_tree() else ""

func click(button: Button) -> void:
	var point := button.get_global_rect().get_center()
	for pressed: bool in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		event.position = point
		event.global_position = point
		root.push_input(event,true)
		await frames(2)

func record(camp: Node) -> Dictionary:
	var d := {}
	for id: String in BUTTONS:
		var b := camp.find_child(id,true,false) as Button
		d[id] = {"title":b.text,"note":read_label(b,"Detail"),"rect":box(b.get_global_rect())}
	for id: String in ["Title","CampStop","SnackCaption","SnackBalance","VigorValue","SatisfactionValue"]:
		d[id] = read_label(camp,id)
	return d

func ink(item: Control, text: String) -> float:
	return item.get_theme_font(&"font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,item.get_theme_font_size(&"font_size")).x

func geometry(camp: Node, context: String) -> void:
	var areas: Array[Rect2] = []
	for id: String in BUTTONS:
		var b := camp.find_child(id,true,false) as Button
		var rect := b.get_global_rect()
		if not safe.get_safe_rect().grow(0.01).encloses(rect) or minf(rect.size.x,rect.size.y)<24:
			failures.append(context + "/" + id + " safe area")
		for other in areas:
			if other.grow(3.9).intersects(rect):
				failures.append(context + "/" + id + " spacing")
		areas.append(rect)
		var note := b.get_node_or_null("Detail") as Label
		if note == null:
			continue
		var room := rect.size.x - 4
		if id in ["MinigameButton","ContinueButton"]:
			room = rect.size.x - 10 - ink(b,b.text) + note.offset_right
		# Measure the rejected longer translation in the same typeface and rectangle.
		if id == "MinigameButton" and b.text == tr("UI_CAMP_MINIGAME_WAKE") and note.text == tr("CAMP_ACTIVITY_LEFT") % 1:
			if ink(note, "今夜可玩 1 次") > room:
				rejected_wake_pairs.append(context)
		if ink(note,note.text) > room:
			failures.append(context + "/" + id + " adjacent type overlaps")
		for c in note.text:
			if not note.get_theme_font(&"font").has_char(c.unicode_at(0)):
				failures.append(context + "/" + id + " missing " + c)

func capture(id: String) -> String:
	if DisplayServer.get_name() == "headless":
		return ""
	RenderingServer.force_draw(false)
	var frame := root.get_texture().get_image()
	var path := out.path_join(id + ".png")
	if frame == null or frame.get_size() != root.size or frame.save_png(path) != OK:
		failures.append(id + " native frame")
		return ""
	return FileAccess.get_sha256(path)

func sample(width: int, chapter: int, stop: int) -> void:
	var id := "%d-c%d-stop%d" % [width,chapter,stop]
	var path := "user://camp-" + id + ".json"
	var ranks := {}
	if chapter == 6:
		for key: String in TRAINING:
			ranks[key] = 5
	var initial: int = [0,9,38,12,100,54][chapter-1]
	var fixture := {"version":11,"chapter":chapter,"level_index":stop*2,"chapters_cleared":chapter-1,"camp_pending":true,
			"snacks":initial,"meta_upgrades":ranks,"hero_class":"knight","tutorial_done":true,"guard_lesson_done":true,"music_on":false,"sound_on":false,"haptics_on":false}
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_line(JSON.stringify(fixture))
	file.close()
	var flow: Node = load("res://game/flow/main.tscn").instantiate()
	flow.save_path = path
	flow.rng_seed = 4913
	root.add_child(flow)
	flow.continue_game()
	var camp: Node = flow.get_camp()
	if camp == null:
		failures.append(id + " missing camp")
		flow.free()
		return
	if camp.is_story_playing():
		camp.skip_story()
		for tick in 90:
			if not camp.is_story_playing():
				break
			await frames(1)
	var row := {"id":id,"first":record(camp),"picture":{},"cast":Array(camp.company_members()),"rank":ranks,"safe":box(safe.get_safe_rect())}
	await frames(2)
	row["early"] = record(camp)
	await frames(43)
	row["settled"] = record(camp)
	geometry(camp,id)
	var pictured := (chapter == 1 and stop == 1) or (chapter == 6 and stop == 2)
	if pictured:
		row.picture["arrival"] = capture(id+"-arrival")
	var destination: Resource = flow.chapter.get_level(stop*2)
	row["expected_room"] = String(destination.id)
	row["expected_destination"] = tr(destination.display_name)
	row["snapshot"] = [state.snacks,state.vigor,state.player_stats.max_vigor,state.satisfaction,state.next_level_bonus]
	if (chapter in [1,4] and stop == 1) or (chapter == 6 and stop == 2):
		await click(camp.find_child("MinigameButton",true,false))
		var activity: Node = camp.get_minigame()
		if activity == null:
			failures.append(id+" activity failed")
		else:
			row["activity"] = String(activity.config.minigame_id)
			activity.set_process(false)
			activity.step(activity.config.countdown_sec + 0.01)
			activity.step(activity.config.duration_sec + 0.01)
			activity.step(activity.config.results_delay_sec + 0.01)
			activity.step(activity.config.results_min_sec + 0.01)
			await click(activity.find_child("ReturnToCamp",true,false))
			await frames(45)
			row["completed"] = record(camp)
			row["completed_focus"] = (camp.find_child("MinigameButton",true,false) as Button).has_focus()
			row["result"] = [state.snacks,state.vigor,state.satisfaction,state.next_level_bonus,camp.minigame_plays]
			geometry(camp,id+" after activity")
			if pictured:
				row.picture["completed"] = capture(id+"-completed")
	var before := left
	await click(camp.find_child("ContinueButton",true,false))
	for tick in 150:
		for layer in get_nodes_in_group(&"dialogue_box"):
			if layer.call("is_active"):
				layer.call("skip")
		if flow.get_session()!=null:
			break
		await frames(1)
	row["departures"] = left-before
	var session: Node = flow.get_session()
	row["reached_room"] = String(session.level.id) if session!=null else ""
	row["saved_after"] = flow.save_store.read().get("level_index",-1)
	if row.reached_room!=row.expected_room or row.departures!=1:
		failures.append(id+" departure "+str([row.reached_room,row.expected_room,row.departures]))
	rows.append(row)
	flow.free()
	await frames(2)

func run() -> void:
	if not out.is_absolute_path() or not OS.get_user_data_dir().begins_with(OS.get_environment("XDG_DATA_HOME") + "/"):
		quit(2)
		return
	TranslationServer.set_locale("zh_TW")
	state = root.get_node("GameState")
	root.get_node("EventBus").camp_left.connect(func(): left += 1)
	for width: int in [360,390]:
		root.size = Vector2i(360,640) if width == 360 else Vector2i(390,844)
		safe.simulate_notch = width == 390
		root.get_node("ScreenFit").call("_refit")
		await frames(4)
		for chapter in range(1,7):
			for stop: int in [1,2]:
				await sample(width,chapter,stop)
	var file := FileAccess.open(out.path_join("camp.json"),FileAccess.WRITE)
	file.store_line(JSON.stringify({"engine":Engine.get_version_info().string,"display":DisplayServer.get_name(),"rows":rows,"failures":failures,"rejected_long_wake_caption":rejected_wake_pairs},"\t"))
	file.close()
	print("CAMP_FIELD ",rows.size()," visits ",failures)
	quit(0 if failures.is_empty() else 1)
