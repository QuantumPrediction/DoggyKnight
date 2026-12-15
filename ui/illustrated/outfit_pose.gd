class_name OutfitPose
extends Control
## Same atlas frames, fitted gear and dye as the field, without a player or hitbox.
var hero: StringName
var outfit: String
var _gear := WornGear.new()
var _victory: bool
var _time := 0.0
var _frame := 0

func _init(id: StringName, sid: String, victory := false) -> void:
	hero = Characters.valid_id(id)
	outfit = sid
	_victory = victory
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR
	material = OutfitPaint.ink(sid)
	_gear.outfit = sid
	_gear.configure(hero, GameState.run_equipment if victory else GameState.equipment, GameState.hero_level if victory else 1)
	set_process(not victory and not ControlsConfig.reduce_flashes())


func _process(delta: float) -> void:
	_time += delta
	var frame := int(_time * 9.0) % 22
	if frame != _frame:
		_frame = frame
		queue_redraw()


func painting() -> Texture2D:
	var role := Characters.archetype(hero)
	if Characters.IDS.find(hero) >= 3:
		var pose := 0
		if _victory:
			pose = 7
		elif _frame < 16:
			pose = 1 + (_frame / 2) % 2
		elif _frame < 21:
			pose = 3 + mini(2, (_frame - 16) / 2)
		return StoryArt.character_pose(hero, pose)
	if _victory:
		return StoryArt.cell("motion/reactions", 1, HeroClasses.IDS.find(role), 3, 3)
	if _frame < 16:
		return StoryArt.hero_stride(role, _frame % 8)
	return StoryArt.motion_pose(role, [5, 5, 6, 7, 8, 0][_frame - 16])


func _draw() -> void:
	var art := painting()
	if art == null:
		return
	var dims := art.get_size()
	dims *= minf(size.x / dims.x, size.y / dims.y)
	var box := Rect2((size - dims) * 0.5, dims)
	_gear.draw_hero(self, art, box)
