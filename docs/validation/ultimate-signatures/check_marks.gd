extends Node
## Isolate the field layer to measure motion independently of the moving battle.
func _ready() -> void:
	run.call_deferred()

func run() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(144, 144)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.disable_3d = true
	add_child(viewport)
	var passed := true
	for quiet in [false, true]:
		ControlsConfig.set_reduce_flashes(quiet)
		var fingerprints: Array[int] = []
		for role: StringName in [&"knight", &"mage", &"archer", &"shield_warden", &"storm_weaver", &"dawn_knight", &"lancelot_shiba", &"tristan_corgi"]:
			var mark := UltimateImprint.new()
			mark.role = role
			mark.radius = 42
			mark.side = 1
			mark._ink = UltimateArt.stroke(role)
			mark.position = Vector2(viewport.size) * 0.5
			viewport.add_child(mark)
			mark.set_process(false)
			var first := await sample(viewport, mark, 0.04)
			var second := await sample(viewport, mark, 0.26)
			var changed := 0
			for y in first.get_height():
				for x in first.get_width():
					if first.get_pixel(x, y) != second.get_pixel(x, y):
						changed += 1
			var signature := hash(first.get_data())
			passed = passed and first.get_used_rect().has_area() and not fingerprints.has(signature)
			fingerprints.append(signature)
			passed = passed and (changed == 0 if quiet else changed > 0)
			print("MARK ", JSON.stringify([str(role), quiet, changed]))
			mark.free()
	get_tree().quit(0 if passed else 2)

func sample(viewport: SubViewport, mark: UltimateImprint, phase: float) -> Image:
	mark.age = phase * mark.LIFETIME
	mark.queue_redraw()
	await RenderingServer.frame_post_draw
	return viewport.get_texture().get_image()
