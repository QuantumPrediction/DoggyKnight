extends Control
## 過關結算(C10、CP5,DEV_PLAN 4.9、4.10)。B 線把它放在第 30 層 CanvasLayer。
##
## 介面:setup(result: Dictionary);訊號 continue_pressed。
## result 的鍵(B 線提供):level_id、level_name(翻譯鍵)、victory、time_sec、kills、
## tricks(這一關新學的把戲 id)、hero_level、next_is_camp、is_final(打敗黑騎士);
## v2.2 另有 stars(0 至 3)、star_goals(每項 {key, met, text};顯示 text,沒有 text 才用 tr(key))、
## best_stars、new_best、level_index(0 起算)、level_count。缺少新鍵時(舊資料)那幾區自動隱藏。
##
## 演出:面板彈出 → 星星逐顆亮起(star 音效、音高一顆比一顆高、星星爆開)→ 數字遞增 →
## 「新紀錄!」彈出。按「繼續」隨時可以離開。過關短曲(B 線呼叫 Music.play(&"victory"))
## 正在播時不再播 clear 音效,避免兩段音樂疊在一起。
## v2.3(CS7):result.difficulty == &"hard" 時,面板右上角有紅色「困難」標記。
## v2.6(CW6):章名不寫死。章 = result.chapter,沒有時從 level_id(「2-3」的 2)推出,再沒有就用
## GameState.chapter。最後一關的標題是「第 N 章 完」,進度列是「第 N 章 m/6」。
## v2.7(CW10):章數用 GameState.CHAPTER_COUNT(不寫死 3)。「全劇終」只看 B 線的 result.game_complete
## (打完最後一章才是 true);舊資料沒有這個鍵時,打完第 CHAPTER_COUNT 章才算全劇終。

signal continue_pressed
signal rest_pressed

const FieldRewardReceipt := preload("res://ui/screens/field_reward_receipt.gd")
const PANEL_WIDTH: float = 164.0
const STAR_BURST: PackedScene = preload("res://assets/fx/particles/star_burst.tscn")
const CONFETTI: PackedScene = preload("res://assets/fx/particles/confetti.tscn")
const STAR_FULL: Texture2D = preload("res://assets/ui/star_big_full.png")
const STAR_EMPTY: Texture2D = preload("res://assets/ui/star_big_empty.png")
const SMALL_FULL: Texture2D = preload("res://assets/ui/star_small_full.png")
const SMALL_EMPTY: Texture2D = preload("res://assets/ui/star_small_empty.png")
const STAR_DELAY: float = 0.35
const COUNT_TIME: float = 0.6

var reward_receipt: FieldRewardReceipt
var double_victory_action: Callable
var double_coins_button: Button
var share_button: Button
var _starter_link: Button
var receipt_button: Button
var continue_button: Button
var title_label: Label
var level_label: Label
var time_value: Label
var kills_value: Label
var level_value: Label
var tricks_row: HFlowContainer
var pairs_box: VBoxContainer
var footer_label: Label
var guard_recap: Label
var journey_receipt: Label
var recruit_action: Callable
var recruit_button: Button
var recruit_cancel: Button
var _recruit_row: HBoxContainer
var _confirming_recruit := false
var stars_row: HBoxContainer
var star_rects: Array[TextureRect] = []
var goals_box: VBoxContainer
var new_best_label: Label
var progress: ChapterStrip
var progress_label: Label
var _itinerary: HBoxContainer
var hard_badge: NinePatchRect

var _result: Dictionary = {}
var _panel: PanelContainer
const SupplyPlan := preload("res://ui/screens/supply_plan.gd")
var supply_plan: SupplyPlan
var _report: VBoxContainer
var _scroll: ScrollContainer
var _actions: HBoxContainer
var _rest_button: Button
var _ribbon: PanelContainer
var _goldie: Control
var _anim_tween: Tween
var _star_tween: Tween
var _shown_stars: int = 0
var _double_claimed: bool = false
var _shared: bool = false


func _ready() -> void:
	UiKit.setup_root(self)
	add_child(UiKit.dim(Color(PaletteColors.INK, 0.55)))
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(PANEL_WIDTH, 0)
	add_child(_panel)
	var page := VBoxContainer.new()
	page.add_theme_constant_override(&"separation", 2)
	_panel.add_child(page)
	reward_receipt = FieldRewardReceipt.new()
	reward_receipt.name = "RewardReceipt"
	page.add_child(reward_receipt)
	_scroll = ScrollContainer.new()
	_scroll.name = "ReportScroll"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	page.add_child(_scroll)
	var box := VBoxContainer.new()
	_report = box
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override(&"separation", 2)
	_scroll.add_child(box)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	box.add_child(spacer)

	level_label = UiKit.label("", &"LabelSoft")
	box.add_child(level_label)
	guard_recap = UiKit.wrapped_label("", 0, &"LabelSoft")
	guard_recap.name = "GuardRecap"
	guard_recap.add_theme_font_size_override(&"font_size", 9)
	box.add_child(guard_recap)

	journey_receipt = UiKit.wrapped_label("", 0, &"LabelSoft")
	journey_receipt.name = "JourneyReceipt"
	journey_receipt.add_theme_font_size_override(&"font_size", 9)
	box.add_child(journey_receipt)
	_recruit_row = HBoxContainer.new()
	box.add_child(_recruit_row)
	recruit_cancel = UiKit.button(tr("UI_BACK"), &"ButtonAlt", Vector2(0, 26))
	recruit_cancel.name = "CancelRecruit"
	recruit_cancel.pressed.connect(func() -> void:
		_confirming_recruit = false
		_present_journey()
		recruit_button.grab_focus(true))
	_recruit_row.add_child(recruit_cancel)
	recruit_button = UiKit.button("", &"ButtonAlt", Vector2(0, 26))
	recruit_button.name = "RecruitHero"
	recruit_button.pressed.connect(_recruit)
	recruit_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_recruit_row.add_child(recruit_button)

	# Goldie cheering beside the three stars
	var hero_row := HBoxContainer.new()
	hero_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hero_row.add_theme_constant_override(&"separation", 2)
	box.add_child(hero_row)
	var frames := load("res://assets/sprites/goldie/goldie_frames.tres") as SpriteFrames
	var anim := &"victory" if frames != null and frames.has_animation(&"victory") else &"idle"
	_goldie = UiKit.sprite_box("res://assets/sprites/goldie/goldie_frames.tres", anim, 2)
	var outfit := WardrobeLedger.worn(GameState.current_character())
	if outfit != "default":
		var victory_size := _goldie.custom_minimum_size
		_goldie.free()
		_goldie = OutfitPose.new(GameState.current_character(), outfit, true)
		_goldie.custom_minimum_size = victory_size
		_goldie.name = "VictoryOutfit"
	hero_row.add_child(_goldie)
	stars_row = HBoxContainer.new()
	stars_row.name = "Stars"
	stars_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stars_row.add_theme_constant_override(&"separation", 3)
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hero_row.add_child(stars_row)
	for i in 3:
		var star := UiKit.texture_rect(STAR_EMPTY)
		star.name = "Star%d" % i
		star.pivot_offset = star.size * 0.5
		stars_row.add_child(star)
		star_rects.append(star)

	supply_plan = SupplyPlan.new()
	supply_plan.name = "SupplyPlan"
	supply_plan.hide()
	box.add_child(supply_plan)

	goals_box = VBoxContainer.new()
	goals_box.name = "Goals"
	goals_box.add_theme_constant_override(&"separation", 0)
	box.add_child(goals_box)

	pairs_box = VBoxContainer.new()
	pairs_box.name = "LandedPairs"
	pairs_box.add_theme_constant_override(&"separation", 0)
	box.add_child(pairs_box)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override(&"h_separation", 10)
	grid.add_theme_constant_override(&"v_separation", -2)
	box.add_child(grid)
	time_value = _stat_row(grid, tr("UI_TIME"))
	kills_value = _stat_row(grid, tr("UI_KILLS"))
	level_value = _stat_row(grid, tr("UI_LEVEL"))

	box.add_child(UiKit.label(tr("UI_TRICKS"), &"LabelSoft", HORIZONTAL_ALIGNMENT_LEFT))
	tricks_row = HFlowContainer.new()
	tricks_row.add_theme_constant_override(&"h_separation", 4)
	tricks_row.add_theme_constant_override(&"v_separation", 1)
	tricks_row.custom_minimum_size = Vector2(0, 16)
	box.add_child(tricks_row)

	_itinerary = HBoxContainer.new()
	_itinerary.name = "Itinerary"
	_itinerary.add_theme_constant_override(&"separation", 3)
	page.add_child(_itinerary)
	progress_label = UiKit.label("", &"LabelSoft")
	progress_label.add_theme_font_size_override(&"font_size", 9)
	_itinerary.add_child(progress_label)
	progress = ChapterStrip.new()
	progress.name = "Progress"
	progress.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_itinerary.add_child(progress)

	footer_label = UiKit.wrapped_label("", 0, &"", HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(footer_label)

	share_button = UiKit.button(tr("UI_RESULTS_SHARE"), &"ButtonAlt", Vector2(0, 22))
	share_button.name = "ShareButton"
	share_button.add_theme_font_size_override(&"font_size", 8)
	share_button.clip_text = true
	share_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	share_button.visible = false
	share_button.pressed.connect(_on_share_pressed)
	box.add_child(share_button)

	double_coins_button = UiKit.button("", &"ButtonAlt", Vector2(0, 22))
	double_coins_button.name = "DoubleCoinsButton"
	double_coins_button.add_theme_font_size_override(&"font_size", 8)
	double_coins_button.clip_text = true
	double_coins_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	double_coins_button.visible = false
	double_coins_button.pressed.connect(_on_double_coins_pressed)
	page.add_child(double_coins_button)

	continue_button = UiKit.button(tr("UI_NEXT"))
	continue_button.name = "ContinueButton"
	continue_button.pressed.connect(func() -> void: continue_pressed.emit())
	_actions = HBoxContainer.new()
	_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	_actions.add_theme_constant_override(&"separation", 4)
	_actions.add_child(continue_button)
	continue_button.gui_input.connect(_read_report_key)
	_rest_button = UiKit.button(tr("UI_CAMPAIGN_REST"), &"ButtonAlt", Vector2(46, 26))
	_rest_button.name = "RestButton"
	_rest_button.pressed.connect(func() -> void: rest_pressed.emit())
	_actions.add_child(_rest_button)
	_rest_button.gui_input.connect(_read_report_key)
	if PlayLog.first_visit:
		receipt_button = UiKit.button(tr("UI_FIRST_RECEIPT"), &"ButtonAlt", Vector2(0, 24))
		receipt_button.name = "ReceiptButton"
		receipt_button.add_theme_font_size_override(&"font_size", 9)
		receipt_button.pressed.connect(func() -> void:
			preload("res://ui/pause/first_receipt.gd").present(self, "results"))
		receipt_button.gui_input.connect(_read_report_key)
		page.add_child(receipt_button)
	page.add_child(_actions)

	_ribbon = PanelContainer.new()
	_ribbon.theme_type_variation = &"Ribbon"
	title_label = UiKit.label("", &"LabelLight")
	_ribbon.add_child(title_label)
	add_child(_ribbon)

	hard_badge = NinePatchRect.new()
	hard_badge.name = "HardBadge"
	hard_badge.texture = preload("res://assets/ui/badge_hard.png")
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		hard_badge.set_patch_margin(side, 5)
	hard_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hard_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var badge_text := UiKit.label(tr("UI_HARD_BADGE"), &"LabelLight")
	badge_text.name = "Text"
	hard_badge.add_child(badge_text)
	hard_badge.visible = false
	add_child(hard_badge)

	new_best_label = UiKit.label(tr("UI_NEW_BEST"), &"LabelPop")
	new_best_label.name = "NewBest"
	new_best_label.visible = false
	add_child(new_best_label)

	_apply()
	get_viewport().size_changed.connect(_layout)


## 由 B 線呼叫,傳入這一關的結算資料。
func set_supply_plan(level: StringName, event: LevelEvent, with_shield: bool) -> void:
	supply_plan.setup(level, event, with_shield)
	supply_plan.opener.toggled.connect(_scroll_to_supplies)


func _scroll_to_supplies(open: bool) -> void:
	# Wait for the report to reflow, then put the price descriptions in view
	# without moving keyboard focus or hiding the fixed departure action.
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if open:
		_scroll.scroll_vertical = int(supply_plan.position.y)
	else:
		_scroll.scroll_vertical = 0


func get_supply_plan() -> Dictionary:
	return supply_plan.orders()


func setup(result: Dictionary) -> void:
	_result = result
	_confirming_recruit = false
	if is_node_ready():
		_apply()
	if not _jingle_playing():
		UiKit.play_sfx(&"clear")


func _jingle_playing() -> bool:
	var music := get_node_or_null("/root/Music")
	if music == null or not music.has_method(&"playing_track"):
		return false
	var track: StringName = music.call(&"playing_track")
	return track == &"victory" or track == &"chapter_clear"


func _stat_row(grid: GridContainer, title: String) -> Label:
	grid.add_child(UiKit.label(title, &"LabelSoft", HORIZONTAL_ALIGNMENT_LEFT))
	var v := UiKit.label("-", &"", HORIZONTAL_ALIGNMENT_RIGHT)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(v)
	return v


func stars() -> int:
	return clampi(int(_result.get("stars", 0)), 0, 3)


## 這次結算是第幾章(1 至 GameState.CHAPTER_COUNT)。
static func chapter_of(result: Dictionary) -> int:
	if result.has("chapter"):
		return clampi(int(result["chapter"]), 1, GameState.CHAPTER_COUNT)
	var id := String(result.get("level_id", ""))
	if id.contains("-") and id.split("-")[0].is_valid_int():
		return clampi(int(id.split("-")[0]), 1, GameState.CHAPTER_COUNT)
	return clampi(GameState.chapter, 1, GameState.CHAPTER_COUNT)


## 「第一章」……「第六章」。
static func chapter_short(chapter: int) -> String:
	return TranslationServer.translate("UI_CHAPTER_SHORT_%d" % clampi(chapter, 1, GameState.CHAPTER_COUNT))


## 這次是不是打完了整個遊戲:B 線的 game_complete;舊資料沒有這個鍵時看是不是最後一章的最後一關。
static func is_game_complete(result: Dictionary) -> bool:
	if result.has("game_complete"):
		return bool(result["game_complete"])
	return bool(result.get("is_final", false)) and chapter_of(result) >= GameState.CHAPTER_COUNT


## 打完一章的標題:「第 N 章 完」;打完整個遊戲(game_complete)是「全劇終」。
static func final_title(chapter: int, game_complete: bool = false) -> String:
	if game_complete:
		return TranslationServer.translate("UI_GAME_END")
	return TranslationServer.translate("UI_CHAPTER_END") % chapter_short(chapter)


func has_stars() -> bool:
	return _result.has("stars")


func _apply() -> void:
	var is_final: bool = _result.get("is_final", false)
	reward_receipt.present(_result)
	var guards := int(_result.get("guard_chances", 0))
	var counters := int(_result.get("guard_followups", 0))
	guard_recap.visible = guards > 0
	if guards > 0:
		guard_recap.text = tr("UI_GUARD_RECAP_USED") % [guards, counters] if counters > 0 else tr("UI_GUARD_RECAP_GIVEN") % guards
	_scroll.scroll_vertical = 0
	hard_badge.visible = StringName(str(_result.get("difficulty", "normal"))) == &"hard"
	title_label.text = final_title(chapter_of(_result), is_game_complete(_result)) if is_final else tr("UI_LEVEL_CLEAR")
	var level_name := String(_result.get("level_name", ""))
	level_label.text = tr(level_name) if not level_name.is_empty() else ""
	time_value.text = UiKit.format_time(float(_result.get("time_sec", 0.0)))
	kills_value.text = str(int(_result.get("kills", 0)))
	level_value.text = "%s %d" % [tr("UI_LEVEL_SHORT"), int(_result.get("hero_level", GameState.hero_level))]
	_show_landed_pairs(_result.get("landed_pairs", {}))
	for c in tricks_row.get_children():
		tricks_row.remove_child(c)
		c.queue_free()
	var tricks: Array = _result.get("tricks", [])
	if tricks.is_empty():
		tricks_row.add_child(UiKit.label(tr("UI_NONE"), &"LabelSoft", HORIZONTAL_ALIGNMENT_LEFT))
	for id: Variant in tricks:
		tricks_row.add_child(_trick_chip(StringName(str(id))))
	_rest_button.visible = is_final
	continue_button.custom_minimum_size = Vector2(74, 26) if is_final else UiKit.BUTTON_SIZE
	continue_button.text = tr("UI_NEXT")
	if is_final and is_game_complete(_result):
		continue_button.text = tr("UI_CAMPAIGN_EPILOGUE")
		footer_label.text = tr("UI_CAMPAIGN_HOMECOMING")
	elif is_final:
		var next_chapter := chapter_of(_result) + 1
		continue_button.text = tr("UI_CAMPAIGN_DEPART") % chapter_short(next_chapter)
		footer_label.text = tr("CHAPTER_%d" % next_chapter)
	elif _result.get("next_is_camp", false):
		continue_button.text = tr("UI_LEDGER_ENTER_CAMP")
		footer_label.text = tr("UI_NEXT_CAMP")
	else:
		footer_label.text = ""
		var destination := _following_room()
		if not destination.is_empty():
			continue_button.text = tr("UI_LEDGER_GO_ROOM") % destination
	var equipment_reward: Dictionary = _result.get("equipment_reward", {})
	if not equipment_reward.is_empty():
		footer_label.text += ("\n" if not footer_label.text.is_empty() else "") + EquipmentInventory.reward_text(equipment_reward)
		footer_label.add_theme_font_size_override("font_size", 8)
	footer_label.visible = not footer_label.text.is_empty()
	# stars and goals (v2.2)
	stars_row.visible = has_stars()
	for star in star_rects:
		star.texture = STAR_EMPTY
		star.scale = Vector2.ONE
	_shown_stars = 0
	for c in goals_box.get_children():
		goals_box.remove_child(c)
		c.queue_free()
	var goals: Array = _result.get("star_goals", [])
	for goal: Variant in goals:
		if goal is Dictionary:
			goals_box.add_child(_goal_row(goal))
	goals_box.visible = not goals.is_empty()
	new_best_label.visible = false
	# chapter progress (v2.2)
	var has_progress := _result.has("level_index") and _result.has("level_count") and int(_result["level_count"]) > 0
	_itinerary.visible = has_progress
	progress.visible = has_progress
	progress_label.visible = has_progress
	if has_progress:
		var idx := int(_result["level_index"])
		var total := int(_result["level_count"])
		progress.set_progress(idx, total)
		progress_label.text = tr("UI_CHAPTER_PROGRESS_N") % [chapter_short(chapter_of(_result)), mini(idx + 1, total), total]
	if _result.get("victory", false):
		continue_button.grab_focus(true)
	_double_claimed = false
	_shared = false
	_refresh_double_coins()
	_refresh_share_button()
	_present_journey()
	_layout()
	_start_show.call_deferred()


static func build_share_text(result: Dictionary, hero_id: StringName = &"", skin_id: String = "") -> String:
	var hero := Characters.valid_id(hero_id) if hero_id != &"" else GameState.current_character()
	var resolved_skin := skin_id if not skin_id.is_empty() else WardrobeLedger.worn(hero)
	var skin_data := WardrobeService.skin_data(resolved_skin)
	var skin_name := String(TranslationServer.translate(str(skin_data.get("name_key", "UI_SKIN_DEFAULT"))))
	var level_key := String(result.get("level_name", ""))
	var stage_label := String(TranslationServer.translate(level_key)) if not level_key.is_empty() else String(result.get("level_id", "1-1"))
	var star_count := clampi(int(result.get("stars", 3)), 0, 3)
	var star_badge := "★".repeat(maxi(1, star_count))
	var elapsed := UiKit.format_time(float(result.get("time_sec", 0.0)))
	var kills := int(result.get("kills", 0))
	return String(TranslationServer.translate("UI_RESULTS_SHARE_FMT")) % [
		stage_label,
		star_badge,
		Characters.display_name(hero),
		skin_name,
		elapsed,
		kills,
	]


const SHARE_CARD_SIZE := Vector2i(360, 480)
const SHARE_ART_RECT := Rect2i(26, 70, 308, 176)
var last_share_card_path: String = ""


static func _hero_banner_image(hero: StringName, skin_id: String) -> Image:
	var active_rt := RoundTableHeroes.active_hero()
	var tex: Texture2D = RoundTableHeroes.banner_texture(active_rt) if active_rt != &"" else null
	if tex == null:
		tex = WardrobeService.custom_art_texture(skin_id)
	if tex == null:
		var art_key := String(hero) if Characters.IDS.find(hero) >= 3 else String(Characters.archetype(hero))
		var path := "res://assets/illustrated/class_codex/%s.webp" % art_key
		if ResourceLoader.exists(path):
			tex = load(path) as Texture2D
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null or img.is_empty():
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	return img


static func _draw_frame_rect(img: Image, rect: Rect2i, border: int, color: Color) -> void:
	img.fill_rect(Rect2i(rect.position.x, rect.position.y, rect.size.x, border), color)
	img.fill_rect(Rect2i(rect.position.x, rect.end.y - border, rect.size.x, border), color)
	img.fill_rect(Rect2i(rect.position.x, rect.position.y, border, rect.size.y), color)
	img.fill_rect(Rect2i(rect.end.x - border, rect.position.y, border, rect.size.y), color)


static func export_share_card_png(result: Dictionary, out_path: String = "",
		hero_id: StringName = &"", skin_id: String = "") -> Dictionary:
	var hero := Characters.valid_id(hero_id) if hero_id != &"" else GameState.current_character()
	var resolved_skin := skin_id if not skin_id.is_empty() else WardrobeLedger.worn(hero)
	var accent := WardrobeService.accent_color(resolved_skin)
	var star_count := clampi(int(result.get("stars", 3)), 0, 3)
	var stage_slug := String(result.get("level_id", "victory")).replace("/", "_").replace(":", "_")
	var target := out_path if not out_path.is_empty() else "user://shares/victory_%s.png" % stage_slug
	var abs_target := ProjectSettings.globalize_path(target)
	DirAccess.make_dir_recursive_absolute(abs_target.get_base_dir())

	var card := Image.create(SHARE_CARD_SIZE.x, SHARE_CARD_SIZE.y, false, Image.FORMAT_RGBA8)
	card.fill(Color("102427"))
	# Double brass border + warm royal parchment interior folio.
	_draw_frame_rect(card, Rect2i(6, 6, SHARE_CARD_SIZE.x - 12, SHARE_CARD_SIZE.y - 12), 3, Color("e2b968"))
	_draw_frame_rect(card, Rect2i(12, 12, SHARE_CARD_SIZE.x - 24, SHARE_CARD_SIZE.y - 24), 2, Color("8a6a38"))
	card.fill_rect(Rect2i(16, 16, SHARE_CARD_SIZE.x - 32, SHARE_CARD_SIZE.y - 32), Color("f2e4c4"))
	# Top royal emerald heraldry ribbon.
	card.fill_rect(Rect2i(16, 16, SHARE_CARD_SIZE.x - 32, 42), Color("173a3e"))
	card.fill_rect(Rect2i(16, 56, SHARE_CARD_SIZE.x - 32, 3), Color("e2b968"))
	card.fill_rect(Rect2i(132, 26, 96, 6), Color("f5d27a"))
	card.fill_rect(Rect2i(96, 38, 168, 4), accent.lightened(0.25))

	# Framed painted hero/skin illustration window.
	card.fill_rect(SHARE_ART_RECT.grow(4), Color("7a5b2e"))
	card.fill_rect(SHARE_ART_RECT.grow(2), Color("e5be6d"))
	var hero_img := _hero_banner_image(hero, resolved_skin)
	if hero_img != null:
		var scale_f := maxf(float(SHARE_ART_RECT.size.x) / float(hero_img.get_width()),
				float(SHARE_ART_RECT.size.y) / float(hero_img.get_height()))
		var rw := maxi(SHARE_ART_RECT.size.x, int(ceil(float(hero_img.get_width()) * scale_f)))
		var rh := maxi(SHARE_ART_RECT.size.y, int(ceil(float(hero_img.get_height()) * scale_f)))
		hero_img.resize(rw, rh, Image.INTERPOLATE_LANCZOS)
		var crop := Rect2i((rw - SHARE_ART_RECT.size.x) / 2, (rh - SHARE_ART_RECT.size.y) / 2,
				SHARE_ART_RECT.size.x, SHARE_ART_RECT.size.y)
		card.blit_rect(hero_img, crop, SHARE_ART_RECT.position)
	else:
		card.fill_rect(SHARE_ART_RECT, Color("1d4547"))

	# Three royal star emblems.
	var star_full := STAR_FULL.get_image()
	var star_empty := STAR_EMPTY.get_image()
	if star_full != null and star_empty != null:
		if star_full.is_compressed():
			star_full.decompress()
		if star_empty.is_compressed():
			star_empty.decompress()
		star_full.convert(Image.FORMAT_RGBA8)
		star_empty.convert(Image.FORMAT_RGBA8)
		star_full.resize(44, 44, Image.INTERPOLATE_NEAREST)
		star_empty.resize(44, 44, Image.INTERPOLATE_NEAREST)
		for i in 3:
			var s_img := star_full if i < star_count else star_empty
			var sx := 86 + i * 72
			var sy := 262 if i != 1 else 254
			card.blend_rect(s_img, Rect2i(Vector2i.ZERO, s_img.get_size()), Vector2i(sx, sy))

	# Bottom Camelot royal crest seal (heraldic fallback for headless mode).
	var plaque := Rect2i(26, 326, 308, 118)
	card.fill_rect(plaque, Color("163438"))
	_draw_frame_rect(card, plaque, 2, Color("e2b968"))
	_draw_frame_rect(card, plaque.grow(-6), 1, Color("6c8a84"))
	var crest_tex := load("res://assets/app_icon/icon.png") as Texture2D
	if crest_tex != null:
		var crest := crest_tex.get_image()
		if crest != null and not crest.is_empty():
			if crest.is_compressed():
				crest.decompress()
			crest.convert(Image.FORMAT_RGBA8)
			crest.resize(82, 82, Image.INTERPOLATE_LANCZOS)
			card.fill_rect(Rect2i(137, 342, 86, 86), Color("e2b968"))
			card.blit_rect(crest, Rect2i(Vector2i.ZERO, crest.get_size()), Vector2i(139, 344))
	card.convert(Image.FORMAT_RGB8)

	var err := card.save_png(abs_target)
	if err != OK:
		return {"ok": false, "reason": "save_failed", "err": err, "path": abs_target}
	var bytes := 0
	var f := FileAccess.open(abs_target, FileAccess.READ)
	if f != null:
		bytes = f.get_length()
		f.close()
	return {"ok": true, "path": abs_target, "user_path": target, "size": SHARE_CARD_SIZE, "bytes": bytes}


## Renders a print-grade 360x480 Victory Share Card PNG with real trilingual StoryDisplay/StorySans
## typography on GPU devices (OpenGL/Vulkan/Metal), falling back cleanly to export_share_card_png in headless mode.
static func export_share_card_live(host: Node, result: Dictionary, out_path: String = "",
		hero_id: StringName = &"", skin_id: String = "") -> Dictionary:
	if host == null or not host.is_inside_tree() or DisplayServer.get_name() == "headless":
		return export_share_card_png(result, out_path, hero_id, skin_id)
	var hero := Characters.valid_id(hero_id) if hero_id != &"" else GameState.current_character()
	var resolved_skin := skin_id if not skin_id.is_empty() else WardrobeLedger.worn(hero)
	var skin_data := WardrobeService.skin_data(resolved_skin)
	var skin_name := String(TranslationServer.translate(str(skin_data.get("name_key", "UI_SKIN_DEFAULT"))))
	var level_key := String(result.get("level_name", ""))
	var stage_label := String(TranslationServer.translate(level_key)) if not level_key.is_empty() else String(result.get("level_id", "1-1"))
	var star_count := clampi(int(result.get("stars", 3)), 0, 3)
	var elapsed := UiKit.format_time(float(result.get("time_sec", 0.0)))
	var kills := int(result.get("kills", 0))
	var stage_slug := String(result.get("level_id", "victory")).replace("/", "_").replace(":", "_")
	var target := out_path if not out_path.is_empty() else "user://shares/victory_%s.png" % stage_slug
	var abs_target := ProjectSettings.globalize_path(target)
	DirAccess.make_dir_recursive_absolute(abs_target.get_base_dir())

	var display_font := load("res://assets/fonts/StoryDisplay.tres") as Font
	var body_font := load("res://assets/fonts/StorySans.otf") as Font
	var vp := SubViewport.new()
	vp.size = SHARE_CARD_SIZE
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
	host.add_child(vp)

	var root := Control.new()
	root.size = Vector2(SHARE_CARD_SIZE)
	vp.add_child(root)

	var outer := Panel.new()
	outer.size = Vector2(SHARE_CARD_SIZE)
	var outer_style := StyleBoxFlat.new()
	outer_style.bg_color = Color("102427")
	outer_style.border_color = Color("e2b968")
	outer_style.set_border_width_all(4)
	outer.add_theme_stylebox_override(&"panel", outer_style)
	root.add_child(outer)

	var folio := Panel.new()
	folio.position = Vector2(12, 12)
	folio.size = Vector2(SHARE_CARD_SIZE.x - 24, SHARE_CARD_SIZE.y - 24)
	var folio_style := StyleBoxFlat.new()
	folio_style.bg_color = Color("f2e4c4")
	folio_style.border_color = Color("8a6a38")
	folio_style.set_border_width_all(2)
	folio_style.set_corner_radius_all(4)
	folio.add_theme_stylebox_override(&"panel", folio_style)
	root.add_child(folio)

	# Header band with game title & stage name
	var header := Panel.new()
	header.position = Vector2(14, 14)
	header.size = Vector2(SHARE_CARD_SIZE.x - 28, 56)
	var hdr_style := StyleBoxFlat.new()
	hdr_style.bg_color = Color("173a3e")
	hdr_style.border_color = Color("e2b968")
	hdr_style.border_width_bottom = 3
	header.add_theme_stylebox_override(&"panel", hdr_style)
	root.add_child(header)

	var title_lbl := Label.new()
	title_lbl.text = TranslationServer.translate("GAME_TITLE")
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.position = Vector2(14, 18)
	title_lbl.size = Vector2(SHARE_CARD_SIZE.x - 28, 28)
	if display_font != null:
		title_lbl.add_theme_font_override(&"font", display_font)
	title_lbl.add_theme_font_size_override(&"font_size", 20)
	title_lbl.add_theme_color_override(&"font_color", Color("ffeaad"))
	root.add_child(title_lbl)

	var stage_lbl := Label.new()
	stage_lbl.text = stage_label
	stage_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage_lbl.position = Vector2(14, 46)
	stage_lbl.size = Vector2(SHARE_CARD_SIZE.x - 28, 20)
	if body_font != null:
		stage_lbl.add_theme_font_override(&"font", body_font)
	stage_lbl.add_theme_font_size_override(&"font_size", 12)
	stage_lbl.add_theme_color_override(&"font_color", Color("cfe8dc"))
	root.add_child(stage_lbl)

	# Painted Hero / Skin Illustration Window
	var art_frame := Panel.new()
	art_frame.position = Vector2(24, 80)
	art_frame.size = Vector2(312, 182)
	var af_style := StyleBoxFlat.new()
	af_style.bg_color = Color("1d4547")
	af_style.border_color = Color("e2b968")
	af_style.set_border_width_all(3)
	art_frame.add_theme_stylebox_override(&"panel", af_style)
	root.add_child(art_frame)

	var active_rt := RoundTableHeroes.active_hero()
	var art_tex: Texture2D = RoundTableHeroes.banner_texture(active_rt) if active_rt != &"" else null
	if art_tex == null:
		art_tex = WardrobeService.custom_art_texture(resolved_skin)
	if art_tex == null:
		var art_key := String(hero) if Characters.IDS.find(hero) >= 3 else String(Characters.archetype(hero))
		var path := "res://assets/illustrated/class_codex/%s.webp" % art_key
		if ResourceLoader.exists(path):
			art_tex = load(path) as Texture2D
	if art_tex != null:
		var art_rect := TextureRect.new()
		art_rect.texture = art_tex
		art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art_rect.position = Vector2(27, 83)
		art_rect.size = Vector2(306, 176)
		root.add_child(art_rect)

	# Three Royal Star Emblems
	for i in 3:
		var star := TextureRect.new()
		star.texture = STAR_FULL if i < star_count else STAR_EMPTY
		star.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.position = Vector2(88 + i * 70, 274 if i != 1 else 266)
		star.size = Vector2(44, 44)
		root.add_child(star)

	# Bottom Royal Plaque with Crest Seal + Crisp Trilingual Run Stats
	var plaque := Panel.new()
	plaque.position = Vector2(24, 330)
	plaque.size = Vector2(312, 122)
	var pq_style := StyleBoxFlat.new()
	pq_style.bg_color = Color("163438")
	pq_style.border_color = Color("e2b968")
	pq_style.set_border_width_all(2)
	pq_style.set_corner_radius_all(4)
	plaque.add_theme_stylebox_override(&"panel", pq_style)
	root.add_child(plaque)

	var seal_tex := load("res://assets/app_icon/icon.png") as Texture2D
	if seal_tex != null:
		var seal_frame := Panel.new()
		seal_frame.position = Vector2(38, 348)
		seal_frame.size = Vector2(78, 78)
		var sf_style := StyleBoxFlat.new()
		sf_style.bg_color = Color("102427")
		sf_style.border_color = Color("e2b968")
		sf_style.set_border_width_all(2)
		seal_frame.add_theme_stylebox_override(&"panel", sf_style)
		root.add_child(seal_frame)
		var seal := TextureRect.new()
		seal.texture = seal_tex
		seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		seal.position = Vector2(40, 350)
		seal.size = Vector2(74, 74)
		root.add_child(seal)

	var stats_box := VBoxContainer.new()
	stats_box.position = Vector2(128, 342)
	stats_box.size = Vector2(198, 98)
	stats_box.add_theme_constant_override(&"separation", 4)
	root.add_child(stats_box)

	var hero_lbl := Label.new()
	hero_lbl.text = RoundTableHeroes.display_name(active_rt) if active_rt != &"" else "%s · %s" % [Characters.display_name(hero), skin_name]
	hero_lbl.clip_text = true
	if body_font != null:
		hero_lbl.add_theme_font_override(&"font", body_font)
	hero_lbl.add_theme_font_size_override(&"font_size", 14)
	hero_lbl.add_theme_color_override(&"font_color", Color("ffeaad"))
	stats_box.add_child(hero_lbl)

	var time_lbl := Label.new()
	time_lbl.text = "%s  %s" % [TranslationServer.translate("UI_TIME"), elapsed]
	if body_font != null:
		time_lbl.add_theme_font_override(&"font", body_font)
	time_lbl.add_theme_font_size_override(&"font_size", 13)
	time_lbl.add_theme_color_override(&"font_color", Color("e4f2eb"))
	stats_box.add_child(time_lbl)

	var kills_lbl := Label.new()
	kills_lbl.text = "%s  %d" % [TranslationServer.translate("UI_KILLS"), kills]
	if body_font != null:
		kills_lbl.add_theme_font_override(&"font", body_font)
	kills_lbl.add_theme_font_size_override(&"font_size", 13)
	kills_lbl.add_theme_color_override(&"font_color", Color("9be4b7"))
	stats_box.add_child(kills_lbl)

	var tag_lbl := Label.new()
	tag_lbl.text = "#DoggyKnight"
	if body_font != null:
		tag_lbl.add_theme_font_override(&"font", body_font)
	tag_lbl.add_theme_font_size_override(&"font_size", 11)
	tag_lbl.add_theme_color_override(&"font_color", Color("d8c493"))
	stats_box.add_child(tag_lbl)

	await host.get_tree().process_frame
	await host.get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	vp.queue_free()
	if img == null or img.is_empty():
		return export_share_card_png(result, out_path, hero_id, skin_id)
	img.convert(Image.FORMAT_RGB8)
	var err := img.save_png(abs_target)
	if err != OK:
		return {"ok": false, "reason": "save_failed", "err": err, "path": abs_target}
	var bytes := 0
	var f := FileAccess.open(abs_target, FileAccess.READ)
	if f != null:
		bytes = f.get_length()
		f.close()
	return {"ok": true, "path": abs_target, "user_path": target, "size": SHARE_CARD_SIZE, "bytes": bytes}


func offer_starter(open: Callable) -> void:
	if is_instance_valid(_starter_link):
		return
	# Append to the report without intercepting Continue or moving focus.
	_starter_link = UiKit.button(tr("UI_VALUE_REPORT"), &"ButtonAlt", Vector2(0, 24))
	_starter_link.name = "ReportStarter"
	_starter_link.add_theme_font_size_override("font_size", 9)
	_starter_link.pressed.connect(open)
	_report.add_child(_starter_link)
	_layout.call_deferred()


func retire_starter() -> void:
	if is_instance_valid(_starter_link):
		_starter_link.disabled = true
		_starter_link.hide()
		continue_button.grab_focus()
		_layout.call_deferred()


func _refresh_share_button() -> void:
	if share_button == null:
		return
	var show_share := bool(_result.get("victory", false))
	share_button.visible = show_share and receipt_button == null
	if receipt_button != null:
		receipt_button.visible = show_share
	share_button.disabled = _shared
	share_button.text = tr("UI_RESULTS_SHARED") if _shared else tr("UI_RESULTS_SHARE")


func _on_share_pressed() -> void:
	if _shared or share_button == null or not share_button.visible:
		return
	_shared = true
	var summary := build_share_text(_result)
	DisplayServer.clipboard_set(summary)
	share_button.text = tr("UI_RESULTS_SHARED")
	share_button.disabled = true
	UiKit.play_fanfare(&"victory")
	_export_share_async()


func _export_share_async() -> void:
	var card_res := await export_share_card_live(self, _result)
	if bool(card_res.get("ok", false)):
		last_share_card_path = str(card_res.get("path", ""))


func _victory_coins() -> int:
	var eq: Dictionary = _result.get("equipment_reward", {})
	return maxi(0, int(eq.get("coins", 0)))


func _refresh_double_coins() -> void:
	if double_coins_button == null:
		return
	var base_coins := _victory_coins()
	var eligible: bool = bool(_result.get("victory", false)) and base_coins > 0 and not bool(_result.get("save_pending", false))
	if _double_claimed:
		double_coins_button.visible = true
		double_coins_button.disabled = true
		return
	var offered: bool = eligible and RewardedAdService.can_offer(GameState.profile, RewardedAdService.PLACEMENT_DOUBLE_VICTORY)
	double_coins_button.visible = offered
	double_coins_button.disabled = not offered
	if offered:
		var rem := RewardedAdService.remaining_today(RewardedAdService.PLACEMENT_DOUBLE_VICTORY)
		var key := "UI_RESULTS_DOUBLE_COINS_VIP" if RewardedAdService.is_ad_free(GameState.profile) else "UI_RESULTS_DOUBLE_COINS_AD"
		double_coins_button.text = tr(key) % [base_coins, rem]


func _on_double_coins_pressed() -> void:
	if _double_claimed or not double_coins_button.visible or double_coins_button.disabled:
		return
	var base_coins := _victory_coins()
	if base_coins <= 0:
		return
	double_coins_button.disabled = true
	var res: Dictionary
	if double_victory_action.is_valid():
		res = double_victory_action.call(base_coins)
	else:
		var snap := {"profile": GameState.profile, "equipment": GameState.equipment}
		res = RewardedAdService.claim_double_victory(snap, base_coins, PlatformAds.ENABLED, false)
	if bool(res.get("ok", false)):
		_double_claimed = true
		UiKit.play_sfx(&"pickup")
		double_coins_button.text = tr("UI_RESULTS_DOUBLE_COINS_CLAIMED") % int(res.get("coins", base_coins))
	elif str(res.get("reason", "")) == "wallet_full":
		double_coins_button.text = tr("UI_RESULTS_DOUBLE_COINS_FULL")
	else:
		double_coins_button.disabled = false
	_layout()


## Resolve the actual campaign sequence. Untagged and legacy results retain the generic action.
func _following_room() -> String:
	if not _result.has("level_index") or not _result.has("level_id"):
		return ""
	var chapter := load("res://data/levels/chapter_%d.tres" % chapter_of(_result)) as ChapterData
	var index := int(_result.level_index)
	var current := chapter.get_level(index)
	var next := chapter.get_level(index + 1)
	if current == null or current.id != StringName(str(_result.level_id)) or next == null:
		return ""
	return tr(next.display_name)


func _read_report_key(event: InputEvent) -> void:
	var direction := 0
	if event.is_action_pressed(&"ui_page_down", true):
		direction = 1
	elif event.is_action_pressed(&"ui_page_up", true):
		direction = -1
	if direction != 0:
		_scroll.scroll_vertical += direction * maxi(12, floori(_scroll.size.y) - 12)
		get_viewport().set_input_as_handled()


func _goal_row(goal: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 3)
	var met: bool = goal.get("met", false)
	var icon := UiKit.texture_rect(SMALL_FULL if met else SMALL_EMPTY)
	var icon_box := CenterContainer.new()
	icon_box.add_child(icon)
	row.add_child(icon_box)
	var text := String(goal.get("text", ""))
	if text.is_empty():
		text = tr(String(goal.get("key", "")))
	var gap := ""
	if not met and goal.has("value"):
		var limit := int(goal.value)
		match String(goal.get("key", "")):
			StarRating.KEY_TIME:
				var seconds := float(_result.get("time_sec", 0.0)) - limit
				if seconds > 0.0:
					gap = tr("UI_LEDGER_TIME_OVER") % (ceilf(snappedf(seconds * 10.0, 0.000001)) / 10.0)
			StarRating.KEY_DAMAGE, StarRating.KEY_NO_DAMAGE:
				if _result.has("damage_taken"):
					var damage := int(_result.damage_taken)
					text = tr("UI_LEDGER_DAMAGE_LIMIT") % [damage, limit]
					if damage > limit:
						gap = tr("UI_LEDGER_DAMAGE_OVER") % (damage - limit)
	var l := UiKit.label(text, &"" if met else &"LabelSoft", HORIZONTAL_ALIGNMENT_LEFT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_font_size_override(&"font_size", 9)
	l.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	row.add_child(l)
	if not gap.is_empty():
		var note := UiKit.label(gap, &"", HORIZONTAL_ALIGNMENT_RIGHT)
		note.name = "MissedBy"
		note.size_flags_horizontal = Control.SIZE_SHRINK_END
		note.add_theme_font_size_override(&"font_size", 8)
		note.add_theme_color_override(&"font_color", Color("79432d"))
		row.add_child(note)
	return row


## 星星、數字、新紀錄的演出(setup 之後下一格開始;測試可以先讀到最終數值)。
func _start_show() -> void:
	if not is_inside_tree():
		return
	if _anim_tween != null and _anim_tween.is_valid():
		_anim_tween.kill()
	if _star_tween != null and _star_tween.is_valid():
		_star_tween.kill()
	_panel.pivot_offset = _panel.size * 0.5
	_panel.scale = Vector2.ONE
	_anim_tween = create_tween()
	if reward_receipt.visible:
		# The player can depart immediately. Keep hit targets fixed during the reveal.
		reward_receipt.self_modulate = Color("d3be90")
		_anim_tween.tween_property(reward_receipt, "self_modulate", Color.WHITE, 0.18)
	else:
		_panel.scale = Vector2(0.85, 0.85)
		_anim_tween.tween_property(_panel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# Legacy summaries have no star reveal. Keep their final numbers visible.
	if has_stars():
		var time_sec := float(_result.get("time_sec", 0.0))
		var kills := int(_result.get("kills", 0))
		_anim_tween.parallel().tween_method(func(v: float) -> void: time_value.text = UiKit.format_time(v),
				0.0, time_sec, COUNT_TIME).set_delay(0.1)
		_anim_tween.parallel().tween_method(func(v: float) -> void: kills_value.text = str(int(round(v))),
				0.0, float(kills), COUNT_TIME).set_delay(0.1)
	# 星星與新紀錄另用一條時間線,和數字遞增同時進行
	var seq := create_tween()
	seq.tween_interval(0.3)
	if has_stars():
		for i in stars():
			if i > 0:
				seq.tween_interval(STAR_DELAY)
			seq.tween_callback(_light_star.bind(i))
	if _result.get("new_best", false):
		seq.tween_interval(0.3)
		seq.tween_callback(_show_new_best)
	if _result.get("is_final", false):
		seq.tween_callback(_final_confetti)
	_star_tween = seq


func _light_star(i: int) -> void:
	if i >= star_rects.size():
		return
	var star := star_rects[i]
	star.texture = STAR_FULL
	star.pivot_offset = star.size * 0.5
	star.scale = Vector2(0.82, 0.82)
	var t := create_tween()
	t.tween_property(star, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_shown_stars = i + 1
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.call(&"play", &"star", 0.0, 1.0 + 0.12 * i)
	Haptics.play(&"light")
	var fx := STAR_BURST.instantiate() as Node2D
	fx.z_index = 0
	fx.position = star.position + star.size * 0.5
	stars_row.add_child(fx)


## 目前已經亮起的星星數(測試用)。
func shown_stars() -> int:
	return _shown_stars


func _show_new_best() -> void:
	new_best_label.visible = true
	_layout()
	new_best_label.pivot_offset = new_best_label.size * 0.5
	new_best_label.scale = Vector2(0.2, 0.2)
	new_best_label.rotation = -0.15
	var t := create_tween()
	t.tween_property(new_best_label, "scale", Vector2(1.3, 1.3), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(new_best_label, "scale", Vector2.ONE, 0.1)
	t.tween_property(new_best_label, "scale", Vector2(1.08, 1.08), 0.4).set_trans(Tween.TRANS_SINE)
	t.tween_property(new_best_label, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_SINE)
	UiKit.play_sfx(&"perfect")


func _final_confetti() -> void:
	var safe := SafeArea.get_safe_rect()
	for x: float in [safe.position.x + 12, safe.end.x - 12]:
		var fx := CONFETTI.instantiate() as CPUParticles2D
		fx.position = Vector2(x, safe.position.y + safe.size.y * 0.25)
		fx.direction = Vector2(0.5 if x < safe.get_center().x else -0.5, -1)
		# Keep confetti off the numbers being read.
		fx.z_index = 0
		add_child(fx)
		move_child(fx, _panel.get_index())


func _show_landed_pairs(counts: Dictionary) -> void:
	for child in pairs_box.get_children():
		pairs_box.remove_child(child)
		child.queue_free()
	pairs_box.hide()
	for id in AttackTechniques.PAIR_IDS:
		var count := int(counts.get(id, 0))
		if count <= 0:
			continue
		if not pairs_box.visible:
			pairs_box.show()
			pairs_box.add_child(UiKit.label(tr("UI_LANDED_PAIRS"), &"LabelSoft", HORIZONTAL_ALIGNMENT_LEFT))
		var row := HBoxContainer.new()
		row.name = id
		row.add_theme_constant_override(&"separation", 3)
		var mark := AtlasTexture.new()
		mark.atlas = AttackTechniques.MARKS
		mark.region = AttackTechniques.mark_region(id)
		row.add_child(_report_icon(mark, 18))
		var title := UiKit.label(tr("PAIR_%s" % String(id).to_upper()), &"", HORIZONTAL_ALIGNMENT_LEFT)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(title)
		row.add_child(UiKit.label(tr("UI_PAIR_COUNT") % count, &"", HORIZONTAL_ALIGNMENT_RIGHT))
		pairs_box.add_child(row)


func _report_icon(texture: Texture2D, side: int) -> TextureRect:
	var icon := UiKit.texture_rect(null)
	icon.texture = texture
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.custom_minimum_size = Vector2(side, side)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return icon


func _trick_chip(id: StringName) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 1)
	var card := TrickDeck.load_trick(id)
	if card != null and card.icon != null:
		if AttackTechniques.IDS.has(id):
			row.add_child(_report_icon(card.icon, 16))
		else:
			row.add_child(UiKit.texture_rect(card.icon))
	var key := "TRICK_%s_NAME" % String(id).to_upper()
	row.add_child(UiKit.label(tr(key) if tr(key) != key else String(id), &"", HORIZONTAL_ALIGNMENT_LEFT))
	return row


func _process(_delta: float) -> void:
	_layout()


func _layout() -> void:
	if not is_inside_tree():
		return
	var safe := SafeArea.get_safe_rect()
	_ribbon.size = _ribbon.get_minimum_size()
	# Keep both actions on screen, even when long trick lists and equipment drops need scrolling.
	var border := _panel.get_theme_stylebox(&"panel").get_minimum_size().y
	var reserved := ceilf(_ribbon.size.y * 0.5) + border + _actions.get_combined_minimum_size().y + 6.0
	if receipt_button != null and receipt_button.visible:
		reserved += receipt_button.get_combined_minimum_size().y + 2.0
	if double_coins_button != null and double_coins_button.visible:
		reserved += double_coins_button.get_combined_minimum_size().y + 2.0
	if _itinerary.visible:
		reserved += _itinerary.get_combined_minimum_size().y + 2.0
	var report_height := minf(_report.get_combined_minimum_size().y, maxf(1, safe.size.y - reserved))
	# Use the existing report height so the departure action stays anchored.
	var receipt_height := reward_receipt.get_combined_minimum_size().y + 2.0 if reward_receipt.visible else 0.0
	_scroll.custom_minimum_size.y = maxf(1.0, report_height - receipt_height)
	_panel.size = _panel.get_combined_minimum_size()
	var total := Vector2(_panel.size.x, _panel.size.y + _ribbon.size.y * 0.5)
	var pos := UiKit.center_in(safe, total)
	_ribbon.position = Vector2(floorf(safe.get_center().x - _ribbon.size.x * 0.5), pos.y)
	_panel.position = Vector2(pos.x, pos.y + floorf(_ribbon.size.y * 0.5))
	_panel.pivot_offset = _panel.size * 0.5
	if hard_badge.visible:
		var text := hard_badge.get_node(^"Text") as Label
		text.size = text.get_minimum_size()
		hard_badge.size = Vector2(text.size.x + 10.0, 16.0)
		text.position = Vector2(5, 1)
		hard_badge.position = Vector2(floorf(_panel.position.x + _panel.size.x - hard_badge.size.x + 4.0),
				floorf(_panel.position.y - 6.0))
	if new_best_label.visible:
		new_best_label.size = new_best_label.get_minimum_size()
		var anchor := stars_row.get_global_rect()
		new_best_label.position = Vector2(floorf(minf(anchor.end.x - new_best_label.size.x * 0.4,
				safe.end.x - new_best_label.size.x - 2)), floorf(anchor.position.y - new_best_label.size.y * 0.6))
		new_best_label.modulate.a = 1.0 if _scroll.get_global_rect().encloses(new_best_label.get_global_rect()) else 0.0


func _present_journey() -> void:
	var reward: Dictionary = _result.get("journey_reward", {})
	journey_receipt.text = ""
	if not reward.is_empty():
		journey_receipt.text = tr("UI_JOURNEY_RESULT") % [int(reward.shards), Characters.display_name(reward.character_id), int(reward.mastery)]
		if reward.get("rank_up", false):
			journey_receipt.text += "\n" + tr("UI_JOURNEY_RANK_UP") % tr(JourneyProgression.RULES.mastery_keys[JourneyProgression.rank_for(int(reward.mastery))])
	var growth: Array = _result.get("growth_rewards", [])
	for milestone_reward: Dictionary in growth:
		journey_receipt.text += "\n" + tr("UI_SHOP_RESULT_FUND") % [milestone_reward.stage, CommerceCatalog.reward_copy(milestone_reward.reward)]
	var goal := str(_result.get("journey_goal", ""))
	var id := StringName(_result.get("recruit_target", &""))
	_recruit_row.hide()
	recruit_cancel.visible = _confirming_recruit
	if id != &"" and recruit_action.is_valid():
		var cost := Characters.get_data(id).shards
		var balance := int(GameState.profile.hero_shards)
		goal = tr("UI_RECRUIT_BALANCE") % [Characters.display_name(id), balance, cost]
		if balance < cost:
			goal += "\n" + JourneyProgression.shard_clear_hint(GameState.profile, cost)
		else:
			recruit_button.text = tr("UI_RECRUIT_SPEND") % cost
			if _confirming_recruit:
				goal = tr("UI_RECRUIT_AFTER") % [Characters.display_name(id), balance, balance - cost]
				recruit_button.text = tr("UI_CHAR_CONFIRM_UNLOCK")
			_recruit_row.show()
	if goal != "":
		journey_receipt.text += ("\n" if journey_receipt.text != "" else "") + goal
	if _result.get("save_pending", false):
		show_save_error()
	journey_receipt.visible = journey_receipt.text != ""

func _recruit() -> void:
	var id := StringName(_result.get("recruit_target", &""))
	if not recruit_button.is_visible_in_tree() or id == &"" or not recruit_action.is_valid():
		return
	if not _confirming_recruit:
		_confirming_recruit = true
		_present_journey()
		return
	var result: Dictionary = recruit_action.call(id)
	if result.get("ok", false):
		_confirming_recruit = false
		_result["recruit_target"] = &""
		_result["journey_goal"] = tr("UI_RECRUIT_JOINED") % [Characters.display_name(id), int(result.balance)]
		_present_journey()
		continue_button.grab_focus(true)
	elif result.get("reason") == "save_failed":
		recruit_button.text = tr("UI_RECRUIT_RETRY") % Characters.get_data(id).shards

func show_save_error() -> void:
	_recruit_row.hide()
	journey_receipt.text = tr("UI_JOURNEY_SAVE_PENDING")
	journey_receipt.show()
	continue_button.text = tr("UI_CHAR_RETRY_SAVE")
