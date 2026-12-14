extends Node
## Isolated mock shop. Headless validates state only. A desktop display also saves PNGs.

const OUTPUT := "user://forge-ui"
const EXPECTED := {"success": [760, 10], "early": [760, 7], "fail": [800, 1],
	"full": [800, 1], "odds": [800, 1]}


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var capture := DisplayServer.get_name() != "headless"
	var sizes := [Vector2i(360, 640), Vector2i(390, 844)] if capture else [Vector2i.ZERO]
	var count := 0
	if capture:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
		print("PNG directory ", ProjectSettings.globalize_path(OUTPUT))
	for size: Vector2i in sizes:
		if capture:
			get_tree().root.size = size
			SafeArea.simulate_notch = size.y == 844
			for i in 3:
				await get_tree().process_frame
		for locale in ["zh_TW", "en", "ja"]:
			LocaleService.apply_locale(locale, false)
			for state: String in EXPECTED:
				if not await _check_shop(locale, state, size):
					printerr("Forge UI failed ", size, " ", locale, " ", state)
					get_tree().quit(1)
					return
				count += 1
	print("FORGE_UI cases=", count, " png=", capture)
	get_tree().quit(0)


func _check_shop(locale: String, state: String, size: Vector2i) -> bool:
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	GameState.equipment.gems = 800
	GameState.equipment.forge.position = 2 if state == "early" else 9
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	if state == "early":
		for i in 512:
			rng.seed = i
			var initial := rng.state
			if rng.randf() < ForgeExchange.BASE_EPIC_RATE:
				rng.state = initial
				break
	GameState.equipment.forge.rng = str(rng.state)
	var store := CommerceMockSaveStore.new()
	store.delete()
	var shop := ShopPanel.new()
	shop.service = PurchaseService.new(store,
		func() -> Dictionary: return {"profile": GameState.profile, "equipment": GameState.equipment},
		func(data: Dictionary) -> void:
			GameState.profile = data.profile
			GameState.equipment = data.equipment)
	add_child(shop)
	shop.select_group("currency")
	for i in 5:
		await get_tree().process_frame
	if state == "fail":
		store.simulate_crash_during_write = true
	if state == "full":
		GameState.equipment.shards = EquipmentInventory.LIMIT
	if state == "odds":
		shop._toggle_forge_odds()
	else:
		var button := shop.find_child("Forge_forge_chest_1", true, false) as Button
		button.pressed.emit()
	for i in 8:
		await get_tree().process_frame
	if state == "odds":
		var odds := shop.find_child("ForgeOddsButton", true, false).get_parent() as Control
		shop._scroll.scroll_vertical = int(odds.global_position.y - shop._scroll.global_position.y) - 2
	for i in 5:
		await get_tree().process_frame
	var wallet := [GameState.equipment.gems, ForgeExchange.pulls_to_pity(GameState.equipment)]
	var ok: bool = wallet == EXPECTED[state]
	if state == "success" or state == "early":
		ok = ok and shop._last_forge_reveal.get("epic_hits", 0) == 1
		ok = ok and _has_text(shop, tr("UI_FORGE_REVEAL_PITY")) == (state == "success")
	elif state == "odds":
		ok = ok and _has_text(shop, tr("UI_FORGE_ODDS_BODY") % 1)
	else:
		var key := "UI_FORGE_SAVE_FAILED" if state == "fail" else "UI_FORGE_WALLET_FULL"
		ok = ok and shop._feedback.text == tr(key)
	if size != Vector2i.ZERO:
		await RenderingServer.frame_post_draw
		var image := get_tree().root.get_texture().get_image()
		var path := "%s/%d_%s_%s.png" % [OUTPUT, size.x, locale, state]
		ok = ok and image.get_size() == size and image.save_png(path) == OK
	shop.queue_free()
	await get_tree().process_frame
	store.delete()
	return ok


func _has_text(shop: ShopPanel, copy: String) -> bool:
	for label: Label in shop.find_children("*", "Label", true, false):
		if label.text == copy and label.is_visible_in_tree():
			return true
	return false
