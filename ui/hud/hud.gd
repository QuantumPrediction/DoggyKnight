extends Control
## 戰鬥 HUD(C8、CP4,DEV_PLAN 4.4、4.9、4.10)。
##
## 戰鬥狀態來自 EventBus，預警圖形只供下方控制透明避讓。B 線把它放在第 10 層 CanvasLayer。
## - 左上:等級徽章、活力條(愛心;受擊有白色殘影、低活力時心跳)、經驗條、忠誠度條,
##   墊一塊半透明深色底板,在明亮的背景上也看得清楚
## - 右上:暫停按鈕(等同 Android 返回鍵:AppLifecycle.simulate_back())
## - 上方:頭目血條(boss_hp_changed;第二階段變紅)、波次/頭目橫幅、連擊數(combo_changed)
## - 畫面中段:關卡標題卡(level_started)、過關紋章旗幟(level_completed)、
##   必殺技切入畫面(ultimate_used)。升級和取得把戲時在零食旁短暫顯示名稱與等級。
## - 戰鬥區右下角:必殺技按鈕(忠誠度滿時出現,按下發 ultimate_requested)
## v2.4(CV2、CV5):底板最下一行是零食數(snacks_changed,拾取時點亮);無盡試煉
##   (GameState.mode == &"endless")時同一行右邊顯示目前波數與最佳紀錄,波次橫幅改成「第 N 波」,
##   超過最佳紀錄時出「新紀錄!」;把戲進化演出(trick_evolved,ui/hud/evolution_show.gd)。
## 只有暫停與必殺技兩個按鈕會攔觸控(群組 ui_touch_blocker);其他元件都是 MOUSE_FILTER_IGNORE,
## A 線的搖桿照常運作。位置依 SafeArea 安全區排列。可調數值在 ui/hud/hud_config.tres。

const TOUCH_BLOCKER_GROUP: StringName = &"ui_touch_blocker"
const CONFIG: HudConfig = preload("res://ui/hud/hud_config.tres")
const VICTORY_FLAG := preload("res://assets/illustrated/campaign/victory_standard.webp")
const SPARKLE: PackedScene = preload("res://assets/fx/particles/sparkle.tscn")
const MARGIN: float = 4.0
const BAR_MAX_WIDTH: float = 96.0
const BANNER_HOLD: float = 1.4
const BOSS_BANNER_HOLD: float = 2.2
## 必殺技按鈕與戰鬥區右下角、安全區底邊的距離(避開系統手勢區)。
const ULTIMATE_INSET: Vector2 = Vector2(6, 6)
const ULTIMATE_BOTTOM_CLEARANCE: float = 14.0
# The knight walks down through the upper band during the first second.
const BOSS_WALK_IN := 1.0
const INFO_INSET := 3.0

var level_badge: TextureRect
var level_label: Label
var vigor_bar: PixelBar
var vigor_loss: Label
var exp_bar: PixelBar
var loyalty_bar: PixelBar
var pause_button: Button
var ultimate_button: TextureButton
var ultimate_label: Label
var banner: PanelContainer
var banner_label: Label
var boss_bar: BossBar
var combo: ComboCounter
var title_card: TitleCard
var cut_in: CutIn
var level_pop: Label
var celebration: TextureRect
var celebration_label: Label
var snack_icon: TextureRect
var snack_label: Label
var wave_icon: TextureRect
var wave_label: Label
var best_icon: TextureRect
var best_label: Label
var evolution: EvolutionShow
var resonance_icon: TextureRect
var resonance_label: Label
var active_element: String = ""
var guard_coach: GuardCoach
var companion_guard: CompanionGuardControl
var dash_control: DashControl
var boss_tactic: Label
var _boss_hint := ""
var _boss_intent: StringName
var combat_readout: CombatReadout
var character_label: Label
var achievement_toast: AchievementToast

var _warning_window := ShaderMaterial.new()
var _warning_frame := WarningFrame.new()
var _plate: NinePatchRect
var _bar_icons: Array[TextureRect] = []
var _banner_queue: Array[Dictionary] = []
var _banner_tween: Tween
var _ultimate_ready: bool = false
var _boss_level: bool = false
var _header_banner := false
var _boss_banner_shown: bool = false
var _last_safe_rect: Rect2
var _last_screen_size: Vector2
var _last_left_handed: bool
var _time: float = 0.0
var _pop_tween: Tween
var _pending_growth := ""
var _celebration_tween: Tween
var _celebrating: bool = false
var _snacks: int = -1
var _snack_tween: Tween
var _vigor_loss_tween: Tween
var _endless_record_shown: bool = false
var _trial_previous_best: int = 0
var _trial_cleared: int = 0


func _accent_volley(node: Node) -> void:
	if node is TechniqueVolley and not ControlsConfig.reduce_flashes():
		node.add_child.call_deferred(preload("res://ui/hud/technique_brush.gd").new())


func _ready() -> void:
	get_tree().node_added.connect(_accent_volley)
	UiKit.setup_root(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	_setup_warning_window()
	RenderingServer.frame_pre_draw.connect(_show_warnings_through_controls)
	EventBus.vigor_changed.connect(_on_vigor_changed)
	EventBus.exp_changed.connect(_on_exp_changed)
	EventBus.leveled_up.connect(_on_leveled_up)
	EventBus.trick_chosen.connect(_on_trick_chosen)
	EventBus.loyalty_changed.connect(_on_loyalty_changed)
	EventBus.ultimate_used.connect(_on_ultimate_used)
	EventBus.wave_started.connect(_on_wave_started)
	EventBus.wave_cleared.connect(_on_trial_clear)
	EventBus.level_started.connect(_on_level_started)
	EventBus.level_completed.connect(_on_level_completed)
	EventBus.level_failed.connect(_on_level_failed)
	EventBus.boss_phase_changed.connect(_on_boss_phase_changed)
	EventBus.boss_hp_changed.connect(_on_boss_hp_changed)
	EventBus.boss_appeared.connect(_on_boss_appeared)
	EventBus.boss_intent_changed.connect(_on_boss_intent)
	EventBus.combo_changed.connect(_on_combo_changed)
	EventBus.player_damaged.connect(_on_player_damaged)
	EventBus.snacks_changed.connect(_on_snacks_changed)
	EventBus.trick_evolved.connect(_on_trick_evolved_achievement)
	GameCenterService.connect_unlocked(_on_achievement_unlocked)
	get_viewport().size_changed.connect(relayout)
	_set_level(GameState.hero_level)
	_on_vigor_changed(GameState.vigor, GameState.player_stats.max_vigor if GameState.player_stats else 100)
	vigor_bar.snap_to_value()
	exp_bar.set_values(0, 1)
	exp_bar.snap_to_value()
	loyalty_bar.set_values(0, 1)
	loyalty_bar.snap_to_value()
	set_snacks(GameState.snacks, false)
	_trial_previous_best = GameState.endless_best
	_trial_cleared = 0
	_refresh_endless(0)
	_refresh_resonance()
	relayout()


func _exit_tree() -> void:
	GameCenterService.disconnect_unlocked(_on_achievement_unlocked)


func _on_achievement_unlocked(spec: Dictionary) -> void:
	if achievement_toast != null and is_inside_tree():
		achievement_toast.enqueue(spec)


func _on_trick_evolved_achievement(_evolved_id: StringName) -> void:
	GameCenterService.unlock("trick_evolution")


func _process(delta: float) -> void:
	_time += delta
	# 安全區可能在不改變畫面大小的情況下改變(例如沙盒切換模擬瀏海)。
	if _last_safe_rect != SafeArea.get_safe_rect() or _last_screen_size != SafeArea.get_screen_size() or _last_left_handed != ControlsConfig.is_left_handed():
		relayout()
	_update_heartbeat()


# Only change the control ink inside the warning. Buttons and hit testing
# stay in the same canvas, with the same focus order and touch targets.
func _setup_warning_window() -> void:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
uniform int count;
uniform vec4 origin_axis[16];
uniform vec4 extent[16];
void fragment() {
	vec2 pixel = SCREEN_UV / SCREEN_PIXEL_SIZE;
	for (int i = 0; i < count; i++) {
		vec2 v = pixel - origin_axis[i].xy;
		vec2 axis = origin_axis[i].zw;
		vec4 shape = extent[i];
		float x = dot(v, axis);
		float y = abs(dot(v, vec2(-axis.y, axis.x)));
		float edge;
		if (shape.y > 0.0) {
			edge = max(max(-x, x - shape.x), y - shape.y);
		} else {
			edge = length(v) - shape.x;
			if (shape.z > -1.0) {
				edge = max(edge, y * shape.z - x * sqrt(max(0.0, 1.0 - shape.z*shape.z)));
			}
		}
		COLOR.a *= smoothstep(shape.w, shape.w * 2.0, edge);
	}
}
"""
	_warning_window.shader = shader
	for control in [ultimate_button, ultimate_label, guard_coach, combat_readout, companion_guard, dash_control]:
		control.material = _warning_window
		for child in control.find_children("*", "CanvasItem", true, false):
			child.use_parent_material = true


func _show_warnings_through_controls() -> void:
	_warning_frame.capture(get_viewport())
	_warning_window.set_shader_parameter("count", _warning_frame.count)
	if _warning_frame.count > 0:
		_warning_window.set_shader_parameter("origin_axis", _warning_frame.axes)
		_warning_window.set_shader_parameter("extent", _warning_frame.sizes)


# --------------------------------------------------------------------------
# 建立節點
# --------------------------------------------------------------------------

func _build() -> void:
	_plate = NinePatchRect.new()
	_plate.name = "Plate"
	var custom_plate := FlagshipArt.hud_plate_texture()
	if custom_plate != null:
		_plate.texture = custom_plate
		_plate.self_modulate = Color(1.0, 1.0, 1.0, 0.0)
		var hi := NinePatchRect.new()
		hi.name = "HiDpiPlate"
		hi.texture = custom_plate
		hi.patch_margin_left = 24
		hi.patch_margin_top = 24
		hi.patch_margin_right = 24
		hi.patch_margin_bottom = 24
		hi.position = Vector2(-2.0, -1.0)
		hi.scale = Vector2(0.5, 0.5)
		hi.self_modulate = Color(1.0, 1.0, 1.0, 0.94)
		hi.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hi.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_plate.add_child(hi)
		_plate.resized.connect(func() -> void:
			hi.size = (_plate.size + Vector2(4.0, 2.0)) * 2.0)
	else:
		_plate.texture = preload("res://assets/ui/hud_plate.png")
		_plate.patch_margin_left = 4
		_plate.patch_margin_top = 4
		_plate.patch_margin_right = 4
		_plate.patch_margin_bottom = 4
		_plate.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_plate)

	level_badge = UiKit.texture_rect(preload("res://assets/ui/level_badge.png"))
	level_badge.name = "LevelBadge"
	level_badge.self_modulate.a = 0.0
	add_child(level_badge)
	var badge_plate := Panel.new()
	badge_plate.name = "ShieldPlate"
	badge_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = Color("1b3d42")
	badge_style.border_color = Color("e0b666")
	badge_style.set_border_width_all(1)
	badge_style.corner_radius_top_left = 4
	badge_style.corner_radius_top_right = 4
	badge_style.corner_radius_bottom_left = 8
	badge_style.corner_radius_bottom_right = 8
	badge_plate.add_theme_stylebox_override(&"panel", badge_style)
	badge_plate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	level_badge.add_child(badge_plate)
	level_label = UiKit.label("1", &"LabelLight")
	level_label.name = "LevelLabel"
	level_label.add_theme_color_override(&"font_color", Color("ffe7b0"))
	level_label.size = level_badge.size
	level_badge.add_child(level_label)
	level_label.position = Vector2(0, 0)

	vigor_bar = _make_bar("VigorBar", PaletteColors.RED, PaletteColors.PINK, PaletteColors.RED_D,
			preload("res://assets/ui/icon_heart.png"), 7)
	vigor_bar.low_ratio = CONFIG.low_vigor_ratio
	vigor_bar.segments = 5
	vigor_loss = UiKit.label("", &"LabelLight", HORIZONTAL_ALIGNMENT_RIGHT)
	vigor_loss.name = "VigorLoss"
	vigor_loss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vigor_loss.add_theme_font_override(&"font", preload("res://assets/fonts/QuillFigures.ttf"))
	vigor_loss.add_theme_font_size_override(&"font_size", 8)
	vigor_loss.add_theme_color_override(&"font_color", Color("fff0d6"))
	vigor_loss.add_theme_color_override(&"font_outline_color", Color("482832"))
	vigor_loss.add_theme_constant_override(&"outline_size", 1)
	vigor_loss.clip_text = true
	vigor_loss.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	vigor_bar.add_child(vigor_loss)
	vigor_loss.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vigor_loss.offset_top = -1
	vigor_loss.offset_right = -2
	vigor_loss.hide()
	exp_bar = _make_bar("ExpBar", PaletteColors.SKY, PaletteColors.SKY_L, PaletteColors.WATER,
			preload("res://assets/ui/icon_exp.png"), 5)
	loyalty_bar = _make_bar("LoyaltyBar", PaletteColors.GOLD, PaletteColors.GOLD_L, PaletteColors.GOLD_D,
			preload("res://assets/ui/icon_paw.png"), 5)
	loyalty_bar.flash_when_full = true
	_build_info_row()
	resonance_icon = TextureRect.new()
	resonance_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	resonance_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	resonance_icon.size = Vector2(11, 11)
	resonance_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	resonance_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(resonance_icon)
	resonance_label = UiKit.label(tr("UI_HUD_RESONANCE"))
	resonance_label.add_theme_font_size_override("font_size", 6)
	resonance_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(resonance_label)

	pause_button = UiKit.button("", &"ButtonAlt", Vector2(26, 26))
	pause_button.name = "PauseButton"
	pause_button.icon = StoryArt.ui_icon("icon_pause")
	pause_button.expand_icon = true
	pause_button.add_theme_constant_override(&"icon_max_width", 10)
	pause_button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	pause_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_button.add_to_group(TOUCH_BLOCKER_GROUP)
	pause_button.pressed.connect(_on_pause_pressed)
	add_child(pause_button)

	ultimate_button = TextureButton.new()
	ultimate_button.name = "UltimateButton"
	ultimate_button.texture_normal = preload("res://assets/ui/ultimate_normal.png")
	ultimate_button.texture_pressed = preload("res://assets/ui/ultimate_pressed.png")
	ultimate_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ultimate_button.focus_mode = Control.FOCUS_NONE
	ultimate_button.size = Vector2(32, 32)
	ultimate_button.pivot_offset = Vector2(16, 16)
	ultimate_button.add_to_group(TOUCH_BLOCKER_GROUP)
	ultimate_button.pressed.connect(_on_ultimate_pressed)
	ultimate_button.visible = false
	add_child(ultimate_button)
	var active_rt := RoundTableHeroes.active_hero()
	var ult_caption := RoundTableHeroes.ultimate_name(active_rt) if active_rt != &"" else tr(HeroClasses.get_data(GameState.hero_class).ultimate_name)
	ultimate_label = UiKit.label(ult_caption, &"LabelLight")
	ultimate_label.name = "UltimateLabel"
	ultimate_label.visible = false
	add_child(ultimate_label)
	companion_guard = CompanionGuardControl.new()
	companion_guard.name = "CompanionGuard"
	add_child(companion_guard)
	dash_control = DashControl.new()
	dash_control.name = "DashControl"
	add_child(dash_control)
	var hero_caption := RoundTableHeroes.short_name(active_rt) if active_rt != &"" else Characters.display_name(GameState.current_character())
	character_label = UiKit.label(hero_caption, &"LabelLight")
	character_label.name = "CharacterIdentity"
	var run: Dictionary = GameState.profile.active_run
	if active_rt == &"" and not run.is_empty() and run.get("trial", false) and run.get("character_id") == String(GameState.current_character()):
		character_label.text += " · " + tr("UI_CHAR_TRIAL_BADGE")
	character_label.add_theme_font_size_override("font_size", 6)
	character_label.add_theme_color_override("font_color", Color("f4e6c4d9"))
	character_label.add_theme_color_override("font_outline_color", Color("102923"))
	character_label.add_theme_constant_override("outline_size", 2)
	character_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(character_label)
	combat_readout = CombatReadout.new()
	combat_readout.name = "CombatReadout"
	add_child(combat_readout)

	boss_bar = BossBar.new()
	boss_bar.name = "BossBar"
	add_child(boss_bar)
	boss_tactic = UiKit.label("", &"LabelLight")
	boss_tactic.name = "BossTactic"
	boss_tactic.add_theme_font_size_override("font_size", 7)
	boss_tactic.add_theme_color_override("font_outline_color", Color("102923"))
	boss_tactic.add_theme_constant_override("outline_size", 2)
	boss_tactic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_tactic.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var backing := StyleBoxFlat.new()
	backing.bg_color = Color("142c2c")
	boss_tactic.add_theme_stylebox_override("normal", backing)
	boss_tactic.visible = false
	add_child(boss_tactic)

	banner = PanelContainer.new()
	banner.name = "Banner"
	banner.theme_type_variation = &"Ribbon"
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.visible = false
	banner_label = UiKit.label("", &"LabelLight")
	banner.add_child(banner_label)
	add_child(banner)

	combo = ComboCounter.new()
	combo.name = "Combo"
	combo.min_show = CONFIG.combo_min_show
	combo.tiers = CONFIG.combo_tiers
	add_child(combo)

	level_pop = UiKit.label("", &"LabelLight", HORIZONTAL_ALIGNMENT_RIGHT)
	level_pop.name = "LevelPop"
	level_pop.add_theme_color_override(&"font_color", Color("ffe198"))
	level_pop.visible = false
	add_child(level_pop)

	title_card = TitleCard.new()
	title_card.name = "TitleCard"
	add_child(title_card)

	celebration = TextureRect.new()
	celebration.name = "Celebration"
	celebration.texture = VICTORY_FLAG
	celebration.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	celebration.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	celebration.mouse_filter = Control.MOUSE_FILTER_IGNORE
	celebration.hide()
	celebration_label = UiKit.label(tr("UI_LEVEL_CLEAR"), &"LabelTitle")
	celebration_label.add_theme_color_override(&"font_color", Color("fff2cb"))
	celebration_label.add_theme_color_override(&"font_shadow_color", Color("2d261c"))
	celebration_label.add_theme_constant_override(&"shadow_offset_y", 1)
	celebration.add_child(celebration_label)
	add_child(celebration)

	achievement_toast = AchievementToast.new()
	achievement_toast.name = "AchievementToast"
	add_child(achievement_toast)
	boss_bar.visibility_changed.connect(_sync_achievement_visibility)

	cut_in = CutIn.new()
	cut_in.name = "CutIn"
	add_child(cut_in)
	move_child(cut_in, 0) # Boss intentions, counters and controls always draw above the painting.

	evolution = EvolutionShow.new()
	evolution.name = "Evolution"
	add_child(evolution)
	evolution.changed.connect(_on_evolution_changed)
	guard_coach = GuardCoach.new()
	guard_coach.name = "GuardCoach"
	add_child(guard_coach)
	guard_coach.visibility_changed.connect(relayout)
	combat_readout.warning_changed.connect(_on_warning_changed)
	_on_warning_changed(combat_readout.warning_active)


## 底板最下一行:零食(左)與無盡試煉的波數、最佳紀錄(右)。
func _build_info_row() -> void:
	snack_icon = UiKit.texture_rect(preload("res://assets/ui/icon_snack.png"))
	snack_icon.name = "SnackIcon"
	add_child(snack_icon)
	snack_label = UiKit.label("0", &"LabelLight", HORIZONTAL_ALIGNMENT_LEFT)
	snack_label.name = "SnackLabel"
	add_child(snack_label)
	wave_icon = UiKit.texture_rect(preload("res://assets/ui/icon_wave.png"))
	wave_icon.name = "WaveIcon"
	add_child(wave_icon)
	wave_label = UiKit.label("0", &"LabelLight", HORIZONTAL_ALIGNMENT_LEFT)
	wave_label.name = "WaveLabel"
	add_child(wave_label)
	best_icon = UiKit.texture_rect(preload("res://assets/ui/icon_trophy.png"))
	best_icon.name = "BestIcon"
	add_child(best_icon)
	best_label = UiKit.label("0", &"LabelLight", HORIZONTAL_ALIGNMENT_LEFT)
	best_label.name = "BestLabel"
	add_child(best_label)


func _make_bar(bar_name: String, fill: Color, light: Color, dark: Color, icon: Texture2D, height: int) -> PixelBar:
	var icon_rect := UiKit.texture_rect(icon)
	icon_rect.name = bar_name + "Icon"
	add_child(icon_rect)
	_bar_icons.append(icon_rect)
	var bar := PixelBar.new()
	bar.name = bar_name
	bar.fill_color = fill
	bar.fill_light = light
	bar.fill_dark = dark
	bar.custom_minimum_size = Vector2(40, height)
	bar.size = bar.custom_minimum_size
	add_child(bar)
	return bar


# --------------------------------------------------------------------------
# 版面
# --------------------------------------------------------------------------

func relayout() -> void:
	_last_safe_rect = SafeArea.get_safe_rect()
	_last_screen_size = SafeArea.get_screen_size()
	_last_left_handed = ControlsConfig.is_left_handed()
	apply_layout(_last_safe_rect, SafeArea.get_game_rect())


## 依安全區與遊戲區排列所有元件(畫面座標,邏輯像素)。測試可直接呼叫。
func apply_layout(safe: Rect2, game: Rect2) -> void:
	var pad_x := MARGIN + DisplayProfile.tablet_hud_inset(safe)
	var top_left := (safe.position + Vector2(pad_x, MARGIN)).floor()
	level_badge.position = top_left
	evolution.place_badge(level_badge.get_rect())
	level_label.size = level_badge.size

	pause_button.size = pause_button.custom_minimum_size
	pause_button.position = Vector2(floorf(safe.end.x - pad_x - pause_button.size.x), top_left.y)
	resonance_icon.position = pause_button.position + Vector2(0, 28)
	resonance_label.size = resonance_label.get_minimum_size()
	resonance_label.position = pause_button.position + Vector2(12, 28)

	var bar_x := level_badge.position.x + level_badge.size.x + 3.0
	var icon_w := 10.0
	var bar_w := floorf(minf(BAR_MAX_WIDTH, pause_button.position.x - 6.0 - (bar_x + icon_w)))
	var rows := [vigor_bar, exp_bar, loyalty_bar]
	var y := top_left.y + 1.0
	for i in rows.size():
		var bar: PixelBar = rows[i]
		var icon := _bar_icons[i]
		icon.position = Vector2(bar_x, y)
		icon.pivot_offset = icon.size * 0.5
		bar.size = Vector2(bar_w, bar.custom_minimum_size.y)
		bar.position = Vector2(bar_x + icon_w, y + floorf((9.0 - bar.size.y) * 0.5))
		y += 8.0
	_plate.position = Vector2(bar_x - 3, top_left.y - 2)
	var plate_width := bar_w + icon_w + 6.0
	var bottom := _layout_info_row(bar_x, y, _plate.position.x + plate_width - INFO_INSET - 3.0)
	_plate.size = Vector2(plate_width, ceilf(bottom + INFO_INSET - _plate.position.y))
	character_label.size = character_label.get_minimum_size()
	var shares_row := boss_bar.visible and not is_endless()
	character_label.visible = not ((level_pop.visible or evolution.is_playing()) if shares_row else boss_tactic.visible)
	if shares_row:
		# Keep both counters on the same row above the optional instruction.
		character_label.position = Vector2(_plate.get_rect().end.x - character_label.size.x - INFO_INSET,
				snack_label.get_rect().get_center().y - character_label.size.y * 0.5).floor()
	else:
		character_label.position = Vector2(top_left.x, _plate.get_rect().end.y + 1.0).floor()

	var boss_w := floorf(minf(160.0, safe.size.x - MARGIN * 2 - 8))
	boss_bar.layout(boss_w)
	if boss_tactic.visible:
		var width := plate_width - INFO_INSET * 2.0
		preload("res://ui/illustrated/fieldcraft_art.gd").fit_label(boss_tactic, boss_tactic.text, width, 7, 6)
		boss_tactic.size = Vector2(width, maxf(11, boss_tactic.get_minimum_size().y))
		boss_tactic.position = Vector2(bar_x, _plate.get_rect().end.y - 1.0)
		_plate.size.y += boss_tactic.size.y + INFO_INSET - 1.0
	boss_bar.position = Vector2(floorf(safe.get_center().x - boss_w * 0.5), _plate.get_rect().end.y + 5.0)

	combo.position = Vector2(floorf(safe.end.x - MARGIN - combo.size.x),
			_plate.get_rect().end.y + (29.0 if boss_bar.visible else 5.0))

	_layout_banner(safe)

	var arena := Rect2(game.position + Layout.ARENA_RECT.position, Layout.ARENA_RECT.size)
	var pos := arena.end - ultimate_button.size - ULTIMATE_INSET
	pos.x = minf(pos.x, safe.end.x - ultimate_button.size.x - MARGIN)
	pos.y = minf(pos.y, safe.end.y - ultimate_button.size.y - ULTIMATE_BOTTOM_CLEARANCE)
	if guard_coach.visible:
		pos.y = minf(pos.y, safe.end.y - GuardCoach.HEIGHT - 51.0)
	guard_coach.layout(safe)
	var readout_y := safe.end.y - GuardCoach.HEIGHT - CombatReadout.HEIGHT - 7.0 if guard_coach.visible else safe.end.y - CombatReadout.HEIGHT - MARGIN
	var left_handed := ControlsConfig.is_left_handed()
	if left_handed:
		var left_ult_x := maxf(safe.position.x + MARGIN, arena.position.x + ULTIMATE_INSET.x)
		ultimate_button.position = Vector2(left_ult_x, pos.y).floor()
		var right_readout_x := safe.end.x - MARGIN - CombatReadout.WIDTH
		combat_readout.position = Vector2(right_readout_x, minf(pos.y + 4.0, readout_y)).floor()
		companion_guard.position = Vector2(minf(right_readout_x - 36.0, left_ult_x + ultimate_button.size.x + 11.0), minf(pos.y, safe.end.y - 52.0)).floor()
	else:
		ultimate_button.position = pos.floor()
		companion_guard.position = Vector2(maxf(safe.position.x + MARGIN + CombatReadout.WIDTH + 4.0, pos.x - 45.0), minf(pos.y, safe.end.y - 52.0)).floor()
		combat_readout.position = Vector2(safe.position.x + MARGIN, minf(pos.y + 4.0, readout_y)).floor()
	ultimate_label.size = ultimate_label.get_minimum_size()
	ultimate_label.position = Vector2(
		floorf(clampf(ultimate_button.position.x + 16.0 - ultimate_label.size.x * 0.5, safe.position.x + MARGIN, safe.end.x - MARGIN - ultimate_label.size.x)),
		ultimate_button.position.y - ultimate_label.size.y)
	if dash_control != null:
		var dash_y := maxf(safe.position.y + MARGIN + 48.0, ultimate_label.position.y - dash_control.size.y - 4.0)
		var dash_x := clampf(ultimate_button.position.x + 1.0, safe.position.x + MARGIN, safe.end.x - MARGIN - dash_control.size.x)
		dash_control.position = Vector2(dash_x, dash_y).floor()
	_layout_celebration(safe)


func _layout_banner(safe: Rect2) -> void:
	if _header_banner:
		# Use the two meter rows inside the plate. Vigor and pause remain exposed.
		var plate := _plate.get_rect()
		banner.size = Vector2(plate.size.x, maxf(16, banner.get_minimum_size().y))
		banner.position = Vector2(plate.position.x, plate.position.y + 11)
		return
	banner.size = banner.get_minimum_size()
	var cx := safe.position.x + safe.size.x * 0.5
	var y := _plate.get_rect().end.y + (31.0 if boss_bar.visible or _boss_level else 9.0)
	banner.position = Vector2(floorf(cx - banner.size.x * 0.5), floorf(y))


## 零食在左;無盡試煉時波數與最佳紀錄靠右。y 是第四行的頂端,right 是底板內側的右緣。
func _layout_info_row(x: float, y: float, right: float) -> float:
	for label: Label in [snack_label, wave_label, best_label]:
		label.size = label.get_minimum_size()
	var row_height := ceilf(maxf(snack_label.size.y, snack_icon.size.y * 1.18)) + 2.0
	snack_icon.position = Vector2(x, floorf(y + (row_height - snack_icon.size.y) * 0.5))
	snack_label.position = Vector2(x + 11.0, floorf(y + (row_height - snack_label.size.y) * 0.5))
	var wave_x := right - best_label.size.x - 14.0 - wave_label.size.x - 10.0
	var left := ceilf(snack_label.get_rect().end.x + INFO_INSET)
	var wrap_counters := wave_icon.visible and wave_x < left
	var caption := evolution.name_label if evolution.is_playing() else level_pop
	if caption.visible:
		var font := caption.get_theme_font(&"font")
		var needed := font.get_string_size(caption.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 6).x
		# Keep the full caption even when a long wallet or wave count fills the row.
		if right - left < needed:
			y += row_height
			left = x
		wrap_counters = wave_icon.visible and wave_x - INFO_INSET - left < needed
		var edge := wave_x - INFO_INSET if wave_icon.visible and not wrap_counters else right
		preload("res://ui/illustrated/fieldcraft_art.gd").fit_label(caption, caption.text, edge - left, 8, 6)
		caption.position = Vector2(left, floorf(y + (row_height - caption.size.y) * 0.5))
	# Full counters in unusually long endless runs can share a second line.
	if wrap_counters:
		y += row_height
	best_label.position = Vector2(floorf(right - best_label.size.x), floorf(y + (row_height - best_label.size.y) * 0.5))
	best_icon.position = Vector2(best_label.position.x - 10.0, floorf(y + (row_height - best_icon.size.y) * 0.5))
	wave_icon.position = Vector2(floorf(wave_x), floorf(y + (row_height - wave_icon.size.y) * 0.5))
	wave_label.position = Vector2(wave_icon.position.x + 10.0, floorf(y + (row_height - wave_label.size.y) * 0.5))
	return y + row_height


func _layout_celebration(safe: Rect2) -> void:
	var width := floorf(minf(154.0, safe.size.x - MARGIN * 4.0))
	celebration.size = Vector2(width, width * VICTORY_FLAG.get_height() / VICTORY_FLAG.get_width())
	celebration.pivot_offset = celebration.size * Vector2(0.5, 0.66)
	celebration.position = (Vector2(safe.get_center().x - width * 0.5, safe.position.y + safe.size.y * 0.28)).floor()
	# Keep the title on the cloth below the medallion in every locale.
	var label_rect := Rect2(celebration.size * Vector2(0.16, 0.45), celebration.size * Vector2(0.68, 0.33))
	var font := celebration_label.get_theme_font(&"font")
	var pts := 13
	while pts > 6 and font.get_string_size(celebration_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, pts).x > label_rect.size.x:
		pts -= 1
	celebration_label.add_theme_font_size_override(&"font_size", pts)
	celebration_label.size = Vector2(label_rect.size.x, celebration_label.get_minimum_size().y)
	celebration_label.position = (label_rect.get_center() - celebration_label.size * 0.5).round()


# --------------------------------------------------------------------------
# 訊號
# --------------------------------------------------------------------------

func _on_vigor_changed(current: int, maximum: int) -> void:
	vigor_bar.set_values(current, maximum)


func _on_exp_changed(current: int, needed: int) -> void:
	exp_bar.set_values(current, needed)


func _on_leveled_up(new_level: int) -> void:
	_set_level(new_level)
	level_badge.pivot_offset = level_badge.size * 0.5
	var t := create_tween()
	t.tween_property(level_badge, "scale", Vector2(1.5, 1.5), 0.08)
	t.tween_property(level_badge, "scale", Vector2.ONE, 0.18)
	show_level_pop(new_level)


func show_level_pop(new_level: int) -> void:
	_show_growth(tr("UI_LEVEL_POP") % new_level)
	_spawn_fx(SPARKLE, level_badge.position + level_badge.size * 0.5)


func _on_trick_chosen(id: StringName) -> void:
	var trick := TrickDeck.load_trick(id)
	if trick == null or trick.is_evolution:
		return # EvolutionShow already presents the result.
	var rank := TrickDeck.count_in(GameState.active_tricks, id)
	if rank > 0:
		_show_growth(tr(trick.display_name) + " " + (tr("UI_TRICK_LEVEL") % rank))


func _sync_achievement_visibility() -> void:
	if is_instance_valid(achievement_toast):
		achievement_toast.set_blocked(boss_bar.visible or level_pop.visible or (is_instance_valid(evolution) and evolution.is_playing()))


func _on_evolution_changed() -> void:
	level_label.visible = not evolution.is_playing()
	if not evolution.is_playing() and not _pending_growth.is_empty():
		var caption := _pending_growth
		_pending_growth = ""
		_show_growth(caption)
		return
	_sync_achievement_visibility()
	if evolution.is_playing():
		if _pop_tween != null:
			_pop_tween.kill()
		level_pop.hide()
	relayout()


func _show_growth(caption: String) -> void:
	if evolution.is_playing():
		_pending_growth = caption
		return
	if _pop_tween != null:
		_pop_tween.kill()
	level_pop.text = caption
	level_pop.visible = true
	_sync_achievement_visibility()
	level_pop.modulate.a = 1.0
	relayout()
	_pop_tween = create_tween().set_ignore_time_scale(true)
	_pop_tween.tween_interval(CONFIG.level_pop_time)
	_pop_tween.tween_property(level_pop, "modulate:a", 0.0, 0.25)
	_pop_tween.tween_callback(_clear_growth)


func _clear_growth() -> void:
	level_pop.hide()
	_sync_achievement_visibility()
	relayout()


func _set_level(level: int) -> void:
	level_label.text = str(level)


func _on_loyalty_changed(current: float, maximum: float) -> void:
	loyalty_bar.set_values(current, maximum)
	var ready := maximum > 0.0 and current >= maximum
	if ready and not _ultimate_ready:
		_show_ultimate()
	elif not ready and _ultimate_ready:
		_hide_ultimate()


func _show_ultimate() -> void:
	_ultimate_ready = true
	ultimate_button.disabled = false
	ultimate_button.visible = true
	ultimate_label.visible = true
	relayout()
	ultimate_button.scale = Vector2(0.3, 0.3)
	var t := create_tween()
	t.tween_property(ultimate_button, "scale", Vector2(1.15, 1.15), 0.12)
	t.tween_property(ultimate_button, "scale", Vector2.ONE, 0.1)


func _hide_ultimate() -> void:
	_ultimate_ready = false
	ultimate_button.visible = false
	ultimate_label.visible = false


func _on_ultimate_pressed() -> void:
	if not _ultimate_ready or ultimate_button.disabled:
		return
	ultimate_button.disabled = true      # 等 A 線發 ultimate_used,避免連按
	UiKit.tap_sound()
	Haptics.play(&"light")
	EventBus.ultimate_requested.emit()


func _on_ultimate_used() -> void:
	_hide_ultimate()
	var boss_climax := _boss_level or (boss_bar != null and boss_bar.visible)
	if boss_climax:
		GameCenterService.unlock("round_table_climax")
	cut_in.play(CONFIG.cut_in_time, [_plate, level_badge, pause_button, character_label,
			boss_bar, boss_tactic, guard_coach, companion_guard, dash_control,
			combat_readout, ultimate_button, ultimate_label, banner, resonance_icon, resonance_label], boss_climax)


func _on_pause_pressed() -> void:
	AppLifecycle.simulate_back()      # 按鍵音與輕震由 UiKit.button 處理


func _on_player_damaged(amount: int) -> void:
	if amount <= 0:
		return
	# The bar receives final damage after armour and guarding. One label shows the latest hit.
	if _vigor_loss_tween != null:
		_vigor_loss_tween.kill()
	vigor_loss.text = "−%d" % amount
	vigor_loss.modulate.a = 1.0
	vigor_loss.show()
	_vigor_loss_tween = create_tween()
	_vigor_loss_tween.tween_interval(0.40)
	_vigor_loss_tween.tween_property(vigor_loss, "modulate:a", 0.0, 0.18)
	_vigor_loss_tween.tween_callback(vigor_loss.hide)
	var heart := _bar_icons[0]
	var base := Vector2(heart.position.x, heart.position.y)
	var t := create_tween()
	for dx: float in [-1.0, 1.0, -1.0, 0.0]:
		t.tween_property(heart, "position", base + Vector2(dx, 0), 0.04)


func _update_heartbeat() -> void:
	var heart := _bar_icons[0]
	if vigor_bar.is_low():
		# 「撲通、撲通」:每拍兩下
		var beat := fmod(_time * CONFIG.heartbeat_rate, 1.0)
		var s := 1.0
		if beat < 0.12:
			s = 1.0 + 0.35 * sin(beat / 0.12 * PI)
		elif beat > 0.2 and beat < 0.3:
			s = 1.0 + 0.2 * sin((beat - 0.2) / 0.1 * PI)
		heart.scale = Vector2(s, s)
	elif heart.scale != Vector2.ONE:
		heart.scale = Vector2.ONE


func _on_boss_hp_changed(current: int, maximum: int) -> void:
	var was_visible := boss_bar.visible
	boss_bar.set_hp(current, maximum)
	if boss_bar.visible != was_visible:
		relayout()


## v2.3:頭目或中頭目出場,血條換上它的名字;不是頭目關時(1-4 的稻草人隊長)顯示「強敵出現!」。
func _on_boss_appeared(enemy_id: StringName) -> void:
	boss_bar.set_boss(enemy_id)
	if not _boss_banner_shown:
		_boss_banner_shown = true
		# Pair the entrance with the incoming health bar.
		queue_banner(tr("UI_BOSS") if _boss_level else tr("UI_MIDBOSS"), BOSS_BANNER_HOLD, true, 0.05)
	relayout()


func _on_combo_changed(count: int) -> void:
	combo.set_count(count)
	if count >= 50:
		GameCenterService.unlock("combo_50")
	elif count >= 25:
		GameCenterService.unlock("combo_25")
	elif count >= 10:
		GameCenterService.unlock("combo_10")


func _on_level_started(level_id: StringName) -> void:
	_pending_growth = ""
	if _pop_tween != null:
		_pop_tween.kill()
	level_pop.hide()
	_sync_achievement_visibility()
	if _vigor_loss_tween != null:
		_vigor_loss_tween.kill()
	vigor_loss.hide()
	_clear_boss_tactic()
	_refresh_resonance()
	_banner_queue.clear()
	_boss_banner_shown = false
	_celebrating = false
	if _celebration_tween != null:
		_celebration_tween.kill()
	celebration.hide()
	boss_bar.reset()
	combo.set_count(0)
	_boss_level = is_boss_level(level_id) and not is_endless()
	_endless_record_shown = false
	_trial_previous_best = GameState.endless_best
	_trial_cleared = 0
	_refresh_endless(0)
	var id := String(level_id)
	var key := "LEVEL_" + id.replace("-", "_").to_upper()
	var chapter_key := "CHAPTER_" + (id.split("-")[0] if id.contains("-") else "1")
	if tr(chapter_key) == chapter_key:
		chapter_key = "CHAPTER_1"
	var delay := 0.0
	if tr(key) != key:
		title_card.play(tr(chapter_key), tr(key), CONFIG.title_card_time)
		delay = CONFIG.title_card_time
	if _boss_level:
		_boss_banner_shown = true
		queue_banner(tr("UI_BOSS"), BOSS_BANNER_HOLD, true, delay + BOSS_WALK_IN)
	relayout()


func _on_wave_started(index: int, total: int) -> void:
	if is_endless():
		_on_endless_wave(index)
		return
	if _boss_level:
		return      # 頭目關只顯示「頭目來了!」
	var delay := 0.0
	if title_card.is_playing():
		delay = 0.3
	if index >= total and total > 1:
		queue_banner(tr("UI_WAVE_FINAL"), BANNER_HOLD, true, delay)
	else:
		queue_banner(tr("UI_WAVE") % [index, total], BANNER_HOLD, false, delay)


# --------------------------------------------------------------------------
# v2.4:零食與無盡試煉
# --------------------------------------------------------------------------

func _on_snacks_changed(total: int) -> void:
	set_snacks(total, true)


## 字形保持在第四行基線。只有骨頭圖示和墨色回應拾取。
func set_snacks(total: int, animate: bool) -> void:
	var gained := _snacks >= 0 and total > _snacks
	var old_length := snack_label.text.length()
	_snacks = total
	snack_label.text = str(maxi(total, 0))
	if old_length != snack_label.text.length() or level_pop.visible or evolution.is_playing():
		relayout()
	if _snack_tween != null:
		_snack_tween.kill()
	snack_icon.scale = Vector2.ONE
	snack_label.modulate = Color.WHITE
	if not (animate and gained) or not is_inside_tree():
		return
	snack_icon.pivot_offset = snack_icon.size * 0.5
	snack_label.modulate = Color("ffe198")
	_snack_tween = create_tween().set_ignore_time_scale(true)
	_snack_tween.tween_property(snack_icon, "scale", Vector2.ONE * 1.18, 0.07)
	_snack_tween.tween_property(snack_icon, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_SINE)
	_snack_tween.parallel().tween_property(snack_label, "modulate", Color.WHITE, 0.23)


static func is_endless() -> bool:
	return GameState.mode == &"endless"


## 無盡試煉的波數與最佳紀錄(故事模式時隱藏)。
func _refresh_endless(wave: int) -> void:
	var on := is_endless()
	for c: CanvasItem in [wave_icon, wave_label, best_icon, best_label]:
		c.visible = on
	if not on:
		return
	wave_label.text = str(wave)
	wave_label.accessibility_name = tr("UI_ENDLESS_WAVE") % wave
	_show_trial_best()
	relayout()


func _show_trial_best() -> void:
	var best := maxi(_trial_previous_best, _trial_cleared)
	best_label.text = str(best)
	best_label.accessibility_name = tr("UI_TRIAL_PERSONAL_BEST") % best
	best_label.modulate = Color(PaletteColors.YELLOW) if _trial_cleared > _trial_previous_best else Color.WHITE


func _on_endless_wave(index: int) -> void:
	_refresh_endless(index)
	var delay := 0.3 if title_card.is_playing() else 0.0
	queue_banner(tr("UI_ENDLESS_WAVE") % index, BANNER_HOLD, false, delay)


func _on_trial_clear(index: int) -> void:
	if not is_endless() or index <= _trial_cleared:
		return
	_trial_cleared = index
	_show_trial_best()
	relayout()
	GameCenterService.submit_score("endless_weekly", index)
	GameCenterService.submit_score("endless_alltime", index)
	for pair: Array in [[5, "endless_w5"], [10, "endless_w10"], [20, "endless_w20"], [50, "endless_w50"]]:
		if index >= int(pair[0]):
			GameCenterService.unlock(String(pair[1]))
	if index > _trial_previous_best and not _endless_record_shown:
		_endless_record_shown = true
		var key := "UI_TRIAL_FIRST_CLEAR" if _trial_previous_best == 0 else "UI_ENDLESS_NEW_BEST"
		queue_banner(tr(key) % index, BANNER_HOLD, false, 0.0)


func _on_boss_phase_changed(phase: int) -> void:
	boss_bar.set_phase(phase)
	if not _boss_banner_shown:
		_boss_banner_shown = true
		queue_banner(tr("UI_BOSS"), BOSS_BANNER_HOLD, true)
	elif phase >= 2 and boss_bar.boss_id != &"morgana":
		var angry := tr("UI_BOSS_ANGRY") if boss_bar.boss_id == &"black_knight" \
				else tr("UI_BOSS_ANGRY_NAMED") % boss_bar.name_label.text
		queue_banner(angry, BOSS_BANNER_HOLD, true)


func _on_level_completed(level_id: StringName) -> void:
	boss_bar.spell_sign.suspend(true)
	_clear_boss_tactic()
	var id := String(level_id)
	var boss_map := {
		"1-6": ["ch1_clear", "boss_black_knight"],
		"2-6": ["ch2_clear", "boss_green_knight"],
		"3-6": ["ch3_clear", "boss_morgana"],
		"4-6": ["ch4_clear", "boss_kraken"],
		"5-6": ["ch5_clear", "boss_twin_dragons"],
		"6-6": ["ch6_clear"],
	}
	if boss_map.has(id):
		for ach_id: String in boss_map[id]:
			GameCenterService.unlock(ach_id)
	celebrate()


func _on_level_failed(_level_id: StringName) -> void:
	boss_bar.spell_sign.suspend(true)
	_clear_boss_tactic()
	combo.set_count(0)
	_banner_queue.clear()


## 先展旗，再讓玩家讀清楚章節結算前的勝利標題。
func celebrate() -> void:
	if _celebrating:
		return
	_celebrating = true
	combo.set_count(0)
	_hide_ultimate()
	_banner_queue.clear()
	banner.hide()
	_layout_celebration(SafeArea.get_safe_rect())
	celebration.scale = Vector2(0.87, 0.95)
	celebration.modulate.a = 0.0
	celebration_label.modulate.a = 0.0
	celebration.show()
	_celebration_tween = create_tween().set_ignore_time_scale(true)
	_celebration_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_celebration_tween.tween_property(celebration, "modulate:a", 1.0, 0.18)
	_celebration_tween.parallel().tween_property(celebration, "scale", Vector2.ONE, 0.32)
	_celebration_tween.parallel().tween_property(celebration_label, "modulate:a", 1.0, 0.18).set_delay(0.12)
	_celebration_tween.tween_interval(maxf(0.0, CONFIG.celebration_time - 0.56))
	_celebration_tween.tween_property(celebration, "modulate:a", 0.0, 0.24)
	_celebration_tween.tween_callback(celebration.hide)


func is_celebrating() -> bool:
	return celebration.visible


func _spawn_fx(scene: PackedScene, at: Vector2) -> CPUParticles2D:
	if scene == null:
		return null
	var fx := scene.instantiate() as CPUParticles2D
	if fx == null:
		return null
	fx.position = at
	fx.z_index = 0
	add_child(fx)
	return fx


static func is_boss_level(level_id: StringName) -> bool:
	var id := String(level_id)
	return id.ends_with("-6") or id.ends_with("_6") or id.contains("boss")


# --------------------------------------------------------------------------
# 橫幅
# --------------------------------------------------------------------------

## 目前顯示中與排隊中的橫幅文字(測試用)。
func banner_texts() -> PackedStringArray:
	var out: PackedStringArray = []
	if banner.visible:
		out.append(banner_label.text)
	for item in _banner_queue:
		out.append(String(item["text"]))
	return out


func queue_banner(text: String, hold: float, boss: bool, delay: float = 0.0) -> void:
	_banner_queue.append({"text": text, "hold": hold, "boss": boss, "delay": delay})
	if _banner_tween == null or not _banner_tween.is_running():
		_next_banner()


func _next_banner() -> void:
	if _banner_queue.is_empty():
		banner.visible = false
		return
	var item: Dictionary = _banner_queue[0]
	var delay: float = item.get("delay", 0.0)
	if _banner_tween != null:
		_banner_tween.kill()
	if delay > 0.0:
		item["delay"] = 0.0
		banner.visible = false
		_banner_tween = create_tween()
		_banner_tween.tween_interval(delay)
		_banner_tween.tween_callback(_next_banner)
		return
	_banner_queue.pop_front()
	_header_banner = item["text"] in [tr("UI_BOSS"), tr("UI_MIDBOSS"), tr("UI_WAVE_FINAL")]
	if _header_banner:
		var ribbon := StyleBoxFlat.new()
		ribbon.bg_color = Color("182838")
		ribbon.border_color = Color("d8ae63")
		ribbon.set_border_width_all(1)
		ribbon.set_corner_radius_all(3)
		banner.add_theme_stylebox_override("panel", ribbon)
		banner_label.add_theme_font_size_override("font_size", 9)
		banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		banner_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	else:
		banner.remove_theme_stylebox_override("panel")
		banner_label.remove_theme_font_size_override("font_size")
	banner_label.text = item["text"]
	banner.self_modulate = Color(PaletteColors.VIOLET) if item["boss"] and not _header_banner else Color.WHITE
	banner.visible = true
	_layout_banner(SafeArea.get_safe_rect())
	var rest := banner.position
	banner.position = rest if _header_banner else rest - Vector2(0, 6)
	banner.modulate.a = 0.0
	_banner_tween = create_tween()
	_banner_tween.tween_property(banner, "position", rest, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_banner_tween.parallel().tween_property(banner, "modulate:a", 1.0, 0.18)
	if item["boss"]:
		for dx: float in [-2.0, 2.0, -2.0, 2.0, 0.0]:
			_banner_tween.tween_property(banner, "position", rest + Vector2(dx, 0), 0.05)
	_banner_tween.tween_interval(item["hold"])
	_banner_tween.tween_property(banner, "modulate:a", 0.0, 0.25)
	_banner_tween.tween_callback(_next_banner)


func _refresh_resonance() -> void:
	active_element = EquipmentInventory.resonance(GameState.run_equipment, String(GameState.hero_class))
	resonance_icon.visible = active_element != ""
	resonance_label.visible = active_element != ""
	resonance_icon.texture = ElementArt.icon(active_element)
	resonance_label.add_theme_color_override("font_color", ElementArt.color(active_element))


func _on_boss_intent(enemy_id: StringName, intent: StringName, remaining: float) -> void:
	if enemy_id == &"morgana" and boss_bar.boss_id == enemy_id:
		boss_bar.spell_sign.set_intent(intent)
		return
	if enemy_id == &"green_knight" and boss_bar.boss_id != enemy_id:
		return
	if enemy_id not in [&"scarecrow_captain", &"green_knight"]:
		return
	if intent == &"" or _celebrating:
		_clear_boss_tactic()
		relayout()
		return
	var prefix := "UI_GREEN_" if enemy_id == &"green_knight" else "UI_CAPTAIN_"
	var key := prefix + String(intent).to_upper()
	_boss_intent = intent
	_boss_hint = tr(key) % remaining if enemy_id == &"scarecrow_captain" and intent == &"opening" else tr(key)
	var evade := ""
	match intent:
		&"throw", &"chase", &"windup", &"return": evade = "UI_EVADE_SIDE"
		&"sweep": evade = "UI_EVADE_ARC"
		&"returning": evade = "UI_EVADE_PATH"
	combat_readout.set_boss_evasion(evade)
	boss_tactic.show()
	_refresh_boss_tactic()


func _clear_boss_tactic() -> void:
	boss_tactic.hide()
	_boss_intent = &""
	_boss_hint = ""
	combat_readout.set_boss_evasion("")


func _on_warning_changed(active: bool) -> void:
	guard_coach.set_warning(active)
	if _boss_intent in [&"opening", &"rally"] and boss_tactic.visible:
		_refresh_boss_tactic()


func _refresh_boss_tactic() -> void:
	# A boss opening can coincide with another enemy's active attack.
	var blocked := _boss_intent in [&"opening", &"rally"] and combat_readout.warning_active
	boss_tactic.text = tr("UI_COACH_DANGER") if blocked else _boss_hint
	boss_tactic.add_theme_color_override("font_color", Color("abefda") if _boss_intent == &"opening" and not blocked else Color("ffe3a7"))
	relayout()


## The paid revive keeps the current arena and HUD. A full retry creates new ones.
func resume_after_revive() -> void:
	boss_bar.spell_sign.suspend(false)
	combat_readout.resume_after_revive()
	companion_guard.resume_after_revive()
	if dash_control != null:
		dash_control.resume_after_revive()


func show_guard_lesson() -> void:
	guard_coach.begin()
	relayout()
