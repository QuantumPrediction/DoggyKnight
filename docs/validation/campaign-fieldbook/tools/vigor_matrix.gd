extends SceneTree
## Compare the display estimate to the formal effect at full vigor, common levels
## and the safety floor. Cover every option from both authored event tables.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if OS.get_cmdline_user_args().size() != 1:
		quit(2)
		return
	TranslationServer.set_locale("zh_TW")
	var state := root.get_node(^"GameState")
	state.hero_class = &"knight"
	var notes := load("res://ui/event_choice/roadside_preview.gd") as Script
	var progress: Node = load("res://game/progression/run_progression.gd").new()
	progress.setup(load("res://game/progression/difficulty.tres"), 49)
	var rewards: Node = load("res://game/progression/run_rewards.gd").new()
	var events: Node = load("res://game/flow/level_events.gd").new()
	events.setup(progress, rewards)
	var rows: Array[Dictionary] = []
	var errors: Array[String] = []
	var projected := 0
	for path: String in ["res://data/levels/events.tres", "res://data/routes/first_chapter_events.tres"]:
		var table: Resource = load(path)
		for event: Resource in table.events:
			for index in event.options.size():
				var option: Resource = event.get_option(index)
				var effects: Dictionary = option.effects
				var shows: bool = effects.has("heal_ratio") or effects.has("vigor_keep_ratio") or effects.get("stats", {}).has("max_vigor")
				for given: Array in [[1, 10], [63, 100], [100, 100], [96, 123]]:
					state.player_stats = state.base_stats().duplicate()
					state.player_stats.max_vigor = given[1]
					state.vigor = given[0]
					state.snacks = 12
					progress.run_modifiers.clear()
					var caption := String(notes.vigor_after(notes.source_option(event, index, option.to_offer())))
					if [state.vigor, state.player_stats.max_vigor, state.snacks] != [given[0], given[1], 12]:
						errors.append("%s %d preview mutated player" % [event.id, index])
					events.apply(option)
					var actual := [int(state.vigor), int(state.player_stats.max_vigor)]
					var expected := ""
					if shows:
						projected += 1
						var full: bool = effects.has("heal_ratio") and given[0] == given[1] and not effects.get("stats", {}).has("max_vigor") and not effects.has("vigor_keep_ratio")
						expected = TranslationServer.translate("UI_FIELD_VIGOR_FULL" if full else "UI_FIELD_VIGOR_AFTER") % actual
					if caption != expected:
						errors.append("%s choice %d at %s: %s vs %s" % [event.id, index, given, caption, expected])
					rows.append({"event": str(event.id), "option": index, "input": given, "preview": caption, "actual": actual})
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	f.store_line(JSON.stringify({"cases": rows.size(), "with_vigor_caption": projected, "failures": errors, "rows": rows}))
	f.close()
	print("VIGOR_MATRIX ", rows.size(), " outcomes, ", projected, " named projections, ", errors.size(), " differences")
	events.free()
	rewards.free()
	progress.free()
	quit(0 if errors.is_empty() else 1)
