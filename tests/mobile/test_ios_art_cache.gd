extends TestCase


func test_hd_scenes_preserve_visible_textures_and_free_old_pages() -> void:
	var visible := TextureRect.new()
	visible.texture = StoryArt.world(1, 0)
	var first: WeakRef = weakref((visible.texture as AtlasTexture).atlas)
	var second: WeakRef = weakref((StoryArt.world(1, 1) as AtlasTexture).atlas)
	assert_eq(HdArt.arena("sword_stone"), first.get_ref())
	var third: WeakRef = weakref(StoryArt.world(1, 2))
	await wait_frames(2)
	assert_null(second.get_ref(), "The least recently viewed arena must be released")
	var fourth: WeakRef = weakref(StoryArt.world(1, 3))
	assert_not_null(first.get_ref(), "An active TextureRect still owns its arena")
	assert_eq((visible.texture as AtlasTexture).atlas, first.get_ref())
	visible.free()
	await wait_frames(2)
	assert_null(first.get_ref(), "The last screen released its evicted arena")
	assert_not_null(third.get_ref())
	assert_not_null(fourth.get_ref())


func test_story_and_arena_recent_pages_are_independent() -> void:
	var first: WeakRef = weakref(StoryArt.story("prologue_1"))
	var second: WeakRef = weakref(StoryArt.story("prologue_2"))
	StoryArt.story("prologue_1")
	var third: WeakRef = weakref(StoryArt.story("prologue_3"))
	StoryArt.world(2, 0)
	StoryArt.world(2, 1)
	assert_null(HdArt.story("unknown_panel"))
	await wait_frames(2)
	assert_null(second.get_ref(), "Story pages must be evicted in last-viewed order")
	assert_not_null(first.get_ref())
	assert_not_null(third.get_ref())
