extends Node
## 十二隻頭目(劇情八隻+邊境討伐四隻)的近照(手機原生解析度):每隻拍四個姿勢,用來檢查去背、活畫擺動與落地光影。
## 用法:XDG_DATA_HOME=$(mktemp -d) BOSS_DIR=/tmp/out xvfb-run -a godot --rendering-driver opengl3 \
##       --windowed --resolution 1170x2532 --path . res://tools/capture_boss_gallery.tscn
## 環境變數:BOSS_LEGACY=1 關掉高清圖、活畫與氣場(對照組,等於改動之前);
##           BOSS_PLAIN=1 只關掉活畫與氣場(高清圖與動作補間照開,等於活畫加入之前的畫法);
##           BOSS_ONLY=red_dragon,mordred 只拍指定的頭目;BOSS_SWAY=1 每個姿勢多拍 3 張不同時刻(看擺動)。

const BOSSES: Array[String] = ["black_knight", "green_knight", "morgana", "kraken",
	"red_dragon", "white_dragon", "mordred", "scarecrow_captain",
	"crow_king", "moon_wolf", "jellyfish_queen", "azure_salamander"]
const ACTIONS: Array[StringName] = [&"attack", &"slam", &"cast", &"breath", &"roar", &"slash", &"zap", &"ink", &"summon", &"throw", &"guard"]

var out := OS.get_environment("BOSS_DIR")


func _ready() -> void:
	if out.is_empty():
		out = ProjectSettings.globalize_path("res://export/build/boss_gallery")
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(label: String, focus: Vector2, span: float) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var final := get_tree().root.get_final_transform() * get_viewport().get_canvas_transform()
	var a := final * (focus - Vector2(span, span) * 0.5)
	var b := final * (focus + Vector2(span, span) * 0.5)
	var rect := Rect2i(Vector2i(a), Vector2i(b - a)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if rect.size.x > 4 and rect.size.y > 4:
		img = img.get_region(rect)
	img.save_png(out.path_join(label + ".png"))
	print("BOSS_SHOT ", label, " ", img.get_size())


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	get_tree().root.size = DisplayServer.window_get_size()
	var legacy := OS.get_environment("BOSS_LEGACY") == "1"
	var sway := OS.get_environment("BOSS_SWAY") == "1"
	var only := OS.get_environment("BOSS_ONLY")
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(legacy)
	HdArt.sprites_enabled = not legacy
	BossPaint.enabled = not legacy and OS.get_environment("BOSS_PLAIN") != "1"
	await _frames(6)
	GameState.reset_run()
	GameState.chapter = 1
	GameState.level_index = 2
	var arena := (load("res://game/combat/arena.tscn") as PackedScene).instantiate() as CombatArena
	add_child(arena)
	arena.set_background(load("res://assets/backgrounds/meadow.tscn"))
	var player := arena.get_player() as GoldiePlayer
	player.invuln_left = 6000.0
	player.global_position = Vector2(20, 300)
	await _frames(20)
	for boss_id: String in BOSSES:
		if not only.is_empty() and not only.split(",").has(boss_id):
			continue
		var boss := arena.spawn_enemy(StringName(boss_id), Vector2(90, 170)) as EnemyBase
		if boss == null:
			continue
		var sprite := boss.sprite
		await _frames(110)
		# 停住牠的行動,只留畫面在動;再逐一擺出四個姿勢。停下的那一刻可能正在蓄力變形,所以還原成站姿。
		boss.set_physics_process(false)
		boss.global_position = Vector2(90, 170)
		boss.velocity = Vector2.ZERO
		sprite.scale = Vector2.ONE * boss.visual_scale
		sprite.rotation = 0.0
		sprite.position = boss._sprite_base_offset
		for child in boss.get_children():
			# 停下時留在場上的預警圖形會擋住畫面。
			if child is Node2D and child != sprite and not child is BossPresence and not child is CollisionShape2D:
				(child as Node2D).visible = false
		for stray in get_tree().get_nodes_in_group(&"telegraph"):
			if stray is CanvasItem:
				(stray as CanvasItem).visible = false
		sprite.modulate = Color.WHITE
		var names := sprite.sprite_frames.get_animation_names()
		var action := &"idle"
		for candidate: StringName in ACTIONS:
			if names.has(candidate):
				action = candidate
				break
		var poses: Array = [[&"idle", 0], [&"run", 0], [&"run", 1], [action, 0]]
		for index in poses.size():
			var anim: StringName = poses[index][0]
			if not names.has(anim):
				continue
			sprite.stop()
			sprite.animation = anim
			sprite.frame = mini(int(poses[index][1]), sprite.sprite_frames.get_frame_count(anim) - 1)
			sprite.flip_h = false
			await _frames(36)
			await _shot("%s_%d" % [boss_id, index], boss.global_position + Vector2(0, -14), 112.0)
			if sway and index == 0:
				for extra in 3:
					await _frames(24)
					await _shot("%s_%d_sway%d" % [boss_id, index, extra], boss.global_position + Vector2(0, -14), 112.0)
		boss.queue_free()
		await _frames(6)
	ControlsConfig.set_reduce_motion(false)
	HdArt.sprites_enabled = true
	BossPaint.enabled = true
	get_tree().quit()
