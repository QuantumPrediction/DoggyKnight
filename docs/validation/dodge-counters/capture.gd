extends Node
## Both versions run the same HUD dash, enemy arrow and release in a staged battle.
const STEP := 1.0 / 60.0
const OFFSETS := {
	"knight": [Vector2(22, 0), Vector2(-25, 0), Vector2(0, -60)],
	"mage": [Vector2(58, 0), Vector2(-34, 54), Vector2(58, -39)],
	"archer": [Vector2(34, 0), Vector2(35, 30), Vector2(90, 0)],
}

var passed := true

func _ready() -> void:
	run.call_deferred()

func capture(tag: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var dir := OS.get_environment("CAPTURE_DIR")
	var width := OS.get_environment("SCREEN_WIDTH")
	if image.save_png(dir.path_join(width + "-" + tag + ".png")) != OK:
		get_tree().quit(2)

func run() -> void:
	var notched := OS.get_environment("SCREEN_WIDTH") == "390"
	SafeArea.simulate_notch = notched
	get_window().size = Vector2i(390,844) if notched else Vector2i(360,640)
	TranslationServer.set_locale("zh_TW")
	for role: String in ["knight","mage","archer"]:
		await fight(role)
	get_tree().quit(0 if passed else 5)

func fight(role: String) -> void:
	seed(415)
	RoundTableHeroes.clear_active()
	GameState.select_character(role)
	GameState.reset_run()
	var arena := preload("res://game/combat/arena.tscn").instantiate() as CombatArena
	arena.spawn_telegraph_time = 0
	add_child(arena)
	var hero := arena.player as GoldiePlayer
	hero.global_position = Vector2(58,172)
	hero.set_physics_process(false)
	var layer := CanvasLayer.new()
	add_child(layer)
	var hud := preload("res://ui/hud/hud.tscn").instantiate() as Control
	layer.add_child(hud)
	hero._refresh_combat_readiness()
	for i in 55:
		await get_tree().process_frame
	hud.dash_control.button.pressed.emit()
	var arrow := EnemyProjectile.launch(arena, preload("res://data/enemies/projectiles/arrow.tres"),
			hero.global_position - Vector2(10,0), Vector2.RIGHT, 24.0, 10)
	arrow._physics_process(0.1)
	if hero.perfect_dodge_count != 1:
		get_tree().quit(3)
		return
	for i in 17:
		hero._physics_process(STEP)
	hero.global_position = Vector2(59,177)
	var foes: Array[EnemyBase] = []
	for offset: Vector2 in OFFSETS[role]:
		var enemy := arena.spawn_enemy(&"scarecrow", hero.global_position + offset) as EnemyBase
		enemy.set_physics_process(false)
		enemy.max_hp = 1000
		enemy.hp = 1000
		enemy.state = EnemyBase.State.ACTIVE
		foes.append(enemy)
	await capture(role + "-ready")
	for tick in 80:
		hero._physics_process(STEP)
		if hero.swing_count > 0:
			break
		await get_tree().process_frame
	if hero.swing_count != 1:
		get_tree().quit(4)
		return
	if role == "mage":
		foes[1].global_position = hero.global_position - Vector2(14,0)
	# Freeze the actor's next attack, let the real projectile and painted FX resolve.
	for i in (6 if role == "knight" else (27 if role == "mage" else 17)):
		await get_tree().physics_frame
	await capture(role + "-contact")
	var losses := foes.map(func(f: EnemyBase) -> int: return 1000 - f.hp)
	print("REPLAY ", role, " ", losses)
	if OS.get_cmdline_user_args().has("--require-counters"):
		var expected := {"knight": [15, 15, 0], "mage": [23, 14, 0], "archer": [14, 9, 0]}
		passed = passed and losses == expected[role]
	layer.free()
	arena.free()
	await get_tree().process_frame
