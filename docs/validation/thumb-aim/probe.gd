extends Node

const DT := 1.0 / 60.0
const PAD := Vector2(48, 232)
# Initial angle, delay, then sweep duration. Both builds see the same trace.
const SWEEPS := [
	["preaim",-90,0.0,0.01], ["quarter",-180,0.075,0.16],
	["reverse",-270,0.12,0.24], ["late_reverse",-270,0.20,0.27],
	["very_late",-270,0.28,0.33], ["cross_center",90,0.21,0.24],
	["regrip",-90,0.28,0.14], ["steady_jitter",-90,0.0,0.01],
	["past_deadline",-180,0.37,0.20],
]
var out := OS.get_environment("CAPTURE_DIR")

func _ready() -> void:
	run.call_deferred()

func touch(id: int, at: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = at
	e.pressed = pressed
	get_viewport().push_input(e, true)

func drag(offset: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.position = PAD + offset
	get_viewport().push_input(e, true)

func run() -> void:
	GameState.sound_on = false
	GameState.music_on = false
	RoundTableHeroes.clear_active()
	TranslationServer.set_locale("zh_TW")
	for adaptive in [false,true]:
		for hero: StringName in [&"moon_sage",&"forest_ranger"]:
			SafeArea.simulate_notch = hero == &"forest_ranger"
			get_window().size = Vector2i(390,844) if SafeArea.simulate_notch else Vector2i(360,640)
			for path: Array in SWEEPS:
				for hz in [30,60,120]:
					for phase in [0.0,0.5]:
						if not out.is_empty() and (path[0] != "late_reverse" or hz != 60 or phase != 0.0):
							continue
						if not await trial(adaptive,hero,path,hz,phase):
							get_tree().quit(2)
							return
	get_tree().quit()

func trial(adaptive: bool, id: StringName, path: Array, hz: int, phase: float) -> bool:
	seed(732)
	GameState.select_character(id)
	GameState.reset_run()
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var hud := preload("res://ui/hud/hud.tscn").instantiate()
	layer.add_child(hud)
	var room: CombatArena = preload("res://game/combat/arena.tscn").instantiate()
	add_child(room)
	room.spawn_telegraph_time = 0.0
	room.set_background(preload("res://assets/backgrounds/farm_fence.tscn"))
	var hero := room.player as GoldiePlayer
	hero.set_physics_process(false)
	hero.global_position = Vector2(90,186)
	hero.facing = Vector2.LEFT
	hero.feel = hero.feel.duplicate()
	if not adaptive:
		hero.feel.thumb_aim_extra_limit = 0.0
	var foes: Array[EnemyBase] = []
	for at: Vector2 in [Vector2(44,191),Vector2(90,113),Vector2(74,101),Vector2(107,103)]:
		var foe := room.spawn_enemy(&"scarecrow" if foes.is_empty() else &"scarecrow_archer",at) as EnemyBase
		foe.set_physics_process(false)
		foe.state = EnemyBase.State.ACTIVE
		foe.hp = 1000
		foes.append(foe)
	hero.add_loyalty(hero.tuning.loyalty_max)
	await get_tree().process_frame
	if path[0] != "regrip":
		touch(0,PAD,true)
		drag(Vector2.from_angle(deg_to_rad(path[1])) * 16.0)
	var button: Vector2 = hud.ultimate_button.get_global_rect().get_center()
	touch(1,button,true)
	touch(1,button,false)
	if not hero.is_ultimate_charging() or (path[0] != "regrip" and hero.joystick.get_touch_index() != 0):
		push_error("Two-finger cast failed to start")
		return false
	var release := -1
	var error := 180.0
	var sample := phase / hz
	for tick in 80:
		while sample <= tick * DT + 0.000001:
			var t := clampf((sample - float(path[2])) / float(path[3]),0.0,1.0)
			var direction := Vector2.from_angle(lerpf(deg_to_rad(path[1]),-PI * 0.5,t))
			match path[0]:
				"cross_center": direction = Vector2.DOWN.lerp(Vector2.UP,t)
				"steady_jitter": direction = Vector2.UP.rotated(deg_to_rad(2.0) * sin(sample * 64.0))
				"regrip":
					if sample >= 0.23 and not hero.joystick.is_active():
						touch(0,PAD,true)
					direction = Vector2.UP * t
			drag(direction * 16.0)
			sample += 1.0 / hz
		if release < 0:
			hero._physics_process(DT)
			if not hero.is_ultimate_charging():
				release = tick + 1
				error = absf(rad_to_deg(hero.facing.angle_to(Vector2.UP)))
		if out.is_empty() and release > 0:
			break
		await get_tree().process_frame
		if not out.is_empty() and tick in [25,39]:
			await RenderingServer.frame_post_draw
			var file := "%s-%s-%d.png" % ["after" if adaptive else "before",id,tick + 1]
			if get_viewport().get_texture().get_image().save_png(out.path_join(file)) != OK:
				return false
	if out.is_empty():
		var shots := get_tree().get_nodes_in_group(&"hero_projectile")
		for step in 80:
			for shot: HeroProjectile in shots:
				if not shot.is_queued_for_deletion():
					shot._physics_process(DT)
	var damage: Array[int] = []
	for foe in foes:
		damage.append(1000 - foe.hp)
	print("TRACE ",JSON.stringify([adaptive,id,path[0],hz,phase,release,error,damage]))
	touch(0,PAD,false)
	room.free()
	layer.free()
	await get_tree().process_frame
	return release > 0
