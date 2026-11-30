extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _input_event(kind: String) -> void:
	var event: InputEvent
	if kind == "enter":
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.physical_keycode = KEY_ENTER
		key.pressed = true
		event = key
	elif kind == "pad":
		var joy := InputEventJoypadButton.new()
		joy.button_index = JOY_BUTTON_A
		joy.pressed = true
		event = joy
	else:
		var touch := InputEventScreenTouch.new()
		touch.position = Vector2(90, 160)
		touch.index = 0
		touch.pressed = true
		event = touch
	root.push_input(event, true)
	var release := event.duplicate() as InputEvent
	release.set("pressed", false)
	root.push_input(release, true)

func _run() -> void:
	TranslationServer.set_locale("zh_TW")
	root.size = Vector2i(360, 640)
	var gs := root.get_node("GameState")
	var results := {}
	for kind: String in ["scroll","fish","wake"]:
		var node := (load("res://game/minigames/%s/%s_minigame.tscn" % [kind,kind]) as PackedScene).instantiate()
		root.add_child(node)
		await _frames(2)
		gs.set("satisfaction",100)
		gs.set("vigor",100)
		node.call("step",3.5)
		node.call("step",20.0)
		node.call("step",2.0)
		node.call("step",2.0)
		var item := {"score":node.get("score"),"grade":node.get("grade"),"rewards":node.get("rewards").duplicate(),"reward_label":(node.get("_results_reward_label") as Label).text,"before":node.get("state")}
		for method: String in ["enter","pad","touch"]:
			_input_event(method)
			await _frames(1)
			item[method] = node.get("state")
		results[kind] = item
		node.queue_free()
		await _frames(2)
	var classes := ["vitality","strength","agility","loyalty","luck"]
	var training := (load("res://game/camp/training.tscn") as PackedScene).instantiate()
	root.add_child(training)
	await _frames(2)
	gs.set("snacks",10)
	gs.set("meta_upgrades",{})
	training.call("refresh")
	var offers := {}
	for key in classes:
		offers[key]={"price":training.call("get_price_text",key),"effect":training.call("get_effect_text",key),"can_buy":training.call("can_buy",key)}
	training.call("get_buy_button","strength").pressed.emit()
	await _frames(1)
	var purchased := {"balance":gs.get("snacks"),"level":training.call("level_of","strength"),"next_effect":training.call("get_effect_text","strength")}
	training.queue_free()
	await _frames(2)
	var camps := []
	for ch in range(1,7):
		for level in [1,3]:
			gs.set("chapter",ch)
			gs.set("level_index",level)
			var camp := (load("res://game/camp/camp.tscn") as PackedScene).instantiate()
			root.add_child(camp)
			await _frames(2)
			camp.call("skip_story")
			for i in 90:
				if not camp.call("is_story_playing"):
					break
				await _frames(1)
			var btn := camp.find_child("CompanionButton",true,false) as Button
			var toast := camp.find_child("Toast",true,false) as Label
			btn.pressed.emit()
			var friends := {}
			for id: StringName in camp.call("friend_ids"):
				if camp.call("is_friend_visible",id):
					friends[str(id)] = camp.call("tap_friend",id)
			camps.append({"ch":ch,"stop":camp.call("camp_number"),"menu":camp.call("is_menu_visible"),"button":btn.is_visible_in_tree(),"toast":toast.text if toast.is_visible_in_tree() else "","friend_dialogue_keys":friends})
			camp.queue_free()
			await _frames(4)
	print("SURFACE_AUDIT ",JSON.stringify({"minigames":results,"training":offers,"purchase":purchased,"camps":camps}))
	quit()
