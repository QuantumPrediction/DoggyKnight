extends "res://tools/first_minute/visibility.gd"
## Layout-only measurements in headless mode. Rendered acceptance still
## requires the original scene and real screenshots.

func _ready() -> void:
	var window := get_window()
	window.size = Vector2i(int(OS.get_environment("VW")), int(OS.get_environment("VH")))
	await get_tree().process_frame
	print("DIM ", window.size, " logical=", window.get_visible_rect().size)
	super()


func snap(_key: String) -> void:
	pass


# Recompute the legacy projection in this test only. Compare every frame,
# including frames after despawn, without claiming pixel-level coverage.
var samples := 0
var marks_checked := 0
var mismatches := 0


func observe_tactic(hud: Control, safe: Rect2) -> void:
	super(hud, safe)
	hud.call(&"_show_warnings_through_controls")
	var frame: WarningFrame = hud.get("_warning_frame")
	var screen := hud.get_viewport().get_final_transform()
	var count := 0
	samples += 1
	for mark in get_tree().get_nodes_in_group(&"combat_fx"):
		if not (mark is AttackTelegraph and mark.is_visible_in_tree()):
			continue
		var view: Transform2D = screen * mark.get_global_transform_with_canvas()
		var unit := view.x.length()
		var axis := view.basis_xform(mark.direction).normalized()
		var line: bool = mark.shape == AttackTelegraph.Shape.LINE
		var angle := cos(mark.half_angle) if mark.shape == AttackTelegraph.Shape.SECTOR else -1.0
		var center := Vector4(view.origin.x, view.origin.y, axis.x, axis.y)
		var extent := Vector4(mark.length if line else mark.radius, mark.width * 0.5 if line else 0.0,
				0.0, 2.0) * unit
		extent.z = angle
		if count >= frame.count or frame.axes[count] != center or frame.sizes[count] != extent:
			mismatches += 1
		marks_checked += 1
		count += 1
		if count == 16:
			break
	if frame.count != count:
		mismatches += 1


func _exit_tree() -> void:
	print("PROJECTION ", JSON.stringify([samples, marks_checked, mismatches]))
