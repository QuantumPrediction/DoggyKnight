extends SceneTree
## Run once from each source tree / PCK with a fresh user directory.

const BUTTON_TEXT := {
	"scroll": "拉扯王室卷軸",
	"wake": "叫醒打瞌睡的騎士",
	"fish": "接住跳跳魚",
}

func _initialize() -> void:
	_record.call_deferred()

func _record() -> void:
	TranslationServer.set_locale("zh_TW")
	var state := root.get_node("GameState")
	var scene: PackedScene = load("res://game/camp/camp.tscn")
	var rows := []
	var errors := 0
	for chapter in range(1, 7):
		for index in [1, 3]:
			state.set("chapter", chapter)
			state.set("level_index", index)
			var camp = scene.instantiate()
			camp.story_override = load("res://core/data/dialogue_script.gd").new()
			root.add_child(camp)
			camp.finish_intro()
			var button := camp.find_child("MinigameButton", true, false) as Button
			var before := button.text
			button.pressed.emit()
			var game = camp.get_minigame()
			var id := String(game.config.minigame_id)
			game.step(game.config.countdown_sec + 0.01)
			game.step(game.config.duration_sec + 0.01)
			game.step(game.config.results_delay_sec + 0.01)
			game.step(game.config.results_min_sec + 0.01)
			game.find_child("ReturnToCamp", true, false).pressed.emit()
			var expected: String = BUTTON_TEXT[id]
			var ok := before == expected and button.text == expected and camp.get_minigame() == null and button.has_focus()
			rows.append({"chapter": chapter, "after_room": int(index) + 1, "activity": id,
				"expected": expected, "before": before, "after": button.text, "focused": button.has_focus(), "pass": ok})
			if not ok:
				errors += 1
			camp.free()
			await process_frame
	var file := FileAccess.open(OS.get_environment("CAMP_MENU_RECORD"), FileAccess.WRITE)
	file.store_line(JSON.stringify({"cases": rows, "failures": errors}, "\t", true))
	file.close()
	print("CAMP_MENU ", rows.size() - errors, "/", rows.size())
	quit(0 if errors == 0 else 1)
