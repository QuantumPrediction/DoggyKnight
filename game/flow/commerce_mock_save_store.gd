class_name CommerceMockSaveStore
extends SaveStore
## Explicit namespace; cannot be configured to overwrite the ordinary save.
const MOCK_PATH := "user://commerce_mock_save.json"
const ACCOUNT_PATH := "user://commerce_mock_account.json"
func _init() -> void:
	super(MOCK_PATH)

func write_data(data: Dictionary) -> bool:
	if path != MOCK_PATH:
		return false
	return super.write_data(data)
