class_name PracticeField
extends Control
## Art and input are local. No campaign actors, collision groups, loot or global actions.
const Round = preload("res://game/practice/hero_practice_round.gd")
const GOLD := Color("ffdd83")
const SKY := Color("92ebff")
var drill: HeroPracticeRound
var stick := TouchJoystick.new()
var _time: Label
var _heading: Label
var _cue: Label
var _tip: Label
var _pause: Button
var _center := Vector2.ZERO
var _scale := 1.0
var _top: Rect2
var _bottom: Rect2
var _hero_art: Array[Texture2D] = []
var _straw: Array[Texture2D] = []
var _burst: Texture2D
var _flash: Texture2D
var _sound_tick := -1
var _backing := panel_style()
signal paused()
signal completed()

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_heading = _label(10, Color.WHITE)
	_cue = _label(10, GOLD)
	_tip = _label(8, Color("f7f3d7"))
	_tip.text = tr("UI_DRILL_MOVE")
	_time = _label(11, GOLD)
	_pause = UiKit.button(tr("UI_DRILL_PAUSE"), &"ButtonAlt", Vector2(25, 25), true)
	_pause.add_theme_font_size_override("font_size", 8)
	_pause.pressed.connect(func() -> void: paused.emit())
	add_child(_pause)
	stick.configure(preload("res://data/player/goldie_tuning.tres"))
	add_child(stick)
	stick.set_process_input(false)
	stick.set_process_unhandled_input(false)
	for i in 4:
		_straw.append(StoryArt.actor("scarecrow", i))
	set_physics_process(false)

func _label(points: int, ink: Color) -> Label:
	var label := UiKit.label("", &"LabelLight")
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", ink)
	add_child(label)
	return label

func begin(value: HeroPracticeRound) -> void:
	drill = value
	_heading.text = Characters.display_name(drill.id)
	_hero_art.clear()
	if Round.PAIRS.has(drill.id):
		for i in 16:
			_hero_art.append(StoryArt.character_pose(drill.id, i))
		_flash = StoryArt.texture("characters/%s_ultimate" % drill.id)
	else:
		for i in 9:
			_hero_art.append(StoryArt.motion_pose(drill.base.id, i))
		_flash = StoryArt.class_light(drill.base.id, StoryArt.Light.CHARGE)
	_burst = StoryArt.class_light(drill.base.id, StoryArt.Light.IMPACT)
	_sound_tick = -1
	play(true)

func play(active: bool) -> void:
	stick.enabled = active
	stick.visible = active
	visible = active
	set_physics_process(active)
	if active:
		layout()
		refresh()
		_pause.grab_focus()

func layout() -> void:
	var safe := SafeArea.get_safe_rect().grow(-5.0)
	size = SafeArea.get_screen_size()
	_top = Rect2(safe.position, Vector2(safe.size.x, 36))
	_bottom = Rect2(Vector2(safe.position.x, safe.end.y - 44), Vector2(safe.size.x, 44))
	_center = safe.get_center() + Vector2.UP * 4.0
	_scale = minf(1.16, minf(safe.size.x / 166.0, (safe.size.y - 86) / 182.0))
	_heading.position = _top.position + Vector2(2, 1)
	_heading.size = Vector2(safe.size.x - 44, 17)
	_time.position = _top.position + Vector2(2, 17)
	_time.size = Vector2(safe.size.x - 44, 15)
	_pause.position = Vector2(safe.end.x - 39, safe.position.y + 5)
	_pause.size = Vector2(35, 26)
	_cue.position = _bottom.position + Vector2(1, 1)
	_cue.size = Vector2(safe.size.x - 2, 16)
	_tip.position = _bottom.position + Vector2(1, 26)
	_tip.size = Vector2(safe.size.x - 2, 14)
	queue_redraw()

func motion(event: InputEvent) -> bool:
	if not visible or not stick.enabled:
		return false
	if event is InputEventScreenTouch:
		if not event.pressed or event.canceled:
			if event.index != stick.get_touch_index():
				return false
			# A release in the drill must never dispatch a campaign double-tap ultimate.
			stick.release()
			return true
		if event.position.y <= _top.end.y or event.position.y >= _bottom.position.y:
			return false
		stick.handle_input(event)
		return true
	if event is InputEventScreenDrag and event.index == stick.get_touch_index():
		stick.handle_input(event)
		return true
	return false

func _physics_process(delta: float) -> void:
	var vector := stick.get_vector() if stick.is_active() else Input.get_vector("move_left", "move_right", "move_up", "move_down")
	drill.advance(delta, vector)
	refresh()
	if drill.finished():
		set_physics_process(false)
		completed.emit()

func refresh() -> void:
	_time.text = UiKit.format_time(ceili((Round.TICKS - drill.ticks) * Round.STEP))
	_cue.text = tr(drill.cue())
	_cue.add_theme_color_override("font_color", Color("ffb294") if drill.warning() and drill.in_lane() else GOLD)
	if drill.last_defence > _sound_tick and drill.defended:
		UiKit.play_sfx(&"perfect")
	elif drill.last_hit > _sound_tick:
		UiKit.play_sfx(&"crit" if not drill.links.is_empty() or drill.damage > drill.base.stats.attack_damage else &"hit")
	_sound_tick = drill.ticks
	queue_redraw()

func _image(tex: Texture2D, at: Vector2, extent: float, mirror := false, alpha := 1.0) -> void:
	var dim := tex.get_size() * extent / maxf(tex.get_width(), tex.get_height())
	# Godot flips a negative width in place. Keep the centre on the collision point.
	if mirror:
		dim.x *= -1.0
	draw_texture_rect(StoryArt.fine(tex), Rect2(at - dim.abs() * 0.5, dim), false, Color(1, 1, 1, alpha))

func _float_text(at: Vector2, copy: String, ink: Color) -> void:
	var font := _cue.get_theme_font("font")
	var width := font.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	var start := at - Vector2(width / 2, 0)
	draw_string_outline(font, start, copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 2, Color("24152c"))
	draw_string(font, start, copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, ink)

func _arc(a: Vector2, b: Vector2, color: Color) -> void:
	var d := b - a
	var side := d.orthogonal().normalized() * 3
	var points := PackedVector2Array([a, a + d * 0.3 - side, a + d * 0.54 + side, a + d * 0.7 - side, b])
	draw_polyline(points, Color(color, 0.45), 4.0, true)
	draw_polyline(points, color, 1.8, true)
	draw_polyline(points, Color.WHITE, 0.7, true)

func _hero() -> void:
	var d := drill
	var phase := d.ticks - d.last_hit
	var shield := d.ability as Round.Warden
	var raised := shield != null and shield.guard_left > 0.0
	var pose := 0
	if _hero_art.size() == 16:
		if d.moving:
			pose = 1 + (d.ticks / 8) % 2
			if absf(d.facing.y) > 0.8:
				pose += 8 if d.facing.y > 0 else 12
		elif raised:
			pose = 6
		elif d.windup > 0:
			pose = 3
		elif phase < 14:
			pose = 4 if phase < 7 else 5
	else:
		pose = (5 if d.windup > 0 else (6 + phase / 5 if phase < 15 else 0))
	var at := d.hero
	draw_circle(at, 10, Color("14252e77"))
	draw_arc(at, 11, 0, TAU, 40, GOLD, 1.0, true)
	var painting := _hero_art[pose]
	if d.moving and _hero_art.size() == 9:
		painting = StoryArt.hero_stride(d.base.id, (d.ticks / 5) % 8)
	var lunge := d.facing * maxf(0.0, 1.0 - phase / 9.0) * 5.0
	_image(painting, at + lunge + Vector2(0, -12), 39, d.facing.x < -0.1)
	if raised:
		draw_arc(at + Vector2.UP * 8, 19, d.facing.angle() - 1.15, d.facing.angle() + 1.15, 30, SKY, 2.6, true)
	if d.id == &"storm_weaver" and d.meter() >= 1.0:
		draw_arc(at + Vector2.UP * 11, 18 + sin(d.ticks * 0.18), 0, TAU, 44, SKY, 1.4, true)
	var since := d.ticks - d.last_defence
	if since < 30:
		if d.defended:
			_image(_flash, at + Vector2.UP * 12, 37, false, 0.36 * (1.0 - since / 30.0))
		# Outgoing damage floats above the dummies. Incoming damage stays in its own
		# band below them, even when the player is standing on the target.
		var position_y := clampf(at.y + 28.0 - since * 0.2, 30.0, 84.0)
		_float_text(Vector2(at.x, position_y), "-%d" % d.last_received, SKY if d.defended else Color("ffd4b9"))

func _draw() -> void:
	if drill == null or not visible:
		return
	var d := drill
	draw_set_transform(_center, 0, Vector2.ONE * _scale)
	if d.warning():
		var start: Vector2 = Round.TARGETS[0]
		var offset := d.lane.orthogonal() * Round.LANE
		var end := start + d.lane * 120
		draw_colored_polygon(PackedVector2Array([start - offset, start + offset, end + offset, end - offset]), Color("a31a1c55"))
		for side in [-1, 1]:
			draw_line(start + offset * side, end + offset * side, Color("e55037"), 1.0, true)
		draw_line(start, start + d.lane * 120 * (1.0 - float(d.until_hit) / Round.WARNING), Color("ffb64c"), 1.5, true)
	var phase := d.ticks - d.last_hit
	for i in [3, 1, 2, 0]:
		var foot: Vector2 = Round.TARGETS[i]
		draw_circle(foot, 8.0, Color("48322d66"))
		var hurt: bool = phase < 11 and (d.main_target == i or i in d.links)
		var at := foot + Vector2(0, -10)
		if hurt:
			at += d.hero.direction_to(foot) * 3.0 * sin(PI * phase / 11)
		var tex := _straw[2 if hurt else 0]
		if i == 0 and d.warning():
			tex = StoryArt.scarecrow_swing(d.lane, 0 if d.until_hit > 20 else 1)
		_image(tex, at, 32, foot.x > 0)
	_hero()
	if phase < 18:
		var point: Vector2 = Round.TARGETS[d.main_target] + Vector2.UP * 10
		if phase < 10:
			if d.base.id == &"mage":
				draw_line(d.hero + Vector2.UP * 10, point, Color("ffefa4"), 1.4, true)
			_image(_burst, point, 30, false, 0.85)
			var origin := point
			for idx in d.links:
				var next: Vector2 = Round.TARGETS[idx] + Vector2.UP * 10
				_arc(origin, next, SKY if d.id == &"storm_weaver" else GOLD)
				origin = next
		_float_text(point + Vector2(0, -10 - phase * 0.6), str(d.damage), GOLD)
	draw_set_transform(Vector2.ZERO)
	for rect in [_top, _bottom]:
		draw_style_box(_backing, rect)
	var track := Rect2(_bottom.position + Vector2(12, 19), Vector2(_bottom.size.x - 24, 4))
	draw_rect(track, Color("09191c"))
	track.size.x *= d.meter()
	draw_rect(track, SKY if d.base.id == &"mage" else GOLD)

static func panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("102c2afa")
	style.border_color = Color("d2a45c")
	style.set_corner_radius_all(6)
	style.set_border_width_all(1)
	return style
