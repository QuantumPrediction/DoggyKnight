extends Node
## Same touch stream on rc8 and rc9. Use a fresh user directory on each run.
var casts := 0
var stick := TouchJoystick.new()
const AT := Vector2(48, 184)

func _ready() -> void:
	add_child(stick)
	ControlsConfig.set_double_tap_ult(true)
	EventBus.ultimate_requested.connect(func() -> void: casts += 1)
	for interruption in ["clean_pair", "pause", "focus", "disable", "cancel", "swipe", "out_and_back"]:
		# Each row is a new finger sequence. Clear the old tap even on the reference build.
		stick.release()
		stick._last_tap_msec = 0
		casts = 0
		tap()
		match interruption:
			"pause": stick.notification(NOTIFICATION_PAUSED)
			"focus": stick.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
			"disable":
				stick.enabled = false
				stick.enabled = true
			"cancel":
				send(true)
				send(false, AT, true)
			"swipe":
				send(true)
				send(false, AT + Vector2(12,0))
			"out_and_back":
				send(true)
				var drag := InputEventScreenDrag.new()
				drag.position = AT + Vector2(32, 0)
				stick.handle_input(drag)
				send(false)
		tap()
		print("TAP ", interruption, " ", casts)
	get_tree().quit()

func tap() -> void:
	send(true)
	send(false)

func send(down: bool, pos := AT, canceled := false) -> void:
	var e := InputEventScreenTouch.new()
	e.pressed = down
	e.canceled = canceled
	e.position = pos
	stick.handle_input(e)
