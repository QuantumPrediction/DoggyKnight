extends Node2D
const ATMOSPHERE_SHADER: Shader = preload("res://ui/illustrated/arena_atmosphere.gdshader")
const CHAPTER_RAY_COLORS: Array[Color] = [
	Color(1.0, 0.90, 0.56), # Ch.1 Morning Sunlit Glade
	Color(0.96, 0.93, 0.80), # Ch.2 Royal Castle Courtyard
	Color(0.56, 0.95, 0.86), # Ch.3 Enchanted Misty Forest
	Color(0.98, 0.86, 0.62), # Ch.4 Golden Coast & Reef
	Color(0.72, 0.90, 1.00), # Ch.5 Aurora Ice & Peaks
	Color(1.0, 0.64, 0.38), # Ch.6 Twilight Avalon Dusk
]
const CHAPTER_RAY_STRENGTH: Array[float] = [0.16, 0.13, 0.17, 0.15, 0.15, 0.18]

var chapter: int = 1
var level: int = 0
var _time: float = 0.0
var _texture: AtlasTexture
var _oak: Texture2D
var _field: ArrayMesh
var _mat: ShaderMaterial
var _combat_glow: float = 0.0
var _glow_color := Color(1.0, 0.86, 0.45)

# Keep the painted canopy outdoors. Cool occlusion around the edges leaves
# the middle of the arena clear for enemy warnings and movement.
const WOODS := ["sword_stone", "wheat_field", "meadow", "farm_fence", "crow_forest",
	"bridge", "magic_garden", "misty_lake", "fairy_forest", "stone_circle", "avalon_hill"]

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_texture = StoryArt.world(chapter, level) as AtlasTexture
	if StoryArt.world_name(chapter, level) in WOODS:
		_oak = StoryArt.texture("combat/oak")
	_install_atmosphere()
	_install_weather()
	get_viewport().size_changed.connect(_build_field)
	if EventBus != null:
		if not EventBus.ultimate_used.is_connected(_on_ultimate_used):
			EventBus.ultimate_used.connect(_on_ultimate_used)
		if not EventBus.boss_appeared.is_connected(_on_boss_appeared):
			EventBus.boss_appeared.connect(_on_boss_appeared)
		if not EventBus.boss_phase_changed.is_connected(_on_boss_phase_changed):
			EventBus.boss_phase_changed.connect(_on_boss_phase_changed)
	_build_field()


func _exit_tree() -> void:
	if EventBus != null:
		if EventBus.ultimate_used.is_connected(_on_ultimate_used):
			EventBus.ultimate_used.disconnect(_on_ultimate_used)
		if EventBus.boss_appeared.is_connected(_on_boss_appeared):
			EventBus.boss_appeared.disconnect(_on_boss_appeared)
		if EventBus.boss_phase_changed.is_connected(_on_boss_phase_changed):
			EventBus.boss_phase_changed.disconnect(_on_boss_phase_changed)


func _install_atmosphere() -> void:
	var idx := clampi(ChapterLooks.of(chapter) - 1, 0, CHAPTER_RAY_COLORS.size() - 1)
	_mat = ShaderMaterial.new()
	_mat.shader = ATMOSPHERE_SHADER
	_mat.set_shader_parameter(&"ray_color", CHAPTER_RAY_COLORS[idx])
	_mat.set_shader_parameter(&"ray_strength", CHAPTER_RAY_STRENGTH[idx])
	_mat.set_shader_parameter(&"vibrance", 1.07)
	_mat.set_shader_parameter(&"glow_color", _glow_color)
	_mat.set_shader_parameter(&"combat_glow", 0.0)
	_mat.set_shader_parameter(&"reduce_motion", 1.0 if ControlsConfig.reduce_motion() else 0.0)
	material = _mat


# v1.4:每一關自己的天氣層(花瓣、光塵、霧、氣泡、雪、餘燼等)與腳步聲的地面。
func _install_weather() -> void:
	var stage := StoryArt.world_name(chapter, level)
	var weather := BiomeWeather.new()
	weather.chapter = chapter
	weather.stage = stage
	add_child(weather)
	Footsteps.set_stage(stage)


func _on_ultimate_used() -> void:
	_glow_color = Color(1.0, 0.88, 0.48)
	_combat_glow = 0.34


func _on_boss_appeared(_enemy_id: StringName) -> void:
	_glow_color = Color(0.76, 0.38, 0.96) if ChapterLooks.of(chapter) == 6 else Color(1.0, 0.56, 0.34)
	_combat_glow = 0.28


func _on_boss_phase_changed(_phase: int) -> void:
	_glow_color = Color(0.92, 0.42, 0.98) if ChapterLooks.of(chapter) == 6 else Color(1.0, 0.48, 0.28)
	_combat_glow = 0.36


# Tint the existing background vertices once, avoiding a second full-screen
# transparent layer. Expand the painting uniformly on tall displays while
# honoring true 9:16 proportions for dedicated Plan B HD arenas.
func _build_field() -> void:
	if _texture == null:
		return
	var screen := SafeArea.get_screen_size()
	var tex_aspect := _texture.region.size.y / maxf(1.0, _texture.region.size.x)
	var is_hd_single := _texture.region.size.x >= 900.0 and tex_aspect < 1.9
	var size: Vector2
	var center := SafeArea.GAME_CENTER
	if is_hd_single:
		var width := maxf(232.0, maxf(screen.x + 24.0, (screen.y + 44.0) / tex_aspect))
		size = Vector2(width, width * tex_aspect)
		center = Vector2(SafeArea.GAME_CENTER.x, SafeArea.GAME_CENTER.y - 14.0)
	else:
		var width := maxf(204.0, maxf(screen.x + 8.0, (screen.y + 12.0) * 0.5))
		size = Vector2(width, width * 2.0)
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	const STEPS := 12
	for y in STEPS + 1:
		for x in STEPS + 1:
			var uv := Vector2(x, y) / float(STEPS)
			var offset := (uv - Vector2(0.5, 0.5)) * size
			points.append(center + offset)
			uvs.append((_texture.region.position + uv * _texture.region.size) / _texture.atlas.get_size())
			var radius := (offset / (screen * 0.5)).length()
			var shade := smoothstep(0.65, 1.48, radius)
			colors.append(Color(1.04, 1.025, 0.995).lerp(Color(0.62, 0.68, 0.77), shade))
			if x > 0 and y > 0:
				var i := points.size() - 1
				var top := i - STEPS - 1
				indices.append_array(PackedInt32Array([top - 1, top, i, top - 1, i, i - 1]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	_field = ArrayMesh.new()
	_field.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if _combat_glow > 0.0:
		_combat_glow = maxf(0.0, _combat_glow - delta * 0.42)
	if _mat != null:
		_mat.set_shader_parameter(&"combat_glow", _combat_glow)
		_mat.set_shader_parameter(&"glow_color", _glow_color)
		_mat.set_shader_parameter(&"reduce_motion", 1.0 if ControlsConfig.reduce_motion() else 0.0)
	queue_redraw()

func _draw() -> void:
	if _field == null:
		return
	draw_mesh(_field, _texture.atlas)
	if _oak != null:
		var sway := 0.0 if ControlsConfig.reduce_motion() else sin(_time * 0.82) * 1.4
		draw_texture_rect(_oak, Rect2(-26, 22 + sway, 49, 73.5), false)
		draw_texture_rect(_oak, Rect2(162, 267 - sway, -42, -63), false, Color("c0d5bf"))
