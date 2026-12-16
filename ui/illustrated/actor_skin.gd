extends Node2D
## Original SpriteFrames still own the timing, completion signal and combat dimensions.
const HERO_ZOOM := 1.55
var actor_code: String = ""
var _charge: Texture2D
var _charging := false
var _stroke: Texture2D
var sprite: AnimatedSprite2D
var _tex: Texture2D
var _rect: Rect2
var _swing_enemy: ScarecrowEnemy
var _bridge: BlackKnightBoss
var _archer: ArcherEnemy
var _player: GoldiePlayer
var _worn: WornGear
var _camp: CampGoldie
var _party_lead: GoldiePlayer
var _bulldog: BulldogCompanion
var _walker: CharacterBody2D
var _wake_next: Texture2D
var _wake_blend := 0.0
var _revive_next: Texture2D
var _revive_next_rect := Rect2()
var _revive_next_mirror := false
var _revive_blend := 0.0
enum RunView { SIDE, FRONT, REAR, FRONT_DIAGONAL, REAR_DIAGONAL }
var _run_view := RunView.SIDE
var _frame_driven := false
var _flow_cast := false
var _frame_dirty := true
var _last_flip_h := false
var _last_flip_v := false
## v1.4 動作補間:彈簧式的前傾、起伏與壓縮伸展(ActorMotion)。跑步與出招用補了中間畫格的
## 順暢動作圖(StoryArt.flow_*);沒有那張圖的角色才用姿勢之間的交融(_mix)。
var _motion: ActorMotion
var _body: CharacterBody2D
var _anchor := Vector2.ZERO
var _motion_anim: StringName = &""
var _motion_windup := false
var _mix_tex: Texture2D
var _mix_rect := Rect2()
var _mix := 0.0
## v1.4 頭目活畫:披風、翅膀、尾巴自己擺動,加上場上的光與落地陰影(BossPaint、BossPresence)。
var _living: BossPaint
## 每個姿勢的最後一小段才融入下一個姿勢(一兩幀):只是把「跳格」磨圓,不會拖出殘影。
## 側面跑步一圈有 8 個姿勢,上下與斜向一圈只有 4 拍,所以後者的交融段比例要減半。
const STRIDE_MIX_START := 0.7
const SLOW_STRIDE_MIX_START := 0.85
const ACTION_ANIMS: Array[StringName] = [&"attack", &"guard", &"slam", &"cast", &"play", &"throw", &"breath",
	&"roar", &"slash", &"heal", &"zap", &"ink", &"summon"]

func _ready() -> void:
	sprite = get_parent() as AnimatedSprite2D
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	use_parent_material = true
	if actor_code == "goldie":
		_player = sprite.get_parent() as GoldiePlayer
		var role := HeroClasses.valid_id(GameState.hero_class)
		StoryArt.prepare_combat_paint(role)
		StoryArt.texture("motion/diagonal_" + String(GameState.current_character()))
		StoryArt.texture("motion/flow_diagonal_" + String(GameState.current_character()))
		StoryArt.texture("motion/flow_run_" + String(GameState.current_character()))
		if _player != null:
			use_parent_material = false
			var sid := WardrobeLedger.worn(GameState.current_character(), _player.wardrobe_path)
			material = OutfitPaint.ink(sid)
			_charge = StoryArt.class_light(role, StoryArt.Light.CHARGE)
			_worn = WornGear.new()
			_worn.outfit = sid
			_worn.configure(StringName(GameState.equipment_identity()), GameState.run_equipment, GameState.hero_level)
			if _worn.rank > 0 or _worn.armor_grade > 0 or _worn.weapon_grade > 0:
				texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			EventBus.leveled_up.connect(_hero_leveled_up)
			StoryArt.texture("motion/vertical_" + String(role))
			StoryArt.texture("motion/flow_vertical_" + String(role))
			StoryArt.texture("motion/settle_" + String(role))
			StoryArt.texture("motion/revive_" + String(GameState.current_character()))
	elif actor_code == "camp_goldie":
		_camp = sprite.get_parent().get_parent() as CampGoldie
		StoryArt.texture("motion/wake_" + String(GameState.current_character()))
	elif actor_code == "bulldog":
		_bulldog = sprite.get_parent() as BulldogCompanion
		StoryArt.texture("motion/companion_guard")
		_walker = _bulldog
		if _bulldog != null:
			_party_lead = get_tree().get_first_node_in_group(&"player") as GoldiePlayer
	elif actor_code == "black_knight":
		_bridge = sprite.get_parent() as BlackKnightBoss
		if _bridge != null and not _bridge.phantom:
			StoryArt.texture("motion/bridge_knight")
	elif actor_code == "scarecrow_archer":
		_archer = sprite.get_parent() as ArcherEnemy
		_walker = _archer
		if _archer != null:
			StoryArt.texture("motion/archer_draw")
	elif actor_code == "scarecrow":
		var enemy := sprite.get_parent() as ScarecrowEnemy
		if enemy != null and not enemy.elite and enemy.data != null and enemy.data.id == &"scarecrow":
			_swing_enemy = enemy
			_walker = enemy
			StoryArt.texture("motion/scarecrow_swing")
	if sprite is OneShotFx:
		var effect := sprite as OneShotFx
		if effect.strike_role != &"":
			var phase := StoryArt.Light.TRAIL if actor_code == "fx:slash" else StoryArt.Light.IMPACT
			_stroke = StoryArt.class_light(effect.strike_role, phase)
	if _walker != null:
		StoryArt.texture("motion/diagonal_" + actor_code)
		StoryArt.texture("motion/flow_walk_" + actor_code)
	# These actors use discrete SpriteFrames. Directional walkers, waking dogs,
	# mutable chest tiers and hero poses also depend on live gameplay state.
	_frame_driven = _walker == null and (_bridge == null or _bridge.phantom) and actor_code not in ["goldie", "camp_goldie", "chest"] and not sprite is OneShotFx
	_body = sprite.get_parent() as CharacterBody2D
	if _body != null and actor_code != "chest" and not sprite is OneShotFx:
		_motion = ActorMotion.new()
		_motion_anim = sprite.animation
	if _body != null and _body.is_in_group(&"companion") and sprite.material == null:
		# 同伴沒有自己的著色器:用與小怪相同的畫法,才有場上的光(迎光亮一線、被大招照亮)。
		use_parent_material = false
		material = _companion_light()
	if _body is EnemyBase and BossPaint.has_profile(actor_code):
		_living = BossPaint.new(actor_code)
		use_parent_material = false
		material = _living.material
		_body.set_meta(&"painted_light", true)
		# 記號要到本體下一次更新動畫才生效;已經亮著的像素光點現在就收起來。
		var pixel_glow := _body.get_node_or_null(^"Light") as CanvasItem
		if pixel_glow != null:
			pixel_glow.visible = false
		# 氣場與柔邊陰影只給真正的頭目;分身與殘影只有活畫,不搶戲。
		if _body is BossBase and _body.get(&"phantom") != true:
			BossPresence.attach(_body, sprite, BossPaint.profile(actor_code).get("aura", {}))
	# 有活畫的頭目照原姿勢標定可擺動的部位,不換成補間畫格。
	_flow_cast = _living == null and _player == null and not sprite is OneShotFx and StoryArt.flow_actor(actor_code, 0.5) != null
	if _frame_driven:
		sprite.frame_changed.connect(_invalidate_frame)
		sprite.animation_changed.connect(_invalidate_frame)
		sprite.sprite_frames_changed.connect(_invalidate_frame)
		sprite.item_rect_changed.connect(_invalidate_frame)
	_update()

func _invalidate_frame() -> void:
	_frame_dirty = true

func _process(delta: float) -> void:
	if _bulldog != null and is_instance_valid(_party_lead):
		var offset := _bulldog.global_position - _party_lead.global_position
		var cover := (1.0 - smoothstep(4.0, 14.0, absf(offset.x))) * (1.0 - smoothstep(4.0, 12.0, absf(offset.y)))
		var opacity := 1.0 - 0.43 * cover if offset.y >= 0.0 else 1.0
		modulate.a = move_toward(modulate.a, opacity, delta * 4.0)
	if _frame_driven and _flow_cast and sprite != null and sprite.sprite_frames != null and sprite.is_playing() and sprite.animation in [&"run", &"dash"]:
		# 順暢跑步圖一格動畫裡會換三次畫:跑步時每一幀都重新對一次時鐘(畫沒變就不會重畫)。
		_frame_dirty = true
	_update()
	_move(delta)
	if _living != null:
		_living.tick(delta * CombatFx.time_scale, sprite.material as ShaderMaterial, ControlsConfig.reduce_motion())


## 動作補間:依目前的速度、步伐與動畫,推動彈簧;姿態有變就重畫。不改任何戰鬥狀態。
func _move(delta: float) -> void:
	if _motion == null or sprite == null:
		return
	if ControlsConfig.reduce_motion() or not is_instance_valid(_body):
		if not _motion.is_still():
			_motion.reset()
			queue_redraw()
		_motion_anim = sprite.animation
		_motion_windup = false
		return
	var anim := sprite.animation
	var side := -1.0 if scale.x < 0.0 else 1.0
	var windup := _player != null and anim == &"attack" and sprite.frame == 0 and not sprite.is_playing()
	if _player != null and _player.illustrated_revive_phase() >= 0.0:
		_motion.aim(0.0, -1.0)
	elif windup:
		_motion.wind_up(side)
	else:
		var cycle := -1.0
		if _player != null:
			if _player.stride_moving:
				cycle = _player.stride_cycle
		elif anim == &"run" and _body.velocity.length_squared() > 1.0 and sprite.sprite_frames != null:
			var count := maxi(1, sprite.sprite_frames.get_frame_count(anim))
			cycle = (sprite.frame + sprite.frame_progress) / count
		var moving := cycle >= 0.0 or (_player != null and _player.is_dashing())
		_motion.aim(_body.velocity.x if moving else 0.0, cycle, _player != null and _player.is_dashing())
	if _motion_windup and not windup and anim == &"attack":
		_motion.release(side)
	elif anim != _motion_anim:
		if anim == &"hurt":
			_motion.kick(ActorMotion.HURT_KICK)
		elif anim == &"victory":
			_motion.kick(ActorMotion.CHEER_KICK)
		elif anim in ACTION_ANIMS:
			if _player != null:
				if not windup:
					_motion.release(side)
			else:
				_motion.kick(ActorMotion.FOE_ACTION_KICK)
	_motion_anim = anim
	_motion_windup = windup
	if _motion.step(delta * CombatFx.time_scale):
		queue_redraw()


## 目前的變形矩陣(沒有動作補間時是單位矩陣)。
func motion_matrix() -> Transform2D:
	if _motion == null:
		return Transform2D.IDENTITY
	return _motion.matrix(_anchor, -1.0 if scale.x < 0.0 else 1.0)

func _hero_leveled_up(level: int) -> void:
	if _worn.set_hero_level(level):
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		queue_redraw()

func _update() -> void:
	if sprite == null or sprite.sprite_frames == null:
		return
	if _frame_driven:
		if not _frame_dirty and _last_flip_h == sprite.flip_h and _last_flip_v == sprite.flip_v:
			return
		_frame_dirty = false
		_last_flip_h = sprite.flip_h
		_last_flip_v = sprite.flip_v
	var count := sprite.sprite_frames.get_frame_count(sprite.animation)
	if count <= 0:
		return
	var original := sprite.sprite_frames.get_frame_texture(sprite.animation, mini(sprite.frame, count - 1))
	if original == null:
		return
	var flip := sprite.flip_h
	var texture: Texture2D
	var premium_pose := -1
	var previous_blend := _wake_blend
	var previous_revive_blend := _revive_blend
	var revive_phase := -1.0
	_wake_blend = 0.0
	_wake_next = null
	_revive_blend = 0.0
	_revive_next = null
	var previous_mix := _mix
	var mix_next: Texture2D = null
	_mix = 0.0
	var blend_strides := not ControlsConfig.reduce_motion()
	var painted_rt_attack := false
	var active_rt := RoundTableHeroes.active_hero() if _player != null else &""
	if _player != null and active_rt != &"":
		var heading := _player.stride_direction if (sprite.animation in [&"run", &"idle"] and _player.stride_direction != Vector2.ZERO) else _player.facing
		var rt_code := RoundTableHeroes.actor_code(active_rt)
		var beat := _player.round_table_attack_beat() if sprite.animation == &"attack" else -1
		if beat >= 0:
			texture = StoryArt.cell("motion/round_table_strikes", beat, 0 if rt_code == "lancelot" else 1, 4, 2)
			painted_rt_attack = texture != null
		if texture == null:
			texture = StoryArt.actor(rt_code, StoryArt.pose(rt_code, sprite.animation, sprite.frame))
			if blend_strides and sprite.animation == &"run" and count >= 2:
				var smooth := StoryArt.flow_actor(rt_code, sprite.frame + sprite.frame_progress)
				if smooth != null:
					texture = smooth
		flip = heading.x < 0.0
	elif _player != null:
		var id := GameState.current_character()
		var role := HeroClasses.valid_id(GameState.hero_class)
		var travel := sprite.animation in [&"run", &"idle"] and _player.stride_direction != Vector2.ZERO
		var heading := _player.stride_direction if travel else _player.facing
		# Actions clear the stride, but the settled idle still faces the last valid target.
		# Attack, hurt, sleep and victory continue to own their original paintings.
		_run_view = _travel_view(heading) if travel or sprite.animation in [&"run", &"idle"] else RunView.SIDE
		var diagonal := _run_view in [RunView.FRONT_DIAGONAL, RunView.REAR_DIAGONAL]
		var moving := _player.stride_moving if travel else sprite.animation == &"run"
		var cycle := _player.stride_cycle if travel else (sprite.frame + sprite.frame_progress) / count
		revive_phase = _player.illustrated_revive_phase()
		if diagonal:
			var beat := clampi(floori(cycle * 4.0), 0, 3)
			var step: int = [0, 1, 2, 1][beat] if moving else 1
			var rear := 3 if _run_view == RunView.REAR_DIAGONAL else 0
			var column := step + rear
			texture = StoryArt.cell("motion/diagonal_" + String(id), column, 0, 6, 1)
			if moving and blend_strides:
				var smooth := StoryArt.flow_diagonal(id, rear > 0, floori(cycle * 8.0))
				if smooth != null:
					texture = smooth
				else:
					mix_next = StoryArt.cell("motion/diagonal_" + String(id), int([0, 1, 2, 1][(beat + 1) % 4]) + rear, 0, 6, 1)
					_mix = _stride_mix(cycle * 4.0, SLOW_STRIDE_MIX_START)
			flip = heading.x < 0.0
		elif Characters.IDS.find(id) >= 3:
			premium_pose = StoryArt.character_motion_pose(sprite, heading)
			texture = StoryArt.character_pose(id, premium_pose)
			if blend_strides and sprite.animation == &"run" and count >= 2 and premium_pose % 4 in [1, 2] and StoryArt.FLOW_RUN_VIEWS.has(premium_pose / 4):
				var smooth := StoryArt.flow_run(id, int(StoryArt.FLOW_RUN_VIEWS[premium_pose / 4]), sprite.frame + sprite.frame_progress)
				if smooth != null:
					texture = smooth
					# 四格共用第一個跑步姿勢的腳底高度(產圖時已經把第二個姿勢對齊過去)。
					premium_pose = (premium_pose / 4) * 4 + 1
			flip = (premium_pose < 8 or premium_pose == 15) and heading.x < 0.0
		elif _run_view != RunView.SIDE:
			if moving:
				var pace := clampi(floori(cycle * 4.0), 0, 3)
				texture = StoryArt.cell("motion/vertical_" + String(role), pace, _run_view - 1, 4, 2)
				if blend_strides:
					var smooth := StoryArt.flow_vertical(role, _run_view - 1, floori(cycle * StoryArt.FLOW_VERTICAL_PHASES))
					if smooth != null:
						texture = smooth
					else:
						mix_next = StoryArt.cell("motion/vertical_" + String(role), (pace + 1) % 4, _run_view - 1, 4, 2)
						_mix = _stride_mix(cycle * 4.0, SLOW_STRIDE_MIX_START)
			else:
				texture = StoryArt.cell("motion/settle_" + String(role), int(_player.stride_settle_left <= 0.0), _run_view - 1, 2, 2)
			flip = false
		elif travel:
			if moving:
				texture = StoryArt.hero_stride(role, floori(cycle * 8.0))
				if blend_strides:
					var smooth := StoryArt.flow_stride(role, floori(cycle * StoryArt.FLOW_STRIDE_PHASES))
					if smooth != null:
						texture = smooth
					else:
						mix_next = StoryArt.hero_stride(role, (floori(cycle * 8.0) + 1) % 8)
						_mix = _stride_mix(cycle * 8.0, STRIDE_MIX_START)
			elif _player.stride_settle_left > 0.0:
				var foot := floori(cycle * 2.0 + 0.5) % 2
				texture = StoryArt.hero_stride(role, 4 * foot)
			elif sprite.animation == &"run":
				texture = StoryArt.motion_pose(role, 0)
			flip = heading.x < 0.0
	elif _bridge != null:
		var beat := _bridge.bridge_pose()
		if beat >= 0:
			texture = StoryArt.cell("motion/bridge_knight", beat, 0, 4, 1)
	elif _camp != null:
		texture = _wake_drawing(GameState.current_character(), _camp.wake_phase * 3.0)
	elif _bulldog != null:
		var guard := _bulldog.illustrated_guard_pose()
		if guard >= 0:
			texture = StoryArt.companion_guard_pose(guard)
	elif _swing_enemy != null:
		var beat := _swing_enemy.illustrated_swing_beat()
		if beat >= 0:
			texture = StoryArt.scarecrow_swing(_swing_enemy.facing, beat)
			if texture != null:
				flip = _swing_enemy.facing.x < -0.05
	elif _archer != null:
		var beat := _archer.illustrated_draw_beat()
		if beat >= 0:
			var facing := _archer.facing
			var view := StoryArt.archer_draw_view(facing)
			texture = StoryArt.cell("motion/archer_draw", beat, view, 4, 3)
			if texture != null:
				# Only the side view is mirrored. Vertical tracking keeps its handedness.
				flip = view == 0 and facing.x < 0.0
	var walker_stride := false
	if texture == null and _walker != null and sprite.animation == &"run" and _walker.velocity.length_squared() > 1.0:
		var direction := _walker.velocity
		_run_view = _travel_view(direction)
		if _run_view != RunView.SIDE:
			var step := StoryArt.stride_phase(sprite, count, 2)
			texture = StoryArt.cell("motion/diagonal_" + actor_code, step + (2 if direction.y < 0.0 else 0), 0, 4, 1)
			if blend_strides:
				# 原本前半圈畫第一步、後半圈畫第二步:換成同一個時鐘上的六個相位。
				var smooth := StoryArt.flow_walk(actor_code, direction.y < 0.0, 2.0 * (sprite.frame + sprite.frame_progress) / count)
				if smooth != null:
					texture = smooth
			flip = direction.x < 0.0 if absf(direction.x) > 1.0 else sprite.flip_h
			walker_stride = true
	if texture == null:
		texture = _drawing(count)
	var size := original.get_size()
	var origin := -size * 0.5 if sprite.centered else Vector2.ZERO
	var at := origin + sprite.offset
	size.y -= float(sprite.sprite_frames.get_meta(&"foot_lift", 0))
	# Register in sprite-local coordinates, then apply the independent translation once.
	var rect := _paint_rect(texture, origin, size, premium_pose, (actor_code == "goldie" and active_rt == &"") or walker_stride)
	rect.position += sprite.offset
	if active_rt != &"":
		var rt_span := size.y * (1.36 if painted_rt_attack else 1.18)
		rect = _register(texture, Rect2(at.x + size.x * 0.5 - rt_span * 0.5, at.y + size.y - rt_span, rt_span, rt_span))
	if revive_phase >= 0.0 and active_rt == &"":
		# Keep both production endpoints, including premium registration and equipment sockets.
		var standing := {"texture": texture, "rect": rect, "flip": flip}
		var phase := minf(revive_phase * 5.0, 4.0)
		var index := clampi(floori(phase), 0, 4)
		var first := _revive_pose(index, at, size, standing)
		var second := _revive_pose(mini(index + 1, 4), at, size, standing)
		texture = first.texture
		rect = first.rect
		flip = first.flip
		_revive_next = second.texture
		_revive_next_rect = second.rect
		_revive_next_mirror = bool(second.flip) != flip
		_revive_blend = smoothstep(0.45, 1.0, phase - index)
	var mix_rect := Rect2()
	if mix_next == null or mix_next == texture or revive_phase >= 0.0:
		_mix = 0.0
		mix_next = null
	else:
		mix_rect = _paint_rect(mix_next, origin, size, -1, true)
		mix_rect.position += sprite.offset
	if _player != null:
		var sole := at.y + size.y * (1.0 if active_rt != &"" else StoryArt.HERO_SOLE_Y / StoryArt.HERO_TILE.y)
		var anchor := Vector2(at.x + size.x * 0.5, sole)
		rect = _enlarge(rect, anchor)
		if _revive_next != null:
			_revive_next_rect = _enlarge(_revive_next_rect, anchor)
		if mix_next != null:
			mix_rect = _enlarge(mix_rect, anchor)
		_anchor = anchor
	else:
		_anchor = Vector2(at.x + size.x * 0.5, at.y + size.y * 0.96)
	var breath := 1.0
	if actor_code == "goldie" and revive_phase < 0.0 and sprite.animation in [&"idle", &"sleep"]:
		breath += 0.012 * sin(TAU * (sprite.frame + sprite.frame_progress) / count)
	scale = Vector2(-1.0 if flip else 1.0, -breath if sprite.flip_v else breath)
	# Anchor the idle breath at the painted soles rather than bobbing the entire body.
	position.y = (at.y + size.y * StoryArt.HERO_SOLE_Y / StoryArt.HERO_TILE.y) * (1.0 - breath) * (-1.0 if sprite.flip_v else 1.0)
	sprite.self_modulate.a = 0.0 if texture != null else 1.0
	var charging := _charge != null and sprite.animation == &"attack" and sprite.frame == 0 and not sprite.is_playing()
	if charging != _charging or texture != _tex or rect != _rect or previous_blend != _wake_blend or previous_revive_blend != _revive_blend \
			or previous_mix != _mix or mix_next != _mix_tex:
		_charging = charging
		_tex = texture
		_rect = rect
		_mix_tex = mix_next
		_mix_rect = mix_rect
		queue_redraw()


## 步伐相位(整數部分是第幾個姿勢)換成交融程度:姿勢的前段不動,後段才慢慢換成下一個。
static func _stride_mix(phase: float, start: float) -> float:
	var within := phase - floorf(phase)
	return smoothstep(start, 1.0, within)


func _enlarge(rect: Rect2, anchor: Vector2) -> Rect2:
	return Rect2(anchor + (rect.position - anchor) * HERO_ZOOM, rect.size * HERO_ZOOM)


func _paint_rect(texture: Texture2D, at: Vector2, size: Vector2, premium_pose: int, registered: bool) -> Rect2:
	var rect := Rect2(at, size)
	if premium_pose >= 0:
		var soles := Characters.get_data(GameState.current_character()).motion_soles
		var baseline := soles[premium_pose] if soles.size() == 16 else 0.88
		var span := size.y * 1.25
		rect = Rect2(at.x + size.x * 0.5 - span * 0.5,
			at.y + size.y * StoryArt.HERO_SOLE_Y / StoryArt.HERO_TILE.y - span * baseline, span, span)
	if registered and texture != null and texture.get_size() == StoryArt.HERO_TILE:
		var units_per_pixel := size.y / StoryArt.HERO_TILE.y
		rect.position.x += size.x * 0.5 - StoryArt.HERO_HIP_X * units_per_pixel
		rect.size.x = StoryArt.HERO_TILE.x * units_per_pixel
	return _register(texture, rect)


func _register(texture: Texture2D, rect: Rect2) -> Rect2:
	if texture == null or not texture.has_meta(&"registration"):
		return rect
	var mapping: Rect2 = texture.get_meta(&"registration")
	return Rect2(rect.position + mapping.position * rect.size, rect.size * mapping.size)


func _revive_pose(index: int, at: Vector2, size: Vector2, standing: Dictionary) -> Dictionary:
	if index >= 4:
		return standing
	var id := GameState.current_character()
	var role := HeroClasses.valid_id(GameState.hero_class)
	var pose := -1
	var texture: Texture2D
	if index == 0:
		if Characters.IDS.find(id) >= 3:
			pose = 11
			texture = StoryArt.character_pose(id, pose)
		else:
			texture = StoryArt.cell("motion/reactions", 2, HeroClasses.IDS.find(role), 3, 3)
	else:
		texture = StoryArt.cell("motion/revive_" + String(id), index - 1, 0, 3, 1)
	return {"texture": texture, "rect": _paint_rect(texture, at, size, pose, true), "flip": sprite.flip_h if pose < 0 else false}


func _wake_drawing(id: StringName, phase: float) -> Texture2D:
	var index := clampi(floori(phase), 0, 3)
	var sheet := "motion/wake_" + String(id)
	_wake_blend = smoothstep(0.56, 1.0, phase - index)
	_wake_next = StoryArt.cell(sheet, mini(index + 1, 3), 0, 4, 1)
	return StoryArt.cell(sheet, index, 0, 4, 1)


func _travel_view(heading: Vector2) -> RunView:
	# A four-degree dead band at both boundaries keeps analog input from flickering.
	var angle := rad_to_deg(atan2(absf(heading.y), absf(heading.x)))
	var vertical := RunView.FRONT if heading.y > 0.0 else RunView.REAR
	if angle >= (64.0 if _run_view == vertical else 70.0):
		return vertical
	if angle < (26.0 if _run_view == RunView.SIDE else 20.0):
		return RunView.SIDE
	return RunView.FRONT_DIAGONAL if heading.y > 0.0 else RunView.REAR_DIAGONAL


func _drawing(count: int) -> Texture2D:
	if actor_code == "goldie":
		return StoryArt.hero_motion(HeroClasses.valid_id(GameState.hero_class), sprite, count, not ControlsConfig.reduce_motion())
	if actor_code == "chest" and sprite.get_parent() is TreasureChest:
		var chest := sprite.get_parent() as TreasureChest
		var drawing := StoryArt.field_chest(chest.tier, sprite.animation, sprite.frame)
		if drawing != null:
			return drawing
	if sprite is OneShotFx and (sprite as OneShotFx).player_ink:
		return StoryArt.action_effect(0 if actor_code == "fx:slash" else 2, sprite.frame)
	if _flows(count):
		var smooth := StoryArt.flow_actor(actor_code, sprite.frame + sprite.frame_progress)
		if smooth != null:
			return smooth
	return StoryArt.actor(actor_code, StoryArt.pose(actor_code, sprite.animation, sprite.frame))


## 這個角色現在要不要用順暢跑步圖:跑步(或衝刺)動畫正在播、沒有開減少動態,而且不是有活畫的頭目。
## 停在某一格的動畫(圖鑑、擺拍)照原本的姿勢畫。
func _flows(count: int) -> bool:
	return _flow_cast and count >= 2 and sprite.is_playing() and sprite.animation in [&"run", &"dash"] and not ControlsConfig.reduce_motion()

static var _companion_material: ShaderMaterial

static func _companion_light() -> ShaderMaterial:
	if _companion_material == null:
		_companion_material = ShaderMaterial.new()
		_companion_material.shader = EnemyBase.FLASH_SHADER
	return _companion_material


func _draw() -> void:
	if _tex != null:
		var rig := motion_matrix()
		if _revive_next != null:
			_draw_combat_paint(_tex, _rect, 1.0 - _revive_blend, false, rig)
			if _revive_blend > 0.0:
				_draw_combat_paint(_revive_next, _revive_next_rect, _revive_blend, _revive_next_mirror, rig)
		elif _wake_blend > 0.0 and _wake_next != null:
			draw_texture_rect(StoryArt.fine(_tex), _rect, false, Color(1, 1, 1, 1.0 - _wake_blend))
			draw_texture_rect(StoryArt.fine(_wake_next), _rect, false, Color(1, 1, 1, _wake_blend))
		elif _mix > 0.0 and _mix_tex != null:
			# 兩段式交融:前半段舊姿勢不透明、新姿勢淡入;後半段新姿勢不透明、舊姿勢淡出。
			# 身體重疊的地方永遠有一張是不透明的,所以不會變成半透明。
			_draw_combat_paint(_tex, _rect, minf(1.0, 2.0 * (1.0 - _mix)), false, rig)
			_draw_combat_paint(_mix_tex, _mix_rect, minf(1.0, 2.0 * _mix), false, rig)
		elif _worn != null:
			_worn.draw_hero(self, _tex, _rect, Color.WHITE, rig)
			if _charging:
				draw_set_transform_matrix(rig)
				_draw_charge()
				draw_set_transform_matrix(Transform2D.IDENTITY)
		elif _stroke != null:
			_draw_strike()
		elif _living != null:
			_living.draw(self, _tex, _rect, rig)
		else:
			draw_set_transform_matrix(rig)
			draw_texture_rect(StoryArt.fine(_tex), _rect, false)
			draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_charge() -> void:
	# Reuse the fittings' registered coordinates so the gleam follows the pose.
	var pose := WornGear.SOCKETS.locate(_worn.hero, _tex)
	var point := Vector2(0.72, 0.32)
	if not pose.is_empty():
		var pin := 5 if _worn.hero == "knight" and pose.size() == 7 else 2
		point = Vector2(pose[pin], pose[pin + 1]) / StoryArt.HERO_TILE
	draw_texture_rect(_charge, Rect2(_rect.position + point * _rect.size - Vector2(6, 6), Vector2(12, 12)), false)


func _draw_strike() -> void:
	var frame := clampi(sprite.frame, 0, 3)
	var slash := actor_code == "fx:slash"
	# Use the live four-frame clock. A brief bright core gives way to the
	# original hand-drawn follow-through, including its alternating direction.
	var strength: float = [0.86, 1.0, 0.48, 0.0][frame]
	var span: float = [0.78, 1.0, 1.14, 1.2][frame]
	var size := _rect.size * span
	if slash:
		size *= Vector2(0.72, 0.9)
	var center := _rect.get_center() + (Vector2(5, 0) if slash else Vector2.ZERO)
	if strength > 0.0:
		draw_texture_rect(_stroke, Rect2(center - size * 0.5, size), false, Color(1, 1, 1, strength))
	draw_texture_rect(_tex, _rect, false, Color(1, 1, 1, 1.0 - strength * 0.72))


func _draw_combat_paint(texture: Texture2D, rect: Rect2, opacity: float, mirrored: bool, rig := Transform2D.IDENTITY) -> void:
	var tint := Color(1, 1, 1, opacity)
	var basis := rig * (Transform2D(Vector2(-1, 0), Vector2(0, 1), Vector2.ZERO) if mirrored else Transform2D.IDENTITY)
	if _worn != null:
		_worn.draw_hero(self, texture, rect, tint, basis)
	else:
		draw_set_transform_matrix(basis)
		draw_texture_rect(StoryArt.fine(texture), rect, false, tint)
		draw_set_transform_matrix(Transform2D.IDENTITY)
