extends Node
## Identical staged formations and movement inputs on both releases. Each cast uses production actors.
const ROOMS := {3: &"morgana", 4: &"kraken", 5: &"red_dragon", 6: &"mordred"}
var arena: CombatArena
var hud: CanvasLayer
var boss: BossBase
var hero: GoldiePlayer
var twin: DragonBoss
var ally: BulldogCompanion
var capture := OS.get_environment("CAPTURE_DIR")
var natural_party := OS.has_environment("NATURAL_PARTY")
var width := int(OS.get_environment("SCREEN_WIDTH")) if OS.has_environment("SCREEN_WIDTH") else 360

func _ready() -> void:
	run.call_deferred()

func run() -> void:
	get_window().size = Vector2i(390, 844) if width == 390 else Vector2i(360, 640)
	SafeArea.simulate_notch = width == 390
	TranslationServer.set_locale("zh_TW")
	for chapter: int in ROOMS:
		if natural_party and chapter != 6:
			continue
		for move in [false, true]:
			await encounter(chapter, move)
	get_tree().quit()

func photograph(tag: String) -> void:
	if capture.is_empty():
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img.save_png(capture.path_join("%d-%s.png" % [width, tag])) != OK:
		get_tree().quit(3)

func encounter(chapter: int, move: bool) -> void:
	seed(751)
	GameState.select_character(&"knight")
	GameState.reset_run()
	GameState.chapter = chapter
	arena = preload("res://game/combat/arena.tscn").instantiate()
	add_child(arena)
	arena.spawn_telegraph_time = 0.0
	var room := load("res://data/levels/level_%d_6.tres" % chapter) as LevelData
	arena.set_background(room.background)
	arena.setup_stage_props(chapter, 5)
	hud = CanvasLayer.new()
	add_child(hud)
	hud.add_child(preload("res://ui/hud/hud.tscn").instantiate())
	hero = arena.get_player() as GoldiePlayer
	hero.set_move_override(Vector2.ZERO)
	hero.set_physics_process(false)
	arena.entities.child_entered_tree.connect(func(n: Node) -> void:
		if n is EnemyBase:
			n.rng_seed_override = 751)
	boss = arena.spawn_enemy(ROOMS[chapter], Vector2(78, 152)) as BossBase
	boss.set_physics_process(false)
	if chapter == 5:
		twin = arena.spawn_enemy(&"white_dragon", Vector2(97, 178)) as DragonBoss
		twin.set_physics_process(false)
	if chapter == 6:
		ally = arena.spawn_companion(&"bulldog") as BulldogCompanion
		ally.set_physics_process(false)
	# Let the introductory HUD and entry effects clear before comparing tells.
	for i in 115:
		await get_tree().physics_frame
	hero.set_physics_process(true)
	hero._attack_cooldown = 8.0
	boss.state = EnemyBase.State.ACTIVE
	boss.target = hero
	boss.rng.seed = 751
	var dest := Vector2.ZERO
	match chapter:
		3:
			hero.global_position = Vector2(123, 164)
			dest = boss.global_position
			(boss as MorganaBoss)._start_teleport()
		4:
			hero.global_position = Layout.ARENA_RECT.get_center()
			var kraken := boss as KrakenBoss
			kraken.boss_phase = 2
			kraken._start_tentacles()
			dest = hero.global_position + kraken._slams[0].direction.orthogonal() * 37.0
		5:
			boss.global_position = Vector2(48, 178)
			twin.global_position = Vector2(97, 178)
			twin.state = EnemyBase.State.ACTIVE
			twin.phase = DragonBoss.Phase.IDLE
			twin._phase_left = 3
			twin.set_physics_process(true)
			hero.global_position = Vector2(74, 178)
			dest = Vector2(75, 224)
			(boss as DragonBoss)._start_breath_tell()
		6:
			boss.global_position = Vector2(90, 177)
			ally.global_position = Vector2(69, 177)
			hero.global_position = Vector2(72, 190)
			dest = Vector2(116, 181)
			var mordred := boss as MordredBoss
			mordred.boss_phase = 2
			mordred.raise_shield()
			if natural_party:
				ally.set_physics_process(true)
				hero._attack_cooldown = 0.0
	hero.invuln_left = 0.0
	boss.set_physics_process(true)
	var initial := hero.global_position
	var prefix := "%d-%s" % [chapter, "move" if move else "hold"]
	var first_rest := -1.0
	var shield_after_first := -1
	var twin_start := twin.hp if chapter == 5 else 0
	var held_sign := ""
	# The fixed comparison suppresses autoattacks. The party replay keeps both actors on their normal cadence.
	var guard_hits: Array[Dictionary] = []
	var previous_shield := (boss as MordredBoss).shield_hp if chapter == 6 else 0
	for tick in range(1, 661 if natural_party else 121):
		if natural_party and move:
			dest = CombatMath.clamp_to_arena(boss.global_position + ally.global_position.direction_to(boss.global_position) * 26.0, 8.0)
		if move and tick >= 5:
			var offset := dest - hero.global_position
			hero.set_move_override(offset.normalized() if offset.length() > 1.8 else Vector2.ZERO)
		if not natural_party and chapter == 6 and tick in [65, 78, 91, 104, 117]:
			# The actual companion bump. Keep the same blow count on both routes.
			ally._target_enemy = boss
			ally._bump()
			if tick == 65:
				shield_after_first = (boss as MordredBoss).shield_left
		await get_tree().physics_frame
		if first_rest < 0 and ((boss is MorganaBoss and boss.phase == MorganaBoss.Phase.RECOVER) or (boss is KrakenBoss and boss.phase == KrakenBoss.Phase.RECOVER)):
			first_rest = boss._phase_left
		if natural_party and boss.shield_left != previous_shield:
			guard_hits.append({"tick":tick,"remaining":boss.shield_left})
			previous_shield = boss.shield_left
		var cue := boss.get_node_or_null("CounterSign")
		if cue != null and cue.visible and cue.confirmed:
			held_sign = str(cue.message)
		if natural_party and not boss.shield_up:
			break
		if tick == 20 or tick == (119 if chapter == 6 else (51 if chapter == 3 else 76)):
			await photograph(prefix + ("-tell" if tick == 20 else "-resolve"))
	print("PARTY " if natural_party else "OPENING ", JSON.stringify({"room":chapter, "move":move, "travel":snappedf(initial.distance_to(hero.global_position),0.1),
			"vigor":GameState.vigor, "recover":snappedf(first_rest,0.01), "tentacles":boss.tentacles_struck if chapter==4 else 0,
			"partner_loss":twin_start-twin.hp if chapter==5 else 0, "shield_after_first":shield_after_first,
			"shield_left":boss.shield_left if chapter==6 else -1, "shield_breaks":boss.shield_breaks if chapter==6 else 0,
			"success_cue":held_sign, "natural_shield_hits":guard_hits}))
	hud.free()
	arena.free()
	twin = null
	ally = null
	await get_tree().process_frame
