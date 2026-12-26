extends "res://tools/first_minute/trace.gd"
## Deterministic HUD fixture. Only the prerequisites and XP are supplied.
## Never use these staged frames as store captures.
var triggered_at := -1.0
var merged := false
var offers := 0

func _ready() -> void:
	seconds.clear()
	super()
	UiKit.force_touch_hints = true
	EventBus.trick_offered.connect(func(_options: Array) -> void: offers += 1)

func _process(delta: float) -> void:
	if AppLifecycle.is_quitting():
		return
	super(delta)
	if flow == null or not flow.is_level_running():
		return
	var room := flow.get_session()
	if room.time_sec < 6.0:
		return
	var player := room.get_player() as GoldiePlayer
	if triggered_at < 0.0:
		triggered_at = room.time_sec
		for id: StringName in [&"bark", &"bark", &"bark", &"sit"]:
			flow.progression.apply_trick(TrickDeck.load_trick(id))
		player.abilities.rebuild(GameState.active_tricks)
		EventBus.exp_collected.emit(flow.progression.get_exp_needed())
	var show := flow.get_hud().get("evolution") as EvolutionShow
	if offers != 0 or get_tree().paused or flow.is_choice_open() or player.abilities.stacks(&"lion_roar") != 1:
		push_error("Automatic evolution interrupted play or applied an incorrect rank")
		AppLifecycle.request_quit(2)
		return
	if not merged and show.result_icon.visible and show.result_icon.scale.x >= 0.98:
		merged = true
		snap("evolution")
	if not show.is_playing():
		print("EVOLUTION ", show.evolution_id, " merged=", merged, " elapsed=", room.time_sec - triggered_at, " offers=", offers)
		AppLifecycle.request_quit(0 if merged and show.evolution_id == &"lion_roar" else 2)

func _on_results() -> void:
	AppLifecycle.request_quit(2)
