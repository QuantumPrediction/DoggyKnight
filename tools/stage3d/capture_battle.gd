extends Node
## 立體公仔試作的實機截圖:在第一章的草原上擺主角、鬥牛犬、稻草人、弓兵與烏鴉,讓它們真的打起來,定時拍照。
## 用法:STAGE3D_DIR=/tmp/out [STAGE3D_MODE=3d|paint] [STAGE3D_CLASS=knight|mage|archer] xvfb-run -a godot --rendering-driver opengl3 \
##       --windowed --resolution 1170x2532 --path . res://tools/stage3d/capture_battle.tscn

var out := OS.get_environment("STAGE3D_DIR")
var mode := OS.get_environment("STAGE3D_MODE")
var role := OS.get_environment("STAGE3D_CLASS")


func _ready() -> void:
	if out.is_empty():
		out = ProjectSettings.globalize_path("res://export/build/stage3d")
	Stage3D.force(mode != "paint")
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(out.path_join(label + ".png"))
	print("STAGE3D_SHOT ", label, " ", img.get_size())


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	TranslationServer.set_locale("zh_TW")
	get_tree().root.size = DisplayServer.window_get_size()
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(false)
	GameState.reset_run()
	if role != "":
		GameState.hero_class = StringName(role)
	await _frames(4)
	var arena := (load("res://game/combat/arena.tscn") as PackedScene).instantiate() as CombatArena
	add_child(arena)
	arena.set_background(load("res://assets/backgrounds/meadow.tscn"))
	var player := arena.get_player() as GoldiePlayer
	player.invuln_left = 6000.0
	player.global_position = Vector2(90, 226)
	arena.spawn_companion(&"bulldog")
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var hud: Node = load("res://ui/hud/hud.tscn").instantiate()
	layer.add_child(hud)
	EventBus.level_started.emit(&"1-1")
	await _frames(70)
	hud.title_card.hide()
	var tag := "%s_%s" % ["3d" if Stage3D.enabled() else "paint", String(GameState.hero_class)]
	await _shot("%s_0_ready" % tag)
	arena.spawn_enemy(&"scarecrow", Vector2(52, 150))
	arena.spawn_enemy(&"scarecrow", Vector2(128, 140))
	arena.spawn_enemy(&"scarecrow", Vector2(90, 110))
	arena.spawn_enemy(&"scarecrow_archer", Vector2(140, 92))
	arena.spawn_enemy(&"crow", Vector2(40, 100))
	await _frames(50)
	await _shot("%s_1_approach" % tag)
	# 主角往上迎戰,邊走邊拍
	player.set_move_override(Vector2(0.25, -1.0).normalized())
	await _frames(16)
	await _shot("%s_2_run" % tag)
	await _frames(14)
	player.clear_move_override()
	for i in 6:
		if i % 2 == 0:
			arena.spawn_enemy(&"scarecrow", player.global_position + Vector2(-34 + 30 * i, -36))
			arena.spawn_enemy(&"scarecrow", player.global_position + Vector2(30 - 22 * i, 34))
		await _frames(14)
		await _shot("%s_3_fight_%d" % [tag, i])
	player.set_move_override(Vector2(-1.0, 0.3).normalized())
	await _frames(14)
	await _shot("%s_4_side" % tag)
	player.set_move_override(Vector2(0.6, 1.0).normalized())
	await _frames(14)
	await _shot("%s_5_toward" % tag)
	player.clear_move_override()
	await _frames(40)
	await _shot("%s_6_late" % tag)
	get_tree().quit()
