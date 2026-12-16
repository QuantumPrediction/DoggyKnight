class_name ArenaProp
extends StaticBody2D
## Tactical battlefield cover & environmental prop rendered from PR #55's
## assets/illustrated/arena_props_sheet.webp (4x2 RGBA, 256x256 cells, ground contact y=220).

const GROUP: StringName = &"arena_prop"
const SHEET_PATH := "res://assets/illustrated/arena_props_sheet.webp"
const CELL_SIZE := Vector2(256.0, 256.0)
const GROUND_CONTACT := Vector2(128.0, 204.0)
const WORLD_SCALE := 0.125
const BODY_RADIUS := 6.5
const COVER_RADIUS := 8.0
const FOUNTAIN_HEAL_RADIUS := 24.0
const FOUNTAIN_HEAL_INTERVAL := 3.5
const FOUNTAIN_HEAL_AMOUNT := 3

const PROP_SLOTS := {
	&"hay_bale": Vector2i(0, 0),
	&"moss_rune_pillar": Vector2i(1, 0),
	&"supply_crate": Vector2i(2, 0),
	&"healing_fountain": Vector2i(3, 0),
	&"royal_brazier": Vector2i(0, 1),
	&"ice_crystal_cluster": Vector2i(1, 1),
	&"pirate_barrel": Vector2i(2, 1),
	&"shadow_obelisk": Vector2i(3, 1),
}

const CHAPTER_PAIRINGS := {
	1: [&"hay_bale", &"supply_crate"],
	2: [&"moss_rune_pillar", &"royal_brazier"],
	3: [&"ice_crystal_cluster", &"healing_fountain"],
	4: [&"pirate_barrel", &"supply_crate"],
	5: [&"ice_crystal_cluster", &"royal_brazier"],
	6: [&"shadow_obelisk", &"royal_brazier"],
}

var prop_id: StringName = &"hay_bale"
var blocks_projectiles: bool = true
var _heal_timer: float = 1.2
var _sprite: Sprite2D


## boss_room:這一關是不是頭目關(第一部的頭目關是第 6 關;第二部每章 4 關,由 LevelData.is_boss 決定)。
static func layout_for(chapter: int, level_index: int, boss_room: bool = false) -> Array[Dictionary]:
	var ch := ChapterLooks.of(chapter)
	var pair: Array = CHAPTER_PAIRINGS.get(ch, [&"hay_bale", &"supply_crate"])
	var primary: StringName = pair[0]
	var secondary: StringName = pair[1]
	# Boss rooms keep a wide central corridor (>96px clear) with symmetrical flank cover.
	if level_index >= 5 or boss_room:
		return [
			{"id": primary, "position": Vector2(34.0, 152.0)},
			{"id": secondary, "position": Vector2(146.0, 152.0)},
		]
	# Mid-chapter room 3 introduces a tactical healing fountain on the right flank.
	if level_index == 2:
		return [
			{"id": primary, "position": Vector2(40.0, 166.0)},
			{"id": &"healing_fountain", "position": Vector2(140.0, 166.0)},
		]
	# Regular rooms alternate diagonal cover lanes well clear of PLAYER_START (90, 232) and spawn insets.
	if level_index % 2 == 0:
		return [
			{"id": primary, "position": Vector2(46.0, 146.0)},
			{"id": secondary, "position": Vector2(134.0, 188.0)},
		]
	return [
		{"id": secondary, "position": Vector2(44.0, 184.0)},
		{"id": primary, "position": Vector2(136.0, 144.0)},
	]


func setup(p_id: StringName, at: Vector2) -> void:
	prop_id = p_id if PROP_SLOTS.has(p_id) else &"hay_bale"
	position = at
	name = "Prop_%s" % String(prop_id)


func _ready() -> void:
	add_to_group(GROUP)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	collision_layer = Layers.ARENA
	collision_mask = 0

	var shape := CircleShape2D.new()
	shape.radius = BODY_RADIUS
	var col := CollisionShape2D.new()
	col.shape = shape
	add_child(col)

	_build_visual()
	set_physics_process(prop_id == &"healing_fountain")


func _build_visual() -> void:
	if not ResourceLoader.exists(SHEET_PATH):
		return
	var sheet := load(SHEET_PATH) as Texture2D
	if sheet == null:
		return
	var slot: Vector2i = PROP_SLOTS.get(prop_id, Vector2i.ZERO)
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(Vector2(slot) * CELL_SIZE, CELL_SIZE)
	atlas.filter_clip = true

	_sprite = Sprite2D.new()
	_sprite.texture = atlas
	_sprite.centered = false
	_sprite.offset = -GROUND_CONTACT
	_sprite.scale = Vector2.ONE * WORLD_SCALE
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(_sprite)


func _draw() -> void:
	# Soft warm ground contact shadow underneath the prop base.
	var shadow := PackedVector2Array()
	var steps := 14
	for i in steps:
		var a := TAU * float(i) / float(steps)
		shadow.append(Vector2(cos(a) * 9.5, sin(a) * 4.2 + 1.0))
	draw_colored_polygon(shadow, Color(0.08, 0.06, 0.04, 0.34))
	if prop_id == &"healing_fountain":
		draw_arc(Vector2(0, -1), FOUNTAIN_HEAL_RADIUS, 0.0, TAU, 24, Color(0.42, 0.92, 0.84, 0.22), 1.0)
		var buff_sheet := FlagshipArt.retain_for(self, FlagshipArt.BUFF_MEDALLIONS_PATH)
		if buff_sheet != null:
			draw_texture_rect_region(buff_sheet, Rect2(-5.5, -31.0, 11.0, 11.0), FlagshipArt.field_buff_region("magnet"), Color(1.0, 1.0, 1.0, 0.92))


func _physics_process(delta: float) -> void:
	if prop_id != &"healing_fountain":
		return
	_heal_timer -= delta * CombatFx.time_scale
	if _heal_timer > 0.0:
		return
	var players := get_tree().get_nodes_in_group(&"player")
	for node in players:
		var hero := node as Node2D
		if hero == null or not is_instance_valid(hero):
			continue
		if hero.global_position.distance_to(global_position) <= FOUNTAIN_HEAL_RADIUS:
			var max_v := GameState.player_stats.max_vigor if GameState.player_stats != null else 100
			if GameState.vigor > 0 and GameState.vigor < max_v:
				GameState.vigor = mini(max_v, GameState.vigor + FOUNTAIN_HEAL_AMOUNT)
				EventBus.vigor_changed.emit(GameState.vigor, max_v)
				CombatFx.ring(self, global_position, 4.0, 14.0, 0.32, Color(0.45, 0.95, 0.85, 0.7))
				_heal_timer = FOUNTAIN_HEAL_INTERVAL
				return
	_heal_timer = 0.35
