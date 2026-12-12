extends "res://tools/first_minute/visual.gd"

func box(r: Rect2) -> Array:
	return [r.position.x, r.position.y, r.size.x, r.size.y]

func run() -> void:
	RenderingServer.render_loop_enabled = false
	SafeArea.simulate_notch = get_window().size.x == 390
	TranslationServer.set_locale(OS.get_environment("FIRST_LANG"))
	for key in ["1-1", "1-3", "failure", "pause", "ordinary"]:
		PlayLog.first_visit = key != "ordinary"
		var scene := "screens/results"
		if key == "pause":
			scene = "pause/pause"
		if key == "failure":
			scene = "screens/failure"
		var page := load("res://ui/" + scene + ".tscn").instantiate() as Control
		add_child(page)
		if key == "pause":
			page.call("_on_game_paused", true)
		elif key == "failure":
			page.call("setup", {"level_id": "1-1", "victory": false})
		else:
			var stage: String = "1-1" if key == "ordinary" else key
			var file := FileAccess.open(OS.get_cmdline_user_args()[0] + "/" + stage + ".bin", FileAccess.READ)
			page.call("setup", file.get_var())
			file.close()
		for i in 110:
			await get_tree().process_frame
		snap(key)
		var receipt := page.find_child("ReceiptButton", true, false) as Button
		var share := page.find_child("ShareButton", true, false) as Button
		# R16 labels its original ShareButton as a receipt during first visits.
		var button := receipt if receipt != null else share
		var safe := SafeArea.get_safe_rect()
		var clip := safe
		var parent := button.get_parent()
		var scroll := 0
		while parent != page:
			if parent is Control and parent.clip_contents:
				clip = clip.intersection(parent.get_global_rect())
			if parent is ScrollContainer:
				scroll = parent.scroll_vertical
			parent = parent.get_parent()
		var rect := button.get_global_rect()
		var covered := []
		for c in page.find_children("*", "Control", true, false):
			if c == button or c.is_ancestor_of(button) or button.is_ancestor_of(c) or not c.is_visible_in_tree():
				continue
			var bounds: Rect2 = c.get_global_rect()
			var p := c.get_parent()
			while p != page:
				if p is Control and p.clip_contents:
					bounds = bounds.intersection(p.get_global_rect())
				p = p.get_parent()
			if rect.intersects(bounds) and (c is BaseButton or c is Label or c is TextureRect):
				covered.append(c.name)
		var text := tr("UI_FIRST_RECEIPT" if PlayLog.first_visit else "UI_RESULTS_SHARE")
		var ok := button.is_visible_in_tree() and not button.disabled and button.text == text and clip.encloses(rect) and rect.size.y >= 22 and covered.is_empty() and scroll == 0
		print("BUTTON ", JSON.stringify({"page": key, "id": button.name, "rect": box(rect), "clip": box(clip), "safe": box(safe),
			"scroll": scroll, "covered": covered, "visible": ok, "receipt": receipt != null, "share": share != null and share.is_visible_in_tree()}))
		page.queue_free()
		await get_tree().process_frame
	get_tree().quit()
