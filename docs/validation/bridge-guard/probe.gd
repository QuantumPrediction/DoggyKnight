extends Node
## Matched fixed-step captures of production actors. The formation and initial attack are staged.
const STEP := 1.0 / 60.0
var out := OS.get_environment("CAPTURE_DIR")

func _ready() -> void:
	run.call_deferred()

func snap(label: String) -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var err := get_viewport().get_texture().get_image().save_png(out.path_join(label + ".png"))
	if err != OK:
		get_tree().quit(2)

func run() -> void:
	seed(824)
	TranslationServer.set_locale("zh_TW")
	var subject := OS.get_environment("SUBJECT")
	var width := int(OS.get_environment("SCREEN_WIDTH"))
	get_window().size = Vector2i(390,844) if width == 390 else Vector2i(360,640)
	SafeArea.simulate_notch = width == 390
	var role: StringName = &"moon_sage" if subject == "tristan_corgi" else &"golden_knight"
	GameState.select_character(role)
	GameState.reset_run()
	RoundTableHeroes.clear_active()
	if subject == "progress":
		GameState.profile.hero_shards = 20
		var picker := HeroClassSelect.new()
		add_child(picker)
		picker.select(&"moon_sage")
		for frame in 3:
			await get_tree().process_frame
		var notes := picker.find_child("FieldNotes", true, false) as ScrollContainer
		notes.scroll_vertical = int(notes.get_v_scroll_bar().max_value)
		await snap("progress" + str(width))
		get_tree().quit()
		return
	if subject != "bridge":
		RoundTableHeroes.set_active_hero(StringName(subject), 4)
	var arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	add_child(arena)
	arena.spawn_telegraph_time = 0.0
	arena.set_background(preload("res://assets/backgrounds/bridge.tscn"))
	var hero := arena.get_player() as GoldiePlayer
	hero.set_physics_process(false)
	hero.global_position = Vector2(111,177) if subject == "bridge" else Vector2(77,170)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(preload("res://ui/hud/hud.tscn").instantiate())
	var prefix := subject + str(width) + "-"
	if subject == "bridge":
		var boss := arena.spawn_enemy(&"black_knight", Vector2(36,177)) as BlackKnightBoss
		var dog := arena.spawn_companion(&"bulldog") as BulldogCompanion
		boss.set_physics_process(false)
		dog.set_physics_process(false)
		boss.target = hero
		hero.facing = Vector2.LEFT
		dog.request_rally()
		dog.global_position = dog.rally_destination
		dog._physics_process(STEP)
		boss._start_charge()
		for tick in 90:
			await get_tree().physics_frame
			boss._physics_process(STEP)
			if tick == 37:
				await snap(prefix + "tell")
			if tick == 75:
				await snap(prefix + "contact")
		print("BRIDGE hp=", GameState.vigor, " charge=", hero.equipment_combat.charged_left, " boss_phase=", boss.phase, " x=", boss.position.x)
	else:
		var target := arena.spawn_enemy(&"scarecrow", Vector2(99,170)) as EnemyBase
		target.set_physics_process(false)
		hero._start_windup()
		await snap(prefix + "ready")
		hero._swing()
		await snap(prefix + "release")
		for tick in 7:
			hero._update_visuals(STEP, Vector2.ZERO)
		await snap(prefix + "recover")
		hero.loyalty = hero.tuning.loyalty_max
		hero.use_ultimate()
		for tick in 30:
			await get_tree().physics_frame
			if hero.is_ultimate_charging():
				hero._tick_ultimate(STEP)
			if tick == 12:
				await snap(prefix + "ultimate-ready")
			if tick == 26:
				await snap(prefix + "ultimate-release")
		print("CAST ", subject, " left=", hero._ult_left, " casts=", hero.ultimate_count, " heals=", hero.ballad_ult_heals)
	get_tree().quit()
