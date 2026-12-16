extends Node
## v1.4.0「邊境討伐」的實機 OpenGL 截圖:四個關卡各拍三招的預警、出手的一刻與第二階段,另拍選關卡片。
## 用法:XDG_DATA_HOME=$(mktemp -d) FRONTIER_DIR=/tmp/out xvfb-run -a godot --rendering-driver opengl3 \
##       --windowed --resolution 1170x2532 --path . res://tools/capture_frontier_hunts.tscn
## 環境變數:FRONTIER_ONLY=moon_wolf 只拍一隻;FRONTIER_ONLY=panel 只拍選關卡片。

const MOVES: Dictionary = {
	"crow_king": [&"dive", &"fan", &"call"],
	"moon_wolf": [&"pounce", &"howl", &"shards"],
	"jellyfish_queen": [&"cross", &"rain", &"field"],
	"azure_salamander": [&"breath", &"meteor", &"charge"],
}

var out := OS.get_environment("FRONTIER_DIR")
var only := OS.get_environment("FRONTIER_ONLY")


func _ready() -> void:
	if out.is_empty():
		out = ProjectSettings.globalize_path("res://export/build/frontier_hunts")
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(out.path_join(label + ".png"))
	print("FRONTIER_SHOT ", label, " ", img.get_size())


## 等到頭目進入某個狀態(軟體算繪的幀率不固定,所以看狀態而不是數格子)。
func _until(boss: FrontierBoss, mode: FrontierBoss.Mode, limit: int = 900) -> bool:
	for i in limit:
		if not is_instance_valid(boss):
			return false
		if boss.mode == mode:
			return true
		await get_tree().process_frame
	return false


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	TranslationServer.set_locale("zh_TW")
	get_tree().root.size = DisplayServer.window_get_size()
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(false)
	await _frames(6)
	for def in KingdomTrials.FRONTIER_STAGES:
		var id := String(def.boss)
		if not only.is_empty() and only != id:
			continue
		await _fight(def)
	if only.is_empty() or only == "panel":
		await _panel()
	get_tree().quit()


func _fight(def: Dictionary) -> void:
	var id := String(def.boss)
	GameState.reset_run()
	var arena := (load("res://game/combat/arena.tscn") as PackedScene).instantiate() as CombatArena
	add_child(arena)
	arena.set_background(load(String(def.bg)))
	var player := arena.get_player() as GoldiePlayer
	player.invuln_left = 6000.0
	player.set_physics_process(false)             # 站著不動,讓預警朝固定的方向
	player.global_position = Vector2(90, 236)
	await _frames(10)
	var boss := arena.spawn_enemy(StringName(id), Vector2(90, 128)) as FrontierBoss
	await _until(boss, FrontierBoss.Mode.ROAM)
	boss.set_physics_process(false)                # 先停一下,拍一張站姿
	boss.sprite.play(&"idle")
	await _frames(20)
	await _shot("%s_0_idle" % id)
	boss.set_physics_process(true)
	var index := 1
	for move: StringName in MOVES[id]:
		await _one_move(boss, id, move, "%s_%d_%s" % [id, index, move])
		index += 1
	# 第二階段:半血怒吼,再拍一次第一招(連續技)。
	boss.global_position = Vector2(90, 128)
	boss.take_damage(boss.hp - int(boss.data.max_hp * 0.45))
	await _frames(20)
	await _shot("%s_4_roar" % id)
	await _until(boss, FrontierBoss.Mode.ROAM)
	await _one_move(boss, id, MOVES[id][1 if id == "moon_wolf" else 0], "%s_5_phase2" % id)
	# 倒下:化成光點與碎片跑掉。
	boss.take_damage(boss.hp)
	for i in 400:
		if not is_instance_valid(boss) or boss.state == EnemyBase.State.DYING and not boss.sprite.visible:
			break
		await get_tree().process_frame
	await _frames(8)
	await _shot("%s_6_defeat" % id)
	arena.queue_free()
	await _frames(6)


func _one_move(boss: FrontierBoss, _id: String, move: StringName, label: String) -> void:
	if not is_instance_valid(boss):
		return
	boss.global_position = Vector2(90, 128)
	boss._begin_move(move)
	# 預警填到七成時拍一張,出手後不久再拍一張。
	for i in 600:
		if boss.mode != FrontierBoss.Mode.TELL or boss._mode_left <= boss._tell_total * 0.3:
			break
		await get_tree().process_frame
	await _shot(label + "_tell")
	for i in 600:
		if boss.mode != FrontierBoss.Mode.TELL:
			break
		await get_tree().process_frame
	await _frames(7)
	await _shot(label + "_hit")
	# 等這一招(含連續技)放完,回到走位。
	for i in 900:
		if not is_instance_valid(boss) or boss.mode == FrontierBoss.Mode.ROAM or boss.mode == FrontierBoss.Mode.REST and boss._steps_left == 0:
			break
		await get_tree().process_frame
	await _frames(50)
	for stray in get_tree().get_nodes_in_group(&"enemy"):
		if stray != boss and stray is EnemyBase:
			(stray as EnemyBase).queue_free()       # 叫出來的小烏鴉不留到下一張


func _panel() -> void:
	var path := "user://capture_frontier_trials.cfg"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	KingdomTrials.record_frontier_result(1, true, 83.4, path)
	KingdomTrials.record_frontier_result(2, true, 97.9, path)
	var panel := JourneyPanel.new()
	panel.trials_state_path = path
	panel.day_override = "2026-12-15"
	add_child(panel)
	panel.select_tab("trials")
	await _frames(12)
	var card := panel.find_child("FrontierHuntCard", true, false) as Control
	var scroll := card.get_parent()
	while scroll != null and not scroll is ScrollContainer:
		scroll = scroll.get_parent()
	if scroll is ScrollContainer:
		(scroll as ScrollContainer).ensure_control_visible(card)
		await _frames(4)
	await _shot("panel_trials")
	panel.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	await _frames(4)
