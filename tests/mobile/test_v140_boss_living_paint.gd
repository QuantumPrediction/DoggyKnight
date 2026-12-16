extends TestCase
## v1.4.0:頭目「活畫」——乾淨去背、部位擺動資料、落地光影、氣場與柔邊陰影。

const ARENA_SCENE: PackedScene = preload("res://game/combat/arena.tscn")
const BOSSES: Array[String] = ["black_knight", "green_knight", "morgana", "kraken",
	"red_dragon", "white_dragon", "mordred", "scarecrow_captain",
	"crow_king", "moon_wolf", "jellyfish_queen", "azure_salamander"]


func before_each() -> void:
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(false)
	HdArt.sprites_enabled = true
	BossPaint.enabled = true


func after_each() -> void:
	ControlsConfig.set_reduce_flashes(false)
	ControlsConfig.set_reduce_motion(false)
	HdArt.sprites_enabled = true
	BossPaint.enabled = true
	GameState.reset_run()


func _arena() -> CombatArena:
	GameState.reset_run()
	var arena := ARENA_SCENE.instantiate() as CombatArena
	add_child(arena)
	await wait_frames(2)
	(arena.get_player() as GoldiePlayer).invuln_left = 600.0
	return arena


func _unit(value: Variant) -> bool:
	return (value is float or value is int) and float(value) >= 0.0 and float(value) <= 1.0


# --- 資料檔 -------------------------------------------------------------------------

func test_every_boss_has_four_poses_within_the_shader_limits() -> void:
	var data := BossPaint.data()
	var kinds: Dictionary = data.get("kinds", {})
	var bosses: Dictionary = data.get("bosses", {})
	assert_eq(bosses.size(), BOSSES.size(), "十二隻頭目(劇情八隻、邊境討伐四隻)都有活畫資料")
	assert_eq((data.get("padding", []) as Array).size(), 4)
	for code in BOSSES:
		assert_true(bosses.has(code), "%s 有活畫資料" % code)
		if not bosses.has(code):
			continue
		var profile: Dictionary = bosses[code]
		assert_true(StoryArt.CAST.has(code), "%s 是畫冊裡的角色" % code)
		var aura: Dictionary = profile.get("aura", {})
		assert_true(BossPresence.KINDS.has(String(aura.get("kind", ""))), "%s 的氣場種類認得" % code)
		assert_true(float(aura.get("strength", 1.0)) <= 0.3, "%s 的氣場夠淡,不蓋過預警" % code)
		assert_true(int(aura.get("count", 99)) <= 16, "%s 的粒子數有上限" % code)
		assert_true(float(profile.get("breath", 1.0)) <= 0.02, "%s 的呼吸幅度很小" % code)
		var poses: Array = profile.get("poses", [])
		assert_eq(poses.size(), 4, "%s 四個姿勢都標了" % code)
		for pose: Dictionary in poses:
			var bones: Array = pose.get("bones", [])
			assert_true(bones.size() >= 1 and bones.size() <= BossPaint.MAX_BONES, "%s 每個姿勢 1–%d 個擺動部位" % [code, BossPaint.MAX_BONES])
			for bone: Array in bones:
				assert_eq(bone.size(), 6)
				assert_true(kinds.has(String(bone[0])), "%s 的部位種類 %s 認得" % [code, bone[0]])
				for index in range(1, 5):
					assert_true(_unit(bone[index]), "%s 的部位座標在格子裡" % code)
				assert_true(float(bone[5]) > 0.0 and float(bone[5]) <= 0.4, "%s 的部位半徑合理" % code)
			var glints: Array = pose.get("glints", [])
			assert_true(glints.size() <= BossPaint.MAX_GLINTS, "%s 的發光點不超過上限" % code)
			for glint: Array in glints:
				assert_true(_unit(glint[0]) and _unit(glint[1]), "%s 的發光點在格子裡" % code)
				assert_true(String(glint[3]).is_valid_html_color())
			var fade: Array = pose.get("fade", [])
			assert_true(fade.is_empty() or fade.size() == 4)
	for kind: Dictionary in kinds.values():
		assert_true(float(kind.amplitude) <= 0.025, "擺動幅度小,不會把畫扯變形")
		assert_true(float(kind.speed) <= 1.0, "擺動慢,不閃爍")


func test_paint_reads_the_pose_and_feeds_the_shader() -> void:
	var paint := BossPaint.new("mordred")
	assert_not_null(paint.material.shader)
	for pose in 4:
		assert_eq(paint.pose_of(StoryArt.actor("mordred", pose)), pose)
		assert_false(paint.bones(pose).is_empty())
	assert_eq(paint.pose_of(StoryArt.actor("morgana", 0)), -1, "別人的圖不算")
	assert_eq(paint.pose_of(null), -1)
	assert_true(paint.bones(-1).is_empty() and paint.bones(9).is_empty())
	var cell := StoryArt.fine(StoryArt.actor("mordred", 3)) as AtlasTexture
	paint._apply(cell, 3)
	var uv: Vector4 = paint.material.get_shader_parameter(&"cell")
	var sheet := cell.atlas.get_size()
	assert_almost_eq(uv.x, cell.region.position.x / sheet.x, 0.0001, "著色器只認這一格,不會畫到隔壁的姿勢")
	assert_almost_eq(uv.w, cell.region.size.y / sheet.y, 0.0001)
	assert_eq(int(paint.material.get_shader_parameter(&"bone_count")), paint.bones(3).size())
	assert_eq((paint.material.get_shader_parameter(&"bone_span") as Array).size(), BossPaint.MAX_BONES)
	assert_eq(int(paint.material.get_shader_parameter(&"glint_count")), paint.glints(3).size())
	var fade: Vector4 = paint.material.get_shader_parameter(&"fade")
	assert_true(fade.z > 0.0, "莫德雷德出招的劍氣在圖邊淡出")
	# 畫的範圍比格子大一圈,擺動的披風才不會被切掉。
	var wide := paint.padded(Rect2(-10, -20, 20, 40))
	assert_true(wide.encloses(Rect2(-10, -20, 20, 40)) and wide.size.x > 20.0)


func test_reduce_motion_freezes_the_painting_but_keeps_the_light() -> void:
	var paint := BossPaint.new("red_dragon")
	var before := paint.clock
	paint.tick(0.5, null, true)
	assert_eq(paint.clock, before, "「減少動態」時時鐘不走")
	assert_eq(float(paint.material.get_shader_parameter(&"breath")), 0.0, "也不呼吸")
	paint.tick(0.5, null, false)
	assert_almost_eq(paint.clock, before + 0.5, 0.0001)
	assert_true(float(paint.material.get_shader_parameter(&"breath")) > 0.0)
	assert_true((paint.material.get_shader_parameter(&"rim") as Color).a > 0.0, "邊緣光照常")


func test_hit_flash_is_copied_from_the_combat_material() -> void:
	var paint := BossPaint.new("kraken")
	var source := ShaderMaterial.new()
	source.shader = load("res://game/actors/enemies/hit_flash.gdshader") if ResourceLoader.exists("res://game/actors/enemies/hit_flash.gdshader") else paint.material.shader
	source.set_shader_parameter(&"flash", 0.75)
	source.set_shader_parameter(&"flash_color", Color(1, 0.4, 0.4))
	paint.tick(0.016, source, false)
	assert_almost_eq(float(paint.material.get_shader_parameter(&"flash")), 0.75, 0.0001, "受擊閃白照舊看得到")
	assert_eq(paint.material.get_shader_parameter(&"flash_color"), Color(1, 0.4, 0.4))


# --- 場上 ---------------------------------------------------------------------------

func test_bosses_wear_the_living_paint_and_a_soft_shadow() -> void:
	var arena := await _arena()
	for code in BOSSES:
		var boss := arena.spawn_enemy(StringName(code), Vector2(90, 150)) as EnemyBase
		assert_not_null(boss, "%s 生得出來" % code)
		if boss == null:
			continue
		await wait_frames(3)
		var skin := boss.sprite.get_node_or_null("IllustratedActor") as Node2D
		assert_not_null(skin, "%s 有繪本外觀" % code)
		if skin != null:
			assert_false(skin.use_parent_material, "%s 用自己的活畫材質" % code)
			var material := skin.material as ShaderMaterial
			assert_true(material != null and material.shader == BossPaint.SHADER, "%s 掛上活畫著色器" % code)
			assert_true(boss.sprite.material is ShaderMaterial and boss.sprite.material != material, "戰鬥程式的受擊材質沒被換掉")
		assert_true(boss.has_meta(&"soft_shadow"), "%s 改用柔邊陰影" % code)
		assert_true(boss.has_meta(&"painted_light"), "%s 不再疊像素光點" % code)
		var back := boss.get_node_or_null("BossPresence") as BossPresence
		var front := boss.get_node_or_null("BossPresenceFront") as BossPresence
		assert_true(back != null and front != null, "%s 前後各有一層氣場" % code)
		if back != null and front != null:
			assert_eq(back.get_index(), 0, "後層排在角色圖之前")
			assert_true(front.get_index() > boss.sprite.get_index(), "前層排在角色圖之後")
			assert_false(back.front)
			assert_true(front.front)
		var light := boss.get(&"_light") as CanvasItem
		if light != null:
			assert_false(light.visible, "%s 的像素光點收起來" % code)
		boss.queue_free()
		await wait_frames(2)


func test_ordinary_enemies_and_heroes_are_untouched() -> void:
	var arena := await _arena()
	var foe := arena.spawn_enemy(&"scarecrow", Vector2(90, 150)) as EnemyBase
	await wait_frames(3)
	assert_false(foe.has_meta(&"soft_shadow"), "小怪照舊")
	assert_false(foe.has_meta(&"painted_light"))
	assert_null(foe.get_node_or_null("BossPresence"))
	var skin := foe.sprite.get_node_or_null("IllustratedActor") as Node2D
	if skin != null:
		assert_true(skin.use_parent_material, "小怪仍用本體的受擊材質")
	var player := arena.get_player() as GoldiePlayer
	assert_null(player.get_node_or_null("BossPresence"))
	assert_false(player.has_meta(&"soft_shadow"))


func test_phantoms_and_echoes_sway_but_stay_thin() -> void:
	var arena := await _arena()
	for id: StringName in [&"phantom_knight", &"echo_black_knight", &"echo_green_knight"]:
		var body := arena.spawn_enemy(id, Vector2(90, 150)) as EnemyBase
		assert_not_null(body, "%s 生得出來" % id)
		if body == null:
			continue
		await wait_frames(3)
		var skin := body.sprite.get_node_or_null("IllustratedActor") as Node2D
		assert_true(skin != null and (skin.material as ShaderMaterial) != null and (skin.material as ShaderMaterial).shader == BossPaint.SHADER,
			"%s 用同一張頭目圖,也會擺動" % id)
		assert_null(body.get_node_or_null("BossPresence"), "%s 是幻影,沒有氣場" % id)
		assert_false(body.has_meta(&"soft_shadow"), "%s 沿用原本的影子" % id)
		body.queue_free()
		await wait_frames(2)


func test_switch_restores_the_previous_drawing_path() -> void:
	BossPaint.enabled = false
	assert_false(BossPaint.has_profile("mordred"))
	var arena := await _arena()
	var boss := arena.spawn_enemy(&"mordred", Vector2(90, 150)) as EnemyBase
	await wait_frames(3)
	var skin := boss.sprite.get_node_or_null("IllustratedActor") as Node2D
	assert_not_null(skin)
	if skin != null:
		assert_true(skin.use_parent_material, "關掉活畫時回到原本的畫法")
	assert_false(boss.has_meta(&"soft_shadow"))
	assert_null(boss.get_node_or_null("BossPresence"))


func test_presence_is_deterministic_and_does_not_touch_combat() -> void:
	var arena := await _arena()
	var boss := arena.spawn_enemy(&"white_dragon", Vector2(90, 150)) as EnemyBase
	await wait_frames(3)
	var hp_before := boss.hp
	var layer := boss.get_node("BossPresence") as BossPresence
	assert_eq(layer.kind, "frost")
	assert_eq(layer.process_mode, Node.PROCESS_MODE_INHERIT, "暫停時跟著停")
	ControlsConfig.set_reduce_motion(true)
	var stopped := layer.clock
	await wait_frames(4)
	assert_eq(layer.clock, stopped, "「減少動態」時粒子不動")
	ControlsConfig.set_reduce_motion(false)
	await wait_frames(4)
	assert_true(layer.clock > stopped)
	assert_eq(boss.hp, hp_before, "純演出,不影響血量")
	assert_eq(boss.collision_layer, 8, "碰撞照舊")


# --- 去背 ---------------------------------------------------------------------------

func test_avalon_bosses_no_longer_carry_a_hazy_box() -> void:
	var sharp := HdArt.sprite_sheet("bosses_avalon")
	var legacy := StoryArt.texture("bosses_avalon")
	assert_not_null(sharp)
	assert_eq(sharp.get_size(), legacy.get_size() * 2.0, "重新去背後仍剛好 2 倍")
	var image := sharp.get_image()
	if image.is_compressed():
		image.decompress()
	for code: String in ["red_dragon", "white_dragon", "mordred", "scarecrow_captain"]:
		var cell := StoryArt.fine(StoryArt.actor(code, 0)) as AtlasTexture
		var region := Rect2i(cell.region)
		var hazy := 0
		var solid := 0
		for y in range(region.position.y, region.end.y, 3):
			for x in range(region.position.x, region.end.x, 3):
				var alpha := image.get_pixel(x, y).a
				if alpha > 0.9:
					solid += 1
				elif alpha > 0.04:
					hazy += 1
		assert_true(solid > 200, "%s 的身體是實的" % code)
		# 改動前這個比例是 0.44–0.60(整格一層霧);乾淨的去背只剩輪廓邊緣那一圈。
		assert_true(float(hazy) / float(solid) < 0.2, "%s 半透明像素只剩輪廓邊緣(%d / %d)" % [code, hazy, solid])
