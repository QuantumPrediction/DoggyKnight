class_name ChapterLooks
extends Resource
## 第二部(第七章起)沿用前六章哪一章的外觀(docs/requests/20261216-INT-story-arc2.md)。
##
## 前六章各有自己畫好的一套:場景色調、天氣、營地、掩體、光色、章徽。第七章起沒有新畫的圖,
## 所以「看起來像哪一章」由 data/levels/chapter_looks.tres 決定;凡是用章號去查這些外觀表的地方,
## 一律先經過 ChapterLooks.of(章號)。難度、獎勵、故事與存檔仍然用真正的章號。

const PATH: String = "res://data/levels/chapter_looks.tres"
## 有自己一套外觀的章數(第一部)。
const PAINTED: int = 6

## look_of_chapter[N - 1] = 第 N 章沿用第幾章的外觀(1 至 PAINTED)。
@export var look_of_chapter: PackedInt32Array = PackedInt32Array([1, 2, 3, 4, 5, 6])

## rooms_of_chapter[N - 1] = 第 N 章有幾關(第一部 6 關,第二部 4 關)。必須和 data/levels/chapter_<N>.tres 的
## 關數一致(tests/line_b/test_chapter_looks.gd 會核對);放在這裡是為了讓存檔、旅途紀錄等不必載入整章資料。
@export var rooms_of_chapter: PackedInt32Array = PackedInt32Array([6, 6, 6, 6, 6, 6])

## 測試用:換一份(null = 回到資料檔)。
static var override: ChapterLooks
static var _loaded: ChapterLooks


static func get_default() -> ChapterLooks:
	if override != null:
		return override
	if _loaded == null:
		_loaded = load(PATH) as ChapterLooks if ResourceLoader.exists(PATH) else ChapterLooks.new()
	return _loaded


## 第 chapter 章看起來像第幾章(1 至 PAINTED)。表裡沒有的章:第一部用自己,之後循環沿用。
static func of(chapter: int) -> int:
	if chapter < 1:
		return 1
	var table := get_default().look_of_chapter
	if chapter <= table.size():
		return clampi(table[chapter - 1], 1, PAINTED)
	return (chapter - 1) % PAINTED + 1


## 第 chapter 章有幾關。表裡沒有的章:第一部 6 關,之後 4 關。
static func rooms(chapter: int) -> int:
	var table := get_default().rooms_of_chapter
	if chapter >= 1 and chapter <= table.size():
		return maxi(1, table[chapter - 1])
	return 6 if chapter <= PAINTED else 4


## 第 1 至 chapters 章合共幾關。
static func total_rooms(chapters: int) -> int:
	var total := 0
	for chapter in range(1, chapters + 1):
		total += rooms(chapter)
	return total
