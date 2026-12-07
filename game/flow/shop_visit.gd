extends Node
## Persistent mock playtest. Neither the save nor receipt journal uses the normal namespace.
func _ready() -> void:
	var store := CommerceMockSaveStore.new()
	if store.read().is_empty():
		var seed := SaveStore.defaults()
		seed.profile.journey.seen_stages = ["1-1"]
		seed.profile.commerce.starter_offer_seen = true
		seed.tutorial_done = true
		seed.guard_lesson_done = true
		if not store.write_data(seed):
			push_warning("Cannot initialize commerce mock save")
	var flow := preload("res://game/flow/main.tscn").instantiate() as FlowMain
	flow.save_store = store
	add_child(flow)
	flow._open_shop()
