class_name FormLight
extends RefCounted
## 角色「立體受光」的場上光(v1.4):把資料檔裡的方向、強度與每一章的光色交給角色的著色器。
## 只管畫面;不碰數值、存檔與亂數。

const TUNING: FormLightTuning = preload("res://data/levels/form_light.tres")

## 對照用:設成 true 之後進場的角色不帶受光圖(前後對比截圖與測試使用)。
static var muted: bool = false
## 測試讀回用:最近一次交給著色器的值。
static var key: Vector4 = Vector4.ZERO
static var shadow: Color = Color.WHITE
static var rim: Color = Color.WHITE


## 進入某一章的場地時呼叫;chapter 小於 1 時用預設的光色。第二部沿用 ChapterLooks 指定的那一章。
static func apply(chapter: int, tuning: FormLightTuning = TUNING) -> void:
	HdArt.form_enabled = tuning.enabled and not muted
	var at := ChapterLooks.of(chapter) - 1 if chapter >= 1 else -1
	key = Vector4(tuning.key_direction.x, tuning.key_direction.y, tuning.shade, tuning.highlight)
	shadow = tuning.chapter_shadows[at] if at >= 0 and at < tuning.chapter_shadows.size() else tuning.shadow_tint
	rim = tuning.chapter_rims[at] if at >= 0 and at < tuning.chapter_rims.size() else tuning.rim
	RenderingServer.global_shader_parameter_set(&"dk_form_key", key)
	RenderingServer.global_shader_parameter_set(&"dk_form_shadow", shadow)
	RenderingServer.global_shader_parameter_set(&"dk_form_rim", rim)
