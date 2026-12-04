extends Node
## 從正式場景重播本輪的出場、戰鬥、戰利品、結算與敘事畫面。
var folder := OS.get_environment("FIELDCRAFT_FRAMES")
var failed := false

func _ready() -> void:
	if folder.is_empty() or DisplayServer.get_name() == "headless":
		get_tree().quit(2)
		return
	run.call_deferred()

func ticks(count: int) -> void:
	for i in count:
		await get_tree().process_frame

func take(tag: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var dim := get_window().size
	if image == null or image.get_size() != dim:
		failed = true
		return
	var file := "%dx%d-%s.png" % [dim.x, dim.y, tag]
	if image.save_png(folder.path_join(file)) != OK:
		failed = true

func run() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	TranslationServer.set_locale("zh_TW")
	seed(41)
	for dim: Vector2i in [Vector2i(360, 640), Vector2i(390, 844)]:
		get_window().size = dim
		SafeArea.simulate_notch = dim.y == 844
		await ticks(3)
		GameState.reset_run()
		var arena: Node = preload("res://game/combat/arena.tscn").instantiate()
		add_child(arena)
		var layer := CanvasLayer.new()
		add_child(layer)
		var hud: Node = preload("res://ui/hud/hud.tscn").instantiate()
		layer.add_child(hud)
		await ticks(3)
		for chapter in range(1, 7):
			GameState.chapter = chapter
			EventBus.level_started.emit(StringName("%d-2" % chapter))
			await ticks(26)
			await take("chapter-%d" % chapter)
		await ticks(120)
		var joy := TouchJoystick.new()
		layer.add_child(joy)
		var press := InputEventScreenTouch.new()
		press.pressed = true
		press.position = Vector2(40, 200)
		joy.handle_input(press)
		await take("thumb-rest")
		var drag := InputEventScreenDrag.new()
		for distance: int in [8, 19]:
			drag.position = press.position + Vector2(1,-1).normalized() * distance
			joy.handle_input(drag)
			await take("thumb-%d" % distance)
		press.pressed = false
		joy.handle_input(press)
		await ticks(3)
		await take("thumb-release")
		joy.free()
		var threats: Array[AttackTelegraph] = [AttackTelegraph.make_circle(17), AttackTelegraph.make_sector(24, Vector2.RIGHT, 0.75), AttackTelegraph.make_line(Vector2(0.7,-1), 60, 10), AttackTelegraph.make_arrival_circle(13)]
		for i in threats.size():
			var threat := threats[i]
			arena.add_child(threat)
			threat.position = [Vector2(47,108),Vector2(100,113),Vector2(60,205),Vector2(137,198)][i]
		threats[2].show_aim_lock = true
		for amount: float in [0.36, 0.91]:
			for threat in threats:
				threat.progress = amount
			threats[2].aim_locked = amount > 0.8
			await take("warnings-%d" % roundi(amount * 100))
		for threat in threats: threat.free()
		for count: int in [2, 5, 10, 20, 112]:
			EventBus.combo_changed.emit(count)
			await ticks(6)
			await take("combo-%d" % count)
		EventBus.combo_changed.emit(0)
		EventBus.vigor_changed.emit(19, 100)
		await ticks(28)
		await take("vigor-low")
		EventBus.vigor_changed.emit(56, 100)
		await ticks(8)
		await take("vigor-gain")
		EventBus.loyalty_changed.emit(100, 100)
		await ticks(28)
		await take("loyalty-full")
		EventBus.boss_appeared.emit(&"black_knight")
		EventBus.boss_hp_changed.emit(700,700)
		await ticks(25)
		await take("boss-steady")
		EventBus.boss_hp_changed.emit(310,700)
		EventBus.boss_phase_changed.emit(2)
		await ticks(5)
		await take("boss-fury")
		var chests: Array[TreasureChest] = []
		for tier in 3:
			var box := preload("res://game/combat/chest.tscn").instantiate() as TreasureChest
			box.tier = tier
			box.position = Vector2(39 + 49*tier,178)
			arena.add_child(box)
			box.set_physics_process(false)
			chests.append(box)
		await ticks(16)
		await take("chests-closed")
		for box in chests: box.open()
		await ticks(5)
		await take("chests-ajar")
		await ticks(15)
		await take("chests-open")
		for box in chests: box.free()
		EventBus.trick_evolved.emit(&"meteor_pounce")
		await ticks(24)
		await take("evolve-parents")
		await ticks(25)
		await take("evolve-merge")
		await ticks(20)
		await take("evolve-rest")
		layer.free()
		var result := preload("res://ui/screens/results.tscn").instantiate()
		add_child(result)
		result.setup({"level_id":&"1-3","level_name":"LEVEL_1_3","chapter":1,"victory":true,"time_sec":39,"kills":18,"stars":2,"level_index":2,"level_count":6,"snacks_earned":12,"next_is_camp":true})
		await ticks(69)
		await take("route")
		result._scroll.scroll_vertical = 1000
		await ticks(3)
		await take("route-detail")
		result.free()
		var talk := preload("res://ui/dialogue/dialogue_box.tscn").instantiate()
		add_child(talk)
		talk.play(preload("res://data/story/prologue.tres"))
		await ticks(110)
		await take("storybook")
		talk.advance()
		await ticks(4)
		await take("page-turn")
		talk.advance()
		talk.advance()
		await ticks(8)
		await take("page-next")
		talk.skip()
		await ticks(20)
		talk.free()
		var wipe := preload("res://ui/transition/transition.tscn").instantiate()
		add_child(wipe)
		for progress: float in [0.30,0.72,1.0]:
			wipe.call("_set_progress", progress)
			await take("turn-%d" % roundi(100 * progress))
		wipe.free()
		arena.free()
		await ticks(3)
	print("FIELDCRAFT_FRAMES ", "FAIL" if failed else "OK")
	get_tree().quit(1 if failed else 0)
