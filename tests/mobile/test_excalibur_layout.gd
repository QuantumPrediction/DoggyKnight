extends TestCase
## Both actions must fit, even when the script chooses the other action.

func test_first_sword_prompt_and_success_fit_every_phone_language() -> void:
	var window := get_tree().root
	var previous_size := window.size
	var previous_notch := SafeArea.simulate_notch
	var previous_locale := TranslationServer.get_locale()
	for dimensions in [Vector2i(360, 640), Vector2i(390, 844)]:
		window.size = dimensions
		for notch: bool in [false, true]:
			SafeArea.simulate_notch = notch
			for locale: String in ["zh_TW", "ja", "en"]:
				TranslationServer.set_locale(locale)
				var prompt := ExcaliburPullOverlay.new()
				add_child(prompt)
				for complete in [false, true]:
					if complete:
						prompt.set_preview_progress(1.0)
					await wait_frames(8)
					var safe := SafeArea.get_safe_rect()
					var panel := prompt._panel.get_global_rect()
					var context := "%s %s notch=%s done=%s %s safe %s" % [locale, dimensions, notch, complete, panel, safe]
					assert_true(safe.encloses(panel), context)
					for control: Control in [prompt._title, prompt._skip_button, prompt._hint, prompt._pull_button]:
						var bounds := control.get_global_rect()
						assert_true(control.is_visible_in_tree() and bounds.has_area() and panel.encloses(bounds) and safe.encloses(bounds), str(control.name) + " " + context)
					assert_eq(prompt._title.get_line_count(), 1, "Keep the title and its punctuation together: " + context)
					assert_false(prompt._title.get_global_rect().intersects(prompt._skip_button.get_global_rect()), context)
					assert_false(prompt._hint.get_global_rect().intersects(prompt._pull_button.get_global_rect()), context)
				prompt.free()
	TranslationServer.set_locale(previous_locale)
	SafeArea.simulate_notch = previous_notch
	window.size = previous_size
	await wait_frames(2)
