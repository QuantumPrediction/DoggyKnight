class_name UltimateArt
extends RefCounted
## Resolve each equipped hero to their painted title, caster seal and field mark.
const FOIL: Array[Color] = [Color("ffdf90"), Color("d7daff"), Color("c8f3cf")]
const ENAMEL: Array[Color] = [Color("48341c"), Color("252943"), Color("163a31")]

static func active_role() -> StringName:
	var breed := RoundTableHeroes.active_hero()
	if breed != &"":
		return breed
	var character := GameState.current_character()
	return character if Characters.IDS.find(character) >= 3 else GameState.hero_class

static func archetype(role: StringName) -> StringName:
	return RoundTableHeroes.archetype(role) if RoundTableHeroes.known(role) else Characters.archetype(role)

## 大招特寫要用哪一張畫:角色自己的圖鑑畫;沒有的話用所屬職業的。優先用高清版。
static func cutin_id(role: StringName) -> String:
	var id := String(role)
	if id.is_empty() or not ResourceLoader.exists("res://assets/illustrated/class_codex/%s.webp" % id):
		id = String(archetype(role))
	return id

static func cutin(role: StringName) -> Texture2D:
	var id := cutin_id(role)
	var sharp := HdArt.cutin(id)
	return sharp if sharp != null else StoryArt.texture("class_codex/%s" % id)

## 擁有人日後提供的大招短片(Ogg Theora)。沒有檔案時傳回 null,特寫改用畫作。
static func cutin_clip(role: StringName) -> VideoStream:
	var path := "res://assets/cinematics/ultimate_%s.ogv" % cutin_id(role)
	return load(path) as VideoStream if ResourceLoader.exists(path) else null

static func index(role: StringName) -> int:
	return HeroClasses.IDS.find(archetype(role))

static func folio(role: StringName) -> Texture2D:
	if Characters.IDS.find(role) >= 3:
		return StoryArt.texture("class_codex/%s" % role)
	return StoryArt.cell("ultimates/folios", 0, index(role), 1, 3)

static func seal(role: StringName) -> Texture2D:
	if RoundTableHeroes.known(role):
		return StoryArt.cell("ultimates/round_table", RoundTableHeroes.HERO_IDS.find(role), 0, 2, 2)
	if Characters.IDS.find(Characters.valid_id(role)) >= 3:
		return StoryArt.texture("characters/%s_ultimate" % role)
	return StoryArt.cell("ultimates/relics", index(role), 0, 3, 2)

static func stroke(role: StringName) -> Texture2D:
	if RoundTableHeroes.known(role):
		return StoryArt.cell("ultimates/round_table", RoundTableHeroes.HERO_IDS.find(role), 1, 2, 2)
	if Characters.IDS.find(Characters.valid_id(role)) >= 3:
		return StoryArt.texture("characters/%s_ultimate" % role)
	return StoryArt.cell("ultimates/relics", index(role), 1, 3, 2)
