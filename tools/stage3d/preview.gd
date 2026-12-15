extends Node3D
## 立體公仔預覽:把配方裡的公仔排成一列,各擺一個動作,存成圖。
## STAGE3D_OUT=輸出檔 STAGE3D_ONLY=代號(可省) STAGE3D_STATES=idle,run,attack STAGE3D_YAW=度

func _ready() -> void:
	var out := OS.get_environment("STAGE3D_OUT")
	var only := OS.get_environment("STAGE3D_ONLY")
	var states := (OS.get_environment("STAGE3D_STATES") if OS.get_environment("STAGE3D_STATES") != "" else "idle,run,attack,cheer").split(",")
	var yaw := deg_to_rad(float(OS.get_environment("STAGE3D_YAW")) if OS.get_environment("STAGE3D_YAW") != "" else 30.0)
	var codes: Array = []
	for key: String in Stage3D.figure_codes():
		if only == "" or key in only.split(","):
			codes.append(key)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color.html("#55718a")
	add_child(env)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	var cols := states.size()
	var rows := codes.size()
	cam.size = 1.45 * rows
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	var pitch := deg_to_rad(Stage3D.view("pitch_deg", 27.0))
	add_child(cam)
	var centre := Vector3(0, 0, 0)
	cam.position = centre + Vector3(0, sin(pitch), cos(pitch)) * 20.0
	cam.look_at(centre)
	var figures: Array[ChibiFigure] = []
	var plan: Array = []
	for r in rows:
		for c in cols:
			var figure := ChibiFigure.build(Stage3D._figures[codes[r]])
			# 排版在鏡頭平面上,避免前後互相遮住
			var screen := Vector2((c - (cols - 1) * 0.5) * 1.3, ((rows - 1) * 0.5 - r) * 1.4 - 0.45)
			figure.position = cam.global_transform.basis.x * screen.x + cam.global_transform.basis.y * screen.y
			figure.rotation.y = yaw * (1.0 if c % 2 == 0 else -1.0)
			add_child(figure)
			figures.append(figure)
			plan.append(StringName(states[c]))
	get_window().size = Vector2i(int(260 * cols), int(290 * rows))
	for step in 40:
		for i in figures.size():
			var progress := -1.0
			if plan[i] == &"attack":
				progress = 0.42
			elif plan[i] == &"run":
				progress = 0.2
			figures[i].animate(plan[i], progress, 1.0 / 30.0)
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if out != "":
		get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()
