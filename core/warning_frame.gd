class_name WarningFrame
extends RefCounted
## One viewport's pre-draw snapshot. Publishers supply screen-space geometry,
## never scene nodes. Keep the buffer size in sync with the HUD shader.
const GROUP := &"warning_geometry"
const LIMIT := 16

var viewport: Viewport
var screen: Transform2D
var axes := PackedVector4Array()
var sizes := PackedVector4Array()
var count := 0


func _init() -> void:
	axes.resize(LIMIT)
	sizes.resize(LIMIT)


func capture(target: Viewport) -> void:
	count = 0
	viewport = target
	screen = target.get_final_transform()
	target.get_tree().call_group(GROUP, &"contribute_warning", self)


func append(axis: Vector4, extent: Vector4) -> void:
	if count < LIMIT:
		axes[count] = axis
		sizes[count] = extent
		count += 1
