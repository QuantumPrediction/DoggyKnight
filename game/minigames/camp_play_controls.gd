class_name CampPlayControls
extends RefCounted
## Event-owned held input. Clearing it prevents a backgrounded key from sticking.

var keys: Dictionary = {}
var pad_buttons: Dictionary = {}
var axis := 0.0
var mode := "keyboard" if UiKit.uses_keyboard_hints() else "touch"
const DEADZONE := 0.22
const PULL_SPEED := 220.0

func clear() -> void:
	keys.clear()
	pad_buttons.clear()
	axis = 0.0

func feed(event: InputEvent) -> bool:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		mode = "touch"
		clear()
		return false
	if event is InputEventKey:
		var key := event as InputEventKey
		var code := key.physical_keycode if key.physical_keycode != 0 else key.keycode
		if code not in [KEY_A, KEY_D, KEY_LEFT, KEY_RIGHT, KEY_SPACE, KEY_DOWN, KEY_J, KEY_K, KEY_L, KEY_1, KEY_2, KEY_3]:
			return false
		mode = "keyboard"
		if not key.echo:
			keys[code] = key.pressed
		return true
	if event is InputEventJoypadMotion:
		var motion := event as InputEventJoypadMotion
		if motion.axis != JOY_AXIS_LEFT_X:
			return false
		mode = "pad"
		axis = 0.0 if absf(motion.axis_value) < DEADZONE else signf(motion.axis_value) * (absf(motion.axis_value) - DEADZONE) / (1.0 - DEADZONE)
		return true
	if event is InputEventJoypadButton:
		var button := event as InputEventJoypadButton
		if button.button_index not in [JOY_BUTTON_A, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT]:
			return false
		mode = "pad"
		pad_buttons[button.button_index] = button.pressed
		return true
	return false

func horizontal() -> float:
	var left := bool(keys.get(KEY_A, false)) or bool(keys.get(KEY_LEFT, false)) or bool(pad_buttons.get(JOY_BUTTON_DPAD_LEFT, false))
	var right := bool(keys.get(KEY_D, false)) or bool(keys.get(KEY_RIGHT, false)) or bool(pad_buttons.get(JOY_BUTTON_DPAD_RIGHT, false))
	return float(int(right) - int(left)) if left or right else axis

func pulling() -> bool:
	return bool(keys.get(KEY_SPACE, false)) or bool(keys.get(KEY_DOWN, false)) or bool(pad_buttons.get(JOY_BUTTON_A, false))

static func wake_lane(event: InputEvent) -> int:
	if not event.is_pressed() or event.is_echo():
		return -1
	if event is InputEventKey:
		var key := event as InputEventKey
		var code := key.physical_keycode if key.physical_keycode != 0 else key.keycode
		return {KEY_J: 0, KEY_K: 1, KEY_L: 2, KEY_1: 0, KEY_2: 1, KEY_3: 2}.get(code, -1)
	if event is InputEventJoypadButton:
		return {JOY_BUTTON_DPAD_LEFT: 0, JOY_BUTTON_DPAD_DOWN: 1, JOY_BUTTON_DPAD_RIGHT: 2}.get((event as InputEventJoypadButton).button_index, -1)
	return -1
