extends TestCase

const JOURNAL := preload("res://ui/illustrated/chapter_journal.tscn")
var journal: ChapterJournal

func before_each() -> void:
	journal = JOURNAL.instantiate()
	add_child(journal)

func after_each() -> void:
	journal.free()
	await wait_frames(1)

func test_all_thirty_six_pages_match_their_actual_foes_and_landscapes() -> void:
	for chapter in range(1, 7):
		var data := load(FlowMain.CHAPTER_PATH % chapter) as ChapterData
		journal.select_chapter(chapter)
		assert_eq(journal._caption.text, tr(data.display_name))
		for index in data.level_count():
			var room := data.get_level(index)
			journal.select_level(index)
			var expected := PackedStringArray()
			var expected_art: Array[Texture2D] = []
			var ids: Array[StringName] = []
			for spawn: SpawnEntry in room.waves[0].spawns:
				if spawn.count <= 0 or ids.has(spawn.enemy_id):
					continue
				ids.append(spawn.enemy_id)
				var actor := load("res://data/enemies/%s.tres" % spawn.enemy_id) as EnemyData
				expected.append(tr(actor.display_name))
				var figure := StoryArt.actor(String(spawn.enemy_id).trim_suffix("_elite"))
				assert_not_null(figure, String(spawn.enemy_id))
				expected_art.append(figure)
			assert_eq(journal._enemy_names.text, "\n".join(expected), String(room.display_name))
			assert_eq(journal._figures.get_child_count(), expected_art.size())
			for i in expected_art.size():
				var texture: AtlasTexture = journal._figures.get_child(i).texture
				assert_eq(texture.atlas, (expected_art[i] as AtlasTexture).atlas)
				assert_true((expected_art[i] as AtlasTexture).region.encloses(texture.region))
				# Trimming a neighbouring sprite must preserve the original actor footprint.
				assert_eq(texture.get_size(), expected_art[i].get_size())
				if ids.size() > 2:
					assert_eq(journal._figures.get_child(i).get_node("PortraitCaption").text.replace("\n", ""), expected[i])
			var world := StoryArt.world(chapter, index) as AtlasTexture
			assert_eq(journal._place.text, tr(room.display_name))
			assert_eq(journal._locations.texture, world)
			assert_eq(journal._locations.stretch_mode, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
			assert_eq(journal._level_buttons[index].accessibility_name, tr(room.display_name))
			for i in journal._level_buttons.size():
				assert_eq(journal._level_buttons[i].button_pressed, i == index)
			var tile := journal._level_buttons[index].icon as AtlasTexture
			assert_eq(tile.atlas, world.atlas)
			assert_true(world.region.encloses(tile.region), "thumbnail comes from this room")

func test_chapter_seals_are_six_unique_cells_inside_a_single_atlas() -> void:
	var cells: Array[Rect2] = []
	for i in range(1, 7):
		journal.select_chapter(i)
		var seal := journal._seal.texture as AtlasTexture
		assert_eq(seal.region.size, Vector2(192, 192))
		assert_false(cells.has(seal.region))
		assert_true(Rect2(Vector2.ZERO, seal.atlas.get_size()).encloses(seal.region))
		cells.append(seal.region)
