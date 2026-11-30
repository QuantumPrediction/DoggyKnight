extends SceneTree
## Exercise the real title and scene transitions. One fresh XDG profile per run.
## Disk save bytes, title choice and gameplay state are sampled before every adventure.

const FIXTURES := {
	"fresh": {},
	"partial": {"version": 11, "chapter": 2, "level_index": 2, "chapters_cleared": 2, "chapter_cleared": true, "snacks": 37},
	"legacy": {"version": 3, "chapter_cleared": true, "level_index": 1, "snacks": 9},
	"complete": {"version": 11, "chapter": 5, "level_index": 3, "chapters_cleared": 6, "chapter_cleared": true, "snacks": 41}
}
const MAX_CHAPTER := {"fresh": 1, "partial": 3, "legacy": 2, "complete": 6}
const CONTROL_CAPTIONS := ["石中劍", "圓桌騎士", "迷霧之湖", "黃金狗碗", "雙龍之山", "阿瓦隆"]
var out := OS.get_environment("GALLERY_OUT")
var edition := OS.get_environment("GALLERY_EDITION")
var safe := load("res://core/safe_area.gd")
var native := DisplayServer.get_name() != "headless"
var state: Node
var findings: Array = []
var requirements: Dictionary = {}
var faults: Array = []
var shots: Dictionary = {}

func _initialize() -> void:
	_run.call_deferred()

func frames(n := 2) -> void:
	for i in n:
		await process_frame

func issue(rule: String, sample: String) -> void:
	if not requirements.has(rule):
		requirements[rule] = []
	requirements[rule].append(sample)

func ensure(condition: bool, message: String) -> void:
	if not condition:
		faults.append(message)

func xy(v: Vector2) -> Array:
	return [v.x, v.y]

func box(rect: Rect2) -> Array:
	return [rect.position.x, rect.position.y, rect.size.x, rect.size.y]

func disk(path: String) -> Array:
	var hashes := []
	for suffix in ["", ".bak", ".tmp"]:
		var file_path := path + str(suffix)
		hashes.append(FileAccess.get_sha256(file_path) if FileAccess.file_exists(file_path) else "")
	return hashes

func snapshot(game: Node, title: Node, path: String) -> Dictionary:
	return {"save": disk(path), "chapter": state.get("chapter"), "level": state.get("level_index"), "chapters_cleared": state.get("chapters_cleared"), "old_clear": state.get("chapter_cleared"), "mode": state.get("mode"), "difficulty": state.get("difficulty"), "snacks": state.get("snacks"), "hero": state.get("hero_class"), "flow_chapter": game.call("get_run_chapter"), "reached_level": game.call("get_reached_level"), "camp_pending": game.call("is_camp_pending"), "selected": title.get("selected_chapter"), "chosen": title.call("chosen_chapter"), "disabled": title.get("new_game_button").disabled, "continue": title.get("continue_button").visible, "picker": title.get("chapter_select").visible}

func click(button: Button, allow_disabled := false) -> void:
	# Send real GUI mouse events at the transformed button centre.
	if button == null or (button.disabled and not allow_disabled) or not button.is_visible_in_tree():
		faults.append("GUI button missing, hidden or disabled")
		return
	var point := button.get_global_rect().get_center()
	var move := InputEventMouseMotion.new()
	move.position = point
	move.global_position = point
	root.push_input(move, true)
	for pressed in [true, false]:
		var mouse := InputEventMouseButton.new()
		mouse.position = point
		mouse.global_position = point
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.pressed = pressed
		root.push_input(mouse, true)
	await frames()

func press_escape() -> void:
	for pressed in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ESCAPE
		key.physical_keycode = KEY_ESCAPE
		key.pressed = pressed
		root.push_input(key, true)
	await frames()

func capture(name: String) -> void:
	if not native:
		return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.get_size() != root.size:
		faults.append("Viewport capture has incorrect physical size: " + name)
		return
	var path := out.path_join(name + ".png")
	ensure(image.save_png(path) == OK, "Could not write capture: " + name)
	shots[name] = FileAccess.get_sha256(path)

func gallery_of(title: Node) -> Node:
	return title.get_node_or_null("ArtGallery")

func gallery_button(title: Node) -> Button:
	return title.find_child("ArtGalleryButton", true, false) as Button

func close_button(gallery: Node) -> Button:
	for node in gallery.find_children("*", "Button", true, false):
		if (node as Button).text in [TranslationServer.translate(&"UI_BACK"), "返回標題", "合上圖鑑", "關閉"] or str(node.name) in ["Close", "CloseButton", "GalleryClose", "CloseGallery"]:
			return node as Button
	return null

func chapter_arrow(gallery: Node, forward: bool) -> Button:
	var labels := ["›", "▶", "→", "下一章"] if forward else ["‹", "◀", "←", "上一章"]
	for node in gallery.find_children("*", "Button", true, false):
		var b := node as Button
		if b.text.strip_edges() in labels or str(b.accessibility_name).strip_edges() in labels:
			return b
	return null

func geometry(label: Label) -> Dictionary:
	var rect := label.get_global_rect()
	var font := label.get_theme_font(&"font")
	var width := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size(&"font_size")).x
	return {"visible": label.is_visible_in_tree() and label.get_global_transform_with_canvas().determinant() != 0.0, "enclosed": safe.get_safe_rect().grow(0.1).encloses(rect), "text_width": snappedf(width,0.01), "local_width": label.size.x, "lines": label.get_line_count()}

func resolve_names(ch: int, ix: int) -> Dictionary:
	var chapter: Resource = load("res://data/levels/chapter_%d.tres" % ch)
	var lvl: Resource = chapter.call("get_level", ix)
	var ckey := str(chapter.get("display_name"))
	var lkey := str(lvl.get("display_name"))
	var chapter_name := str(TranslationServer.translate(ckey))
	var place := str(TranslationServer.translate(lkey))
	ensure(chapter_name != ckey and place != lkey and not place.is_empty(), "Unresolved game catalog: " + str([ckey,lkey]))
	return {"chapter": chapter_name, "place": place, "chapter_key": ckey, "level_key": lkey, "id": str(lvl.get("id"))}

func read_gallery(g: Node, ch: int, ix: int) -> Dictionary:
	var reference := resolve_names(ch, ix)
	var label: Label = g.get("_caption")
	var place: Label = g.get("_place") if "_place" in g else null
	var row := {"id": reference.id, "chapter": str(label.text), "place": str(place.text) if place != null else "", "catalog_chapter": reference.chapter, "catalog_place": reference.place, "chapter_key": reference.chapter_key, "level_key": reference.level_key, "chapter_rect": box(label.get_global_rect()), "place_rect": box(place.get_global_rect()) if place != null else [], "chapter_geometry": geometry(label), "place_geometry": geometry(place) if place != null else {}, "chapter_place_overlap": label.get_global_rect().intersects(place.get_global_rect()) if place != null else false, "selected_level": g.get("level"), "selected_chapter": g.get("chapter"), "level_enabled": not (g.get("_level_buttons")[ix] as Button).disabled}
	ensure(row.selected_level == ix and row.selected_chapter == ch and row.level_enabled, "Gallery selection: " + str(row.id))
	return row

func sample(size: Vector2i, fixture: String) -> void:
	var key := "%d-%s" % [size.x, fixture]
	var path := "user://%s.json" % key
	ensure(disk(path) == ["", "", ""], "Fixture path already exists: " + key)
	if not FIXTURES[fixture].is_empty():
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_line(JSON.stringify(FIXTURES[fixture]))
		file.close()
	var written := disk(path)
	var game: Node = load("res://game/flow/main.tscn").instantiate()
	game.set("save_path", path)
	game.set("rng_seed", 19)
	game.set("platform_name", "Android") # Exercise Android's existing quit dialog on a Linux engine.
	root.add_child(game)
	await frames(68) # Wait for the title entrance tween before pointer input.
	var title: Node = game.call("get_screen")
	if title == null or gallery_button(title) == null:
		faults.append("Title or gallery button missing: " + key)
		return
	var expected: int = MAX_CHAPTER[fixture]
	var row := {"case": key, "simulated_notch": safe.simulate_notch, "screen": xy(safe.get_screen_size()), "safe": box(safe.get_safe_rect()), "entry_text": gallery_button(title).text, "title": [], "levels": [], "backs": {}, "before": {}, "after": {}, "departure": {}}
	var picker: bool = title.get("chapter_select").visible
	ensure(int(title.call("unlocked_chapters")) == expected and picker == (expected > 1), "Unlock count: " + key)
	for ch in range(1, 7):
		title.call("select_chapter", ch)
		var label: Label = title.get("chapter_label")
		var locked: bool = title.call("is_chapter_locked", ch)
		var chosen: int = title.call("chosen_chapter")
		var launch_disabled: bool = title.get("new_game_button").disabled
		var ref := resolve_names(ch, 0)
		var subtitle: Label = title.get("_subtitle")
		var label_shown := label.is_visible_in_tree()
		var subtitle_shown := subtitle.is_visible_in_tree()
		if picker and subtitle.text != ref.chapter:
			issue("title_subtitle_selection", key + "/" + str(ch))
		if picker and subtitle_shown:
			issue("title_two_chapter_captions", key + "/" + str(ch))
		if (picker and not label_shown) or (not picker and ch == 1 and (not subtitle_shown or subtitle.text != ref.chapter)):
			issue("title_missing_readable_chapter", key + "/" + str(ch))
		row.title.append({"ch": ch, "subtitle": subtitle.text, "subtitle_visible": subtitle_shown, "label_visible": label_shown, "label": label.text, "locked": locked, "lock_icon": title.get("chapter_lock").visible, "chosen": chosen, "launch_disabled": launch_disabled, "picker_visible": picker})
		ensure(label.text == ref.chapter and locked == (ch > expected) and launch_disabled == (picker and ch > expected) and chosen == (ch if picker else 1), "Title gate/translated label: " + key + " " + str(ch))
	# On partial/legacy saves browse the gallery from a locked departure. It must stay locked.
	var origin := expected + 1 if expected in [2, 3] else expected
	title.call("select_chapter", origin)
	await frames()
	row.before = snapshot(game, title, path)
	ensure(row.before.save == written, "Title changed saved bytes: " + key)
	if row.before.disabled:
		await click(title.get("new_game_button"), true)
		row["locked_click_blocked"] = title.call("get_class_select") == null and row.before == snapshot(game, title, path)
		ensure(row.locked_click_blocked, "Locked chapter launched by actual pointer: " + key)
	if key == "360-partial":
		await capture("360-title-locked")
	await click(gallery_button(title))
	var gallery := gallery_of(title)
	if gallery == null:
		faults.append("Title click did not open gallery: " + key)
		return
	for ch in range(1, 7):
		gallery.call("select_chapter", ch)
		for ix in 6:
			# Click stage buttons through the actual viewport and compare independent chapter resources.
			await click(gallery.get("_level_buttons")[ix] as Button)
			var observed := read_gallery(gallery, ch, ix)
			row.levels.append(observed)
			var id := key + "/" + str(observed.id)
			if observed.chapter != observed.catalog_chapter:
				issue("gallery_chapter_copy", id)
			if observed.place != observed.catalog_place:
				issue("gallery_place_copy", id)
			if not observed.chapter_geometry.visible or not observed.chapter_geometry.enclosed or (not observed.place_geometry.is_empty() and (not observed.place_geometry.visible or not observed.place_geometry.enclosed or observed.chapter_place_overlap)):
				issue("gallery_unreadable_layout", id)
			if edition == "control":
				ensure(observed.chapter == "%d-%d  %s" % [ch, ix + 1, CONTROL_CAPTIONS[ch-1]] and observed.place == "", "Unexpected control baseline: " + id)
			if key == "360-fresh" and ch == 1 and ix == 3:
				await capture("360-gallery-1-4")
			elif key == "390-partial" and ch == 3 and ix == 5:
				await capture("390-gallery-3-6")
			elif key == "390-legacy" and ch == 4 and ix == 2:
				await capture("390-gallery-4-3")
			elif key == "360-complete" and ch == 6 and ix == 5:
				await capture("360-gallery-6-6")
	gallery.call("select_chapter", 0)
	gallery.call("select_level", -1)
	var low := [gallery.get("chapter"), gallery.get("level")]
	gallery.call("select_chapter", 99)
	gallery.call("select_level", 99)
	var high := [gallery.get("chapter"), gallery.get("level")]
	ensure(low == [1,0] and high == [6,5], "Boundary selection: " + key)
	row["bounds"] = [low, high]
	await click(chapter_arrow(gallery, true))
	var wrapped_first := [gallery.get("chapter"), gallery.get("level")]
	await click(chapter_arrow(gallery, false))
	var wrapped_last := [gallery.get("chapter"), gallery.get("level")]
	row["wrap"] = [wrapped_first, wrapped_last]
	ensure(wrapped_first == [1,5] and wrapped_last == [6,5], "Chapter navigation and retained stage: " + key)
	for method in ["button", "escape", "android"]:
		if gallery_of(title) == null:
			await click(gallery_button(title))
		gallery = gallery_of(title)
		if gallery == null:
			faults.append("Gallery missing before back: " + key + " " + method)
			return
		if method == "button":
			await click(close_button(gallery))
		elif method == "escape":
			await press_escape()
		else:
			root.get_node("AppLifecycle").call("simulate_back")
			await frames()
		var closed := gallery_of(title) == null
		var quit_dialog: bool = game.call("get_quit_dialog") != null
		row.backs[method] = {"closed": closed, "quit_dialog": quit_dialog, "title_same": game.call("get_screen") == title}
		if not closed or quit_dialog:
			issue("back_" + method, key)
		# Restore the menu after recording an uncovered historical return behavior.
		if quit_dialog:
			root.get_node("AppLifecycle").call("simulate_back")
			await frames()
		if gallery_of(title) != null:
			await click(close_button(gallery_of(title)))
	# Android back on the now-uncovered title must still reach the normal quit confirmation.
	root.get_node("AppLifecycle").call("simulate_back")
	await frames()
	row["uncovered_title_back"] = game.call("get_quit_dialog") != null
	ensure(row.uncovered_title_back, "Uncovered title Android back: " + key)
	root.get_node("AppLifecycle").call("simulate_back")
	await frames()
	row.after = snapshot(game, title, path)
	ensure(row.before == row.after, "Browsing changed title, run or original save bytes: " + key)
	# Start the real unlocked adventure via the selector, class and difficulty buttons.
	title.call("select_chapter", expected)
	await frames()
	await click(title.get("new_game_button"))
	var selection: Node = title.call("get_class_select")
	if selection == null:
		faults.append("No class selection: " + key)
		return
	await click(selection.get("choices")[2])
	await click(selection.get("confirm_button"))
	if title.call("is_difficulty_open"):
		var sub: Label = title.get("_subtitle")
		var chapter_reference := resolve_names(expected, 0)
		row["difficulty_caption"] = {"text": sub.text, "visible": sub.is_visible_in_tree(), "picker_visible": title.get("chapter_select").is_visible_in_tree()}
		if not sub.is_visible_in_tree() or sub.text != chapter_reference.chapter:
			issue("difficulty_missing_chosen_chapter", key)
		await click(title.get("normal_button"))
	var arrived := false
	for f in 480:
		await process_frame
		var dialogue: Node = game.call("get_dialogue_box")
		if dialogue != null and dialogue.call("is_active"):
			dialogue.call("skip")
		if game.call("get_session") != null and not game.call("is_switching") and not game.call("is_dialogue_showing"):
			arrived = true
			break
	var session: Node = game.call("get_session")
	var saved: Dictionary = game.get("save_store").call("read")
	var level_id := str(session.get("level").get("id")) if session != null else ""
	var hero := str(session.call("get_player").get("loadout").get("id")) if session != null else ""
	row.departure = {"arrived": arrived, "chapter": game.call("get_run_chapter"), "level": level_id, "hero": hero, "difficulty": game.call("get_run_difficulty"), "stored_chapter": saved.get("chapter", -1), "checkpoint": not saved.get("checkpoint", {}).is_empty()}
	ensure(arrived and level_id == "%d-1" % expected and hero == "archer" and row.departure.chapter == expected and row.departure.stored_chapter == expected and row.departure.checkpoint, "Actual departure: " + key)
	findings.append(row)
	game.queue_free()
	await frames(5)

func _run() -> void:
	var profile := OS.get_environment("XDG_DATA_HOME")
	if not profile.is_absolute_path() or not OS.get_user_data_dir().begins_with(profile + "/") or not out.is_absolute_path() or edition not in ["control","candidate"]:
		push_error("Requires fresh isolated XDG_DATA_HOME, GALLERY_OUT and GALLERY_EDITION")
		quit(2)
		return
	TranslationServer.set_locale("zh_TW")
	state = root.get_node("GameState")
	var fixture := OS.get_environment("GALLERY_CASE")
	var width := int(OS.get_environment("GALLERY_WIDTH"))
	if fixture not in FIXTURES or width not in [360, 390]:
		push_error("Expected one named fixture and width per engine process")
		quit(2)
		return
	var size := Vector2i(360,640) if width == 360 else Vector2i(390,844)
	root.size = size
	safe.simulate_notch = width == 390
	await frames(4)
	await sample(size, fixture)
	safe.simulate_notch = false
	var file := FileAccess.open(out.path_join("%d-%s.json" % [width,fixture]), FileAccess.WRITE)
	file.store_line(JSON.stringify({"engine": Engine.get_version_info().string, "edition": edition, "display": DisplayServer.get_name(), "fixture_inputs": FIXTURES, "screens": shots, "observations": findings, "unmet_design": requirements, "probe_faults": faults}))
	file.close()
	print("CHAPTER_BOOK ",findings.size()," fixtures; faults=",faults,"; unmet=",requirements.keys())
	quit(2 if not faults.is_empty() else (1 if edition == "candidate" and not requirements.is_empty() else 0))
