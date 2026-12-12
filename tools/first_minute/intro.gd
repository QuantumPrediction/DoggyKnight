extends Node
## Real title and class screens, one tap every 72 fixed frames. Never invoke skip.
var out := OS.get_environment("FIRST_OUT")

func _ready() -> void:
	run.call_deferred()

func touch(pos: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = pos
	event.pressed = down
	get_viewport().push_input(event, true)

func tap(pos: Vector2) -> void:
	touch(pos, true)
	touch(pos, false)

func run() -> void:
	SafeArea.simulate_notch = true
	TranslationServer.set_locale("zh_TW")
	seed(7)
	var flow := load("res://game/flow/main.tscn").instantiate() as FlowMain
	flow.rng_seed = 7
	flow.use_stand_ins = false
	add_child(flow)
	for i in 30:
		await get_tree().process_frame
	var title := flow.get_screen()
	var hold := Vector2.ZERO
	var control := -1
	var start := Vector2.ZERO
	var pulled := false
	for tick in 3600:
		if tick % 30 == 0 and not out.is_empty():
			get_viewport().get_texture().get_image().save_png(out + "/%04d.png" % tick)
		var pull := flow.find_child("ExcaliburPullOverlay", true, false) as ExcaliburPullOverlay
		if hold != Vector2.ZERO and is_instance_valid(pull) and pull.completed:
			touch(hold, false)
			hold = Vector2.ZERO
			pulled = true
		if tick % 72 == 0 and control < 0:
			print(tick, " ", flow.state, " ", flow.get_story_id())
			if tick == 0:
				tap(title.new_game_button.get_global_rect().get_center())
			elif is_instance_valid(title) and is_instance_valid(title.get_class_select()):
				tap(title.get_class_select().confirm_button.get_global_rect().get_center())
			elif is_instance_valid(pull) and not pull.completed and hold == Vector2.ZERO:
				hold = pull._pull_button.get_global_rect().get_center()
				touch(hold, true)
			elif flow.is_story_playing():
				tap(get_viewport().get_visible_rect().size * 0.5)
		var room := flow.get_session()
		if room != null and room.is_playing() and room.can_process():
			var player := room.get_player() as GoldiePlayer
			if control < 0 and player != null and player.can_process() and player.joystick.enabled:
				var pos := get_viewport().get_visible_rect().size * 0.5
				start = player.position
				touch(pos, true)
				var drag := InputEventScreenDrag.new()
				drag.position = pos + Vector2(21, 0)
				drag.relative = Vector2(21, 0)
				get_viewport().push_input(drag, true)
				if player.get_move_input().x > 0.0:
					control = tick
				else:
					touch(pos, false)
			elif control >= 0 and tick == control + 3:
				touch(get_viewport().get_visible_rect().size * 0.5 + Vector2(21, 0), false)
				if not pulled or player.position.x <= start.x:
					get_tree().quit(3)
					return
			if room.kills > 0:
				if not out.is_empty() and tick % 30 != 0:
					get_viewport().get_texture().get_image().save_png(out + "/%04d.png" % tick)
				print("INTRO ", JSON.stringify({"control": control / 60.0, "first": tick / 60.0, "pulled": pulled}))
				get_tree().quit(0 if control >= 0 and pulled else 3)
				return
		await get_tree().process_frame
	get_tree().quit(2)
