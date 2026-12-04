extends TestCase

const HUD_SCENE := preload("res://ui/hud/hud.tscn")
var hud: Control
var sign: MorganaSpellSign

func before_each() -> void:
	hud = HUD_SCENE.instantiate()
	add_child(hud)
	sign = hud.get_node("BossBar/SpellSign")
	EventBus.boss_appeared.emit(&"morgana")
	EventBus.boss_hp_changed.emit(1000, 1000)
	await wait_frames(1)

func after_each() -> void:
	hud.free()
	await wait_frames(1)

func test_events_replace_the_two_spell_captions_in_the_same_frame() -> void:
	var label: Label = sign.get_node("Words")
	var image := sign.get_node("Seal") as TextureRect
	assert_false(sign.visible)
	EventBus.boss_phase_changed.emit(2)
	EventBus.boss_intent_changed.emit(&"morgana", &"clone", 1.2)
	assert_true(sign.is_visible_in_tree())
	assert_eq(label.text, tr("UI_MORGANA_MIRROR_SIGN"))
	var mirror := (image.texture as AtlasTexture).region
	EventBus.boss_phase_changed.emit(3)
	EventBus.boss_intent_changed.emit(&"morgana", &"beam", 1.2)
	assert_eq(label.text, tr("UI_MORGANA_BEAM_SIGN"))
	assert_ne((image.texture as AtlasTexture).region, mirror)
	assert_eq(hud.call("banner_texts").count(tr("UI_BOSS_ANGRY_NAMED") % tr("ENEMY_MORGANA")), 0)
	EventBus.boss_intent_changed.emit(&"morgana", &"", 0.0)
	assert_false(sign.is_visible_in_tree())

func test_caption_fits_beside_the_name_and_above_hp_without_capturing_input() -> void:
	var header: BossBar = hud.get("boss_bar")
	for spell: StringName in [&"clone", &"beam"]:
		EventBus.boss_intent_changed.emit(&"morgana", spell, 0.5)
		var words := sign.get_node("Words") as Label
		assert_true(sign.get_rect().position.x >= header.name_label.get_rect().end.x)
		assert_true(sign.get_rect().end.y <= header.bar.position.y)
		assert_true(sign.get_rect().end.x <= header.size.x)
		assert_true(words.get_minimum_size().x <= words.size.x)
		assert_true(Rect2(Vector2.ZERO, sign.size).encloses(words.get_rect()))
		assert_eq(sign.mouse_filter, Control.MOUSE_FILTER_IGNORE)
		assert_eq(words.mouse_filter, Control.MOUSE_FILTER_IGNORE)
		assert_eq((sign.get_node("Seal") as TextureRect).mouse_filter, Control.MOUSE_FILTER_IGNORE)

func test_downing_reviving_and_swapping_boss_do_not_replay_a_cancelled_cast() -> void:
	EventBus.boss_intent_changed.emit(&"morgana", &"beam", 1.0)
	EventBus.level_failed.emit(&"3-6")
	assert_false(sign.visible)
	hud.call("resume_after_revive")
	assert_true(sign.visible, "The actual cast continues after a same-room revive.")
	EventBus.level_failed.emit(&"3-6")
	EventBus.boss_intent_changed.emit(&"morgana", &"", 0.0)
	hud.call("resume_after_revive")
	assert_false(sign.visible)
	EventBus.boss_intent_changed.emit(&"morgana", &"clone", 0.8)
	EventBus.level_completed.emit(&"3-6")
	assert_false(sign.visible)
	EventBus.level_started.emit(&"1-6")
	EventBus.boss_appeared.emit(&"black_knight")
	EventBus.boss_intent_changed.emit(&"morgana", &"clone", 0.8)
	EventBus.boss_phase_changed.emit(2)
	assert_false(sign.visible)
	assert_true(hud.call("banner_texts").has(tr("UI_BOSS_ANGRY")))

func test_phase_event_alone_does_not_guess_a_spell() -> void:
	EventBus.boss_phase_changed.emit(2)
	assert_false(sign.visible)
	EventBus.boss_intent_changed.emit(&"morgana", &"teleport", 0.7)
	assert_false(sign.visible)
