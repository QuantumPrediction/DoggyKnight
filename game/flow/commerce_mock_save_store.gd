class_name CommerceMockSaveStore
extends SaveStore
## Explicit namespace; cannot be configured to overwrite the ordinary save.
const MOCK_PATH := "user://commerce_mock_save.json"
const ACCOUNT_PATH := "user://commerce_mock_account.json"
const MONTHLY_PATH := "user://commerce_mock_monthly.cfg"
const PASS_PATH := "user://commerce_mock_pass.cfg"
const WARDROBE_PATH := "user://commerce_mock_wardrobe.cfg"

func _init() -> void:
	super(MOCK_PATH)

func write_data(data: Dictionary) -> bool:
	if path != MOCK_PATH:
		return false
	return super.write_data(data)
