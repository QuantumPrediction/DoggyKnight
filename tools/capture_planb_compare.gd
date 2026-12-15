extends Node
## Live OpenGL before/after visual verification harness for Plan B Ultra-HD Overhaul.
## Launched via tools/capture_planb_compare.tscn so all autoloads & ArtDirector are live.

var out := OS.get_environment("PLANB_CAPTURE_DIR")

func _ready() -> void:
	if out.is_empty():
		out = ProjectSettings.globalize_path("res://export/build/planb-capture")
	_run.call_deferred()

func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func _shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(out.path_join(label + ".png"))
	print("PLANB_CAPTURE ", label, " ", img.get_size())

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	TranslationServer.set_locale("zh_TW")
	get_window().size = Vector2i(540, 960)
	await _frames(6)

	GameState.reset_run()

	# 1. Title Screen
	var title: Node = load("res://ui/screens/title.tscn").instantiate()
	add_child(title)
	await _frames(65)
	await _shot("01_title")
	title.queue_free()
	await _frames(4)

	# 2. Chapter 1 Stage 1 — Sacred Glade Live Battle
	GameState.chapter = 1
	GameState.level_index = 0
	var arena1: Node = load("res://game/combat/arena.tscn").instantiate()
	add_child(arena1)
	arena1.set_background(load("res://assets/backgrounds/sword_stone.tscn"))
	arena1.spawn_companion(&"bulldog")
	arena1.spawn_enemy(&"scarecrow", Vector2(56, 128))
	arena1.spawn_enemy(&"crow", Vector2(128, 118))
	var hud_layer1 := CanvasLayer.new()
	hud_layer1.layer = 10
	add_child(hud_layer1)
	var hud1: Node = load("res://ui/hud/hud.tscn").instantiate()
	hud_layer1.add_child(hud1)
	EventBus.level_started.emit(&"1-1")
	arena1.get_player().invuln_left = 30.0
	await _frames(65)
	await _shot("02_arena_ch1")
	hud_layer1.queue_free()
	arena1.queue_free()
	await _frames(4)

	# 3. Chapter 6 Stage 4 — Avalon Throne Hall vs Mordred Boss
	GameState.chapter = 6
	GameState.reset_run()
	var arena6: Node = load("res://game/combat/arena.tscn").instantiate()
	add_child(arena6)
	arena6.set_background(load("res://assets/backgrounds/throne_hall.tscn"))
	arena6.get_player().invuln_left = 30.0
	arena6.spawn_enemy(&"mordred", Vector2(90, 122))
	var hud_layer6 := CanvasLayer.new()
	hud_layer6.layer = 10
	add_child(hud_layer6)
	var hud6: Node = load("res://ui/hud/hud.tscn").instantiate()
	hud_layer6.add_child(hud6)
	EventBus.level_started.emit(&"6-4")
	await _frames(60)
	await _shot("03_arena_ch6_boss")
	hud_layer6.queue_free()
	arena6.queue_free()
	await _frames(4)

	# 4. Chapter 1 Storybook Cutscene (Ch.1 Climax — Triumphant Arrival at Camelot, ending_3)
	GameState.chapter = 1
	var dialogue: Node = load("res://ui/dialogue/dialogue_box.tscn").instantiate()
	add_child(dialogue)
	dialogue.call("play", load("res://data/story/l6_after.tres"))
	await _frames(4)
	var guard := 0
	while int(dialogue.get("_index")) < 6 and guard < 20:
		dialogue.call("advance")
		await _frames(3)
		guard += 1
	await _frames(45)
	await _shot("04_story_ch1")
	dialogue.call("skip")
	dialogue.queue_free()
	await _frames(4)

	# 5. Wardrobe Coronation Gold Robe Fitting Preview
	var fitting := OutfitFitting.new(&"knight", "royal_coronation", WardrobeService.STATE_PATH)
	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 20
	add_child(ui_layer)
	ui_layer.add_child(fitting)
	await _frames(25)
	await _shot("05_outfit_coronation")
	ui_layer.queue_free()
	await _frames(4)

	get_tree().quit()
