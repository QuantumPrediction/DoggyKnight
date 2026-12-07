extends SceneTree
## Visit all 36 journal pages by their regular page and chapter buttons.
## Input is simulated. Run against a packed game, with a new XDG_DATA_HOME and a writable output folder.
var output: String
var entries: Array = []
var visits: Array = []
var errors: Array = []
var export_frames: Array = []

func _initialize() -> void:
	inspect.call_deferred()

func frames(count: int) -> void:
	for tick in count:
		await process_frame

func click(button: Control) -> void:
	var point := button.get_global_transform_with_canvas() * (button.size * 0.5)
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	root.push_input(motion, true)
	await frames(2)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		event.position = point
		event.global_position = point
		event.pressed = down
		root.push_input(event, true)
		await frames(3)

func physical(control: Control) -> Rect2:
	var transform := root.get_final_transform() * control.get_global_transform_with_canvas()
	return transform * Rect2(Vector2.ZERO, control.size)

func box(rect: Rect2) -> Array:
	return [snappedf(rect.position.x, 0.01), snappedf(rect.position.y, 0.01),
		snappedf(rect.size.x, 0.01), snappedf(rect.size.y, 0.01)]

func texture_id(texture: Texture2D) -> String:
	if texture is AtlasTexture:
		var atlas := texture as AtlasTexture
		return texture_id(atlas.atlas) + "@" + str(atlas.region)
	return texture.resource_path if texture else ""

func snapshot(width: int, room: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	RenderingServer.force_draw(false)
	var image := root.get_texture().get_image()
	var name := "%d-%s.png" % [width,room]
	var path := output.path_join(name)
	if not image or image.get_size() != root.size or image.save_png(path) != OK:
		errors.append("capture " + name)
		return
	export_frames.append({"file":name,"sha256":FileAccess.get_sha256(path)})

func inspect_page(book: Node, room: Resource, canvas: Vector2i) -> Dictionary:
	var figure_root := book.find_child("FirstWavePortraits", true, false) as Control
	var legacy_names := book.find_child("FirstWaveNames", true, false) as Label
	var place := book.find_child("LocationName", true, false) as Label
	var landscape := book.find_child("Landscape", true, false) as TextureRect
	var strip := book.find_child("Room1", true, false) as Button
	var page := book.find_child("Page", true, false) as Control
	var catalogue: Script = load("res://ui/illustrated/art_catalog.gd")
	var expected: Array = []
	var expected_ids: Array[String] = []
	if not room.waves.is_empty():
		for group: Resource in room.waves[0].spawns:
			var id := str(group.enemy_id)
			if group.count > 0 and not id in expected_ids:
				expected_ids.append(id)
				var portrait: Texture2D = catalogue.actor(id.trim_suffix("_elite"))
				expected.append({"id":id,"name":str(TranslationServer.translate("ENEMY_"+id.to_upper())),
					"texture":texture_id(portrait)})
	var tray: Array = []
	var labels: Array = []
	if figure_root:
		for item in figure_root.find_children("*", "TextureRect", true, false):
			var figure := item as TextureRect
			if figure.texture and figure.is_visible_in_tree():
				var bounds := physical(figure)
				tray.append({"texture":texture_id(figure.texture),"bounds":box(bounds),
					"inside_page":physical(page).encloses(bounds),"before_tabs":bounds.end.y <= physical(strip).position.y,
					"beside_landscape":bounds.position.x >= physical(landscape).end.x,
					"accessibility_name":str(figure.accessibility_name),"node_name":str(figure.name),
					"margin":box((figure.texture as AtlasTexture).margin) if figure.texture is AtlasTexture else []})
		for item in figure_root.find_children("*", "Label", true, false):
			var title := item as Label
			if title.is_visible_in_tree() and not title.text.is_empty():
				labels.append(label_details(title, page, strip, landscape))
	if legacy_names and legacy_names.is_visible_in_tree() and legacy_names.text != "":
		labels.append(label_details(legacy_names, page, strip, landscape))
	return {"viewport":[canvas.x,canvas.y],"room":str(room.id),"place_matches":place.text==TranslationServer.translate(room.display_name),
		"page_bounds":box(physical(page)),"landscape_bounds":box(physical(landscape)),"first_tab_bounds":box(physical(strip)),
		"expected":expected,"portraits":tray,"labels":labels,"room_selected":book.level==int(str(room.id).split("-")[1])-1}

func label_details(label: Label, page: Control, strip: Control, scene: Control) -> Dictionary:
	var bounds := physical(label)
	var face := label.get_theme_font("font")
	var font_size := label.get_theme_font_size("font_size")
	var padding := label.get_theme_stylebox("normal").get_minimum_size()
	var max_glyphs := 0.0
	for line in label.text.split("\n"):
		max_glyphs = maxf(max_glyphs, face.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	return {"text":label.text,"node_name":str(label.name),"parent_name":str(label.get_parent().name),"bounds":box(bounds),"font":font_size,"lines":label.get_line_count(),
		"visible_lines":label.get_visible_line_count(),"unwrapped_max_width":max_glyphs,
		"usable_width":label.size.x-padding.x,"wrapping":int(label.autowrap_mode),
		"inside_page":physical(page).encloses(bounds),"before_tabs":bounds.end.y <= physical(strip).position.y,
		"beside_landscape":bounds.position.x >= physical(scene).end.x}

func tour(size: Vector2i) -> void:
	root.size = size
	load("res://core/safe_area.gd").simulate_notch = size.x == 390
	var file := "user://journey-journal-%d.json" % size.x
	var disk: RefCounted = load("res://game/flow/save_store.gd").new(file)
	disk.write_data({"chapter":1,"chapters_cleared":1,"chapter_cleared":true,"hero_class":"mage",
		"snacks":19,"best_stars":{"1-1":2,"1-2":1},"endless_best":3})
	var game: Node = load("res://game/flow/main.tscn").instantiate()
	game.save_path = file
	root.add_child(game)
	await frames(90)
	var starting_digest := FileAccess.get_sha256(file)
	var title: Control = game.get_screen()
	await click(title.prev_chapter_button)
	await click(title.find_child("ArtGalleryButton", true, false) as Button)
	var book: Node = title.get("_journal")
	if not is_instance_valid(book):
		errors.append("title did not open the journal")
		game.free()
		return
	for chapter in range(1,7):
		if chapter > 1:
			await click(book.find_child("NextChapter", true, false) as Button)
		if book.chapter != chapter:
			errors.append("chapter navigation " + str(chapter))
			break
		var route: Resource = game.get_chapter_data(chapter)
		for index in route.level_count():
			await click(book.find_child("Room%d" % (index+1), true, false) as Button)
			var room: Resource = route.get_level(index)
			entries.append(inspect_page(book, room, size))
			if str(room.id) in ["1-5", "6-5", "5-6"]:
				snapshot(size.x, str(room.id))
	await click(book.find_child("Back", true, false) as Button)
	await frames(4)
	var closed: bool = not is_instance_valid(title.get("_journal"))
	var focus: bool = root.gui_get_focus_owner() == title.find_child("ArtGalleryButton", true, false)
	var lock_test := true
	for chapter in range(2,7):
		await click(title.next_chapter_button)
		lock_test = lock_test and title.selected_chapter==chapter and title.new_game_button.disabled==(chapter>2)
	visits.append({"viewport":[size.x,size.y],"closed":closed,"return_focus":focus,"lock_gate_preserved":lock_test,
		"save_before":starting_digest,"save_after":FileAccess.get_sha256(file)})
	game.free()
	await frames(6)

func inspect() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path() or OS.get_environment("XDG_DATA_HOME").is_empty() or not OS.get_user_data_dir().begins_with(OS.get_environment("XDG_DATA_HOME")+"/"):
		push_error("Use a disposable XDG_DATA_HOME and absolute output directory.")
		quit(2)
		return
	output = args[0]
	TranslationServer.set_locale("zh_TW")
	for canvas in [Vector2i(360,640),Vector2i(390,844)]:
		await tour(canvas)
	var file := FileAccess.open(output.path_join("journal.json"),FileAccess.WRITE)
	file.store_line(JSON.stringify({"display":DisplayServer.get_name(),"engine":Engine.get_version_info().string,
		"entries":entries,"visits":visits,"frames":export_frames,"errors":errors},"  "))
	file.close()
	print("journal pages ",entries.size()," / saves ",visits.size()," / ",errors)
	quit(1 if not errors.is_empty() else 0)
