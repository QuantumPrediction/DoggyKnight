extends TestCase
## HUD 打磨(CP4、CP10):頭目血條、連擊數、標題卡、過關慶祝、必殺技切入、等級彈出、心跳與殘影。

const HUD_SCENE := preload("res://ui/hud/hud.tscn")

var hud: Control


func before_each() -> void:
	hud = HUD_SCENE.instantiate() as Control
	add_child(hud)
	await wait_frames(1)


func after_each() -> void:
	hud.queue_free()
	await wait_frames(1)


func test_boss_bar_follows_boss_hp_and_phase() -> void:
	var bar: BossBar = hud.get("boss_bar")
	assert_false(bar.visible, "頭目出場前不顯示")
	EventBus.boss_hp_changed.emit(700, 700)
	assert_true(bar.visible and bar.is_shown(), "boss_hp_changed 後出現")
	assert_eq(bar.name_label.text, tr("ENEMY_BLACK_KNIGHT"))
	EventBus.boss_hp_changed.emit(350, 700)
	assert_almost_eq(bar.bar.ratio(), 0.5)
	var phase1_color := bar.bar.fill_color
	EventBus.boss_phase_changed.emit(2)
	assert_ne(bar.bar.fill_color, phase1_color, "第二階段變色")
	assert_eq(bar.phase, 2)
	EventBus.level_started.emit(&"1-1")
	assert_false(bar.visible, "新的一關重設")


func test_combo_counter_shows_from_two_and_hides_on_break() -> void:
	var combo: ComboCounter = hud.get("combo")
	EventBus.combo_changed.emit(1)
	assert_false(combo.visible, "1 連擊不顯示")
	EventBus.combo_changed.emit(2)
	assert_true(combo.visible)
	assert_eq(combo.number_label.text, "2")
	for c in range(3, 12):
		EventBus.combo_changed.emit(c)
	assert_eq(combo.number_label.text, "11")
	EventBus.combo_changed.emit(0)
	await get_tree().create_timer(0.5).timeout
	assert_false(combo.visible, "連擊中斷後淡出")


func test_title_card_plays_on_level_started_and_ends_in_time() -> void:
	var card: TitleCard = hud.get("title_card")
	EventBus.level_started.emit(&"1-2")
	assert_true(card.visible and card.is_playing(), "level_started 時顯示標題卡")
	# 關卡編號移到章節那一行(小字),大字只放名稱,免得比畫面寬(整合修正)。
	assert_eq(card.name_label.text, tr("LEVEL_1_2").split(" ", false, 1)[1])
	assert_eq(card.chapter_label.text, "%s  %s" % [tr("CHAPTER_1"), "1-2"])
	for id in ["1-1", "1-2", "1-3", "1-4", "1-5", "1-6"]:
		EventBus.level_started.emit(StringName(id))
		var safe := SafeArea.get_safe_rect()
		assert_true(card.name_label.position.x >= safe.position.x and card.name_label.position.x + card.name_label.size.x <= safe.end.x,
				"%s 的關卡名稱不超出畫面" % id)
	EventBus.level_started.emit(&"1-2")
	var limit := (load("res://ui/hud/hud_config.tres") as HudConfig).title_card_time + 0.2
	await get_tree().create_timer(limit).timeout
	assert_false(card.visible, "B 線開始第一波時(約 1.6 秒)標題卡已經收起")


func test_final_wave_is_announced() -> void:
	EventBus.wave_started.emit(3, 3)
	var texts: PackedStringArray = hud.call("banner_texts")
	assert_true(texts.has(tr("UI_WAVE_FINAL")), "最後一波有特別提示:%s" % [texts])


func test_celebration_and_cut_in() -> void:
	EventBus.ultimate_used.emit()
	var cut: CutIn = hud.get("cut_in")
	assert_true(cut.is_playing(), "必殺技切入畫面")
	await get_tree().create_timer(0.8).timeout
	assert_false(cut.visible, "約 0.6 秒後消失")
	EventBus.level_completed.emit(&"1-1")
	assert_true(hud.call("is_celebrating"), "過關慶祝橫幅")
	var flag := hud.get("celebration") as TextureRect
	assert_eq(flag.texture.resource_path, "res://assets/illustrated/campaign/victory_standard.webp")
	assert_true(SafeArea.get_safe_rect().encloses(flag.get_rect()))
	assert_true(Rect2(Vector2.ZERO, flag.size).encloses((hud.get("celebration_label") as Label).get_rect()))
	for child in hud.get_children():
		assert_false(child is CPUParticles2D, "舞台結算不噴彩紙")
	EventBus.level_started.emit(&"1-2")
	assert_false(hud.call("is_celebrating"))
	EventBus.level_completed.emit(&"1-2")
	assert_true(hud.call("is_celebrating"), "上一關的淡出不能關掉新旗幟")


func test_wallet_keeps_ink_and_pulse_inside_its_frame() -> void:
	var plate: Control = hud.get("_plate")
	var label: Label = hud.get("snack_label")
	var icon: Control = hud.get("snack_icon")
	for safe: Rect2 in [Rect2(0, 0, 180, 320), Rect2(0, 24, 180, 356)]:
		for total: int in [1, 99, 112, 9999, 1234567]:
			hud.call("set_snacks", total - 1, false)
			hud.call("set_snacks", total, true)
			hud.call("apply_layout", safe, safe)
			var pulse := hud.get("_snack_tween") as Tween
			pulse.pause()
			pulse.custom_step(0.07)
			assert_eq(label.text, str(total))
			assert_eq(label.scale, Vector2.ONE)
			var inside := plate.get_rect().grow(-2.0)
			assert_true(inside.encloses(label.get_rect()))
			assert_true(inside.encloses(icon.get_transform() * Rect2(Vector2.ZERO, icon.size)))
			assert_true(safe.encloses(plate.get_rect()))


func test_level_up_pop_text() -> void:
	EventBus.leveled_up.emit(7)
	var pop: Label = hud.get("level_pop")
	assert_true(pop.visible)
	assert_eq(pop.text, tr("UI_LEVEL_POP") % 7)


func test_trick_gain_shows_applied_rank_then_restores_boss_header() -> void:
	var previous := GameState.active_tricks.duplicate()
	var mode := GameState.mode
	GameState.mode = &"story"
	EventBus.level_started.emit(&"1-6")
	EventBus.boss_hp_changed.emit(300, 300)
	EventBus.leveled_up.emit(6)
	GameState.active_tricks.assign([&"bark", &"bark"])
	EventBus.trick_chosen.emit(&"bark")
	var pop: Label = hud.get("level_pop")
	var character: Label = hud.get("character_label")
	assert_true(pop.visible)
	assert_eq(pop.text, tr("TRICK_BARK_NAME") + " " + (tr("UI_TRICK_LEVEL") % 2))
	assert_eq(pop.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_false(character.visible)
	var fade: Tween = hud.get("_pop_tween")
	fade.pause()
	fade.custom_step(2.0)
	assert_false(pop.visible)
	assert_true(character.visible)
	GameState.active_tricks.assign([&"lion_roar"])
	EventBus.trick_evolved.emit(&"lion_roar")
	EventBus.trick_chosen.emit(&"lion_roar")
	assert_true((hud.get("evolution") as EvolutionShow).is_playing())
	assert_false(pop.visible, "進化已有演出，不重複顯示把戲等級")
	GameState.active_tricks.append(&"dig")
	EventBus.trick_chosen.emit(&"dig")
	assert_false(pop.visible, "連升時讓進化演出先完成")
	var animation := (hud.get("evolution") as EvolutionShow)._tween
	animation.pause()
	animation.custom_step(2.0)
	assert_true(pop.visible)
	assert_eq(pop.text, tr("TRICK_DIG_NAME") + " " + (tr("UI_TRICK_LEVEL") % 1))
	assert_true(String(hud.get("_pending_growth")).is_empty())
	EventBus.level_started.emit(&"2-1")
	assert_false(pop.visible)
	GameState.active_tricks.assign(previous)
	GameState.mode = mode


func test_localized_trick_gain_fits_wallet_without_covering_warnings() -> void:
	var previous := GameState.active_tricks.duplicate()
	var old_mode := GameState.mode
	var old_locale := TranslationServer.get_locale()
	GameState.active_tricks.assign([&"dig", &"dig", &"dig"])
	var pop: Label = hud.get("level_pop")
	var plate: Control = hud.get("_plate")
	for mode: StringName in [&"story", &"endless"]:
		GameState.mode = mode
		EventBus.level_started.emit(&"endless" if mode == &"endless" else &"1-4")
		if mode == &"endless":
			EventBus.wave_started.emit(121, 0)
		EventBus.boss_hp_changed.emit(500, 500)
		EventBus.boss_intent_changed.emit(&"scarecrow_captain", &"throw", 1.0)
		for locale: String in ["zh_TW", "ja", "en"]:
			TranslationServer.set_locale(locale)
			EventBus.trick_chosen.emit(&"dig")
			assert_eq(pop.text, tr("TRICK_DIG_NAME") + " " + (tr("UI_TRICK_LEVEL") % 3))
			for total: int in [999, 1234567]:
				hud.call("set_snacks", total, false)
				hud.call("apply_layout", Rect2(0, 24, 180, 286), Rect2(0, 0, 180, 320))
				assert_true(pop.visible and plate.get_rect().encloses(pop.get_rect()))
				var font := pop.get_theme_font(&"font")
				var point := pop.get_theme_font_size(&"font_size")
				assert_true(font.get_string_size(pop.text, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x <= pop.size.x)
				for field in ["vigor_bar", "exp_bar", "loyalty_bar", "snack_label", "snack_icon",
						"wave_label", "wave_icon", "best_label", "best_icon", "pause_button",
						"character_label", "boss_bar", "boss_tactic", "combat_readout"]:
					var other := hud.get(field) as Control
					if other.visible:
						assert_false(pop.get_rect().intersects(other.get_rect()), "%s / %s / %s" % [mode, locale, field])
	TranslationServer.set_locale(old_locale)
	GameState.active_tricks.assign(previous)
	GameState.mode = old_mode


func test_vigor_ghost_and_low_vigor_heartbeat() -> void:
	var vigor: PixelBar = hud.get("vigor_bar")
	EventBus.vigor_changed.emit(100, 100)
	vigor.snap_to_value()
	EventBus.vigor_changed.emit(20, 100)
	assert_true(vigor.trail_ratio() > vigor.ratio(), "受擊時留下一段白色殘影")
	assert_true(vigor.is_low(), "活力低於 30% 時心跳")
	await wait_frames(2)
	var heart: TextureRect = hud.get("_bar_icons")[0]
	await get_tree().create_timer(0.05).timeout
	assert_true(heart.scale.x >= 1.0)
	EventBus.vigor_changed.emit(90, 100)
	assert_false(vigor.is_low())


func test_new_elements_never_catch_touches() -> void:
	EventBus.boss_hp_changed.emit(500, 700)
	EventBus.combo_changed.emit(6)
	EventBus.level_started.emit(&"1-3")
	EventBus.ultimate_used.emit()
	EventBus.leveled_up.emit(3)
	EventBus.level_completed.emit(&"1-3")
	EventBus.loyalty_changed.emit(100.0, 100.0)
	await wait_frames(2)
	var catchers: Array[Control] = []
	_touch_catchers(hud, catchers)
	for c in catchers:
		assert_true(c.is_in_group(&"ui_touch_blocker"), "%s 會攔觸控,但不在 ui_touch_blocker" % c.name)


func _touch_catchers(node: Node, out: Array[Control]) -> void:
	for c in node.get_children():
		if c is Control:
			var ctl := c as Control
			if ctl.is_visible_in_tree() and ctl.mouse_filter != Control.MOUSE_FILTER_IGNORE:
				out.append(ctl)
		_touch_catchers(c, out)


func test_ultimate_folio_stays_put_on_combo_and_does_not_cover_combat() -> void:
	var cut: CutIn = hud.get("cut_in")
	EventBus.ultimate_used.emit()
	await wait_frames(3)
	var original := cut.folio_rect
	assert_true(original.has_area())
	var arena := Rect2(SafeArea.get_game_rect().position + Layout.ARENA_RECT.position, Layout.ARENA_RECT.size)
	assert_false(original.intersects(arena))
	EventBus.combo_changed.emit(5)
	await wait_frames(4)
	assert_eq(cut.folio_rect, original, "連擊在命中時出現，招式名仍停在原位置")
	assert_false(original.intersects((hud.get("pause_button") as Control).get_global_rect()))
	assert_eq(cut.mouse_filter, Control.MOUSE_FILTER_IGNORE)


func test_ultimate_folio_respects_boss_and_safe_insets() -> void:
	var game := Rect2(0, 0, 180, 320)
	var safe := Rect2(0, 24, 180, 286)
	var busy: Array[Rect2] = [Rect2(0, 42, 180, 37)]
	var slot := CutIn.available_rect(safe, game, busy)
	assert_true(not slot.has_area() or (safe.encloses(slot) and not slot.intersects(Layout.ARENA_RECT)))
	busy.append(Rect2(0, 288, 180, 32))
	assert_false(CutIn.available_rect(safe, game, busy).has_area(), "沒有空位時保留頭目意圖與觸控位置")


func test_evolution_stays_in_shield_and_caption_row_while_other_rewards_wait() -> void:
	var show: EvolutionShow = hud.get("evolution")
	var toast: AchievementToast = hud.get("achievement_toast")
	var plate: Control = hud.get("_plate")
	var badge: Control = hud.get("level_badge")
	var level: Label = hud.get("level_label")
	var previous := TranslationServer.get_locale()
	var mode := GameState.mode
	for locale in ["zh_TW", "en", "ja"]:
		TranslationServer.set_locale(locale)
		for id: StringName in [&"lion_roar", &"high_five", &"tornado_tail", &"meteor_pounce"]:
			EventBus.trick_evolved.emit(id)
			var tween := show._tween
			tween.pause()
			tween.custom_step(0.5)
			assert_true(show.result_icon.is_visible_in_tree())
			assert_false(level.visible)
			assert_false(toast.is_showing())
			assert_true(show.name_label.text.contains(tr(EvolutionInfo.name_key(id))))
			for kind: StringName in [&"story", &"endless"]:
				GameState.mode = kind
				hud.call("_refresh_endless", 121)
				hud.call("set_snacks", 1234567, false)
				hud.call("apply_layout", Rect2(0, 24, 180, 286), Rect2(0, 0, 180, 320))
				assert_true(badge.get_global_rect().encloses(show.result_icon.get_global_rect()))
				assert_true(plate.get_global_rect().encloses(show.name_label.get_global_rect()))
				var font := show.name_label.get_theme_font(&"font")
				var point := show.name_label.get_theme_font_size(&"font_size")
				assert_true(font.get_string_size(show.name_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x <= show.name_label.size.x)
				for field in ["snack_label", "wave_icon", "best_icon", "pause_button", "character_label", "boss_tactic"]:
					var other := hud.get(field) as Control
					if other.visible:
						assert_false(show.name_label.get_global_rect().intersects(other.get_global_rect()), field)
			tween.custom_step(2.0)
			assert_true(level.visible)
			assert_false(show.visible)
	GameState.mode = mode
	TranslationServer.set_locale(previous)
