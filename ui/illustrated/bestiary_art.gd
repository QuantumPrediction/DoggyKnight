class_name BestiaryArt
extends RefCounted
## The same plate supplies the combat sprites, teaching cards and rest supplies.
const PLATES: JSON = preload("res://assets/illustrated/bestiary/art.json")

static var _missile_material: ShaderMaterial

static func subject(sheet: String, id: StringName) -> Texture2D:
	var plate: Dictionary = PLATES.data[sheet]
	var index: int = plate.order.find(String(id))
	if index < 0:
		return null
	var columns := int(plate.columns)
	return StoryArt.cell("bestiary/" + sheet, index % columns, floori(float(index) / columns), columns, int(plate.rows))

static func provision(snack: bool, value: int) -> Texture2D:
	if snack:
		return subject("relics", &"treat_pouch" if value >= 5 else (&"biscuit_pair" if value >= 2 else &"biscuit"))
	return subject("relics", &"crystal_cluster" if value >= 5 else (&"twin_shards" if value >= 2 else &"shard"))

static func missile_sprite(data: ProjectileData, host: Node) -> Node2D:
	var ink := subject("ordnance", data.id)
	if ink == null:
		var frames := CombatFx.frames(data.fx, host)
		if frames == null or not frames.has_animation(&"default"):
			return null
		var legacy := AnimatedSprite2D.new()
		legacy.sprite_frames = frames
		legacy.scale = Vector2.ONE * data.visual_scale
		legacy.play(&"default")
		return legacy
	var sprite := Sprite2D.new()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.texture = ink
	if _missile_material == null:
		_missile_material = ShaderMaterial.new()
		_missile_material.shader = preload("res://ui/illustrated/missile_edge.gdshader")
	sprite.material = _missile_material
	var side := clampf(8.0 + data.hit_radius * 0.65, 11.0, 17.0)
	if data.id in [&"arrow", &"pitchfork", &"thorn", &"ice_shard", &"sword_wave", &"shadow_slash"]:
		side = 17.0 if data.id != &"sword_wave" else 21.0
	sprite.scale = Vector2.ONE * side * data.visual_scale / ink.get_width()
	return sprite
