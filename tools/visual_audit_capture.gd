extends Node
## Live OpenGL visual audit capture (Dual-AI Protocol Iron Law #3).
## Usage: xvfb-run -a godot --path . --rendering-driver opengl3 res://tools/visual_audit_capture.tscn

const OUT_DIR := "res://docs/validation/dual-ai-foundation/frames"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_run.call_deferred()


func _set_window(sz: Vector2i, notch: bool) -> void:
	get_tree().root.size = sz
	SafeArea.simulate_notch = notch
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame


func _snap(filename: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var img := get_tree().root.get_texture().get_image()
	var full := ProjectSettings.globalize_path(OUT_DIR + "/" + filename)
	var err := img.save_png(full)
	print("CAPTURED ", filename, " (", img.get_width(), "x", img.get_height(), ") err=", err)


func _run() -> void:
	GameState.profile = ProfileState.defaults()
	GameState.profile.journey.seen_stages = ["1-1", "1-2", "1-3"]
	GameState.profile.journey.target_character = "moon_sage"
	GameState.profile.hero_shards = 15
	GameState.equipment = EquipmentInventory.defaults()
	GameState.equipment.coins = 480
	GameState.equipment.gems = 620
	GameState.equipment.shards = 24
	GameState.chapters_cleared = 1

	var store := CommerceMockSaveStore.new()
	store.delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()
	var service := PurchaseService.new(
		store,
		func() -> Dictionary: return {"profile": GameState.profile, "equipment": GameState.equipment},
		func(data: Dictionary) -> void:
			GameState.profile = data.profile
			GameState.equipment = data.equipment
	)

	# 1. Royal Shop — Featured tab (360x640)
	await _set_window(Vector2i(360, 640), false)
	var shop := ShopPanel.new()
	shop.service = service
	add_child(shop)
	await get_tree().process_frame
	await get_tree().process_frame
	await _snap("shop_featured_360x640.png")

	# 2. Royal Shop — Currency & Forge Exchange tab (360x640)
	shop.select_group("currency")
	await get_tree().process_frame
	await get_tree().process_frame
	await _snap("shop_currency_forge_360x640.png")

	shop._scroll.scroll_vertical = 175
	await get_tree().process_frame
	await get_tree().process_frame
	await _snap("shop_forge_cards_360x640.png")

	# 3. Royal Shop — Notched iPhone 15 (390x844)
	shop.select_group("featured")
	await _set_window(Vector2i(390, 844), true)
	shop._layout()
	await _snap("shop_featured_390x844_notch.png")
	shop.queue_free()
	await get_tree().process_frame

	# 4. 6-Character Select (360x640)
	await _set_window(Vector2i(360, 640), false)
	var picker := HeroClassSelect.new()
	picker.mock_allowed = true
	add_child(picker)
	picker.select(&"moon_sage")
	await get_tree().process_frame
	await get_tree().process_frame
	await _snap("class_select_360x640.png")
	picker.queue_free()
	await get_tree().process_frame

	# 5. Failure / Rest screen (360x640)
	var failure := preload("res://ui/screens/failure.tscn").instantiate() as Control
	add_child(failure)
	failure.call("setup", {
		"level_id": &"1-4",
		"level_name": "LEVEL_1_4",
		"chapter": 1,
		"time_sec": 54.0,
		"kills": 14,
		"waves_cleared": 2,
		"waves_total": 3,
		"can_revive": true,
		"revive_cost": 35,
	})
	await get_tree().process_frame
	await get_tree().process_frame
	await _snap("failure_screen_360x640.png")
	failure.queue_free()
	await get_tree().process_frame

	# 6. Live 1-4 Battle Arena + HUD + GuardCoach + CombatReadout (360x640)
	GameState.hero_class = &"knight"
	GameState.reset_run()
	var bg := TextureRect.new()
	bg.texture = StoryArt.world(1, 3)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var hud := preload("res://ui/hud/hud.tscn").instantiate() as Control
	add_child(hud)
	hud.call("show_guard_lesson")
	EventBus.vigor_changed.emit(78, 100)
	EventBus.exp_changed.emit(6, 10)
	EventBus.loyalty_changed.emit(100.0, 100.0)
	EventBus.snacks_changed.emit(42)
	EventBus.companion_guard_state.emit(&"ready", 0.0, 0.0)
	EventBus.player_tactics_changed.emit({
		"hero": &"knight",
		"phase": &"ready",
		"attack_left": 0.0,
		"attack_total": 0.5,
		"roll": &"ready",
		"roll_left": 0.0,
		"roll_active_left": 0.0,
		"focus": 0.0,
		"focus_bonus": 1.0,
		"warning_count": 1,
		"locked_warning_count": 1,
	})
	await get_tree().process_frame
	await get_tree().process_frame
	await _snap("hud_1_4_guard_360x640.png")
	hud.queue_free()
	bg.queue_free()

	store.delete()
	SaveStore.new(CommerceMockSaveStore.ACCOUNT_PATH).delete()
	SafeArea.simulate_notch = false
	get_tree().quit(0)
