extends Node
## Verify the normal campaign visit, including the party, boss wave and legacy main save.
func _ready() -> void:
	check.call_deferred()

func check() -> void:
	var args := OS.get_cmdline_user_args()
	var chapter := int(args[2])
	var expected: Array = {3:["morgana"],4:["kraken"],5:["red_dragon","white_dragon"],6:["mordred"]}[chapter]
	var save := "user://save.json"
	var before := FileAccess.get_sha256(save)
	var visit: Node = load("res://game/flow/field_visit.tscn").instantiate()
	add_child(visit)
	var flow: FlowMain = visit.get_node("Main")
	for tick in 1000:
		await get_tree().physics_frame
		for box in get_tree().get_nodes_in_group(&"dialogue_box"):
			if box.is_active():
				box.skip()
		var session := flow.get_session()
		if session == null or not session.is_playing() or session.level.id != StringName("%d-6" % chapter):
			continue
		var found: Array[String] = []
		for node in session.arena.get_node("Entities").get_children():
			if node is BossBase and node.get_node_or_null("CounterSign") != null:
				found.append(str(node.data.id))
		found.sort()
		if found != expected or session.arena.get_companions().is_empty():
			continue
		var result := flow.save_now()
		var checkpoint: Dictionary = flow.save_store.read()
		var same := before.length() == 64 and FileAccess.get_sha256(save) == before
		var ok: bool = result and same and checkpoint.chapter == chapter and checkpoint.level_index == 5 and checkpoint.hero_class == args[0]
		print("VISIT ", JSON.stringify({"room":str(session.level.id),"bosses":found,"role":checkpoint.hero_class,
				"party":session.arena.get_companions().size(),"main_save_preserved":same,"ok":ok}))
		get_tree().quit(0 if ok else 4)
		return
	push_error("Boss visit never entered its expected wave")
	get_tree().quit(2)
