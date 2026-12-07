extends SceneTree
## 以正式 Web 資料包的營地短訪測試觸控，執行時固定每秒 60 格。

func _initialize() -> void:
	run.call_deferred()

func tap(control: Control) -> void:
	# 觸控事件使用視窗像素。遊戲畫布使用較小的邏輯座標。
	var canvas_point := control.get_global_transform_with_canvas() * (control.size * 0.5)
	var point := control.get_viewport().get_final_transform() * canvas_point
	for pressed in [true, false]:
		var event := InputEventScreenTouch.new()
		event.index = 0
		event.position = point
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await process_frame

func run() -> void:
	var save_before := _save_hash()
	for resolution: Vector2i in [Vector2i(360, 640), Vector2i(390, 844)]:
		root.size = resolution
		load("res://core/safe_area.gd").set("simulate_notch", resolution.y == 844)
		var scene: Node = load("res://game/camp/pastime_visit.tscn").instantiate()
		scene.set("activity", "training")
		root.add_child(scene)
		for tick in 12:
			await process_frame
		var camp = scene.get_node("Main").get_camp()
		var panel = camp.get_training() if camp != null else null
		if panel == null or panel.get_close_button() == null:
			printerr("TRAINING_ROUTE_MISSING")
			quit(1)
			return
		await tap(panel.get_close_button())
		for tick in 28:
			await process_frame
		var zone := camp.find_child("PetZone", true, false) as Control
		if camp.get_training() != null or zone == null or not zone.is_visible_in_tree():
			printerr("TRAINING_TOUCH_RETURN_FAILED ", resolution)
			quit(1)
			return
		var dog = camp.get_goldie()
		var feet: Vector2 = dog.position
		await tap(zone)
		for tick in 9:
			await process_frame
		var rise: float = dog.wake_phase
		for tick in 24:
			await process_frame
		var seated: float = dog.wake_phase
		for tick in 110:
			await process_frame
		var settled: float = dog.wake_phase
		var did_wake := rise > 0.0 and rise < 1.0 and seated >= 0.99
		if camp.pet_count != 1 or not did_wake or settled != 0.0 or dog.position != feet:
			printerr("CAMP_TOUCH_WAKE_FAILED ", [resolution, camp.pet_count, rise, seated, settled, feet, dog.position])
			quit(1)
			return
		print("CAMP_ROUTE_TOUCH_OK ", resolution, " return and pet, count=", camp.pet_count, " rise=", snappedf(rise, 0.001), " sit=", seated, " settle=", settled, " feet=", feet)
		scene.free()
		await process_frame
	if _save_hash() != save_before:
		printerr("CAMP_ROUTE_TOUCHED_ADVENTURE_SAVE")
		quit(1)
		return
	quit(0)


func _save_hash() -> String:
	var path := "user://save.json"
	return FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""
