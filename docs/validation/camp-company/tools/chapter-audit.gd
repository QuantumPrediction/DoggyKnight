extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	TranslationServer.set_locale("zh_TW")
	root.size = Vector2i(360, 640)
	var state := root.get_node("GameState")
	state.set("chapter_cleared", true)
	state.set("chapters_cleared", 6)
	var title = load("res://ui/screens/title.tscn").instantiate()
	root.add_child(title)
	await process_frame
	for i in 100:
		await process_frame
	var samples: Array = []
	for n in range(1, 7):
		title.select_chapter(n)
		samples.append({"n": n, "selected": title.chapter_label.text, "selected_visible": title.chapter_label.is_visible_in_tree(), "subtitle": title._subtitle.text, "subtitle_visible": title._subtitle.is_visible_in_tree(), "alpha": title._subtitle.modulate.a, "locked": title.new_game_button.disabled})
	title._gallery_button.pressed.emit()
	await process_frame
	var gallery = title.get_node("ArtGallery")
	for i in 6:
		gallery.select_chapter(i+1)
		samples[i]["gallery"] = []
		for j in 6:
			gallery._level_buttons[j].pressed.emit()
			samples[i]["gallery"].append(gallery._caption.text if gallery._caption.is_visible_in_tree() else "HIDDEN")
	title.remove_child(gallery)
	gallery.free()
	var results = load("res://ui/screens/results.tscn").instantiate()
	root.add_child(results)
	await process_frame
	for i in range(1, 6):
		results.setup({"chapter":i,"is_final":true,"level_id": "%d-6" % i})
		samples[i]["previous_result_footer"] = results.footer_label.text if results.footer_label.is_visible_in_tree() else "HIDDEN"
	print("AUDIT ", JSON.stringify(samples))
	results.free()
	title.free()
	quit()
