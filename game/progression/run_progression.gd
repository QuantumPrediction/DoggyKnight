class_name RunProgression
extends Node
## 經驗、升級與把戲跨關保留。每次獎勵直接套用一次,不經過暫停或輸入介面。
## 進化會消耗來源、重算數值並發 trick_evolved。trick_chosen 只通知已套用的結果。

var difficulty: DifficultyData
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
## 營地訓練(留空 = 不套用)。
var meta: MetaUpgradeTable
var opening_lesson := false
## 只有在關卡進行中才計算經驗(結算、營地、標題時收到的經驗不算)。
var accepting_exp: bool = false
## 這一關新學的把戲 id(依獲得次序,同一個把戲可出現多次;進化把戲也會記)。結算用。
var tricks_this_level: Array[StringName] = []
## 這一輪抉擇事件給的數值加成(每項是 stat_modifiers 格式的 Dictionary)。
var run_modifiers: Array[Dictionary] = []
## 下一個獲得的基本把戲多加幾級(抉擇事件)。
var bonus_trick_levels: int = 0

var _exp: HeroExperience
var _deck: TrickDeck


func setup(curve: DifficultyData, rng_seed: int = 0, meta_table: MetaUpgradeTable = null) -> void:
	difficulty = curve
	meta = meta_table
	_deck = TrickDeck.new(difficulty.trick_pool)
	_deck.owned_weight = difficulty.owned_trick_weight
	if rng_seed != 0:
		rng.seed = rng_seed
	else:
		rng.randomize()
	_exp = HeroExperience.new(difficulty, GameState.hero_level)


func _enter_tree() -> void:
	EventBus.exp_collected.connect(_on_exp_collected)


func _exit_tree() -> void:
	EventBus.exp_collected.disconnect(_on_exp_collected)


## 新的一輪(新遊戲或「繼續」):經驗歸零,等級跟隨 GameState.hero_level;事件加成清空。
func reset_run() -> void:
	opening_lesson = false
	GameState.run_route = &""
	# Rebuild the offer pool for the selected weapon; pounce is melee-only.
	var pool: Array[StringName] = difficulty.trick_pool.duplicate()
	if GameState.hero_class != &"knight":
		pool.erase(&"pounce")
	_deck = TrickDeck.new(pool)
	_deck.owned_weight = difficulty.owned_trick_weight
	_exp.set_state(GameState.hero_level, 0)
	tricks_this_level.clear()
	run_modifiers.clear()
	bonus_trick_levels = 0


## 關卡開始:清空這一關的把戲記錄,並讓 HUD 拿到經驗的初始值。
func begin_level() -> void:
	tricks_this_level.clear()
	accepting_exp = true
	emit_exp_changed()


## 復活後回到戰鬥(不清空這一關的記錄)。
func resume_level() -> void:
	accepting_exp = true
	emit_exp_changed()


func end_level() -> void:
	# 倒下後仍可原地復起。保留本關教學，下一關開始時由 FlowMain 重新指定。
	accepting_exp = false


func get_exp() -> int:
	return _exp.current()


func get_exp_needed() -> int:
	return _exp.needed()


func get_deck() -> TrickDeck:
	return _deck


func emit_exp_changed() -> void:
	EventBus.exp_changed.emit(_exp.current(), _exp.needed())


## 關卡開始時的快照,失敗重試時還原(數值、把戲、等級、經驗、事件加成)。
## next_level_bonus 不在快照內:重試時保持原值(DEV_PLAN 4.9:失敗重試時保留)。零食也不還原。
func take_snapshot() -> Dictionary:
	return {
		"route": GameState.run_route,
		"stats": GameState.player_stats.duplicate(),
		"tricks": GameState.active_tricks.duplicate(),
		"hero_level": GameState.hero_level,
		"exp_centi": _exp.get_centi(),
		"run_modifiers": run_modifiers.duplicate(true),
		"bonus_trick_levels": bonus_trick_levels,
	}


func restore_snapshot(snapshot: Dictionary) -> void:
	GameState.run_route = BuildRoutes.valid_id(snapshot.get("route", ""), GameState.hero_class)
	GameState.player_stats = (snapshot["stats"] as StatBlock).duplicate() as StatBlock
	GameState.active_tricks.assign(snapshot["tricks"] as Array)
	GameState.hero_level = snapshot["hero_level"]
	_exp.set_state(GameState.hero_level, snapshot["exp_centi"])
	run_modifiers.assign(snapshot.get("run_modifiers", []) as Array)
	bonus_trick_levels = int(snapshot.get("bonus_trick_levels", 0))


## 由頭計算金毛的數值:基準 → 營地訓練 → 把戲 → 事件加成。寫回現有的 GameState.player_stats
## (同一個物件,別線拿著它也看得到新數值);活力超過新的上限時降到上限。
func rebuild_stats() -> void:
	var base := GameState.base_stats()
	var stats := base.duplicate() as StatBlock
	if meta != null:
		meta.apply_to(stats, base)
	TrickDeck.apply_modifiers(stats, base, EquipmentInventory.bonuses(GameState.run_equipment, GameState.equipment_identity()).mods, difficulty.min_damage_taken_mult)
	var route := BuildRoutes.get_route(GameState.run_route)
	if route != null and route.hero == GameState.hero_class:
		TrickDeck.apply_modifiers(stats, base, route.modifiers, difficulty.min_damage_taken_mult)
	for id in GameState.active_tricks:
		var trick := _find_trick(id)
		if trick != null and not trick.stat_modifiers.is_empty():
			TrickDeck.apply_modifiers(stats, base, trick.stat_modifiers, difficulty.min_damage_taken_mult)
	for mods in run_modifiers:
		TrickDeck.apply_modifiers(stats, base, mods, difficulty.min_damage_taken_mult)
	if GameState.mode == &"endless":
		var season_mods := EndlessSeason.active_stat_modifiers()
		if not season_mods.is_empty():
			TrickDeck.apply_modifiers(stats, base, season_mods, difficulty.min_damage_taken_mult)
	if GameState.player_stats == null:
		GameState.player_stats = stats
	else:
		for prop in stats.get_property_list():
			if prop["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
				GameState.player_stats.set(prop["name"], stats.get(prop["name"]))
	clamp_vigor()


## 活力不超過上限(上限變小時);有改變就發 vigor_changed 讓 HUD 更新。
func clamp_vigor() -> void:
	var maximum := GameState.player_stats.max_vigor
	if GameState.vigor > maximum:
		GameState.vigor = maximum
		EventBus.vigor_changed.emit(GameState.vigor, maximum)


## 抉擇事件:這一輪的數值加成(stat_modifiers 格式)。
func add_run_modifier(mods: Dictionary) -> void:
	if mods.is_empty():
		return
	run_modifiers.append(mods.duplicate(true))
	TrickDeck.apply_modifiers(GameState.player_stats, GameState.base_stats(), mods, difficulty.min_damage_taken_mult)
	GameState.vigor = mini(GameState.vigor, GameState.player_stats.max_vigor)
	EventBus.vigor_changed.emit(GameState.vigor, GameState.player_stats.max_vigor)   # 上限可能改了


func choose_route(id: StringName) -> bool:
	if not accepting_exp or GameState.run_route != &"":
		return false
	var route := BuildRoutes.get_route(BuildRoutes.valid_id(id, GameState.hero_class))
	if route == null:
		return false
	GameState.run_route = route.id
	# This grant is exactly one level and does not spend a queued event bonus.
	if _deck.available(GameState.active_tricks).has(route.starter):
		var saved_bonus := bonus_trick_levels
		bonus_trick_levels = 0
		apply_trick(_deck.get_trick(route.starter))
		bonus_trick_levels = saved_bonus
		tricks_this_level.append(route.starter)
		EventBus.trick_chosen.emit(route.starter)
	rebuild_stats()
	return true

## 套用一個把戲(數值類改 player_stats;能力類只記錄,由 A 線執行;進化把戲換掉兩個來源)。
func apply_trick(trick: TrickData) -> void:
	if trick.is_evolution:
		_evolve(trick)
		return
	var copies := trick.levels_granted(TrickDeck.count_in(GameState.active_tricks, trick.id), bonus_trick_levels)
	bonus_trick_levels = 0
	for i in copies:
		GameState.active_tricks.append(trick.id)
		if not trick.stat_modifiers.is_empty():
			TrickDeck.apply_modifiers(GameState.player_stats, GameState.base_stats(), trick.stat_modifiers,
					difficulty.min_damage_taken_mult)


## 寶箱與事件沿用原先的獎勵次數。未能套用時讓寶箱改發零食。
func offer_bonus_choice(count: int = 1) -> bool:
	var applied := false
	for i in count:
		if not _grant_upgrade():
			break
		applied = true
	return applied


func _evolve(evolution: TrickData) -> void:
	var sources := _deck.sources_of(evolution.id)
	var kept: Array[StringName] = []
	for id in GameState.active_tricks:
		if not sources.has(id):
			kept.append(id)
	kept.append(evolution.id)
	GameState.active_tricks.assign(kept)
	rebuild_stats()
	EventBus.trick_evolved.emit(evolution.id)


func _find_trick(id: StringName) -> TrickData:
	var trick := _deck.get_trick(id) if _deck != null else null
	return trick if trick != null else TrickDeck.load_trick(id)


func _on_exp_collected(amount: int) -> void:
	if not accepting_exp:
		return
	var mult := GameState.player_stats.exp_mult if GameState.player_stats != null else 1.0
	var gained := _exp.add(amount, mult)
	for i in gained:
		GameState.hero_level += 1
		EventBus.leveled_up.emit(GameState.hero_level)
		Sfx.play(&"level_up")
		Haptics.play(&"medium")
		_grant_upgrade(GameState.hero_level - 2)
	emit_exp_changed()


func _grant_upgrade(lesson_page: int = -1) -> bool:
	if not accepting_exp:
		return false
	var chosen := _select_upgrade(lesson_page)
	if chosen == null:
		return false
	apply_trick(chosen)
	tricks_this_level.append(chosen.id)
	EventBus.trick_chosen.emit(chosen.id)
	return true


func _select_upgrade(lesson_page: int) -> TrickData:
	var owned := GameState.active_tricks
	# 只有首關升級才看教學頁。寶箱不佔頁數,一次升多級也按順序取得。
	if opening_lesson and lesson_page >= 0 and lesson_page < difficulty.opening_lessons.size() \
			and _deck.eligible_evolutions(owned).is_empty():
		var available := _deck.available(owned)
		for key in difficulty.opening_lessons[lesson_page]:
			var id := StringName(key)
			if id in available:
				return _deck.get_trick(id)

	# 沿用種子、權重、職業與流派限制。進化優先,其次是所選流派推薦的把戲。
	var offer := _deck.draw(difficulty.trick_offer_count, rng, owned)
	offer = BuildRoutes.guide_offer(offer, _deck, owned, GameState.run_route)
	offer = AttackTechniques.guide_offer(offer, _deck, owned,
			GameState.hero_class, GameState.hero_level, GameState.run_route)
	for trick in offer:
		if trick.is_evolution:
			return trick
	var route := BuildRoutes.get_route(GameState.run_route)
	if route != null and route.hero == GameState.hero_class:
		for id in route.preferred:
			for trick in offer:
				if trick.id == id:
					return trick
	for trick in offer:
		if AttackTechniques.IDS.has(trick.id) and not owned.has(trick.id):
			return trick
	return null if offer.is_empty() else offer[0]


## JSON-safe checkpoint of an adventure at a level boundary.
func export_checkpoint() -> Dictionary:
	return {"route": String(GameState.run_route), "hero_level": GameState.hero_level, "tricks": Array(GameState.active_tricks),
		"exp_centi": _exp.get_centi(), "run_modifiers": run_modifiers.duplicate(true),
		"bonus_trick_levels": bonus_trick_levels, "vigor": GameState.vigor,
		"satisfaction": GameState.satisfaction, "next_level_bonus": GameState.next_level_bonus,
		"rng": str(rng.state), "equipment": GameState.run_equipment.duplicate(true)}

func import_checkpoint(data: Dictionary) -> void:
	GameState.run_route = BuildRoutes.valid_id(data.get("route", ""), GameState.hero_class)
	GameState.hero_level = int(data.hero_level)
	GameState.active_tricks.assign(data.tricks)
	_exp.set_state(GameState.hero_level, int(data.exp_centi))
	run_modifiers.assign(data.run_modifiers)
	bonus_trick_levels = int(data.bonus_trick_levels)
	GameState.next_level_bonus = float(data.next_level_bonus)
	GameState.satisfaction = int(data.satisfaction)
	GameState.run_equipment = data.equipment.duplicate(true)
	rng.state = int(data.rng)
	rebuild_stats()
	GameState.vigor = clampi(int(data.vigor), 1, GameState.player_stats.max_vigor)
