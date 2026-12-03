extends SceneTree
## Actual Window.push_input through the delivered camp visit, with no renderer.
const SAFE := preload("res://core/safe_area.gd")
var rows: Array = []
var faults: Array = []

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await process_frame

func key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	root.push_input(event, true)

func check(ok: bool, message: String) -> void:
	if not ok:
		faults.append(message)

func box(rect: Rect2) -> Array:
	return [rect.position.x, rect.position.y, rect.size.x, rect.size.y]

func run() -> void:
	TranslationServer.set_locale("zh_TW")
	for width in [360, 390]:
		root.size = Vector2i(360, 640) if width == 360 else Vector2i(390, 844)
		SAFE.simulate_notch = width == 390
		await frames(3)
		for kind: String in ["scroll", "wake", "fish"]:
			var visit = load("res://game/camp/pastime_visit.tscn").instantiate()
			visit.activity = kind
			root.add_child(visit)
			await frames(3)
			var camp = visit.get_node("Main").get_camp()
			var game = camp.get_minigame()
			game.set_process(false)
			game.step(game.config.countdown_sec + 0.01)
			var old_value: float
			var new_value: float
			if kind == "fish":
				old_value = game.goldie_x
				key(KEY_D, true)
				game.step(0.05)
				key(KEY_D, false)
				new_value = game.goldie_x
			elif kind == "scroll":
				old_value = game.pulled_px
				key(KEY_SPACE, true)
				game.step(0.05)
				key(KEY_SPACE, false)
				new_value = game.pulled_px
			else:
				var note: Dictionary = game.notes[0]
				game.step(float(note.time) - game.play_elapsed)
				old_value = game.points
				var code: Key = [KEY_J, KEY_K, KEY_L][int(note.lane)]
				key(code, true)
				key(code, false)
				new_value = game.points
			check(new_value > old_value, kind + " viewport input reaches play " + str(width))
			await frames(3)
			var ribbon = game.play_ribbon
			var safe: Rect2 = SAFE.get_safe_rect()
			check(safe.encloses(ribbon.get_global_rect()), kind + " header safe " + str(width))
			if kind == "scroll":
				check(game._score_label.get_global_rect().end.x <= game._paper_rect.position.x - 6, "scroll score clears painted roll " + str(width))
			for label: Label in [ribbon.title, ribbon.clock_label, ribbon.goal_label]:
				var length := label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
				check(length <= label.size.x + 0.1, kind + " text fits " + label.text)
			key(KEY_P, true)
			key(KEY_P, false)
			check(game.is_paused(), kind + " P pauses " + str(width))
			var timer: float = game.time_left
			game.step(1)
			check(is_equal_approx(timer, game.time_left), kind + " timer frozen")
			key(KEY_ENTER, true)
			key(KEY_ENTER, false)
			check(not game.is_paused(), kind + " Enter resumes " + str(width))
			rows.append({"activity": kind, "window_width": width, "safe": box(safe), "header": box(ribbon.get_global_rect()), "input_before": old_value, "input_after": new_value, "paused_timer": timer, "device": game.controls.mode})
			visit.queue_free()
			await frames(3)
	var output := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	output.store_line(JSON.stringify({"mode": DisplayServer.get_name(), "cases": rows, "faults": faults}, "  "))
	output.close()
	print("PACKED_CONTROLS ", rows.size(), " faults=", faults)
	quit(0 if faults.is_empty() else 2)
