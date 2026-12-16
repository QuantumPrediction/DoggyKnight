extends TestCase
## v1.4.0:同伴、小怪、尊爵角色的順暢跑步圖——兩個跑步姿勢之間補上中間畫格(tools/art/build_cast_flow.py)。

const ARENA_SCENE: PackedScene = preload("res://game/combat/arena.tscn")
const CAST_CODES: Array[String] = ["bulldog", "lancelot", "tristan", "gawain", "scarecrow", "crow", "armored_husk", "gargoyle",
	"spellbook", "shadow_wolf", "foxfire", "jellyfish", "crab", "snowman", "salamander", "shadow_knight", "scarecrow_archer"]
const PREMIUM: Array[StringName] = [&"shield_warden", &"storm_weaver", &"dawn_knight"]
const WALKERS: Array[String] = ["bulldog", "scarecrow", "scarecrow_archer"]

var _saved_character: StringName
var _saved_class: StringName


func before_each() -> void:
	_saved_character = GameState.character_id
	_saved_class = GameState.hero_class
	ControlsConfig.set_reduce_motion(false)
	HdArt.sprites_enabled = true


func after_each() -> void:
	ControlsConfig.set_reduce_motion(false)
	GameState.character_id = _saved_character
	GameState.hero_class = _saved_class
	GameState.reset_run()
	HdArt.sprites_enabled = true


func _pixels(texture: Texture2D) -> Image:
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	return image


## 一格在「原格子」座標裡的不透明範圍(0..1):先找出格內有畫的範圍,再用 registration 換算。
func _painted(tex: AtlasTexture, image: Image) -> Rect2:
	var region := Rect2i(tex.region)
	var low := Vector2i(region.size)
	var high := Vector2i.ZERO
	for y in range(0, region.size.y):
		for x in range(0, region.size.x):
			if image.get_pixelv(region.position + Vector2i(x, y)).a > 0.5:
				low = Vector2i(mini(low.x, x), mini(low.y, y))
				high = Vector2i(maxi(high.x, x), maxi(high.y, y))
	var mapping: Rect2 = tex.get_meta(&"registration", Rect2(0, 0, 1, 1))
	var size := Vector2(region.size)
	return Rect2(mapping.position + Vector2(low) / size * mapping.size, Vector2(high - low) / size * mapping.size)


func _cover(image: Image, region: Rect2i) -> int:
	var solid := 0
	for y in range(region.position.y, region.end.y, 2):
		for x in range(region.position.x, region.end.x, 2):
			if image.get_pixel(x, y).a > 0.5:
				solid += 1
	return solid


func _skin(actor: Node) -> Node2D:
	return actor.find_child("IllustratedActor", true, false) as Node2D


func _watch(skin: Node2D, sprite: AnimatedSprite2D, frames: int) -> Dictionary:
	var cells: Dictionary = {}
	var sheets: Dictionary = {}
	for i in frames:
		await wait_frames(1)
		var current := skin.get(&"_tex") as AtlasTexture
		if current == null or current.atlas == null or sprite.animation != &"run":
			continue
		cells[current.region.position] = true
		sheets[current.atlas.resource_path.get_file().get_basename()] = true
	return {"cells": cells.size(), "sheets": sheets.keys()}


# --- 圖 -------------------------------------------------------------------------------

func test_cast_flow_sheets_exist_on_the_expected_grids() -> void:
	for sheet: String in StoryArt.FLOW_CAST_SHEETS:
		var flow := StoryArt.texture("motion/flow_" + sheet)
		assert_not_null(flow, "flow_%s 存在" % sheet)
		if flow == null:
			continue
		var rows := int(StoryArt.FLOW_CAST_SHEETS[sheet])
		var side := 512 if sheet == "extra_cast" else 384
		assert_eq(flow.get_size(), Vector2(side * 4, side * rows), "flow_%s:每個角色一列四格" % sheet)
	for id in PREMIUM:
		var flow := StoryArt.texture("motion/flow_run_%s" % id)
		assert_not_null(flow, "flow_run_%s 存在" % id)
		if flow != null:
			assert_eq(flow.get_size(), Vector2(384 * 4, 384 * 3), "尊爵角色:側面、正面、背面各一列四格")
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://docs/HD_ART_MANIFEST.json"))
	var listed: Dictionary = {}
	for asset: Dictionary in manifest.assets:
		listed[String(asset.file)] = asset
	for code in WALKERS:
		var plain := StoryArt.texture("motion/flow_walk_" + code)
		var sharp := HdArt.sprite_sheet("motion/flow_walk_" + code)
		assert_not_null(plain, "flow_walk_%s 有 1 倍底圖" % code)
		assert_not_null(sharp, "flow_walk_%s 有高清版" % code)
		if plain == null or sharp == null:
			continue
		assert_eq(plain.get_size(), StoryArt.HERO_TILE * Vector2(4, 2), "走位圖每格與原本同樣大小")
		assert_eq(sharp.get_size(), plain.get_size() * 2.0, "走位圖高清版剛好 2 倍")
		var path := "assets/illustrated/hd/sprites/motion/flow_walk_%s.webp" % code
		assert_true(listed.has(path) and String(listed[path].method).contains("RIFE"), "%s 記在清單,寫明是補幀" % path)


func test_pair_clock_keeps_each_original_pose_in_the_middle_of_its_frame() -> void:
	var seen: Array[int] = []
	for beat: float in [0.1, 0.5, 0.8, 1.1, 1.5, 1.8, 2.5, 3.5]:
		seen.append(StoryArt.flow_pair_step(beat))
	assert_eq(seen, [1, 0, 1, 2, 3, 2, 0, 3] as Array[int], "姿勢一在第 0 格正中、姿勢二在第 1 格正中,前後是補間")
	for code in ["crow_king", "morgana", "goldie", "chest", "fx:slash"]:
		assert_null(StoryArt.flow_actor(code, 0.5), "%s 沒有順暢跑步圖(頭目有自己的活畫)" % code)


func test_key_cells_sit_exactly_where_the_original_poses_were_drawn() -> void:
	var images: Dictionary = {}
	for code in CAST_CODES:
		for pose: int in [1, 2]:
			var original := StoryArt.actor(code, pose) as AtlasTexture
			var smooth := StoryArt.flow_actor(code, 0.5 if pose == 1 else 1.5) as AtlasTexture
			assert_not_null(smooth, "%s 有順暢跑步圖" % code)
			if smooth == null or original == null:
				continue
			assert_true(smooth.has_meta(&"registration"), "%s 的補間格記有對位資料" % code)
			for tex: AtlasTexture in [original, smooth]:
				if not images.has(tex.atlas):
					images[tex.atlas] = _pixels(tex.atlas)
			var before := _painted(original, images[original.atlas])
			var after := _painted(smooth, images[smooth.atlas])
			# 容許 1.5 個來源像素(格子約 313 像素):四捨五入加上有損壓縮的邊緣。
			var slack := 1.5 / 300.0
			assert_true(absf(before.position.x - after.position.x) < slack and absf(before.position.y - after.position.y) < slack
				and absf(before.end.x - after.end.x) < slack and absf(before.end.y - after.end.y) < slack,
				"%s 姿勢 %d:補間圖的原姿勢畫在原本的位置(%s → %s)" % [code, pose, before, after])


func test_in_between_cells_are_single_solid_drawings() -> void:
	var sheets: Dictionary = {}
	for sheet: String in StoryArt.FLOW_CAST_SHEETS:
		sheets["motion/flow_" + sheet] = Vector2i(4, int(StoryArt.FLOW_CAST_SHEETS[sheet]))
	for id in PREMIUM:
		sheets["motion/flow_run_%s" % id] = Vector2i(4, 3)
	for id: String in sheets:
		var texture := StoryArt.texture(id)
		if texture == null:
			continue
		var image := _pixels(texture)
		var grid: Vector2i = sheets[id]
		var tile := image.get_size() / grid
		for row in grid.y:
			var first := _cover(image, Rect2i(Vector2i(0, row) * tile, tile))
			var last := _cover(image, Rect2i(Vector2i(3, row) * tile, tile))
			assert_true(first > 200 and last > 200, "%s 第 %d 列:兩個原姿勢都在" % [id, row])
			for column: int in [1, 2]:
				var between := _cover(image, Rect2i(Vector2i(column, row) * tile, tile))
				# 兩張疊在一起的殘影會比任何一張原姿勢大得多;糊掉的會小得多。
				assert_true(between > mini(first, last) * 0.8 and between < maxi(first, last) * 1.2,
					"%s 第 %d 列第 %d 格是一張完整的圖(%d,原姿勢 %d / %d)" % [id, row, column, between, first, last])


# --- 遊戲裡 ---------------------------------------------------------------------------

func _chasing_crow() -> Dictionary:
	GameState.reset_run()
	var arena := ARENA_SCENE.instantiate() as CombatArena
	add_child(arena)
	await wait_frames(2)
	var player := arena.get_player() as GoldiePlayer
	player.invuln_left = 600.0
	player.global_position = Vector2(150, 250)
	var crow := arena.spawn_enemy(&"crow", Vector2(30, 110)) as Node2D
	var sprite := crow.find_child("Sprite", true, false) as AnimatedSprite2D
	for wait in 240:
		await wait_frames(1)
		if sprite.animation == &"run" and wait > 20:
			break
	var seen: Dictionary = await _watch(_skin(crow), sprite, 40)
	arena.queue_free()
	await wait_frames(2)
	return seen


func test_running_minion_draws_the_in_between_cells() -> void:
	var seen: Dictionary = await _chasing_crow()
	assert_eq(seen.sheets, ["flow_foes_meadow"], "烏鴉跑步時畫的是順暢跑步圖")
	assert_eq(seen.cells, 4, "兩個原姿勢加兩張補間都畫到了")


func test_reduce_motion_keeps_the_two_original_minion_poses() -> void:
	ControlsConfig.set_reduce_motion(true)
	var seen: Dictionary = await _chasing_crow()
	assert_eq(seen.sheets, ["foes_meadow"], "減少動態:照原本的兩個姿勢")
	assert_true(seen.cells <= 2, "減少動態:沒有補間")


func test_following_companion_draws_the_in_between_cells() -> void:
	GameState.reset_run()
	var arena := ARENA_SCENE.instantiate() as CombatArena
	add_child(arena)
	await wait_frames(2)
	var player := arena.get_player() as GoldiePlayer
	player.invuln_left = 600.0
	player.global_position = Vector2(30, 200)
	var friend := arena.spawn_companion(&"lancelot") as Node2D
	assert_not_null(friend, "蘭斯洛特進場")
	if friend == null:
		return
	await wait_frames(10)
	player.set(&"_override_active", true)
	player.set(&"_override_vector", Vector2.RIGHT)
	await wait_frames(24)
	var sprite := friend.find_child("Sprite", true, false) as AnimatedSprite2D
	var seen: Dictionary = await _watch(_skin(friend), sprite, 40)
	assert_true("flow_party_sheet" in seen.sheets, "同伴跟著跑時畫的是順暢跑步圖(%s)" % [seen.sheets])
	assert_true(seen.cells >= 3, "同伴跑步畫到補間畫格")


func _premium_run(id: StringName, direction: Vector2) -> Dictionary:
	GameState.reset_run()
	GameState.select_character(id)
	var arena := ARENA_SCENE.instantiate() as CombatArena
	add_child(arena)
	await wait_frames(2)
	var player := arena.get_player() as GoldiePlayer
	player.invuln_left = 600.0
	player.global_position = Vector2(90, 160)
	player.set(&"_override_active", true)
	player.set(&"_override_vector", direction)
	await wait_frames(12)
	var skin := _skin(player)
	var seen: Dictionary = await _watch(skin, player.sprite, 40)
	seen["rect"] = skin.get(&"_rect")
	arena.queue_free()
	await wait_frames(2)
	return seen


func test_premium_characters_run_on_in_betweens_in_all_three_views() -> void:
	for id in PREMIUM:
		for direction: Vector2 in [Vector2.RIGHT, Vector2.DOWN, Vector2.UP]:
			var seen: Dictionary = await _premium_run(id, direction)
			assert_eq(seen.sheets, ["flow_run_%s" % id], "%s 往 %s 跑:畫的是順暢跑步圖" % [id, direction])
			# 黎明騎士背面的兩個姿勢左右對調,不補(沿用原姿勢):那一列只有兩種畫。
			var held := id == &"dawn_knight" and direction == Vector2.UP
			assert_true(seen.cells == 4 or held, "%s 往 %s 跑:四格都畫到(%d)" % [id, direction, seen.cells])


func test_premium_reduce_motion_keeps_the_original_sheet() -> void:
	ControlsConfig.set_reduce_motion(true)
	var seen: Dictionary = await _premium_run(&"storm_weaver", Vector2.RIGHT)
	assert_eq(seen.sheets, ["storm_weaver_motion"], "減少動態:尊爵角色照原本的兩個姿勢")


func test_premium_key_cell_lands_on_the_original_pose() -> void:
	# 同一個姿勢,用原圖畫與用補間圖的第一格畫,落在畫面上的不透明範圍要一樣(腳底不能跳)。
	for id in PREMIUM:
		var source := StoryArt.texture("characters/%s_motion" % id)
		var image := _pixels(source)
		var soles := Characters.get_data(id).motion_soles
		for view: int in [0, 2, 3]:
			var original := StoryArt.character_pose(id, view * 4 + 1) as AtlasTexture
			var smooth := StoryArt.flow_run(id, int(StoryArt.FLOW_RUN_VIEWS[view]), 0.5) as AtlasTexture
			assert_not_null(smooth, "%s 有順暢跑步圖" % id)
			if smooth == null:
				continue
			var before := _painted(original, image)
			var after := _painted(smooth, _pixels(smooth.atlas))
			var slack := 2.5 / 300.0
			assert_true(absf(before.position.x - after.position.x) < slack and absf(before.end.y - after.end.y) < slack,
				"%s 第 %d 列:補間圖第一格畫在原姿勢的位置(%s → %s)" % [id, view, before, after])
			# 第二個姿勢產圖時已經移到第一個姿勢的腳底高度:四格共用同一條腳底線。
			var second := _painted(StoryArt.character_pose(id, view * 4 + 2) as AtlasTexture, image)
			var last := _painted(StoryArt.flow_run(id, int(StoryArt.FLOW_RUN_VIEWS[view]), 1.5) as AtlasTexture, _pixels(smooth.atlas))
			var lift := soles[view * 4 + 1] - soles[view * 4 + 2]
			assert_true(absf((second.end.y + lift) - last.end.y) < slack, "%s 第 %d 列:第二個姿勢的腳底對到第一個姿勢的腳底線" % [id, view])
