extends Node
## An isolated field or boss visit inside the regular campaign.
## The regular adventure awards every reward and runs every encounter.

const ADVENTURE := preload("res://game/flow/main.tscn")
const VisitStore := preload("res://game/flow/visit_save_store.gd")

@export_enum("knight", "mage", "archer") var profession: String = "knight"
@export var trial: bool = false

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var destination := args[1] if args.size() > 1 else ""
	var chapter := int({"chapel": 2, "lantern": 3, "tides": 4}.get(destination, 1))
	if destination == "boss":
		chapter = int(args[2]) if args.size() > 2 and args[2] in ["3", "4", "5", "6"] else 3
	var role := HeroClasses.valid_id(profession)
	if not args.is_empty() and StringName(args[0]) in HeroClasses.IDS:
		role = StringName(args[0])
	if args.size() > 1:
		trial = args[1] == "trial"
	var store := VisitStore.new()
	var entry := {
		"chapter": chapter, "level_index": 5 if destination in ["bridge", "chapel", "boss"] else 1, "hero_class": role,
		"tutorial_done": true, "guard_lesson_done": true,
		"chapter_cleared": trial, "chapters_cleared": 1 if trial else chapter - 1,
	}
	if destination == "recruit":
		var profile := ProfileState.defaults()
		RunAccess.begin(profile, &"golden_knight", "story", 1, "guest-recruit")
		for stage in ["1-1", "1-2"]:
			JourneyProgression.award_clear(profile, "guest-recruit", stage)
		entry["profile"] = profile
		entry["level_index"] = 2
	store.write_data(entry)
	var adventure := ADVENTURE.instantiate() as FlowMain
	adventure.save_store = store
	add_child(adventure)
	if trial:
		GameState.hero_class = role
		adventure.start_endless()
		adventure.state_changed.connect(func(state: FlowMain.State) -> void:
			if state == FlowMain.State.TITLE and get_tree().current_scene == self:
				AppLifecycle.request_quit())
	else:
		adventure.continue_game()
