extends SceneTree
## Cross-version, read-only fitting navigation, then confirmed real purchase/forge.
## XDG data and user:// path are unique to this probe. Equipped-mid setups are staged.
const COMMON := {"knight": "training_sword", "mage": "apprentice_staff", "archer": "ash_bow"}
const EPIC := {"knight": "sunblade", "mage": "moonstaff", "archer": "stormbow"}
const ARMOR := {"knight": "quilted_vest", "mage": "apprentice_robe", "archer": "ranger_jacket"}
const EPIC_ARMOR := {"knight": "oathplate", "mage": "starrobe", "archer": "mistcloak"}
const NAMES := {"attack_damage":"攻擊","attack_interval":"攻擊間隔","attack_range":"攻擊範圍","max_vigor":"活力","move_speed":"移速","damage_taken_mult":"承傷倍率","pickup_radius":"拾取","exp_mult":"經驗倍率"}
var out := OS.get_environment("ATELIER_PROBE_OUTPUT")
var native := DisplayServer.get_name() != "headless"
var main: Node
var state: Node
var screen: Control
var safe: Script
var inv: Script
var preview: Script
var records: Array = []
var failures: Array = []
var inputs: Array = []
var role := ""
var device := ""
var read_only_fingerprint := ""
var save_fingerprint := ""
var group := ""
var fixture: Dictionary = {}
var native_requested := OS.get_environment("ATELIER_PROBE_RENDER") == "native"

func _initialize() -> void:
	go.call_deferred()

func frames(n: int = 3) -> void:
	for i in n:
		await process_frame

func expect(condition: bool, detail: String) -> void:
	if not condition:
		failures.append({"case": group + "/" + device + "/" + role, "message": detail})
		printerr("ATELIER PROBE: ", detail)

func flush_output() -> void:
	var file := FileAccess.open(out.path_join("checkpoints.json"), FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"source":OS.get_environment("ATELIER_PROBE_REV"),"engine":Engine.get_version_info().string,"display":DisplayServer.get_name(),"rendered":native,"profile_fixture":fixture,"records":records,"inputs":inputs,"failures":failures}, "\t") + "\n")
		file.close()

func r4(rect: Rect2) -> Array:
	return [rect.position.x, rect.position.y, rect.size.x, rect.size.y]

func rpx(rect: Rect2) -> Array:
	return r4(root.get_stretch_transform() * rect)

func bounds(c: Control) -> Array:
	return rpx(c.get_global_rect())

func digest(profile: Dictionary) -> String:
	return JSON.stringify(profile,"",true,true).sha256_text()

func savehash() -> String:
	if FileAccess.file_exists(main.save_path):
		return FileAccess.get_sha256(main.save_path)
	return ""

func reset_baseline() -> void:
	read_only_fingerprint = digest(state.get("equipment"))
	save_fingerprint = savehash()

func check_read_only(tag: String) -> void:
	expect(digest(state.get("equipment")) == read_only_fingerprint, tag + " changed profile")
	expect(savehash() == save_fingerprint, tag + " changed on-disk save")

func click_button(b: Button, purpose: String) -> bool:
	await frames(2)
	if not is_instance_valid(b) or not b.is_visible_in_tree() or b.disabled:
		expect(false, "Unavailable button " + purpose)
		return false
	var body: ScrollContainer
	if is_instance_valid(screen):
		body = screen.get("_body_scroll")
	if is_instance_valid(body) and body.is_ancestor_of(b):
		body.ensure_control_visible(b)
		await frames(3)
	var rect := b.get_global_rect()
	var center := rect.get_center()
	if is_instance_valid(body) and body.is_ancestor_of(b):
		center = body.get_global_rect().intersection(rect).get_center()
	var point: Vector2 = root.get_stretch_transform() * center
	inputs.append({"group":group,"device":device,"role":role,"target":purpose,"button":b.text,"path":str(b.get_path()),"rect_px":bounds(b),"point_px":[point.x,point.y]})
	var motion := InputEventMouseMotion.new()
	motion.position = center
	motion.global_position = center
	root.push_input(motion,true)
	for down: bool in [true,false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.position = center
		ev.global_position = center
		root.push_input(ev,true)
	await frames()
	return true

func button_text(parent: Node, prefix: String) -> Button:
	for b: Button in parent.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and b.text.begins_with(prefix):
			return b
	return null

func open_item(id: String) -> bool:
	if not await click_button(screen.get("_list").find_child("Item_" + id,true,false),"item-" + id):
		return false
	expect(screen.get("_showing_details") and screen.get("selected") == id,"Item did not open: " + id)
	return screen.get("_showing_details") and screen.get("selected") == id

func tab(id: String) -> void:
	await click_button(screen.get("_tab_buttons").get(id),"tab-" + id)
	expect(screen.get("tab") == id,"Tab did not open: " + id)

func back() -> void:
	await click_button(button_text(screen,"返回"),"back")

func mode(id: String, optional: bool = false) -> bool:
	var details: Node = screen.get("_details")
	var b := details.get_node_or_null("FittingOptions/" + id) as Button
	if b == null:
		b = button_text(details,{"try":"試穿","max":"滿級","next":"下一鍛","current":"目前配裝"}.get(id,id))
	if b == null and optional:
		return false
	return await click_button(b,"view-" + id)

func stat_text(key: String, v: float) -> String:
	match key:
		"attack_damage", "max_vigor": return str(roundi(v))
		"attack_interval": return "%.3f 秒" % v
		"damage_taken_mult", "exp_mult": return "%.1f%%" % (v * 100)
		_: return "%.1f" % v

func oracle(level: int) -> Dictionary:
	var p: Dictionary = state.get("equipment")
	var projected: Dictionary = preview.call("candidate",p,role,screen.get("selected"),screen.get("_preview_slot"),level)
	var a: Resource = preview.call("stats",p,role)
	var b: Resource = preview.call("stats",projected,role)
	var expected: Dictionary = {}
	for k: String in NAMES:
		if not is_equal_approx(float(a.get(k)), float(b.get(k))):
			expected[k] = [stat_text(k,float(a.get(k))),stat_text(k,float(b.get(k)))]
	return expected

func snapshot(tag: String, level: int = 0, screenshot: bool = false) -> void:
	await frames(4)
	var body: ScrollContainer = screen.get("_body_scroll")
	var details: bool = screen.get("_showing_details")
	var area: Node = screen.get("_details") if details else screen.get("_list")
	var safe_rect: Rect2 = safe.call("get_safe_rect")
	var p: Dictionary = state.get("equipment")
	var row := {"group":group,"device":device,"role":role,"state":tag,"item":screen.get("selected"),"tab":screen.get("tab"),"mode":screen.get("_fitting_mode"),"details":details,"slot":screen.get("_preview_slot"),"window":[root.size.x,root.size.y],"safe_px":rpx(safe_rect),"scroll_px":bounds(body),"scroll_offset":body.scroll_vertical,"scroll_limit":body.get_v_scroll_bar().max_value-body.get_v_scroll_bar().page,"actions_px":bounds(screen.get("_actions")),"wallet_px":bounds(screen.get("_wallet")),"root_px":bounds(screen.get("_root")),"confirm":screen.get("_confirm").duplicate(true),"gold":p.coins,"gems":p.gems,"shards":p.shards,"owned":p.owned.duplicate(true),"equipped":p.loadouts.duplicate(true),"profile_sha256":digest(p),"save_sha256":savehash(),"figures":[],"labels":[],"controls":[]}
	expect(safe_rect.grow(0.55).encloses((screen.get("_root") as Control).get_global_rect()), "Root outside safe area " + tag)
	for obj: Control in area.find_children("*","Control",true,false):
		if not obj.is_visible_in_tree():
			continue
		var script: Script = obj.get_script()
		if script != null and script.resource_path.ends_with("/worn_gear_preview.gd"):
			var ap: Object = obj.get("_appearance")
			var tex: Texture2D = obj.get("_painting")
			var atlas_path := tex.resource_path
			var region := []
			if tex is AtlasTexture:
				atlas_path = (tex as AtlasTexture).atlas.resource_path
				region = r4((tex as AtlasTexture).region)
			row.figures.append({"name":str(obj.name),"path":str(area.get_path_to(obj)),"physical_rect":bounds(obj),"hero":str(ap.get("hero")),"armor_grade":ap.get("armor_grade"),"weapon_grade":ap.get("weapon_grade"),"armor_row":ap.get("armor_row"),"atlas":atlas_path,"pose_region":region})
		if obj is Label:
			row.labels.append({"path":str(area.get_path_to(obj)),"text":obj.text,"physical_rect":bounds(obj)})
	for b: Button in screen.find_children("*","Button",true,false):
		if b.is_visible_in_tree():
			row.controls.append({"text":b.text,"node":str(b.name),"body":body.is_ancestor_of(b),"disabled":b.disabled,"physical_rect":bounds(b)})
	if level > 0:
		row["profile_to_displayed_level"] = oracle(level)
		row["expected_level"] = level
	if screenshot and native:
		await RenderingServer.frame_post_draw
		var path := "%s_%s_%s_%s.png" % [group,device,role,tag]
		var image := root.get_texture().get_image()
		expect(image != null and image.get_size() == root.size,"Wrong capture size " + tag)
		if image != null:
			var err := image.save_png(out.path_join(path))
			expect(err == OK,"Write capture " + tag)
			row["png"] = path
			row["png_sha256"] = FileAccess.get_sha256(out.path_join(path))
	records.append(row)

func role_case() -> void:
	var buttons: Dictionary = screen.get("_class_buttons")
	await click_button(buttons.get(role),"class-" + role)
	expect(screen.get("hero") == role,"Class switch failed " + role)
	await tab("common")
	var id: String = COMMON[role]
	if not await open_item(id):
		return
	await snapshot("common_normal",1,true)
	await mode("max")
	await snapshot("common_max",5,true)
	if await mode("current",true):
		await snapshot("current_alone")
	await back()
	await tab("epic")
	if not await open_item(EPIC[role]):
		return
	await snapshot("epic_normal",1,true)
	await mode("max")
	await snapshot("epic_max",9,true)
	var scroll: ScrollContainer = screen.get("_body_scroll")
	scroll.scroll_vertical = maxi(1, roundi(scroll.get_v_scroll_bar().max_value))
	await snapshot("epic_scrolled",9)
	expect(scroll.get_v_scroll_bar().max_value <= scroll.get_v_scroll_bar().page or scroll.scroll_vertical > 0, "Scrolling did not move " + role)
	await back()
	if not await open_item(EPIC_ARMOR[role]):
		return
	await mode("max")
	await snapshot("epic_armor_max",9,true)
	check_read_only("common + epic + scroll " + role)
	await back()

func transaction_case() -> void:
	await click_button(screen.get("_class_buttons")["knight"],"transaction-class")
	await tab("common")
	await open_item("training_sword")
	var original: Dictionary = state.equipment.duplicate(true)
	var item: Dictionary = inv.call("item","training_sword")
	var cost := int(item.coins)
	var label := "%d 金幣" % cost
	await click_button(button_text(screen.get("_actions"),label),"request-purchase")
	await snapshot("requested")
	await click_button(button_text(screen.get("_actions"),"取消"),"cancel-purchase")
	await snapshot("cancelled")
	await back()
	await open_item("training_sword")
	await snapshot("reopened",1)
	check_read_only("cancel and reopen")
	await click_button(button_text(screen.get("_actions"),label),"request-purchase-again")
	await click_button(button_text(screen.get("_actions"),"確認"),"confirm-purchase")
	await snapshot("bought",1)
	expect(int(state.equipment.owned.get("training_sword",0)) == 1 and int(state.equipment.coins) == int(original.coins) - cost,"Purchase did not debit the stated price once")
	await click_button(button_text(screen.get("_actions"),"裝備至"),"equip")
	await snapshot("equipped")
	expect(state.equipment.loadouts.get("knight",{}).get("weapon","") == "training_sword","Equip failed")
	var upgrade: Dictionary = inv.call("upgrade_cost",item,1)
	await click_button(button_text(screen.get("_actions"),"鍛造"),"request-forge")
	await click_button(button_text(screen.get("_actions"),"確認"),"confirm-forge")
	await snapshot("forged_lv2")
	expect(int(state.equipment.owned.get("training_sword",0)) == 2 and int(state.equipment.coins) == int(original.coins) - cost - int(upgrade.coins),"Forge did not debit the stated price once")
	var disk: Dictionary = main.get("save_store").read()
	expect(disk.equipment == inv.call("sanitize",state.equipment),"Confirmed transactions did not persist")
	await back()

func owned_cases() -> void:
	var p: Dictionary = inv.call("defaults")
	p.owned = {"training_sword":3,"ash_bow":3,"apprentice_staff":3,"quilted_vest":5,"apprentice_robe":5,"ranger_jacket":5,"sunblade":6,"moonstaff":6,"stormbow":6,"pack_bell":2}
	p.loadouts = {"knight":{"weapon":"training_sword","armor":"quilted_vest"},"mage":{"weapon":"apprentice_staff","armor":"apprentice_robe"},"archer":{"weapon":"ash_bow","armor":"ranger_jacket"}}
	state.equipment = inv.call("sanitize",p)
	fixture = state.equipment.duplicate(true)
	expect(main.call("save_now"),"Staged owned save write failed")
	reset_baseline()
	for klass: String in COMMON:
		role = klass
		await click_button(screen.get("_class_buttons")[role],"staged-class-" + role)
		await tab("owned")
		if not await open_item(COMMON[role]):
			return
		var initial_level := 4 if screen.get("_fitting_mode") == "next" else 3
		await snapshot("equipped_common_entry",initial_level)
		await mode("try")
		await snapshot("equipped_common_mid",3,true)
		if await mode("next",true):
			await snapshot("equipped_common_next",4)
		await mode("max")
		await snapshot("equipped_common_max",5,true)
		await back()
		await tab("epic")
		if not await open_item(EPIC[role]):
			return
		await snapshot("owned_epic_mid",6,true)
		if await mode("next",true):
			await snapshot("owned_epic_next",7)
		await mode("max")
		await snapshot("owned_epic_max",9,true)
		await back()
		await tab("common")
		if not await open_item(ARMOR[role]):
			return
		await snapshot("owned_armor_cap",5,true)
		await back()
		check_read_only("staged owned previews " + role)

func open_workshop() -> void:
	var title: Node = main.call("get_screen")
	await click_button(title.get("_equipment_button"),"title-workshop")
	await frames(4)
	screen = main.get("_equipment_screen")
	expect(is_instance_valid(screen),"Real title workshop failed to open")

func go() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	print("ATELIER_PROBE_BEGIN ",DisplayServer.get_name()," ",out)
	expect(native_requested == native, "Renderer mode mismatch")
	safe = load("res://core/safe_area.gd")
	inv = load("res://game/equipment/equipment_inventory.gd")
	preview = load("res://game/equipment/equipment_preview.gd")
	state = root.get_node("GameState")
	root.size = Vector2i(360,640)
	await frames(5)
	main = load("res://game/flow/main.tscn").instantiate()
	main.save_path = "user://isolated-workshop-probe.json"
	root.add_child(main)
	await frames(32)
	expect(main.call("save_now"),"Initial save write failed")
	await open_workshop()
	if not is_instance_valid(screen):
		flush_output()
		quit(1)
		return
	for profile: String in ["fresh","owned"]:
		group = profile
		for form: String in ["native360","notched390"]:
			device = form
			safe.simulate_notch = form == "notched390"
			root.size = Vector2i(390,844) if safe.simulate_notch else Vector2i(360,640)
			await frames(7)
			screen.call("_layout")
			await frames(3)
			if group == "fresh":
				reset_baseline()
				for klass: String in COMMON:
					role = klass
					await role_case()
			else:
				await owned_cases()
			flush_output()
		if profile == "fresh":
			group = "transactions"
			role = "knight"
			await transaction_case()
			flush_output()
	safe.simulate_notch = false
	main.get("save_store").delete()
	main.queue_free()
	await frames(5)
	print("ATELIER_PROBE_DONE records=",records.size()," failures=",failures.size())
	quit(0 if failures.is_empty() else 1)

