extends "probe.gd"
## Same live high-score result time and input route as the matrix. Artwork
## geometry is an upper bound on obscuration; head anchors are points, not faces.
func sprite_record(actor: AnimatedSprite2D, panel: Rect2) -> Dictionary:
	if actor==null or not actor.is_visible_in_tree(): return {}
	var tex := actor.sprite_frames.get_frame_texture(actor.animation,actor.frame)
	if tex==null: return {}
	var origin:=actor.offset-tex.get_size()*0.5 if actor.centered else actor.offset
	var used:=Rect2(Vector2.ZERO,tex.get_size())
	var image:=tex.get_image()
	if image!=null and not image.is_empty():
		if image.is_compressed():
			image.decompress()
		used=Rect2(image.get_used_rect())
	used.position+=origin
	var box:=actor.get_global_transform_with_canvas()*used
	var common:=box.intersection(panel)
	return {"alpha_bounds":rect_array(box),"card_overlap_logical_area":common.get_area(),"bounds_area":box.get_area(),"bounding_box_fraction":common.get_area()/box.get_area() if box.has_area() else null}

func visible_controls(mini: Node) -> Array:
	var arr:= super(mini)
	var id:=str(mini.config.minigame_id)
	var panel:Rect2=mini.call("_results_panel_rect")
	var measured:={}
	if id=="scroll":
		var bubble:Control=mini.get_merlin_bubble()
		var bubble_rect:Rect2=bubble.get_box()
		var with_tail:=Rect2(bubble_rect.position,bubble_rect.size+Vector2(0,5))
		measured["merlin_quote"]={"text":bubble.text,"showing":bubble.is_showing(),"box":rect_array(bubble_rect),"box_with_tail":rect_array(with_tail),"plaque_overlap":with_tail.intersection(panel).get_area(),"vertical_gap_including_tail":panel.position.y-with_tail.end.y}
		measured["merlin"]=sprite_record(mini.get_merlin(),panel)
		measured["goldie"]=sprite_record(mini.get("_goldie"),panel)
	elif id=="wake":
		var heads:=[]
		for lane in 3:
			var p:Vector2=mini.knight_head(lane)
			heads.append({"lane":lane,"nominal_anchor":point(p),"covered_by_plaque":panel.has_point(p)})
		measured["knight_anchors"]=heads
	else:
		measured["goldie"]=sprite_record(mini.get("_goldie"),panel)
		var bowl:Vector2=mini.bowl_center()
		measured["bowl"]={"point":point(bowl),"covered_by_plaque":panel.has_point(bowl)}
	var f:=FileAccess.open(out.path_join("%d-%s-foreground.json"%[width,id]),FileAccess.WRITE)
	f.store_line(JSON.stringify({"activity":id,"size":point(root.size),"seconds":mini.get_state_time(),"panel":rect_array(panel),"observed":measured},"",true,true))
	return arr
