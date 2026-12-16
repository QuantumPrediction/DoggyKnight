extends Node
## 同伴、小怪、尊爵角色順暢跑步圖的實拍:以固定 60 幀逐幀拍下跑步(手機原生解析度),並把每一幀畫的是哪一格寫進 log。
## 用法:XDG_DATA_HOME=$(mktemp -d) FLOW_DIR=/tmp/out xvfb-run -a godot --fixed-fps 60 --rendering-driver opengl3 \
##       --windowed --resolution 1170x2532 --path . res://tools/capture_cast_flow.tscn
## 環境變數 FLOW_PLAIN=1 時開「減少動態」(畫原本的兩個姿勢,當作對照)。

const FOES: Array[StringName] = [&"scarecrow", &"crow", &"armored_husk", &"gargoyle", &"spellbook", &"shadow_wolf", &"foxfire",
	&"jellyfish", &"crab", &"snowman", &"salamander", &"shadow_knight", &"scarecrow_archer"]
const COMPANIONS: Array[StringName] = [&"bulldog", &"lancelot", &"tristan", &"gawain"]
const PREMIUM: Array[StringName] = [&"shield_warden", &"storm_weaver", &"dawn_knight"]
const SHOTS := 12

var out := OS.get_environment("FLOW_DIR")
var log_lines: PackedStringArray = []


func _ready() -> void:
	if out.is_empty():
		out = ProjectSettings.globalize_path("res://export/build/cast_flow")
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(label: String, focus: Vector2, span: float = 64.0) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var final := get_tree().root.get_final_transform() * get_viewport().get_canvas_transform()
	var a := final * (focus - Vector2(span, span) * 0.5)
	var b := final * (focus + Vector2(span, span) * 0.5)
	var rect := Rect2i(Vector2i(a), Vector2i(b - a)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if rect.size.x > 4 and rect.size.y > 4:
		img = img.get_region(rect)
	img.save_png(out.path_join(label + ".png"))


func _cell(actor: Node) -> String:
	var skin := actor.get_node_or_null(^"Sprite/IllustratedActor")
	if skin == null:
		skin = actor.find_child("IllustratedActor", true, false)
	var tex := (skin.get(&"_tex") if skin != null else null) as AtlasTexture
	if tex == null or tex.atlas == null:
		return "-"
	return "%s@%d,%d" % [tex.atlas.resource_path.get_file().get_basename(), int(tex.region.position.x), int(tex.region.position.y)]


func _film(label: String, actor: Node2D, focus: Vector2, span: float = 64.0) -> void:
	var cells: PackedStringArray = []
	for i in SHOTS:
		await _frames(1)
		cells.append(_cell(actor))
		await _shot("%s_%02d" % [label, i], actor.global_position + focus, span)
	log_lines.append("%s: %s" % [label, ", ".join(cells)])


func _arena() -> CombatArena:
	var arena := (load("res://game/combat/arena.tscn") as PackedScene).instantiate() as CombatArena
	add_child(arena)
	arena.set_background(load("res://assets/backgrounds/meadow.tscn"))
	return arena


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	get_tree().root.size = DisplayServer.window_get_size()
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(not OS.get_environment("FLOW_PLAIN").is_empty())
	await _frames(6)
	GameState.reset_run()
	GameState.chapter = 1
	GameState.level_index = 2
	var arena := _arena()
	var player := arena.get_player() as GoldiePlayer
	player.invuln_left = 6000.0
	await _frames(30)
	# 小怪:從遠處朝玩家跑過來,拍連續 12 幀。
	for foe in FOES:
		player.global_position = Vector2(150, 250)
		var enemy := arena.spawn_enemy(foe, Vector2(30, 120)) as Node2D
		if enemy == null:
			continue
		for wait in 240:
			await _frames(1)
			var sprite := enemy.find_child("Sprite", true, false) as AnimatedSprite2D
			if sprite != null and sprite.animation in [&"run", &"dash"] and wait > 20:
				break
		await _film("foe_" + String(foe), enemy, Vector2(0, -8))
		enemy.queue_free()
		await _frames(4)
	# 同伴:玩家往右跑,同伴跟上。
	for id in COMPANIONS:
		player.global_position = Vector2(30, 200)
		var friend := arena.spawn_companion(id) as Node2D
		if friend == null:
			continue
		await _frames(20)
		player.set(&"_override_active", true)
		player.set(&"_override_vector", Vector2.RIGHT)
		await _frames(26)
		await _film("friend_" + String(id), friend, Vector2(0, -8))
		if id == &"bulldog":
			player.global_position = Vector2(40, 120)
			player.set(&"_override_vector", Vector2(1, 1).normalized())
			await _frames(30)
			await _film("friend_bulldog_diag", friend, Vector2(0, -8))
		player.set(&"_override_vector", Vector2.ZERO)
		player.set(&"_override_active", false)
		friend.queue_free()
		await _frames(4)
	arena.queue_free()
	await _frames(4)
	# 尊爵角色:側面、正面、背面跑步。
	for id in PREMIUM:
		GameState.reset_run()
		GameState.select_character(id)
		var stage := _arena()
		var hero := stage.get_player() as GoldiePlayer
		hero.invuln_left = 6000.0
		await _frames(30)
		for entry: Array in [["side", Vector2.RIGHT, Vector2(30, 200)], ["front", Vector2.DOWN, Vector2(90, 110)], ["rear", Vector2.UP, Vector2(90, 260)]]:
			hero.global_position = entry[2]
			hero.set(&"_override_active", true)
			hero.set(&"_override_vector", entry[1])
			await _frames(16)
			await _film("premium_%s_%s" % [id, entry[0]], hero, Vector2(0, -12), 72.0)
		if id == &"shield_warden":
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(out.path_join("premium_full.png"))
		stage.queue_free()
		await _frames(4)
	var file := FileAccess.open(out.path_join("cells.log"), FileAccess.WRITE)
	file.store_string("\n".join(log_lines) + "\n")
	file.close()
	get_tree().quit()
