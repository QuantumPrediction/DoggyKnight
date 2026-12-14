extends Node
## Run only in a fresh XDG_DATA_HOME. Same fixture for the base and PR trees.
var output := OS.get_environment("FIRST_OUT")
var before := OS.get_environment("OFFER_BASE") == "1"
var failures := 0
var shots := 0
var shop: ShopPanel
var book: JourneyPanel

func _ready() -> void:
	_run.call_deferred()

func _check(value: bool, message: String) -> void:
	if not value:
		failures += 1
		print("OFFER_FAIL ", message)

func _settle() -> void:
	for i in 8:
		await get_tree().process_frame

func _snap(tag: String, panel: Control, scroll: ScrollContainer = null) -> void:
	await _settle()
	var safe := SafeArea.get_safe_rect().grow(0.51)
	var box := panel.get_global_rect()
	_check(safe.encloses(box), tag + " panel " + str(box))
	if scroll != null:
		var contents := scroll.get_child(0) as Control
		_check(contents.size.x <= scroll.size.x + 0.5, tag + " too wide")
		_check(scroll.size.y > 40, tag + " no reading room")
		for button: Button in contents.find_children("*", "Button", true, false):
			if not button.is_visible_in_tree():
				continue
			_check(button.size.y >= 24, tag + " target " + button.name)
			if before:
				continue
			for child: Label in button.find_children("*", "Label", true, false):
				_check(button.get_global_rect().grow(1).encloses(child.get_global_rect()), tag + " text " + child.text)
		if not before:
			var key := str({"terms": "ConfirmBlessing", "confirm": "ConfirmGold", "pass": "UnlockGoldenPassButton", "earned": "FreePath", "bundle": "RosterValue", "starter": "PackContents", "duplicate": "PackContents", "fund": "FundValue"}.get(tag, ""))
			if not key.is_empty():
				var terms := contents.find_child(key, true, false) as Control
				_check(terms != null and scroll.get_global_rect().grow(1).encloses(terms.get_global_rect()), tag + " first screen " + key + " " + str(terms.get_global_rect() if terms != null else Rect2()))
		print("VIEW ", tag, " ", scroll.size, " scroll_y=", scroll.scroll_vertical)
	if not output.is_empty():
		RenderingServer.force_draw(false, 0)
		var image := get_viewport().get_texture().get_image()
		_check(image.save_png(output.path_join(tag + ".png")) == OK, tag + " save")
	shots += 1

func _press(root: Control, tag: String) -> void:
	var b := root.find_child(tag, true, false) as Button
	_check(b != null and not b.disabled, tag)
	if b != null and not b.disabled:
		b.pressed.emit()

func _new_shop(mock: bool) -> void:
	var store := CommerceMockSaveStore.new() if mock else SaveStore.new("user://offers-normal.json")
	shop = ShopPanel.new()
	shop.service = PurchaseService.new(store, func() -> Dictionary:
		return {"profile": GameState.profile, "equipment": GameState.equipment},
		func(saved: Dictionary) -> void:
			GameState.profile = saved.profile
			GameState.equipment = saved.equipment)
	shop.monthly_path = "user://offer-month.cfg"
	shop.monthly_day_override = "2026-12-14"
	add_child(shop)

func _run() -> void:
	RenderingServer.render_loop_enabled = false
	var small := OS.get_environment("PRACTICE_SIZE") == "360x640"
	get_window().size = Vector2i(360, 640) if small else Vector2i(390, 844)
	await _settle()
	SafeArea.simulate_notch = not small
	LocaleService.apply_locale(OS.get_environment("FIRST_LANG"), false)
	GameState.profile = ProfileState.defaults()
	GameState.equipment = EquipmentInventory.defaults()
	GameState.equipment.gems = 360
	GameState.profile.journey.seen_stages.assign(["1-1", "1-3", "1-6"])
	GameState.sound_on = false
	var intro := StarterInvitation.new()
	add_child(intro)
	await _snap("invite", intro._panel)
	intro.queue_free()
	await _settle()
	_new_shop(false)
	if not before:
		shop.show_product("starter_pack")
		await _snap("preview", shop._panel, shop._scroll)
		_check(shop.find_child("ReviewPurchase", true, false).disabled, "live purchase")
	shop.queue_free()
	await _settle()
	_new_shop(true)
	shop.show_product("starter_pack")
	await _snap("starter", shop._panel, shop._scroll)
	if not before:
		GameState.equipment.owned["leaf_compass"] = 3
		shop.show_product("starter_pack")
		await _snap("duplicate", shop._panel, shop._scroll)
		shop.show_product("hero_moon_sage")
		_check(shop.find_child("FreePath", true, false) != null, "missing free hero route")
		await _snap("earned", shop._panel, shop._scroll)
	GameState.profile.ownership.earned.assign(["moon_sage", "forest_ranger"])
	EntitlementResolver.reconcile(GameState.profile, {"status": "verified", "entitlements": {"growth_fund_owned": true}})
	shop.show_product("all_heroes")
	await _snap("bundle", shop._panel, shop._scroll)
	if not before:
		_check(shop.find_child("ReviewPurchase", true, false).disabled, "bundle still promoted")
	EntitlementResolver.reconcile(GameState.profile, {"status": "verified", "entitlements": {}})
	shop.show_product("growth_fund")
	await _snap("fund", shop._panel, shop._scroll)
	shop.select_group("growth")
	await _settle()
	var monthly := shop.find_child("MonthlyBlessingCard", true, false) as Button
	shop._scroll.ensure_control_visible(monthly)
	await _snap("growth", shop._panel, shop._scroll)
	if not before:
		_press(shop, "MonthlyBlessingCard")
		await _snap("terms", shop._panel, shop._scroll)
		_check(GameState.equipment.gems == 360, "billed at review")
		_press(shop, "ConfirmBlessing")
		_check(GameState.equipment.gems == 60, "monthly activation")
		shop.select_group("featured")
		await _snap("ready", shop._panel, shop._scroll)
		_press(shop, "MonthlyBlessingCard")
		_check(GameState.equipment.gems == 110, "today's claim")
		shop.select_group("growth")
		await _settle()
		shop._scroll.ensure_control_visible(shop.find_child("MonthlyBlessingCard", true, false))
		await _snap("claimed", shop._panel, shop._scroll)
	shop.queue_free()
	await _settle()
	GameState.equipment.gems = 360
	book = JourneyPanel.new()
	book.active_tab = "pass"
	book.pass_state_path = "user://offer-pass.cfg"
	KnightPass.grant_xp(KnightPass.XP_PER_TIER * 20, book.pass_state_path)
	add_child(book)
	await _snap("pass", book._panel, book._scroll)
	if not before:
		_press(book, "UnlockGoldenPassButton")
		await _snap("confirm", book._panel, book._scroll)
		_press(book, "ConfirmGold")
		await _snap("unlocked", book._panel, book._scroll)
		_check(GameState.equipment.gems == 80, "pass cost")
	book.queue_free()
	await _settle()
	print("OFFERS ", TranslationServer.get_locale(), " ", get_window().size, " shots=", shots, " failed=", failures)
	get_tree().quit(0 if failures == 0 else 1)
