extends "probe.gd"
## Small supplementary transaction, lock and treasure checks. Uses the same
## title/main/store, virtual mouse and independent user:// profile as the captures.

func go() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	native_requested = false
	expect(not native,"Run supplemental UI checks headless")
	safe = load("res://core/safe_area.gd")
	inv = load("res://game/equipment/equipment_inventory.gd")
	preview = load("res://game/equipment/equipment_preview.gd")
	state = root.get_node("GameState")
	root.size = Vector2i(360,640)
	await frames(5)
	main = load("res://game/flow/main.tscn").instantiate()
	main.save_path = "user://isolated-workshop-edge.json"
	root.add_child(main)
	await frames(32)
	group = "edge"
	device = "native360-layout"
	role = "knight"
	expect(main.call("save_now"),"Isolated initial save failed")
	await open_workshop()
	if not is_instance_valid(screen):
		flush_output()
		quit(1)
		return
	# Players can inspect the cap before buying. Confirm must grant one real Lv.1.
	await tab("common")
	await open_item("training_sword")
	await mode("max")
	await snapshot("buying_from_cap",5)
	reset_baseline()
	await click_button(button_text(screen.get("_actions"),"140 金幣"),"ask-while-showing-cap")
	await snapshot("ask_from_cap")
	check_read_only("before confirming cap purchase")
	await click_button(button_text(screen.get("_actions"),"確認"),"confirm-from-cap")
	await snapshot("purchased_from_cap")
	expect(state.equipment.owned.get("training_sword",0)==1 and state.equipment.coins==110,"Cap view bought a phantom rank or paid the wrong price")
	expect(main.get("save_store").read().equipment==inv.call("sanitize",state.equipment),"Cap-view purchase was not persisted")
	# A coupon, debug money or external platform is never needed. This fixture
	# explicitly isolates the chapter lock from insufficient currency.
	await back()
	var p: Dictionary = state.equipment.duplicate(true)
	p.coins = 4000
	p.gems = 200
	p.shards = 0
	p.owned = {"training_sword":1,"sunblade":5,"pack_bell":2,"hearth_heart":1}
	p.loadouts = {"knight":{"weapon":"sunblade","treasure_a":"pack_bell","treasure_b":"hearth_heart"}}
	state.equipment = inv.call("sanitize",p)
	fixture = state.equipment.duplicate(true)
	expect(main.call("save_now"),"Saving staged profile failed")
	reset_baseline()
	role = "mage"
	await click_button(screen.get("_class_buttons")[role],"mage")
	await tab("epic")
	await open_item("moonstaff")
	var coins := button_text(screen.get("_actions"),"1600 金幣")
	var gems := button_text(screen.get("_actions"),"120 寶石")
	expect(coins != null and gems != null and coins.disabled and gems.disabled,"Chapter-2 item unlocked at chapter 1 despite sufficient currency")
	await snapshot("funded_chapter_lock",1)
	await back()
	role = "knight"
	await click_button(screen.get("_class_buttons")[role],"knight")
	await tab("owned")
	await open_item("sunblade")
	var forge := button_text(screen.get("_actions"),"鍛造")
	expect(forge != null and forge.disabled,"Forge omitted star-iron requirement")
	await snapshot("star_iron_required")
	await back()
	await open_item("pack_bell")
	expect(screen.get("_preview_slot")=="treasure_a","Equipped treasure did not open in slot A")
	await snapshot("treasure_equipped_a")
	await click_button(button_text(screen.get("_details"),"比較寶物二"),"compare-second-slot")
	expect(screen.get("_preview_slot")=="treasure_b","Second treasure comparison failed")
	await snapshot("treasure_compare_b")
	check_read_only("funded chapter lock, materials and treasure slot preview")
	flush_output()
	main.get("save_store").delete()
	main.queue_free()
	await frames(6)
	print("ATELIER_EDGE_DONE records=",records.size()," failures=",failures.size())
	quit(0 if failures.is_empty() else 1)

