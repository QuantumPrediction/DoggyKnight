extends Node
## Live OpenGL before/after visual verification harness for Plan B Batch 2 (Ch.2-3 Arenas + 7 Heroes).
## Launched via tools/capture_planb_batch2.tscn at 540x960 (3x logical scale) with all autoloads active.

var out := OS.get_environment("PLANB_B2_CAPTURE_DIR")

func _ready() -> void:
	if out.is_empty():
		out = ProjectSettings.globalize_path("res://export/build/planb-batch2-capture")
	_run.call_deferred()

func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func _shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(out.path_join(label + ".png"))
	print("PLANB_B2_CAPTURE ", label, " ", img.get_size())

func _capture_arena(ch: int, lvl: int, bg_id: String, enemies: Array, label: String, level_code: StringName) -> void:
	GameState.chapter = ch
	GameState.level_index = lvl
	GameState.reset_run()
	var arena: Node = load("res://game/combat/arena.tscn").instantiate()
	add_child(arena)
	arena.set_background(load("res://assets/backgrounds/%s.tscn" % bg_id))
	arena.get_player().invuln_left = 30.0
	if ch == 2 and lvl == 0:
		arena.spawn_companion(&"bulldog")
	for entry: Array in enemies:
		arena.spawn_enemy(entry[0], entry[1])
	var hud_layer := CanvasLayer.new()
	hud_layer.layer = 10
	add_child(hud_layer)
	var hud: Node = load("res://ui/hud/hud.tscn").instantiate()
	hud_layer.add_child(hud)
	EventBus.level_started.emit(level_code)
	await _frames(60)
	await _shot(label)
	hud_layer.queue_free()
	arena.queue_free()
	await _frames(4)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	TranslationServer.set_locale("zh_TW")
	get_window().size = Vector2i(540, 960)
	await _frames(6)

	# 1. Chapter 2 Stage 1 — Castle Town
	await _capture_arena(2, 0, "castle_town", [[&"armored_husk", Vector2(56, 130)], [&"gargoyle", Vector2(126, 118)]], "01_ch2_castle_town", &"2-1")

	# 2. Chapter 2 Stage 6 — Green Chapel Boss (Green Knight)
	await _capture_arena(2, 5, "green_chapel", [[&"green_knight", Vector2(90, 122)]], "02_ch2_green_chapel", &"2-6")

	# 3. Chapter 3 Stage 1 — Misty Lake
	await _capture_arena(3, 0, "misty_lake", [[&"shadow_wolf", Vector2(58, 128)], [&"foxfire", Vector2(126, 118)]], "03_ch3_misty_lake", &"3-1")

	# 4. Chapter 3 Stage 6 — Tower Top Boss (Morgana)
	await _capture_arena(3, 5, "tower_top", [[&"morgana", Vector2(90, 122)]], "04_ch3_tower_top", &"3-6")

	# 5. Hero Select — Archer + All 6 Hero Tabs
	GameState.chapters_cleared = 4
	RoundTableHeroes.clear_active()
	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 20
	add_child(ui_layer)
	var picker := HeroClassSelect.new()
	ui_layer.add_child(picker)
	await _frames(6)
	picker.select(&"archer")
	await _frames(14)
	await _shot("05_hero_select_archer")

	# 6. Hero Select — Sir Lancelot (Shiba Inu Lancer)
	picker.select(&"lancelot_shiba")
	await _frames(14)
	await _shot("06_hero_select_lancelot")

	ui_layer.queue_free()
	await _frames(4)
	get_tree().quit()
