extends Node
## Run in a disposable user directory. The scripted clock jumps only between samples.
var picker: HeroClassSelect
var yard: HeroPractice
var output := OS.get_environment("FIRST_OUT")
var failed := 0
var shots := 0

func _ready() -> void:
	_run.call_deferred()

func _check(ok: bool, reason: String) -> void:
	if not ok:
		failed += 1
		print("PRACTICE_FAIL ", reason)

func _snap(tag: String) -> void:
	for i in 5:
		await get_tree().process_frame
	var safe := SafeArea.get_safe_rect().grow(0.5)
	if yard == null:
		_check(safe.encloses(picker._panel.get_global_rect()), tag + " " + str(picker._panel.get_global_rect()))
		_check(safe.encloses(picker.practice_button.get_global_rect()), tag)
	elif yard.menu.visible:
		_check(safe.encloses(yard.menu.get_global_rect()), tag + " panel")
		var extra := yard._scroll.get_v_scroll_bar()
		print("SHEET ", tag, " ", extra.max_value - extra.page)
		_check(not extra.visible, tag + " vertical scroll")
		for b in yard.buttons:
			_check(b.size.y >= 24 and safe.encloses(b.get_global_rect()), tag + " " + b.text)
			_check(b.size.x >= b.get_minimum_size().x, tag + " overflow " + b.text)
			for label: Label in b.find_children("*", "Label", false, false):
				_check(label.size.y <= b.size.y and label.get_minimum_size().y <= b.size.y, tag + " " + label.text)
	else:
		for c in [yard.field._heading, yard.field._cue, yard.field._tip, yard.field._pause, yard.field._time]:
			_check(safe.encloses(c.get_global_rect()) and c.get_minimum_size().x <= c.size.x, tag + " label " + c.text)
		if yard.field._heading.get_global_rect().intersects(yard.field._pause.get_global_rect()):
			_check(false, tag + " pause")
	if not output.is_empty():
		RenderingServer.force_draw(false, 0)
		var picture := get_viewport().get_texture().get_image()
		_check(picture.save_png(output.path_join(tag + ".png")) == OK, tag + " png")
	shots += 1

func _tap(tag: String) -> void:
	for b in yard.buttons:
		if b.name == tag:
			b.pressed.emit()
			if yard.page == HeroPractice.Page.FIGHT:
				yard.field.set_physics_process(false)
			return
	_check(false, "missing button " + tag)

func _finish() -> void:
	yard.field.drill.advance(45, Vector2.ZERO)
	yard.field._physics_process(0)

func _play(t: float, direction: Vector2) -> void:
	yard.field.drill.advance(t, direction)
	yard.field.refresh()

func _run() -> void:
	RenderingServer.render_loop_enabled = false
	if OS.get_environment("PRACTICE_SIZE") == "360x640":
		get_window().size = Vector2i(360, 640)
	else:
		get_window().size = Vector2i(390, 844)
	await get_tree().process_frame
	SafeArea.simulate_notch = get_window().size.x == 390
	LocaleService.apply_locale(OS.get_environment("FIRST_LANG"), false)
	GameState.sound_on = false
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	GameState.select_character(&"golden_knight")
	var snapshot := GameState.profile.duplicate(true)
	var wallet := GameState.equipment.duplicate(true)
	picker = HeroClassSelect.new()
	picker.offer_reinforcements = true
	add_child(picker)
	picker.select(&"shield_warden")
	await _snap("picker")
	picker.practice_button.pressed.emit()
	yard = picker.practice
	await _snap("intro")
	_tap("shield_warden")
	await _snap("shield")
	_tap("shield_warden")
	_play(2.4, Vector2.ZERO)
	await _snap("warning")
	_play(0.1, Vector2.UP)
	_play(0.35, Vector2.ZERO)
	await _snap("block")
	_play(0.35, Vector2.ZERO)
	await _snap("counter")
	_check(yard.field._cue.text == tr("UI_DRILL_COUNTER"), "counter cue obscured")
	_check(yard.field.drill.record.counters == 1, "missing counter")
	_finish()
	await _snap("half")
	_tap("golden_knight")
	_play(0.2, Vector2.ZERO)
	await _snap("golden")
	_finish()
	await _snap("replay")
	_tap("Stop")
	await _snap("result")
	_tap("Info")
	await _snap("price")
	_tap("Free")
	await _snap("receipt")
	_tap("Again")
	_tap("storm_weaver")
	await _snap("storm")
	_tap("moon_sage")
	_play(2.1, Vector2.ZERO)
	await _snap("rune")
	_finish()
	_tap("storm_weaver")
	_play(1.1, Vector2.UP)
	_play(1.1, Vector2.DOWN)
	await _snap("charged")
	_play(0.3, Vector2.ZERO)
	_check(yard.field.drill.links.size() == 3, "missing links")
	await _snap("chain")
	yard.pause_round()
	await _snap("paused")
	_tap("Resume")
	_finish()
	_tap("storm_weaver")
	_finish()
	await _snap("replayed")
	_tap("Info")
	await _snap("price-storm")
	_tap("starter_pack")
	_tap("Leave")
	_check(picker.practice == null and snapshot == GameState.profile and wallet == GameState.equipment, "profile")
	print("YARD ", TranslationServer.get_locale(), " ", get_window().size, " shots=", shots, " failed=", failed)
	picker.queue_free()
	await get_tree().process_frame
	get_tree().quit(0 if failed == 0 and shots == 19 else 1)
