extends RefCounted
## Painted emblems shared by the campaign's road, reward, camp and regroup pages.
const SHEET := preload("res://assets/illustrated/campaign/field_emblems.webp")
const IDS: Array[StringName] = [&"victory", &"provisions", &"camp", &"recovery", &"tactics", &"crossroads"]
const CELL := 192

static func icon(id: StringName) -> Texture2D:
	var index := IDS.find(id)
	if index < 0:
		return null
	var texture := AtlasTexture.new()
	texture.atlas = SHEET
	texture.region = Rect2((index % 3) * CELL, floori(float(index) / 3) * CELL, CELL, CELL)
	texture.filter_clip = true
	return texture
