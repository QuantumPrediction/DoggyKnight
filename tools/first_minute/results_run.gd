extends "res://tools/playtest/receipt_bot.gd"
## Play once. Reopen the real result payloads in each locale and viewport.
func _on_results() -> void:
	var result := flow.get_last_result()
	var stage := String(result.level_id)
	if stage in ["1-1", "1-3"]:
		var file := FileAccess.open(folder + "/" + stage + ".bin", FileAccess.WRITE)
		file.store_var(result)
		file.close()
	if stage != "1-3":
		await super()
		return
	print("FIRST ", PlayLog.first_visit)
	get_tree().quit()
