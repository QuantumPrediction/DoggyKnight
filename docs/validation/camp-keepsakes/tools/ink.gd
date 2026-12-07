extends SceneTree
## Analytical pixel mask of the genuine result component. Toggle the grade label for
## one redraw at a fixed frame to measure painted text; the whole peak star rectangle
## is treated as opaque for a conservative clearance. Not a player-facing game frame.
var tool_out := OS.get_environment("CAMP_INK_OUT")
const safe := preload("res://core/safe_area.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name()=="headless" or not tool_out.is_absolute_path():
		push_error("Native rendering and an output file are required.")
		quit(2);return
	root.size=Vector2i(360,640)
	TranslationServer.set_locale("zh_TW")
	var anchor:=Control.new()
	root.add_child(anchor)
	anchor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ui=load("res://game/minigames/minigame_ui.gd")
	ui.apply_shared_theme(anchor)
	var card=load("res://game/minigames/camp_result_card.gd").new()
	anchor.add_child(card)
	card.position=Vector2(7,55)
	card.size=Vector2(166,card.HEIGHT)
	card.set_activity(&"wake")
	var peak_pop: Array[float] = [0.175, 0.175, 0.175]
	card.set_stars(3,peak_pop)
	var results:= []
	for grade in 4:
		card.grade_label.text=tr("UI_GRADE_%d"%grade)
		await process_frame
		await process_frame
		card.grade_label.visible=true
		RenderingServer.force_draw(false)
		var full:=root.get_texture().get_image()
		card.grade_label.visible=false
		RenderingServer.force_draw(false)
		var blank:=root.get_texture().get_image()
		card.grade_label.visible=true
		var transform:=root.get_stretch_transform()
		var deltas: Array=[]
		for star in 3:
			var ctr: Vector2=card.position+card.star_position(star)
			var peak: Rect2=transform*Rect2(ctr-Vector2(9,9),Vector2(18,18))
			var words: Rect2=transform*card.grade_label.get_global_rect()
			var bottom:=-1
			for x in range(ceili(peak.position.x),ceili(peak.end.x)):
				for y in range(floori(words.position.y)-3,ceili(words.end.y)+3):
					if full.get_pixel(x,y) != blank.get_pixel(x,y):
						bottom=maxi(bottom,y)
			deltas.append({"star":star,"peak_rectangle_top_physical":floori(peak.position.y),"lowest_text_ink_physical_row":bottom,"clear_physical_rows":floori(peak.position.y)-bottom-1 if bottom>=0 else null})
		results.append({"grade":grade,"text":card.grade_label.text,"columns_intersecting_each_peak_star":deltas})
	var f:=FileAccess.open(tool_out,FileAccess.WRITE)
	f.store_line(JSON.stringify({"method":"At 360×640, all four production grade labels on the same camp result card at the same fixed native draw. Subtract one draw with only the grade label hidden. In each star's columns count the exact ink-free rows before the entire 18×18 logical conservative pop envelope, 1 logical px farther on all sides than the final 16×16 actual star.","rows":results},"",true,true));f.close()
	print("CAMP_INK ",results)
	quit()
