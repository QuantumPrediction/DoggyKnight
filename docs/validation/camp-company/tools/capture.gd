extends SceneTree
## Match the original camp reactions with visits made through the public-facing book.
## Wave combat is not part of this fixture. Each visit starts at the specified camp stop.

const CAST := [
	[["merlin"], ["merlin","bulldog"]],
	[["merlin","bulldog","lancelot"], ["merlin","bulldog","lancelot"]],
	[["lady_lake","bulldog","lancelot"], ["lady_lake","bulldog","lancelot"]],
	[["merlin","bulldog","tristan"], ["merlin","bulldog","tristan"]],
	[["merlin","lancelot","gawain"], ["merlin","lancelot","gawain"]],
	[["merlin","bulldog","lancelot","tristan","gawain"], ["merlin","bulldog","lancelot","tristan","gawain","morgana","lady_lake"]]
]
var destination := OS.get_environment("CAMP_CAPTURE_OUT")
var native := DisplayServer.get_name() != "headless"
var safe := load("res://core/safe_area.gd")
var games: Node
var camp: Node
var panel: Control
var member: String
var take: Dictionary
var findings: Array = []
var shots := {}
var failures: Array = []
var events: Array = []
var leaves: int = 0
var stage: String

func _initialize() -> void:
	call_deferred("run")

func frames(ticks: int) -> void:
	for i in ticks:
		await process_frame

func check(ok: bool, message: String) -> void:
	if not ok:
		failures.append([stage, member, message])

func click(button: Control) -> void:
	if button == null or not button.is_visible_in_tree():
		check(false, "control unavailable")
		return
	var point := button.get_global_rect().get_center()
	var move := InputEventMouseMotion.new()
	move.position = point
	move.global_position = point
	root.push_input(move, true)
	for down in [true,false]:
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE_BUTTON_LEFT
		mb.position = point
		mb.global_position = point
		mb.pressed = down
		root.push_input(mb, true)
	await frames(4)

func pixels(rect: Rect2) -> Array:
	var r: Rect2 = root.get_stretch_transform() * rect
	return [r.position.x,r.position.y,r.size.x,r.size.y]

func take_frame(id: String) -> void:
	if not native:
		return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var path := destination.path_join(id + ".png")
	check(img != null and img.get_size() == root.size, "invalid physical image")
	if img != null:
		check(img.save_png(path) == OK, "write image")
		shots[id] = FileAccess.get_sha256(path)

func geometry() -> void:
	var area: Rect2 = safe.get_safe_rect()
	var book := panel.find_child("Folio",true,false) as Control
	check(area.grow(0.01).encloses(book.get_global_rect()), "book outside safe area")
	var occupied: Array[Rect2] = []
	for child in book.find_children("*","Button",true,false):
		var b := child as Button
		if not b.is_visible_in_tree():
			continue
		var box := b.get_global_rect()
		check(area.grow(0.01).encloses(box), "button outside safe area " + b.name)
		check(box.size.x >= 24 and box.size.y >= 24, "button too small " + b.name)
		for other in occupied:
			check(not other.grow(3.9).intersects(box), "controls too close " + b.name)
		occupied.append(box)
		var font := b.get_theme_font(&"font")
		var pts := b.get_theme_font_size(&"font_size")
		var skin := b.get_theme_stylebox(&"normal")
		check(font.get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,pts).x <= box.size.x - skin.get_minimum_size().x + 0.5, "button text clipped " + b.text)
	for child in book.find_children("*","Label",true,false):
		var label := child as Label
		check(area.grow(0.01).encloses(label.get_global_rect()), "label outside safe area")
		check(label.get_visible_line_count() == label.get_line_count(), "line clipped " + label.text)
		for code in label.text.length():
			check(label.get_theme_font("font").has_char(label.text.unicode_at(code)), "missing glyph " + label.text[code])

func actor_tap(id: String) -> void:
	match id:
		"merlin": camp.tap_merlin()
		"lady_lake" when camp.is_lady_hosting(): camp.tap_merlin()
		"lancelot": camp.tap_lancelot()
		"bulldog": camp.tap_bulldog()
		_: camp.tap_friend(id)

func read_reaction(id: String) -> Dictionary:
	if id == "bulldog":
		check(camp.get("_bark_left") > 0.0, "bulldog did not bark")
		check(events.is_empty(), "unexpected spoken event")
		return {"actor":id,"line":"CAMP_BULLDOG_BARK","motion":"bark"}
	check(events.size() == 1, "expected one actor reaction")
	if events.is_empty():
		return {}
	var reaction: Dictionary = events[-1].duplicate()
	check(reaction.actor == id, "wrong actor")
	if camp.get_friend(id) != null:
		reaction.motion = String(camp.get_friend(id).current_animation())
		check(camp.get_friend(id).is_poking(), "actor never reacted")
	elif id == "lancelot":
		check(camp.get_lancelot().is_poking(), "lancer did not move")
		reaction.motion = "lance"
	else:
		check(camp.get_merlin().is_casting(), "host did not cast")
		reaction.motion = "cast"
	check((reaction.line == "") == (id == "morgana"), "speech/action mismatch")
	return reaction

func ledger() -> Array:
	return [games.snacks, games.satisfaction, games.vigor, games.chapter, games.level_index, games.equipment.duplicate(true)]

func sample(size: Vector2i, chapter: int, stop: int) -> void:
	var device := str(size.x)
	stage = "%s-c%d-%d" % [device,chapter,stop]
	member = ""
	var expected: Array = CAST[chapter-1][stop-1]
	games.chapter = chapter
	games.level_index = 1 if stop == 1 else 3
	games.snacks = 58
	games.satisfaction = 62
	camp = (load("res://game/camp/camp.tscn") as PackedScene).instantiate()
	root.add_child(camp)
	await frames(3)
	camp.skip_story()
	for i in 90:
		if not camp.is_story_playing():
			break
		await frames(1)
	camp.finish_intro()
	await frames(12)
	var rng: RandomNumberGenerator = camp.get("_line_rng")
	rng.seed = 4400 + chapter * 10 + stop
	camp.merlin_spoke.connect(func(key: String): events.append({"actor":"lady_lake" if camp.is_lady_hosting() else "merlin","line":key}))
	camp.lancelot_spoke.connect(func(key: String): events.append({"actor":"lancelot","line":key}))
	camp.friend_spoke.connect(func(id: StringName,key: String): events.append({"actor":str(id),"line":key}))
	var entry := camp.find_child("CompanionButton",true,false) as Button
	var start := ledger()
	var original_leaves := leaves
	take = {"device":device,"chapter":chapter,"stop":stop,"entry_px":pixels(entry.get_global_rect()),"reactions":{}}
	await click(entry)
	panel = camp.find_child("CampCompany",true,false)
	var book_expected := camp.has_method("company_members")
	check((panel != null) == book_expected, "entry failed")
	if book_expected and panel == null:
		camp.queue_free()
		await frames(2)
		return
	if panel == null:
		var toast := camp.find_child("Toast",true,false) as Label
		take.toast = toast.text if toast.visible else ""
		check(take.toast == tr("UI_COMING_SOON"), "control did not reproduce")
	else:
		take.members = Array(panel.members)
		check(PackedStringArray(take.members) == PackedStringArray(expected), "wrong local cast " + str(take.members))
		check(not camp.is_menu_visible(), "camp menu behind picker")
		geometry()
	if (chapter == 1 and stop == 1) or (chapter == 4 and stop == 1) or (chapter == 6 and stop == 2):
		await take_frame(stage + "-open")
	for id: String in expected:
		member = id
		events.clear()
		if panel == null:
			actor_tap(id)
		else:
			var action := panel.find_child(id,true,false) as Button if expected.size() > 1 else panel.find_child("Visit",true,false) as Button
			await click(action)
		var reaction := read_reaction(id)
		take.reactions[id] = reaction
		if panel == null:
			continue
		check(panel.selected == StringName(id), "wrong selected portrait")
		var words := panel.find_child("Words",true,false) as Label
		if words == null:
			check(false,"no readable response")
			continue
		var label_key: String = "UI_CAMP_MORGANA_GESTURE" if id == "morgana" else reaction.get("line","")
		check(words.text == tr(label_key), "response does not match stage " + words.text)
		geometry()
		if (chapter == 4 and stop == 1 and id == "tristan") or (chapter == 6 and stop == 2 and id == "morgana"):
			await take_frame(stage + "-" + id)
		if expected.size() > 1:
			await click(panel.find_child("Back",true,false))
			check(panel.selected == &"", "back did not return to picker")
	if panel != null:
		await click(panel.find_child("Back",true,false))
	check(camp.is_menu_visible(), "not back at camp")
	check(ledger() == start and leaves == original_leaves, "visit changed progress or left camp")
	await click(camp.find_child("ContinueButton",true,false))
	check(leaves == original_leaves + 1, "continue did not leave exactly once")
	findings.append(take)
	camp.queue_free()
	await frames(4)
	panel = null

func run() -> void:
	TranslationServer.set_locale("zh_TW")
	games = root.get_node("GameState")
	root.get_node("EventBus").camp_left.connect(func(): leaves += 1)
	for size in [Vector2i(360,640),Vector2i(390,844)]:
		root.size = size
		safe.simulate_notch = size.x == 390
		await frames(4)
		for ch in range(1,7):
			for stop in [1,2]:
				await sample(size, ch, stop)
	safe.simulate_notch = false
	var file := FileAccess.open(destination.path_join("cases.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"engine":Engine.get_version_info().string,"display":DisplayServer.get_name(),"cases":findings,"screens":shots,"failures":failures},"  ")+"\n")
	file.close()
	print("CAMP_OBS ",findings.size()," visits, ",failures.size()," failures")
	quit(0 if failures.is_empty() else 1)
