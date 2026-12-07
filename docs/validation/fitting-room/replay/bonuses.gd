extends SceneTree
## Checks the actual FittingStats text saved by the native capture. Independent of
## the widget, it applies the production bonuses and item rules to the recorded
## inventory and the selected slot/rank. The two fixture populations have known
## element choices; a profile-hash mismatch is a failure before comparison.

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var src := OS.get_environment("ATELIER_CAPTURE_JSON")
	var out := OS.get_environment("ATELIER_BONUS_OUTPUT")
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(src))
	var inventory: Script = load("res://game/equipment/equipment_inventory.gd")
	var preview: Script = load("res://game/equipment/equipment_preview.gd")
	var screen: Script = load("res://ui/equipment/equipment_screen.gd")
	var rules: Resource = load("res://data/equipment/catalog.tres")
	var names: Dictionary = screen.get_script_constant_map()["SET_NAMES"]
	var set_text: Dictionary = screen.get_script_constant_map()["SET_EFFECTS"]
	var stats: Dictionary = screen.get_script_constant_map()["STAT_NAMES"]
	var cases: Array = []
	var failures: Array = []
	for row: Dictionary in data.records:
		if not row.has("expected_level") or row.group not in ["fresh","owned"]:
			continue
		var profile: Dictionary = data.profile_fixture.duplicate(true) if row.group=="owned" else inventory.call("defaults")
		var fingerprint := JSON.stringify(profile,"",true,true).sha256_text()
		var key := "/".join([row.group,row.device,row.role,row.state])
		if fingerprint != row.profile_sha256:
			# A new flow normalizes an empty profile at first title load.
			profile = inventory.call("sanitize",profile)
			fingerprint = JSON.stringify(profile,"",true,true).sha256_text()
		if fingerprint!=row.profile_sha256:
			failures.append({"key":key,"reason":"recorded profile hash differs"})
			continue
		var projected: Dictionary = preview.call("candidate",profile,row.role,row.item,row.slot,roundi(row.expected_level))
		var old: Dictionary = inventory.call("bonuses",profile,row.role)
		var new: Dictionary = inventory.call("bonuses",projected,row.role)
		var expected: Array[String] = []
		var keys: Array = old.effects.keys()
		for effect in new.effects:
			if not keys.has(effect):
				keys.append(effect)
		for effect: String in keys:
			var a := float(old.effects.get(effect,0.0))
			var b := float(new.effects.get(effect,0.0))
			if not is_equal_approx(a,b):
				expected.append(str(inventory.call("effect_text",{"effects":{effect:a}},1))+" → "+str(inventory.call("effect_text",{"effects":{effect:b}},1)))
		var before: String = old.resonance
		var after: String = new.resonance
		if before!=after:
			if before!="":
				expected.append("失去 "+str(rules.elements[before].title)+" 共鳴")
			if after!="":
				expected.append("啟動 "+str(rules.elements[after].title)+" 共鳴")
		elif after!="":
			expected.append(str(rules.elements[after].title)+" · 共鳴維持")
		for group: String in names:
			var old_count := int(old.sets.get(group,0))
			var new_count := int(new.sets.get(group,0))
			if (old_count>=2)!=(new_count>=2):
				expected.append(("啟動 " if new_count>=2 else "失去 ")+str(names[group])+"："+str(set_text[group]))
			elif new_count>0:
				expected.append("%s %d/2 · %s" % [names[group],mini(new_count,2),set_text[group] if new_count>=2 else "再一件啟動"])
		var own_effect := str(inventory.call("effect_text",inventory.call("item",row.item),roundi(row.expected_level)))
		if own_effect!="":
			expected.append("試穿本件 · "+own_effect)
		var shown: Array[String] = []
		for label: Dictionary in row.labels:
			var t: String = label.text
			if not str(label.path).begins_with("FittingStats/") or t.begins_with("基礎屬性相同"):
				continue
			var core := false
			for prefix: String in stats.values():
				if t.begins_with(prefix+"  "):
					core=true
					break
			if not core:
				shown.append(t)
		expected.sort()
		shown.sort()
		var entry := {"key":key,"source_profile_sha256":fingerprint,"selected_level":row.expected_level,"set_counts":[old.sets,new.sets],"resonance":[old.resonance,new.resonance],"total_effects":[old.effects,new.effects],"item_at_rank":own_effect,"expected":expected,"seen":shown}
		cases.append(entry)
		if expected!=shown:
			failures.append({"key":key,"reason":"visible fitting bonuses differ","expected":expected,"seen":shown})
	var f:=FileAccess.open(out,FileAccess.WRITE)
	f.store_string(JSON.stringify({"source_capture_sha256":FileAccess.get_sha256(src),"cases":cases,"failures":failures},"\t")+"\n")
	f.close()
	print("ATELIER_BONUSES records=",cases.size()," failures=",failures.size())
	quit(0 if failures.is_empty() and not cases.is_empty() else 1)

