extends TestCase
## 核對手機相關的專案設定(DEV_PLAN 2、4.5、4.8)沒有被改動。


func _setting(name: String) -> Variant:
	return ProjectSettings.get_setting(name)


func test_portrait_pixel_screen() -> void:
	assert_eq(_setting("display/window/size/viewport_width"), 180)
	assert_eq(_setting("display/window/size/viewport_height"), 320)
	assert_eq(_setting("display/window/stretch/mode"), "canvas_items")
	assert_eq(_setting("display/window/stretch/aspect"), "expand")
	assert_eq(_setting("display/window/stretch/scale_mode"), "integer")
	assert_eq(_setting("display/window/handheld/orientation"), 1, "直向")
	assert_eq(_setting("rendering/textures/canvas_textures/default_texture_filter"), 0, "像素不平滑")


func test_renderer_and_mobile_export_prerequisites() -> void:
	assert_eq(_setting("rendering/renderer/rendering_method"), "gl_compatibility")
	assert_eq(_setting("rendering/renderer/rendering_method.mobile"), "gl_compatibility")
	assert_eq(_setting("rendering/textures/vram_compression/import_etc2_astc"), true, "Android 匯出需要")


func test_touch_input_and_back_key() -> void:
	assert_eq(_setting("input_devices/pointing/emulate_touch_from_mouse"), true, "桌面滑鼠等同觸控")
	assert_eq(_setting("application/config/quit_on_go_back"), false, "返回鍵不可直接退出")
	assert_true(InputMap.has_action(&"back"), "桌面用 Esc 模擬返回鍵")


func test_collision_layer_names() -> void:
	var names := ["arena", "player", "companion", "enemy", "player_attack", "enemy_attack", "pickup"]
	for i in names.size():
		assert_eq(_setting("layer_names/2d_physics/layer_%d" % (i + 1)), names[i], "圖層 %d" % (i + 1))
	assert_eq(Layers.ARENA, 1)
	assert_eq(Layers.PICKUP, 64)


func test_autoloads() -> void:
	for autoload in ["EventBus", "GameState", "AppLifecycle", "ScreenFit", "Sfx", "PlayLog", "Music"]:
		assert_true(ProjectSettings.has_setting("autoload/%s" % autoload), "Autoload %s" % autoload)
		assert_not_null(get_tree().root.get_node_or_null(autoload), "Autoload %s 已載入" % autoload)


func test_traditional_chinese_strings() -> void:
	assert_eq(TranslationServer.get_locale(), "zh_TW")
	assert_eq(tr("GAME_TITLE"), "黃金騎士")
	assert_eq(tr("UI_GAME_TITLE_EN"), "The Golden Knight")
	assert_eq(_setting("application/config/name"), tr("GAME_TITLE"))
	assert_eq(_setting("application/config/name_localized").get("en"), tr("UI_GAME_TITLE_EN"))
	assert_eq(tr("UI_WAVE") % [1, 3], "第 1/3 波", "格式字串")


func test_desktop_profiles_keep_the_existing_save_directory() -> void:
	if OS.has_feature("pc"):
		var engine_dir := "Godot" if OS.get_name() in ["Windows", "macOS"] else "godot"
		var expected := OS.get_data_dir().path_join(engine_dir).path_join("app_userdata/金毛騎士")
		assert_eq(OS.get_user_data_dir().simplify_path(), expected.simplify_path())


func test_layout_constants() -> void:
	assert_eq(Layout.ARENA_RECT.size, Vector2(11 * Layout.TILE, 14 * Layout.TILE), "11×14 格")
	assert_true(Rect2(Vector2.ZERO, SafeArea.GAME_SIZE).encloses(Layout.ARENA_RECT), "場地在遊戲區內")
	assert_true(Layout.ARENA_RECT.has_point(Layout.PLAYER_START))


func test_mobile_power_and_ios_settings() -> void:
	assert_eq(_setting("application/run/max_fps"), 60, "預設鎖 60 FPS 控電")
	assert_eq(_setting("display/window/ios/allow_high_refresh_rate"), true, "允許 iOS 120Hz ProMotion 供設定頁切換")
	assert_eq(_setting("audio/general/ios/session_category"), 0, "Ambient:靜音鍵打開時不發聲")
	assert_eq(_setting("display/window/ios/hide_status_bar"), true)
	assert_eq(_setting("display/window/ios/hide_home_indicator"), true)
	assert_eq(_setting("display/window/ios/suppress_ui_gesture"), true)


func test_boot_main_scene_splash_and_theme() -> void:
	assert_eq(_setting("application/run/main_scene"), "res://game/flow/main.tscn", "開機進入正式流程")
	assert_eq(_setting("application/boot_splash/image"), "res://assets/illustrated/title_art.png")
	assert_eq(_setting("application/boot_splash/use_filter"), true, "繪本啟動畫面平滑縮放")
	assert_eq(_setting("gui/theme/custom"), "res://ui/theme/main_theme.tres", "全域像素字主題")
	assert_true(ResourceLoader.exists("res://game/flow/main.tscn"))
	assert_true(ResourceLoader.exists("res://assets/illustrated/title_art.png"))
	assert_true(ResourceLoader.exists("res://ui/theme/main_theme.tres"))


func test_strings_csv_rows_match_header_columns() -> void:
	var file := FileAccess.open("res://i18n/strings.csv", FileAccess.READ)
	assert_not_null(file)
	var header := file.get_csv_line()
	assert_true(header.size() >= 2, "strings.csv 標題至少包含 keys 與 zh_TW")
	assert_eq(header[0], "keys")
	assert_eq(header[1], "zh_TW")
	var expected_cols := header.size()
	var line_no := 1
	while file != null and not file.eof_reached():
		var row := file.get_csv_line()
		line_no += 1
		if row.size() == 1 and row[0].is_empty():
			continue
		assert_eq(row.size(), expected_cols, "strings.csv 第 %d 行欄數應與標題(%d)一致:%s" % [line_no, expected_cols, ",".join(row)])
