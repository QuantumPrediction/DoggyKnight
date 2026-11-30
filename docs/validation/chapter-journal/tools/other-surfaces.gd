extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _icon(b: Button) -> Array:
	var tex := b.icon as AtlasTexture
	return [b.text, str(tex.region), tex.atlas.resource_path]

func _run() -> void:
	TranslationServer.set_locale("zh_TW")
	root.size = Vector2i(360, 640)
	var bus := root.get_node("EventBus")
	var state := root.get_node("GameState")
	var pause_screen = load("res://ui/pause/pause.tscn").instantiate()
	root.add_child(pause_screen)
	bus.game_paused.emit(true)
	var controls: Dictionary = {}
	for key in ["sound_button", "music_button", "haptics_button"]:
		var b: Button = pause_screen.get(key)
		var initial := [b.is_visible_in_tree(), _icon(b)]
		b.pressed.emit()
		var toggled := _icon(b)
		b.pressed.emit()
		controls[key] = [initial, toggled, _icon(b)]
	print("SETTINGS ", JSON.stringify(controls))
	bus.game_paused.emit(false)
	var hud = load("res://ui/hud/hud.tscn").instantiate()
	root.add_child(hud)
	var boss = load("res://game/actors/enemies/morgana.tscn").instantiate()
	boss.setup(load("res://data/enemies/morgana.tres"))
	root.add_child(boss)
	boss.begin_spawn(0)
	await _frames(260)
	var phases: Array = []
	for target in [0.65, 0.32]:
		var hp_target: int = floori(boss.max_hp * target)
		boss.take_damage(boss.hp - hp_target)
		var sample: Dictionary = {"phase": boss.boss_phase, "hp": boss.hp, "max": boss.max_hp, "next": str(boss._after_shift)}
		await _frames(25)
		sample["banner"] = hud.banner_label.text
		sample["visible"] = hud.banner.is_visible_in_tree()
		sample["alpha"] = hud.banner.modulate.a
		sample["bar_color"] = str(hud.boss_bar.bar.fill_color)
		sample["bar_label"] = hud.boss_bar.name_label.text
		phases.append(sample)
		await _frames(225)
	print("BOSS ", JSON.stringify(phases))
	pause_screen.free()
	hud.free()
	boss.free()
	quit()
