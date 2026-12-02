extends Node
## A practice departure into the wheat field before the first campaign camp.
## The regular adventure awards every reward and runs every encounter.

const ADVENTURE := preload("res://game/flow/main.tscn")
const VisitStore := preload("res://game/flow/visit_save_store.gd")

@export_enum("knight", "mage", "archer") var profession: String = "knight"

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var role := HeroClasses.valid_id(profession)
	if not args.is_empty() and StringName(args[0]) in HeroClasses.IDS:
		role = StringName(args[0])
	var store := VisitStore.new()
	store.write_data({
		"chapter": 1, "level_index": 1, "hero_class": role,
		"tutorial_done": true, "guard_lesson_done": true,
	})
	var adventure := ADVENTURE.instantiate() as FlowMain
	adventure.save_store = store
	add_child(adventure)
	adventure.continue_game()
