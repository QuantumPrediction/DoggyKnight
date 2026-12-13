extends "res://tests/integration/playthrough_bot.gd"
## Generate real legacy checkpoints with the normal campaign bot. In read mode
## only copy the original file, then continue through the real FlowMain.
var out := OS.get_environment("FIRST_OUT")
var sample := OS.get_environment("FIRST_READ")

func _ready() -> void:
	if not sample.is_empty():
		read_back.call_deferred()
		return
	EventBus.level_started.connect(_save_started)
	super()

func _save_started(id: StringName) -> void:
	if id in [&"1-1", &"1-3"]:
		keep.call_deferred(String(id))

func keep(name_: String) -> void:
	if not flow.save_now() or DirAccess.copy_absolute(ProjectSettings.globalize_path(SAVE_PATH), out + "/" + name_ + ".json") != OK:
		get_tree().quit(2)
		return
	print("SAVED ", name_)

func _on_results() -> void:
	if flow.get_last_result().level_id == &"1-6":
		keep("chapter")
		get_tree().quit()
		return
	await super()

func read_back() -> void:
	if DirAccess.copy_absolute(out + "/" + sample + ".json", ProjectSettings.globalize_path(SAVE_PATH)) != OK:
		get_tree().quit(2)
		return
	flow = load("res://game/flow/main.tscn").instantiate() as FlowMain
	flow.save_path = SAVE_PATH
	flow.use_stand_ins = false
	add_child(flow)
	await _frames(6)
	flow.continue_game()
	for i in 900:
		await get_tree().process_frame
		if _skip_dialogues():
			continue
		if sample == "chapter" and GameState.chapters_cleared >= 1 and flow.state in [FlowMain.State.CAMP, FlowMain.State.TITLE, FlowMain.State.LEVEL]:
			print("RESTORED ", sample, " chapters ", GameState.chapters_cleared, " state ", flow.state)
			get_tree().quit()
			return
		if flow.is_level_running() and String(flow.get_session().level.id) == sample and flow.get_session().time_sec > 0.25:
			print("RESTORED ", sample, " playing ", flow.get_session().time_sec)
			get_tree().quit()
			return
	get_tree().quit(3)
