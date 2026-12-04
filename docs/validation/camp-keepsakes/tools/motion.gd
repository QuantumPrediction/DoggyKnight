extends "foreground.gd"
## Genuine result transitions. Record artwork and the target's real position
## every 60 Hz frame. The first frame is state time zero.
var current_game: Node
var motion_rows: Array = []

func note_open(activity: Node) -> void:
	super(activity)
	if counts.opened == 1:
		current_game = activity
		motion_rows = []

func frames(total_frames: int) -> void:
	for frame in total_frames:
		await process_frame
		if not is_instance_valid(current_game) or int(current_game.state) != RESULTS:
			continue
		var card := current_game.get("_results_box") as Control
		if not is_instance_valid(card) or not card.is_visible_in_tree():
			continue
		var panel := card.get_global_rect()
		var shadow_depth := 2
		if edition == "control":
			# Purple backdrop is separate from its overflowing VBox on v20.
			panel = current_game.call("_results_panel_rect")
			panel.position.y += float(current_game.call("_panel_rise"))
			shadow_depth = 3
		var back := card.get_node_or_null("ReturnToCamp") as BaseButton
		var row := {
			"sec": snappedf(float(current_game.get_state_time()), 0.0001),
			"card": rect_array(panel), "card_alpha": card.modulate.a,
			"return_rect": rect_array(back.get_global_rect()) if back else null,
			"enabled": not back.disabled if back else null,
		}
		if str(current_game.config.minigame_id) == "fish":
			var dog: Dictionary = sprite_record(current_game.get("_goldie"), panel)
			var center: Vector2 = current_game.bowl_center()
			# Matches the production bowl rim / pile of staggered fish on the front layer.
			var pile := mini(int(current_game.get("_pile")), int(current_game.config.bowl_pile_max))
			var upper_edge := center.y - 2.0 if pile == 0 else center.y - 5.0 - floorf(float(pile-1)/3.0)*2.0
			row["fish"] = {
				"pile":pile, "bowl":point(center), "bowl_under_card":panel.has_point(center),
				"dog_bbox_fraction":dog.get("bounding_box_fraction"), "topmost_art_y":upper_edge,
				"gap_to_card":upper_edge-panel.end.y, "gap_including_card_shadow":upper_edge-panel.end.y-shadow_depth,
			}
		motion_rows.append(row)

func visible_controls(activity: Node) -> Array:
	var id := str(activity.config.minigame_id)
	var sheet := FileAccess.open(out.path_join("%d-%s-motion.json"%[width,id]),FileAccess.WRITE)
	sheet.store_line(JSON.stringify(motion_rows,"",true,true))
	sheet.close()
	return super(activity)
