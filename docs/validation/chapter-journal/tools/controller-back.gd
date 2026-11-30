extends SceneTree
## Physical-button events are injected into Godot, not supplied by a hardware pad.

var out := OS.get_environment("JOURNAL_PAD_OUT")
var failures: Array = []
var observations: Array = []
var safe := load("res://core/safe_area.gd")

func _initialize() -> void:
	run.call_deferred()

func frames(n := 2) -> void:
	for i in n:
		await process_frame

func pad(button_index: int) -> void:
	for pressed in [true, false]:
		var event := InputEventJoypadButton.new()
		event.device = 0
		event.button_index = button_index
		event.pressed = pressed
		root.push_input(event, true)
		await frames()

func run() -> void:
	if not out.is_absolute_path() or not OS.get_user_data_dir().begins_with(OS.get_environment("XDG_DATA_HOME") + "/"):
		quit(2)
		return
	TranslationServer.set_locale("zh_TW")
	for size in [Vector2i(360,640), Vector2i(390,844)]:
		root.size = size
		safe.simulate_notch = size.x == 390
		var game: Node = load("res://game/flow/main.tscn").instantiate()
		game.set("save_path", "user://pad-%d.json" % size.x)
		game.set("platform_name", "Android")
		root.add_child(game)
		await frames(72)
		var title: Node = game.call("get_screen")
		var button := title.find_child("ArtGalleryButton", true, false) as Button
		button.grab_focus()
		# Activation by the real title button isolates the journal's controller mapping.
		button.pressed.emit()
		await frames()
		var gallery := title.get_node_or_null("ArtGallery")
		var first_tab: Button = gallery.get("_level_buttons")[0]
		var second_tab: Button = gallery.get("_level_buttons")[1]
		var row := {"width":size.x, "entry_focus":root.gui_get_focus_owner()==first_tab}
		await pad(JOY_BUTTON_DPAD_RIGHT)
		row["dpad_focus_second"] = root.gui_get_focus_owner()==second_tab
		await pad(JOY_BUTTON_A)
		row["a_selected_second"] = gallery.get("level")==1
		await pad(JOY_BUTTON_B)
		row["b_closed"] = title.get_node_or_null("ArtGallery")==null
		row["focus_returned"] = root.gui_get_focus_owner()==button
		row["title_without_quit"] = game.call("get_screen")==title and game.call("get_quit_dialog")==null
		for key in row:
			if key!="width" and not row[key]:
				failures.append(str(size.x) + " " + key)
		observations.append(row)
		game.queue_free()
		await frames(5)
	var file := FileAccess.open(out, FileAccess.WRITE)
	file.store_line(JSON.stringify({"driver":DisplayServer.get_name(),"engine":Engine.get_version_info().string,"samples":observations,"unmet":failures}))
	file.close()
	print("JOURNAL_PAD ",observations)
	quit()
