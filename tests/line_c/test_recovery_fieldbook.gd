extends TestCase

const REST := preload("res://ui/screens/failure.tscn")
var page: Control
var original_role: StringName

func before_each() -> void:
	original_role = GameState.hero_class

func after_each() -> void:
	GameState.hero_class = original_role
	if is_instance_valid(page):
		page.free()

func open_page(report: Dictionary) -> void:
	page = REST.instantiate()
	add_child(page)
	page.call("setup",report)

func key(code: Key, down: bool, echo: bool = false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	event.echo = echo
	get_viewport().push_input(event,true)

func test_wallet_shortfall_one_use_and_legacy_snapshots() -> void:
	var result := {"level_name":"LEVEL_1_2","waves_cleared":1,"waves_total":4,"revive_used":false,"can_revive":false,"revive_cost":23,"snacks":7}
	var original := result.duplicate(true)
	open_page(result)
	assert_eq(page.find_child("RestLocation",true,false).text,tr("LEVEL_1_2"))
	assert_eq(page.find_child("StoryWaves",true,false).text,tr("UI_RECOVERY_WAVES") % [1,4])
	assert_eq(page.find_child("WalletNow",true,false).text,tr("UI_RECOVERY_POUCH") % 7)
	assert_eq(page.revive_hint.text,tr("UI_RECOVERY_SHORT") % [23,16])
	assert_eq(result,original)
	result.revive_used = true
	page.call("setup",result)
	assert_eq(page.revive_hint.text,tr("UI_RECOVERY_USED_STORY"))
	result.mode = "endless"
	page.call("setup",result)
	assert_eq(page.revive_hint.text,tr("UI_RECOVERY_USED_ENDLESS"))
	assert_false(page.find_child("StoryWaves",true,false).is_visible_in_tree())
	assert_eq(page.retry_button.text,tr("UI_RECOVERY_RETRY_TRIAL"))
	page.call("setup",{"can_revive":true,"revive_cost":23})
	assert_eq(page.revive_hint.text,tr("UI_REVIVE_HINT"))
	page.call("setup",{"revive_cost":23,"snacks":7})
	assert_false(page.revive_hint.visible)

func test_free_retry_has_focus_and_confirm_cannot_carry_over_or_double_spend() -> void:
	open_page({"can_revive":true,"revive_cost":15,"snacks":23})
	await wait_frames(3)
	assert_eq(page.retry_button,get_viewport().gui_get_focus_owner())
	assert_eq(page.revive_hint.text,tr("UI_RECOVERY_AFTER") % 8)
	var revive := watch_signal(page.revive_pressed)
	var retry := watch_signal(page.retry_pressed)
	key(KEY_ENTER,false)
	key(KEY_UP,true)
	key(KEY_UP,false)
	assert_eq(page.revive_button,get_viewport().gui_get_focus_owner())
	key(KEY_ENTER,true)
	key(KEY_DOWN,true)
	key(KEY_DOWN,false)
	key(KEY_ENTER,false)
	assert_eq(revive.count,0)
	assert_eq(retry.count,0)
	key(KEY_UP,true)
	key(KEY_UP,false)
	key(KEY_ENTER,true)
	key(KEY_ENTER,true,true)
	key(KEY_ENTER,false)
	key(KEY_ENTER,false)
	assert_eq(revive.count,1)
	assert_eq(retry.count,0)

func test_long_notes_scroll_without_displacing_actions() -> void:
	open_page({"revive_used":false,"revive_cost":23,"snacks":7})
	page.tip_label.text = tr("STORY_TIP_03").repeat(40)
	await wait_frames(10)
	var scroll := page.find_child("RestNotes",true,false) as ScrollContainer
	var retry: Rect2 = page.retry_button.get_global_rect()
	var title: Rect2 = page.title_button.get_global_rect()
	assert_true(SafeArea.get_safe_rect().encloses(retry))
	assert_true(SafeArea.get_safe_rect().encloses(title))
	assert_true(scroll.get_v_scroll_bar().max_value > scroll.get_v_scroll_bar().page)
	key(KEY_PAGEDOWN,true)
	key(KEY_PAGEDOWN,false)
	await wait_frames(3)
	assert_true(scroll.scroll_vertical > 0)
	assert_eq(page.retry_button.get_global_rect(),retry)
	assert_eq(page.title_button.get_global_rect(),title)
	key(KEY_PAGEUP,true)
	key(KEY_PAGEUP,false)
	assert_eq(scroll.scroll_vertical,0)

func test_merlin_names_the_equipped_class_weapon_and_ultimate() -> void:
	open_page({})
	for role in HeroClasses.IDS:
		GameState.hero_class = role
		var kit := HeroClasses.get_data(role)
		page.call("set_tip",1)
		assert_eq(page.tip_label.text,tr("STORY_TIP_01") if role == &"knight" else tr(kit.tactic))
		page.call("set_tip",3)
		assert_true(tr(kit.ultimate_name) in page.tip_label.text)
		assert_eq(page.tip_label.text,tr("STORY_TIP_03") if role == &"knight" else tr("UI_RECOVERY_ULT_TIP") % tr(kit.ultimate_name))

func test_retry_only_shows_real_story_checkpoint_differences_and_keeps_its_hitbox() -> void:
	var result := {"mode":"story","snacks":12,"revive_used":false,"can_revive":false,"revive_cost":15}
	open_page(result)
	for wallet: int in [12,100000000000005]:
		result.snacks = wallet
		result.retry_snacks = wallet
		page.call("setup",result)
		await wait_frames(4)
		var rect: Rect2 = page.retry_button.get_global_rect()
		assert_eq(page.retry_button.text,tr("UI_RECOVERY_RETRY_ROOM"))
		result.retry_snacks = wallet - 5
		page.call("setup",result)
		await wait_frames(4)
		assert_eq(page.retry_button.text,tr("UI_RECOVERY_RETRY_WALLET") % (wallet - 5))
		assert_eq(page.retry_button.get_global_rect(),rect)
	result.mode = "endless"
	page.call("setup",result)
	assert_eq(page.retry_button.text,tr("UI_RECOVERY_RETRY_TRIAL"))
