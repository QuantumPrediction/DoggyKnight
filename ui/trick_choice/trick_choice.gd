class_name TrickChoiceMenu
extends "res://ui/common/choice_card_menu.gd"
## 升級選把戲(C9,DEV_PLAN 4.4、4.9)。B 線把它放在第 20 層 CanvasLayer。
##
## 聽 EventBus.trick_offered(options: Array[TrickData]),顯示三張卡片(圖示、名稱、一行說明)。
## 玩家點一張 → 發 EventBus.trick_chosen(id) 並隱藏。遊戲暫停中也能操作(PROCESS_MODE_ALWAYS)。
## 卡片出現後短暫不接受點擊,避免玩家原本按著畫面的手指一放開就誤選。
## 按鈕從入場起固定不動。圖章旁列出本次升級及合招，數值取自正式技能。
## v2.4(CV1):TrickData.is_evolution 的卡片是金色的「進化!」樣式:金色卡片、金色緞帶標記、
## 大圖示下面顯示合成它的兩個把戲小圖示(甲 + 乙),卡片會閃金光。

const FIELD_NOTES := preload("res://ui/trick_choice/trick_field_notes.gd")
const ABILITY_TUNING: AbilityTuning = preload("res://data/player/ability_tuning.tres")
const INPUT_DELAY: float = 0.35
const CARD_SIZE: Vector2 = Vector2(168, 54)
const CARD_GAP: float = 6.0

var progression: RunProgression
var _ids: Array[StringName] = []
var _title: PanelContainer
var _title_label: Label
var _emblem: TextureRect
var _box: Control


func _ready() -> void:
	UiKit.setup_root(self)
	# 根節點不攔觸控;打開時由半透明底色(dim)擋住後面的點擊,隱藏時完全不影響 A 線的搖桿。
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(UiKit.dim())
	_box = Control.new()
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_box)
	_title = PanelContainer.new()
	_title.theme_type_variation = &"Ribbon"
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_label = UiKit.label(tr("UI_LEVEL_UP"), &"LabelLight")
	_title.add_child(_title_label)
	_box.add_child(_title)
	_emblem = _field_heading(_title, _title_label, &"tactics")
	visible = false
	EventBus.trick_offered.connect(show_options)
	get_viewport().size_changed.connect(_layout)


## 顯示把戲選項(通常由 EventBus.trick_offered 呼叫)。
func show_options(options: Array) -> void:
	var route := BuildRoutes.get_route(GameState.run_route)
	_title_label.text = tr("UI_ROUTE_ACTIVE") % tr(route.title) if route != null else tr("UI_LEVEL_UP")
	for c in cards:
		c.queue_free()
	cards.clear()
	_ids.clear()
	for i in options.size():
		var trick := options[i] as TrickData
		if trick == null:
			continue
		var card := _make_card(trick)
		_box.add_child(card)
		cards.append(card)
		_ids.append(trick.id)
	visible = true
	_open_card_input(INPUT_DELAY)
	_layout()
	# The target and its writing never fold or travel under a waiting finger.
	for i in cards.size():
		var icon := cards[i].get_node(^"CardIcon") as TextureRect
		icon.modulate = Color("b7aa8c")
		icon.create_tween().tween_property(icon, "modulate", Color.WHITE, 0.18).set_delay(i * 0.04)
	if not cards.is_empty():
		UiKit.play_sfx(&"whoosh")


## 選擇第 index 張卡片(點卡片時呼叫;測試也用這個)。
func choose(index: int) -> void:
	if not visible or index < 0 or index >= _ids.size():
		return
	var id := _ids[index]
	visible = false
	EventBus.trick_chosen.emit(id)


## 這個把戲已經學了幾次(由 GameState.active_tricks 數)。
static func learned_count(id: StringName) -> int:
	return GameState.active_tricks.count(id)


## 卡片右上角的標記文字(依把戲資料):進化把戲是「進化!」,其他同 badge_text。
static func badge_text_for(trick: TrickData, bonus: int = 0) -> String:
	if trick != null and trick.is_evolution:
		return tr_static("UI_TRICK_EVOLVE")
	if trick != null and bonus > 0:
		var current := learned_count(trick.id)
		return tr_static("UI_TRICK_LEVEL") % (current + trick.levels_granted(current, bonus))
	if trick != null and learned_count(trick.id) == 0 and not AttackTechniques.pair_hints(trick.id, GameState.active_tricks).is_empty():
		return tr_static("UI_TECH_PAIR")
	return badge_text(trick.id if trick != null else &"")


## 卡片右上角的標記文字:沒學過是「NEW」,學過 n 次就是「Lv(n+1)」。
static func badge_text(id: StringName) -> String:
	var n := learned_count(id)
	return tr_static("UI_TRICK_NEW") if n == 0 else tr_static("UI_TRICK_LEVEL") % (n + 1)


static func tr_static(key: String) -> String:
	return TranslationServer.translate(key)


func _on_card_pressed(index: int) -> void:
	if Time.get_ticks_msec() / 1000.0 < _accept_at:
		return
	UiKit.tap_feedback()
	choose(index)


func _make_card(trick: TrickData) -> Button:
	var evolution := trick.is_evolution
	var card := Button.new()
	card.theme_type_variation = &"CardEvolve" if evolution else &"CardButton"
	card.custom_minimum_size = CARD_SIZE
	card.size = CARD_SIZE
	_paper_card(card, Color("f1e1b6") if evolution else Color("e9dec4"), Color("9f7537") if evolution else Color("827157"))
	card.name = "Card_%s" % trick.id
	card.pressed.connect(_on_card_pressed.bind(cards.size()))
	var icon_tex := trick.display_icon() if trick.icon != null else EvolutionInfo.icon_of(trick.id)
	var icon := UiKit.texture_rect(null)
	icon.name = "CardIcon"
	icon.texture = icon_tex
	# 進化卡片的大圖示往上移,下面放「甲 + 乙」兩個原把戲的小圖示
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(32, 32)
	icon.position = Vector2(6, 3.0 if evolution else floorf((CARD_SIZE.y - 32) * 0.5))
	icon.size = Vector2(32, 32)
	card.add_child(icon)
	var text_x := 43.0
	var text_w := CARD_SIZE.x - text_x - 4.0
	var name_label := UiKit.label(tr(trick.display_name), &"", HORIZONTAL_ALIGNMENT_LEFT)
	name_label.name = "Name"
	var route := BuildRoutes.get_route(GameState.run_route)
	if route != null and route.preferred.has(trick.id):
		name_label.text = "%s · %s" % [tr(trick.display_name), tr("UI_ROUTE_RECOMMEND")]
	name_label.add_theme_font_size_override(&"font_size", 11)
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	name_label.position = Vector2(text_x, 4)
	name_label.size = Vector2(text_w, 14)
	card.add_child(name_label)
	var bonus := progression.bonus_trick_levels if progression != null else 0
	var current := learned_count(trick.id)
	var target := current + trick.levels_granted(current, bonus)
	var description := FIELD_NOTES.description(trick, current, target)
	if trick.id == &"shake":
		var interval := ABILITY_TUNING.shake_interval(target)
		var frequency := tr("UI_SHAKE_FIRST") % interval if current == 0 else tr("UI_SHAKE_RANK") % [ABILITY_TUNING.shake_interval(current), interval]
		var damage := String.num(ABILITY_TUNING.shake_damage(target), 2).trim_suffix(".00").trim_suffix(".0")
		description = frequency + "\n" + tr("UI_SHAKE_DAMAGE") % damage
	var brief := progression != null and progression.opening_lesson
	if brief:
		description = tr("OPENING_" + String(trick.id).to_upper())
	var desc := UiKit.wrapped_label(description, text_w, &"LabelSoft")
	desc.name = "Description"
	desc.add_theme_font_size_override(&"font_size", 9)
	desc.add_theme_constant_override(&"line_spacing", 0)
	desc.position = Vector2(text_x, 21)
	desc.size = Vector2(text_w, 30)
	card.add_child(desc)
	var recipe := "" if brief else FIELD_NOTES.recipe(trick, target, progression.get_deck() if progression != null else null)
	if not recipe.is_empty():
		var note := UiKit.wrapped_label(recipe, text_w, &"LabelSoft")
		note.name = "Recipe"
		note.add_theme_font_size_override(&"font_size", 8)
		note.add_theme_color_override(&"font_color", Color("30574b"))
		card.add_child(note)
	var rank_text := ""
	if evolution:
		_add_evolution_parts(card, trick, text_x, desc)
	elif trick.max_level > 0:
		rank_text = tr("UI_FIELD_RANK") % [current, target, trick.max_level]
		var rank := UiKit.label("%d→%d/%d" % [current, target, trick.max_level])
		rank.name = "Rank"
		rank.add_theme_font_size_override(&"font_size", 8)
		rank.add_theme_color_override(&"font_color", Color("514531"))
		card.add_child(rank)
	var words := PackedStringArray([description])
	for detail in [rank_text, recipe]:
		if not String(detail).is_empty():
			words.append(detail)
	card.accessibility_name = name_label.text
	card.accessibility_description = "．".join(words)
	var badge := PanelContainer.new()
	badge.name = "Badge"
	if evolution:
		badge.theme_type_variation = &"RibbonGold"
	else:
		badge.theme_type_variation = &"Ribbon" if learned_count(trick.id) == 0 else &"PanelDark"
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tag := StyleBoxFlat.new()
	tag.bg_color = Color("334b40") if not evolution else Color("66502c")
	tag.border_color = Color("bc9a59")
	tag.set_border_width_all(1)
	tag.set_corner_radius_all(2)
	tag.content_margin_left = 3
	tag.content_margin_right = 3
	tag.content_margin_top = 1
	tag.content_margin_bottom = 1
	badge.add_theme_stylebox_override(&"panel", tag)
	var badge_label := UiKit.label(badge_text_for(trick, bonus), &"LabelLight")
	badge_label.add_theme_font_size_override(&"font_size", 8)
	badge_label.name = "Text"
	badge.add_child(badge_label)
	card.add_child(badge)
	badge.size = badge.get_minimum_size()
	badge.position = Vector2(CARD_SIZE.x - badge.size.x + 2, -5)
	# Once attached, the inherited font resolves; shrink the pre-tree fallback size.
	_fit_badge.call_deferred(badge)
	if evolution:
		# One warm emboss on arrival; ink and title stay readable while choosing.
		var reveal := badge.create_tween()
		badge.modulate = Color("dab77a")
		reveal.tween_property(badge, "modulate", Color.WHITE, 0.34)
	return card

func _fit_badge(badge: PanelContainer) -> void:
	if not is_instance_valid(badge) or badge.is_queued_for_deletion():
		return
	badge.reset_size()
	badge.position = Vector2(CARD_SIZE.x - badge.size.x - 3, 3)
	var label := badge.get_parent().get_node(^"Name") as Label
	var available := maxf(12.0, badge.position.x - label.position.x - 3.0)
	var font := label.get_theme_font(&"font")
	var points := 11
	while points > 8 and font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x > available:
		points -= 1
	label.add_theme_font_size_override(&"font_size", points)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size.x = available
	label.size.y = label.get_minimum_size().y
	var desc := badge.get_parent().get_node(^"Description") as Label
	desc.position.y = maxf(21.0, label.position.y + label.size.y + 2.0)
	_layout()


## 進化卡片:大圖示下面顯示「甲 + 乙」兩個原把戲的小圖示。
func _add_evolution_parts(card: Button, trick: TrickData, text_x: float, desc: Label) -> void:
	var parents := EvolutionInfo.parents_of(trick.id)
	if parents.size() < 2:
		return
	var row := HBoxContainer.new()
	row.name = "Parents"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 0)
	for i in parents.size():
		if i > 0:
			row.add_child(UiKit.label("+", &"LabelSoft"))
		var parent_art := UiKit.texture_rect(null)
		parent_art.texture = EvolutionInfo.icon_of(parents[i])
		parent_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		parent_art.custom_minimum_size = Vector2(14, 14)
		parent_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(parent_art)
	card.add_child(row)
	row.size = row.get_combined_minimum_size()
	row.position = Vector2(floorf(maxf(2.0, (text_x - row.size.x) * 0.5)), 36)
	desc.add_theme_color_override(&"font_color", PaletteColors.BROWN_D)


func _layout() -> void:
	if not is_inside_tree():
		return
	var safe := SafeArea.get_safe_rect()
	_title.size = _title.get_minimum_size()
	var total_h := _title.size.y + 8.0 + maxf(0, cards.size() - 1) * CARD_GAP
	for card in cards:
		var desc := card.get_node("Description") as Label
		var body_height := desc.get_minimum_size().y
		desc.size.y = body_height
		var bottom := desc.position.y + body_height
		var note := card.get_node_or_null(^"Recipe") as Label
		if note != null:
			note.position = Vector2(desc.position.x, bottom + 1)
			note.size = note.get_combined_minimum_size()
			bottom = note.position.y + note.size.y
		var height := maxf(CARD_SIZE.y, bottom + 4.0)
		card.size = Vector2(CARD_SIZE.x, height)
		var icon := card.get_node(^"CardIcon") as TextureRect
		var rank := card.get_node_or_null(^"Rank") as Label
		if rank != null:
			rank.size = Vector2(39, rank.get_combined_minimum_size().y)
			var art_top := floorf((height - 32 - rank.size.y) * 0.5)
			icon.position.y = art_top
			rank.position = Vector2(2, art_top + 32)
		elif not card.has_node("Parents"):
			icon.position.y = floorf((height - 32.0) * 0.5)
		total_h += height
	var top := floorf(safe.position.y + (safe.size.y - total_h) * 0.45)
	_position_heading(_title, _emblem, safe.get_center().x, top)
	var y := top + _title.size.y + 8.0
	for card in cards:
		card.position = Vector2(floorf(safe.get_center().x - CARD_SIZE.x * 0.5), y)
		y += card.size.y + CARD_GAP
