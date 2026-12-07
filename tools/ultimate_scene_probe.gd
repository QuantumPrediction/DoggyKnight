extends Node
## Matched production ultimates, one fresh process per class. Use --fixed-fps 60.
## Set ULTIMATE_CAPTURE for a real X11 pass. The two draws only change a canvas RID.

const ROLES := ["knight", "mage", "archer"]
const HERO_AT := Vector2(70, 159)
const FOES := [
	[&"scarecrow_archer", Vector2(151, 93)],
	[&"scarecrow", Vector2(104, 149)],
	[&"scarecrow", Vector2(126, 166)],
	[&"scarecrow", Vector2(31, 257)],
]
const CAST := 32
const END := CAST + 90

var role := "knight"
var out := ""
var tick := -1
var release := -1
var used := 0
var serial := 0
var arena: CombatArena
var hero: GoldiePlayer
var hud: Control
var foes: Array[EnemyBase] = []
var bow: ArcherEnemy
var trace: Array = []
var moments := {}
var pending := ""
var pending_tick := -1
var launch_dirs: Array = []
var failed := false


func _ready() -> void:
	process_physics_priority = 1000
	process_priority = 1000
	get_window().size = Vector2i(360, 640)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--role="):
			role = arg.trim_prefix("--role=")
		if arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
	if role not in ROLES or not out.is_absolute_path() or DirAccess.make_dir_recursive_absolute(out) != OK:
		push_error("Supply --role=knight|mage|archer and an absolute --out=directory")
		get_tree().quit(2)
		return
	seed(190041)
	GameState.hero_class = StringName(role)
	GameState.reset_run()
	GameState.difficulty = &"normal"
	GameState.chapter = 1
	GameState.level_index = 3
	GameState.sound_on = false
	GameState.music_on = false
	GameState.haptics_on = false
	Loot.seed_rng(190241)
	get_tree().node_added.connect(_seed_node)
	EventBus.ultimate_used.connect(func() -> void: used += 1)
	arena = preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	arena.spawn_telegraph_time = 0.0
	add_child(arena)
	arena.set_background(preload("res://assets/backgrounds/wheat_field.tscn"))
	hero = arena.get_player() as GoldiePlayer
	hero.global_position = HERO_AT
	# Isolate the ultimate's HP changes from automatic basic attacks. All cast
	# clocks, target selection, enemy movement and projectile impacts run normally.
	hero._attack_cooldown = 3.0
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	hud = preload("res://ui/hud/hud.tscn").instantiate()
	layer.add_child(hud)
	hero.add_loyalty(hero.tuning.loyalty_max)
	hero._emit_vigor()


func _seed_node(node: Node) -> void:
	if node is EnemyBase:
		serial += 1
		node.rng_seed_override = 190041 + 97 * serial
	if node is GoldiePlayer:
		node.rng.seed = 190142
	if node is HeroProjectile and node.ultimate:
		launch_dirs.append(_xy(node.direction))


func _physics_process(_delta: float) -> void:
	if hero == null:
		return
	tick += 1
	if tick == CAST - 7:
		for spec: Array in FOES:
			foes.append(arena.spawn_enemy(spec[0], spec[1]) as EnemyBase)
		bow = foes[0] as ArcherEnemy
		# The ordinary archer now takes a ranged slot and starts its normal aim.
		bow._cooldown_left = 0.0
	if tick == CAST - 1:
		_check(bow._telegraph != null and bow._telegraph.is_visible_damage_warning(), "no true aim before cast")
		_check(hud.ultimate_button.visible and not hud.ultimate_button.disabled, "ultimate is not ready")
		_shot("ready")
	if tick == CAST:
		for down: bool in [true, false]:
			var key := InputEventKey.new()
			key.physical_keycode = KEY_SPACE
			key.keycode = KEY_SPACE
			key.pressed = down
			get_viewport().push_input(key)
		_check(used == 1 and hero.is_ultimate_charging(), "real Space input did not spend one cast")
		_shot("onset")
	if tick == CAST + 10:
		_shot("charge")
	if tick > CAST and release < 0 and not hero.is_ultimate_charging():
		release = tick
		_shot("strike")
	elif release >= 0 and tick == release + 6:
		_shot("follow")
	elif release >= 0 and tick == release + 24:
		_shot("settle")
	if tick >= CAST - 1:
		_trace_tick()
	if tick == END:
		_check(used == 1 and release > CAST and not hud.cut_in.is_playing(), "invalid cast or unclosed cut-in")
		_check(launch_dirs.size() == (5 if role == "archer" else 0), "unexpected ultimate projectile launch count")
		_check(not is_instance_valid(hero._ult_overlay), "presentation overlay survived recovery")
		_shot("clear")


func _xy(value: Vector2) -> Array:
	return [snappedf(value.x, .00001), snappedf(value.y, .00001)]


func _rect(node: Control) -> Array:
	var r := node.get_global_rect()
	return _xy(r.position) + _xy(r.size)


func _mark() -> AttackTelegraph:
	return bow._telegraph if is_instance_valid(bow) and is_instance_valid(bow._telegraph) else null


func _trace_tick() -> void:
	var bodies: Array = []
	for enemy in foes:
		if not is_instance_valid(enemy):
			bodies.append(null)
		else:
			bodies.append([_xy(enemy.global_position), enemy.hp, int(enemy.state)])
	var arrows: Array = []
	for p: HeroProjectile in get_tree().get_nodes_in_group(&"hero_projectile"):
		if p.ultimate and not p.is_queued_for_deletion():
			arrows.append([_xy(p.global_position), _xy(p.direction), p.hits, p.damage])
	var mark := _mark()
	var lane: Array = []
	if mark:
		lane = [_xy(mark.global_position), _xy(mark.direction), snappedf(mark.length, .00001),
				mark.width, snappedf(mark.progress, .00001), mark.aim_locked]
	trace.append([tick - CAST, _xy(hero.global_position), _xy(hero.facing), GameState.vigor,
			snappedf(hero.loyalty, .00001), hero.ultimate_count, hero.swing_count,
			hero.is_ultimate_charging(), bodies, arrows, lane])


func _presentation() -> Dictionary:
	var info := {"overlay_live": false, "rings": [], "new_ultimate_art": []}
	if is_instance_valid(hero._ult_overlay):
		info.overlay_live = not hero._ult_overlay.is_queued_for_deletion()
		info.overlay_age_s = snappedf(hero._ult_overlay._age, .00001)
		info.overlay_duration_s = snappedf(hero._ult_overlay.duration, .00001)
	for node in get_tree().get_nodes_in_group(&"combat_fx"):
		if node.is_queued_for_deletion():
			continue
		if node is RingFx:
			info.rings.append([_xy(node.global_position), node.from_radius, node.to_radius,
					snappedf(node._age, .00001), node.duration])
		var script := node.get_script() as Script
		if script != null and "ultimate" in script.resource_path:
			info.new_ultimate_art.append([script.resource_path, _xy(node.global_position)])
	return info


func _shot(label: String) -> void:
	pending = label
	pending_tick = tick


func _process(_delta: float) -> void:
	if pending.is_empty():
		return
	var label := pending
	pending = ""
	_check(pending_tick == tick, "capture skipped physics tick")
	var mark := _mark()
	var screen := get_viewport().get_stretch_transform()
	var entry := {"t": tick - CAST, "screen_hero": _xy(screen * hero.get_global_transform_with_canvas().origin),
			"camera_offset": _xy(arena.camera.offset), "pause": _rect(hud.pause_button),
			"ultimate": _rect(hud.ultimate_button), "guard": _rect(hud.companion_guard.button),
			"cut_in": hud.cut_in.is_playing(), "true_bow_warning": mark != null and mark.is_visible_damage_warning()}
	entry.presentation = _presentation()
	if mark != null:
		var to_pixel := screen * mark.get_global_transform_with_canvas()
		entry.lane_px = [_xy(to_pixel * Vector2.ZERO), _xy(to_pixel * (mark.direction * mark.length)), mark.width]
	if not OS.get_environment("ULTIMATE_CAPTURE").is_empty() and DisplayServer.get_name() != "headless":
		RenderingServer.force_draw(false)
		var frame := get_viewport().get_texture().get_image()
		_check(frame != null and frame.get_size() == Vector2i(360, 640), "missing 360x640 viewport")
		if frame != null:
			_check(frame.save_png(out.path_join(label + ".png")) == OK, "cannot save " + label)
			if mark != null and entry.true_bow_warning:
				# A second render in the same callback preserves animation, flash,
				# camera and AI. Only the real archer's canvas item is suppressed.
				RenderingServer.canvas_item_set_visible(mark.get_canvas_item(), false)
				RenderingServer.force_draw(false)
				var uninked := get_viewport().get_texture().get_image()
				RenderingServer.canvas_item_set_visible(mark.get_canvas_item(), true)
				_check(uninked.save_png(out.path_join(label + "-no-lane.png")) == OK, "cannot save lane subtraction")
	moments[label] = entry
	if label == "clear":
		_write("physics.json", {"role": role, "release_tick": release - CAST, "directions": launch_dirs, "rows": trace})
		_write("samples.json", moments)
		print("ULTIMATE_PROBE ", role, " release=", release - CAST, " launches=", launch_dirs.size(), " frames=", trace.size())
		get_tree().quit(1 if failed else 0)


func _check(ok: bool, why: String) -> void:
	if not ok:
		failed = true
		push_error(role + ": " + why)


func _write(file: String, data: Variant) -> void:
	var stream := FileAccess.open(out.path_join(file), FileAccess.WRITE)
	if stream == null:
		_check(false, "cannot save " + file)
		return
	stream.store_string(JSON.stringify(data) + "\n")
