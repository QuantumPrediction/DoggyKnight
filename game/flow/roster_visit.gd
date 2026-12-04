extends Node
## Explicit isolated browser playtest; no writes to the normal save or real ownership.
func _ready() -> void:
	var store := preload("res://game/flow/visit_save_store.gd").new()
	var profile := ProfileState.defaults()
	profile.hero_shards = 90
	profile.store = {"verified": true, "growth_fund_owned": true, "ad_free": false, "all_heroes": false, "characters": [], "verified_at": 0}
	var equipment := EquipmentInventory.defaults()
	equipment.coins = 1000
	store.write_data({"profile": profile, "equipment": equipment, "hero_class": "knight", "tutorial_done": true, "guard_lesson_done": true, "chapters_cleared": 1, "chapter_cleared": true})
	var flow := preload("res://game/flow/main.tscn").instantiate() as FlowMain
	flow.save_store = store
	add_child(flow)
	flow.show_title()
	FlowParts.call_if_present(flow.get_screen(), &"show_access_error", [tr("UI_CHAR_VISIT_NOTICE")])
