extends Node
## Disposable user:// only. The actor, damage calculation, controls and scenes are production.
var dest := OS.get_environment("FIT_OUT")
var sid := OS.get_environment("FIT_SKIN")
var checks := 0
var failures := 0
var shots := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FIT_FAIL ", label)

func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func _snap(tag: String) -> void:
	if not dest.is_empty():
		RenderingServer.force_draw(false, 0.0)
		var img := get_viewport().get_texture().get_image()
		_check(img.save_png(dest.path_join(tag + ".png")) == OK, tag)
	shots += 1

func _run() -> void:
	RenderingServer.render_loop_enabled = false
	var small := OS.get_environment("FIT_DIM") == "360x640"
	get_window().size = Vector2i(360, 640) if small else Vector2i(390, 844)
	await _wait(4)
	SafeArea.simulate_notch = not small
	if sid.is_empty():
		await _shop()
	else:
		await _field()
	print("FITTING ", get_window().size, " ", sid, " shots=", shots, " checks=", checks, " failures=", failures)
	get_tree().quit(0 if failures == 0 else 1)

func _shop() -> void:
	LocaleService.apply_locale(OS.get_environment("FIT_LANG"), false)
	GameState.sound_on = false
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	GameState.equipment.gems = 360
	var picker := HeroClassSelect.new()
	add_child(picker)
	await _wait(8)
	var notes := picker.find_child("FieldNotes", true, false) as ScrollContainer
	for chip in picker._wardrobe_buttons:
		_check(notes.get_global_rect().grow(1).encloses(chip.get_global_rect()), "price " + str(chip.name) + str(chip.get_global_rect()) + str(notes.get_global_rect()))
		_check(chip.size.y >= 24 and not chip.clip_text, "full name " + str(chip.name))
	_snap("picker")
	for item in ["royal_coronation", "sakura_samurai", "starlight_astral"]:
		var button := picker.find_child("Skin_" + item, true, false) as Button
		button.pressed.emit()
		await _wait(12)
		var panel := picker.fitting
		var safe := UiKit.safe_rect().grow(0.51)
		_check(safe.encloses(panel._panel.get_global_rect()), "panel " + item)
		_check(panel._cancel.has_focus(), "focus " + item)
		for b in [panel._confirm, panel._cancel]:
			_check(safe.encloses(b.get_global_rect()) and b.size.y >= 24, "target " + item)
		_check(panel._read.get_child(0).size.x <= panel._read.size.x + 0.5, "width " + item)
		_check(panel._read.get_child(0).size.y <= panel._read.size.y + 0.5, "scroll " + item + str(panel._read.get_child(0).size) + str(panel._read.size))
		_snap(item)
		panel._cancel.pressed.emit()
		await _wait(3)
		_check(GameState.equipment.gems == 360 and not GameState.profile.has("wardrobe"), "preview mutated profile")
	picker.queue_free()
	await _wait(3)
	GameState.profile.wardrobe = WardrobeLedger.clean({"owned": ["starlight_astral"]})
	var book := JourneyPanel.new()
	book.active_tab = "pass"
	book.pass_state_path = "user://fitting-pass.cfg"
	KnightPass.grant_xp(KnightPass.XP_PER_TIER * 30, book.pass_state_path)
	add_child(book)
	await _wait(10)
	(book.find_child("UnlockGoldenPassButton", true, false) as Button).pressed.emit()
	await _wait(10)
	var visible_area := book._scroll.get_global_rect().grow(0.6)
	var terms := book.find_child("PassValue", true, false) as Control
	var note: Label
	for label: Label in terms.find_children("*", "Label", true, false):
		if label.text.contains(tr("UI_FIT_DUPLICATE")):
			note = label
	_check(note != null and visible_area.encloses(note.get_global_rect()), "notice above confirmation")
	_check(visible_area.encloses(book._gold_confirm.get_global_rect()), "gold confirmation visible")
	_check((book.find_child("CancelGold", true, false) as Button).has_focus(), "default cancel")
	_check(GameState.equipment.gems == 360, "pass preview mutated wallet")
	_snap("pass")
	book.queue_free()
	await _wait(3)


func _field() -> void:
	var clock := preload("res://tools/first_minute/capture_clock.gd").new()
	clock.start(get_tree())
	var flow := preload("res://game/flow/main.tscn").instantiate() as FlowMain
	flow.rng_seed = 7
	flow.use_stand_ins = false
	add_child(flow)
	await _wait(8)
	LocaleService.apply_locale("zh_TW", false)
	GameState.sound_on = false
	GameState.equipment.gems = 360
	if sid != "default":
		_check(flow._character_transaction("skin_unlock", StringName("knight:" + sid)).ok, "purchase")
	_check(WardrobeLedger.worn(&"knight") == sid, "not equipped")
	flow._start_level(3, false)
	flow.get_session().spawner.stop()
	var arena: CombatArena = flow.get_arena()
	arena.spawn_telegraph_time = 0.0
	var hero := arena.get_player() as GoldiePlayer
	_check(hero._equipped_skin_id == sid, "actor")
	for dog in arena.get_companions():
		dog.set_physics_process(false)
	hero.global_position = Vector2(44, 183)
	hero.set_move_override(Vector2.ZERO)
	await _wait(110)
	hero.set_move_override(Vector2.RIGHT)
	await _wait(13)
	_snap("run")
	var trace := {"position": str(hero.global_position), "radius": hero.tuning.body_radius, "layer": hero.collision_layer, "mask": hero.collision_mask, "range": hero._normal_attack_reach()}
	hero.global_position = Vector2(65, 183)
	hero.set_move_override(Vector2.ZERO)
	hero.facing = Vector2.RIGHT
	hero.set_physics_process(false)
	var captain := arena.spawn_enemy(&"scarecrow_captain", Vector2(98, 181)) as CaptainBoss
	captain.phase = CaptainBoss.Phase.IDLE
	captain._phase_left = 60.0
	await _wait(36)
	hero.set_physics_process(true)
	var casting := false
	var release := -1
	for tick in 480:
		await get_tree().process_frame
		if hero.swing_count > 0 and not trace.has("hit"):
			trace.hit = tick
			trace.damage = hero.last_swing_damage
			trace.cooldown = hero._attack_cooldown
			_snap("hit")
		if trace.has("hit") and tick == trace.hit + 17:
			hero.add_loyalty(hero.tuning.loyalty_max)
			_check(hero.use_ultimate(), "cast")
		if casting and not hero.is_ultimate_charging():
			release = tick
			trace.ultimate = tick
			trace.boss_hp = captain.hp if is_instance_valid(captain) else 0
			_snap("ultimate")
			break
		casting = hero.is_ultimate_charging()
	_check(release > 0 and trace.get("damage", 0) > 0, "hit or ultimate")
	print("PARITY ", JSON.stringify(trace))
	flow._enter_camp()
	await _wait(50)
	_snap("camp")
	flow._leave_current()
	await _wait(4)
	var report := preload("res://ui/screens/results.tscn").instantiate()
	add_child(report)
	report.setup({"victory": true, "level_id": &"1-4", "level_name": "LEVEL_1_4", "time_sec": 74.0,
		"kills": 28, "hero_level": 4, "stars": 3, "tricks": [], "level_index": 3, "level_count": 6})
	await _wait(85)
	_snap("results")
	report.queue_free()
	await clock.finish(get_tree(), flow)
