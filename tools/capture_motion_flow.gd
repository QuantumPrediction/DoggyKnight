extends Node
## 順暢動作圖的實拍:以固定 60 幀逐幀拍下跑步與出招(手機原生解析度),看每一幀是不是一張新的、完整的圖。
## 用法:XDG_DATA_HOME=$(mktemp -d) FLOW_DIR=/tmp/out xvfb-run -a godot --fixed-fps 60 --rendering-driver opengl3 \
##       --windowed --resolution 1170x2532 --path . res://tools/capture_motion_flow.tscn
## 環境變數 FLOW_HERO=knight|mage|archer(預設 knight);FLOW_GEAR=epic9 時穿上最高階的武器與護甲外觀(看掛點)。

var out := OS.get_environment("FLOW_DIR")
var hero := OS.get_environment("FLOW_HERO")


func _ready() -> void:
	if out.is_empty():
		out = ProjectSettings.globalize_path("res://export/build/motion_flow")
	if hero.is_empty():
		hero = "knight"
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(label: String, focus: Vector2, span: float = 72.0) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var final := get_tree().root.get_final_transform() * get_viewport().get_canvas_transform()
	var a := final * (focus - Vector2(span, span) * 0.5)
	var b := final * (focus + Vector2(span, span) * 0.5)
	var rect := Rect2i(Vector2i(a), Vector2i(b - a)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if rect.size.x > 4 and rect.size.y > 4:
		img = img.get_region(rect)
	img.save_png(out.path_join(label + ".png"))


func _full(label: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(label + ".png"))


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	get_tree().root.size = DisplayServer.window_get_size()
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(false)
	await _frames(6)
	GameState.reset_run()
	GameState.hero_class = StringName(hero)
	GameState.chapter = 1
	GameState.level_index = 2
	var gear := OS.get_environment("FLOW_GEAR")
	if not gear.is_empty():
		var profile: Dictionary = (load("res://tests/integration/equipment_profiles.gd") as GDScript).call(&"make", hero, gear)
		for id: String in profile.owned:
			profile.owned[id] = 9
		GameState.run_equipment = profile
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
	player.global_position = Vector2(30, 190)
	await _frames(70)
	if hud.get(&"title_card") != null:
		(hud.get(&"title_card") as CanvasItem).hide()
	var focus := Vector2(0, -12)
	# 往右跑:連續 24 幀(一圈多一點)。
	player.set(&"_override_active", true)
	player.set(&"_override_vector", Vector2.RIGHT)
	await _frames(14)
	for i in 24:
		await _frames(1)
		await _shot("%s_run_%02d" % [hero, i], player.global_position + focus)
	await _full("%s_full_run" % hero)
	# 往下、斜向:各連續 12 幀。
	for entry: Array in [["down", Vector2.DOWN], ["diag", Vector2(-1, -1)]]:
		player.global_position = Vector2(90, 170)
		player.set(&"_override_vector", (entry[1] as Vector2).normalized())
		await _frames(14)
		for i in 12:
			await _frames(1)
			await _shot("%s_%s_%02d" % [hero, entry[0], i], player.global_position + focus)
	player.set(&"_override_vector", Vector2.ZERO)
	player.set(&"_override_active", false)
	player.global_position = Vector2(80, 200)
	await _frames(40)
	# 出招:敵人在旁邊;從蓄力那一幀起連續 20 幀。
	var distance := 26.0 if hero == "knight" else 60.0
	arena.spawn_enemy(&"scarecrow", player.global_position + Vector2(distance, 0))
	for wait in 400:
		await _frames(1)
		if player.sprite.animation == &"attack":
			break
	for i in 20:
		await _shot("%s_atk_%02d" % [hero, i], player.global_position + Vector2(8, -12), 96.0)
		if i == 9:
			await _full("%s_full_attack" % hero)
		await _frames(1)
	get_tree().quit()
