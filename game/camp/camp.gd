class_name Camp
extends Node
## 營地(DEV_PLAN 11 D1、4.9、15 DP1)。
##
## 夜裡的圓桌與營火,卸下盔甲的金毛趴在火旁搖尾巴;第 3 關以後鬥牛犬也坐在火旁。三個入口:
## - 小遊戲「拉扯王室卷軸」(玩完回到這裡,獎勵已套用到 GameState)
## - 訓練(v2.4 DV1):打開 game/camp/training.tscn(用零食買永久升級),關掉後回到選單
## - 同伴：從火邊實際在場的人中選一位，交談、聽琴或看他施法。
## - 繼續冒險:發出 EventBus.camp_left。營地不會自己消失,由 B 線的流程移除。
## 點金毛可以摸摸頭:冒愛心、播 pet、手機輕震,滿意度小幅增加(每次營地有上限,見 CampConfig)。
##
## 梅林(DEV_PLAN 16 DS2)坐在圓桌後面,偶爾施法冒閃光;點他會說一句 CAMP_MERLIN_XX(對話泡泡)。
##
## 進入時(_ready)發出 EventBus.camp_entered,並播放營地音樂(Music.play(&"camp"))。
## 營地故事(DS1):第一次營地播 camp1、第二次播 camp2(CampConfig.story_paths,依 GameState.level_index),
## 用營地自己的對白框(ui/dialogue/dialogue_box.tscn 的實例,第 40 層)播放;播完選單才滑出來。
## 每次進營地只播一次(玩完小遊戲回來不會再播);對白檔不存在時略過,直接顯示選單。
## 畫面:放在 CanvasLayer(CampConfig.canvas_layer)內,用 SafeArea 排版,
## 填滿任何大小的畫面(180×320 至 196×426 等),畫面大小改變時重新排版。
##
## v2.6 三章(DEV_PLAN 4.13、19 DV1 至 DV3),依 GameState.chapter:
## - 對白:第一章 camp1、camp2;第 N 章(N ≥ 2)cN_camp1、cN_camp2(CampConfig.chapter_story_path_format)。
## - 第二章起鬥牛犬一開始就在、蘭斯洛特站在圓桌右後方(點他說 CAMP_LANCELOT_XX)。
## - 第三章梅林被抓走了:湖中仙女坐在梅林的位置(點她說 CAMP_LADY_XX)。
## - 場景:第一章草地夜空、第二章城牆下的營火、第三章湖邊洞口與月光(CampScenery.chapter)。
## - 小遊戲:第二章起「拉扯王室卷軸」與「叫醒騎士」輪流(CampConfig.minigame_rotation)。
##
## v2.7 六章(DEV_PLAN 4.14、20 DW1 至 DW3;docs/STORY.md 第 18 節):
## - 第四至六章誰在營地、站在哪裡由 CampConfig.cast_layouts 決定(第一至三章仍用 v2.6 的規則):
##   第四章梅林、貝德維爾、崔斯坦;第五章梅林、蘭斯洛特、高文(貝德維爾留在卡美洛;
##   第二次營地桌上有摩根娜的水晶球);第六章全員,第二次營地再加上湖中仙女與摩根娜。
## - 同伴(CampFriend,資料在 CampConfig.friends):點崔斯坦說 CAMP_TRISTAN_XX、點高文說 CAMP_GAWAIN_XX
##   (tap_friend(),訊號 friend_spoke)。
## - 場景:第四章海灘營火與星空、第五章雪山小屋與溫泉蒸氣、第六章秋天山丘上的野外圓桌(CampChapterScenes)。
## - 小遊戲:第四章起三個輪流(加上「接住跳跳魚」FishMinigame,見 CampConfig.minigame_rotation_counts)。

const Company := preload("res://game/camp/camp_company.gd")
const Waystation := preload("res://game/camp/camp_waystation.gd")
const FieldArt := preload("res://ui/illustrated/campaign_field_art.gd")
const TRAINING_DEFAULTS := preload("res://game/camp/training_config.tres")
const GAUGE_WIDTH := 55.0
const HEAD_WIDTH := 172.0

const DEFAULT_GOLDIE_FRAMES_PATH: String = "res://game/camp/art/camp_goldie_frames.tres"
const FALLBACK_GOLDIE_FRAMES_PATH: String = "res://assets/sprites/goldie/goldie_frames.tres"
const BULLDOG_FRAMES_PATH: String = "res://assets/sprites/bulldog/bulldog_frames.tres"
const DEFAULT_MINIGAME_PATH: String = "res://game/minigames/scroll/scroll_minigame.tscn"
const HEART_PATH: String = "res://assets/fx/particles/heart.tscn"
const SPARKLE_PATH: String = "res://assets/fx/particles/sparkle.tscn"
const DIALOGUE_BOX_PATH: String = "res://ui/dialogue/dialogue_box.tscn"
const MERLIN_FRAMES_PATH: String = "res://assets/sprites/merlin/merlin_frames.tres"
const TRAINING_PATH: String = "res://game/camp/training.tscn"
const SNACK_FRAMES_PATH: String = "res://assets/fx/snack/snack_frames.tres"
const LANCELOT_FRAMES_PATH: String = "res://assets/sprites/lancelot/lancelot_frames.tres"
const LADY_FRAMES_PATH: String = "res://assets/sprites/lady_lake/lady_lake_frames.tres"

## 小遊戲開始時發出(給沙盒與測試看)。
signal minigame_opened(minigame: MinigameBase)
signal minigame_closed(score: int, grade: int)
## 摸了金毛一下。rewarded:這一下有沒有增加滿意度。
signal goldie_petted(rewarded: bool)
## 營地故事播完(或略過),選單出現。沒有故事時不發出。
signal story_finished()
## 梅林(第三章是湖中仙女)說了一句話(翻譯鍵)。
signal merlin_spoke(key: String)
## v2.6:蘭斯洛特說了一句話(翻譯鍵)。
signal lancelot_spoke(key: String)
## v2.7:同伴(崔斯坦、高文、摩根娜、第六章的湖中仙女)被點了。key:說的話(翻譯鍵;只做動作時是空字串)。
signal friend_spoke(id: StringName, key: String)
## v2.4:訓練介面打開、關閉;在訓練裡買了一級(B 線想立即套用時可以聽這個)。
signal training_opened(training: CampTraining)
signal training_closed()
signal company_closed()
signal training_upgraded(id: StringName, new_level: int)

@export var config: CampConfig
## Active chapter supplied by the campaign before entering.
var route_chapter: ChapterData

var minigame_plays: int = 0
var last_grade: int = -1
var has_left: bool = false
## 這次營地摸頭的次數,與其中有增加滿意度的次數。
var pet_count: int = 0
var pet_rewards: int = 0
## 測試與沙盒用:指定要播的營地對白(不用 data/story/ 的檔案)。要在加入場景樹之前設定。
var story_override: DialogueScript
## 這次營地有沒有播過故事。
var story_played: bool = false
## 這次營地點梅林(或湖中仙女)的次數(有說話的)。
var merlin_taps: int = 0
## 這次營地點蘭斯洛特的次數(有說話的)。
var lancelot_taps: int = 0
## v2.7:這次營地點同伴的次數(有反應的)。
var friend_taps: int = 0

var _layer: CanvasLayer
var _root: Control
var _sky: CampScenery
var _ground: CampScenery
var _glow: CampScenery
var _actors: Node2D
var _goldie: CampGoldie
var _bulldog: AnimatedSprite2D
var _embers: CPUParticles2D
var _smoke: CPUParticles2D
var _front: Control
var _stats: Control
var _header: Panel
var _title: Label
var _camp_stamp: TextureRect
var _stop: Label
var _wallet: Label
var _wallet_caption: Label
var _vigor_amount: Label
var _satisfaction_amount: Label
var _training_entries: Array[Dictionary]
var _activity_detail: Label
var _training_detail: Label
var _company_detail: Label
var _equipment_detail: Label
var _destination: Label
var _equipment_button: Button
var _vigor_label: Label
var _satisfaction_label: Label
var _bonus_label: Label
var _menu: VBoxContainer
var _minigame_button: Button
var _training_button: Button
var _company: CampCompany
var _companion_button: Button
var _continue_button: Button
var _toast: Label
var _toast_left: float = 0.0
var _pet_zone: Control
var _bulldog_zone: Control
var _fade: ColorRect
var _minigame: MinigameBase
var _training: CampTraining
var _snack_texture: Texture2D
var _snack_pulse: float = 0.0
var _time: float = 0.0
var _shown_vigor: float = 0.0
var _shown_satisfaction: float = 0.0
var _bar_pulse: Dictionary = {"vigor": 0.0, "satisfaction": 0.0}
var _last_pet_time: float = -100.0
var _bark_left: float = 0.0
var _bulldog_hop: float = 0.0
var _fireflies: Array[Vector4] = []
## 飛向滿意度條的愛心:{"from": Vector2, "age": float}
var _flying_hearts: Array[Dictionary] = []
## 跳起的數字:{"text": String, "pos": Vector2, "age": float, "color": Color}
var _floaters: Array[Dictionary] = []
var _fire_spot: Vector2 = Vector2.ZERO
var _bulldog_spot: Vector2 = Vector2.ZERO
var _menu_rest: Vector2 = Vector2.ZERO
var _intro: float = 0.0
var _rng := RandomNumberGenerator.new()
var _dialogue: CanvasLayer
var _story_playing: bool = false
var _merlin: CampMerlin
var _merlin_zone: Control
var _merlin_bubble: MinigameSpeechBubble
var _last_merlin_tap: float = -100.0
var _lancelot: CampLancelot
var _lancelot_zone: Control
var _last_lancelot_tap: float = -100.0
## 每位說話的人的「抽籤袋」:{說話的人: {"bag": PackedStringArray, "last": String}}
var _line_bags: Dictionary = {}
var _line_rng := RandomNumberGenerator.new()
## 這次營地用的小遊戲(依章輪流)與它的按鈕文字。
var _minigame_scene: PackedScene
var _minigame_key: String = "UI_CAMP_MINIGAME"
## v2.7:這次營地的人物表(CampConfig.cast_layouts 的一項;空 = 用 v2.6 的規則)。
var _cast: Dictionary = {}
## v2.7:同伴(id → CampFriend)與它們的觸控範圍(id → Control)。
var _friends: Dictionary = {}
var _friend_zones: Dictionary = {}
var _last_friend_tap: Dictionary = {}


func _ready() -> void:
	if config == null:
		config = CampConfig.new()
	_load_defaults()
	if route_chapter == null and GameState.chapter in range(1, GameState.CHAPTER_COUNT + 1):
		var chapter_path := "res://data/levels/chapter_%d.tres" % GameState.chapter
		if ResourceLoader.exists(chapter_path):
			route_chapter = load(chapter_path) as ChapterData
	_training_entries = _read_training_entries()
	_rng.seed = 2026
	_line_rng.randomize()
	_build()
	_shown_vigor = _vigor_ratio()
	_shown_satisfaction = _satisfaction_ratio()
	_refresh_stats()
	EventBus.snacks_changed.connect(func(_snacks: int) -> void: _refresh_stats())
	EventBus.vigor_changed.connect(func(_vigor: int, _maximum: int) -> void: _refresh_stats())
	_layout()
	_fade_in()
	if config.music_track != &"":
		Music.play(config.music_track)
	EventBus.camp_entered.emit()
	_start_story()
	if not _story_playing:
		_minigame_button.grab_focus(true)


func _load_defaults() -> void:
	# 用 duplicate:補上預設圖時不改到共用的 .tres。
	if config.goldie_frames == null or config.bulldog_frames == null or config.minigame_scene == null or config.heart_particles == null \
			or config.dialogue_box_scene == null or config.merlin_frames == null or config.merlin_sparkle_particles == null:
		config = config.duplicate() as CampConfig
	if config.goldie_frames == null:
		if ResourceLoader.exists(DEFAULT_GOLDIE_FRAMES_PATH):
			config.goldie_frames = load(DEFAULT_GOLDIE_FRAMES_PATH) as SpriteFrames
		elif ResourceLoader.exists(FALLBACK_GOLDIE_FRAMES_PATH):
			config.goldie_frames = load(FALLBACK_GOLDIE_FRAMES_PATH) as SpriteFrames
			config.goldie_animation = &"sleep"
			config.goldie_flip = false
	if config.bulldog_frames == null and ResourceLoader.exists(BULLDOG_FRAMES_PATH):
		config.bulldog_frames = load(BULLDOG_FRAMES_PATH) as SpriteFrames
	if config.minigame_scene == null and ResourceLoader.exists(DEFAULT_MINIGAME_PATH):
		config.minigame_scene = load(DEFAULT_MINIGAME_PATH) as PackedScene
	if config.heart_particles == null and ResourceLoader.exists(HEART_PATH):
		config.heart_particles = load(HEART_PATH) as PackedScene
	if config.dialogue_box_scene == null and ResourceLoader.exists(DIALOGUE_BOX_PATH):
		config.dialogue_box_scene = load(DIALOGUE_BOX_PATH) as PackedScene
	if config.merlin_frames == null and ResourceLoader.exists(MERLIN_FRAMES_PATH):
		config.merlin_frames = load(MERLIN_FRAMES_PATH) as SpriteFrames
	if config.merlin_sparkle_particles == null and ResourceLoader.exists(SPARKLE_PATH):
		config.merlin_sparkle_particles = load(SPARKLE_PATH) as PackedScene
	if config.training_scene == null and ResourceLoader.exists(TRAINING_PATH):
		config = config.duplicate() as CampConfig
		config.training_scene = load(TRAINING_PATH) as PackedScene
	if (config.lancelot_frames == null and ResourceLoader.exists(LANCELOT_FRAMES_PATH)) \
			or (config.lady_frames == null and ResourceLoader.exists(LADY_FRAMES_PATH)):
		config = config.duplicate() as CampConfig
		if config.lancelot_frames == null and ResourceLoader.exists(LANCELOT_FRAMES_PATH):
			config.lancelot_frames = load(LANCELOT_FRAMES_PATH) as SpriteFrames
		if config.lady_frames == null and ResourceLoader.exists(LADY_FRAMES_PATH):
			config.lady_frames = load(LADY_FRAMES_PATH) as SpriteFrames
	_apply_chapter_palette()
	_cast = cast_layout()
	_pick_minigame()
	if ResourceLoader.exists(SNACK_FRAMES_PATH):
		var snack := load(SNACK_FRAMES_PATH) as SpriteFrames
		if snack != null and snack.has_animation(&"default") and snack.get_frame_count(&"default") > 0:
			_snack_texture = snack.get_frame_texture(&"default", 0)


func _read_training_entries() -> Array[Dictionary]:
	if config.training_scene == null:
		return []
	var panel := config.training_scene.instantiate()
	var entries: Array[Dictionary] = []
	if panel is CampTraining:
		var settings: TrainingConfig = panel.config if panel.config != null else TRAINING_DEFAULTS
		entries = TrainingShop.load_entries(settings.upgrade_paths)
	panel.free()
	return entries


## Keep pad events local to the camp controls that currently own focus.
func _input(event: InputEvent) -> void:
	if not event is InputEventJoypadButton or _menu == null:
		return
	var owner := get_viewport().gui_get_focus_owner()
	var controls: Control = _company if _company != null else _menu
	if owner == null or not controls.is_visible_in_tree() or not controls.is_ancestor_of(owner):
		return
	var pad := event as InputEventJoypadButton
	var action: StringName
	match pad.button_index:
		JOY_BUTTON_A: action = &"ui_accept"
		JOY_BUTTON_B when _company != null:
			if pad.pressed:
				_company.back()
			get_viewport().set_input_as_handled()
			return
		JOY_BUTTON_DPAD_LEFT: action = &"ui_left"
		JOY_BUTTON_DPAD_RIGHT: action = &"ui_right"
		JOY_BUTTON_DPAD_UP: action = &"ui_up"
		JOY_BUTTON_DPAD_DOWN: action = &"ui_down"
		_: return
	if not pad.is_action(action):
		var mapped := InputEventAction.new()
		mapped.action = action
		mapped.pressed = pad.pressed
		get_viewport().push_input(mapped, true)
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_time += delta
	_intro += delta
	if _toast_left > 0.0:
		_toast_left -= delta
		_toast.visible = _toast_left > 0.0
	if not _sky.visible:
		# 小遊戲中:條保持原樣,回到營地時才看得到它長上去。
		return
	_shown_vigor = move_toward(_shown_vigor, _vigor_ratio(), delta * 0.8)
	_shown_satisfaction = move_toward(_shown_satisfaction, _satisfaction_ratio(), delta * 0.8)
	for key: String in _bar_pulse:
		_bar_pulse[key] = maxf(0.0, float(_bar_pulse[key]) - delta * 2.5)
	var flicker := 1.0 + config.fire_flicker * (0.6 * sin(_time * 9.0) + 0.3 * sin(_time * 23.0 + 1.3) + 0.25 * sin(_time * 3.7))
	for part: CampScenery in [_sky, _ground, _glow]:
		part.flicker = flicker
		part.advance(delta)
	_bark_left = maxf(0.0, _bark_left - delta)
	_snack_pulse = maxf(0.0, _snack_pulse - delta * 2.5)
	_bulldog_hop = maxf(0.0, _bulldog_hop - delta)
	if _bulldog != null and _bulldog.visible:
		_bulldog.position = _bulldog_spot + Vector2(0, -roundf(sin(_bulldog_hop / 0.3 * PI) * 3.0) if _bulldog_hop > 0.0 else 0.0)
	_update_effects(delta)
	_animate_menu()
	_front.queue_redraw()
	_stats.queue_redraw()


# --- 公開方法(B 線、沙盒、測試、截圖) ---

## 目前開著的小遊戲(沒有時是 null)。
func get_minigame() -> MinigameBase:
	return _minigame


## 目前開著的訓練介面(沒有時是 null)。
func get_training() -> CampTraining:
	return _training


func is_menu_visible() -> bool:
	return _menu.visible


func get_goldie() -> CampGoldie:
	return _goldie


## 鬥牛犬是否坐在營火旁(第 3 關以後)。
func is_bulldog_visible() -> bool:
	return _bulldog != null and _bulldog.visible


func get_merlin() -> CampMerlin:
	return _merlin


## 營地的對話泡泡(梅林、湖中仙女與蘭斯洛特共用一個:一次只有一個人說話)。
func get_merlin_bubble() -> MinigameSpeechBubble:
	return _merlin_bubble


func get_lancelot() -> CampLancelot:
	return _lancelot


## 蘭斯洛特是否在營地(第二章起)。
func is_lancelot_visible() -> bool:
	return _lancelot != null and _lancelot.visible


## 湖中仙女在營地:第三章坐在梅林的位置;第六章第二次營地和梅林一起(v2.7)。
func is_lady_present() -> bool:
	if not _cast.is_empty():
		return _cast.has("lady_lake")
	return config.lady_from_chapter > 0 and GameState.chapter == config.lady_from_chapter


## 坐在梅林位置(圓桌後面左邊、點她說 CAMP_LADY_XX)的是湖中仙女:梅林不在、仙女在(第三章)。
func is_lady_hosting() -> bool:
	if not _cast.is_empty():
		return _cast.has("lady_lake") and not _cast.has("merlin")
	return is_lady_present()


## v2.7:這次營地的人物表(CampConfig.cast_layouts):{人: 相對圓桌中心的位置}。
## 先找 "章-第幾次營地",再找 "章";沒有時傳回空字典(用 v2.6 的規則)。
func cast_layout() -> Dictionary:
	var number := maxi(camp_number(), 1)
	for key: String in ["%d-%d" % [GameState.chapter, number], str(GameState.chapter)]:
		if config.cast_layouts.has(key):
			return config.cast_layouts[key]
	return {}


## v2.7:這次營地在場的同伴代號(CampFriend;不含梅林、蘭斯洛特、鬥牛犬)。
func friend_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for id: StringName in _friends:
		ids.append(id)
	return ids


func get_friend(id: StringName) -> CampFriend:
	return _friends.get(id) as CampFriend


## 同伴在營地而且看得到(小遊戲中看不到)。
func is_friend_visible(id: StringName) -> bool:
	var friend := get_friend(id)
	return friend != null and friend.visible


## 第五章第二次營地:桌上有摩根娜的水晶球(她用水晶球說話)。
func has_crystal_ball() -> bool:
	return _cast.has("crystal_ball")


## 這次營地是這一章的第幾次營地(1 或 2;不是營地的 level_index 傳回 0)。
func camp_number() -> int:
	return int(config.camp_numbers.get(GameState.level_index, 0))


## 這次營地的小遊戲場景(依章輪流,見 CampConfig.minigame_rotation)。
func current_minigame_scene() -> PackedScene:
	return _minigame_scene


## 營地自己的對白框(ui/dialogue/dialogue_box.tscn 的實例)。
func get_dialogue_box() -> CanvasLayer:
	return _dialogue


## 營地故事正在播放(選單還沒出現)。
func is_story_playing() -> bool:
	return _story_playing


## 略過營地故事(等同按對白框的「略過」)。測試、沙盒與截圖用。
func skip_story() -> void:
	if _story_playing and _dialogue != null and _dialogue.has_method(&"skip"):
		_dialogue.call(&"skip")


## 這次營地要播的對白:story_override,或依章的對白檔(story_path())。沒有時傳回 null。
func story_script() -> DialogueScript:
	if story_override != null:
		return story_override
	var path := story_path()
	if path == "" or not ResourceLoader.exists(path):
		return null
	return load(path) as DialogueScript


## 這次營地的對白檔路徑:第一章 CampConfig.story_paths[GameState.level_index](camp1、camp2);
## 第 N 章(N ≥ 2)chapter_story_path_format(cN_camp1、cN_camp2)。不是營地的 level_index 傳回空字串。
func story_path() -> String:
	if GameState.chapter >= 2 and config.chapter_story_path_format != "":
		var number := camp_number()
		if number <= 0:
			return ""
		return config.chapter_story_path_format % [GameState.chapter, number]
	return config.story_paths.get(GameState.level_index, "")


## 按下「拉扯王室卷軸」。測試與沙盒也可以直接呼叫。
func open_minigame(visit_activity: StringName = &"") -> void:
	if has_left or not _menu.visible or _minigame != null or _story_playing or _training != null:
		return
	Sfx.play(&"ui_tap")
	if config.minigame_plays_per_visit > 0 and minigame_plays >= config.minigame_plays_per_visit:
		_show_toast(tr("CAMP_MINIGAME_DONE"))
		return
	var selected := _minigame_scene
	if visit_activity != &"":
		var index := config.minigame_rotation_keys.find(visit_activity)
		if index >= 0 and index < config.minigame_rotation.size():
			selected = config.minigame_rotation[index]
	if selected == null:
		_show_toast(tr("UI_COMING_SOON"))
		return
	_minigame = selected.instantiate() as MinigameBase
	if _minigame == null:
		push_error("CampConfig.minigame_scene 的根節點必須繼承 MinigameBase")
		return
	_minigame.finished.connect(_on_minigame_finished)
	_minigame.closed.connect(_on_minigame_closed)
	_set_camp_visible(false)
	_floaters.clear()
	_flying_hearts.clear()
	minigame_opened.emit(_minigame)
	_root.add_child(_minigame)
	_root.move_child(_fade, -1)
	_fade_in()


## 按下「訓練」(v2.4 DV1):打開訓練介面,蓋在營地上面;關掉後回到選單。
func open_training() -> void:
	if has_left or not _menu.visible or _minigame != null or _story_playing or _training != null:
		return
	if config.training_scene == null:
		Sfx.play(&"ui_tap")
		_show_toast(tr("UI_COMING_SOON"))
		return
	_training = config.training_scene.instantiate() as CampTraining
	if _training == null:
		push_error("CampConfig.training_scene 的根節點必須是 CampTraining")
		return
	Sfx.play(&"ui_tap")
	_training.closed.connect(_on_training_closed)
	_training.upgraded.connect(func(id: StringName, level: int) -> void: training_upgraded.emit(id, level))
	_toast_left = 0.0
	_set_camp_visible(false)
	_root.add_child(_training)
	_root.move_child(_fade, -1)
	training_opened.emit(_training)


## Only characters whose camp actors are present get a seat. The chapter-five crystal ball is scenery.
func company_members() -> Array[StringName]:
	var ids: Array[StringName] = []
	if is_merlin_visible():
		ids.append(&"lady_lake" if is_lady_hosting() else &"merlin")
	if is_bulldog_visible():
		ids.append(&"bulldog")
	if is_lancelot_visible():
		ids.append(&"lancelot")
	for id in friend_ids():
		if is_friend_visible(id):
			ids.append(id)
	return ids


func open_companion() -> void:
	if has_left or not _menu.visible or _story_playing or _training != null or _minigame != null or _company != null:
		return
	var members := company_members()
	if members.is_empty():
		return
	Sfx.play(&"ui_tap")
	_menu.hide()
	_toast.hide()
	_toast_left = 0.0
	_merlin_bubble.hide_bubble()
	_refresh_stats()
	_company = Company.new()
	_company.visit_requested.connect(_visit_company)
	_company.closed.connect(_close_company)
	_root.add_child(_company)
	_company.present(members)


func _visit_company(id: StringName) -> void:
	if _company == null or not _company.members.has(id):
		return
	var line := ""
	match id:
		&"merlin":
			line = tap_merlin()
		&"lady_lake" when is_lady_hosting():
			line = tap_merlin()
		&"bulldog":
			if tap_bulldog():
				line = "CAMP_BULLDOG_BARK"
		&"lancelot":
			line = tap_lancelot()
		_:
			var before := friend_taps
			line = tap_friend(id)
			if id == &"morgana" and friend_taps > before and line.is_empty():
				line = "UI_CAMP_MORGANA_GESTURE"
	if not line.is_empty():
		# Preserve the stage action and give the player time to read its original line.
		_merlin_bubble.hide_bubble()
		_company.show_response(id, tr(line))


func _close_company() -> void:
	if _company == null:
		return
	_company.hide()
	_company.queue_free()
	_company = null
	_menu.show()
	_companion_button.grab_focus(true)
	_refresh_stats()
	company_closed.emit()


func set_armory_open(value: bool) -> void:
	_menu.visible = not value
	if not value:
		_refresh_stats()
		_equipment_button.grab_focus(true)


## 按下「繼續冒險」。
func leave_camp() -> void:
	if has_left or not _menu.visible or _minigame != null or _story_playing or _training != null:
		return
	has_left = true
	Sfx.play(&"ui_tap")
	for button: Button in [_minigame_button, _training_button, _companion_button, _equipment_button, _continue_button]:
		button.disabled = true
	EventBus.camp_left.emit()


## 摸摸金毛的頭。傳回 true 表示這一下增加了滿意度(每次營地有上限)。
## 太快連點(pet_cooldown_sec 之內)不算。
func pet_goldie() -> bool:
	if has_left or _minigame != null or _goldie == null or _story_playing or _training != null:
		return false
	if _time - _last_pet_time < config.pet_cooldown_sec:
		return false
	_last_pet_time = _time
	pet_count += 1
	_goldie.pet()
	Sfx.play(&"pet")
	CanineVoice.play(&"pet", &"", -6.0)
	Haptics.play(&"light")
	_spawn_particles(config.heart_particles, _goldie.head_position() + Vector2(0, -6))
	var rewarded := pet_rewards < config.pet_rewards_per_visit and config.pet_satisfaction_gain > 0 \
			and GameState.satisfaction < MinigameGrading.SATISFACTION_MAX
	if rewarded:
		pet_rewards += 1
		var before := GameState.satisfaction
		GameState.satisfaction = clampi(GameState.satisfaction + config.pet_satisfaction_gain,
				MinigameGrading.SATISFACTION_MIN, MinigameGrading.SATISFACTION_MAX)
		_flying_hearts.append({"from": _goldie.head_position() + Vector2(0, -10), "age": 0.0,
				"gain": GameState.satisfaction - before})
		_satisfaction_amount.text = "%d/%d" % [GameState.satisfaction, MinigameGrading.SATISFACTION_MAX]
	if pet_count == 1:
		GameCenterService.unlock("campfire_pats")
		refresh_trophy_hall()
	goldie_petted.emit(rewarded)
	return rewarded


## 點鬥牛犬:「汪!」
func tap_bulldog() -> bool:
	if has_left or _minigame != null or not is_bulldog_visible() or _story_playing or _training != null:
		return false
	if _bark_left > config.bulldog_bark_sec * 0.5:
		return false
	_bark_left = config.bulldog_bark_sec
	_bulldog_hop = 0.3
	Sfx.play(&"bark")
	CanineVoice.play(&"attack", &"bulldog", -5.0)
	Haptics.play(&"light")
	return true


## 點梅林:施法、閃光、magic 音效、輕震,對話泡泡說一句 CAMP_MERLIN_XX。
## 傳回說的那一句的翻譯鍵;沒有說話(故事中、小遊戲中、連點太快)時傳回空字串。
func tap_merlin() -> String:
	if has_left or _minigame != null or _story_playing or _training != null or not is_merlin_visible():
		return ""
	if _time - _last_merlin_tap < config.merlin_tap_cooldown_sec:
		return ""
	var key := _next_line(&"lady_host" if is_lady_hosting() else &"merlin", host_lines())
	if key == "":
		return ""
	_last_merlin_tap = _time
	merlin_taps += 1
	_merlin.cast()
	Sfx.play(config.merlin_sfx)
	Haptics.play(&"light")
	_merlin_bubble.show_text(tr(key), _merlin.speech_anchor(), config.merlin_bubble_sec)
	merlin_spoke.emit(key)
	return key


## 點蘭斯洛特(第二章起):轉一下長槍、閃光、揮槍音效、輕震,對話泡泡說一句 CAMP_LANCELOT_XX。
## 傳回說的那一句的翻譯鍵;沒有說話時傳回空字串。
func tap_lancelot() -> String:
	if has_left or _minigame != null or _story_playing or _training != null or not is_lancelot_visible():
		return ""
	if _time - _last_lancelot_tap < config.merlin_tap_cooldown_sec:
		return ""
	var key := _next_line(&"lancelot", config.lancelot_lines)
	if key == "":
		return ""
	_last_lancelot_tap = _time
	lancelot_taps += 1
	_lancelot.poke()
	Sfx.play(config.lancelot_sfx)
	CanineVoice.play(&"alert", &"lancelot_shiba", -5.5)
	Haptics.play(&"light")
	_merlin_bubble.show_text(tr(key), _lancelot.speech_anchor(), config.merlin_bubble_sec)
	lancelot_spoke.emit(key)
	return key


## v2.7:點同伴(崔斯坦、高文、摩根娜、第六章的湖中仙女):做動作、發光、音效、輕震,
## 對話泡泡說一句(CampFriendData.lines;沒有台詞的只做動作)。
## 傳回說的那一句的翻譯鍵;沒有說話(故事中、小遊戲中、連點太快、不在營地、沒有台詞)時傳回空字串。
func tap_friend(id: StringName) -> String:
	var friend := get_friend(id)
	if has_left or _minigame != null or _story_playing or _training != null or friend == null or not friend.visible:
		return ""
	if _time - float(_last_friend_tap.get(id, -100.0)) < config.friend_tap_cooldown_sec:
		return ""
	_last_friend_tap[id] = _time
	friend_taps += 1
	friend.poke()
	if friend.data.sfx != &"":
		Sfx.play(friend.data.sfx, 0.0, friend.data.sfx_pitch)
	if id == &"tristan":
		CanineVoice.play(&"cheer", &"tristan_corgi", -5.5)
	Haptics.play(&"light")
	var key := _next_line(id, PackedStringArray(friend.data.lines))
	if key != "":
		_merlin_bubble.show_text(tr(key), friend.speech_anchor(), config.merlin_bubble_sec)
	friend_spoke.emit(id, key)
	return key


## 點崔斯坦(第四章起):彈一下豎琴、飄出音符,說一句 CAMP_TRISTAN_XX。
func tap_tristan() -> String:
	return tap_friend(&"tristan")


## 點高文(第五章起):大鐵鎚敲一下地,說一句 CAMP_GAWAIN_XX。
func tap_gawain() -> String:
	return tap_friend(&"gawain")


## 坐在圓桌後面左邊的人(梅林,第三章是湖中仙女)會說的話。
func host_lines() -> PackedStringArray:
	return config.lady_lines if is_lady_hosting() else config.merlin_lines


func is_merlin_visible() -> bool:
	return _merlin != null and _merlin.visible


## 跳過進場動畫(選單滑入、淡入)。測試與截圖用。
func finish_intro() -> void:
	_intro = 10.0
	_animate_menu()
	if _fade != null:
		_fade.visible = false


## 立刻放一顆流星(截圖用)。
func spawn_shooting_star() -> void:
	_sky.spawn_meteor()


# --- 營地故事(DS1)與梅林(DS2) ---

func _start_story() -> void:
	var script := story_script()
	if script == null or script.lines.is_empty() or _dialogue == null or not _dialogue.has_method(&"play"):
		return
	_story_playing = true
	story_played = true
	_menu.visible = false
	_refresh_stats()
	# 對白框(C 線)的 play() 播完才返回;它沒有 class_name,所以用 call()。
	await _dialogue.call(&"play", script)
	_end_story()


func _end_story() -> void:
	if not _story_playing:
		return
	_story_playing = false
	_menu.visible = _minigame == null
	_intro = 0.0      # 選單從下面滑出來
	_animate_menu()
	_refresh_stats()
	_minigame_button.grab_focus(true)
	story_finished.emit()


## 隨機取一句,一輪說完才重複,而且不會連續兩次說同一句(每位說話的人各有一個抽籤袋)。
func _next_line(speaker: StringName, lines: PackedStringArray) -> String:
	if lines.is_empty():
		return ""
	var state: Dictionary = _line_bags.get(speaker, {"bag": PackedStringArray(), "last": ""})
	var bag: PackedStringArray = state["bag"]
	if bag.is_empty():
		bag = lines.duplicate()
		for i in range(bag.size() - 1, 0, -1):
			var j := _line_rng.randi_range(0, i)
			var tmp := bag[i]
			bag[i] = bag[j]
			bag[j] = tmp
		if bag.size() > 1 and bag[0] == String(state["last"]):
			var first := bag[0]
			bag[0] = bag[bag.size() - 1]
			bag[bag.size() - 1] = first
	var key := bag[0]
	bag.remove_at(0)
	_line_bags[speaker] = {"bag": bag, "last": key}
	return key


## 第 chapter 章在前幾個輪流小遊戲之間輪流(CampConfig.minigame_rotation_counts;沒有寫時用全部)。
func rotation_count(chapter: int) -> int:
	var size := config.minigame_rotation.size()
	var best_from := -1
	var count := size
	for from: int in config.minigame_rotation_counts:
		if from <= chapter and from > best_from:
			best_from = from
			count = config.minigame_rotation_counts[from]
	return clampi(count, mini(1, size), size)


## 依章挑這次營地的小遊戲:第一章(或沒有輪流設定時)用 minigame_scene;
## 第二章起用 minigame_rotation[(章 + 第幾次營地) % 數量](數量見 rotation_count())。
func _pick_minigame() -> void:
	_minigame_scene = config.minigame_scene
	_minigame_key = "UI_CAMP_MINIGAME"
	var rotation := config.minigame_rotation
	if GameState.chapter < config.minigame_rotation_from_chapter or rotation.is_empty():
		return
	var index := (GameState.chapter + maxi(camp_number(), 1)) % rotation_count(GameState.chapter)
	if rotation[index] == null:
		return
	_minigame_scene = rotation[index]
	if index < config.minigame_rotation_keys.size() and config.minigame_rotation_keys[index] != "":
		_minigame_key = config.minigame_rotation_keys[index]


## v2.6 DV2:把這一章的顏色(CampConfig.chapter_palettes)套到一份複製的設定上。
func _apply_chapter_palette() -> void:
	var palette: Dictionary = config.chapter_palettes.get(ChapterLooks.of(GameState.chapter), {})
	if palette.is_empty():
		return
	config = config.duplicate() as CampConfig
	for key: String in palette:
		if key in config:
			config.set(key, palette[key])


# --- 小遊戲 ---

func _on_minigame_finished(_score: int, grade: int) -> void:
	minigame_plays += 1
	last_grade = grade


func _on_minigame_closed() -> void:
	var finished_score := _minigame.score
	var finished_grade := _minigame.grade
	var rewards := _minigame.rewards
	_minigame.queue_free()
	_minigame = null
	_set_camp_visible(true)
	_minigame_button.grab_focus(true)
	_refresh_stats()
	_layout()
	_fade_in()
	_intro = 0.0
	# 獎勵已在玩法結束時入帳，此處只呈現實際變化。
	var sparkle: PackedScene = load(SPARKLE_PATH) if ResourceLoader.exists(SPARKLE_PATH) else null
	if int(rewards.get("vigor", 0)) > 0:
		_bar_pulse["vigor"] = 1.0
		_add_floater("+%d" % int(rewards["vigor"]), _bar_tag(_vigor_label), config.vigor_bar_color)
		_spawn_particles(sparkle, _bar_end(_vigor_label, _vigor_ratio()), _stats)
	if int(rewards.get("satisfaction", 0)) > 0:
		_bar_pulse["satisfaction"] = 1.0
		_add_floater("+%d" % int(rewards["satisfaction"]), _bar_tag(_satisfaction_label), config.satisfaction_bar_color)
		_spawn_particles(sparkle, _bar_end(_satisfaction_label, _satisfaction_ratio()), _stats)
	if int(rewards.get("snacks", 0)) > 0:
		_snack_pulse = 1.0
		_add_floater("+%d" % int(rewards["snacks"]), _snack_tag(), Color("ffe066"))
		_spawn_particles(sparkle, _snack_spot(), _stats)
	if finished_grade >= 2:
		_goldie.pet()
	minigame_closed.emit(finished_score, finished_grade)


func _on_training_closed() -> void:
	if _training == null:
		return
	_training.queue_free()
	_training = null
	_set_camp_visible(true)
	_training_button.grab_focus(true)
	_intro = 0.0      # 選單再滑出來一次
	_animate_menu()
	training_closed.emit()


func _lancelot_present() -> bool:
	if config.lancelot_frames == null:
		return false
	if not _cast.is_empty():
		return _cast.has("lancelot")
	return config.lancelot_from_chapter > 0 and GameState.chapter >= config.lancelot_from_chapter


func _bulldog_present() -> bool:
	if config.bulldog_frames == null:
		return false
	if not _cast.is_empty():
		return _cast.has("bulldog")
	return GameState.level_index >= config.bulldog_from_level_index \
			or (config.bulldog_from_chapter > 0 and GameState.chapter >= config.bulldog_from_chapter)


## 坐在圓桌後面左邊的人在不在(梅林;第三章是湖中仙女)。v2.7 的章由 cast_layouts 決定。
func _host_present() -> bool:
	if _cast.is_empty():
		return true
	return _cast.has("merlin") or _cast.has("lady_lake")


## cast_layouts 裡某人的位置(相對圓桌中心);沒有寫時用 fallback。
func _cast_offset(id: String, fallback: Vector2) -> Vector2:
	var value: Variant = _cast.get(id, fallback)
	return value if value is Vector2 else fallback


func _set_camp_visible(value: bool) -> void:
	for node: CanvasItem in [_sky, _ground, _glow, _actors, _front, _header, _stats, _menu]:
		node.visible = value
	_pet_zone.visible = value
	_bulldog_zone.visible = value and is_bulldog_visible()
	if _merlin != null:
		_merlin.visible = value and _merlin.frames != null and _host_present()
	_merlin_zone.visible = value and is_merlin_visible()
	if _lancelot != null:
		_lancelot.visible = value and _lancelot_present()
	_lancelot_zone.visible = value and is_lancelot_visible()
	for id: StringName in _friends:
		var friend := _friends[id] as CampFriend
		friend.visible = value and friend.data.frames != null
		(_friend_zones[id] as Control).visible = friend.visible
	if not value:
		_toast.visible = false
		_merlin_bubble.hide_bubble()
	_refresh_stats()


func _show_toast(text: String) -> void:
	_toast.text = text
	_toast_left = config.toast_sec
	_toast.visible = true


func _vigor_ratio() -> float:
	var stats := GameState.player_stats
	if stats == null or stats.max_vigor <= 0:
		return 0.0
	return clampf(float(GameState.vigor) / stats.max_vigor, 0.0, 1.0)


func _satisfaction_ratio() -> float:
	return clampf(float(GameState.satisfaction) / MinigameGrading.SATISFACTION_MAX, 0.0, 1.0)


func _refresh_stats() -> void:
	if _vigor_label == null:
		return
	_wallet.text = str(GameState.snacks)
	var maximum := GameState.player_stats.max_vigor if GameState.player_stats != null else 0
	_vigor_amount.text = "%d/%d" % [GameState.vigor, maximum]
	_satisfaction_amount.text = "%d/%d" % [GameState.satisfaction, MinigameGrading.SATISFACTION_MAX]
	if _menu.visible:
		_activity_detail.text = _activity_availability()
		_training_detail.text = Waystation.training_hint(GameState, _training_entries)
		_company_detail.text = tr("CAMP_GUEST_COUNT") % company_members().size()
		var hero := String(GameState.hero_class)
		var gear := EquipmentInventory.loadout(GameState.equipment, hero)
		_equipment_detail.text = tr("CAMP_LOADOUT_COUNT") % [gear.loadouts[hero].size(), EquipmentInventory.SLOTS.size()]
		for button: Button in [_minigame_button, _training_button, _companion_button, _equipment_button, _continue_button]:
			button.accessibility_description = (button.get_node("Detail") as Label).text
	_bonus_label.visible = _menu.visible and GameState.next_level_bonus > 0.0
	_bonus_label.text = tr("CAMP_BONUS") % roundi(GameState.next_level_bonus * 100.0)


func _activity_availability() -> String:
	if _minigame_scene == null:
		return tr("CAMP_ACTIVITY_UNAVAILABLE")
	if config.minigame_plays_per_visit <= 0:
		return tr("CAMP_ACTIVITY_UNLIMITED")
	var remaining := maxi(0, config.minigame_plays_per_visit - minigame_plays)
	return tr("CAMP_ACTIVITY_LEFT") % remaining if remaining > 0 else tr("CAMP_ACTIVITY_FINISHED")


# --- 特效 ---

func _spawn_particles(scene: PackedScene, at: Vector2, parent: Control = null) -> void:
	if scene == null:
		return
	var fx := scene.instantiate()
	if fx is Node2D:
		(fx as Node2D).position = at.round()
	(parent if parent != null else _front).add_child(fx)


func _add_floater(text: String, at: Vector2, color: Color) -> void:
	_floaters.append({"text": text, "pos": at, "age": 0.0, "color": color})


func _bar_end(label: Label, ratio: float) -> Vector2:
	return label.position + Vector2(38.0 + roundf(GAUGE_WIDTH * ratio), 5.0)


## 零食數(右上角)的圖示中心。
func _snack_spot() -> Vector2:
	return _header.position + _wallet_caption.position + Vector2(-4, 5)


## 零食數下面放「+N」的地方(文字的基線)。
func _snack_tag() -> Vector2:
	return _snack_spot() + Vector2(-18.0, 18.0)


## 條右邊放「+N」的地方(文字的基線)。
func _bar_tag(label: Label) -> Vector2:
	return label.position + Vector2(64.0, 11.0)


func _update_effects(delta: float) -> void:
	for f: Dictionary in _floaters:
		f["age"] = float(f["age"]) + delta
	_floaters = _floaters.filter(func(f: Dictionary) -> bool: return float(f["age"]) < 1.1)
	for h: Dictionary in _flying_hearts:
		h["age"] = float(h["age"]) + delta
		if float(h["age"]) >= 0.6 and not h.has("done"):
			h["done"] = true
			_bar_pulse["satisfaction"] = 1.0
			_add_floater("+%d" % int(h["gain"]), _bar_tag(_satisfaction_label), config.satisfaction_bar_color)
	_flying_hearts = _flying_hearts.filter(func(h: Dictionary) -> bool: return float(h["age"]) < 0.6)
	# 還沒摸過時,金毛頭上冒「想被摸」的泡泡
	_goldie.show_hint = pet_count == 0 and _intro >= config.pet_hint_delay_sec and _menu.visible


func _settle_menu() -> void:
	# A pointer can reach the newly exposed menu before the next idle container sort.
	if _menu.is_visible_in_tree():
		_menu.notification(Container.NOTIFICATION_SORT_CHILDREN)
		_menu.get_node("MiddleRow").notification(Container.NOTIFICATION_SORT_CHILDREN)


func _animate_menu() -> void:
	var t := clampf(_intro / 0.35, 0.0, 1.0)
	_menu.modulate.a = lerpf(0.72, 1.0, t)


func _fade_in() -> void:
	_fade.color = Color(0.05, 0.03, 0.1, 1.0)
	_fade.visible = true
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 0.0, maxf(config.fade_sec, 0.01))
	tween.tween_callback(func() -> void: _fade.visible = false)


# --- 建立畫面 ---

func _build() -> void:
	_layer = CanvasLayer.new()
	_layer.name = "Layer"
	_layer.layer = config.canvas_layer
	add_child(_layer)

	_root = Control.new()
	_root.name = "Root"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	MinigameUi.apply_shared_theme(_root)
	_layer.add_child(_root)
	_root.resized.connect(_layout)

	_sky = CampScenery.new(CampScenery.Part.SKY, config, GameState.chapter)
	_sky.crystal_ball = has_crystal_ball()
	_root.add_child(_sky)
	# 梅林畫在夜空與地面之間:地面上的圓桌會蓋住他的下半身,看起來就是坐在桌子後面。
	# 第三章由湖中仙女坐在同一個位置(梅林被抓走了)。
	if is_lady_hosting():
		_merlin = CampMerlin.new(config, config.lady_frames)
		_merlin.name = "LadyLake"
		_merlin.glow_color = config.lady_glow_color
		_merlin.tip = config.lady_cast_tip
		if config.lady_frames == null:
			_merlin.frames = null
	else:
		_merlin = CampMerlin.new(config)
	_merlin.visible = _merlin.frames != null and _host_present()
	_root.add_child(_merlin)
	# 蘭斯洛特(第二章起)站在圓桌右後方,同樣被桌面遮住下半身。
	_lancelot = CampLancelot.new(config)
	_lancelot.visible = _lancelot_present()
	_root.add_child(_lancelot)
	# v2.7:同伴(cast_layouts 裡 y < 0 的站在圓桌後面,其他的在營火旁,下面加到 _actors)。
	var front_friends: Array[CampFriend] = []
	for data: CampFriendData in config.friends:
		if data == null or data.id == &"" or not _cast.has(String(data.id)):
			continue
		if data.id == &"lady_lake" and is_lady_hosting():
			continue
		var friend := CampFriend.new(data)
		friend.behind_table = _cast_offset(String(data.id), Vector2.ZERO).y < 0.0
		friend.visible = data.frames != null
		_friends[data.id] = friend
		if friend.behind_table:
			_root.add_child(friend)
		else:
			front_friends.append(friend)
	_ground = CampScenery.new(CampScenery.Part.GROUND, config, GameState.chapter)
	_ground.crystal_ball = has_crystal_ball()
	_root.add_child(_ground)

	_actors = Node2D.new()
	_actors.name = "Actors"
	_root.add_child(_actors)
	if config.fire_frames != null:
		var fire := AnimatedSprite2D.new()
		fire.name = "Fire"
		fire.sprite_frames = config.fire_frames
		if config.fire_frames.has_animation(config.fire_animation):
			fire.play(config.fire_animation)
		_actors.add_child(fire)
	_bulldog = AnimatedSprite2D.new()
	_bulldog.name = "Bulldog"
	_bulldog.sprite_frames = config.bulldog_frames
	_bulldog.scale = Vector2.ONE * config.bulldog_scale
	_bulldog.visible = _bulldog_present()
	if config.bulldog_frames != null:
		for anim: StringName in [config.bulldog_animation, &"idle"]:
			if config.bulldog_frames.has_animation(anim):
				_bulldog.play(anim)
				break
	_actors.add_child(_bulldog)
	for friend in front_friends:
		_actors.add_child(friend)
	_goldie = CampGoldie.new(config)
	_actors.add_child(_goldie)
	_embers = _make_embers()
	_actors.add_child(_embers)
	_smoke = _make_smoke()
	_actors.add_child(_smoke)

	_glow = CampScenery.new(CampScenery.Part.GLOW, config, GameState.chapter)
	_glow.crystal_ball = has_crystal_ball()
	_root.add_child(_glow)

	_front = Control.new()
	_front.name = "Front"
	_front.set_anchors_preset(Control.PRESET_FULL_RECT)
	_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front.draw.connect(_draw_front)
	_root.add_child(_front)
	_fireflies.clear()
	for i in config.firefly_count:
		# x, y(0 至 1 的相對位置)、相位、速度
		_fireflies.append(Vector4(_rng.randf(), _rng.randf(), _rng.randf() * TAU, _rng.randf_range(0.6, 1.2)))

	_header = Panel.new()
	_header.name = "Waystation"
	_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_header.add_theme_stylebox_override(&"panel", Waystation.skin(Color("1d3333ef"), Color("a9824d")))
	_root.add_child(_header)
	_camp_stamp = TextureRect.new()
	_camp_stamp.name = "CampStamp"
	_camp_stamp.texture = FieldArt.icon(&"camp")
	_camp_stamp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_camp_stamp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_camp_stamp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_camp_stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_header.add_child(_camp_stamp)
	_title = Waystation.caption(&"Title", 12, Waystation.CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	_title.add_theme_font_override(&"font", Waystation.DISPLAY)
	_title.text = tr(route_chapter.display_name) if route_chapter != null else tr("UI_CAMP")
	_title.clip_text = true
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if _title.text.length() > 12:
		_title.add_theme_font_size_override(&"font_size", 9)
	_header.add_child(_title)
	_stop = Waystation.caption(&"CampStop", 9, Waystation.BRASS, HORIZONTAL_ALIGNMENT_LEFT)
	var number := route_chapter.camp_after.find(GameState.level_index) + 1 if route_chapter != null else 0
	_stop.text = tr("CAMP_STOP_COUNT") % [number, route_chapter.camp_after.size()] if number > 0 else tr("UI_CAMP")
	_header.add_child(_stop)
	_wallet_caption = Waystation.caption(&"SnackCaption", 9, Waystation.BRASS, HORIZONTAL_ALIGNMENT_RIGHT)
	_wallet_caption.text = tr("TRAINING_WALLET")
	if _wallet_caption.text.length() > 4:
		_wallet_caption.add_theme_font_size_override(&"font_size", 8)
	_header.add_child(_wallet_caption)
	_wallet = Waystation.caption(&"SnackBalance", 11, Waystation.CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
	_header.add_child(_wallet)

	_stats = Control.new()
	_stats.name = "Stats"
	_stats.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stats.draw.connect(_draw_stats)
	_root.add_child(_stats)

	_vigor_label = Waystation.caption(&"VigorLabel", 10, Waystation.CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	_vigor_label.text = tr("CAMP_VIGOR")
	if Waystation.BODY.get_string_size(_vigor_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x > 34.0:
		_vigor_label.add_theme_font_size_override(&"font_size", 8)
	_stats.add_child(_vigor_label)
	_satisfaction_label = Waystation.caption(&"SatisfactionLabel", 10, Waystation.CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	_satisfaction_label.text = tr("CAMP_SATISFACTION")
	if Waystation.BODY.get_string_size(_satisfaction_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x > 34.0:
		_satisfaction_label.add_theme_font_size_override(&"font_size", 8)
	_stats.add_child(_satisfaction_label)
	_vigor_amount = Waystation.caption(&"VigorValue", 10, Waystation.CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
	_stats.add_child(_vigor_amount)
	_satisfaction_amount = Waystation.caption(&"SatisfactionValue", 10, Waystation.CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
	_stats.add_child(_satisfaction_amount)
	_bonus_label = MinigameUi.make_label("", config.small_font_size, Color("ffe066"))
	_stats.add_child(_bonus_label)

	_merlin_bubble = MinigameSpeechBubble.new()
	_merlin_bubble.name = "MerlinBubble"
	_merlin_bubble.max_width = config.merlin_bubble_width
	_root.add_child(_merlin_bubble)

	_pet_zone = _make_touch_zone("PetZone", pet_goldie)
	_bulldog_zone = _make_touch_zone("BulldogZone", tap_bulldog)
	_bulldog_zone.visible = is_bulldog_visible()
	_merlin_zone = _make_touch_zone("MerlinZone", tap_merlin)
	_merlin_zone.visible = is_merlin_visible()
	_lancelot_zone = _make_touch_zone("LancelotZone", tap_lancelot)
	_lancelot_zone.visible = is_lancelot_visible()
	for id: StringName in _friends:
		var zone := _make_touch_zone("%sZone" % (_friends[id] as CampFriend).name, func() -> void: tap_friend(id))
		zone.visible = is_friend_visible(id)
		_friend_zones[id] = zone

	_menu = VBoxContainer.new()
	_menu.name = "Menu"
	_menu.add_theme_constant_override(&"separation", config.button_gap)
	_root.add_child(_menu)
	_minigame_button = _make_menu_button("MinigameButton", tr(_minigame_key), Color("c0603a"), Color("3a1a10"), open_minigame)
	# 中間一列:「訓練」(v2.4)與「同伴」各佔一半,選單的高度不變。
	var middle := HBoxContainer.new()
	middle.name = "MiddleRow"
	middle.add_theme_constant_override(&"separation", config.button_gap)
	_menu.add_child(middle)
	var half := Vector2(floorf((config.button_size.x - config.button_gap * 2.0) / 3.0), maxf(30, config.button_size.y))
	_training_button = _make_menu_button("TrainingButton", tr("CAMP_TRAINING"), Color("3a5a8a"), Color("12243a"), open_training, middle, half)
	_companion_button = _make_menu_button("CompanionButton", tr("UI_CAMP_COMPANION"), Color("5a5670"), Color("24203a"), open_companion, middle, half)
	_companion_button.disabled = company_members().is_empty()
	_equipment_button = _make_menu_button("EquipmentButton", tr("UI_CAMP_ARMORY"), Color("7b6336"), Color("302518"), func() -> void: EventBus.equipment_requested.emit(), middle, half)
	if MinigameUi.has_shared_theme():
		_companion_button.theme_type_variation = &"ButtonAlt"
	_continue_button = _make_menu_button("ContinueButton", tr("UI_CAMP_CONTINUE"), Color("3a8a5a"), Color("123a24"), leave_camp)
	_activity_detail = Waystation.station(_minigame_button, true, false)
	_training_detail = Waystation.station(_training_button, false, false)
	_company_detail = Waystation.station(_companion_button, false, false)
	_equipment_detail = Waystation.station(_equipment_button, false, false)
	_destination = Waystation.station(_continue_button, true, true)
	var next := route_chapter.get_level(GameState.level_index + 1) if route_chapter != null else null
	_destination.text = tr(next.display_name) if next != null and number > 0 else ""
	for button: Button in [_training_button, _companion_button, _equipment_button]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_menu.visibility_changed.connect(_settle_menu)

	_toast = MinigameUi.make_label("", config.button_font_size, MinigameUi.WHITE)
	_toast.name = "Toast"
	_toast.visible = false
	var toast_box := StyleBoxFlat.new()
	toast_box.bg_color = Color(0.08, 0.06, 0.14, 0.92)
	toast_box.border_color = Color("ffe066")
	toast_box.set_border_width_all(1)
	toast_box.content_margin_left = 6
	toast_box.content_margin_right = 6
	toast_box.content_margin_top = 3
	toast_box.content_margin_bottom = 3
	_toast.add_theme_stylebox_override(&"normal", toast_box)
	_root.add_child(_toast)

	_fade = ColorRect.new()
	_fade.name = "Fade"
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.color = Color(0, 0, 0, 0)
	_fade.visible = false
	_root.add_child(_fade)

	# 營地自己的對白框(DS1):C 線的 ui/dialogue/dialogue_box.tscn(第 40 層,蓋在營地上面,擋住全部觸控)。
	if config.dialogue_box_scene != null:
		_dialogue = config.dialogue_box_scene.instantiate() as CanvasLayer
		if _dialogue != null:
			_dialogue.name = "DialogueBox"
			add_child(_dialogue)


func _make_menu_button(node_name: String, text: String, fill: Color, border: Color, action: Callable,
		parent: Container = null, min_size: Vector2 = Vector2.ZERO) -> Button:
	var button := MinigameUi.make_button(text, min_size if min_size != Vector2.ZERO else config.button_size, config.button_font_size, fill, border)
	button.name = node_name
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_stylebox_override(&"focus", Company.focus_outline())
	button.pressed.connect(action)
	(parent if parent != null else _menu).add_child(button)
	return button


func _make_touch_zone(node_name: String, action: Callable) -> Control:
	var zone := Control.new()
	zone.name = node_name
	zone.mouse_filter = Control.MOUSE_FILTER_STOP
	zone.gui_input.connect(func(event: InputEvent) -> void:
		var mb := event as InputEventMouseButton
		if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			action.call()
			zone.accept_event())
	_root.add_child(zone)
	return zone


func _make_embers() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Embers"
	p.amount = maxi(1, config.ember_amount)
	p.lifetime = 1.6
	p.preprocess = 1.6
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(7, 2)
	p.direction = Vector2(0, -1)
	p.spread = 18.0
	p.gravity = Vector2(0, -6)
	p.initial_velocity_min = 14.0
	p.initial_velocity_max = 28.0
	p.angular_velocity_min = 0.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 1.0
	p.tangential_accel_min = -8.0
	p.tangential_accel_max = 8.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 0.95, 0.55, 1))
	ramp.set_color(1, Color(1, 0.35, 0.15, 0))
	ramp.add_point(0.5, Color(1, 0.6, 0.2, 0.9))
	p.color_ramp = ramp
	p.emitting = config.ember_amount > 0
	return p


func _make_smoke() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Smoke"
	p.amount = maxi(1, config.smoke_amount)
	p.lifetime = 2.6
	p.preprocess = 2.6
	p.direction = Vector2(0, -1)
	p.spread = 10.0
	p.gravity = Vector2(3, -2)
	p.initial_velocity_min = 8.0
	p.initial_velocity_max = 12.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 3.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.55, 0.5, 0.65, 0.0))
	ramp.set_color(1, Color(0.55, 0.5, 0.65, 0.0))
	ramp.add_point(0.25, Color(0.55, 0.5, 0.65, 0.22))
	p.color_ramp = ramp
	p.emitting = config.smoke_amount > 0
	return p


func _layout() -> void:
	if _root == null:
		return
	var safe := SafeArea.get_safe_rect()
	var game := SafeArea.get_game_rect()
	var screen := SafeArea.get_screen_size()
	var cx := roundf(safe.get_center().x)

	var width := minf(HEAD_WIDTH, safe.size.x - 8.0)
	_header.position = Vector2(cx - roundf(width * 0.5), safe.position.y + 3)
	_header.size = Vector2(width, 59)
	_camp_stamp.position = Vector2(4, 2)
	_camp_stamp.size = Vector2(26, 26)
	_title.position = Vector2(33, 1)
	_title.size = Vector2(width - 89, 15)
	_stop.position = Vector2(34, 17)
	_stop.size = Vector2(width - 84, 11)
	_wallet_caption.position = Vector2(width - 36, 2)
	_wallet_caption.size = Vector2(30, 11)
	_wallet.position = Vector2(width - 62, 13)
	_wallet.size = Vector2(56, 15)
	var stats_y := _header.position.y + 30
	for i in 2:
		var label: Label = [_vigor_label, _satisfaction_label][i]
		var amount: Label = [_vigor_amount, _satisfaction_amount][i]
		label.position = Vector2(cx - 76, stats_y + i * 13)
		label.size = Vector2(35, 13)
		amount.position = Vector2(cx + 21, label.position.y)
		amount.size = Vector2(54, 13)
	_bonus_label.size = Vector2(safe.size.x, 12)
	_bonus_label.position = Vector2(safe.position.x, stats_y + 29)

	var menu_width := minf(safe.size.x - 12.0, maxf(166.0, config.button_size.x))
	var menu_size := Vector2(menu_width, config.button_size.y * 2.0 + _training_button.custom_minimum_size.y + config.button_gap * 2.0)
	var menu_bottom := safe.end.y - config.menu_bottom_margin
	_menu.size = menu_size
	_menu_rest = Vector2(cx - roundf(menu_size.x * 0.5), roundf(menu_bottom - menu_size.y))
	_menu.position = _menu_rest
	_settle_menu()

	# 場景放在標題與選單之間;長螢幕時置中於遊戲區附近。
	var scene_top := maxf(stats_y + 40.0, game.position.y + 80.0)
	var scene_bottom := _menu_rest.y - 6.0
	var mid := roundf(lerpf(scene_top, scene_bottom, 0.5))
	var table_spot := Vector2(cx, mid - 22.0)
	_fire_spot = Vector2(cx - 16.0, mid + 24.0)
	_bulldog_spot = table_spot + _cast_offset("bulldog", config.bulldog_offset)
	var goldie_spot := Vector2(cx + 4.0, mid + 40.0)
	for part: CampScenery in [_sky, _ground, _glow]:
		part.horizon_y = table_spot.y + 4.0
		part.fire_spot = _fire_spot
		part.table_spot = table_spot
		part.log_spot = table_spot + config.bulldog_offset + Vector2(0, 22)
		part.moon_spot = Vector2(screen.x - 28.0, roundf(lerpf(stats_y + 36.0, table_spot.y, 0.3)))
		part.top_y = stats_y + 40.0
		part.crystal_spot = table_spot + _cast_offset("crystal_ball", Vector2(-4, -6))
		part.queue_redraw()
	_goldie.position = goldie_spot
	_bulldog.position = _bulldog_spot
	_embers.position = _fire_spot + Vector2(0, -6)
	_smoke.position = _fire_spot + Vector2(0, -22)
	var fire := _actors.get_node_or_null(^"Fire") as Node2D
	if fire != null:
		fire.position = _fire_spot
	_merlin.position = table_spot + _cast_offset("lady_lake" if is_lady_hosting() else "merlin", config.merlin_offset)
	_lancelot.position = table_spot + _cast_offset("lancelot", config.lancelot_offset)
	for id: StringName in _friends:
		var friend := _friends[id] as CampFriend
		var offset := _cast_offset(String(id), Vector2.ZERO)
		friend.position = table_spot + offset
		if friend.data.auto_face:
			# 圓桌右邊的人朝左、左邊的人朝右(營火旁的人看著營火)
			var look_at_x := table_spot.x if friend.behind_table else _fire_spot.x
			friend.set_face_left(friend.position.x > look_at_x)
	_layout_zones(table_spot)
	_merlin_bubble.move_to(_merlin.speech_anchor())

	_toast.size = Vector2(minf(156.0, safe.size.x - 16.0), 20)
	_toast.position = Vector2(cx - roundf(_toast.size.x * 0.5), _menu_rest.y - 26.0)
	_front.queue_redraw()
	_stats.queue_redraw()


## 觸控範圍:每人一個(圖的範圍;圓桌後面的人只算桌面以上看得到的部分)。
## 兩個範圍重疊時從兩人中間切開(左右並排就直切、上下就橫切);全部不蓋到選單。
func _layout_zones(table_spot: Vector2) -> void:
	var table_top := table_spot.y - 4.0
	var bulldog_size := Vector2(24, 24) * config.bulldog_scale
	var zones: Array[Dictionary] = [
		{"node": _pet_zone, "rect": _goldie.touch_rect(), "center": _goldie.position, "on": true},
		{"node": _bulldog_zone, "rect": Rect2(_bulldog_spot - bulldog_size * 0.5, bulldog_size).grow(2.0),
			"center": _bulldog_spot, "on": _bulldog_present()},
		{"node": _merlin_zone, "rect": _above_table(_merlin.sprite_rect(), table_top).grow(config.merlin_touch_margin),
			"center": _merlin.position, "on": _merlin.frames != null and _host_present()},
		{"node": _lancelot_zone, "rect": _above_table(_lancelot.sprite_rect(), table_top).grow(config.lancelot_touch_margin),
			"center": _lancelot.position, "on": _lancelot_present()},
	]
	for id: StringName in _friends:
		var friend := _friends[id] as CampFriend
		var rect := friend.sprite_rect()
		if friend.behind_table:
			rect = _above_table(rect, table_top)
		zones.append({"node": _friend_zones[id], "rect": rect.grow(friend.data.touch_margin), "center": friend.position,
			"on": friend.data.frames != null})
	var active: Array[Dictionary] = zones.filter(func(z: Dictionary) -> bool: return bool(z["on"]))
	for i in active.size():
		for j in range(i + 1, active.size()):
			_split_zones(active[i], active[j])
	var menu_top := _menu_rest.y - 2.0
	var screen := Rect2(Vector2.ZERO, SafeArea.get_screen_size())
	for z: Dictionary in zones:
		# 不蓋到選單;超出畫面的部分點不到,切掉
		var rect := (z["rect"] as Rect2).intersection(screen)
		if rect.end.y > menu_top:
			rect.size.y = maxf(0.0, menu_top - rect.position.y)
		var node := z["node"] as Control
		node.position = rect.position
		node.size = rect.size


static func _above_table(rect: Rect2, table_top: float) -> Rect2:
	return Rect2(rect.position, Vector2(rect.size.x, maxf(0.0, minf(rect.end.y, table_top) - rect.position.y)))


## 兩個觸控範圍重疊時,從兩人(center)中間切開。
static func _split_zones(a: Dictionary, b: Dictionary) -> void:
	var ra := a["rect"] as Rect2
	var rb := b["rect"] as Rect2
	if not ra.intersects(rb):
		return
	var ca := a["center"] as Vector2
	var cb := b["center"] as Vector2
	if absf(ca.x - cb.x) >= absf(ca.y - cb.y):
		var split := roundf((ca.x + cb.x) * 0.5)
		var left := ra if ca.x <= cb.x else rb
		var right := rb if ca.x <= cb.x else ra
		left.size.x = clampf(split - left.position.x, 0.0, left.size.x)
		var right_end := right.end.x
		right.position.x = maxf(right.position.x, split)
		right.size.x = maxf(0.0, right_end - right.position.x)
		a["rect"] = left if ca.x <= cb.x else right
		b["rect"] = right if ca.x <= cb.x else left
	else:
		var split := roundf((ca.y + cb.y) * 0.5)
		var top := ra if ca.y <= cb.y else rb
		var bottom := rb if ca.y <= cb.y else ra
		top.size.y = clampf(split - top.position.y, 0.0, top.size.y)
		var bottom_end := bottom.end.y
		bottom.position.y = maxf(bottom.position.y, split)
		bottom.size.y = maxf(0.0, bottom_end - bottom.position.y)
		a["rect"] = top if ca.y <= cb.y else bottom
		b["rect"] = bottom if ca.y <= cb.y else top


# --- 繪圖 ---

func _draw_front() -> void:
	# 螢火蟲:在草地與夜空交界附近慢慢飛,一閃一閃
	var area := Rect2(0, _sky.horizon_y - 50.0, SafeArea.get_screen_size().x, 110.0)
	# 第三章是湖邊的藍色小水光(chapter_palettes 的 firefly_color)
	var palette: Dictionary = config.chapter_palettes.get(ChapterLooks.of(GameState.chapter), {})
	var bug: Color = palette.get("firefly_color", Color(0.95, 1.0, 0.6))
	for f in _fireflies:
		var t := _time * f.w
		var pos := area.position + Vector2(f.x * area.size.x + sin(t + f.z) * 10.0, f.y * area.size.y + cos(t * 1.3 + f.z) * 6.0)
		var glow := 0.5 + 0.5 * sin(_time * 2.2 * f.w + f.z * 3.0)
		if absf(pos.x - _fire_spot.x) < 18.0 and absf(pos.y - _fire_spot.y) < 30.0:
			continue
		var p := pos.round()
		_front.draw_rect(Rect2(p - Vector2(1, 1), Vector2(3, 3)), Color(bug.darkened(0.1), 0.18 * glow))
		_front.draw_rect(Rect2(p, Vector2.ONE), Color(bug, 0.35 + 0.65 * glow))
	# v2.7:第五章的飄雪、第六章飄落的葉子(在角色前面;不蓋到標題與選單)
	var top := _sky.top_y - 16.0
	var weather := Rect2(0, top, SafeArea.get_screen_size().x, maxf(_menu_rest.y - 4.0 - top, 1.0))
	CampChapterScenes.draw_front(_front, ChapterLooks.of(GameState.chapter), _time, weather, palette)
	_draw_living_trophy_hall()
	# 鬥牛犬的「汪!」
	if _bark_left > 0.0 and is_bulldog_visible() and _company == null:
		var at := (_bulldog_spot + Vector2(10, -34)).round()
		var box := Rect2(at - Vector2(14, 8), Vector2(28, 15))
		_front.draw_rect(box.grow(1), MinigameUi.INK)
		_front.draw_rect(box, MinigameUi.WHITE)
		_front.draw_rect(Rect2(at + Vector2(-8, 7), Vector2(3, 3)), MinigameUi.INK)
		_front.draw_rect(Rect2(at + Vector2(-7, 7), Vector2(1, 2)), MinigameUi.WHITE)
		var font := _title.get_theme_font(&"font")
		_front.draw_string(font, at + Vector2(-12, 5), tr("CAMP_BULLDOG_BARK"), HORIZONTAL_ALIGNMENT_CENTER, 24, MinigameUi.FONT_S, MinigameUi.INK)


var _trophy_hall_cats: Array[String] = []
var _trophy_hall_loaded: bool = false


## Returns the unlocked trophy categories earned so far to display physically in the Campfire Hub.
func living_trophy_categories(gc_path: String = GameCenterService.STATE_PATH) -> Array[String]:
	var st := GameCenterService.load_state(gc_path)
	var unlocked: Dictionary = st.get("unlocked", {})
	var cats: Array[String] = []
	for item in GameCenterService.ACHIEVEMENTS:
		if unlocked.has(String(item.id)):
			var cat := String(item.get("cat", "story"))
			if not cats.has(cat):
				cats.append(cat)
	return cats


func refresh_trophy_hall(gc_path: String = GameCenterService.STATE_PATH) -> void:
	_trophy_hall_cats = living_trophy_categories(gc_path)
	_trophy_hall_loaded = true


func _draw_living_trophy_hall() -> void:
	if _company != null or _header == null:
		return
	if not _trophy_hall_loaded:
		refresh_trophy_hall()
	if _trophy_hall_cats.is_empty():
		return
	var safe := SafeArea.get_safe_rect()
	var count := mini(_trophy_hall_cats.size(), 6)
	var spacing := 14.0
	var rack_w := float(count) * spacing + 10.0
	var rack_x := floorf(safe.end.x - rack_w - 6.0)
	var rack_y := floorf(_header.position.y + _header.size.y + 4.0)
	var shelf := Rect2(Vector2(rack_x, rack_y), Vector2(rack_w, 16.0))
	_front.draw_rect(shelf.grow(1.0), Color("e2b968", 0.72))
	_front.draw_rect(shelf, Color("13292c", 0.86))
	var shimmer := 0.5 + 0.5 * sin(_time * 2.8)
	for i in count:
		var center := Vector2(rack_x + 12.0 + float(i) * spacing, rack_y + 8.0)
		_front.draw_circle(center, 6.2, Color(1.0, 0.86, 0.45, 0.14 + 0.10 * shimmer))
		FlagshipArt.draw_trophy_medal(_front, center, 5.4, _trophy_hall_cats[i], true)


func _draw_stats() -> void:
	if not _stats.visible:
		return
	# 活力與滿意度的條(增加時閃一下、變粗)
	_draw_bar(_vigor_label.position + Vector2(38, 5), _shown_vigor, config.vigor_bar_color, float(_bar_pulse["vigor"]))
	_draw_bar(_satisfaction_label.position + Vector2(38, 5), _shown_satisfaction, config.satisfaction_bar_color, float(_bar_pulse["satisfaction"]))
	if _snack_texture != null:
		var spot := _snack_spot()
		var bump := roundf(sin(_snack_pulse * PI) * 2.0)
		_stats.draw_texture_rect(StoryArt.ui_icon("icon_snack"), Rect2(spot - Vector2(6, 5 + bump), Vector2(11, 11)), false)
	# 飛向滿意度條的愛心
	for h: Dictionary in _flying_hearts:
		var t := clampf(float(h["age"]) / 0.6, 0.0, 1.0)
		var from := h["from"] as Vector2
		var to := _bar_end(_satisfaction_label, _shown_satisfaction)
		var ctrl := Vector2(lerpf(from.x, to.x, 0.3), minf(from.y, to.y) - 30.0)
		var a := from.lerp(ctrl, t)
		var b := ctrl.lerp(to, t)
		MinigameUi.draw_heart(_stats, a.lerp(b, t * t), 1.0 + (1.0 if t < 0.5 else 0.0))
	# 跳起的數字
	var font_small := _title.get_theme_font(&"font")
	for f: Dictionary in _floaters:
		var alpha := clampf(1.0 - (float(f["age"]) - 0.6) / 0.5, 0.0, 1.0)
		var pos := (f["pos"] as Vector2).round()
		_stats.draw_string_outline(font_small, pos, f["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, 2, Color(MinigameUi.INK, alpha))
		_stats.draw_string(font_small, pos, f["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(f["color"] as Color, alpha))
	# 玩過小遊戲後,在按鈕旁邊顯示拿到的星星
	if last_grade >= 0 and _menu.visible:
		var button_rect := Rect2(_menu.position + _minigame_button.position, _minigame_button.size)
		for i in 3:
			var star_at := Vector2(button_rect.end.x - 26.0 + i * 10.0, button_rect.position.y - 5.0)
			MinigameUi.draw_star(_stats, star_at, 4.0, i < last_grade)


func _draw_bar(at: Vector2, ratio: float, color: Color, pulse: float) -> void:
	var rect := Rect2(at.round(), Vector2(GAUGE_WIDTH, 4))
	var grow := 1.0 if pulse > 0.0 else 0.0
	_stats.draw_rect(rect.grow(1 + grow), MinigameUi.INK)
	_stats.draw_rect(rect.grow(grow), Color("162c2c"))
	var fill := color.lerp(Color.WHITE, pulse * 0.6)
	var fill_rect := Rect2(rect.position - Vector2(grow, grow), Vector2(roundf(rect.size.x * ratio) + grow * 2.0, rect.size.y + grow * 2.0))
	_stats.draw_rect(fill_rect, fill)
	_stats.draw_rect(Rect2(fill_rect.position, Vector2(fill_rect.size.x, 1)), fill.lightened(0.35))
	_stats.draw_rect(Rect2(fill_rect.position + Vector2(0, fill_rect.size.y - 1), Vector2(fill_rect.size.x, 1)), fill.darkened(0.2))
