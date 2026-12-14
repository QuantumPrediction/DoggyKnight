extends SceneTree
## Offline diagnostic. Fixed seeds for repeatability, never a source of live odds.

const GROUPS := 10000

func _initialize() -> void:
	_measure.call_deferred()


func _measure() -> void:
	quit(2)
	var inventory = load("res://game/equipment/equipment_inventory.gd")
	var profile = load("res://game/profile/profile_state.gd")
	var forge = load("res://game/commerce/forge_exchange.gd")
	var rng := RandomNumberGenerator.new()
	var hits := 0
	var guaranteed := 0
	for i in GROUPS:
		var data := {"equipment": inventory.defaults(), "profile": profile.defaults()}
		data.equipment.gems = 400
		rng.seed = i + 1
		data.equipment.forge.rng = str(rng.state)
		for draw in 10:
			var tx: Dictionary = forge.transact(data, "forge_chest_1")
			if not tx.get("ok", false) or tx.get("pity_hits", -1) != int(draw == 9):
				printerr("Unexpected transaction at seed %d draw %d" % [i + 1, draw + 1])
				return
			if draw == 9:
				guaranteed += int(tx.epic_hits)
			else:
				hits += int(tx.epic_hits)
		if data.equipment.gems != 0 or forge.pulls_to_pity(data.equipment) != 10:
			printerr("Invalid balance or countdown at seed %d" % [i + 1])
			return
	print("FORGE_RATES ", JSON.stringify({
		"ordinary_draws": GROUPS * 9, "ordinary_epics": hits,
		"guaranteed_draws": GROUPS, "guaranteed_epics": guaranteed,
	}))
	quit(0 if guaranteed == GROUPS else 1)
