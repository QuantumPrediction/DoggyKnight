extends SceneTree
## Production failure UI after interrupted revival. Rendering requires a real display
## and REVIVE_FRAMES output directory. Pass -- --layout-only for geometry checks.

func _initialize() -> void:
	_exercise.call_deferred()


func _exercise() -> void:
	var folder := OS.get_environment("REVIVE_FRAMES")
	var layout_only := OS.get_cmdline_user_args().has("--layout-only")
	if not layout_only and (DisplayServer.get_name() == "headless" or folder.is_empty() or not DirAccess.dir_exists_absolute(folder)):
		push_error("Render verification requires a display and an existing REVIVE_FRAMES directory")
		quit(2)
		return
	var area: Script = load("res://core/safe_area.gd")
	var failure: PackedScene = load("res://ui/screens/failure.tscn")
	var passed := 0
	for view: Vector2i in [Vector2i(360, 640), Vector2i(390, 844)]:
		area.simulate_notch = view.x == 390
		root.size = view
		await process_frame
		for locale: String in ["zh_TW", "en", "ja"]:
			TranslationServer.set_locale(locale)
			var screen := failure.instantiate() as Control
			root.add_child(screen)
			screen.call("setup", {"mode": &"story", "level_name": "LEVEL_1_2", "waves_cleared": 1,
				"waves_total": 4, "revive_used": false, "can_revive": true, "revive_cost": 23,
				"snacks": 45, "time_sec": 93.2, "kills": 12, "level_id": "1-2"})
			for tick in 4:
				await process_frame
			var revive := screen.get("revive_button") as Button
			screen.connect("revive_pressed", screen.show_save_error)
			revive.pressed.emit()
			for tick in 6:
				await process_frame
			var safe: Rect2 = area.get_safe_rect()
			var name := "revive-%s-%dx%d.png" % [locale, view.x, view.y]
			var hint := screen.get("revive_hint") as Label
			if revive.disabled or hint.text != tr("UI_JOURNEY_SAVE_PENDING") or hint.text == "UI_JOURNEY_SAVE_PENDING":
				push_error(name + " missing localized retry")
				quit(1)
				return
			var prior := Rect2()
			for item: Control in [hint, revive, screen.get("retry_button"), screen.get("title_button")]:
				var bounds := item.get_global_rect()
				if not item.is_visible_in_tree() or not bounds.has_area() or not safe.encloses(bounds) or prior.intersects(bounds):
					push_error("%s %s outside or overlapping %s in %s" % [name, item.name, bounds, safe])
					quit(1)
					return
				prior = bounds
			if not layout_only:
				await RenderingServer.frame_post_draw
				var image := root.get_texture().get_image()
				if image == null or image.get_size() != view or image.save_png(folder.path_join(name)) != OK:
					push_error(name + " could not capture native viewport")
					quit(1)
					return
			passed += 1
			screen.free()
			await process_frame
	print("REVIVE_LAYOUT_OK " if layout_only else "REVIVE_RENDER_OK ", passed)
	root.get_node("AppLifecycle").call("request_quit", 0)
