extends "res://tools/ultimate_scene_probe.gd"
## Independent recording mode. One native frame for every physics tick; no warning masks.
var output_stream: FileAccess
var movie_count := 0
var previous_tick := -1
var stage_frames := {}


func _process(delta: float) -> void:
	if tick >= 0 and tick != previous_tick:
		_check(previous_tick + 1 == tick, "nonconsecutive movie tick")
		previous_tick = tick
		if output_stream == null:
			output_stream = FileAccess.open(out.path_join("frames.rgb"), FileAccess.WRITE)
		if output_stream == null:
			_check(false, "cannot open raw native RGB stream")
			get_tree().quit(1)
			return
		RenderingServer.force_draw(false)
		var frame := get_viewport().get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(360, 640):
			_check(false, "continuous native viewport is not 360x640")
			get_tree().quit(1)
			return
		frame.convert(Image.FORMAT_RGB8)
		output_stream.store_buffer(frame.get_data())
		if not pending.is_empty():
			stage_frames[pending] = {"frame": movie_count, "t": tick - CAST}
		movie_count += 1
		if pending == "clear":
			output_stream.close()
			_write("movie-frames.json", {"count": movie_count, "stages": stage_frames})
	super(delta)
