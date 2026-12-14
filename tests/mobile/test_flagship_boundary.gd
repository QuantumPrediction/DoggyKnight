extends TestCase

func test_ui_never_walks_combat_warnings() -> void:
	_check_folder("res://ui")

func _check_folder(path: String) -> void:
	for child in DirAccess.get_directories_at(path):
		_check_folder(path.path_join(child))
	for file in DirAccess.get_files_at(path):
		if not file.ends_with(".gd"):
			continue
		var source := FileAccess.get_file_as_string(path.path_join(file))
		for token in ["AttackTelegraph", '"combat_fx"', '"attack_warnings"', "'combat_fx'", "'attack_warnings'"]:
			assert_false(source.contains(token), path.path_join(file) + " reads " + token)


func test_warning_frame_projects_filters_and_expires() -> void:
	var frame := WarningFrame.new()
	var holder := Node2D.new()
	holder.position = Vector2(37, 43)
	holder.rotation = PI * 0.5
	holder.scale = Vector2(2, 2)
	add_child(holder)
	var line := AttackTelegraph.make_line(Vector2.RIGHT, 15, 4)
	holder.add_child(line)
	var sector := AttackTelegraph.make_sector(11, Vector2.LEFT, PI / 3)
	holder.add_child(sector)
	holder.add_child(AttackTelegraph.make_arrival_circle(20))
	var other := SubViewport.new()
	add_child(other)
	other.add_child(AttackTelegraph.make_circle(4))
	frame.capture(get_viewport())
	assert_eq(frame.count, 3)
	var view := get_viewport().get_final_transform() * holder.get_global_transform_with_canvas()
	assert_almost_eq(frame.axes[0].x, view.origin.x)
	assert_almost_eq(frame.axes[0].y, view.origin.y)
	assert_almost_eq(frame.axes[0].z, 0)
	assert_almost_eq(frame.axes[0].w, 1)
	assert_almost_eq(frame.sizes[0].x, 15 * view.x.length())
	assert_almost_eq(frame.sizes[0].y, 2 * view.x.length())
	assert_almost_eq(frame.sizes[1].z, 0.5)
	assert_almost_eq(frame.sizes[2].z, -1)
	line.hide()
	frame.capture(get_viewport())
	assert_eq(frame.count, 2)
	for i in 20:
		holder.add_child(AttackTelegraph.make_circle(4))
	frame.capture(get_viewport())
	assert_eq(frame.count, 16)
	holder.free()
	frame.capture(get_viewport())
	assert_eq(frame.count, 0)
	other.free()


func test_captain_chase_and_idle_replace_opening_until_defeat() -> void:
	var boss := CaptainBoss.new()
	var states: Array[StringName] = []
	var listen := func(_id: StringName, intent: StringName, _remaining: float) -> void:
		states.append(intent)
	EventBus.boss_intent_changed.connect(listen)
	boss.phase = CaptainBoss.Phase.SWEEP_RECOVER
	boss._publish_intent()
	boss.phase = CaptainBoss.Phase.IDLE
	boss._publish_intent()
	boss.phase = CaptainBoss.Phase.CHASE
	boss._publish_intent()
	boss._publish_intent()
	boss._on_defeat_started()
	EventBus.boss_intent_changed.disconnect(listen)
	assert_eq(states, [&"opening", &"idle", &"chase", &""])
	boss.free()


func test_non_overlapping_sword_trails_share_the_arena_sheet() -> void:
	var layer := Node2D.new()
	add_child(layer)
	var first := SwingTrail.new()
	layer.add_child(first)
	assert_not_null(first._vfx_sheet)
	var original := weakref(first._vfx_sheet) as WeakRef
	first.free()
	assert_not_null(original.get_ref(), "The FX layer should hold the sheet between swings")
	var next := SwingTrail.new()
	layer.add_child(next)
	assert_eq(next._vfx_sheet, original.get_ref())
	layer.free()


func test_non_overlapping_technique_brushes_share_the_arena_sheet() -> void:
	const Brush := preload("res://ui/hud/technique_brush.gd")
	var layer := Node2D.new()
	add_child(layer)
	var first := TechniqueVolley.new()
	layer.add_child(first)
	var brush1: Node2D = Brush.new()
	first.add_child(brush1)
	assert_not_null(brush1.get("_vfx_sheet"))
	var original := weakref(brush1.get("_vfx_sheet")) as WeakRef
	first.free()
	assert_not_null(original.get_ref(), "The FX layer should hold the sheet between technique volleys")
	var next := TechniqueVolley.new()
	layer.add_child(next)
	var brush2: Node2D = Brush.new()
	next.add_child(brush2)
	assert_eq(brush2.get("_vfx_sheet"), original.get_ref())
	layer.free()
