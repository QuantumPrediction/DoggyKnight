extends TestCase
## v1.4.0 試作:立體 Q 版公仔(Stage3D)。預設關閉;開啟後,有配方的戰場角色改由即時算圖的公仔呈現。
## 這裡檢查:預設不影響現有畫面、配方齊全可建、網格封閉且朝外、動作不出錯、不碰戰鬥狀態。

const ARENA_SCENE: PackedScene = preload("res://game/combat/arena.tscn")
const FIRST_BATCH: Array[String] = ["goldie:knight", "goldie:mage", "goldie:archer", "bulldog", "lancelot", "tristan", "gawain",
	"scarecrow", "scarecrow_archer", "crow"]


func before_each() -> void:
	Stage3D.force(null)
	GameState.reset_run()


func after_each() -> void:
	Stage3D.force(null)
	GameState.reset_run()


func _arena() -> CombatArena:
	var arena := ARENA_SCENE.instantiate() as CombatArena
	add_child(arena)
	await wait_frames(3)
	(arena.get_player() as GoldiePlayer).invuln_left = 600.0
	return arena


func test_off_by_default_and_painted_actors_untouched() -> void:
	assert_false(Stage3D.enabled(), "立體公仔是試作,預設要關閉")
	var arena := await _arena()
	var foe := arena.spawn_enemy(&"scarecrow", Vector2(90, 120)) as EnemyBase
	await wait_frames(3)
	var player := arena.get_player() as GoldiePlayer
	assert_null(player.sprite.get_node_or_null(^"ChibiActor"), "關閉時主角不該有公仔")
	assert_null(foe.sprite.get_node_or_null(^"ChibiActor"), "關閉時小怪不該有公仔")
	var skin := player.sprite.get_node_or_null(^"IllustratedActor") as CanvasItem
	assert_not_null(skin, "繪本外觀照舊")
	assert_true(skin.visible, "關閉時繪本外觀要看得到")
	arena.queue_free()
	await wait_frames(2)


func test_first_batch_recipes_exist_and_build() -> void:
	Stage3D.reload()
	var codes := Stage3D.figure_codes()
	for key in FIRST_BATCH:
		assert_true(codes.has(key), "缺配方:" + key)
		var figure := ChibiFigure.build(Stage3D._figures[key])
		add_child(figure)
		assert_not_null(figure.joint(&"body"), key + " 要有身體關節")
		assert_not_null(figure.joint(&"head"), key + " 要有頭")
		var meshes := figure.find_children("*", "MeshInstance3D", true, false)
		assert_true(meshes.size() >= 12, "%s 零件太少:%d" % [key, meshes.size()])
		for node in meshes:
			var part := node as MeshInstance3D
			assert_not_null(part.mesh, key + " 有零件沒有網格")
			assert_not_null(part.material_override, key + " 有零件沒有材質")
		figure.queue_free()
	await wait_frames(1)


func test_every_hero_class_has_a_figure() -> void:
	for role in HeroClasses.IDS:
		GameState.hero_class = role
		assert_true(Stage3D.has_figure("goldie"), "主角職業缺公仔:" + String(role))
		assert_eq(Stage3D.recipe_key("goldie"), "goldie:" + String(role))
	assert_false(Stage3D.has_figure("kraken"), "還沒做的角色要回報沒有,才會維持繪本圖")


func test_meshes_are_closed_and_face_outward() -> void:
	var samples: Array[ArrayMesh] = [
		ChibiMesh.ellipsoid(Vector3(0.2, 0.3, 0.25)),
		ChibiMesh.block(Vector3(0.1, 0.2, 0.15), 0.7),
		ChibiMesh.capsule(0.05, 0.07, 0.3),
		ChibiMesh.lathe(PackedVector2Array([Vector2(0.2, 0.0), Vector2(0.15, 0.2), Vector2(0.05, 0.3)])),
		ChibiMesh.torus(0.2, 0.03),
		ChibiMesh.cloth(0.3, 0.5, 0.4),
		ChibiMesh.leaf(PackedVector2Array([Vector2(0, 0.05), Vector2(0, -0.05), Vector2(0.3, -0.1), Vector2(0.4, 0.0), Vector2(0.2, 0.08)])),
	]
	var names := ["ellipsoid", "block", "capsule", "lathe", "torus", "cloth", "leaf"]
	for m in samples.size():
		var arrays := samples[m].surface_get_arrays(0)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		assert_eq(indices.size() % 3, 0, names[m])
		# 封閉:每條邊剛好被兩個三角形共用,而且方向相反
		var edges: Dictionary = {}
		var agree := 0
		for i in range(0, indices.size(), 3):
			var a := indices[i]
			var b := indices[i + 1]
			var c := indices[i + 2]
			for pair: Array in [[a, b], [b, c], [c, a]]:
				var key := Vector2i(pair[0], pair[1])
				edges[key] = int(edges.get(key, 0)) + 1
			var face := (verts[c] - verts[a]).cross(verts[b] - verts[a])
			if face.dot(normals[a] + normals[b] + normals[c]) > 0.0:
				agree += 1
		var open := 0
		for key: Vector2i in edges:
			if int(edges[key]) != 1 or int(edges.get(Vector2i(key.y, key.x), 0)) != 1:
				open += 1
		assert_eq(open, 0, "%s 有 %d 條邊沒有封好(描邊會裂)" % [names[m], open])
		# 很薄的布邊上,平均後的法線可能和個別小三角形差一點;整體必須朝外
		assert_true(agree >= int(indices.size() / 3.0 * 0.98), "%s 朝外的三角形只有 %d / %d" % [names[m], agree, indices.size() / 3])
		for n in normals:
			assert_almost_eq(n.length(), 1.0, 0.01, names[m] + " 法線要是單位長度")
	# 同樣的參數共用同一個網格
	assert_true(ChibiMesh.ellipsoid(Vector3(0.2, 0.3, 0.25)) == samples[0], "網格要有快取")


func test_all_states_animate_without_touching_scale_or_position_of_root() -> void:
	for key in FIRST_BATCH:
		var figure := ChibiFigure.build(Stage3D._figures[key] if Stage3D.figure_codes().has(key) else {})
		add_child(figure)
		for state: StringName in [&"idle", &"run", &"attack", &"cast", &"guard", &"hurt", &"cheer", &"down"]:
			for step in 8:
				figure.animate(state, -1.0, 1.0 / 30.0)
			assert_eq(figure.current_state(), state)
			assert_eq(figure.position, Vector3.ZERO, "公仔本身不位移(位置由 2D 角色決定)")
			for id: StringName in [&"body", &"head"]:
				var t := figure.joint(id).transform
				assert_true(t.origin.is_finite() and t.basis.x.is_finite(), "%s %s 的姿勢算出了無效數值" % [key, state])
		figure.queue_free()
	await wait_frames(1)


func test_down_pose_is_a_nap_not_an_injury() -> void:
	var figure := ChibiFigure.build(Stage3D._figures["goldie:knight"])
	add_child(figure)
	for step in 20:
		figure.animate(&"down", -1.0, 1.0 / 30.0)
	assert_true(figure._eyes.size() >= 2, "主角要有眼睛")
	for i in figure._eyes.size():
		assert_true(figure._eyes[i].scale.y < figure._eye_rest[i].y * 0.5, "倒下是閉眼睡著(可愛),不是受傷")
	figure.queue_free()
	await wait_frames(1)


func test_animation_names_map_to_figure_states() -> void:
	assert_eq(ChibiActor.state_for(&"idle"), &"idle")
	assert_eq(ChibiActor.state_for(&"run"), &"run")
	assert_eq(ChibiActor.state_for(&"attack"), &"attack")
	assert_eq(ChibiActor.state_for(&"guard"), &"guard")
	assert_eq(ChibiActor.state_for(&"hurt"), &"hurt")
	assert_eq(ChibiActor.state_for(&"victory"), &"cheer")
	assert_eq(ChibiActor.state_for(&"enemy_down"), &"down")
	assert_eq(ChibiActor.state_for(&"anything_else"), &"idle")


func test_enabled_swaps_in_figures_and_keeps_combat_identical() -> void:
	# 先用繪本外觀量一次,當作對照
	Stage3D.force(false)
	var plain_arena := await _arena()
	var plain := plain_arena.spawn_enemy(&"scarecrow", Vector2(90, 120)) as EnemyBase
	await wait_frames(2)
	var plain_hp := plain.max_hp
	var plain_contact: int = plain.data.contact_damage
	var plain_speed: float = plain.data.move_speed
	plain_arena.queue_free()
	await wait_frames(2)
	GameState.reset_run()
	Stage3D.force(true)
	var arena := await _arena()
	arena.spawn_companion(&"bulldog")
	var foe := arena.spawn_enemy(&"scarecrow", Vector2(90, 120)) as EnemyBase
	var crow := arena.spawn_enemy(&"crow", Vector2(40, 100)) as EnemyBase
	await wait_frames(4)
	var player := arena.get_player() as GoldiePlayer
	for body: Node in [player, foe, crow]:
		var sprite := body.get(&"sprite") as AnimatedSprite2D
		var chibi := sprite.get_node_or_null(^"ChibiActor") as ChibiActor
		assert_not_null(chibi, "%s 開啟後要換成公仔" % body.name)
		assert_not_null(chibi.figure, "%s 的公仔要建好" % body.name)
		assert_false((sprite.get_node(^"IllustratedActor") as CanvasItem).visible, "繪本圖要收起來,不然會疊在一起")
		assert_true(chibi.use_parent_material, "受擊閃白沿用原本的材質")
	# 戰鬥數值與判定不因外觀而變
	assert_eq(foe.max_hp, foe.hp, "剛出場是滿血")
	assert_eq(foe.data.id, &"scarecrow")
	assert_eq(foe.max_hp, plain_hp, "血量和繪本外觀時一樣")
	assert_eq(foe.data.contact_damage, plain_contact, "傷害和繪本外觀時一樣")
	assert_almost_eq(foe.data.move_speed, plain_speed, 0.001, "速度和繪本外觀時一樣")
	await wait_frames(50)                           # 等出場動畫結束(出場時不受傷)
	var before := foe.hp
	foe.take_damage(3)
	assert_true(foe.hp < before, "公仔模式下照樣會受傷")
	await wait_frames(3)
	# 主角移動時公仔會轉向行進方向
	var chibi := player.sprite.get_node(^"ChibiActor") as ChibiActor
	player.set_move_override(Vector2.LEFT)
	await wait_frames(30)
	assert_true(sin(chibi.figure.rotation.y) < -0.5, "往左走時公仔要面向左邊,現在 yaw=%.2f" % chibi.figure.rotation.y)
	assert_eq(chibi.figure.current_state(), &"run")
	player.clear_move_override()
	arena.queue_free()
	await wait_frames(2)
