extends "res://tests/integration/playthrough_bot.gd"
## Observe the first encounter only. Keep the production policy and damage code.
var shots := [15, 30, 45]
var out := OS.get_environment("FIRST_OUT")
var reached := false

func _ready() -> void:
	TranslationServer.set_locale("zh_TW")
	if not out.is_empty():
		SafeArea.simulate_notch = true
		RenderingServer.render_loop_enabled = false
	EventBus.player_damaged.connect(_hit)
	super()

func _hit(amount: int) -> void:
	if not reached:
		return
	var frames := []
	for frame in get_stack():
		if frame.source.begins_with("res://game/"):
			frames.append([frame.source.get_file(), frame.function, frame.line])
	var projectiles := []
	var player := flow.get_session().get_player()
	for shot in get_tree().get_nodes_in_group(&"enemy_projectile"):
		if shot._hit_ids.has(player.get_instance_id()):
			projectiles.append([shot.data.id, shot.global_position.distance_to(player.global_position)])
	print("HIT ", JSON.stringify([amount, frames, projectiles, GameState.player_stats.damage_taken_mult]))

func _process(_delta: float) -> void:
	if flow == null:
		return
	if not out.is_empty() and flow.state == FlowMain.State.STORY:
		var pull := flow.find_child("ExcaliburPullOverlay", true, false) as ExcaliburPullOverlay
		if pull != null and not pull.completed and not pull._holding:
			pull._pull_button.button_down.emit()
	if not flow.is_level_running():
		return
	var session := flow.get_session()
	if session.level.id != &"1-4":
		return
	reached = true
	if not out.is_empty() and not shots.is_empty() and session.time_sec >= shots.front():
		RenderingServer.force_draw(false, 0.0)
		get_viewport().get_texture().get_image().save_png(out + "/archer-%s.png" % shots.pop_front())

func _record_attempt(result: Dictionary) -> void:
	super(result)
	if result.level_id == &"1-4":
		if not out.is_empty() and not shots.is_empty():
			RenderingServer.force_draw(false, 0.0)
			get_viewport().get_texture().get_image().save_png(out + "/archer-result.png")
		print("IMPACT ", JSON.stringify([result.damage_taken, result.time_sec]))
		get_tree().quit()
