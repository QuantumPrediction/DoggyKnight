extends CharacterBehavior
var guard_left: float = 0.0
var cooldown: float = 0.0
var counter_left: float = 0.0
var was_moving: bool = false
var blocks: int = 0

func tick(delta: float, moving: bool) -> void:
	guard_left = maxf(0.0, guard_left - delta)
	cooldown = maxf(0.0, cooldown - delta)
	counter_left = maxf(0.0, counter_left - delta)
	if was_moving and not moving and cooldown <= 0.0:
		guard_left = float(data.tuning.guard_window)
		cooldown = float(data.tuning.guard_cooldown)
	if moving:
		guard_left = 0.0
	was_moving = moving

func incoming(amount: int, origin: Vector2) -> int:
	if guard_left <= 0.0 or not origin.is_finite():
		return amount
	var direction := host.global_position.direction_to(origin)
	if direction.dot(host.facing.normalized()) < 0.25:
		return amount
	guard_left = 0.0
	counter_left = float(data.tuning.counter_window)
	blocks += 1
	paint(host.global_position + host.facing * 9.0)
	return maxi(1, roundi(amount * (1.0 - float(data.tuning.guard_reduction))))

func attack_multiplier() -> float:
	if counter_left <= 0.0:
		return 1.0
	counter_left = 0.0
	return float(data.tuning.counter_mult)

func on_ultimate() -> void:
	guard_left = float(data.tuning.guard_window)
	cooldown = 0.0
	paint(host.global_position, 48.0)

func status() -> Dictionary:
	return {"key": "UI_CHAR_COUNTER_READY" if counter_left > 0.0 else ("UI_CHAR_GUARD_ACTIVE" if guard_left > 0.0 else "UI_CHAR_GUARD_STEP"), "fraction": clampf(1.0 - cooldown / float(data.tuning.guard_cooldown), 0.0, 1.0)}
