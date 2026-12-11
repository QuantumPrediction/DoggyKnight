extends Node
## A practice departure into the wheat field before the first campaign camp.
## The regular adventure awards every reward and runs every encounter.

const ADVENTURE := preload("res://game/flow/main.tscn")
const VisitStore := preload("res://game/flow/visit_save_store.gd")

@export_enum("knight", "mage", "archer") var profession: String = "knight"
@export var trial: bool = false

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var destination := args[1] if args.size() > 1 else ""
	var chapter := int({"chapel": 2, "lantern": 3, "tides": 4}.get(destination, 1))
	var role := HeroClasses.valid_id(profession)
	if not args.is_empty() and StringName(args[0]) in HeroClasses.IDS:
		role = StringName(args[0])
	if args.size() > 1:
		trial = args[1] == "trial"
	var store := VisitStore.new()
	store.write_data({
		"chapter": chapter, "level_index": 5 if destination in ["bridge", "chapel"] else 1, "hero_class": role,
		"tutorial_done": true, "guard_lesson_done": true,
		"chapter_cleared": trial, "chapters_cleared": 1 if trial else chapter - 1,
	})
	var adventure := ADVENTURE.instantiate() as FlowMain
	adventure.save_store = store
	add_child(adventure)
	if trial:
		GameState.hero_class = role
		adventure.start_endless()
		adventure.state_changed.connect(func(state: FlowMain.State) -> void:
			if state == FlowMain.State.TITLE and get_tree().current_scene == self:
				get_tree().quit())
	else:
		adventure.continue_game()
