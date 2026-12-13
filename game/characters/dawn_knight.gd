extends CharacterBehavior
var charge: int = 0
var radiance_left: float = 0.0
var beam_count: int = 0

func tick(delta: float, _moving: bool) -> void:
	radiance_left = maxf(0.0, radiance_left - delta)

func on_contact(_at: Vector2, _primary_id: int) -> void:
	if radiance_left <= 0.0:
		charge = mini(int(data.tuning.charge_hits), charge + 1)

func on_ultimate() -> void:
	if charge >= int(data.tuning.charge_hits):
		charge = 0
		radiance_left = float(data.tuning.radiance_duration)
		paint(host.global_position, 48.0)

func reach(base: float) -> float:
	return float(data.tuning.beam_range) if radiance_left > 0.0 else base

func try_attack() -> bool:
	if radiance_left <= 0.0:
		return false
	var targets := host._enemies_in_sector(float(data.tuning.beam_range), float(data.tuning.beam_width))
	var multiplier := float(data.tuning.beam_multiplier)
	if not targets.is_empty():
		multiplier *= host._consume_attack_charge()
	var damage := host.ability_base_damage(multiplier)
	host._windup_left = -1.0
	host._attack_target = null
	host._attack_cooldown = maxf(0.0, GameState.player_stats.attack_interval - host.tuning.attack_windup)
	host.swing_count += 1
	host.last_swing_hits = mini(3, targets.size())
	host.last_swing_damage = damage if not targets.is_empty() else 0
	host.sprite.play(&"attack")
	host._attack_anim_left = host.tuning.attack_anim_time
	beam_count += 1
	for target: Node2D in targets.slice(0, 3):
		host.ability_hit(target, damage, host.tuning.knockback_speed * 0.5)
		paint(target.global_position, 22.0)
	paint(host.global_position + host.facing * 24.0, 36.0)
	Sfx.play(&"magic", -5.0)
	return true

func status() -> Dictionary:
	if radiance_left > 0.0:
		return {"key": "UI_CHAR_DAWN_ACTIVE", "fraction": radiance_left / float(data.tuning.radiance_duration)}
	return {"key": "UI_CHAR_DAWN_READY" if charge >= int(data.tuning.charge_hits) else "UI_CHAR_DAWN_CHARGE", "fraction": float(charge) / float(data.tuning.charge_hits)}
