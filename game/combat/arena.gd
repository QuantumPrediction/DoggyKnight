class_name CombatArena
extends Node2D
## 戰鬥場地(A12)。合約見 DEV_PLAN 4.4、4.9。
##
## 場景內容:背景(預設 meadow,可用 set_background 換)、戰鬥區四邊的牆(Layout.ARENA_RECT,
## 主角與敵人都穿不過)、置中的 Camera2D(SafeArea.GAME_CENTER)、主角(Layout.PLAYER_START)。
## 場地要放在世界原點(DEV_PLAN 4.8 的座標約定),B 線實例化後直接加進樹即可。
##
## 圖層(由下而上):Background(-100)→ GroundFx(-10,塵土、震波、盔甲碎片)→ Pickups(-5,經驗珠)
## → Entities(y 排序:主角、同伴、敵人)→ 必殺技暗幕(8,金毛暫時升到 9)→ Fx(10,刀光、火花、傷害數字)
## → 白光(50)。
##
## M3 打磨(DEV_PLAN 第 15 節):
## - AP1 鏡頭:add_trauma() 累積「震動量」,偏移 = 最大偏移 × 震動量²,隨時間衰減;nudge() 揮劍時輕推。
##   偏移四捨五入到整數像素,保持像素清晰。數值在 data/player/feel_tuning.tres。
## - AP4 連擊:子節點 Combo(ComboTracker)。
## - AP5 慢動作:slow_motion() 設定 CombatFx.time_scale(只影響 A 線的角色與特效,不改 Engine.time_scale)。
##
## v2.3 深化(DEV_PLAN 第 16 節):
## - AS6 難度:spawn_enemy() 依 GameState.difficulty 套用 data/enemies/difficulty_scaling.tres
##   (生命、傷害、速度乘在 EnemyData 的複本上;預警與攻擊間隔由敵人用 EnemyBase.tell()/rest() 換算)。
## - AS7 合作:進攻名額(claim_attack_slot / release_attack_slot)限制同時出手的近戰敵人與瞄準的弓兵,
##   上限隨關卡(GameState.level_index)增加;後段關卡有夾擊(call_pincer)與交叉火力(melee_attack_on)。
## - AS5 投射物(箭、劍氣、乾草叉)放在特效層(在角色之上,最顯眼),clear() 時一起移除。
##
## v2.4 玩法深度(DEV_PLAN 4.12、第 17 節):
## - AV2、AV3 掉落:敵人倒下時呼叫 drop_loot(enemy),依 Loot(data/enemies/loot_tuning.tres)
##   在拾取層放寶箱(spawn_chest)與零食(spawn_snack)。clear() 時一起移除。
##
## v1.4 手感打磨(Phase 2;全部只是演出,不改戰鬥時間與數值):
## - 地面光暈:cast_light()(LightPools,在地面層,預警與角色之下)。
## - 頭目進入下一階段:play_phase_beat()(鏡頭輕推、畫面四邊亮一圈、頭目腳下一圈光)。
## - 腳步聲:stamp_paw() 同時播這一關地面的腳步聲(Footsteps)。

const ENEMY_DATA_PATH := "res://data/enemies/%s.tres"
const COMPANION_DATA_PATH := "res://data/companions/%s.tres"
const EXP_ORB_SCENE: PackedScene = preload("res://game/combat/exp_orb.tscn")
const CHEST_SCENE: PackedScene = preload("res://game/combat/chest.tscn")
const SNACK_SCENE: PackedScene = preload("res://game/combat/snack.tscn")
const ARENA_GROUP: StringName = &"arena"
const ENEMY_GROUP: StringName = &"enemy"
const COMPANION_GROUP: StringName = &"companion"
const GOLDEN_ANGLE := 2.39996

@export var spawn_telegraph_time: float = -1.0    ## 出場預警秒數;< 0 表示用各敵人自己的 spawn_time
@export var spawn_point_inset: float = 14.0       ## 生成點離場地邊緣的距離
@export var spawn_min_player_distance: float = 72.0
@export var min_spawn_points: int = 3
@export var spawn_spacing: float = 14.0           ## 同一點連續生成時,新敵人與已在場敵人至少相隔多遠
@export var wall_thickness: float = 32.0
@export var companion_offset: Vector2 = Vector2(-18, 8)
## v2.7(AW7):第 1 至 4 位同伴出現的位置(相對金毛;最多 4 位同時在場,彼此不重疊)。
@export var companion_offsets: PackedVector2Array = PackedVector2Array([Vector2(-18, 8), Vector2(18, 8),
		Vector2(0, 22), Vector2(-20, -10)])

var background: Node2D
var ground_layer: Node2D
var pickups: Node2D
var entities: Node2D
var fx_layer: Node2D
var camera: Camera2D
var player: Node2D

var combo: ComboTracker
var trauma: float = 0.0                           ## 目前的震動量(0 至 1)
var feel: FeelTuning

var _spawn_counter: int = 0
var _nudge: Vector2 = Vector2.ZERO
var _shake_time: float = 0.0
var _noise := FastNoiseLite.new()
var _slowmo_left: float = 0.0
var _slowmo_total: float = 0.0
var _slowmo_scale: float = 1.0
var _slots: Dictionary = {}                       ## 進攻名額:敵人的 instance id → 種類(melee / ranged)
var _effect_resources: Dictionary[String, Resource] = {}
var paw_trail: PawTrail
var light_pools: LightPools
var ultimate_cinema: UltimateCinema               ## 大招的電影感演出(只畫,不改玩法)
## 頭目階段轉場(v1.4):鏡頭推近的幅度與秒數、畫面邊緣亮多久。
@export var phase_beat_zoom: float = 0.05
@export var phase_beat_time: float = 0.42
@export var phase_beat_vignette_time: float = 0.95
var _beat_left: float = 0.0
var _cinema_left: float = 0.0
var _cinema_total: float = 1.2
var _cinema_focus: Vector2 = Vector2.ZERO


func _ready() -> void:
	add_to_group(ARENA_GROUP)
	background = $Background as Node2D
	ground_layer = $GroundFx as Node2D
	pickups = $Pickups as Node2D
	entities = $Entities as Node2D
	fx_layer = $Fx as Node2D
	camera = $Camera2D as Camera2D
	player = get_node_or_null(^"Entities/Player") as Node2D
	combo = get_node_or_null(^"Combo") as ComboTracker
	if feel == null:
		feel = CombatFx.feel()
	_noise.seed = 2026
	_noise.frequency = 1.0
	CombatFx.time_scale = 1.0
	_build_walls()
	camera.position = SafeArea.GAME_CENTER
	camera.make_current()
	paw_trail = PawTrail.new()
	ground_layer.add_child(paw_trail)
	light_pools = LightPools.new()
	ground_layer.add_child(light_pools)
	FormLight.apply(GameState.chapter)
	ultimate_cinema = UltimateCinema.new()
	ultimate_cinema.name = "UltimateCinema"
	add_child(ultimate_cinema)
	if player != null:
		player.position = Layout.PLAYER_START


func _enter_tree() -> void:
	if not EventBus.boss_phase_changed.is_connected(_on_boss_phase_changed):
		EventBus.boss_phase_changed.connect(_on_boss_phase_changed)
	if not EventBus.level_completed.is_connected(_on_level_completed):
		EventBus.level_completed.connect(_on_level_completed)


func _process(delta: float) -> void:
	_update_slow_motion(delta)
	_update_camera(delta)


func _exit_tree() -> void:
	# 慢動作只屬於這個場地;離開時一定回到正常速度。
	CombatFx.time_scale = 1.0
	_effect_resources.clear()
	if EventBus.boss_phase_changed.is_connected(_on_boss_phase_changed):
		EventBus.boss_phase_changed.disconnect(_on_boss_phase_changed)
	if EventBus.level_completed.is_connected(_on_level_completed):
		EventBus.level_completed.disconnect(_on_level_completed)


## Repeated bursts reuse their assets until this arena leaves the tree.
func get_effect_resource(path: String) -> Resource:
	if not _effect_resources.has(path):
		_effect_resources[path] = load(path) if ResourceLoader.exists(path) else null
	return _effect_resources[path]


# --- 合約方法(DEV_PLAN 4.4) -------------------------------------------------------

## 讀取 data/enemies/<enemy_id>.tres 生成敵人。敵人立刻在群組 "enemy" 之內,
## 但先播短暫的塵土出場預警才開始行動。位置會被限制在戰鬥區內;同一點生成多隻時,
## 會在附近找空位(不疊在一起)。找不到資料時傳回 null。
func spawn_enemy(enemy_id: StringName, at: Vector2) -> Node:
	var path := ENEMY_DATA_PATH % enemy_id
	if not ResourceLoader.exists(path):
		push_warning("CombatArena: 找不到敵人資料 %s" % path)
		return null
	var data := load(path) as EnemyData
	if data == null or data.scene == null:
		push_warning("CombatArena: 敵人資料不完整 %s" % path)
		return null
	var enemy := data.scene.instantiate() as Node2D
	if enemy == null:
		return null
	# 難度(AS6):生命、傷害、速度乘在資料的複本上;其他倍數交給敵人自己換算。
	var mode := DifficultyScaling.current_mode()
	data = mode.scaled_data(data, enemy is BossBase)
	if enemy.has_method(&"setup"):
		enemy.call(&"setup", data)
	if enemy.has_method(&"apply_difficulty"):
		enemy.call(&"apply_difficulty", mode)
	if &"arena" in enemy:
		enemy.set(&"arena", self)
	var r: Variant = enemy.get(&"body_radius")
	enemy.position = _free_spot(at, float(r) if r != null else 6.0)
	entities.add_child(enemy)
	if not enemy.is_in_group(ENEMY_GROUP):
		enemy.add_to_group(ENEMY_GROUP)
	if enemy.has_method(&"begin_spawn"):
		enemy.call(&"begin_spawn", spawn_telegraph_time)
	return enemy


## 生成點:戰鬥區內、靠近四邊、離主角夠遠。至少傳回 min_spawn_points 個(主角在角落時取最遠的幾個)。
func get_spawn_points() -> Array[Vector2]:
	var r := Layout.ARENA_RECT.grow(-spawn_point_inset)
	var candidates: Array[Vector2] = []
	for i in 5:
		candidates.append(Vector2(lerpf(r.position.x, r.end.x, float(i) / 4.0), r.position.y))
	for i in 3:
		candidates.append(Vector2(lerpf(r.position.x, r.end.x, float(i) / 2.0), r.end.y))
	for i in range(1, 4):
		var y := lerpf(r.position.y, r.end.y, float(i) / 4.0)
		candidates.append(Vector2(r.position.x, y))
		candidates.append(Vector2(r.end.x, y))
	var player_pos := player.global_position if player != null else Layout.PLAYER_START
	var far: Array[Vector2] = []
	for point in candidates:
		if point.distance_to(player_pos) >= spawn_min_player_distance:
			far.append(point)
	if far.size() >= min_spawn_points:
		return far
	candidates.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		return a.distance_squared_to(player_pos) > b.distance_squared_to(player_pos))
	return candidates.slice(0, min_spawn_points)


## 清場:移除敵人(立刻離開群組 "enemy",不發 enemy_died)、經驗珠與特效;連擊歸零、結束慢動作。主角與同伴保留。
func clear() -> void:
	for node in entities.get_children():
		if node == player or node.is_in_group(COMPANION_GROUP) or node.is_in_group(ArenaProp.GROUP):
			continue
		if node.is_in_group(ENEMY_GROUP):
			node.remove_from_group(ENEMY_GROUP)
		node.queue_free()
	for layer: Node in [pickups, ground_layer, fx_layer]:
		for child in layer.get_children():
			if child == paw_trail:
				paw_trail.clear_prints()
				continue
			if child == light_pools:
				light_pools.clear_pools()
				continue
			for group: StringName in [ExpOrb.GROUP, TreasureChest.GROUP, Snack.SNACK_GROUP]:
				if child.is_in_group(group):
					child.remove_from_group(group)
			child.queue_free()
	for child in get_children():
		if child is ScreenTint or child is PhaseVignette:
			child.queue_free()
	if combo != null:
		combo.reset()
	_slots.clear()
	_cinema_left = 0.0
	_beat_left = 0.0
	if ultimate_cinema != null:
		ultimate_cinema.stop()
	if camera != null:
		camera.zoom = Vector2.ONE
		camera.position = SafeArea.GAME_CENTER
	slow_motion(1.0, 0.0)


func clear_props() -> void:
	if entities == null:
		return
	for node in entities.get_children():
		if node.is_in_group(ArenaProp.GROUP):
			node.remove_from_group(ArenaProp.GROUP)
			node.queue_free()


func setup_stage_props(chapter: int, level_index: int, boss_room: bool = false) -> void:
	FormLight.apply(chapter)
	clear_props()
	if entities == null:
		return
	for spec in ArenaProp.layout_for(chapter, level_index, boss_room):
		var prop := ArenaProp.new()
		prop.setup(spec.id, spec.position)
		entities.add_child(prop)


func get_props() -> Array[Node]:
	var result: Array[Node] = []
	if entities == null:
		return result
	for node in entities.get_children():
		if node.is_in_group(ArenaProp.GROUP) and not node.is_queued_for_deletion():
			result.append(node)
	return result


## 讀取 data/companions/<companion_id>.tres 生成同伴,放在主角身旁。同一個同伴已在場上時傳回原本那隻。
func spawn_companion(companion_id: StringName) -> Node:
	for node in entities.get_children():
		if node.is_in_group(COMPANION_GROUP) and node.get(&"companion_id") == companion_id:
			return node
	var path := COMPANION_DATA_PATH % companion_id
	if not ResourceLoader.exists(path):
		push_warning("CombatArena: 找不到同伴資料 %s" % path)
		return null
	var data := load(path) as CompanionData
	if data == null or data.scene == null:
		push_warning("CombatArena: 同伴資料不完整 %s" % path)
		return null
	var companion := data.scene.instantiate() as Node2D
	if companion == null:
		return null
	if companion.has_method(&"setup"):
		companion.call(&"setup", data)
	var anchor := player.position if player != null else Layout.PLAYER_START
	# v2.6:第二位同伴站在金毛的另一邊;v2.7:第三、四位站在後面與另一個斜角(最多 4 位,不會疊在一起)。
	var index := get_companions().size()
	var offset := companion_offset
	if index < companion_offsets.size():
		offset = companion_offsets[index]
	elif index % 2 == 1:
		offset.x = -offset.x
	companion.position = CombatMath.clamp_to_arena(anchor + offset, 8.0)
	entities.add_child(companion)
	if not companion.is_in_group(COMPANION_GROUP):
		companion.add_to_group(COMPANION_GROUP)
	CombatFx.spawn(self, &"dust", companion.global_position, 0.0, Vector2.ONE * 1.4, Color.WHITE, true)
	return companion


## 換背景(assets/backgrounds/*.tscn)。傳入 null 只清掉現有背景。
func set_background(scene: PackedScene) -> void:
	for child in background.get_children():
		background.remove_child(child)
		child.queue_free()
	if scene != null:
		background.add_child(scene.instantiate())


func get_player() -> Node2D:
	return player


## 場上的同伴(v2.7:最多四位同時在場)。
func get_companions() -> Array[Node]:
	var result: Array[Node] = []
	for node in entities.get_children():
		if node.is_in_group(COMPANION_GROUP) and not node.is_queued_for_deletion():
			result.append(node)
	return result


# --- 其他方法(A 線內部使用) ----------------------------------------------------------

func get_fx_layer() -> Node2D:
	return fx_layer


func get_ground_layer() -> Node2D:
	return ground_layer


func get_enemies() -> Array[Node]:
	return get_tree().get_nodes_in_group(ENEMY_GROUP)


# --- 進攻名額、夾擊、交叉火力(AS7) ---------------------------------------------------

## 這一關、這個難度,同時出手的 kind(&"melee" 近戰 / &"ranged" 弓兵)敵人上限。
func attack_slot_limit(kind: StringName) -> int:
	return DifficultyScaling.get_default().slot_limit(kind, GameState.level_index, DifficultyScaling.current_mode())


## 目前拿著 kind 名額的敵人數(順便清掉已經倒下或消失的)。
func attack_slots_used(kind: StringName) -> int:
	var count := 0
	for id: int in _slots.keys():
		var node := instance_from_id(id) as Node
		if node == null or not is_instance_valid(node) or not node.is_inside_tree() or not node.is_in_group(ENEMY_GROUP):
			_slots.erase(id)
			continue
		if _slots[id] == kind:
			count += 1
	return count


func attack_slot_free(enemy: Node, kind: StringName) -> bool:
	if _slots.has(enemy.get_instance_id()):
		return true
	return attack_slots_used(kind) < attack_slot_limit(kind)


## 拿一個名額;已經拿著時也傳回 true。名額滿了傳回 false(敵人在攻擊距離外等)。
func claim_attack_slot(enemy: Node, kind: StringName) -> bool:
	var id := enemy.get_instance_id()
	if _slots.has(id):
		return true
	if attack_slots_used(kind) >= attack_slot_limit(kind):
		return false
	_slots[id] = kind
	return true


func release_attack_slot(enemy: Node) -> void:
	_slots.erase(enemy.get_instance_id())


func has_attack_slot(enemy: Node) -> bool:
	return _slots.has(enemy.get_instance_id())


## 有沒有近戰敵人正在對 victim 出招(弓兵的交叉火力:這一關有開才算)。
func melee_attack_on(victim: Node2D) -> bool:
	if not DifficultyScaling.get_default().crossfire_on(GameState.level_index):
		return false
	for id: int in _slots.keys():
		if _slots[id] != DifficultyScaling.MELEE:
			continue
		var node := instance_from_id(id) as Node
		if node != null and is_instance_valid(node) and node.has_method(&"is_attacking_target") \
				and bool(node.call(&"is_attacking_target", victim)):
			return true
	return false


## 夾擊:starter 開始對 victim 預警時,叫附近等著的近戰同伴一起出手。傳回有幾隻答應。
func call_pincer(starter: Node, victim: Node2D) -> int:
	if victim == null or not DifficultyScaling.get_default().pincer_on(GameState.level_index):
		return 0
	var joined := 0
	for node in get_tree().get_nodes_in_group(ENEMY_GROUP):
		if node == starter or not node.has_method(&"join_attack"):
			continue
		if bool(node.call(&"join_attack", victim)):
			joined += 1
	return joined


## 場上的敵方投射物(箭、劍氣、乾草叉)。
func get_projectiles() -> Array[Node]:
	return get_tree().get_nodes_in_group(EnemyProjectile.GROUP)


func spawn_exp_orb(at: Vector2, value: int) -> Node2D:
	var orb := EXP_ORB_SCENE.instantiate() as ExpOrb
	orb.value = value
	pickups.add_child(orb)
	orb.pop_from(at)
	return orb


## 敵人倒下時的掉落(寶箱、零食)。由 EnemyBase.die() 呼叫。
func drop_loot(enemy: Node2D) -> void:
	var enemy_id: StringName = &""
	var data: Variant = enemy.get(&"data")
	if data is EnemyData:
		enemy_id = (data as EnemyData).id
	var elite := bool(enemy.get(&"elite")) if enemy.get(&"elite") != null else false
	var random_chests := 0
	for chest in get_chests():
		if bool(chest.get(&"random_drop")):
			random_chests += 1
	var drop := Loot.roll(enemy_id, elite, enemy is BossBase, random_chests)
	var at := enemy.global_position
	var tier := int(drop["chest"])
	if tier >= 0:
		var guaranteed := Loot.guaranteed_chest_tier(enemy_id, elite, enemy is BossBase) >= 0
		spawn_chest(at, tier, not guaranteed)
	var room := Loot.tuning().max_snacks_on_field - get_snacks().size()
	for i in mini(int(drop["snacks"]), maxi(0, room)):
		spawn_snack(at, Loot.tuning().snack_value)


func spawn_chest(at: Vector2, tier: int, random_drop: bool = false) -> TreasureChest:
	var chest := CHEST_SCENE.instantiate() as TreasureChest
	chest.tier = clampi(tier, 0, 2)
	chest.random_drop = random_drop
	pickups.add_child(chest)
	chest.pop_from(at)
	return chest


func spawn_snack(at: Vector2, value: int = 1) -> Snack:
	var snack := SNACK_SCENE.instantiate() as Snack
	snack.value = value
	pickups.add_child(snack)
	snack.pop_from(at)
	return snack


## 場上還沒打開的寶箱。
func get_chests() -> Array[Node]:
	return get_tree().get_nodes_in_group(TreasureChest.GROUP)


func get_snacks() -> Array[Node]:
	return get_tree().get_nodes_in_group(Snack.SNACK_GROUP)


## 累積鏡頭震動量(0 至 1)。偏移 = max_shake_offset × 震動量^trauma_power,每秒減少 trauma_decay。
func add_trauma(amount: float) -> void:
	trauma = clampf(trauma + maxf(0.0, amount), 0.0, 1.0)


## 舊的介面:strength 像素、duration 秒 → 換算成震動量。
func shake(strength: float, _duration: float = 0.0) -> void:
	add_trauma(clampf(strength * 0.18, 0.0, 1.0))


## 鏡頭輕推向 direction 幾個像素(揮劍),之後自己回到中間。
func nudge(direction: Vector2, pixels: float) -> void:
	if direction.length() < 0.001:
		return
	_nudge = direction.normalized() * pixels


## 慢動作:A 線的角色與特效以 scale 倍速進行,duration 秒內(最後 40% 漸漸)回到正常。
func slow_motion(scale: float, duration: float) -> void:
	_slowmo_scale = clampf(scale, 0.05, 1.0)
	_slowmo_left = maxf(0.0, duration)
	_slowmo_total = _slowmo_left
	CombatFx.time_scale = _slowmo_scale if _slowmo_left > 0.0 else 1.0


func is_slow_motion() -> bool:
	return _slowmo_left > 0.0


## 目前的鏡頭偏移(測試用)。
func camera_offset() -> Vector2:
	return camera.offset


func _update_slow_motion(delta: float) -> void:
	if _slowmo_left <= 0.0:
		return
	_slowmo_left -= delta
	if _slowmo_left <= 0.0:
		CombatFx.time_scale = 1.0
		return
	var t := _slowmo_left / maxf(_slowmo_total, 0.001)      # 1 → 0
	var ramp := clampf(t / 0.4, 0.0, 1.0)                    # 最後 40% 由慢回到正常
	CombatFx.time_scale = lerpf(1.0, _slowmo_scale, ramp)


## 1.2s dramatic storybook camera zoom & gentle focus framing on boss arrival (respects Reduce Motion).
func play_boss_entrance_cinema(boss_pos: Vector2, duration: float = 1.2) -> bool:
	if ControlsConfig.reduce_motion() or camera == null:
		return false
	_cinema_total = maxf(0.3, duration)
	_cinema_left = _cinema_total
	var delta_vec := boss_pos - SafeArea.GAME_CENTER
	_cinema_focus = delta_vec.limit_length(18.0)
	add_trauma(0.28)
	return true


func is_boss_cinema_active() -> bool:
	return _cinema_left > 0.0


func stamp_paw(world_pos: Vector2, heading: Vector2) -> void:
	if paw_trail != null and is_instance_valid(paw_trail):
		paw_trail.stamp(world_pos, heading, ChapterLooks.of(GameState.chapter))
	Footsteps.step()


## 在地面亮起一圈柔和的光(v1.4)。「減少閃光」開啟時不亮,傳回 false。
func cast_light(world_pos: Vector2, radius: float, color: Color, life: float = 0.35, strength: float = 1.0) -> bool:
	if light_pools == null or not is_instance_valid(light_pools):
		return false
	return light_pools.cast(world_pos, radius, color, life, strength)


## 頭目進入第二(或第三)階段的轉場(v1.4)。只是演出:鏡頭輕推、畫面四邊亮一圈、頭目腳下一圈光。
## 不改 CombatFx.time_scale,所以戰鬥的時間、數值與重播結果完全不變。
func play_phase_beat(phase: int) -> void:
	if phase < 2:
		return
	_beat_left = maxf(0.05, phase_beat_time)
	var glow := Color(0.92, 0.42, 0.98) if ChapterLooks.of(GameState.chapter) == 6 else Color(1.0, 0.5, 0.28)
	if ControlsConfig.reduce_flashes():
		return
	var vignette := PhaseVignette.new()
	vignette.color = glow
	vignette.duration = phase_beat_vignette_time
	add_child(vignette)
	for node in get_enemies():
		var boss := node as BossBase
		if boss != null and is_instance_valid(boss) and not boss.is_queued_for_deletion():
			cast_light(boss.global_position, 54.0, glow, 0.9, 0.9)
	if light_pools != null and light_pools.active_count() == 0:
		cast_light(SafeArea.GAME_CENTER, 60.0, glow, 0.9, 0.6)


func is_phase_beat_active() -> bool:
	return _beat_left > 0.0


func _on_boss_phase_changed(phase: int) -> void:
	play_phase_beat(phase)
	if phase < 2 or ultimate_cinema == null:
		return
	# 頭目進入下一階段:在牠身上放一次能量爆發與衝擊波(只是演出)。
	var tune := ultimate_cinema.tuning
	for node in get_enemies():
		var boss := node as BossBase
		if boss != null and is_instance_valid(boss) and not boss.is_queued_for_deletion():
			var key := &"boss_late" if ChapterLooks.of(GameState.chapter) == 6 else &"boss"
			ultimate_cinema.pulse(boss.global_position + Vector2(0, -12), tune.pulse_radius, tune.palettes.get(key, []), tune.boss_phase_power)
			break


## 過關那一刻:以金毛為中心的一圈金光與衝擊波,鏡頭輕推一下(只是演出)。
func _on_level_completed(_level_id: StringName) -> void:
	if ultimate_cinema == null or player == null or not is_instance_valid(player):
		return
	var tune := ultimate_cinema.tuning
	ultimate_cinema.pulse(player.global_position + Vector2(0, -8), tune.pulse_radius, tune.palettes.get(&"clear", []), tune.clear_power, tune.clear_zoom)


func _update_camera(delta: float) -> void:
	trauma = maxf(0.0, trauma - feel.trauma_decay * delta)
	_nudge *= exp(-feel.nudge_return_rate * delta)
	if _nudge.length() < 0.05:
		_nudge = Vector2.ZERO
	var offset := _nudge
	if trauma > 0.0:
		_shake_time += delta * feel.shake_frequency
		var amount := feel.max_shake_offset * pow(trauma, feel.trauma_power)
		offset += Vector2(_noise.get_noise_2d(_shake_time, 0.0), _noise.get_noise_2d(0.0, _shake_time + 100.0)) * 2.0 * amount
	var beat_zoom := 0.0
	if _beat_left > 0.0:
		_beat_left = maxf(0.0, _beat_left - delta)
		if not ControlsConfig.reduce_motion():
			# 很快推近、慢慢放開(像被震了一下)。
			var beat_t := 1.0 - _beat_left / maxf(phase_beat_time, 0.001)
			beat_zoom = phase_beat_zoom * sin(pow(beat_t, 0.45) * PI)
	var ult_zoom := ultimate_cinema.camera_zoom() if ultimate_cinema != null and ultimate_cinema.is_active() else 1.0
	if _cinema_left > 0.0:
		_cinema_left = maxf(0.0, _cinema_left - delta)
		var progress := 1.0 - (_cinema_left / maxf(_cinema_total, 0.001))
		var pulse := sin(progress * PI)
		var eased := pulse * pulse
		var zoom_val := 1.0 + 0.14 * eased + beat_zoom
		camera.zoom = Vector2(zoom_val, zoom_val)
		camera.position = SafeArea.GAME_CENTER + _cinema_focus * eased
	elif ult_zoom > 1.0:
		# 大招:鏡頭推向金毛。對準點已限制在平常看得到的範圍內。
		camera.zoom = Vector2.ONE * (ult_zoom + beat_zoom)
		camera.position = ultimate_cinema.camera_focus()
	elif beat_zoom > 0.0:
		camera.zoom = Vector2.ONE * (1.0 + beat_zoom)
		camera.position = SafeArea.GAME_CENTER
	elif camera != null and (camera.zoom != Vector2.ONE or camera.position != SafeArea.GAME_CENTER):
		camera.zoom = Vector2.ONE
		camera.position = SafeArea.GAME_CENTER
	camera.offset = offset.round()


## 在 at 附近找一個沒有敵人的位置(黃金角螺旋向外找)。
func _free_spot(at: Vector2, radius: float) -> Vector2:
	var spacing := maxf(spawn_spacing, radius * 2.0 + 2.0)
	var others := get_tree().get_nodes_in_group(ENEMY_GROUP)
	var props := get_props()
	var prop_clearance := ArenaProp.BODY_RADIUS + radius + 4.0
	_spawn_counter += 1
	var turn := float(_spawn_counter) * GOLDEN_ANGLE
	for k in 24:
		var offset := Vector2.ZERO if k == 0 else Vector2.from_angle(turn + float(k) * GOLDEN_ANGLE) * spacing * sqrt(float(k))
		var candidate := CombatMath.clamp_to_arena(at + offset, radius)
		var free := true
		for node in others:
			var other := node as Node2D
			if other != null and other.global_position.distance_to(candidate) < spacing:
				free = false
				break
		if free:
			for p_node in props:
				var prop := p_node as Node2D
				if prop != null and prop.global_position.distance_to(candidate) < prop_clearance:
					free = false
					break
		if free:
			return candidate
	return CombatMath.clamp_to_arena(at + Vector2.from_angle(turn) * spacing, radius)


func _build_walls() -> void:
	var walls := $Walls as StaticBody2D
	walls.collision_layer = Layers.ARENA
	walls.collision_mask = 0
	for child in walls.get_children():
		child.queue_free()
	var r := Layout.ARENA_RECT
	var t := wall_thickness
	var rects: Array[Rect2] = [
		Rect2(r.position.x - t, r.position.y - t, r.size.x + 2.0 * t, t),
		Rect2(r.position.x - t, r.end.y, r.size.x + 2.0 * t, t),
		Rect2(r.position.x - t, r.position.y, t, r.size.y),
		Rect2(r.end.x, r.position.y, t, r.size.y),
	]
	for rect in rects:
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		var collider := CollisionShape2D.new()
		collider.shape = shape
		collider.position = rect.get_center()
		walls.add_child(collider)
