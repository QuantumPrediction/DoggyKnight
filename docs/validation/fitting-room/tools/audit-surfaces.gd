extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _texts(node: Node) -> Array[String]:
	var lines: Array[String] = []
	for child in node.find_children("*", "", true, false):
		if (child is Label or child is Button) and child.is_visible_in_tree():
			lines.append(child.text)
	return lines

func _run() -> void:
	TranslationServer.set_locale("zh_TW")
	root.size = Vector2i(360, 640)
	var state := root.get_node("GameState")
	state.set("chapter_cleared",true)
	state.set("chapters_cleared",1)
	var title := load("res://ui/screens/title.tscn").instantiate() as Control
	root.add_child(title)
	await process_frame
	var title_tests := []
	for chapter in [1,2,3]:
		title.call("select_chapter",chapter)
		title_tests.append({"selected":title.get("selected_chapter"),"backdrop":title.get("backdrop_chapter"),"label":title.get("chapter_label").text,"locked":title.get("chapter_lock").visible,"start_disabled":title.get("new_game_button").disabled})
	title.queue_free()
	await process_frame
	var camp := load("res://game/camp/camp.tscn").instantiate() as Node
	root.add_child(camp)
	await process_frame
	var button: Button = camp.find_child("CompanionButton",true,false)
	var toast: Label = camp.find_child("Toast",true,false)
	var before := toast.visible
	button.pressed.emit()
	var camp_test := {"button_visible":button.is_visible_in_tree(),"enabled":not button.disabled,"toast_before":before,"toast_after":toast.is_visible_in_tree(),"message":toast.text}
	camp.queue_free()
	await process_frame
	state.set("mode",&"endless")
	var failure := load("res://ui/screens/failure.tscn").instantiate() as Control
	root.add_child(failure)
	await process_frame
	var failure_tests := []
	for trial in [{"wave":37,"best":41,"record":false},{"wave":43,"best":43,"record":true}]:
		failure.call("setup",{"mode":&"endless","time_sec":68,"kills":11,"endless_wave":trial.wave,"endless_best":trial.best,"endless_new_best":trial.record,"can_revive":false})
		failure_tests.append({"result":trial,"visible_controls":_texts(failure)})
	failure.queue_free()
	await process_frame
	print("AUDIT ",JSON.stringify({"chapter_picker":title_tests,"camp":camp_test,"endless_failure":failure_tests}))
	quit()
