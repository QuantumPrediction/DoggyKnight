extends "res://tests/integration/opening_pace_probe.gd"
## Observer only. All movement, choices and combat actions belong to the inherited bot.
var output := OS.get_environment("FIRST_OUT")
var frames := PackedInt64Array()
var previous := 0
var cards := []
var upgrades := []
var milestones := {}
var waiting := false
var seconds := [1, 5, 15, 30]
var rendered := DisplayServer.get_name() != "headless"

func _ready() -> void:
	TranslationServer.set_locale(OS.get_environment("FIRST_LANG") if OS.has_environment("FIRST_LANG") else "zh_TW")
	SafeArea.simulate_notch = get_window().size.x == 390
	if rendered:
		RenderingServer.render_loop_enabled = false
	EventBus.trick_chosen.connect(func(id: StringName) -> void:
		if flow != null and flow.is_level_running() and not flow.is_event_open():
			upgrades.append({"time": flow.get_session().time_sec, "id": String(id), "paused": get_tree().paused}))
	super()

func _process(_delta: float) -> void:
	if flow == null:
		return
	if rendered and flow.state == FlowMain.State.STORY:
		var pull := flow.find_child("ExcaliburPullOverlay", true, false) as ExcaliburPullOverlay
		if pull != null and not pull.completed and not pull._holding:
			pull._pull_button.button_down.emit()
	if flow.state != FlowMain.State.LEVEL:
		return
	var room := flow.get_session()
	if room == null or not room.is_playing():
		return
	var now := Time.get_ticks_usec()
	if previous > 0:
		frames.append(now - previous)
	previous = now
	if room.kills >= 1 and not milestones.has("first"):
		milestones.first = room.time_sec
	if room.kills >= 10 and not milestones.has("tenth"):
		milestones.tenth = room.time_sec
	if not seconds.is_empty() and room.time_sec >= seconds.front():
		var second: int = seconds.pop_front()
		if rendered:
			snap("battle%d" % second)
			if second == 1:
				var player := room.get_player()
				for node in player.find_children("*", "Node2D", true, false):
					if "actor_code" in node and node.actor_code == "goldie":
						node.hide()
						snap("mask")
						node.show()
						break

func snap(file: String) -> void:
	RenderingServer.force_draw(false, 0.0)
	get_viewport().get_texture().get_image().save_png(output + "/" + file + ".png")

func _play_level() -> void:
	if flow.is_event_open() and not waiting:
		var data := {"time": flow.get_session().time_sec, "kills": flow.get_session().kills,
				"kind": String(flow.get_open_event_id()), "options": []}
		cards.append(data)
		if rendered:
			for i in 38:
				await get_tree().process_frame
			snap("card%d" % cards.size())
			var menu := flow.get_event_ui()
			for card in menu.cards:
				var label := card.get_node("Description") as Label
				print("COPY ", JSON.stringify({"text": label.text, "length": label.text.length()}))
	waiting = flow.is_event_open()
	await super()

func _on_results() -> void:
	frames.sort()
	print("TRACE ", JSON.stringify({"cards": cards, "upgrades": upgrades, "kills": milestones, "frames": frames.size(),
			"p99_us": frames[ceili(frames.size() * 0.99) - 1], "time": flow.get_last_result().time_sec}))
	AppLifecycle.request_quit()
