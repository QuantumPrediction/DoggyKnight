extends Node
## 遊戲中角色的近照(手機原生解析度),用來檢查角色畫質與動作是否順暢。
## 用法:XDG_DATA_HOME=$(mktemp -d) CLOSEUP_DIR=/tmp/out xvfb-run -a godot --rendering-driver opengl3 \
##       --windowed --resolution 1170x2532 --path . res://tools/capture_character_closeup.tscn
## 環境變數 CLOSEUP_HERO=knight|mage|archer(預設 knight)。

var out := OS.get_environment("CLOSEUP_DIR")
var hero := OS.get_environment("CLOSEUP_HERO")


func _ready() -> void:
	if out.is_empty():
		out = ProjectSettings.globalize_path("res://export/build/closeup")
	if hero.is_empty():
		hero = "knight"
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(label: String, focus: Vector2, span: float = 72.0) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var xf := get_viewport().get_canvas_transform()
	var stretch := get_viewport().get_screen_transform() if false else Transform2D.IDENTITY
	var a := (stretch * xf) * (focus - Vector2(span, span) * 0.5)
	var b := (stretch * xf) * (focus + Vector2(span, span) * 0.5)
	var final := get_tree().root.get_final_transform()
	a = final * a
	b = final * b
	var rect := Rect2i(Vector2i(a), Vector2i(b - a)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if rect.size.x > 4 and rect.size.y > 4:
		img = img.get_region(rect)
	img.save_png(out.path_join(label + ".png"))
	print("CLOSEUP ", label, " ", img.get_size())


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	var size := DisplayServer.window_get_size()
	get_tree().root.size = size
	var legacy := OS.get_environment("CLOSEUP_LEGACY") == "1"
	ControlsConfig.set_reduce_flashes(false)
	# 對照組:關掉高清圖與動作補間,重現改動之前的畫面。
	ControlsConfig.set_reduce_motion(legacy)
	HdArt.sprites_enabled = not legacy
	await _frames(6)
	GameState.reset_run()
	GameState.hero_class = StringName(hero)
	GameState.chapter = 1
	GameState.level_index = 2
	var arena := (load("res://game/combat/arena.tscn") as PackedScene).instantiate() as CombatArena
	add_child(arena)
	arena.set_background(load("res://assets/backgrounds/meadow.tscn"))
	var player := arena.get_player() as GoldiePlayer
	player.invuln_left = 600.0
	player.global_position = Vector2(40, 200)
	await _frames(40)
	await _shot("%s_idle" % hero, player.global_position + Vector2(0, -12))
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("%s_full.png" % hero))
	# 往右跑:每一幀都拍,看姿勢之間的銜接。
	player.set(&"_override_active", true)
	player.set(&"_override_vector", Vector2.RIGHT)
	await _frames(10)
	for i in 10:
		await _frames(1)
		await _shot("%s_run_%02d" % [hero, i], player.global_position + Vector2(0, -12))
	# 急停:看身體往前晃一下再回正。
	player.set(&"_override_vector", Vector2.ZERO)
	for i in 6:
		await _frames(2)
		await _shot("%s_stop_%02d" % [hero, i], player.global_position + Vector2(0, -12))
	# 斜向與上下。
	for entry: Array in [["diag", Vector2(1, 1)], ["up", Vector2.UP], ["down", Vector2.DOWN]]:
		player.set(&"_override_vector", (entry[1] as Vector2).normalized())
		await _frames(14)
		await _shot("%s_%s" % [hero, entry[0]], player.global_position + Vector2(0, -12))
	player.set(&"_override_vector", Vector2.ZERO)
	player.set(&"_override_active", false)
	player.global_position = Vector2(90, 200)
	await _frames(30)
	# 出招:敵人在旁邊,每 2 幀拍一張。
	var foe := arena.spawn_enemy(&"scarecrow", player.global_position + Vector2(26, 0))
	await _frames(20)
	for i in 12:
		await _frames(2)
		await _shot("%s_fight_%02d" % [hero, i], player.global_position + Vector2(8, -12), 96.0)
	if foe != null and is_instance_valid(foe):
		await _shot("scarecrow", (foe as Node2D).global_position + Vector2(0, -10))
		foe.queue_free()
	# 頭目:畫面上最大的角色,最容易看出畫質差別。CLOSEUP_BOSS 可換別隻(預設黑騎士)。
	var boss_id := OS.get_environment("CLOSEUP_BOSS")
	if boss_id.is_empty():
		boss_id = "black_knight"
	player.global_position = Vector2(40, 250)
	var boss := arena.spawn_enemy(StringName(boss_id), Vector2(96, 170))
	if boss != null:
		for i in 4:
			await _frames(8)
			if is_instance_valid(boss):
				await _shot("boss_%s_%02d" % [boss_id, i], (boss as Node2D).global_position + Vector2(0, -26), 104.0)
	ControlsConfig.set_reduce_motion(false)
	HdArt.sprites_enabled = true
	get_tree().quit()
