extends SceneTree
## Re-stage the three choices seen on the first-chapter mage playthrough.


func _initialize() -> void:
	capture.call_deferred()


func capture() -> void:
	var output := OS.get_environment("CARD_CAPTURE_DIR")
	if output.is_empty() or DisplayServer.get_name() == "headless":
		push_error("Supply CARD_CAPTURE_DIR and a graphical display.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(output)
	root.size = Vector2i(360, 640)
	await process_frame
	var state := root.get_node("GameState")
	state.set("hero_class", &"mage")
	state.call("reset_run")
	state.set("run_route", &"spellweaver")
	state.active_tricks.assign([&"arc_rune", &"gale_disc", &"shake", &"shake"])
	var arena: Node = load("res://game/combat/arena.tscn").instantiate()
	root.add_child(arena)
	arena.set_background(load("res://assets/backgrounds/wheat_field.tscn"))
	var layer := CanvasLayer.new()
	layer.layer = 20
	root.add_child(layer)
	var ui: Control = load("res://ui/trick_choice/trick_choice.tscn").instantiate()
	layer.add_child(ui)
	ui.call("show_options", [load("res://data/tricks/arc_rune.tres"),
			load("res://data/tricks/starfall.tres"), load("res://data/tricks/shake.tres")])
	await create_timer(0.9).timeout
	await RenderingServer.frame_post_draw
	var pic := root.get_texture().get_image()
	if pic == null or pic.get_size() != Vector2i(360, 640):
		quit(1)
		return
	quit(pic.save_png(output.path_join("mage-upgrade-cards.png")))
