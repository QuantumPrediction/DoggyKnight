extends "res://tools/first_minute/trace.gd"
## Capture at the requested resolution. No file resizing or synthetic enemies.
var captured := false
var count := 0
var iphone := OS.get_environment("FIRST_IPHONE") == "1"

func _ready() -> void:
	seconds.clear()
	super()
	if iphone:
		SafeArea.simulate_notch = true

func snap(file: String) -> void:
	if not iphone:
		super(file)
		return
	RenderingServer.force_draw(false, 0.0)
	var frame := get_viewport().get_texture().get_image()
	var size := get_window().size
	# ScreenFit centers an integer-scaled viewport. The viewport texture omits
	# the window's thin black margins (e.g. 1316×2863 inside 1320×2868).
	if frame.get_size() != size:
		var scale: int = ScreenFit.compute_scale(size)
		if frame.get_size() != ScreenFit.compute_viewport_size(size) * scale:
			push_error("Unexpected viewport size %s for %s" % [frame.get_size(), size])
			get_tree().quit(1)
			return
		var window := Image.create(size.x, size.y, false, frame.get_format())
		window.fill(Color.BLACK)
		var offset := Vector2i(Vector2(size - frame.get_size()) * 0.5)
		window.blit_rect(frame, Rect2i(Vector2i.ZERO, frame.get_size()), offset)
		frame = window
	if frame.save_png(output.path_join(file + ".png")) != OK:
		get_tree().quit(1)
		return
	if captured and file == "card1":
		get_tree().quit()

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
