extends Node
## Start the camp as a standalone visit. The adventure flow and its save store
## are never instantiated here. Opening the full adventure boots a new session.

const CAMP := preload("res://game/camp/camp.tscn")

func _ready() -> void:
	GameState.chapter = 4
	GameState.level_index = 1
	var camp := CAMP.instantiate() as Camp
	camp.story_override = DialogueScript.new()
	add_child(camp)
	camp.finish_intro()
	camp.company_closed.connect(_finish)
	camp.open_companion()

func _finish() -> void:
	AppLifecycle.request_quit()
