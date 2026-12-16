extends TestCase
## v1.4.0:順暢動作圖(flow)——跑步與出招的姿勢之間補上真正的中間畫格,取代原本的交融。

const ARENA_SCENE: PackedScene = preload("res://game/combat/arena.tscn")
const MOTION := "res://assets/illustrated/motion/"

var _saved_class: StringName


func before_each() -> void:
	_saved_class = GameState.hero_class
	ControlsConfig.set_reduce_motion(false)
	HdArt.sprites_enabled = true


func after_each() -> void:
	ControlsConfig.set_reduce_motion(false)
	GameState.hero_class = _saved_class
	GameState.reset_run()
	HdArt.sprites_enabled = true


func _hero(role: StringName) -> GoldiePlayer:
	GameState.hero_class = role
	GameState.reset_run()
	var arena := ARENA_SCENE.instantiate() as CombatArena
	add_child(arena)
	await wait_frames(2)
	return arena.get_player() as GoldiePlayer


func _run(player: GoldiePlayer, direction: Vector2, frames: int) -> Dictionary:
	var skin := player.sprite.get_node("IllustratedActor") as Node2D
	player.invuln_left = 60.0
	# 每次都從場地中間起跑(撞到邊界會沿著牆滑,方向就不是要測的那個了)。
	player.global_position = Vector2(90, 160)
	player.set(&"_override_active", true)
	player.set(&"_override_vector", direction)
	# 起步與轉向的頭幾幀還在換方向,不算。
	await wait_frames(12)
	var seen: Dictionary = {}
	var sheets: Dictionary = {}
	var mixed := false
	for i in frames:
		await wait_frames(1)
		var current := skin.get(&"_tex") as AtlasTexture
		if current == null or not player.stride_moving:
			continue
		seen[current.region.position] = true
		sheets[current.atlas.resource_path.get_file().get_basename()] = true
		mixed = mixed or float(skin.get(&"_mix")) > 0.0
	return {"cells": seen.size(), "sheets": sheets.keys(), "mixed": mixed}


func _cover(image: Image, region: Rect2i) -> int:
	var solid := 0
	for y in range(region.position.y, region.end.y, 2):
		for x in range(region.position.x, region.end.x, 2):
			if image.get_pixel(x, y).a > 0.5:
				solid += 1
	return solid


func _apart(image: Image, first: Rect2i, second: Rect2i) -> float:
	var total := 0.0
	var count := 0
	for y in range(0, first.size.y, 3):
		for x in range(0, first.size.x, 3):
			var a := image.get_pixelv(first.position + Vector2i(x, y))
			var b := image.get_pixelv(second.position + Vector2i(x, y))
			total += absf(a.a - b.a) + (absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)) * minf(a.a, b.a) / 3.0
			count += 1
	return total / count


# --- 圖 -------------------------------------------------------------------------------

func test_flow_sheets_exist_with_a_sharp_twin_and_the_hero_tile_grid() -> void:
	var grids: Dictionary = {}
	for role: StringName in HeroClasses.IDS:
		grids["flow_stride_%s" % role] = Vector2i(6, 4)
		grids["flow_vertical_%s" % role] = Vector2i(4, 4)
		grids["flow_attack_%s" % role] = Vector2i(3, 2)
	for id: StringName in Characters.IDS:
		grids["flow_diagonal_%s" % id] = Vector2i(5, 2)
	assert_eq(grids.size(), 15, "三個職業各 3 張,六位角色各 1 張")
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://docs/HD_ART_MANIFEST.json"))
	var listed: Dictionary = {}
	for asset: Dictionary in manifest.assets:
		listed[String(asset.file)] = asset
	for sheet_name: String in grids:
		var grid: Vector2i = grids[sheet_name]
		var plain := StoryArt.texture("motion/" + sheet_name)
		var sharp := HdArt.sprite_sheet("motion/" + sheet_name)
		assert_not_null(plain, "%s 有 1 倍底圖" % sheet_name)
		assert_not_null(sharp, "%s 有高清版" % sheet_name)
		if plain == null or sharp == null:
			continue
		assert_eq(plain.get_size(), StoryArt.HERO_TILE * Vector2(grid), "%s 每格與原本的姿勢同樣大小" % sheet_name)
		assert_eq(sharp.get_size(), plain.get_size() * 2.0, "%s 高清版剛好 2 倍" % sheet_name)
		assert_true(sharp.get_width() <= 4096 and sharp.get_height() <= 4096, "%s 不超過手機的貼圖上限" % sheet_name)
		var path := "assets/illustrated/hd/sprites/motion/%s.webp" % sheet_name
		assert_true(listed.has(path), "%s 記在 HD_ART_MANIFEST.json" % path)
		if listed.has(path):
			assert_true(String(listed[path].method).contains("RIFE"), "清單寫明中間畫格是補幀算出來的,不是新畫的")


func test_key_cells_are_the_original_poses_and_in_betweens_are_single_solid_drawings() -> void:
	for role: StringName in HeroClasses.IDS:
		var flow := (HdArt.sprite_sheet("motion/flow_stride_%s" % role) as Texture2D).get_image()
		var keys := (HdArt.sprite_sheet("motion/stride_%s" % role) as Texture2D).get_image()
		flow.decompress()
		keys.decompress()
		var joined := Image.create(flow.get_width(), flow.get_height() + keys.get_height(), false, Image.FORMAT_RGBA8)
		flow.convert(Image.FORMAT_RGBA8)
		keys.convert(Image.FORMAT_RGBA8)
		joined.blit_rect(flow, Rect2i(Vector2i.ZERO, flow.get_size()), Vector2i.ZERO)
		joined.blit_rect(keys, Rect2i(Vector2i.ZERO, keys.get_size()), Vector2i(0, flow.get_height()))
		var tile := Vector2i(512, 384)
		for pose in 8:
			var key_at := Rect2i(Vector2i(pose % 4, pose / 4) * tile + Vector2i(0, flow.get_height()), tile)
			var cells: Array[Rect2i] = []
			for step in 4:
				var phase := (pose * 3 + step) % 24
				cells.append(Rect2i(Vector2i(phase % 6, phase / 6) * tile, tile))
			assert_true(_apart(joined, cells[0], key_at) < 0.02, "%s 第 %d 個姿勢原樣保留" % [role, pose])
			var whole := _apart(joined, cells[0], cells[3])
			var low := mini(_cover(joined, cells[0]), _cover(joined, cells[3]))
			var high := maxi(_cover(joined, cells[0]), _cover(joined, cells[3]))
			for step: int in [1, 2]:
				assert_true(_apart(joined, cells[step], cells[0]) > 0.004, "%s 姿勢 %d 之後第 %d 張不是重複的" % [role, pose, step])
				assert_true(_apart(joined, cells[step], cells[0]) < whole * 1.05 and _apart(joined, cells[step], cells[3]) < whole * 1.05,
					"%s 姿勢 %d 之後第 %d 張介於前後兩個姿勢之間" % [role, pose, step])
				# 兩張姿勢疊在一起(殘影)的話,有顏色的面積會比任何一張都大。
				var cover := _cover(joined, cells[step])
				assert_true(cover > low * 0.9 and cover < high * 1.1, "%s 姿勢 %d 之後第 %d 張是一張完整的圖,不是兩張疊影(%d,原姿勢 %d–%d)" % [role, pose, step, cover, low, high])


func test_cells_map_phases_to_the_grid() -> void:
	for phase in StoryArt.FLOW_STRIDE_PHASES:
		var cell := StoryArt.flow_stride(&"knight", phase) as AtlasTexture
		assert_eq(cell.region, Rect2(Vector2(phase % 6, phase / 6) * StoryArt.HERO_TILE, StoryArt.HERO_TILE))
		assert_true(cell.atlas.resource_path == MOTION + "flow_stride_knight.webp")
		var sharp := StoryArt.fine(cell) as AtlasTexture
		assert_true(sharp != cell and sharp.atlas.resource_path.begins_with("res://assets/illustrated/hd/sprites/motion/flow_"), "繪製時用高清格")
		assert_eq(sharp.region, Rect2(cell.region.position * 2.0, cell.region.size * 2.0))
	assert_eq(StoryArt.flow_stride(&"mage", 24), StoryArt.flow_stride(&"mage", 0), "相位繞一圈回到第一格")
	assert_eq((StoryArt.flow_vertical(&"archer", 0, 5) as AtlasTexture).region.position, Vector2(1, 1) * StoryArt.HERO_TILE, "正面在前兩列")
	assert_eq((StoryArt.flow_vertical(&"archer", 1, 5) as AtlasTexture).region.position, Vector2(1, 3) * StoryArt.HERO_TILE, "背面在後兩列")
	var columns: Array[int] = []
	for beat in 8:
		var cell := StoryArt.flow_diagonal(&"golden_knight", true, beat) as AtlasTexture
		assert_eq(cell.region.position.y, StoryArt.HERO_TILE.y, "背面斜向在第二列")
		columns.append(int(cell.region.position.x / StoryArt.HERO_TILE.x))
	assert_eq(columns, [0, 1, 2, 3, 4, 3, 2, 1] as Array[int], "斜向一圈:邁步、補間、站直、補間、另一腳,再原路回來")
	assert_null(StoryArt.flow_stride(&"nobody", 0), "沒有這張圖時傳回 null(呼叫端改用原本的姿勢)")


func test_attack_follow_through_steps() -> void:
	assert_eq(StoryArt.flow_attack_step(0.0), 0)
	assert_eq(StoryArt.flow_attack_step(1.19), 0, "出手的姿勢先停住,打擊點看得清楚")
	assert_eq(StoryArt.flow_attack_step(1.21), 1)
	assert_eq(StoryArt.flow_attack_step(2.0), 3)
	assert_eq(StoryArt.flow_attack_step(2.79), 4, "平常的出招(0.2 秒)剛好順到收招")
	assert_eq(StoryArt.flow_attack_step(4.0), 5, "動畫播完停在回到站立的那一張")
	var previous := -1
	for i in 41:
		var step := StoryArt.flow_attack_step(i * 0.1)
		assert_true(step >= previous and step - previous <= 1, "一張接一張,不跳格也不倒退")
		previous = step
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = load("res://assets/sprites/goldie/goldie_frames.tres") as SpriteFrames
	add_child(sprite)
	var count := sprite.sprite_frames.get_frame_count(&"attack")
	for role: StringName in HeroClasses.IDS:
		sprite.play(&"attack")
		sprite.pause()
		sprite.frame = 0
		var held := StoryArt.hero_motion(role, sprite, count, true) as AtlasTexture
		assert_true(held.atlas.resource_path.ends_with("motion/%s.png" % role), "蓄力仍是原本那一張")
		assert_eq(held.region.position, Vector2(2, 1) * StoryArt.HERO_TILE)
		sprite.play(&"attack")
		sprite.set_frame_and_progress(0, 0.0)
		var thrust := StoryArt.hero_motion(role, sprite, count, true) as AtlasTexture
		assert_eq(thrust, StoryArt.flow_attack(role, 0), "放開的那一刻是出手的姿勢")
		sprite.set_frame_and_progress(2, 0.1)
		assert_eq(StoryArt.hero_motion(role, sprite, count, true), StoryArt.flow_attack(role, 3))
		assert_eq(StoryArt.hero_motion(role, sprite, count), StoryArt.motion_pose(role, 7), "沒有要求順暢動作圖時照舊")
	sprite.queue_free()


# --- 掛點 -----------------------------------------------------------------------------

func test_worn_gear_sockets_follow_the_in_betweens() -> void:
	for role: StringName in HeroClasses.IDS:
		var hero := String(role)
		for pose in 8:
			var key := WornGear.SOCKETS.locate(hero, StoryArt.hero_stride(role, pose))
			assert_eq(WornGear.SOCKETS.locate(hero, StoryArt.flow_stride(role, pose * 3)), key, "原姿勢那一格的掛點不變")
			var following := WornGear.SOCKETS.locate(hero, StoryArt.hero_stride(role, (pose + 1) % 8))
			var between := WornGear.SOCKETS.locate(hero, StoryArt.flow_stride(role, pose * 3 + 1))
			assert_true(between.size() >= 5, "中間畫格也找得到掛點")
			for field: int in [0, 1, 2, 3]:
				assert_true(float(between[field]) >= minf(key[field], following[field]) - 0.01
					and float(between[field]) <= maxf(key[field], following[field]) + 0.01, "掛點在前後兩個姿勢之間")
		for view in 2:
			for phase in StoryArt.FLOW_VERTICAL_PHASES:
				assert_false(WornGear.SOCKETS.locate(hero, StoryArt.flow_vertical(role, view, phase)).is_empty())
			assert_eq(WornGear.SOCKETS.locate(hero, StoryArt.flow_vertical(role, view, 2)),
				WornGear.SOCKETS.locate(hero, StoryArt.cell("motion/vertical_" + hero, 1, view, 4, 2)))
		for step in StoryArt.FLOW_ATTACK_STEPS:
			assert_false(WornGear.SOCKETS.locate(hero, StoryArt.flow_attack(role, step)).is_empty())
		assert_eq(WornGear.SOCKETS.locate(hero, StoryArt.flow_attack(role, 2)), WornGear.SOCKETS.locate(hero, StoryArt.motion_pose(role, 7)))
		var character := Characters.valid_id(hero)
		for beat in 8:
			assert_false(WornGear.SOCKETS.locate(hero, StoryArt.flow_diagonal(character, beat % 2 == 0, beat)).is_empty())
	# 劍的角度走最短的那一邊(359° 到 1° 之間是 0°,不是 180°)。
	var turned: Array = WornGear.SOCKETS._between([0, 0, 0, 0, 359], [0, 0, 0, 0, 1], 0.5)
	assert_almost_eq(absf(wrapf(float(turned[4]), -180.0, 180.0)), 0.0, 0.01)


# --- 遊戲裡 ---------------------------------------------------------------------------

func test_running_hero_plays_in_betweens_instead_of_crossfading() -> void:
	var player := await _hero(&"knight")
	var side := await _run(player, Vector2.RIGHT, 45)
	assert_true(player.velocity.x > 10.0, "角色真的在跑")
	assert_eq(side.sheets, ["flow_stride_knight"], "側面跑步用順暢動作圖")
	assert_true(int(side.cells) > 12, "一圈看得到的畫格比原本的 8 張多(實得 %d)" % side.cells)
	assert_false(side.mixed, "不再把兩個姿勢疊在一起(沒有殘影)")
	var down := await _run(player, Vector2.DOWN, 45)
	assert_eq(down.sheets, ["flow_vertical_knight"], "上下跑步也是")
	assert_true(int(down.cells) > 4, "上下跑步一圈多於原本的 4 張(實得 %d)" % down.cells)
	assert_false(down.mixed)
	var slanted := await _run(player, Vector2(1, 1).normalized(), 45)
	assert_eq(slanted.sheets, ["flow_diagonal_golden_knight"], "斜向也是")
	assert_true(int(slanted.cells) > 3, "斜向一圈多於原本的 3 張(實得 %d)" % slanted.cells)
	assert_false(slanted.mixed)
	var skin := player.sprite.get_node("IllustratedActor") as Node2D
	assert_eq(skin.scale.x, 1.0, "節點的鏡像值仍然剛好是 1(既有合約)")
	assert_eq(CombatFx.time_scale, 1.0, "不改戰鬥時間")
	player.get_parent().queue_free()
	await wait_frames(1)


func test_reduce_motion_keeps_the_original_eight_poses() -> void:
	ControlsConfig.set_reduce_motion(true)
	var player := await _hero(&"mage")
	var side := await _run(player, Vector2.RIGHT, 45)
	assert_eq(side.sheets, ["stride_mage"], "減少動態:沿用原本的姿勢圖")
	assert_true(int(side.cells) <= 8)
	assert_false(side.mixed, "減少動態:姿勢直接切換")
	player.get_parent().queue_free()
	await wait_frames(1)
