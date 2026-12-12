extends Node
## Exercise the real texture cache and the combat drawing transform, including
## the archer override (the CAST entry aliases the first meadow row).
const ActorDrawing := preload("res://ui/illustrated/actor_skin.gd")
const MOTION := {
	"knight": [3,3], "stride_knight": [4,2], "diagonal_golden_knight": [6,1],
	"vertical_knight": [4,2], "settle_knight": [2,2], "revive_golden_knight": [3,1],
	"reactions": [3,3], "bridge_knight": [4,1], "companion_guard": [4,1],
	"archer_draw": [4,3], "scarecrow_swing": [4,3], "diagonal_scarecrow": [4,1],
	"diagonal_bulldog": [4,1], "diagonal_scarecrow_archer": [4,1]
}

var rows := []

func _ready() -> void:
	for row in measure():
		print("ATLAS ", JSON.stringify(row))
	get_tree().quit()

func measure() -> Array:
	var skin := ActorDrawing.new()
	var sheets := {}
	var cast := StoryArt.CAST.keys() + ["camp_goldie", "goldie"]
	for code in cast:
		for pose in (8 if code == "goldie" else 4):
			_check(sheets, skin, code, pose, StoryArt.actor(code, pose))
	for code in MOTION:
		var grid: Array = MOTION[code]
		for pose in grid[0] * grid[1]:
			var tex := StoryArt.cell("motion/" + code, pose % grid[0], pose / grid[0], grid[0], grid[1])
			_check(sheets, skin, code, pose, tex)
	skin.free()
	return rows

func _check(sheets: Dictionary, skin: Node2D, code: String, pose: int, tex: AtlasTexture) -> void:
	var path := tex.atlas.resource_path.trim_prefix(StoryArt.ROOT).get_basename()
	if not sheets.has(path):
		sheets[path] = {"image": tex.atlas.get_image(), "regions": []}
	var sheet: Dictionary = sheets[path]
	var image: Image = sheet.image
	# Include every sampled pixel of a fractional source rectangle.
	var start := tex.region.position.floor()
	var r := Rect2i(start, tex.region.end.ceil() - start)
	assert(Rect2i(Vector2i.ZERO, image.get_size()).encloses(r))
	var overlap := 0.0
	for other: Rect2 in sheet.regions:
		overlap += other.intersection(tex.region).get_area()
	sheet.regions.append(tex.region)
	var edges := [0, 0, 0, 0]
	for x in range(r.position.x, r.end.x):
		edges[0] += int(image.get_pixel(x, r.position.y).a8 >= 128)
		edges[1] += int(image.get_pixel(x, r.end.y - 1).a8 >= 128)
	for y in range(r.position.y, r.end.y):
		edges[2] += int(image.get_pixel(r.position.x, y).a8 >= 128)
		edges[3] += int(image.get_pixel(r.end.x - 1, y).a8 >= 128)
	var rect: Rect2 = skin._paint_rect(tex, Vector2.ZERO, Vector2(64,64), -1, path.begins_with("motion/"))
	var shift: float = tex.get_meta(&"atlas_shift", 0.0)
	rows.append({"sheet": path, "actor": code, "pose": pose, "edges": edges,
			"overlap": overlap, "region": _box(tex.region), "draw": _box(rect), "shift": shift})

func _box(r: Rect2) -> Array:
	return [r.position.x, r.position.y, r.size.x, r.size.y]
