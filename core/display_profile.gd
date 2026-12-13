class_name DisplayProfile
extends RefCounted
## Native Apple ProMotion (120Hz), iPad Aspect Adaptation & Thermal Frame Budget Helper.
## Zero mutation of ScreenFit viewport math or headless fixed-fps deterministic suites.

const DEFAULT_HZ: float = 60.0
const PROMOTION_HZ: float = 120.0
const TABLET_ASPECT_THRESHOLD: float = 0.62


static func detect_refresh_hz() -> float:
	if DisplayServer.get_name() == "headless":
		return DEFAULT_HZ
	var hz := DisplayServer.screen_get_refresh_rate()
	if hz <= 0.0:
		return DEFAULT_HZ
	return clampf(hz, 30.0, 240.0)


static func supports_promotion(hz: float = -1.0) -> bool:
	var measured := hz if hz > 0.0 else detect_refresh_hz()
	return measured >= 90.0


static func recommended_fps_cap(high_refresh_enabled: bool = true, hz: float = -1.0) -> int:
	if not high_refresh_enabled:
		return 60
	return 120 if supports_promotion(hz) else 60


static func is_tablet_aspect(viewport_size: Vector2) -> bool:
	var lo := minf(viewport_size.x, viewport_size.y)
	var hi := maxf(viewport_size.x, viewport_size.y)
	if hi <= 0.0:
		return false
	return (lo / hi) >= TABLET_ASPECT_THRESHOLD


static func apply_refresh_preference(controls_path: String = ControlsConfig.CONFIG_PATH) -> int:
	if DisplayServer.get_name() == "headless":
		return 0
	var cap := recommended_fps_cap(ControlsConfig.high_refresh(controls_path))
	Engine.max_fps = cap
	return cap
