extends FlowMain
## Include a completed optional encounter in the ordinary victory receipt.
func _build_result(victory: bool) -> Dictionary:
	var result := super._build_result(victory)
	var objective := FieldObjective.in_session(get_session())
	if victory and objective != null and objective.outcome != &"":
		result["field_outcome"] = objective.outcome
		result["field_loyalty"] = objective.gained
	return result
