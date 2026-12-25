extends TestCase
## Offline release boundary checks. Never write to the player's ordinary consent or save.
const PATH := "user://test_privacy_boundary.cfg"
const OTHER := "user://test_privacy_other.cfg"
const INVALID := "user://test_missing_privacy_folder/settings.cfg"

class Probe:
	extends RefCounted
	var calls := 0
	func set_consent(_granted: bool) -> void:
		calls += 1
	func log_event(_name: String, _properties: Dictionary) -> void:
		calls += 1

func after_each() -> void:
	EntitlementResolver._offline_ios_for_tests = false
	for path: String in [PATH, OTHER]:
		for file: String in [path, PlatformAnalytics._queue_for(path)]:
			if FileAccess.file_exists(file):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(file))


func test_no_mock_backend_in_offline_ios_even_for_a_playtest_snapshot() -> void:
	EntitlementResolver._offline_ios_for_tests = true
	var service := PurchaseService.new(CommerceMockSaveStore.new(), Callable(), Callable(), MockPurchaseBackend.new())
	assert_null(service.backend)
	assert_false(service.is_mock())
	assert_true(service.getOfferings().products.is_empty())
	assert_eq(service.init().reason, "unavailable")
	assert_eq((await service.purchaseProduct("gems_120")).reason, "unavailable")
	assert_eq((await service.restorePurchases()).reason, "unavailable")


func test_changed_save_cannot_receive_a_mock_restore() -> void:
	var service := PurchaseService.new(CommerceMockSaveStore.new(), Callable(), Callable())
	assert_true(service.is_mock())
	service.store = SaveStore.new("user://test_privacy_unused_save.json")
	assert_false(service.is_mock())
	assert_eq(service._reconcile({"status": "verified"}).reason, "unavailable")


func test_bad_consent_never_opts_in_or_keeps_a_stale_queue() -> void:
	var cfg := ConfigFile.new()
	for malformed: Variant in ["false", "true", 1, -1, [true]]:
		cfg.set_value("privacy", "analytics_consent", malformed)
		assert_eq(cfg.save(PATH), OK)
		assert_false(PlatformAnalytics.load_saved_consent(PATH))
	var path := PlatformAnalytics._queue_for(PATH)
	var stale := FileAccess.open(path, FileAccess.WRITE)
	stale.store_line("expired")
	stale.close()
	var analytics := PlatformAnalytics.new()
	analytics.consent_path = PATH
	add_child(analytics)
	assert_false(analytics.has_consent())
	assert_false(FileAccess.file_exists(path))
	analytics.free()


func test_disabled_provider_and_revocation_isolate_local_records() -> void:
	var probe := Probe.new()
	var analytics := PlatformAnalytics.new()
	analytics.consent_path = PATH
	add_child(analytics)
	analytics.register_provider(probe)
	analytics.log_event(&"stage_start", {"note": "private-text"})
	assert_true(analytics.recent_events().is_empty())
	assert_false("\n".join(PlatformLog.recent).contains("private-text"))
	assert_true(PlatformAnalytics.apply_consent(true, PATH))
	analytics.log_event(&"stage_complete", {"level": 1})
	assert_eq(analytics.recent_events().size(), 1)
	var path := PlatformAnalytics._queue_for(PATH)
	assert_true(FileAccess.file_exists(path))
	assert_true(PlatformAnalytics.apply_consent(false, OTHER))
	assert_true(FileAccess.file_exists(path))
	assert_true(PlatformAnalytics.apply_consent(false, PATH))
	assert_false(FileAccess.file_exists(path))
	assert_false(analytics.has_consent())
	assert_true(analytics.recent_events().is_empty())
	assert_eq(probe.calls, 0)
	analytics.free()


func test_failed_consent_save_does_not_enable_or_show_success() -> void:
	EntitlementResolver._offline_ios_for_tests = true
	var analytics := PlatformAnalytics.new()
	analytics.consent_path = INVALID
	add_child(analytics)
	var settings := PurchaseSettings.new()
	settings.consent_path = INVALID
	settings.service = PurchaseService.new(null, Callable(), Callable())
	add_child(settings)
	settings.analytics_button.pressed.emit()
	await wait_frames(2)
	assert_false(analytics.has_consent())
	assert_eq(settings._feedback.text, tr("UI_VALUE_SAVE"))
	assert_true(settings._feedback.visible)
	settings.free()
	analytics.free()


func test_policy_is_bound_to_a_public_revision_instead_of_a_moving_branch() -> void:
	var url := PurchaseSettings.policy_url()
	var prefix := "https://github.com/QuantumPrediction/DoggyKnight/blob/"
	assert_true(url.begins_with(prefix))
	var revision := url.trim_prefix(prefix).get_slice("/", 0)
	assert_eq(revision.length(), 40)
	assert_true(revision.is_valid_hex_number(false))
