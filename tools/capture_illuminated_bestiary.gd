extends Node
## Replays production scenes at fixed ticks. Can also run against the previous exported pack.
var folder := OS.get_environment("BESTIARY_FRAMES")
var failed := false
var arena: Node
var layer: CanvasLayer

func _ready() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func snap(label: String) -> void:
	await RenderingServer.frame_post_draw
	var window := get_window()
	var img := window.get_texture().get_image()
	if img == null or img.get_size() != window.size:
		failed = true
		return
	var path := folder.path_join("%dx%d-%s.png" % [window.size.x, window.size.y, label])
	if img.save_png(path) != OK:
		failed = true

func run() -> void:
	if folder.is_empty() or DisplayServer.get_name() == "headless":
		get_tree().quit(2)
		return
	DirAccess.make_dir_recursive_absolute(folder)
	for dim: Vector2i in [Vector2i(360,640), Vector2i(390,844)]:
		seed(143)
		get_window().size = dim
		SafeArea.simulate_notch = dim.y == 844
		TranslationServer.set_locale("zh_TW")
		GameState.reset_run()
		await frames(3)
		arena = preload("res://game/combat/arena.tscn").instantiate()
		add_child(arena)
		arena.set_background(preload("res://assets/backgrounds/wheat_field.tscn"))
		layer = CanvasLayer.new()
		add_child(layer)
		layer.add_child(preload("res://ui/hud/hud.tscn").instantiate())
		var player := preload("res://game/actors/player/player.tscn").instantiate() as Node2D
		arena.add_child(player)
		player.position = Vector2(91,230)
		player.set_physics_process(false)
		await frames(4)
		await missiles()
		clear_effects()
		await ground()
		await choices()
		await recovery()
		layer.free()
		arena.free()
		await frames(3)
	get_tree().quit(1 if failed else 0)

func clear_effects() -> void:
	for node in get_tree().get_nodes_in_group(&"combat_fx"):
		if is_instance_valid(node) and arena.is_ancestor_of(node):
			node.free()

func missiles() -> void:
	var names := ["arrow","pitchfork","thorn","magic_orb","ice_shard","bubble","moon_orb","sword_wave","shadow_slash"]
	var effects: Array[Node] = []
	for i in names.size():
		var data := load("res://data/enemies/projectiles/%s.tres" % names[i]) as ProjectileData
		var p := EnemyProjectile.launch(arena,data,Vector2(31 + 51*(i%3),85 + 45*floori(i/3.0)),Vector2(1,-0.27),68,1)
		p.set_physics_process(false)
		for step in 6:
			p._physics_process(1.0/60.0)
		effects.append(p)
	await frames(3)
	await snap("missiles")
	(effects[1] as EnemyProjectile)._start_return()
	(effects[1] as EnemyProjectile)._physics_process(1.0/60.0)
	await snap("return")
	for obj in effects: obj.free()
	effects.clear()
	arena.set_background(preload("res://assets/backgrounds/ice_cave.tscn"))
	for i in 3:
		var data := load("res://data/enemies/projectiles/%s.tres" % ["snowball","ink_blob","fireball"][i]) as ProjectileData
		var shot := LobbedShot.lob(arena,data,Vector2(27+i*49,190),Vector2(49+i*49,163),1,0.1,1,1,35)
		shot.splash = [&"snow",&"ink",&"fire"][i]
		shot.set_physics_process(false)
		shot._physics_process(0.12)
		shot._physics_process(0.28)
		effects.append(shot)
	await frames(3)
	await snap("lob-rise")
	for shot: Node in effects: shot._physics_process(0.53)
	await snap("lob-fall")
	for shot: Node in effects: shot._physics_process(0.2)
	await frames(3)
	await snap("lob-impact")
	var fast := LobbedShot.lob(arena,load("res://data/enemies/projectiles/fireball.tres"),Vector2(45,116),Vector2(142,157),1,0.0,1.0)
	fast.set_physics_process(false)
	await snap("instant-lob")
	fast.free()

func ground() -> void:
	arena.set_background(preload("res://assets/backgrounds/magic_garden.tscn"))
	var ink := InkPuddle.spill(arena,Vector2(41,115),16,4)
	var ember := EmberPatch.drop(arena,Vector2(93,117),1,9,2.2,0.4)
	var quill := PurpleFeather.drop(arena,Vector2(135,103),116)
	var vine := VineLash.lash(arena,Vector2(30,164),Vector2(1,-0.14),82,11)
	var moon := MoonBeam.new()
	moon.position = Vector2(38,208)
	moon.direction = Vector2(1,-0.15).normalized()
	moon.length = 98
	moon.width = 8
	arena.add_child(moon)
	ink.set_process(false)
	ember.set_physics_process(false)
	quill.set_process(false)
	vine.set_process(false)
	moon.set_process(false)
	var zap := ZapFx.zap(arena,Vector2(132,165),14)
	zap.set_process(false)
	zap._process(0.045)
	ink._process(0.2)
	ember._physics_process(0.15)
	quill._process(0.16)
	vine._process(0.06)
	moon._process(0.15)
	await snap("hazards-tell")
	zap._process(0.07)
	ember._physics_process(0.39)
	vine._process(0.09)
	quill._process(0.9)
	await snap("hazards-active")
	zap._process(0.13)
	ember._physics_process(1.52)
	vine._process(0.22)
	quill._process(0.2)
	ink._process(3.55)
	await snap("hazards-release")
	for obj: Node in [ink,ember,quill,vine,moon,zap]: obj.free()
	clear_effects()
	arena.set_background(preload("res://assets/backgrounds/wheat_field.tscn"))
	var gifts: Array[ExpOrb] = []
	for i in 6:
		var at := Vector2(43+(i%3)*46,130+floori(i/3.0)*35)
		var val: int = [1,3,8][i%3]
		var orb: ExpOrb = arena.spawn_exp_orb(at,val) if i<3 else arena.spawn_snack(at,val)
		orb.set_physics_process(false)
		orb._physics_process(orb.pop_time*0.5)
		gifts.append(orb)
	await frames(3)
	await snap("loot-jump")
	for orb in gifts: orb._physics_process(orb.pop_time)
	await snap("loot-ground")
	for orb in gifts:
		orb._magnet = true
		for j in 14: orb._physics_process(1.0/60.0)
	await snap("loot-flight")
	for orb in gifts: orb.collect()
	await frames(3)
	await snap("loot-collect")

func choices() -> void:
	var menu := preload("res://ui/trick_choice/trick_choice.tscn").instantiate() as TrickChoiceMenu
	layer.add_child(menu)
	var groups := [["sit","wag","fetch"],["shake","spin","bark"],["pounce","roll","dig"],["sniff","play_dead","zoomies"],["tornado_tail","lion_roar","high_five"],["meteor_pounce","arc_rune","gale_disc"]]
	for i in groups.size():
		var opts: Array[TrickData] = []
		for id: String in groups[i]: opts.append(TrickDeck.load_trick(StringName(id)))
		EventBus.trick_offered.emit(opts)
		await frames(22)
		await snap("choices-%d" % i)
	GameState.run_route = &"bulwark"
	TranslationServer.set_locale("zh_TW")
	EventBus.trick_offered.emit([TrickDeck.load_trick(&"sit"),TrickDeck.load_trick(&"bark"),TrickDeck.load_trick(&"shake")])
	await frames(22)
	await snap("route-fit")
	GameState.run_route = &""
	TranslationServer.set_locale("zh_TW")
	menu.free()
	var routes := preload("res://ui/event_choice/event_choice.tscn").instantiate()
	layer.add_child(routes)
	var event := BuildRoutes.event_for(&"knight")
	EventBus.event_offered.emit(event.id,event.offer_options())
	await frames(25)
	await snap("routes")
	routes.free()

func recovery() -> void:
	var rest := preload("res://ui/screens/failure.tscn").instantiate()
	layer.add_child(rest)
	var report := {"time_sec":48,"kills":21,"level_name":"LEVEL_1_2","waves_total":4,"waves_cleared":2,"revive_cost":10,"retry_snacks":2}
	for i in 4:
		report.snacks = [6,12,0,14][i]
		report.can_revive = i == 1
		report.revive_used = i == 3
		rest.setup(report)
		rest.set_tip(1)
		await frames(18)
		await snap("recovery-%d" % i)
	rest.free()
