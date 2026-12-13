extends Node
## Exercise the public launch arguments, normal waves, victory receipt and save isolation.
func _ready() -> void:
	run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or args[1] not in ["lantern", "tides"]:
		get_tree().quit(3)
		return
	var file := SaveStore.DEFAULT_PATH
	var before := FileAccess.get_sha256(file) if FileAccess.file_exists(file) else ""
	var forest := args[1] == "lantern"
	var target_room := "3-2" if forest else "4-2"
	TranslationServer.set_locale("zh_TW")
	var visit := preload("res://game/flow/field_visit.tscn").instantiate()
	add_child(visit)
	var flow := visit.get_node("Main") as FlowMain
	var crossed := false
	var finished := false
	var clear_ok := false
	for tick in 9200:
		await get_tree().process_frame
		if flow.is_story_playing():
			flow.get_dialogue_box().skip()
		if flow.is_trick_choice_open():
			var offer := flow.progression.get_current_offer()
			if not offer.is_empty():
				EventBus.trick_chosen.emit(offer[0].id)
		if flow.is_event_open():
			EventBus.event_chosen.emit(flow.get_open_event_id(), 0)
		if flow.state == FlowMain.State.RESULTS and not flow.is_switching():
			clear_ok = true
			break
		var session := flow.get_session()
		var task := FieldObjective.in_session(session)
		if flow.state != FlowMain.State.LEVEL or task == null:
			continue
		var hero := session.get_player() as GoldiePlayer
		var target := task.lantern
		if not forest:
			if task.grace[0] > 0:
				crossed = true
			target = task.PADS[1] if crossed else task.PADS[0]
		hero.set_move_override(hero.global_position.direction_to(target) if hero.global_position.distance_to(target) > 1.5 else Vector2.ZERO)
		if task.outcome != &"":
			finished = true
			# Only after real movement completes the objective, shorten the remaining combat.
			for foe in session.arena.entities.get_children():
				if foe is EnemyBase and foe.is_targetable():
					foe.take_damage(9999)
	var result := flow.get_last_result()
	var screen := flow.get_screen()
	var written := flow.save_now()
	var after := FileAccess.get_sha256(file) if FileAccess.file_exists(file) else ""
	var label := ""
	var receipt := screen.find_child("FieldOutcome", true, false) as Label if screen != null else null
	if receipt != null and receipt.is_visible_in_tree():
		label = receipt.text
	var ok := finished and clear_ok and str(result.get("level_id", "")) == target_room and not label.is_empty() and written and before == after and GameState.hero_class == StringName(args[0])
	print("VISIT ",JSON.stringify({"room":str(result.get("level_id", "")), "role":str(GameState.hero_class),
			"outcome":str(result.get("field_outcome","")), "receipt":label,"main_save_preserved":before==after,"ok":ok}))
	visit.free()
	get_tree().quit(0 if ok else 4)
