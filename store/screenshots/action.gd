extends "res://tools/first_minute/trace.gd"
## Capture at 6x in the renderer. No file resizing or synthetic enemies.
var captured := false
var count := 0

func _ready() -> void:
	seconds.clear()
	super()

func _process(delta: float) -> void:
	super(delta)
	if captured or flow == null or not flow.is_level_running() or flow.is_choice_open():
		return
	var room := flow.get_session()
	var aim := 4.8 if hero_class == &"knight" else 7.1 if hero_class == &"mage" else 3.7
	if room.time_sec < aim:
		return
	var player := room.get_player() as GoldiePlayer
	if not player.is_visible_in_tree() or player.modulate.a < 0.9:
		return
	count = 0
	for enemy in get_tree().get_nodes_in_group(&"enemy"):
		if enemy is EnemyBase and enemy.is_targetable() and enemy.is_visible_in_tree() and not enemy.is_queued_for_deletion():
			count += 1
	if count < 6:
		return
	captured = true
	snap(String(hero_class))
	print("PROMO ", hero_class, " ", count, " ", room.time_sec, " ", get_window().size)
	if hero_class != &"knight":
		get_tree().quit()

func _on_results() -> void:
	get_tree().quit(0 if captured and cards.size() == 2 else 2)
