extends Node
## Staged 1-4 close-up using production contact, camera, particles, numbers and defeat.
## --fixed-fps 60. FIRST_OUT is optional in headless mode. Never use a regular save.

var frame := 0
var contacts := {}
var sounds := {}
var _last := {}
var numbers := []
var _out := OS.get_environment("FIRST_OUT")
var _reduced := "--reduced" in OS.get_cmdline_user_args()
const BEFORE := 8
var _previous: Array[Image] = []
var _frames := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _on_added(node: Node) -> void:
	if node is DamageNumber:
		numbers.append([frame, node.value, node.style])


func _run() -> void:
	RenderingServer.render_loop_enabled = false
	SafeArea.simulate_notch = get_window().size.x == 390
	var clock := preload("res://tools/first_minute/capture_clock.gd").new()
	clock.start(get_tree())
	var flow := preload("res://game/flow/main.tscn").instantiate() as FlowMain
	flow.rng_seed = 7
	flow.use_stand_ins = false
	add_child(flow)
	for i in 8:
		await get_tree().process_frame
	LocaleService.apply_locale("zh_TW", false)
	ControlsConfig.set_reduce_flashes(_reduced)
	GameState.sound_on = true
	flow._start_level(3, false)
	flow.get_session().spawner.stop()
	var arena: CombatArena = flow.get_arena()
	arena.spawn_telegraph_time = 0.0
	var hero := arena.get_player() as GoldiePlayer
	hero.global_position = Vector2(65, 183)
	hero.set_move_override(Vector2.ZERO)
	hero.facing = Vector2.RIGHT
	hero.set_physics_process(false)
	for dog in arena.get_companions():
		dog.set_physics_process(false)
	var captain := arena.spawn_enemy(&"scarecrow_captain", Vector2(98, 181)) as CaptainBoss
	# Hold the target still for the four beats, preserving normal damage and death.
	captain.phase = CaptainBoss.Phase.IDLE
	captain._phase_left = 60.0
	for i in 160:
		await get_tree().process_frame
	EventBus.trick_chosen.emit(&"high_five")
	var extra := arena.spawn_enemy(&"scarecrow_elite", Vector2(86, 199)) as EnemyBase
	extra.set_physics_process(false)
	get_tree().node_added.connect(_on_added)
	hero.set_physics_process(true)
	var was_casting := false
	var hit_count := 0
	var finish := -1
	var check := {"toast_over_boss": 0}
	var initial_hp := captain.hp
	_last = Sfx._last_played.duplicate()
	for tick in 1400:
		frame = tick
		await get_tree().process_frame
		if flow.get_hud().boss_bar.visible and flow.get_hud().achievement_toast.is_showing():
			check.toast_over_boss += 1
		if flow.is_choice_open():
			flow.get_trick_choice().call("choose", 0)
		if is_instance_valid(captain) and captain.boss_phase == 2 and captain.phase == CaptainBoss.Phase.IDLE:
			captain._phase_left = 60.0
		if hero.swing_count > hit_count:
			hit_count = hero.swing_count
			if hit_count == 1:
				contacts.normal = frame
				check.normal = hero.last_swing_damage
				check.knock_dot = extra._knock_velocity.dot(extra.global_position - hero.global_position)
				check.flash = extra._material.get_shader_parameter("flash") if extra._material else null
				extra.set_physics_process(true)
			elif hit_count == 3:
				contacts.third = frame
				check.third = hero.last_swing_damage
				check.triggers = hero.abilities.triggers(&"high_five")
		if contacts.has("third") and frame == contacts.third + 17:
			hero.add_loyalty(hero.tuning.loyalty_max)
			check.cast = hero.use_ultimate()
			check.start = frame
		if was_casting and not hero.is_ultimate_charging():
			contacts.ultimate = frame
		was_casting = hero.is_ultimate_charging()
		if finish < 0 and is_instance_valid(captain) and captain.defeated:
			contacts.down = frame
			check.boss_hp = [initial_hp, captain.hp]
			finish = frame + 50
		for id in Sfx._last_played:
			if _last.get(id) != Sfx._last_played[id]:
				if not sounds.has(id):
					sounds[id] = []
				sounds[id].append(frame)
				_last[id] = Sfx._last_played[id]
		if not _out.is_empty():
			_capture()
		if frame == finish:
			break
	var pass_checks: bool = contacts.size() == 4 and check.knock_dot > 0 and check.triggers == 1 and check.cast and check.third > check.normal
	if pass_checks:
		pass_checks = check.flash != null and check.flash > 0 and (not _reduced or check.flash < 0.16)
		pass_checks = pass_checks and (_out.is_empty() or _frames == 4 * BEFORE + 3 * 16 + 51)
		pass_checks = pass_checks and check.toast_over_boss == 0 and check.boss_hp[1] == 0
		var cues := {"normal": "hit", "third": "crit", "ultimate": "ultimate", "down": "hit"}
		for beat: String in cues:
			# Sfx throttles by wall time. Only require dispatch on the rendered pass.
			if not _out.is_empty():
				pass_checks = pass_checks and contacts[beat] in sounds.get(cues[beat], [])
			pass_checks = pass_checks and numbers.any(func(item: Array) -> bool: return item[0] == contacts[beat])
	print("REEL ", JSON.stringify({"contacts": contacts, "check": check, "numbers": numbers,
			"audio": sounds, "reduced": _reduced, "frames_written": _frames, "ok": pass_checks}))
	await clock.finish(get_tree(), flow)
	get_tree().quit(0 if pass_checks else 1)


func _capture() -> void:
	RenderingServer.force_draw(false, 0.0)
	var image := get_viewport().get_texture().get_image()
	for key in contacts:
		var offset: int = frame - contacts[key]
		if offset == 0:
			for i in _previous.size():
				_save(_previous[i], key, i - _previous.size())
		if offset >= 0 and offset <= (50 if key == "down" else 15):
			_save(image, key, offset)
	_previous.append(image)
	if _previous.size() > BEFORE:
		_previous.pop_front()


func _save(image: Image, key: String, offset: int) -> void:
	var path := _out.path_join("%s_%+03d.png" % [key, offset])
	if image.save_png(path) == OK:
		_frames += 1
