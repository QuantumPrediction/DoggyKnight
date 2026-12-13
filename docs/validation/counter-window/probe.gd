extends Node
## Matched first-room formation. Positions are staged; guard, charge and attack are production code.
const STEP := 1.0 / 60.0
var out := OS.get_environment("CAPTURE_DIR")

func _ready() -> void:
	run.call_deferred()

func record(label: String, hero: GoldiePlayer, hud: Control) -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var surface := hud.get("combat_readout") as CombatReadout
	print("HUD ", label, " ", [surface.action.text, surface.detail.text, hero.equipment_combat.charged_left])
	if get_viewport().get_texture().get_image().save_png(out.path_join(label + ".png")) != OK:
		get_tree().quit(2)

func run() -> void:
	seed(732)
	TranslationServer.set_locale("zh_TW")
	GameState.select_character(&"dawn_knight")
	GameState.reset_run()
	RoundTableHeroes.clear_active()
	var room := preload("res://game/combat/arena.tscn").instantiate()
	add_child(room)
	room.set_background(preload("res://assets/backgrounds/farm_fence.tscn"))
	room.spawn_telegraph_time = 0.0
	var hero := room.get_player() as GoldiePlayer
	hero.set_physics_process(false)
	hero.global_position = Vector2(82, 194)
	hero.set_move_override(Vector2.UP)
	var dog := room.spawn_companion(&"shield_echo") as BulldogCompanion
	dog.set_physics_process(false)
	dog.global_position = Vector2(74, 202)
	var target := room.spawn_enemy(&"scarecrow", Vector2(88, 130)) as EnemyBase
	target.set_physics_process(false)
	target.state = EnemyBase.State.ACTIVE
	var archer := room.spawn_enemy(&"scarecrow_archer", Vector2(127, 109)) as EnemyBase
	archer.set_physics_process(false)
	archer.state = EnemyBase.State.ACTIVE
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var hud := preload("res://ui/hud/hud.tscn").instantiate()
	layer.add_child(hud)
	hud.companion_guard.button.pressed.emit()
	dog.global_position = dog.rally_destination
	dog._physics_process(STEP)
	assert(dog.is_protecting(hero.global_position))
	dog.block_projectile(null)
	assert(hero.equipment_combat.charged_left > 0.0)
	for spec: Array in [[360,640,false],[390,844,true]]:
		get_window().size = Vector2i(spec[0],spec[1])
		SafeArea.simulate_notch = spec[2]
		for near: bool in [false,true]:
			target.global_position = Vector2(93,177) if near else Vector2(88,130)
			hero._physics_process(0.0)
			hero._refresh_combat_readiness()
			await record(("near" if near else "far") + str(spec[0]), hero, hud)
	var hp := target.hp
	hero.set_move_override(Vector2.ZERO)
	for i in 60:
		hero._physics_process(STEP)
		if target.hp < hp:
			break
	print("COUNTER ", [hp-target.hp, hero.equipment_combat.charged_left])
	get_tree().quit(0 if target.hp < hp and hero.equipment_combat.charged_left == 0 else 2)
