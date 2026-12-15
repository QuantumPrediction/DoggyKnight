extends Node
## v1.4 Phase 2:戰敗畫面「戰力評估 + 對策建議」的版面檢查。
## 第 2 至 6 章 × 三種語言 × 手機(390×844)與平板(1024×1366),逐一檢查:
## 文字沒有被裁掉、按鈕文字放得下、整張面板在安全區內、戰力條與建議按鈕不必捲動就看得到。
##
## 用法(每個尺寸跑一次;桌面 OpenGL):
##   ADVISOR_OUT=/tmp/out xvfb-run -a godot --rendering-driver opengl3 --resolution 390x844 \
##       --path . res://tools/check_defeat_advisor_layout.tscn
## 結果印在 ADVISOR_LAYOUT 開頭的行;有任何問題時退出碼為 1。

const LANGS: Array[String] = ["zh_TW", "en", "ja"]
const CHAPTERS: Array[int] = [2, 3, 4, 5, 6]

var out := OS.get_environment("ADVISOR_OUT")
var _problems: PackedStringArray = []
var _checked := 0


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var size := get_window().size
	get_tree().root.size = size
	if not out.is_empty():
		DirAccess.make_dir_recursive_absolute(out)
	for i in 6:
		await get_tree().process_frame
	for lang in LANGS:
		TranslationServer.set_locale(lang)
		for chapter in CHAPTERS:
			await _check(lang, chapter, size)
	print("ADVISOR_LAYOUT ", JSON.stringify({
		"size": "%dx%d" % [size.x, size.y], "cases": _checked, "problems": _problems.size(),
	}))
	for line in _problems:
		print("ADVISOR_LAYOUT_PROBLEM ", line)
	get_tree().quit(1 if not _problems.is_empty() else 0)


func _check(lang: String, chapter: int, size: Vector2i) -> void:
	GameState.reset_run()
	GameState.chapter = chapter
	var failure := (load("res://ui/screens/failure.tscn") as PackedScene).instantiate() as Control
	add_child(failure)
	failure.call(&"setup", {
		"mode": &"story", "level_id": StringName("%d-4" % chapter), "level_name": "LEVEL_%d_4" % chapter,
		"chapter": chapter, "level_index": 3, "difficulty": &"normal",
		"time_sec": 54.0, "kills": 14, "waves_cleared": 2, "waves_total": 3,
		"can_revive": true, "revive_cost": 35,
	})
	for i in 12:
		await get_tree().process_frame
	var tag := "%s ch%d %dx%d" % [lang, chapter, size.x, size.y]
	_checked += 1
	var power := failure.get(&"_power_box") as Control
	var coach := failure.get(&"_coach_card") as Control
	var button := failure.get(&"_coach_button") as Button
	var scroll := failure.get(&"_scroll") as ScrollContainer
	var panel := failure.get(&"_panel") as Control
	if power == null or not power.is_visible_in_tree():
		_problems.append(tag + ": power diagnosis box is not shown")
	else:
		_inside(tag, "power box", power.get_global_rect(), scroll.get_global_rect())
	if coach != null and coach.is_visible_in_tree():
		_inside(tag, "coach card", coach.get_global_rect(), scroll.get_global_rect())
		_button_fits(tag, button)
	var screen := Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size)
	_inside(tag, "panel", panel.get_global_rect(), screen)
	_walk(tag, panel)
	if not out.is_empty():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(
				out.path_join("advisor_%s_ch%d_%dx%d.png" % [lang, chapter, size.x, size.y]))
	failure.queue_free()
	await get_tree().process_frame


func _inside(tag: String, what: String, rect: Rect2, bounds: Rect2) -> void:
	if not bounds.grow(0.6).encloses(rect):
		_problems.append("%s: %s %s is outside %s" % [tag, what, rect, bounds])


func _button_fits(tag: String, button: Button) -> void:
	if button == null or button.text.is_empty():
		return
	var font := button.get_theme_font(&"font")
	var points := button.get_theme_font_size(&"font_size")
	var box := button.get_theme_stylebox(&"normal")
	var room := button.size.x - (box.get_minimum_size().x if box != null else 0.0)
	var wanted := font.get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, points).x
	if wanted > room + 0.6:
		_problems.append("%s: button text \"%s\" needs %.1f px but has %.1f" % [tag, button.text, wanted, room])


func _walk(tag: String, node: Node) -> void:
	for child in node.get_children():
		var label := child as Label
		if label != null and label.is_visible_in_tree() and not label.text.is_empty():
			if label.clip_text or label.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING:
				var font := label.get_theme_font(&"font")
				var wanted := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0,
						label.get_theme_font_size(&"font_size")).x
				if label.autowrap_mode == TextServer.AUTOWRAP_OFF and wanted > label.size.x + 0.6:
					_problems.append("%s: label %s is trimmed (\"%s\")" % [tag, label.name, label.text])
			var clipper := _clipper(label)
			if clipper != null and not clipper.get_global_rect().grow(0.6).encloses(label.get_global_rect()):
				_problems.append("%s: label %s (\"%s\") is cut by %s" % [tag, label.name, label.text, clipper.name])
			if label.get_visible_line_count() < label.get_line_count():
				_problems.append("%s: label %s hides %d of %d lines" % [tag, label.name,
						label.get_line_count() - label.get_visible_line_count(), label.get_line_count()])
		var button := child as Button
		if button != null and button.is_visible_in_tree():
			_button_fits(tag, button)
		_walk(tag, child)


## 最近的一個會裁切內容的上層(捲動區本來就會裁切,不算)。
func _clipper(node: Control) -> Control:
	var parent := node.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			return null
		var control := parent as Control
		if control != null and control.clip_contents:
			return control
		parent = parent.get_parent()
	return null
