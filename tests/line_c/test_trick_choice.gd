extends TestCase
## 把戲選擇介面(C9):聽 trick_offered,點卡片發 trick_chosen 並隱藏。

const SCENE := preload("res://ui/trick_choice/trick_choice.tscn")

var ui: Control


func before_each() -> void:
	ui = SCENE.instantiate() as Control
	add_child(ui)
	await wait_frames(1)


func after_each() -> void:
	ui.queue_free()
	SafeArea.simulate_notch = false
	await wait_frames(1)


func _options(ids: Array[String]) -> Array:
	var out: Array = []
	for id in ids:
		var t := TrickData.new()
		t.id = StringName(id)
		t.display_name = "TRICK_%s_NAME" % id.to_upper()
		t.description = "TRICK_%s_DESC" % id.to_upper()
		out.append(t)     # icon 留空:介面會用 assets/icons/tricks/<id>.png
	return out


func test_root_contract() -> void:
	assert_eq(ui.process_mode, Node.PROCESS_MODE_ALWAYS)
	assert_eq(ui.anchor_right, 1.0)
	assert_eq(ui.anchor_bottom, 1.0)
	assert_eq(ui.mouse_filter, Control.MOUSE_FILTER_IGNORE, "根節點不攔觸控(隱藏時不擋 A 線搖桿)")
	assert_false(ui.visible, "一開始隱藏")


func test_shows_three_cards_with_names_and_icons() -> void:
	EventBus.trick_offered.emit(_options(["sit", "spin", "bark"]))
	assert_true(ui.visible)
	var cards: Array = ui.get("cards")
	assert_eq(cards.size(), 3)
	var first: Button = cards[0]
	assert_eq((first.get_node("Name") as Label).text, tr("TRICK_SIT_NAME"))
	assert_eq((first.get_node("Description") as Label).text, tr("TRICK_SIT_DESC"))
	var icon: TextureRect = null
	for c in first.get_children():
		if c is TextureRect:
			icon = c
	assert_not_null(icon, "卡片有圖示")
	if icon != null:
		assert_not_null(icon.texture, "沒有 icon 時改用 assets/icons/tricks/sit.png")


func test_tapping_a_card_emits_trick_chosen_and_hides() -> void:
	var chosen := watch_signal(EventBus.trick_chosen)
	EventBus.trick_offered.emit(_options(["wag", "fetch", "shake"]))
	var cards: Array = ui.get("cards")
	(cards[1] as Button).pressed.emit()
	assert_eq(chosen.count, 0, "剛出現時的誤觸不算")
	await get_tree().create_timer(0.45).timeout
	(cards[1] as Button).pressed.emit()
	assert_eq(chosen.count, 1)
	assert_eq(chosen.last_args()[0], &"fetch", "發出被點的把戲 id")
	assert_false(ui.visible, "選完就隱藏")
	(cards[2] as Button).pressed.emit()
	assert_eq(chosen.count, 1, "隱藏後不再發出")


func test_choose_directly() -> void:
	var chosen := watch_signal(EventBus.trick_chosen)
	EventBus.trick_offered.emit(_options(["sit", "wag", "spin"]))
	ui.call("choose", 2)
	assert_eq(chosen.last_args()[0], &"spin")


func test_cards_fit_inside_the_safe_area() -> void:
	for notch in [false, true]:
		SafeArea.simulate_notch = notch
		EventBus.trick_offered.emit(_options(["sit", "fetch", "spin"]))
		var safe := SafeArea.get_safe_rect()
		var prev_bottom := -INF
		for card: Button in ui.get("cards"):
			var r := Rect2(card.position, card.size)
			assert_true(safe.encloses(r), "卡片 %s 在安全區 %s 內" % [r, safe])
			assert_true(card.size.y >= 24.0 and card.size.x >= 24.0)
			assert_true(r.position.y - prev_bottom >= 4.0, "卡片之間至少 4 像素")
			prev_bottom = r.end.y
		ui.call("choose", 0)

func test_painted_badges_do_not_cover_the_skill_description() -> void:
	ui.call("show_options", [load("res://data/tricks/fetch.tres"), load("res://data/tricks/lion_roar.tres"), load("res://data/tricks/tornado_tail.tres")])
	await wait_frames(3)
	for card: Button in ui.get("cards"):
		var badge := card.get_node("Badge") as Control
		var description := card.get_node("Description") as Control
		assert_true(badge.position.y + badge.size.y * 1.12 <= description.position.y, "even the pulsing badge stays above description")


func test_shake_ranks_show_the_actual_landed_hit_interval_and_capped_boon() -> void:
	var saved := GameState.active_tricks.duplicate()
	var prog := RunProgression.new()
	ui.set("progression", prog)
	var trick := TrickDeck.load_trick(&"shake")
	var attack := ShakeAbility.new(null, load("res://data/player/ability_tuning.tres"))
	for example: Array in [[0, 0, 1], [1, 0, 2], [2, 0, 3], [0, 1, 2], [1, 1, 3], [2, 1, 3]]:
		GameState.active_tricks.clear()
		for i in int(example[0]):
			GameState.active_tricks.append(&"shake")
		prog.bonus_trick_levels = example[1]
		ui.call("show_options", [trick])
		var card: Button = ui.get("cards")[0]
		var body := (card.get_node("Description") as Label).text
		var target: int = example[2]
		var before: int = example[0]
		var interval: int = [4, 3, 2][target - 1]
		var frequency := tr("UI_SHAKE_FIRST") % interval if before == 0 else tr("UI_SHAKE_RANK") % [[4, 3, 2][before - 1], interval]
		assert_eq(body, frequency + "\n" + tr("UI_SHAKE_DAMAGE") % "2")
		assert_eq((card.get_node("Badge/Text") as Label).text, tr("UI_TRICK_NEW") if target == 1 else tr("UI_TRICK_LEVEL") % target)
		prog.apply_trick(trick)
		assert_eq(GameState.active_tricks.count(&"shake"), target)
		attack.reset()
		attack.stacks = target
		for hit in range(1, interval * 2 + 1):
			assert_eq(attack.on_swing_landed(), 2.0 if hit % interval == 0 else 1.0)
	ui.set("progression", null)
	prog.free()
	GameState.active_tricks.assign(saved)


func test_both_partner_hints_fit_on_each_card_above_the_next_touch_target() -> void:
	var saved := GameState.active_tricks.duplicate()
	GameState.active_tricks.assign(AttackTechniques.IDS)
	for notch in [false, true]:
		SafeArea.simulate_notch = notch
		var options: Array[TrickData] = []
		for id in AttackTechniques.IDS:
			options.append(TrickDeck.load_trick(id))
		ui.call("show_options", options)
		await wait_frames(4)
		var bottom := -INF
		for card: Button in ui.get("cards"):
			var body := card.get_node("Description") as Label
			assert_eq(body.get_line_count(), 3, body.text)
			assert_eq(body.get_visible_line_count(), 3, body.text)
			assert_true(body.position.y + body.get_minimum_size().y + 3 <= card.size.y, "each final line clears the painted lower edge")
			assert_true(SafeArea.get_safe_rect().encloses(Rect2(card.position, card.size)))
			assert_true(card.position.y >= bottom + 4)
			bottom = card.position.y + card.size.y
	GameState.active_tricks.assign(saved)
