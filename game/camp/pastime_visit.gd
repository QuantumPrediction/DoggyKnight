extends Node
## A short visit joins the same adventure flow at a real camp. Its progress
## lives only in this process, including any purchases or departures afterwards.

const ADVENTURE := preload("res://game/flow/main.tscn")
const CHAPTER := {"scroll": 1, "wake": 2, "fish": 4, "training": 1}

class VisitStore extends SaveStore:
	var session: Dictionary

	func read() -> Dictionary:
		return session.duplicate(true)

	func write_data(data: Dictionary) -> bool:
		session = SaveStore.sanitize(data)
		return true

var activity := "scroll"

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and CHAPTER.has(args[0]):
		activity = args[0]
	var chapter: int = CHAPTER.get(activity, 1)
	var store := VisitStore.new()
	store.write_data({
		"chapter": chapter, "chapters_cleared": chapter - 1, "level_index": 2,
		"snacks": 25 if activity == "training" else 0,
		"camp_pending": true, "tutorial_done": true, "guard_lesson_done": true,
	})
	var adventure := ADVENTURE.instantiate() as FlowMain
	adventure.save_store = store
	add_child(adventure)
	adventure.continue_game()
	var camp := adventure.get_camp() as Camp
	if camp.is_story_playing():
		camp.skip_story()
		if camp.is_story_playing():
			await camp.story_finished
	camp.finish_intro()
	if activity == "training":
		camp.open_training()
	else:
		camp.open_minigame()
