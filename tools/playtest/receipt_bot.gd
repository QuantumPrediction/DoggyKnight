extends "res://tests/integration/playthrough_bot.gd"

var folder := OS.get_environment("FIRST_OUT")

func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	super()

func _shot(file_name: String) -> void:
	if file_name == "00_title":
		PlayLog.begin_visit()

func _process(_delta: float) -> void:
	if flow != null and flow.state == FlowMain.State.STORY:
		var pull := flow.find_child("ExcaliburPullOverlay", true, false) as ExcaliburPullOverlay
		if pull != null and not pull.completed and not pull._holding:
			pull._pull_button.button_down.emit()

func _on_results() -> void:
	if flow.get_last_result().level_id != &"1-3":
		await super()
		return
	var screen := flow.get_screen()
	if not PlayLog.first_visit or not screen.receipt_button.is_visible_in_tree():
		get_tree().quit(3)
		return
	for lang in ["zh_TW", "en", "ja"]:
		TranslationServer.set_locale(lang)
		for size: Vector2i in [Vector2i(360, 640), Vector2i(390, 844)]:
			get_window().size = size
			SafeArea.simulate_notch = size.x == 390
			await _frames(8)
			screen.receipt_button.pressed.emit()
			await _frames(8)
			var slip := screen.get_node("FirstReceipt")
			slip.answer[1].pressed.emit()
			await _frames(4)
			RenderingServer.force_draw(false, 0.0)
			get_viewport().get_texture().get_image().save_png(folder + "/%s%d.png" % [lang, size.x])
			if lang == "zh_TW" and size.x == 390:
				var receipt := FileAccess.open(folder + "/robot.txt", FileAccess.WRITE)
				receipt.store_line(slip.summary.text)
				receipt.close()
				var raw := FileAccess.open(folder + "/robot.json", FileAccess.WRITE)
				raw.store_line(JSON.stringify(PlayLog.receipt("results")))
				raw.close()
			slip._close()
			await _frames(2)
	print("BOT RECEIPT 1-3")
	get_tree().quit()
