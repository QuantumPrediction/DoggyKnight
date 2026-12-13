extends TestCase

func test_actual_actor_regions() -> void:
	var probe := preload("res://tools/first_minute/atlas.gd").new()
	var rows := probe.measure()
	probe.free()
	assert_true(rows.size() >= 128)
	for row in rows:
		var name_ := "%s/%s" % [row.actor, row.pose]
		assert_eq(row.overlap, 0.0, name_ + " overlap")
		assert_eq(row.edges.max(), 0, name_ + " alpha on border")
