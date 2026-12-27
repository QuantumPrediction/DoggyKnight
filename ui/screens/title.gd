extends Control
## 標題畫面(C10、CP5,DEV_PLAN 4.9)。B 線把它放在第 30 層 CanvasLayer。
##
## 介面:setup(has_save: bool);訊號 new_game_pressed、continue_pressed、credits_pressed。
## 「繼續冒險」只在有存檔時出現。
## 會動的東西:雲慢慢飄、標誌彈跳進場後輕輕浮動並偶爾閃光、金毛呼吸眨眼搖尾巴、
## 鬥牛犬在旁邊、梅林拄著星星手杖(偶爾施法冒星光,v2.3)、石中劍閃光、花瓣飄落、按鈕依序滑入。
##
## 難度(v2.3,DEV_PLAN 4.11、CS6):GameState.chapter_cleared 為 true(打完第一章)時,
## 按「開始冒險」會先出現難度選擇(一般 / 困難),選好後設定 GameState.difficulty 才發 new_game_pressed;
## 還沒打完第一章時直接設為 &"normal" 再發訊號。
##
## v2.4(CV5,DEV_PLAN 4.12):
## - 「無盡試煉」(紫色)只在 GameState.chapter_cleared 時出現;按下先設 GameState.mode = &"endless"
##   再發 endless_pressed。「開始冒險」「繼續冒險」會把 mode 設回 &"story"。
## - 「訓練」發 training_pressed(B 線打開 D 線的 game/camp/training.tscn)。和「製作名單」並排在最下面。
## - 按鈕最多三行:「繼續冒險」/「開始冒險」+「無盡試煉」/「訓練」+「製作名單」(180×320 加瀏海也放得下)。
##
## v2.6(CW3,DEV_PLAN 4.13):
## - 選章:已打完的章數(chapters_cleared;舊存檔只有 chapter_cleared 時當作 1)≥ 1 時,按鈕上方出現
##   「◀ 章名 ▶」。可以選 1 至 min(已打完 + 1, 章數);還沒開啟的章顯示鎖頭、「開始冒險」不能按。
##   按「開始冒險」(與難度選擇之後)先設定 GameState.chapter 再發 new_game_pressed;沒有選章列時一律第 1 章。
## - 標題背景隨最高已開啟的章改變:第一章山丘與石中劍、第二章卡美洛城堡、第三章湖上的高塔
##   (assets/ui/title_bg.png、title_bg_2.png、title_bg_3.png);站在前面的角色、閃光與飄落物也跟著換。
## - 章名與「第 N 章 完成!」下面有一塊半透明的深色底(CaptionBacking),在任何背景上都看得清楚。
##
## v2.7(CW8,DEV_PLAN 4.14):
## - 章數一律用 GameState.CHAPTER_COUNT(= 6),不寫死:可以選 1 至 min(已打完 + 1, CHAPTER_COUNT)。
## - 第四至六章的標題背景:海邊(title_bg_4)、雙龍雪山(title_bg_5)、阿瓦隆夕陽(title_bg_6);
##   站在前面的角色與飄落物也跟著換(第四章崔斯坦、第五章高文與飄雪、第六章蘋果花瓣)。

signal new_game_pressed
signal continue_pressed
signal credits_pressed
signal endless_pressed
signal training_pressed
signal shop_pressed
signal settings_pressed
signal trial_pressed(mode: StringName)

const SMALL_BUTTON: Vector2 = Vector2(62, 26)

const CLOUD_SPEEDS: Array[float] = [3.0, 2.0, 4.5]
const SPARKLE: PackedScene = preload("res://assets/fx/particles/sparkle.tscn")
## 背景圖(304×512)上石中劍劍尖的位置。
const SWORD_TIP_IN_BACKDROP: Vector2 = Vector2(213, 220)
const ARROW_BUTTON: Vector2 = Vector2(28, 26)
## 每章的標題:背景圖、左/中/右三位角色(右邊的面向左)、飄落物、雲的顏色。
const CHAPTER_LOOKS: Dictionary = {
	1: {"bg": "res://assets/ui/title_bg.png", "cast": ["bulldog", "goldie", "merlin"], "petal": "p_petal",
			"cloud": Color(1, 1, 1, 1)},
	2: {"bg": "res://assets/ui/title_bg_2.png", "cast": ["bulldog", "goldie", "lancelot"], "petal": "p_petal",
			"cloud": Color(1.0, 0.9, 0.82, 1)},
	3: {"bg": "res://assets/ui/title_bg_3.png", "cast": ["lancelot", "goldie", "lady_lake"], "petal": "p_firefly",
			"cloud": Color(0.55, 0.6, 0.8, 0.7)},
	4: {"bg": "res://assets/ui/title_bg_4.png", "cast": ["bulldog", "goldie", "tristan"], "petal": "p_petal",
			"cloud": Color(1, 1, 1, 1)},
	5: {"bg": "res://assets/ui/title_bg_5.png", "cast": ["lancelot", "goldie", "gawain"], "petal": "p_snow",
			"cloud": Color(1.0, 0.92, 0.9, 0.85)},
	6: {"bg": "res://assets/ui/title_bg_6.png", "cast": ["lancelot", "goldie", "bulldog"], "petal": "p_blossom",
			"cloud": Color(1.0, 0.78, 0.74, 0.75)},
}

var _class_select: HeroClassSelect
var _class_endless: bool = false
var _departing_class: StringName = &""
var departure_route: StringName = &""
var _departing_character: StringName = &""
var character_action: Callable
var retention_action: Callable
var journey_pass_path := KnightPass.STATE_PATH
var character_mock_allowed: bool = false
var _journey: JourneyPanel
var _journey_button: Button
var _pass_button: Button
var _shop_button: Button
var _shop_badge: PanelContainer
var _shop_badge_label: Label

var continue_button: Button
var new_game_button: Button
var endless_button: Button
var training_button: Button
var normal_button: Button
var hard_button: Button
var back_button: Button
var difficulty_panel: PanelContainer
var chapter_select: HBoxContainer
var prev_chapter_button: Button
var next_chapter_button: Button
var chapter_label: Label
var chapter_lock: TextureRect
var selected_chapter: int = 1
var backdrop_chapter: int = 1

var _has_save: bool = false
var _backdrop: TextureRect
var _clouds: Array[TextureRect] = []
var _cloud_x: Array[float] = []
var _logo: TextureRect
var _subtitle: Label
var _caption_bg: Panel
var _goldie: Control
var _bulldog: Control
var _merlin: Control
var _cleared_label: Label
var _next_cast: float = 3.5
var _glint: AnimatedSprite2D
var _petals: CPUParticles2D
var _buttons: VBoxContainer
var _equipment_button: Button
var _gallery_button: Button
var _journal: ChapterJournal
var _chapter_seal: TextureRect
var _menu_captions: Dictionary[Button, StringName] = {}
var _version: Label
var _time: float = 0.0
var _logo_rest: Vector2 = Vector2.ZERO
var _single_language_wordmark := false
var _intro_done: bool = false
var _next_sparkle: float = 2.0


func _ready() -> void:
	_set_window_caption()
	UiKit.setup_root(self)
	backdrop_chapter = unlocked_chapters()
	selected_chapter = backdrop_chapter
	_backdrop = UiKit.backdrop(_backdrop_texture(backdrop_chapter))
	add_child(_backdrop)
	for i in 3:
		var cloud := UiKit.texture_rect(load("res://assets/ui/cloud_%d.png" % i) as Texture2D)
		cloud.name = "Cloud%d" % i
		add_child(cloud)
		_clouds.append(cloud)
		_cloud_x.append([20.0, 120.0, 70.0][i])
	_glint = AnimatedSprite2D.new()
	_glint.name = "SwordGlint"
	_glint.sprite_frames = load("res://assets/backgrounds/anim/sword_glint_frames.tres")
	_glint.centered = false
	_glint.play(&"default")
	add_child(_glint)
	_petals = _make_petals()
	add_child(_petals)
	_logo = UiKit.texture_rect(preload("res://assets/ui/logo_2x.png"))
	_logo.name = "Logo"
	_logo.accessibility_name = tr("GAME_TITLE")
	add_child(_logo)
	_caption_bg = Panel.new()
	_caption_bg.name = "CaptionBacking"
	_caption_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.06, 0.16, 0.15, 0.82)
	box.set_corner_radius_all(3)
	box.anti_aliasing = false
	_caption_bg.add_theme_stylebox_override(&"panel", box)
	add_child(_caption_bg)
	_subtitle = UiKit.label(_chapter_name(backdrop_chapter), &"LabelLight")
	add_child(_subtitle)
	var cast: Array = _look(backdrop_chapter)["cast"]
	_bulldog = _cast_box(cast[0], false)
	_bulldog.name = "Bulldog"
	add_child(_bulldog)
	_merlin = _cast_box(cast[2], true)
	_merlin.name = "Merlin"
	var merlin_sprite := _merlin.get_node_or_null(^"Sprite") as AnimatedSprite2D
	if merlin_sprite != null:
		merlin_sprite.animation_finished.connect(func() -> void: merlin_sprite.play(&"idle"))
	add_child(_merlin)
	_goldie = _cast_box(cast[1], false)   # v2.5:32 px 的圖放大 2 倍
	_goldie.name = "Goldie"
	add_child(_goldie)
	# The cover illustration already contains the hero; avoid overlapping duplicate figures.
	_goldie.hide()
	_bulldog.hide()
	_merlin.hide()
	_cleared_label = UiKit.label(_cleared_text(), &"LabelPop")
	_cleared_label.name = "ChapterCleared"
	_cleared_label.visible = effective_cleared() >= 1
	add_child(_cleared_label)
	_glint.visible = backdrop_chapter == 1
	for cloud in _clouds:
		cloud.modulate = _look(backdrop_chapter)["cloud"]

	_buttons = VBoxContainer.new()
	_buttons.add_theme_constant_override(&"separation", int(UiKit.GAP))
	add_child(_buttons)
	continue_button = _menu_button("UI_CONTINUE")
	continue_button.name = "ContinueButton"
	continue_button.pressed.connect(func() -> void:
		GameState.mode = &"story"
		continue_pressed.emit())
	_buttons.add_child(continue_button)
	# 「開始冒險」與「無盡試煉」並排(還沒通關時「開始冒險」佔滿整行),小螢幕也放得下
	var mid := HBoxContainer.new()
	mid.name = "PlayButtons"
	mid.add_theme_constant_override(&"separation", int(UiKit.GAP))
	_buttons.add_child(mid)
	new_game_button = _menu_button("UI_NEW_GAME", &"", SMALL_BUTTON)
	new_game_button.name = "NewGameButton"
	new_game_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	new_game_button.pressed.connect(_on_new_game)
	mid.add_child(new_game_button)
	endless_button = _menu_button("UI_ENDLESS", &"ButtonViolet", SMALL_BUTTON)
	endless_button.name = "EndlessButton"
	endless_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	endless_button.pressed.connect(_on_endless)
	mid.add_child(endless_button)
	var row := HBoxContainer.new()
	row.name = "SmallButtons"
	row.add_theme_constant_override(&"separation", int(UiKit.GAP))
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	_buttons.add_child(row)
	training_button = _menu_button("UI_TRAINING", &"ButtonAlt", SMALL_BUTTON)
	training_button.name = "TrainingButton"
	training_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	training_button.pressed.connect(func() -> void: training_pressed.emit())
	row.add_child(training_button)
	_journey_button = _menu_button("UI_JOURNEY_TITLE", &"ButtonAlt", SMALL_BUTTON)
	_journey_button.name = "JourneyButton"
	_journey_button.add_theme_font_size_override(&"font_size", 10)
	_journey_button.pressed.connect(_open_journey)
	row.add_child(_journey_button)
	var commerce_row := HBoxContainer.new()
	commerce_row.name = "CommerceRow"
	commerce_row.add_theme_constant_override(&"separation", int(UiKit.GAP))
	_buttons.add_child(commerce_row)
	for id in ["SHOP", "PASS", "SETTINGS"]:
		var key: StringName = &"UI_SHOP_SHORT" if id == "SHOP" else (&"UI_JOURNEY_TAB_PASS" if id == "PASS" else &"UI_SHOP_SETTINGS")
		var button := _menu_button(key, &"ButtonAlt", Vector2(44, 26))
		button.name = "ShopButton" if id == "SHOP" else ("PassShortcutButton" if id == "PASS" else "SettingsButton")
		button.add_theme_font_size_override(&"font_size", 7)
		button.clip_text = true
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(func() -> void:
			if id == "SHOP":
				shop_pressed.emit()
			elif id == "PASS":
				_open_journey("pass")
			else:
				settings_pressed.emit())
		commerce_row.add_child(button)
		if id == "SHOP" and not EntitlementResolver.offline_ios():
			_shop_button = button
			_shop_badge = PanelContainer.new()
			_shop_badge.name = "ShopPiggyBadge"
			_shop_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var bstyle := StyleBoxFlat.new()
			bstyle.bg_color = Color("d97a26")
			bstyle.border_color = Color("fff0b8")
			bstyle.set_border_width_all(1)
			bstyle.set_corner_radius_all(4)
			bstyle.content_margin_left = 3
			bstyle.content_margin_right = 3
			bstyle.content_margin_top = 0
			bstyle.content_margin_bottom = 0
			_shop_badge.add_theme_stylebox_override(&"panel", bstyle)
			_shop_badge_label = Label.new()
			_shop_badge_label.add_theme_font_size_override(&"font_size", 6)
			_shop_badge_label.add_theme_color_override(&"font_color", Color("fff9e6"))
			_shop_badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_shop_badge.add_child(_shop_badge_label)
			_shop_badge.anchor_left = 1.0
			_shop_badge.anchor_right = 1.0
			_shop_badge.anchor_top = 0.0
			_shop_badge.anchor_bottom = 0.0
			_shop_badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			_shop_badge.offset_top = -5
			_shop_badge.offset_right = 2
			_shop_badge.visible = false
			button.add_child(_shop_badge)
		if id == "PASS":
			_pass_button = button

	_version = UiKit.label(tr("UI_VERSION") % ProjectSettings.get_setting("application/config/version", "0.1.0"),
			&"LabelLight", HORIZONTAL_ALIGNMENT_RIGHT)
	add_child(_version)
	_version.add_theme_font_size_override(&"font_size", 7)

	_gallery_button = _menu_button("UI_JOURNAL_OPEN", &"ButtonAlt", Vector2(58, 24))
	_gallery_button.name = "ArtGalleryButton"
	_gallery_button.add_theme_font_size_override(&"font_size", 9)
	_gallery_button.pressed.connect(_open_journal)
	add_child(_gallery_button)
	_equipment_button = _menu_button("UI_SHOP_ARMORY", &"ButtonAlt", Vector2(70, 24))
	_equipment_button.add_theme_font_size_override("font_size", 9)
	_equipment_button.pressed.connect(func() -> void: EventBus.equipment_requested.emit())
	add_child(_equipment_button)
	_build_chapter_select()
	_build_difficulty_panel()
	_apply_save_state()
	_refresh_journey_badge()
	get_viewport().size_changed.connect(_layout)
	_layout()
	_play_intro()


func _menu_button(key: StringName, style: StringName = &"", minimum := UiKit.BUTTON_SIZE, fixed := false) -> Button:
	var button := UiKit.button(tr(key), style, minimum, fixed)
	_menu_captions[button] = key
	return button


func _set_window_caption() -> void:
	var title := tr("GAME_TITLE")
	var english := tr("UI_GAME_TITLE_EN")
	_single_language_wordmark = title == english
	get_window().title = title if _single_language_wordmark else "%s · %s" % [title, english]


func _notification(what: int) -> void:
	if what != NOTIFICATION_TRANSLATION_CHANGED or not is_node_ready():
		return
	for button in _menu_captions:
		button.text = tr(_menu_captions[button])
	_set_window_caption()
	_logo.accessibility_name = tr("GAME_TITLE")
	_version.text = tr("UI_VERSION") % ProjectSettings.get_setting("application/config/version", "0.1.0")
	_cleared_label.text = _cleared_text()
	_departure.heading.text = tr("UI_DIFFICULTY")
	select_chapter(selected_chapter)
	if difficulty_panel.visible:
		_update_brief()


func _open_journal() -> void:
	if is_instance_valid(_journal):
		return
	_journal = preload("res://ui/illustrated/chapter_journal.tscn").instantiate() as ChapterJournal
	_journal.chapter = chosen_chapter()
	_journal.closed.connect(func() -> void:
		_journal = null
		_gallery_button.grab_focus(true))
	add_child(_journal)


func close_journal() -> bool:
	if not is_instance_valid(_journal):
		return false
	_journal.close()
	return true


## 章節選擇列(v2.6):◀ [鎖頭] 章名 ▶。
func _build_chapter_select() -> void:
	chapter_select = HBoxContainer.new()
	chapter_select.name = "ChapterSelect"
	chapter_select.add_theme_constant_override(&"separation", 4)
	chapter_select.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(chapter_select)
	prev_chapter_button = UiKit.button("◀", &"ButtonAlt", ARROW_BUTTON)
	prev_chapter_button.name = "PrevChapter"
	prev_chapter_button.pressed.connect(func() -> void: select_chapter(selected_chapter - 1))
	chapter_select.add_child(prev_chapter_button)
	var card := PanelContainer.new()
	card.name = "ChapterCard"
	card.custom_minimum_size = Vector2(108, 26)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chapter_select.add_child(card)
	var inner := HBoxContainer.new()
	inner.alignment = BoxContainer.ALIGNMENT_CENTER
	inner.add_theme_constant_override(&"separation", 2)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(inner)
	_chapter_seal = TextureRect.new()
	_chapter_seal.name = "ChapterSeal"
	_chapter_seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_chapter_seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_chapter_seal.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_chapter_seal.custom_minimum_size = Vector2(16, 16)
	_chapter_seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(_chapter_seal)
	var lock_tex: Texture2D = null
	if ResourceLoader.exists("res://assets/ui/icon_lock.png"):
		lock_tex = load("res://assets/ui/icon_lock.png") as Texture2D
	chapter_lock = UiKit.texture_rect(lock_tex)
	chapter_lock.name = "Lock"
	chapter_lock.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	inner.add_child(chapter_lock)
	chapter_label = UiKit.label("", &"")
	chapter_label.name = "ChapterName"
	inner.add_child(chapter_label)
	next_chapter_button = UiKit.button("▶", &"ButtonAlt", ARROW_BUTTON)
	next_chapter_button.name = "NextChapter"
	next_chapter_button.pressed.connect(func() -> void: select_chapter(selected_chapter + 1))
	chapter_select.add_child(next_chapter_button)


## 已打完的章數(舊存檔只有 chapter_cleared 時當作 1)。
static func effective_cleared() -> int:
	return clampi(maxi(GameState.chapters_cleared, 1 if GameState.chapter_cleared else 0), 0, GameState.CHAPTER_COUNT)


## 可以選的最高章:min(已打完 + 1, CHAPTER_COUNT)。
static func unlocked_chapters() -> int:
	return mini(effective_cleared() + 1, GameState.CHAPTER_COUNT)


## 這一章的標題外觀(背景、角色、飄落物、雲);沒有設定的章用最接近的前一章。
static func _look(chapter: int) -> Dictionary:
	for n in range(clampi(chapter, 1, GameState.CHAPTER_COUNT), 0, -1):
		if CHAPTER_LOOKS.has(n):
			return CHAPTER_LOOKS[n]
	return CHAPTER_LOOKS[1]


## 選章(1 至 CHAPTER_COUNT);超過已開啟的章時顯示鎖頭,「開始冒險」不能按。
func select_chapter(n: int) -> void:
	selected_chapter = clampi(n, 1, GameState.CHAPTER_COUNT)
	var locked := is_chapter_locked(selected_chapter)
	if chapter_label != null:
		_subtitle.text = _chapter_name(selected_chapter)
		chapter_label.text = _subtitle.text
		_chapter_seal.texture = ChapterJournal.seal_for(selected_chapter)
		chapter_label.theme_type_variation = &"LabelSoft" if locked else &""
		chapter_lock.visible = locked
		prev_chapter_button.disabled = selected_chapter <= 1
		next_chapter_button.disabled = selected_chapter >= GameState.CHAPTER_COUNT
	if new_game_button != null:
		new_game_button.disabled = locked and _chapter_select_shown()
	if is_node_ready():
		_layout()


func is_chapter_locked(n: int) -> bool:
	return n > unlocked_chapters()


## 「開始冒險」要玩的章:沒有選章列時一律第 1 章。
func chosen_chapter() -> int:
	return selected_chapter if _chapter_select_shown() else 1


func _chapter_select_shown() -> bool:
	return effective_cleared() >= 1


func _chapter_name(n: int) -> String:
	var key := "CHAPTER_%d" % n
	return tr(key) if tr(key) != key else tr("CHAPTER_1")


func _cleared_text() -> String:
	var n := effective_cleared()
	if n >= GameState.CHAPTER_COUNT:
		return tr("UI_ALL_CHAPTERS_CLEARED")
	return tr("UI_CHAPTER_CLEARED_N") % tr("UI_CHAPTER_SHORT_%d" % maxi(n, 1))


func _backdrop_texture(chapter: int) -> Texture2D:
	var path: String = _look(chapter)["bg"]
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return load("res://assets/ui/title_bg.png") as Texture2D


## 站在標題前面的角色(2 倍大);沒有圖的角色退回鬥牛犬。flip:面向左。
func _cast_box(code: String, flip: bool) -> Control:
	var path := "res://assets/sprites/%s/%s_frames.tres" % [code, code]
	if not ResourceLoader.exists(path):
		path = "res://assets/sprites/bulldog/bulldog_frames.tres"
	var box := UiKit.sprite_box(path, &"idle", 2)
	var spr := box.get_node_or_null(^"Sprite") as AnimatedSprite2D
	if spr != null:
		# The cover replaces this cast. Skip ArtDirector's combat textures on
		# these hidden sprites only. The party in the arena still gets its skin.
		spr.set_meta(&"illustrated", true)
		spr.flip_h = flip
	return box


const CLEAR_ECONOMY: EconomyData = preload("res://data/progression/economy.tres")

const TravelHeading := preload("res://ui/illustrated/travel_heading.gd")

var _departure: TravelHeading
var _threat_terms: Label
var _reward_terms: Label
var _stars_normal: Label
var _stars_hard: Label


func _build_difficulty_panel() -> void:
	difficulty_panel = PanelContainer.new()
	difficulty_panel.name = "DifficultyPanel"
	difficulty_panel.hide()
	add_child(difficulty_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 4)
	difficulty_panel.add_child(box)
	_departure = TravelHeading.new(tr("UI_DIFFICULTY"), "DepartureContext")
	box.add_child(_departure)
	normal_button = _menu_button("UI_DIFFICULTY_NORMAL", &"", Vector2(138, 26), true)
	normal_button.name = "NormalButton"
	normal_button.pressed.connect(func() -> void: _start(&"normal"))
	box.add_child(normal_button)
	_stars_normal = _brief_line(box, "StarsNormal")
	hard_button = _menu_button("UI_DIFFICULTY_HARD", &"ButtonAlt", Vector2(138, 26), true)
	hard_button.name = "HardButton"
	hard_button.pressed.connect(func() -> void: _start(&"hard"))
	box.add_child(hard_button)
	_stars_hard = _brief_line(box, "StarsHard")
	_threat_terms = _brief_line(box, "ThreatTerms")
	_reward_terms = _brief_line(box, "RewardTerms")
	back_button = _menu_button("UI_DESK_BACK_DEPARTURE", &"ButtonAlt", Vector2(0, 24), true)
	back_button.name = "BackButton"
	back_button.pressed.connect(close_difficulty)
	box.add_child(back_button)
	UiKit.focus_ring([normal_button, hard_button, back_button])


func _brief_line(box: Container, id: String) -> Label:
	var line := UiKit.label("", &"LabelSoft")
	line.name = id
	line.add_theme_font_size_override(&"font_size", 9)
	box.add_child(line)
	return line


func _update_brief() -> void:
	var chapter := chosen_chapter()
	var chapter_data := load("res://data/levels/chapter_%d.tres" % chapter) as ChapterData
	var vanguard := RoundTableHeroes.active_hero()
	var hero_name := RoundTableHeroes.short_name(vanguard) if vanguard != &"" else tr(HeroClasses.get_data(_departing_class if _departing_class != &"" else GameState.hero_class).display_name)
	_departure.present("%s · %s" % [tr(chapter_data.display_name), hero_name], chapter, 0)
	for mode: StringName in [&"normal", &"hard"]:
		var stars := 0
		for room in chapter_data.levels:
			stars += clampi(int(GameState.best_stars.get(StarRating.record_key(room.id, mode), 0)), 0, 3)
		var label := _stars_hard if mode == &"hard" else _stars_normal
		label.text = tr("UI_DESK_CHAPTER_STARS") % [stars, chapter_data.level_count() * 3]
	var hard := DifficultyScaling.get_default().mode(&"hard")
	var normal := DifficultyScaling.get_default().mode(&"normal")
	_threat_terms.text = tr("UI_DESK_HARD_TERMS") % [
			String.num(hard.hp_mult / normal.hp_mult, 2), String.num(hard.boss_hp_mult / normal.boss_hp_mult, 2),
			String.num(hard.damage_mult / normal.damage_mult, 2), roundi(100.0 * hard.telegraph_mult / normal.telegraph_mult)]
	_reward_terms.text = tr("UI_DESK_CLEAR_TERMS") % [String.num(EquipmentInventory.RULES.hard_coin_mult, 2),
			String.num(CLEAR_ECONOMY.hard_snack_mult, 2)]
	normal_button.accessibility_description = _stars_normal.text
	hard_button.accessibility_description = "\n".join([_stars_hard.text, _threat_terms.text, _reward_terms.text])


func _centered(c: Control) -> CenterContainer:
	var row := CenterContainer.new()
	row.add_child(c)
	return row


## 「開始冒險」:打完第一章才問難度,否則直接用一般難度。
func _on_new_game() -> void:
	if is_chapter_locked(chosen_chapter()):
		return
	_open_class_select(false)


func _after_class_selected() -> void:
	if is_chapter_locked(chosen_chapter()):
		return
	if GameState.chapter_cleared:
		show_difficulty(true)
	else:
		_start(&"normal")


func show_difficulty(on: bool) -> void:
	if on:
		_update_brief()
	difficulty_panel.visible = on
	_buttons.visible = not on
	_logo.visible = not on
	_caption_bg.visible = not on
	_cleared_label.visible = not on and effective_cleared() >= 1
	_gallery_button.visible = not on
	_equipment_button.visible = not on
	if chapter_select != null:
		chapter_select.visible = _chapter_select_shown() and not on
	_layout()
	(normal_button if on else new_game_button).grab_focus()


func close_difficulty() -> bool:
	if not difficulty_panel.visible:
		return false
	departure_route = &""
	_departing_class = &""
	_departing_character = &""
	show_difficulty(false)
	return true


func _input(event: InputEvent) -> void:
	if difficulty_panel == null or not difficulty_panel.is_visible_in_tree():
		return
	var pad := event as InputEventJoypadButton
	if event.is_action(&"back") or event.is_action(&"ui_cancel") or (pad and pad.button_index == JOY_BUTTON_B):
		get_viewport().set_input_as_handled()
		if event.is_released():
			close_difficulty()
	elif pad:
		UiKit.forward_menu_pad(pad, get_viewport())


func is_difficulty_open() -> bool:
	return difficulty_panel.visible


## 「無盡試煉」:先設定模式再發訊號(B 線收到後開始無盡試煉)。
func _on_endless() -> void:
	if not GameState.chapter_cleared:
		return
	_open_class_select(true)


func _start(difficulty: StringName) -> void:
	if _departing_class != &"":
		GameState.select_character(_departing_character if _departing_character != &"" else _departing_class)
	_departing_class = &""
	_departing_character = &""
	GameState.difficulty = difficulty
	GameState.mode = &"story"
	GameState.chapter = chosen_chapter()
	if difficulty_panel.visible:
		show_difficulty(false)
	new_game_pressed.emit()


## 由 B 線呼叫:有存檔時顯示「繼續冒險」。可在加入場景前或後呼叫。
func setup(has_save: bool) -> void:
	_has_save = has_save
	if is_node_ready():
		_apply_save_state()
		_layout()
		if get_viewport().gui_get_focus_owner() == null:
			(continue_button if _has_save else new_game_button).grab_focus(false)


func _apply_save_state() -> void:
	continue_button.visible = _has_save
	continue_button.text = tr("UI_CHAR_CONTINUE_ENDLESS") if EndlessCheckpoint.resumable(GameState.profile) else tr("UI_CONTINUE")
	endless_button.visible = GameState.chapter_cleared
	_cleared_label.visible = effective_cleared() >= 1
	_cleared_label.text = _cleared_text()
	if chapter_select != null:
		chapter_select.visible = _chapter_select_shown() and not difficulty_panel.visible
		select_chapter(selected_chapter)
	# 有存檔時「繼續」是主要按鈕(金色),「開始冒險」改為次要(藍色)。
	new_game_button.theme_type_variation = &"ButtonAlt" if _has_save else &""


func _make_petals() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Petals"
	var petal_path := "res://assets/backgrounds/anim/%s.png" % _look(backdrop_chapter)["petal"]
	if not ResourceLoader.exists(petal_path):
		petal_path = "res://assets/backgrounds/anim/p_petal.png"
	p.texture = load(petal_path)
	p.amount = 10
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(110, 4)
	p.direction = Vector2(1, 0.5)
	p.spread = 20.0
	p.gravity = Vector2(0, 3)
	p.initial_velocity_min = 8.0
	p.initial_velocity_max = 14.0
	p.angular_velocity_min = -90.0
	p.angular_velocity_max = 90.0
	p.angle_min = -180.0
	p.angle_max = 180.0
	return p


func _play_intro() -> void:
	_logo.pivot_offset = _logo.size * 0.5
	_logo.scale = Vector2(0.2, 0.2)
	_logo.modulate.a = 0.0
	_subtitle.modulate.a = 0.0
	var t := create_tween()
	t.tween_interval(0.15)
	t.tween_property(_logo, "modulate:a", 1.0, 0.12)
	t.parallel().tween_property(_logo, "scale", Vector2(1.12, 1.12), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(_logo, "scale", Vector2.ONE, 0.14)
	t.tween_property(_subtitle, "modulate:a", 1.0, 0.25)
	t.tween_callback(func() -> void: _intro_done = true)
	var fading: Array[Control] = []
	if chapter_select != null:
		fading.append(chapter_select)
	for i in _buttons.get_child_count():
		fading.append(_buttons.get_child(i) as Control)
	for i in fading.size():
		var b := fading[i]
		b.modulate.a = 0.0
		var bt := create_tween()
		bt.tween_interval(0.2 + 0.08 * i)
		bt.tween_property(b, "modulate:a", 1.0, 0.2)


func _process(delta: float) -> void:
	_time += delta
	for i in _clouds.size():
		_cloud_x[i] += CLOUD_SPEEDS[i] * delta
		var screen_w := SafeArea.get_screen_size().x
		if _cloud_x[i] > screen_w + 4:
			_cloud_x[i] = -_clouds[i].size.x - 4
		_clouds[i].position.x = floorf(_cloud_x[i])
	_next_cast -= delta
	if _next_cast <= 0.0:
		_next_cast = 5.0
		_merlin_cast()
	if _intro_done:
		# 標誌輕輕浮動
		_logo.position.y = _logo_rest.y + roundf(sin(_time * 1.6) * 1.0)
		_next_sparkle -= delta
		if _next_sparkle <= 0.0 and _logo.visible:
			_next_sparkle = 2.4
			var fx := SPARKLE.instantiate() as Node2D
			fx.position = _logo.position + Vector2(randf_range(8, _logo.size.x - 8), randf_range(4, _logo.size.y - 4))
			add_child(fx)
	_layout()


## 梅林偶爾舉起手杖,星星冒出星光。
func _merlin_cast() -> void:
	var spr := _merlin.get_node_or_null(^"Sprite") as AnimatedSprite2D
	if spr == null or not spr.sprite_frames.has_animation(&"cast"):
		return
	spr.sprite_frames.set_animation_loop(&"cast", false)
	spr.play(&"cast")
	var fx := SPARKLE.instantiate() as Node2D
	fx.position = _merlin.position + Vector2(6, 2)
	add_child(fx)


func _layout() -> void:
	if not is_inside_tree():
		return
	var safe := SafeArea.get_safe_rect()
	var screen := SafeArea.get_screen_size()
	UiKit.place_backdrop(_backdrop)
	if _gallery_button != null:
		_gallery_button.position = safe.position + Vector2(8, 8)
	if _equipment_button != null:
		_equipment_button.position = Vector2(safe.end.x - 78, safe.position.y + 8)
	var cx := safe.get_center().x
	_logo.size.x = minf(150.0, safe.size.x * 0.8) if _single_language_wordmark else _logo.custom_minimum_size.x
	_logo.pivot_offset = _logo.size * 0.5
	_logo_rest = Vector2(floorf(cx - _logo.size.x * 0.5), floorf(safe.position.y + 44.0))
	_logo.position.x = _logo_rest.x
	if not _intro_done:
		_logo.position.y = _logo_rest.y
	_subtitle.visible = not chapter_select.visible and not difficulty_panel.visible
	_subtitle.size = _subtitle.get_minimum_size()
	_subtitle.position = Vector2(floorf(cx - _subtitle.size.x * 0.5), _logo_rest.y + _logo.size.y + 4.0)
	for i in _clouds.size():
		_clouds[i].position.y = floorf(safe.position.y + [14.0, 92.0, 30.0][i])
	_buttons.size = _buttons.get_minimum_size()
	var bottom := minf(safe.end.y, screen.y) - 24.0
	_buttons.position = Vector2(floorf(cx - _buttons.size.x * 0.5), floorf(bottom - _buttons.size.y))
	var cast_floor := _buttons.position.y
	if chapter_select != null and chapter_select.visible:
		chapter_select.size = chapter_select.get_combined_minimum_size()
		chapter_select.position = Vector2(floorf(cx - chapter_select.size.x * 0.5),
				floorf(_buttons.position.y - chapter_select.size.y - UiKit.GAP))
		cast_floor = chapter_select.position.y
	# 金毛站在小丘上(背景圖中心 = 畫面中心),鬥牛犬在她左後方;石中劍在右邊的小坡上
	var center := (screen * 0.5).floor()
	_goldie.position = center + Vector2(-34, -14)
	_goldie.position.y = minf(_goldie.position.y, cast_floor - _goldie.size.y - 2.0)
	_bulldog.scale = Vector2.ONE * 0.65
	_merlin.scale = Vector2.ONE * 0.65
	_bulldog.position = _goldie.position + Vector2(-44, 24)
	_merlin.position = _goldie.position + Vector2(62, 22)
	_cleared_label.size = _cleared_label.get_minimum_size()
	var cleared_y := _subtitle.position.y + (_subtitle.size.y + 1.0 if _subtitle.visible else 0.0)
	_cleared_label.position = Vector2(floorf(cx - _cleared_label.size.x * 0.5), cleared_y)
	var cap := Rect2(_cleared_label.position, _cleared_label.size) if _cleared_label.visible else Rect2(_subtitle.position, _subtitle.size)
	if _subtitle.visible and _cleared_label.visible:
		cap = cap.merge(Rect2(_subtitle.position, _subtitle.size))
	cap = cap.grow_individual(5, 0, 5, 1)
	_caption_bg.position = cap.position.floor()
	_caption_bg.size = cap.size.ceil()
	_caption_bg.modulate.a = _subtitle.modulate.a
	difficulty_panel.size = difficulty_panel.get_combined_minimum_size()
	difficulty_panel.position = Vector2(floorf(cx - difficulty_panel.size.x * 0.5),
			floorf(bottom - difficulty_panel.size.y + 4.0))
	_glint.position = _backdrop.position + SWORD_TIP_IN_BACKDROP - Vector2(4, 4)
	_petals.position = Vector2(cx - 40, safe.position.y + 60)
	_version.size = _version.get_minimum_size()
	_version.position = Vector2(floorf(safe.end.x - _version.size.x - 4), floorf(minf(safe.end.y, screen.y) - _version.size.y - 2))


func _open_class_select(endless: bool) -> void:
	if is_instance_valid(_class_select):
		return
	_class_endless = endless
	_class_select = HeroClassSelect.new()
	_class_select.name = "ClassSelect"
	_class_select.transact = character_action
	_class_select.retention_action = retention_action
	if journey_pass_path == CommerceMockSaveStore.PASS_PATH:
		_class_select.wardrobe_state_path = CommerceMockSaveStore.WARDROBE_PATH
	_class_select.mock_allowed = character_mock_allowed
	_class_select.offer_reinforcements = not endless and chosen_chapter() == 1
	_class_select.reinforced_confirmed.connect(_confirm_class.bind(true))
	_class_select.confirmed.connect(_confirm_class)
	_class_select.cancelled.connect(close_class_select)
	add_child(_class_select)


func _confirm_class(id: StringName, reinforced: bool = false) -> void:
	if not is_instance_valid(_class_select):
		return
	_departing_character = Characters.valid_id(id)
	_departing_class = Characters.archetype(id)
	departure_route = _class_select.selected_route
	close_class_select()
	if _class_endless:
		GameState.select_character(_departing_character if _departing_character != &"" else _departing_class)
		_departing_class = &""
		GameState.mode = &"endless"
		endless_pressed.emit()
	elif reinforced and chosen_chapter() == 1:
		_start(FlowMain.REINFORCED)
	else:
		_after_class_selected()


func close_class_select() -> bool:
	if not is_instance_valid(_class_select):
		return false
	if is_instance_valid(_class_select.fitting):
		_class_select.fitting.close()
		return true
	if is_instance_valid(_class_select.practice):
		_class_select.practice.back()
		return true
	_class_select.hide()
	_class_select.queue_free()
	_class_select = null
	(endless_button if _class_endless else new_game_button).grab_focus()
	return true


func get_class_select() -> HeroClassSelect:
	return _class_select


func set_character_action(action: Callable) -> void:
	character_action = action

func set_retention_action(action: Callable) -> void:
	retention_action = action

func set_character_mock(allowed: bool) -> void:
	character_mock_allowed = allowed

func show_access_error(message: String) -> void:
	_cleared_label.text = message
	_cleared_label.show()
	_layout.call_deferred()


func _refresh_journey_badge() -> void:
	var piggy := ConversionAdvisor.piggy_bank_summary(GameState.profile, GameState.equipment, journey_pass_path)
	if _journey_button != null:
		var ready := RetentionRewards.has_any_claimable(GameState.chapters_cleared) or KnightPass.has_any_claimable(journey_pass_path) or EndlessSeason.has_claimable()
		_journey_button.theme_type_variation = &"" if ready else &"ButtonAlt"
	if _pass_button != null:
		var pass_hot := KnightPass.has_any_claimable(journey_pass_path) or int(piggy.locked_pass_gems) >= 60
		_pass_button.theme_type_variation = &"" if pass_hot else &"ButtonAlt"
	if _shop_button != null:
		var locked_gems := int(piggy.locked_fund_gems)
		var shop_hot := locked_gems > 0 or bool(piggy.starter_ready)
		_shop_button.theme_type_variation = &"" if shop_hot else &"ButtonAlt"
		if _shop_badge != null and _shop_badge_label != null:
			if locked_gems > 0:
				_shop_badge_label.text = "+%d" % locked_gems
				_shop_badge.visible = true
			else:
				_shop_badge.visible = false


func _open_journey(initial_tab: String = "rewards") -> void:
	if is_instance_valid(_journey):
		return
	_journey = JourneyPanel.new()
	_journey.pass_state_path = journey_pass_path
	if journey_pass_path == CommerceMockSaveStore.PASS_PATH:
		_journey.wardrobe_state_path = CommerceMockSaveStore.WARDROBE_PATH
	_journey.active_tab = initial_tab
	_journey.retention_action = retention_action
	_journey.closed.connect(func() -> void:
		_journey = null
		_refresh_journey_badge()
		(_pass_button if initial_tab == "pass" and _pass_button != null else _journey_button).grab_focus())
	_journey.character_requested.connect(func(id: StringName) -> void:
		_journey.close()
		_open_class_select(false)
		_class_select.select(id))
	_journey.trial_requested.connect(func(mode: StringName) -> void:
		_journey.close()
		trial_pressed.emit(mode))
	add_child(_journey)

func close_journey() -> bool:
	if not is_instance_valid(_journey):
		return false
	_journey.close()
	return true
