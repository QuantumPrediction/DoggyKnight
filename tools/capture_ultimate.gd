extends Node
## 大招演出的實拍:以固定 60 幀逐幀拍下從按下大招到收招(手機原生解析度)。
## 用法:XDG_DATA_HOME=$(mktemp -d) ULT_DIR=/tmp/out xvfb-run -a godot --fixed-fps 60 --rendering-driver opengl3 \
##       --windowed --resolution 1170x2532 --path . res://tools/capture_ultimate.tscn
## 環境變數 ULT_HERO=knight|mage|archer(預設 knight);ULT_PLAIN=1 時關掉電影感演出與場上的光(對照);ULT_FLAT=1 時不帶立體受光圖(對照);
## ULT_FULL=1 存原始解析度;ULT_SCENE=boss 改拍頭目進入第二階段、倒下與過關;ULT_SCENE=cast 拍角色站著的近照;ULT_CHAPTER=1..6 選章節的光色。

var out := OS.get_environment("ULT_DIR")
var hero := OS.get_environment("ULT_HERO")


func _ready() -> void:
	if out.is_empty():
		out = ProjectSettings.globalize_path("res://export/build/ultimate")
	if hero.is_empty():
		hero = "knight"
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _full(label: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if OS.get_environment("ULT_FULL").is_empty():
		img.resize(585, 1266, Image.INTERPOLATE_LANCZOS)
	img.save_png(out.path_join(label + ".png"))


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	get_tree().root.size = DisplayServer.window_get_size()
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(false)
	UltimateCinema.enabled = OS.get_environment("ULT_PLAIN").is_empty()
	FormLight.muted = not OS.get_environment("ULT_FLAT").is_empty()
	RenderingServer.global_shader_parameter_set(&"dk_scene_light", 1.0 if OS.get_environment("ULT_PLAIN").is_empty() else 0.0)
	await _frames(6)
	GameState.reset_run()
	GameState.hero_class = StringName(hero)
	GameState.chapter = maxi(1, int(OS.get_environment("ULT_CHAPTER")))
	GameState.level_index = 2
	var arena := (load("res://game/combat/arena.tscn") as PackedScene).instantiate() as CombatArena
	add_child(arena)
	arena.set_background(load("res://assets/backgrounds/meadow.tscn"))
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var hud := (load("res://ui/hud/hud.tscn") as PackedScene).instantiate()
	layer.add_child(hud)
	EventBus.level_started.emit(&"1-1")
	var player := arena.get_player() as GoldiePlayer
	player.invuln_left = 600.0
	player.global_position = Vector2(90, 180)
	await _frames(70)
	if hud.get(&"title_card") != null:
		(hud.get(&"title_card") as CanvasItem).hide()
	if OS.get_environment("ULT_SCENE") == "boss":
		await _boss_scene(arena, player)
		get_tree().quit()
		return
	if OS.get_environment("ULT_SCENE") == "cast":
		await _cast_scene(arena, player)
		get_tree().quit()
		return
	arena.spawn_companion(&"bulldog")
	for spot: Vector2 in [Vector2(120, 170), Vector2(62, 165), Vector2(100, 205), Vector2(70, 200), Vector2(125, 195)]:
		arena.spawn_enemy(&"scarecrow", spot)
	arena.spawn_enemy(&"crow", Vector2(90, 150))
	await _frames(40)
	player.loyalty = player.tuning.loyalty_max
	EventBus.ultimate_requested.emit()
	for i in 45:
		await _full("%s_ult_%02d" % [hero, i])
		await _frames(1)
	get_tree().quit()


## 角色站著的近照(立體受光的前後對比用):主角、同伴、幾種小怪與一隻頭目,不放大招。
func _cast_scene(arena: CombatArena, player: GoldiePlayer) -> void:
	player.global_position = Vector2(60, 200)
	player.set_physics_process(false)
	arena.spawn_companion(&"bulldog")
	arena.spawn_enemy(&"scarecrow", Vector2(112, 205))
	arena.spawn_enemy(&"crow", Vector2(135, 180))
	arena.spawn_enemy(&"scarecrow", Vector2(38, 165))
	var boss := arena.spawn_enemy(&"black_knight", Vector2(98, 140))
	for node in get_tree().get_nodes_in_group(&"enemies"):
		node.set_physics_process(false)
	if boss != null:
		boss.set_physics_process(false)
	await _frames(150)
	for i in 3:
		await _full("cast_%02d" % i)
		await _frames(20)


## 頭目:進入第二階段 → 倒下 → 過關,各拍一段。
func _boss_scene(arena: CombatArena, player: GoldiePlayer) -> void:
	player.global_position = Vector2(90, 215)
	var boss := arena.spawn_enemy(&"black_knight", Vector2(90, 135)) as BossBase
	for spot: Vector2 in [Vector2(50, 170), Vector2(130, 172)]:
		arena.spawn_enemy(&"scarecrow", spot)
	await _frames(150)
	await _full("boss_idle_00")
	boss.take_damage(int(boss.max_hp * (1.0 - boss.phase2_threshold)) + 1)
	for i in 16:
		await _full("boss_phase_%02d" % i)
		await _frames(1)
	await _frames(90)
	boss.take_damage(boss.max_hp * 4)
	for i in 18:
		await _full("boss_fall_%02d" % i)
		await _frames(1)
	await _frames(120)
	EventBus.level_completed.emit(&"1-6")
	for i in 16:
		await _full("clear_%02d" % i)
		await _frames(1)
