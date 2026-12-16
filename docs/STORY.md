# 《金毛騎士》故事設定與對白(第一章「石中劍」、第二章「圓桌騎士」、第三章「湖中仙女」、第四章「沉沒之國」、第五章「紅龍與白龍」、第六章「卡姆蘭之戰」)

版本:v2.3,2026-11-16,整合工作階段撰寫。擁有人要求「故事要夠豐富、好玩」。

本文件是故事的唯一依據:角色設定(C 線畫頭像與插畫)、對白腳本(B 線轉成 `data/story/*.tres`,D 線在營地播放)。對白文字全部在 `i18n/story.csv`,鍵名與下表一致。改對白只改 `i18n/story.csv`;改次序或說話者要同時改本文件與 `data/story/`。

## 1. 基調

- 亞瑟王傳說(公有領域)的狗狗版:可愛、溫暖、帶點傻氣的幽默,但主線認真。
- 對白短:每句不超過 26 個中文字,手機上一頁就讀完;每段 2 至 7 句,隨時可以跳過。
- 狗不會受傷:任何畫面都不可以有血或受傷;黑騎士是「空盔甲」,倒下時散成碎片。
- **原創設計**:不要模仿任何電影或動畫版本的亞瑟王、梅林或石中劍(例如不要讓梅林有貓頭鷹助手、不要用「此路不通」之類的著名台詞)。

## 2. 世界

狗狗的王國「卡美洛」失去了國王。城外山丘上出現了插在石頭裡的寶劍:「拔出此劍者,即為卡美洛之王。」驕傲的騎士都拔不出來,卻被一隻追樹枝的金毛尋回犬當成樹枝拔了出來。狐狸女巫摩根娜想奪取王國,用魔法操縱稻草人、烏鴉和空盔甲阻止金毛前往卡美洛城。

## 3. 角色(C 線畫頭像 48×48;B、D 線用 speaker 代號)

| speaker 代號 | 名字(名牌) | 設定 | 頭像表情 |
| --- | --- | --- | --- |
| `goldie` | 金毛 | 主角。農家的金毛尋回犬,奶油金色、垂耳、大眼睛、紅披風、英式長劍。純真、樂觀、最愛撿樹枝;認真起來很可靠。 | `normal`、`happy`、`surprised`、`serious`、`tired` |
| `bulldog` | 貝德維爾 | 英國鬥牛犬騎士,圓盾上有藍色十字。金毛的兒時玩伴,忠心、嘴硬心軟、愛吃香腸。 | `normal`、`happy`、`serious` |
| `merlin` | 梅林 | 年邁的西施犬魔法師:長長的白毛像鬍子,藍色星星法師帽與長袍,小圓眼鏡,手杖頂端有發光的星星。有點健忘、愛自誇,但很有智慧。 | `normal`、`surprised`、`proud`、`worried` |
| `black_knight` | 黑騎士 | 守橋的巨大黑盔甲,面罩縫隙發紫光。說話低沉、簡短。其實裡面是空的。 | `normal` |
| `morgana` | 神秘的聲音 | 狐狸女巫摩根娜。第一章只以**紫色剪影**出現:狐狸耳朵、發光的眼睛、新月法杖。優雅、狡猾。 | `smirk` |
| `scarecrow_captain` | 稻草人隊長 | 戴隊長帽、插著紫色羽毛的大稻草人,拿乾草叉。說話帶「沙沙」聲。 | `angry` |
| `crow` | 烏鴉 | 摩根娜的探子,小而吵。 | `normal` |
| `narrator` | (不顯示名牌) | 旁白,只用在繪本頁。 | (沒有頭像) |

## 4. 繪本插畫(C 線,`assets/story/<id>.png`,160×120)

| id | 畫面 |
| --- | --- |
| `prologue_1` | 夜色中的卡美洛城,王座空著,王冠放在絨布枕上 |
| `prologue_2` | 晨光中山丘上的大石頭,寶劍插在上面發出微光 |
| `prologue_3` | 各種驕傲的狗狗騎士排隊拔劍,一個個拔得滿頭大汗 |
| `prologue_4` | 一根樹枝劃過天空,遠處一隻金毛興奮地追過來 |
| `ending_1` | 石橋上散落的黑盔甲,一縷紫色魔法火光從頭盔飄走 |
| `ending_2` | 月光下城牆上的狐狸剪影,紫色眼睛發光 |
| `ending_3` | 卡美洛城門打開,狗狗們揮旗歡呼,金毛與貝德維爾、梅林站在前面 |
| `teaser_1` | 圓桌與一圈空椅子,桌上放著石中劍(第二章「圓桌騎士」預告) |

## 5. 對白腳本

格式:`鍵 | speaker | 表情 | 插畫`(插畫空白 = 不換插畫;旁白一定有插畫)。文字見 `i18n/story.csv`。

### `prologue`:開場繪本(新遊戲時,1-1 之前)

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_PROLOGUE_01 | narrator | | prologue_1 |
| STORY_PROLOGUE_02 | narrator | | prologue_2 |
| STORY_PROLOGUE_03 | narrator | | prologue_2 |
| STORY_PROLOGUE_04 | narrator | | prologue_3 |
| STORY_PROLOGUE_05 | narrator | | prologue_4 |
| STORY_PROLOGUE_06 | narrator | | prologue_4 |

### `l1_before`:1-1 開打前

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_L1_BEFORE_01 | goldie | happy |
| STORY_L1_BEFORE_02 | merlin | surprised |
| STORY_L1_BEFORE_03 | merlin | proud |
| STORY_L1_BEFORE_04 | goldie | surprised |
| STORY_L1_BEFORE_05 | merlin | worried |
| STORY_L1_BEFORE_06 | merlin | normal |

### `l1_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_L1_AFTER_01 | merlin | normal |
| STORY_L1_AFTER_02 | goldie | normal |
| STORY_L1_AFTER_03 | merlin | proud |
| STORY_L1_AFTER_04 | goldie | happy |
| STORY_L1_AFTER_05 | merlin | worried |

### `l2_before`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_L2_BEFORE_01 | goldie | happy |
| STORY_L2_BEFORE_02 | merlin | worried |
| STORY_L2_BEFORE_03 | crow | normal |
| STORY_L2_BEFORE_04 | merlin | normal |

### `l2_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_L2_AFTER_01 | goldie | tired |
| STORY_L2_AFTER_02 | merlin | normal |

### `camp1`:第一次營地(D 線,進營地時播放一次)

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_CAMP1_01 | merlin | proud |
| STORY_CAMP1_02 | merlin | proud |
| STORY_CAMP1_03 | merlin | normal |
| STORY_CAMP1_04 | goldie | surprised |
| STORY_CAMP1_05 | merlin | normal |

### `l3_before`:貝德維爾登場

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_L3_BEFORE_01 | bulldog | serious |
| STORY_L3_BEFORE_02 | goldie | happy |
| STORY_L3_BEFORE_03 | merlin | surprised |
| STORY_L3_BEFORE_04 | goldie | happy |
| STORY_L3_BEFORE_05 | bulldog | serious |
| STORY_L3_BEFORE_06 | merlin | normal |

### `l3_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_L3_AFTER_01 | bulldog | normal |
| STORY_L3_AFTER_02 | merlin | worried |

### `l4_before`:稻草人隊長

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_L4_BEFORE_01 | bulldog | serious |
| STORY_L4_BEFORE_02 | scarecrow_captain | angry |
| STORY_L4_BEFORE_03 | goldie | serious |
| STORY_L4_BEFORE_04 | bulldog | happy |

### `l4_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_L4_AFTER_01 | merlin | worried |
| STORY_L4_AFTER_02 | bulldog | serious |
| STORY_L4_AFTER_03 | merlin | normal |

### `camp2`:第二次營地

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_CAMP2_01 | bulldog | normal |
| STORY_CAMP2_02 | goldie | normal |
| STORY_CAMP2_03 | bulldog | happy |
| STORY_CAMP2_04 | merlin | proud |

### `l5_before`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_L5_BEFORE_01 | merlin | normal |
| STORY_L5_BEFORE_02 | crow | normal |
| STORY_L5_BEFORE_04 | crow | normal |
| STORY_L5_BEFORE_03 | bulldog | serious |

### `l5_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_L5_AFTER_01 | goldie | surprised |
| STORY_L5_AFTER_02 | merlin | worried |

### `l6_before`:黑騎士

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_L6_BEFORE_01 | black_knight | normal |
| STORY_L6_BEFORE_02 | black_knight | normal |
| STORY_L6_BEFORE_03 | bulldog | serious |
| STORY_L6_BEFORE_04 | goldie | serious |

### `l6_after`:結局

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_L6_AFTER_01 | narrator | | ending_1 |
| STORY_L6_AFTER_02 | merlin | worried | |
| STORY_L6_AFTER_03 | morgana | smirk | ending_2 |
| STORY_L6_AFTER_04 | morgana | smirk | |
| STORY_L6_AFTER_05 | narrator | | ending_3 |
| STORY_L6_AFTER_06 | merlin | proud | |
| STORY_L6_AFTER_07 | goldie | happy | |

### `teaser`:第二章預告（第一章結算之後）

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_TEASER_01 | narrator | | teaser_1 |

## 6. 失敗提示(C 線的失敗畫面隨機顯示一句)

`STORY_TIP_01` 至 `STORY_TIP_08`,由梅林說(失敗畫面可以放梅林的小頭像)。

## 7. 營地裡的梅林(D 線)

點營地裡的梅林會說一句:`CAMP_MERLIN_01` 至 `CAMP_MERLIN_06`(D 線在 `i18n/strings.csv` 撰寫,語氣同上)。

## 8. 播放規則(B 線、D 線)

- 新遊戲:`prologue` → 1-1 場地出現 → `l1_before` → 關卡標題卡 → 第一波。
- 每關:場地出現(轉場露出)→ `story_before`(若有)→ 標題卡 → 波次;過關慶祝 → `story_after`(若有)→ 結算。
- **重試同一關時不再播放** `story_before`。從存檔「繼續冒險」時播放該關的 `story_before`。
- 營地:第一次進入營地播 `camp1`,第二次播 `camp2`(每次營地只播一次)。
- 1-6 過關:慶祝 → `l6_after`(結局,含插畫)→ 結算(第一章完)→ `teaser` → 第二章序幕。章末可選「回標題」，下次從「繼續冒險」接上。
- 每段對白都可以點「略過」;已看過的段落記在 `GameState.story_seen`(存檔),但再玩一次時仍然播放(玩家可以略過)。

---

# 第二章「圓桌騎士」與第三章「湖中仙女」(v2.6)

版本:v2.6,2026-11-17,整合工作階段撰寫。擁有人要求「至少 3 章」。基調、對白長度、「狗不會受傷」等規則同第 1 節。

## 9. 三章的大綱

| 章 | 名稱 | 一句話 | 頭目 | 新同伴 |
| --- | --- | --- | --- | --- |
| 1 | 石中劍 | 金毛拔出石中劍,前往卡美洛,在石橋打敗黑騎士 | 黑騎士 | 貝德維爾(1-3 起) |
| 2 | 圓桌騎士 | 摩根娜用「百年午睡咒」讓全城沉睡;金毛叫醒騎士、坐滿圓桌 | 綠騎士(中頭目:石像鬼統領) | 蘭斯洛特(2-3 起) |
| 3 | 湖中仙女 | 梅林被抓;湖中仙女帶路,渡過迷霧湖,登上摩根娜之塔 | 摩根娜(中頭目:幻影黑騎士) | (貝德維爾與蘭斯洛特一起) |

**結局的意思**:金毛沒有「消滅」摩根娜,而是邀請她一起玩撿樹枝。她一直很孤單:圓桌從來沒有邀請過她。這呼應金毛在第一章營地說的「我只想大家都可以安心地玩撿樹枝」。

**每章是獨立的一輪**(像同類型手機遊戲的「章節」):從等級 1、沒有把戲開始;營地訓練(永久升級)會帶過去。打完第 N 章解鎖第 N+1 章;標題畫面可以選章。

## 10. 第二、三章的新角色(C 線畫頭像 48×48)

| speaker 代號 | 名字(名牌) | 設定 | 頭像表情 |
| --- | --- | --- | --- |
| `lancelot` | 蘭斯洛特 | 柴犬騎士,銀色輕甲、藍色羽飾頭盔、長槍。驕傲、快、嘴巴壞,但重視榮譽;第二章 2-3 起成為第二位同伴。 | `normal`、`happy`、`serious`、`surprised` |
| `gargoyle` | 石像鬼統領 | 城牆上的大石像鬼,灰色石頭身體、小翅膀、長角;被控制時眼睛發紫光,清醒後變回溫和的守護者。 | `normal` |
| `green_knight` | 綠騎士 | 花園的守護者,樹籬修剪成的巨大騎士,頭上戴著一頂「葉子帽」(圓圓的灌木),手拿藤鞭。豪爽、愛笑、愛玩遊戲。中咒時葉子帽上插著紫色荊棘。 | `normal` |
| `lady_lake` | 湖中仙女 | 白色薩摩耶,穿著像水波一樣的淡藍長裙,身邊有小水珠繞著飄。溫柔、知道很多往事。 | `normal`、`smile`、`worried` |
| `morgana_true` | 摩根娜 | 第三章第一次露出真面目的狐狸女巫:紅褐色毛、九分優雅一分寂寞、紫色斗篷、新月法杖。第二章與 3-5 之前仍用 `morgana`(紫色剪影,名牌「神秘的聲音」)。 | `normal`、`angry`、`sad`、`smile` |

## 11. 第二、三章的繪本插畫(C 線,`assets/story/<id>.png`,160×120)

| id | 畫面 |
| --- | --- |
| `c2_prologue_1` | 清晨的卡美洛城,紫色荊棘爬滿城牆,街上的狗狗睡成一團 |
| `c2_prologue_2` | 圓桌旁的騎士們趴在桌上睡覺,頭上冒著「Zzz」 |
| `c2_ending_1` | 綠騎士的紫色荊棘碎成光點,花園開滿花 |
| `c2_ending_2` | 騎士們伸懶腰醒來,圓桌坐滿,金毛在中間 |
| `c2_ending_3` | 夜晚,紫色的霧從窗戶飄進梅林的房間(梅林睡著,只見帽子) |
| `teaser_2` | 迷霧湖與湖中央小島上的高塔(第三章預告) |
| `c3_prologue_1` | 清晨的迷霧湖,遠方小島上有一座尖塔 |
| `c3_prologue_2` | 湖面發光,白色薩摩耶仙女從水中升起 |
| `c3_ending_1` | 塔頂,摩根娜坐在地上,法杖落地;金毛叼著一根樹枝遞給她 |
| `c3_ending_2` | 加冕禮:金毛戴上王冠,圓桌坐滿騎士,摩根娜也坐在其中一個位子 |
| `c3_ending_3` | 夕陽下的草地,大家(包括摩根娜)一起玩撿樹枝 |

## 12. 第二、三章的對白腳本

格式同第 5 節。文字見 `i18n/story.csv`。第一章的 `teaser` 文字改為「第二章已經開啟」。

### `c2_prologue`:第二章開場繪本(第二章新遊戲時,2-1 之前)

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_C2_PROLOGUE_01 | narrator |  | c2_prologue_1 |
| STORY_C2_PROLOGUE_02 | narrator |  | c2_prologue_1 |
| STORY_C2_PROLOGUE_03 | narrator |  | c2_prologue_2 |
| STORY_C2_PROLOGUE_04 | narrator |  | c2_prologue_2 |
| STORY_C2_PROLOGUE_05 | narrator |  | c2_prologue_2 |

### `c2l1_before`:2-1 城下町

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C2L1_BEFORE_01 | goldie | surprised |
| STORY_C2L1_BEFORE_02 | merlin | worried |
| STORY_C2L1_BEFORE_03 | bulldog | serious |
| STORY_C2L1_BEFORE_04 | merlin | normal |

### `c2l1_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C2L1_AFTER_01 | goldie | normal |
| STORY_C2L1_AFTER_02 | merlin | worried |
| STORY_C2L1_AFTER_03 | bulldog | serious |

### `c2l2_before`:2-2 城堡中庭:蘭斯洛特登場

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C2L2_BEFORE_01 | lancelot | serious |
| STORY_C2L2_BEFORE_02 | goldie | happy |
| STORY_C2L2_BEFORE_03 | lancelot | serious |
| STORY_C2L2_BEFORE_04 | bulldog | serious |
| STORY_C2L2_BEFORE_05 | lancelot | normal |

### `c2l2_after`:蘭斯洛特加入(2-3 起成為第二位同伴)

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C2L2_AFTER_01 | lancelot | surprised |
| STORY_C2L2_AFTER_02 | goldie | happy |
| STORY_C2L2_AFTER_03 | lancelot | happy |
| STORY_C2L2_AFTER_04 | merlin | proud |

### `c2_camp1`:第二章第一次營地

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C2_CAMP1_01 | lancelot | normal |
| STORY_C2_CAMP1_02 | bulldog | happy |
| STORY_C2_CAMP1_03 | goldie | tired |
| STORY_C2_CAMP1_04 | merlin | normal |

### `c2l3_before`:2-3 王家書庫

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C2L3_BEFORE_01 | merlin | surprised |
| STORY_C2L3_BEFORE_02 | lancelot | serious |
| STORY_C2L3_BEFORE_03 | merlin | normal |
| STORY_C2L3_BEFORE_04 | goldie | serious |

### `c2l3_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C2L3_AFTER_01 | merlin | proud |
| STORY_C2L3_AFTER_02 | merlin | worried |
| STORY_C2L3_AFTER_03 | lancelot | normal |
| STORY_C2L3_AFTER_04 | bulldog | serious |

### `c2l4_before`:2-4 城牆之上:石像鬼統領

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C2L4_BEFORE_01 | crow | normal |
| STORY_C2L4_BEFORE_02 | gargoyle | normal |
| STORY_C2L4_BEFORE_03 | gargoyle | normal |
| STORY_C2L4_BEFORE_04 | goldie | serious |
| STORY_C2L4_BEFORE_05 | lancelot | serious |

### `c2l4_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C2L4_AFTER_01 | gargoyle | normal |
| STORY_C2L4_AFTER_02 | goldie | happy |
| STORY_C2L4_AFTER_03 | merlin | normal |

### `c2_camp2`:第二章第二次營地

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C2_CAMP2_01 | lancelot | normal |
| STORY_C2_CAMP2_02 | goldie | normal |
| STORY_C2_CAMP2_03 | lancelot | happy |
| STORY_C2_CAMP2_04 | bulldog | happy |

### `c2l5_before`:2-5 魔法花園

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C2L5_BEFORE_01 | merlin | worried |
| STORY_C2L5_BEFORE_02 | goldie | surprised |
| STORY_C2L5_BEFORE_03 | lancelot | serious |

### `c2l5_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C2L5_AFTER_01 | goldie | surprised |
| STORY_C2L5_AFTER_02 | merlin | worried |

### `c2l6_before`:2-6 綠色禮拜堂:綠騎士

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C2L6_BEFORE_01 | green_knight | normal |
| STORY_C2L6_BEFORE_02 | goldie | happy |
| STORY_C2L6_BEFORE_03 | green_knight | normal |
| STORY_C2L6_BEFORE_04 | green_knight | normal |
| STORY_C2L6_BEFORE_05 | lancelot | serious |
| STORY_C2L6_BEFORE_06 | goldie | serious |

### `c2l6_after`:第二章結局

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_C2L6_AFTER_01 | narrator |  | c2_ending_1 |
| STORY_C2L6_AFTER_02 | green_knight | normal |  |
| STORY_C2L6_AFTER_03 | narrator |  | c2_ending_2 |
| STORY_C2L6_AFTER_04 | lancelot | happy |  |
| STORY_C2L6_AFTER_05 | merlin | proud |  |
| STORY_C2L6_AFTER_06 | narrator |  | c2_ending_3 |
| STORY_C2L6_AFTER_07 | morgana | smirk |  |

### `c2_teaser`:第三章預告

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_C2_TEASER_01 | narrator |  | teaser_2 |

### `c3_prologue`:第三章開場繪本(第三章新遊戲時,3-1 之前)

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_C3_PROLOGUE_01 | narrator |  | c3_prologue_1 |
| STORY_C3_PROLOGUE_02 | narrator |  | c3_prologue_1 |
| STORY_C3_PROLOGUE_03 | narrator |  | c3_prologue_2 |
| STORY_C3_PROLOGUE_04 | lady_lake | normal | c3_prologue_2 |

### `c3l1_before`:3-1 迷霧湖畔:湖中仙女

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C3L1_BEFORE_01 | lady_lake | normal |
| STORY_C3L1_BEFORE_02 | goldie | serious |
| STORY_C3L1_BEFORE_03 | lady_lake | worried |
| STORY_C3L1_BEFORE_04 | bulldog | serious |

### `c3l1_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C3L1_AFTER_01 | lancelot | normal |
| STORY_C3L1_AFTER_02 | lady_lake | normal |

### `c3l2_before`:3-2 妖精森林

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C3L2_BEFORE_01 | goldie | surprised |
| STORY_C3L2_BEFORE_02 | lady_lake | worried |
| STORY_C3L2_BEFORE_03 | lancelot | serious |

### `c3l2_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C3L2_AFTER_01 | bulldog | normal |
| STORY_C3L2_AFTER_02 | goldie | normal |
| STORY_C3L2_AFTER_03 | lady_lake | normal |

### `c3_camp1`:第三章第一次營地

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C3_CAMP1_01 | lady_lake | normal |
| STORY_C3_CAMP1_02 | goldie | normal |
| STORY_C3_CAMP1_03 | lady_lake | worried |
| STORY_C3_CAMP1_04 | lancelot | serious |
| STORY_C3_CAMP1_05 | lady_lake | normal |

### `c3l3_before`:3-3 月光石陣

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C3L3_BEFORE_01 | lady_lake | normal |
| STORY_C3L3_BEFORE_02 | crow | normal |
| STORY_C3L3_BEFORE_03 | goldie | serious |

### `c3l3_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C3L3_AFTER_01 | lancelot | surprised |
| STORY_C3L3_AFTER_02 | lady_lake | normal |
| STORY_C3L3_AFTER_03 | goldie | surprised |
| STORY_C3L3_AFTER_04 | lady_lake | normal |

### `c3l4_before`:3-4 水晶洞窟:幻影黑騎士

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C3L4_BEFORE_01 | goldie | surprised |
| STORY_C3L4_BEFORE_02 | black_knight | normal |
| STORY_C3L4_BEFORE_03 | bulldog | serious |
| STORY_C3L4_BEFORE_04 | lady_lake | worried |

### `c3l4_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C3L4_AFTER_01 | black_knight | normal |
| STORY_C3L4_AFTER_02 | goldie | serious |
| STORY_C3L4_AFTER_03 | lady_lake | normal |

### `c3_camp2`:第三章第二次營地

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C3_CAMP2_01 | bulldog | normal |
| STORY_C3_CAMP2_02 | goldie | normal |
| STORY_C3_CAMP2_03 | lancelot | surprised |
| STORY_C3_CAMP2_04 | goldie | happy |
| STORY_C3_CAMP2_05 | lady_lake | smile |

### `c3l5_before`:3-5 摩根娜之塔

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C3L5_BEFORE_01 | morgana | smirk |
| STORY_C3L5_BEFORE_02 | morgana | smirk |
| STORY_C3L5_BEFORE_03 | lancelot | serious |

### `c3l5_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C3L5_AFTER_01 | merlin | worried |
| STORY_C3L5_AFTER_02 | goldie | happy |

### `c3l6_before`:3-6 塔頂:摩根娜(最終頭目)

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C3L6_BEFORE_01 | morgana_true | normal |
| STORY_C3L6_BEFORE_02 | morgana_true | angry |
| STORY_C3L6_BEFORE_03 | merlin | worried |
| STORY_C3L6_BEFORE_04 | goldie | serious |
| STORY_C3L6_BEFORE_05 | merlin | normal |

### `c3l6_after`:最終結局

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_C3L6_AFTER_01 | narrator |  | c3_ending_1 |
| STORY_C3L6_AFTER_02 | morgana_true | sad |  |
| STORY_C3L6_AFTER_03 | goldie | happy |  |
| STORY_C3L6_AFTER_04 | morgana_true | sad |  |
| STORY_C3L6_AFTER_05 | merlin | proud |  |
| STORY_C3L6_AFTER_06 | narrator |  | c3_ending_2 |
| STORY_C3L6_AFTER_07 | goldie | happy |  |
| STORY_C3L6_AFTER_08 | morgana_true | smile |  |
| STORY_C3L6_AFTER_09 | narrator |  | c3_ending_3 |
| STORY_C3L6_AFTER_10 | narrator |  | c3_ending_3 |

### `c3_teaser`:第四章預告(v2.7 起;原本是全破之後)

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_C3_TEASER_01 | narrator |  | teaser_3 |

## 13. 第二、三章的失敗提示與播放規則

- 失敗提示增加 `STORY_TIP_09` 至 `STORY_TIP_14`(新敵人與頭目)。失敗畫面可以只抽目前這一章用得上的提示,也可以全部隨機。
- 播放規則同第 8 節,段落 id 換成這一章的:第 N 章新遊戲 → `cN_prologue`(第一章是 `prologue`)→ N-1 場地 → `cNl1_before` → ……;營地第一次 `cN_camp1`、第二次 `cN_camp2`;最後一關過關 → `cNl6_after` → 結算 → `cN_teaser` → 下章序幕。第六章改接製作名單。
- 營地與故事裡的梅林:第三章 3-5 過關之前梅林不在隊伍裡(被抓走了),營地改由湖中仙女站在梅林的位置;第三章營地點她會說 `CAMP_LADY_01` 至 `CAMP_LADY_04`(D 線撰寫)。

---

# 第四章「沉沒之國」、第五章「紅龍與白龍」、第六章「卡姆蘭之戰」(v2.7)

版本:v2.7,2026-11-18,整合工作階段撰寫。擁有人要求「5 至 6 章、30 至 36 關、故事約 3 至 5 小時」。基調、對白長度、「狗不會受傷」等規則同第 1 節。

## 14. 六章的大綱

| 章 | 名稱 | 一句話 | 中頭目 / 頭目 | 同伴 |
| --- | --- | --- | --- | --- |
| 1 | 石中劍 | 拔出石中劍,前往卡美洛 | 稻草人隊長 / 黑騎士 | 貝德維爾 |
| 2 | 圓桌騎士 | 叫醒中了午睡咒的騎士 | 石像鬼統領 / 綠騎士 | 貝德維爾、蘭斯洛特 |
| 3 | 湖中仙女 | 救出被抓走的梅林,摩根娜成為朋友 | 幻影黑騎士 / 摩根娜 | 貝德維爾、蘭斯洛特 |
| 4 | 沉沒之國 | 全國的狗碗被偷空;到海底的里昂尼斯找回食物與「黃金狗碗」 | 寄居蟹將軍 / 章魚王 | 貝德維爾、崔斯坦(4-3 起) |
| 5 | 紅龍與白龍 | 莫德雷德吵醒山裡吵了一千年架的兩條龍 | 雪人隊長 / 紅龍與白龍(雙頭目) | 蘭斯洛特、高文(5-3 起) |
| 6 | 卡姆蘭之戰 | 莫德雷德帶著劍鞘與影子大軍佔領卡美洛;最終決戰在阿瓦隆 | 莫德雷德(第一戰)/ 莫德雷德(最終) | 貝德維爾、蘭斯洛特;6-6 四位同伴全員 |

**後三章的主線**:莫德雷德是一位很努力、卻沒有被石中劍選上的騎士。他偷走了石中劍的劍鞘(保護持劍者的魔法),在每章背後操縱敵人(黑狼紋章)。結局:金毛邀請他一起當騎士;金毛把石中劍還給湖,因為「找到了比寶劍更重要的東西:大家」。這呼應第一章「我只想大家都可以安心地玩撿樹枝」與第三章對摩根娜的邀請,但莫德雷德的心結是「努力卻沒被選上」,和摩根娜的「孤單」不同。

**原創設計**:不要模仿任何電影、動畫或遊戲版本的崔斯坦、高文或莫德雷德。

## 15. 第四至六章的新角色(C 線畫頭像 48×48)

| speaker 代號 | 名字(名牌) | 設定 | 頭像表情 |
| --- | --- | --- | --- |
| `tristan` | 崔斯坦 | 柯基吟遊騎士:短腿、大耳朵、淺藍色披風與小羽毛帽,背著木豎琴。開朗、愛唱歌,從遠處用琴聲(音符)攻擊。 | `normal`、`happy`、`serious`、`surprised` |
| `gawain` | 高文 | 聖伯納山之騎士:大個子、棕白色長毛、脖子掛著小木桶、拿大鐵鎚、橘色斗篷。豪爽、熱心救人,白天特別有力氣。 | `normal`、`happy`、`serious` |
| `kraken` | 章魚王 | 海底宮殿的大章魚,珊瑚紅色、戴著貝殼王冠;中咒時額頭有黑狼紋章。其實只是肚子餓。 | `normal` |
| `red_dragon` | 紅龍 | 火山之龍,圓滾滾的紅色身體、黃色肚子、小翅膀,脾氣急。 | `normal` |
| `white_dragon` | 白龍 | 雪山之龍,雪白色、冰藍色的角和鬃毛,愛頂嘴。和紅龍的尾巴其實一樣長。 | `normal` |
| `mordred` | 莫德雷德 | 杜賓犬黑騎士:黑棕色短毛、尖耳、銀邊黑盔甲、肩甲上有黑狼頭紋章、深灰色斗篷,腰間掛著發紫光的劍鞘。驕傲、努力、心裡很不甘心。 | `normal`、`smirk`、`angry`、`sad` |

## 16. 第四至六章的繪本插畫(C 線,`assets/story/<id>.png`,160×120)

| id | 畫面 |
| --- | --- |
| `teaser_3` | 夕陽下的海面,遠處海底透出一座城的光(第四章預告) |
| `c4_prologue_1` | 卡美洛的狗狗們捧著空空的狗碗,糧倉大門開著、裡面空空如也 |
| `c4_prologue_2` | 黃昏的沙灘,一隻背著豎琴的柯基坐著小船漂到岸邊 |
| `c4_ending_1` | 海底宮殿,章魚王縮成一團、黑色紋章碎成光點,金毛遞給牠一根骨頭 |
| `c4_ending_2` | 閃閃發光的黃金狗碗,大家圍著在沙灘上開宴會 |
| `c4_ending_3` | 月光下的懸崖,一個披著斗篷的杜賓犬剪影 |
| `teaser_4` | 一半下雪一半噴火的高山,雲中露出紅色與白色的龍眼(第五章預告) |
| `c5_prologue_1` | 卡美洛的地面裂開小縫,北方的山冒煙 |
| `c5_prologue_2` | 遠景的大山:左邊雪白、右邊火紅 |
| `c5_ending_1` | 紅龍與白龍累得坐下,尾巴纏在一起 |
| `c5_ending_2` | 金毛用樹枝量兩條龍的尾巴,兩條龍大笑 |
| `c5_ending_3` | 夕陽下的卡美洛城牆升起黑狼旗(最終章預告) |
| `teaser_5` | 秋天的平原上,遠方黑壓壓的影子大軍與黑狼旗 |
| `c6_prologue_1` | 被佔領的卡美洛:城門掛黑狼旗,影子騎士站崗 |
| `c6_prologue_2` | 山丘上的營火,全部同伴圍著一張野外圓桌 |
| `c6_ending_1` | 阿瓦隆之丘,劍鞘裂開、影子化成落葉飛走,莫德雷德跪坐,金毛伸出爪子 |
| `c6_ending_2` | 阿瓦隆的湖邊,金毛把石中劍交還給湖中仙女 |
| `c6_ending_3` | 卡美洛的大圓桌坐滿了所有角色(包括摩根娜、莫德雷德、綠騎士、兩條龍在窗外) |
| `c6_ending_4` | 夕陽下的草地,國王金毛追著樹枝跑,大家在旁邊歡呼(全劇終) |

## 17. 第四至六章的對白腳本

格式同第 5 節。文字見 `i18n/story.csv`。第三章的 `c3_teaser` 改為第四章預告(插畫 `teaser_3`),`STORY_C3L6_AFTER_10` 改為「新的冒險就快要開始了」。

### `c4_prologue`:第四章開場繪本(第四章新遊戲時,4-1 之前)

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_C4_PROLOGUE_01 | narrator |  | c4_prologue_1 |
| STORY_C4_PROLOGUE_02 | narrator |  | c4_prologue_1 |
| STORY_C4_PROLOGUE_03 | narrator |  | c4_prologue_1 |
| STORY_C4_PROLOGUE_04 | narrator |  | c4_prologue_2 |

### `c4l1_before`:4-1 金色沙灘:崔斯坦登場

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C4L1_BEFORE_01 | tristan | surprised |
| STORY_C4L1_BEFORE_02 | goldie | happy |
| STORY_C4L1_BEFORE_03 | tristan | normal |
| STORY_C4L1_BEFORE_04 | tristan | serious |
| STORY_C4L1_BEFORE_05 | merlin | normal |

### `c4l1_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C4L1_AFTER_01 | tristan | happy |
| STORY_C4L1_AFTER_02 | bulldog | serious |
| STORY_C4L1_AFTER_03 | tristan | normal |

### `c4l2_before`:4-2 海邊懸崖

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C4L2_BEFORE_01 | tristan | normal |
| STORY_C4L2_BEFORE_02 | goldie | surprised |
| STORY_C4L2_BEFORE_03 | merlin | worried |
| STORY_C4L2_BEFORE_04 | tristan | serious |

### `c4l2_after`:崔斯坦加入(4-3 起成為同伴)

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C4L2_AFTER_01 | tristan | happy |
| STORY_C4L2_AFTER_02 | goldie | happy |
| STORY_C4L2_AFTER_03 | tristan | happy |
| STORY_C4L2_AFTER_04 | merlin | proud |

### `c4_camp1`:第四章第一次營地

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C4_CAMP1_01 | tristan | normal |
| STORY_C4_CAMP1_02 | tristan | serious |
| STORY_C4_CAMP1_03 | goldie | surprised |
| STORY_C4_CAMP1_04 | tristan | normal |
| STORY_C4_CAMP1_06 | tristan | normal |
| STORY_C4_CAMP1_05 | merlin | worried |

### `c4l3_before`:4-3 海盜船

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C4L3_BEFORE_01 | goldie | serious |
| STORY_C4L3_BEFORE_02 | bulldog | happy |
| STORY_C4L3_BEFORE_03 | tristan | serious |

### `c4l3_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C4L3_AFTER_01 | bulldog | serious |
| STORY_C4L3_AFTER_02 | tristan | serious |
| STORY_C4L3_AFTER_03 | merlin | proud |

### `c4l4_before`:4-4 海底珊瑚礁:寄居蟹將軍

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C4L4_BEFORE_01 | goldie | happy |
| STORY_C4L4_BEFORE_02 | tristan | surprised |
| STORY_C4L4_BEFORE_03 | merlin | worried |
| STORY_C4L4_BEFORE_04 | goldie | serious |

### `c4l4_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C4L4_AFTER_01 | tristan | normal |
| STORY_C4L4_AFTER_02 | merlin | worried |
| STORY_C4L4_AFTER_03 | goldie | surprised |
| STORY_C4L4_AFTER_04 | merlin | worried |

### `c4_camp2`:第四章第二次營地

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C4_CAMP2_01 | merlin | normal |
| STORY_C4_CAMP2_06 | merlin | worried |
| STORY_C4_CAMP2_02 | merlin | worried |
| STORY_C4_CAMP2_03 | goldie | normal |
| STORY_C4_CAMP2_04 | bulldog | serious |
| STORY_C4_CAMP2_05 | tristan | happy |

### `c4l5_before`:4-5 沉沒之城

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C4L5_BEFORE_01 | tristan | surprised |
| STORY_C4L5_BEFORE_02 | merlin | normal |
| STORY_C4L5_BEFORE_03 | goldie | serious |

### `c4l5_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C4L5_AFTER_01 | goldie | surprised |
| STORY_C4L5_AFTER_02 | tristan | serious |

### `c4l6_before`:4-6 海底宮殿:章魚王

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C4L6_BEFORE_01 | kraken | normal |
| STORY_C4L6_BEFORE_02 | goldie | serious |
| STORY_C4L6_BEFORE_03 | kraken | normal |
| STORY_C4L6_BEFORE_04 | tristan | serious |
| STORY_C4L6_BEFORE_05 | goldie | serious |

### `c4l6_after`:第四章結局

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_C4L6_AFTER_01 | narrator |  | c4_ending_1 |
| STORY_C4L6_AFTER_02 | kraken | normal |  |
| STORY_C4L6_AFTER_03 | goldie | happy |  |
| STORY_C4L6_AFTER_04 | narrator |  | c4_ending_2 |
| STORY_C4L6_AFTER_05 | tristan | happy |  |
| STORY_C4L6_AFTER_06 | narrator |  | c4_ending_3 |
| STORY_C4L6_AFTER_07 | mordred | smirk |  |

### `c4_teaser`:第五章預告

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_C4_TEASER_01 | narrator |  | teaser_4 |

### `c5_prologue`:第五章開場繪本(第五章新遊戲時,5-1 之前)

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_C5_PROLOGUE_01 | narrator |  | c5_prologue_1 |
| STORY_C5_PROLOGUE_02 | narrator |  | c5_prologue_1 |
| STORY_C5_PROLOGUE_03 | narrator |  | c5_prologue_2 |
| STORY_C5_PROLOGUE_04 | merlin | worried | c5_prologue_2 |
| STORY_C5_PROLOGUE_05 | narrator |  | c5_prologue_2 |

### `c5l1_before`:5-1 雪原:高文登場

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C5L1_BEFORE_01 | gawain | happy |
| STORY_C5L1_BEFORE_02 | goldie | happy |
| STORY_C5L1_BEFORE_03 | gawain | normal |
| STORY_C5L1_BEFORE_04 | gawain | serious |

### `c5l1_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C5L1_AFTER_01 | gawain | normal |
| STORY_C5L1_AFTER_02 | merlin | normal |
| STORY_C5L1_AFTER_03 | goldie | happy |

### `c5l2_before`:5-2 冰之洞窟

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C5L2_BEFORE_01 | goldie | surprised |
| STORY_C5L2_BEFORE_02 | gawain | serious |
| STORY_C5L2_BEFORE_03 | merlin | worried |

### `c5l2_after`:高文加入(5-3 起成為同伴)

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C5L2_AFTER_01 | gawain | happy |
| STORY_C5L2_AFTER_02 | lancelot | happy |
| STORY_C5L2_AFTER_03 | goldie | happy |

### `c5_camp1`:第五章第一次營地

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C5_CAMP1_01 | gawain | normal |
| STORY_C5_CAMP1_02 | gawain | normal |
| STORY_C5_CAMP1_03 | goldie | surprised |
| STORY_C5_CAMP1_04 | gawain | happy |
| STORY_C5_CAMP1_05 | lancelot | serious |

### `c5l3_before`:5-3 溫泉谷

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C5L3_BEFORE_01 | goldie | happy |
| STORY_C5L3_BEFORE_02 | merlin | worried |
| STORY_C5L3_BEFORE_03 | gawain | serious |

### `c5l3_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C5L3_AFTER_01 | goldie | happy |
| STORY_C5L3_AFTER_02 | lancelot | normal |
| STORY_C5L3_AFTER_03 | gawain | serious |

### `c5l4_before`:5-4 雪崩山道:雪人隊長

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C5L4_BEFORE_01 | merlin | worried |
| STORY_C5L4_BEFORE_02 | gawain | serious |
| STORY_C5L4_BEFORE_03 | goldie | serious |

### `c5l4_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C5L4_AFTER_01 | gawain | normal |
| STORY_C5L4_AFTER_02 | lancelot | serious |
| STORY_C5L4_AFTER_03 | merlin | worried |

### `c5_camp2`:第五章第二次營地:摩根娜的水晶球

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C5_CAMP2_01 | morgana_true | normal |
| STORY_C5_CAMP2_02 | goldie | happy |
| STORY_C5_CAMP2_03 | morgana_true | normal |
| STORY_C5_CAMP2_04 | merlin | surprised |
| STORY_C5_CAMP2_05 | morgana_true | sad |

### `c5l5_before`:5-5 火山口

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C5L5_BEFORE_01 | goldie | surprised |
| STORY_C5L5_BEFORE_02 | gawain | serious |
| STORY_C5L5_BEFORE_03 | lancelot | serious |

### `c5l5_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C5L5_AFTER_01 | red_dragon | normal |
| STORY_C5L5_AFTER_02 | white_dragon | normal |
| STORY_C5L5_AFTER_03 | goldie | surprised |

### `c5l6_before`:5-6 雙龍之巢:紅龍與白龍

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C5L6_BEFORE_01 | red_dragon | normal |
| STORY_C5L6_BEFORE_02 | white_dragon | normal |
| STORY_C5L6_BEFORE_03 | goldie | serious |
| STORY_C5L6_BEFORE_04 | red_dragon | normal |
| STORY_C5L6_BEFORE_05 | merlin | worried |

### `c5l6_after`:第五章結局

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_C5L6_AFTER_01 | narrator |  | c5_ending_1 |
| STORY_C5L6_AFTER_02 | goldie | happy |  |
| STORY_C5L6_AFTER_03 | red_dragon | normal |  |
| STORY_C5L6_AFTER_04 | white_dragon | normal |  |
| STORY_C5L6_AFTER_05 | narrator |  | c5_ending_2 |
| STORY_C5L6_AFTER_06 | white_dragon | normal |  |
| STORY_C5L6_AFTER_07 | narrator |  | c5_ending_3 |

### `c5_teaser`:最終章預告

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_C5_TEASER_01 | narrator |  | teaser_5 |

### `c6_prologue`:最終章開場繪本(第六章新遊戲時,6-1 之前)

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_C6_PROLOGUE_01 | narrator |  | c6_prologue_1 |
| STORY_C6_PROLOGUE_02 | narrator |  | c6_prologue_1 |
| STORY_C6_PROLOGUE_03 | narrator |  | c6_prologue_2 |
| STORY_C6_PROLOGUE_04 | bulldog | serious | c6_prologue_2 |

### `c6l1_before`:6-1 卡姆蘭平原

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C6L1_BEFORE_01 | lancelot | serious |
| STORY_C6L1_BEFORE_02 | goldie | serious |
| STORY_C6L1_BEFORE_03 | merlin | normal |
| STORY_C6L1_BEFORE_04 | bulldog | happy |

### `c6l1_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C6L1_AFTER_01 | tristan | normal |
| STORY_C6L1_AFTER_02 | bulldog | serious |

### `c6l2_before`:6-2 影之營地

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C6L2_BEFORE_01 | merlin | worried |
| STORY_C6L2_BEFORE_02 | goldie | serious |
| STORY_C6L2_BEFORE_03 | lancelot | happy |

### `c6l2_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C6L2_AFTER_01 | gawain | happy |
| STORY_C6L2_AFTER_02 | tristan | serious |

### `c6_camp1`:最終章第一次營地

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C6_CAMP1_01 | goldie | normal |
| STORY_C6_CAMP1_02 | merlin | worried |
| STORY_C6_CAMP1_03 | merlin | worried |
| STORY_C6_CAMP1_04 | lancelot | serious |
| STORY_C6_CAMP1_05 | goldie | normal |

### `c6l3_before`:6-3 被佔領的城下町

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C6L3_BEFORE_01 | goldie | surprised |
| STORY_C6L3_BEFORE_02 | crow | normal |
| STORY_C6L3_BEFORE_03 | bulldog | serious |
| STORY_C6L3_BEFORE_04 | tristan | happy |

### `c6l3_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C6L3_AFTER_01 | goldie | happy |
| STORY_C6L3_AFTER_02 | lancelot | serious |

### `c6l4_before`:6-4 王座大廳:莫德雷德

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C6L4_BEFORE_01 | mordred | smirk |
| STORY_C6L4_BEFORE_02 | mordred | angry |
| STORY_C6L4_BEFORE_03 | goldie | serious |
| STORY_C6L4_BEFORE_04 | mordred | smirk |

### `c6l4_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C6L4_AFTER_01 | mordred | angry |
| STORY_C6L4_AFTER_02 | mordred | smirk |
| STORY_C6L4_AFTER_03 | merlin | worried |

### `c6_camp2`:最終章第二次營地:全員到齊

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C6_CAMP2_01 | lady_lake | normal |
| STORY_C6_CAMP2_02 | morgana_true | normal |
| STORY_C6_CAMP2_03 | goldie | happy |
| STORY_C6_CAMP2_04 | bulldog | happy |
| STORY_C6_CAMP2_05 | merlin | proud |

### `c6l5_before`:6-5 阿瓦隆之門

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C6L5_BEFORE_01 | lady_lake | normal |
| STORY_C6L5_BEFORE_02 | goldie | surprised |
| STORY_C6L5_BEFORE_03 | morgana_true | angry |

### `c6l5_after`

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C6L5_AFTER_01 | goldie | serious |
| STORY_C6L5_AFTER_02 | lancelot | happy |

### `c6l6_before`:6-6 阿瓦隆之丘:莫德雷德(最終頭目)

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C6L6_BEFORE_01 | mordred | normal |
| STORY_C6L6_BEFORE_02 | goldie | serious |
| STORY_C6L6_BEFORE_03 | mordred | angry |
| STORY_C6L6_BEFORE_04 | morgana_true | normal |
| STORY_C6L6_BEFORE_05 | goldie | serious |

### `c6l6_after`:最終結局

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_C6L6_AFTER_01 | narrator |  | c6_ending_1 |
| STORY_C6L6_AFTER_02 | mordred | sad |  |
| STORY_C6L6_AFTER_03 | goldie | normal |  |
| STORY_C6L6_AFTER_04 | goldie | happy |  |
| STORY_C6L6_AFTER_05 | mordred | sad |  |
| STORY_C6L6_AFTER_06 | narrator |  | c6_ending_2 |
| STORY_C6L6_AFTER_07 | lady_lake | normal |  |
| STORY_C6L6_AFTER_08 | goldie | happy |  |
| STORY_C6L6_AFTER_09 | lady_lake | smile |  |
| STORY_C6L6_AFTER_10 | goldie | happy |  |
| STORY_C6L6_AFTER_11 | narrator |  | c6_ending_3 |
| STORY_C6L6_AFTER_12 | mordred | normal |  |
| STORY_C6L6_AFTER_13 | narrator |  | c6_ending_4 |
| STORY_C6L6_AFTER_14 | narrator |  | c6_ending_4 |

### `c6_teaser`:終幕（第六章結算之後、製作名單之前）

| 鍵 | speaker | 表情 | 插畫 |
| --- | --- | --- | --- |
| STORY_C6_TEASER_01 | narrator |  | round_table_homecoming.webp |
| STORY_C6_TEASER_02 | narrator |  |  |

## 18. 第四至六章的失敗提示與播放規則

- 失敗提示增加 `STORY_TIP_15` 至 `STORY_TIP_20`。
- 播放規則同第 13 節(`cN_prologue`、`cNlM_before/after`、`cN_camp1/2`、`cN_teaser`)。第六章的 `c6_teaser` 是湖邊繪本的最後一頁，接上製作名單。
- 營地人物:第四章有崔斯坦(第一次營地起);第五章貝德維爾留在卡美洛,營地是蘭斯洛特、高文、梅林;第六章全員(第二次營地加上湖中仙女與摩根娜)。點崔斯坦說 `CAMP_TRISTAN_01` 至 `04`,點高文說 `CAMP_GAWAIN_01` 至 `04`(D 線撰寫)。

---

# 第二部《無劍之王》:第七至十章(v1.4,2026-12-16 擁有人核准續寫)

版本:2026-12-16,整合工作階段撰寫。擁有人於同日核准「續寫成 10 章」;本節是第二部的**定案設定**,取代提案文件
`docs/requests/20261216-INT-story-arc2-proposal.md` 的「提案」地位。製作分批進行,合約與進度見
`docs/requests/20261216-INT-story-arc2.md`。基調、每句最多 26 個字、「狗不會受傷」等規則同第 1 節。

## 19. 第二部的核心

> **石中劍選了金毛,可是金毛把劍還了。沒有劍,還算是國王嗎?**

只加一條設定:**老犬王當年靠石中劍,和邊境四位「舊王」各立了一個約定。** 劍沉回湖底,四個約定同時失效;
四位舊王依次來到邊境,問同一句話:「約定還算不算?」每一章由一位舊王發問、由同伴的長處回答,
最後都以「邀請」收場——不打死、不流血。四位舊王都不是壞人,各有一個小小的委屈。

| 章 | 名稱 | 場景(沿用既有的景) | 約定 | 舊王 | 收場 | 主題 |
| --- | --- | --- | --- | --- | --- | --- |
| 7 | 鴉王的帳本 | 麥田、烏鴉之林、山丘 | 每年秋天劍在山丘發光,替鴉群指路 | 鴉王(甚麼都記帳) | 大家點起營火燈當新的燈塔;鴉王撕掉「卡美洛」那一頁 | 債與禮物 |
| 8 | 月狼王的嚎叫 | 妖精森林、月光石陣 | 狼群不越過石陣,條件是「最強的那一個帶領卡美洛」 | 月狼王(給莫德雷德黑狼紋章的人) | 整個圓桌一起亂嚎;莫德雷德自己把紋章還回去 | 被選上與自己選 |
| 9 | 水母女皇與泡泡之國 | 珊瑚礁、沉沒之城 | 劍鞘的魔法撐著里昂尼斯的大泡泡 | 水母女皇(一個人撐著泡泡) | 陸上與海底一起吹泡泡;女皇終於睡了一覺 | 守護不是一個人硬撐 |
| 10 | 蒼焰與空盔甲 | 城堡中庭、王家圖書館、地底的門、水晶洞窟 | 圓桌是壓住地底「蒼焰」的蓋子,靠劍鎮著 | 蒼焰蜥王(蒼焰的看守者) | 金毛甚麼都不拿,請蒼焰上來坐;蒼焰成為圓桌的爐火 | 沒有劍的國王,靠一張坐得下所有人的桌子 |

**空盔甲的真相(第十章)**:黑騎士的空盔甲是老犬王留下的盔甲,一直守著洞窟的門,等一個「不帶劍來的國王」。
盔甲裡的信:「我去阿瓦隆不是去休息。拿劍的國王,沒辦法跟火做朋友。我在等一個只會玩的。」

**每章 4 關**(共 16 關,全遊戲 52 關):第 1、2 關行軍,第 2 關之後一次營地,第 3 關中段事件,第 4 關舊王。
舊王的戰鬥沿用已完成的四個邊境討伐頭目;場景與小怪沿用既有素材重新編隊。

## 20. 第二部的新角色

| speaker 代號 | 名字(名牌) | 設定 | 表情 |
| --- | --- | --- | --- |
| `crow_king` | 鴉王 | 墨綠色羽毛的老烏鴉,背著舊皮包(裡面是帳本)和一盞沒有點亮的小提燈。講話像在唸條文,其實最怕孩子們迷路。 | `normal`、`angry`、`surprised`、`happy` |
| `moon_wolf` | 月狼王 | 銀白色的巨狼,鬃毛像流動的月光,額頭與肩上有月紋(外形以既有的頭目圖為準)。相信「最強的才配帶路」,因為他自己就是這樣被留下來的。 | `normal`、`angry`、`happy` |
| `jellyfish_queen` | 水母女皇 | 粉紫色的大水母,傘蓋裡有發亮的花紋(外形以既有的頭目圖為準)。觸手一直舉著,因為一放下泡泡就會塌。又累又氣,嘴硬。 | `normal`、`angry`、`sleepy` |
| `azure_salamander` | 蒼焰蜥王 | 藍色火焰的蜥蜴,蒼焰的看守者(外形以既有的頭目圖為準)。說話很慢,一百年沒有人來陪他坐過。 | `normal`、`surprised`、`happy` |

頭像沿用四位頭目既有的圖裁切(`tools/art/build_story_portraits.py`:同一個裁切,每個表情只換背景色調與一個小記號);
**沒有新畫的頭像與章節插畫**(這個工作環境沒有繪圖工具),旁白頁沿用既有的繪本插畫。鴉王的外形以既有的頭目圖為準
(沒有金冠;皮包與提燈是圖上本來就有的)。

## 21. 前六章補的四句伏筆(不改劇情、不改關卡;已做進遊戲)

| 位置(段落 · 鍵) | 加一句 | 鋪哪一章 |
| --- | --- | --- |
| 第一章烏鴉之林(`l5_before` · `STORY_L5_BEFORE_04`) | 烏鴉:「要是讓我們大王知道我在這裡打工……」 | 第七章 |
| 第四章第二次營地(`c4_camp2` · `STORY_C4_CAMP2_06`) | 梅林:「這紋章不是他自己刻的。有誰給了他。」 | 第八章 |
| 第四章第一次營地(`c4_camp1` · `STORY_C4_CAMP1_06`) | 崔斯坦:「聽說有誰一直在外面替泡泡擋著海。」 | 第九章 |
| 第三章月光石陣(`c3l3_after` · `STORY_C3L3_AFTER_04`) | 湖中仙女:「你們有沒有問過,圓桌底下是甚麼?」 | 第十章 |

第六章是**第一部完**:`c6_teaser` 的最後一句改成「《黃金騎士》第一部完。秋天,還有新的故事。」,之後照樣播製作名單;
回到標題時第七章已經開放。`c5_teaser` 的「最終章」改成「第一部最終章」。

## 22. 第七章「鴉王的帳本」對白腳本(定稿,共 55 句;已做進遊戲)

格式同第 5、12、17 節(`tests/line_b/story_doc.gd` 逐句核對 `data/story/c7*.tres`),多了最後一欄繁體中文定稿方便對照;
實際顯示的三語文字在 `i18n/story.csv`。第二部每章 4 關、一次營地(第 2 關之後),所以只有 `c7_camp1`,沒有 `c7_camp2`。
第七章的同伴是貝德維爾(蘭斯洛特同行但沒有台詞);梅林在場;烏鴉沿用既有的 `crow`。既有角色只用已經畫好的表情;
旁白頁沿用既有的繪本插畫(沒有新畫的圖);挑圖時避開畫著莫德雷德軍旗的幾張(`teaser_5`、`c5_ending_3`、`c6_prologue_1`),以免和鴉王的故事混淆。

### `c7_prologue`:第七章開場繪本(第七章新遊戲時,7-1 之前)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7_PROLOGUE_01 | narrator |  | round_table_homecoming.webp | 把劍還給湖之後,卡美洛過了一個安靜的夏天。 |
| STORY_C7_PROLOGUE_02 | narrator |  | c5_prologue_2 | 秋天來了。麥田上空的鴉群卻一圈一圈地打轉。 |
| STORY_C7_PROLOGUE_03 | narrator |  | prologue_2 | 往年這時候,山丘上的石中劍會發出光。 |
| STORY_C7_PROLOGUE_04 | narrator |  |  | 鴉群看著那道光,就找得到回家的路。 |
| STORY_C7_PROLOGUE_05 | narrator |  | c3_prologue_1 | 今年山丘是暗的。鴉王帶著他的帳本來了。 |

### `c7l1_before`:7-1 麥田:打轉的鴉群

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7L1_BEFORE_01 | goldie | happy |  | 好多烏鴉!牠們也是來撿樹枝的嗎? |
| STORY_C7L1_BEFORE_02 | bulldog | serious |  | 不像。牠們在天上繞了整整三天了。 |
| STORY_C7L1_BEFORE_03 | crow | normal |  | 完了完了,我們大王真的來了…… |
| STORY_C7L1_BEFORE_04 | merlin | normal |  | 是鴉王。老國王跟他立過一個約定。 |
| STORY_C7L1_BEFORE_05 | goldie | surprised |  | 約定?我怎麼從來沒有聽過? |
| STORY_C7L1_BEFORE_06 | merlin | worried |  | 因為那個約定,是靠那把劍立的。 |

### `c7l1_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7L1_AFTER_01 | goldie | normal |  | 牠們不是想打架。牠們是迷路了。 |
| STORY_C7L1_AFTER_02 | bulldog | normal |  | 迷路的時候,誰都會心急。 |
| STORY_C7L1_AFTER_03 | narrator |  | c5_prologue_2 | 一根黑羽毛飄下來,上面寫著:「欠債,還光。」 |
| STORY_C7L1_AFTER_04 | goldie | surprised |  | 還光?可是我沒有光可以還呀。 |

### `c7l2_before`:7-2 烏鴉之林:被抓走的烏鴉

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7L2_BEFORE_01 | crow | normal |  | 救命!牠們說我背叛了三次! |
| STORY_C7L2_BEFORE_02 | bulldog | normal |  | 一次是為了香腸。那次我也在場。 |
| STORY_C7L2_BEFORE_03 | crow | normal |  | 另外兩次是餅乾和……更大的餅乾。 |
| STORY_C7L2_BEFORE_04 | merlin | proud |  | 鴉王甚麼都記帳。一筆也不會漏。 |
| STORY_C7L2_BEFORE_05 | goldie | happy |  | 那我們去跟他說,烏鴉是我們的朋友! |

### `c7l2_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7L2_AFTER_01 | narrator |  | teaser_2 | 烏鴉被鴉群叼走了。樹上只剩一頁帳本。 |
| STORY_C7L2_AFTER_02 | goldie | tired |  | 「卡美洛:欠光一道。欠了一整個秋天。」 |
| STORY_C7L2_AFTER_03 | bulldog | serious |  | 大王,劍已經還給湖了。 |
| STORY_C7L2_AFTER_04 | goldie | normal |  | 我知道。可是欠人家的,不能假裝沒有。 |

### `c7_camp1`:第七章營地(7-2 之後;第二部每章只有一次營地)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7_CAMP1_01 | goldie | tired |  | 沒有劍,我是不是當不了國王了? |
| STORY_C7_CAMP1_02 | bulldog | normal |  | 大王,我從來沒有記過誰欠我香腸。 |
| STORY_C7_CAMP1_03 | goldie | surprised |  | 咦?為甚麼不記? |
| STORY_C7_CAMP1_04 | bulldog | happy |  | 因為那些香腸不是借出去的,是送的。 |
| STORY_C7_CAMP1_05 | merlin | proud |  | 嗯。帳本記不了禮物。記住這一句。 |
| STORY_C7_CAMP1_06 | goldie | happy |  | 營火好亮……等一下。營火會發光! |

### `c7l3_before`:7-3 鴉群法庭

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7L3_BEFORE_01 | crow_king | normal |  | 被告:為了零食,背叛三次。認不認? |
| STORY_C7L3_BEFORE_02 | crow | normal |  | 認……可是第四次我沒有走。 |
| STORY_C7L3_BEFORE_03 | crow_king | normal |  | 第四次沒有記在帳上。不算。 |
| STORY_C7L3_BEFORE_04 | goldie | serious |  | 那就現在記。我來當證人! |
| STORY_C7L3_BEFORE_05 | crow_king | angry |  | 沒有劍的小狗,拿甚麼作證? |

### `c7l3_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7L3_AFTER_01 | goldie | normal |  | 烏鴉幫我們看過路,也分過牠的餅乾。 |
| STORY_C7L3_AFTER_02 | crow | normal |  | 那塊餅乾……我本來是想自己吃的。 |
| STORY_C7L3_AFTER_03 | crow_king | normal |  | 哼。帳先放著。債呢?光在哪裡? |
| STORY_C7L3_AFTER_04 | goldie | happy |  | 請到山丘上來。今晚就還給你。 |

### `c7l4_before`:7-4 山丘:鴉王

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7L4_BEFORE_01 | crow_king | angry |  | 山丘是暗的。你在戲弄一位國王。 |
| STORY_C7L4_BEFORE_02 | goldie | normal |  | 我不會讓劍發光。我只有一根樹枝。 |
| STORY_C7L4_BEFORE_03 | crow_king | angry |  | 那就用你的國家來抵債! |
| STORY_C7L4_BEFORE_04 | bulldog | serious |  | 大王,先陪他把氣出完吧。 |
| STORY_C7L4_BEFORE_05 | goldie | happy |  | 好!鴉王,來玩!玩完再看我的光! |

### `c7l4_after`:第七章結局

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7L4_AFTER_01 | narrator |  | c6_prologue_2 | 金毛把樹枝插在山丘上。大家一人點了一盞營火燈。 |
| STORY_C7L4_AFTER_02 | narrator |  |  | 一盞、十盞、一百盞。整座山丘亮得像一顆星。 |
| STORY_C7L4_AFTER_03 | crow_king | surprised |  | ……這不是劍的光。 |
| STORY_C7L4_AFTER_04 | goldie | happy |  | 是大家的光。以後每年秋天都點。 |
| STORY_C7L4_AFTER_05 | crow_king | normal |  | 這一筆,帳上要怎麼記? |
| STORY_C7L4_AFTER_06 | bulldog | happy |  | 不用記。這不是欠的,是送的。 |
| STORY_C7L4_AFTER_07 | narrator |  |  | 鴉王把寫著「卡美洛」的那一頁撕了下來。 |
| STORY_C7L4_AFTER_08 | crow_king | happy |  | 帳本不記禮物。小狗國王,明年見。 |
| STORY_C7L4_AFTER_09 | crow | normal |  | 大王!這次沒有零食,我也想留下來! |

### `c7_teaser`:第八章預告

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7_TEASER_01 | narrator |  | c4_ending_3 | 鴉群回家的那一晚,石陣那邊傳來一聲長長的狼嚎。 |
| STORY_C7_TEASER_02 | mordred | normal |  | ……那個聲音。是教我「最強才配當王」的人。 |

## 23. 第八至十章的對白

第八、九、十章的逐句腳本在各章動工時補進本文件(第 24 至 26 節),寫法與第 22 節相同。大綱以第 19 節為準。

## 24. 第八章「月狼王的嚎叫」對白腳本(定稿,共 54 句;已做進遊戲)

格式同第 22 節。第八章的同伴是貝德維爾與蘭斯洛特;莫德雷德同行(只在對白出現,不是戰鬥同伴);湖中仙女在 8-1、
摩根娜在 8-3 出場。場景沿用第三章的外觀(迷霧湖畔、妖精森林、摩根娜之塔、月光石陣)。
旁白頁沿用既有的繪本插畫(沒有新畫的圖);月狼王頭像由既有頭目圖裁切。

### `c8_prologue`:第八章開場繪本(第八章新遊戲時,8-1 之前)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8_PROLOGUE_01 | narrator |  | ending_3 | 鴉群回家之後,卡美洛的夜晚多了一百盞小燈。 |
| STORY_C8_PROLOGUE_02 | narrator |  | teaser_2 | 可是月光石陣那邊,每晚都傳來狼嚎。 |
| STORY_C8_PROLOGUE_03 | narrator |  | prologue_1 | 很久以前,老國王和月狼王在石陣立過約定。 |
| STORY_C8_PROLOGUE_04 | narrator |  |  | 狼群不越過石陣。條件是:最強的那一個帶領卡美洛。 |
| STORY_C8_PROLOGUE_05 | narrator |  | c6_ending_2 | 劍回到湖裡的那一天,石陣上的月光也熄了。 |

### `c8l1_before`:8-1 迷霧湖畔:湖畔的爪印

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L1_BEFORE_01 | lady_lake | worried |  | 金毛,石陣的月光熄了。狼群正在過來。 |
| STORY_C8L1_BEFORE_02 | goldie | surprised |  | 是因為我把劍還給妳了嗎? |
| STORY_C8L1_BEFORE_03 | lady_lake | normal |  | 劍沒有錯。只是有人還在等一個答案。 |
| STORY_C8L1_BEFORE_04 | mordred | normal |  | ……是我的老師。月狼王。 |
| STORY_C8L1_BEFORE_05 | lancelot | serious |  | 腳印很新。牠們已經到湖邊了。 |

### `c8l1_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L1_AFTER_01 | goldie | normal |  | 這些影子狼只是來探路的。 |
| STORY_C8L1_AFTER_02 | mordred | sad |  | 他教過我:走在最前面的,一定要最強。 |
| STORY_C8L1_AFTER_03 | bulldog | normal |  | 我們大王走在最前面,是因為他跑得最快。 |
| STORY_C8L1_AFTER_04 | goldie | happy |  | 而且前面的樹枝最多! |

### `c8l2_before`:8-2 妖精森林:越界的狼群

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L2_BEFORE_01 | moon_wolf | normal |  | 莫德雷德。你居然在替撿樹枝的狗巡邏? |
| STORY_C8L2_BEFORE_02 | mordred | angry |  | 我是自己要來的。沒有人命令我。 |
| STORY_C8L2_BEFORE_03 | moon_wolf | angry |  | 最強的才配帶路。這是我教你的第一課。 |
| STORY_C8L2_BEFORE_04 | goldie | normal |  | 月狼王先生,你也是迷路了嗎? |
| STORY_C8L2_BEFORE_05 | moon_wolf | normal |  | 我沒有迷路。我來帶我的學生回家。 |

### `c8l2_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L2_AFTER_01 | narrator |  | c3_prologue_1 | 月狼王退回霧裡,只留下一句話。 |
| STORY_C8L2_AFTER_02 | moon_wolf | normal |  | 月亮升到石陣正上方時,讓你們的王一個人來。 |
| STORY_C8L2_AFTER_03 | mordred | sad |  | 他要單挑。輸的那一邊,要跟著贏的走。 |
| STORY_C8L2_AFTER_04 | goldie | surprised |  | 一個人?可是玩要大家一起才好玩呀。 |

### `c8_camp1`:第八章營地(8-2 之後)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8_CAMP1_01 | mordred | normal |  | 那個黑狼紋章,是他給我的。 |
| STORY_C8_CAMP1_02 | mordred | sad |  | 他說:戴著它,就不用等別人選你。 |
| STORY_C8_CAMP1_03 | goldie | normal |  | 那你現在還在等嗎? |
| STORY_C8_CAMP1_04 | mordred | smirk |  | ……你問問題的方式,真的很討厭。 |
| STORY_C8_CAMP1_05 | merlin | proud |  | 老國王從來沒有贏過月狼王。一次也沒有。 |
| STORY_C8_CAMP1_06 | bulldog | happy |  | 可是他們一起嚎過。我在門外聽見的。 |

### `c8l3_before`:8-3 摩根娜之塔:塔下的試煉

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L3_BEFORE_01 | morgana_true | smile |  | 哎呀,整個狼群都圍到我的塔下來了。 |
| STORY_C8L3_BEFORE_02 | lancelot | serious |  | 牠們在等月亮。也在等我們犯錯。 |
| STORY_C8L3_BEFORE_03 | mordred | angry |  | 讓我去。我的老師,我自己面對。 |
| STORY_C8L3_BEFORE_04 | goldie | normal |  | 不行。你已經不是一個人了。 |
| STORY_C8L3_BEFORE_05 | bulldog | serious |  | 圓桌的規矩:要去,就一起去。 |

### `c8l3_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L3_AFTER_01 | mordred | normal |  | 牠們……讓路了。 |
| STORY_C8L3_AFTER_02 | lancelot | normal |  | 狼只替牠們認可的對手讓路。 |
| STORY_C8L3_AFTER_03 | morgana_true | smile |  | 去吧。月亮快到石陣正上方了。 |
| STORY_C8L3_AFTER_04 | goldie | happy |  | 走!大家一起去,一個也不能少! |

### `c8l4_before`:8-4 月光石陣:月狼王

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L4_BEFORE_01 | moon_wolf | angry |  | 我說過:一個人來。 |
| STORY_C8L4_BEFORE_02 | goldie | normal |  | 我是一個人來的。他們是自己跟來的。 |
| STORY_C8L4_BEFORE_03 | moon_wolf | normal |  | 那就證明給我看。你憑甚麼走在最前面? |
| STORY_C8L4_BEFORE_04 | mordred | angry |  | 老師!這一場,我站在他這一邊! |
| STORY_C8L4_BEFORE_05 | goldie | happy |  | 月狼王,來玩!贏的人教輸的人嚎! |

### `c8l4_after`:第八章結局

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L4_AFTER_01 | narrator |  | c6_prologue_2 | 金毛仰起頭,對著月亮嚎了一聲。難聽極了。 |
| STORY_C8L4_AFTER_02 | narrator |  |  | 貝德維爾跟著嚎。蘭斯洛特也嚎。沒有一個在調上。 |
| STORY_C8L4_AFTER_03 | moon_wolf | happy |  | 哈哈哈!我一百年沒聽過這麼難聽的嚎叫! |
| STORY_C8L4_AFTER_04 | moon_wolf | normal |  | 狼群也不是最強的那一隻在帶。 |
| STORY_C8L4_AFTER_05 | moon_wolf | happy |  | 是嚎得最難聽,大家還願意跟著嚎的那一隻。 |
| STORY_C8L4_AFTER_06 | mordred | normal |  | 老師。這個紋章,還給你。 |
| STORY_C8L4_AFTER_07 | mordred | smirk |  | 這一次是我自己選的。不是等著被選。 |
| STORY_C8L4_AFTER_08 | moon_wolf | normal |  | 石陣裡你的位子,我替你留著。想嚎就回來。 |
| STORY_C8L4_AFTER_09 | goldie | happy |  | 約定改一下:誰想嚎,就一起嚎! |

### `c8_teaser`:第九章預告

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8_TEASER_01 | narrator |  | teaser_3 | 那一晚,湖面浮起一顆顆發光的泡泡。 |
| STORY_C8_TEASER_02 | lady_lake | worried |  | 是里昂尼斯的泡泡……水母女皇快撐不住了。 |

## 25. 第九章「水母女皇與泡泡之國」對白腳本(定稿,共 54 句;已做進遊戲)

格式同第 22 節。第九章的同伴是貝德維爾與崔斯坦;章魚王帶路(只在對白出現)。場景沿用第四章的外觀(黃金海灘、珊瑚礁、
沉沒之城、沉沒宮殿)。旁白頁沿用既有的繪本插畫(沒有新畫的圖);水母女皇頭像由既有頭目圖裁切。

### `c9_prologue`:第九章開場繪本(第九章新遊戲時,9-1 之前)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9_PROLOGUE_01 | narrator |  | c3_ending_3 | 狼群學會新的嚎法之後,邊境安靜了三天。 |
| STORY_C9_PROLOGUE_02 | narrator |  | c4_prologue_1 | 第四天,湖面、井裡、連湯碗裡,都冒出發光的泡泡。 |
| STORY_C9_PROLOGUE_03 | narrator |  | prologue_1 | 很久以前,老國王把劍鞘的魔法借給了里昂尼斯。 |
| STORY_C9_PROLOGUE_04 | narrator |  |  | 魔法撐著一個大泡泡。泡泡裡,住著整個海底的居民。 |
| STORY_C9_PROLOGUE_05 | narrator |  | c6_ending_2 | 劍回到湖裡之後,泡泡一天比一天薄。 |

### `c9l1_before`:9-1 黃金海灘:滿地的泡泡

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L1_BEFORE_01 | tristan | surprised |  | 海灘上全是泡泡!連我的豎琴裡都有! |
| STORY_C9L1_BEFORE_02 | merlin | worried |  | 那是里昂尼斯的求救信號。大泡泡在漏氣。 |
| STORY_C9L1_BEFORE_03 | goldie | normal |  | 泡泡破掉的話,裡面的大家會怎樣? |
| STORY_C9L1_BEFORE_04 | merlin | worried |  | 會濕掉。全部。包括他們的床。 |
| STORY_C9L1_BEFORE_05 | goldie | serious |  | 那不行!睡覺的地方不可以濕! |

### `c9l1_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L1_AFTER_01 | bulldog | normal |  | 螃蟹們不是來打架的。牠們在搬家。 |
| STORY_C9L1_AFTER_02 | tristan | serious |  | 連螃蟹都往岸上逃……下面一定很糟。 |
| STORY_C9L1_AFTER_03 | kraken | normal |  | 金毛!這邊!我載你們下去! |
| STORY_C9L1_AFTER_04 | goldie | happy |  | 章魚王!你的觸手剛好當滑梯! |

### `c9l2_before`:9-2 珊瑚礁:不睡覺的女皇

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L2_BEFORE_01 | kraken | normal |  | 女皇一個人在外面擋著海,一百天沒睡了。 |
| STORY_C9L2_BEFORE_02 | goldie | surprised |  | 一百天?我一天要睡三次耶! |
| STORY_C9L2_BEFORE_03 | jellyfish_queen | angry |  | 誰在那裡吵?陸上的,回去!這裡不需要你們。 |
| STORY_C9L2_BEFORE_04 | tristan | normal |  | 女皇陛下,我們是來幫忙的。 |
| STORY_C9L2_BEFORE_05 | jellyfish_queen | angry |  | 幫忙?上一個說要幫忙的,把劍丟回湖裡了! |

### `c9l2_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L2_AFTER_01 | narrator |  | teaser_3 | 女皇的觸手一直舉著。放下一根,泡泡就凹下去一塊。 |
| STORY_C9L2_AFTER_02 | jellyfish_queen | sleepy |  | 我沒有累。我只是……讓眼睛休息一下。 |
| STORY_C9L2_AFTER_03 | goldie | normal |  | 妳舉著的那些,可以分我們一根嗎? |
| STORY_C9L2_AFTER_04 | jellyfish_queen | angry |  | 不行!你們舉不好!這是我的工作! |

### `c9_camp1`:第九章營地(9-2 之後)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9_CAMP1_01 | tristan | normal |  | 我小時候住在海邊,聽過里昂尼斯的搖籃曲。 |
| STORY_C9_CAMP1_02 | tristan | happy |  | 歌詞是:泡泡要大家一起吹,才不會破。 |
| STORY_C9_CAMP1_03 | bulldog | serious |  | 她不是不要幫忙。她是怕一放手,就全塌了。 |
| STORY_C9_CAMP1_04 | goldie | normal |  | 我懂。我叼著太多樹枝的時候,也不敢張嘴。 |
| STORY_C9_CAMP1_05 | merlin | proud |  | 這大概是老夫聽過最準確的比喻。 |
| STORY_C9_CAMP1_06 | goldie | happy |  | 所以要有人先幫她接住一根! |

### `c9l3_before`:9-3 沉沒之城:泡泡的裂縫

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L3_BEFORE_01 | kraken | normal |  | 糟了!泡泡頂上裂了一條縫! |
| STORY_C9L3_BEFORE_02 | jellyfish_queen | angry |  | 都是你們吵的!走開,我自己補! |
| STORY_C9L3_BEFORE_03 | goldie | serious |  | 貝德維爾,盾牌頂住那邊!崔斯坦,吹氣! |
| STORY_C9L3_BEFORE_04 | tristan | surprised |  | 用豎琴吹?……好吧,用嘴巴! |
| STORY_C9L3_BEFORE_05 | bulldog | happy |  | 末將頂住了!泡泡好軟! |

### `c9l3_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L3_AFTER_01 | narrator |  | c4_ending_1 | 裂縫合起來了。這一次,不是女皇一個人補的。 |
| STORY_C9L3_AFTER_02 | jellyfish_queen | normal |  | ……你們舉得,還可以。 |
| STORY_C9L3_AFTER_03 | goldie | happy |  | 那妳可以放下一根觸手了嗎? |
| STORY_C9L3_AFTER_04 | jellyfish_queen | angry |  | 得寸進尺!要我放手,先贏過我再說! |

### `c9l4_before`:9-4 沉沒宮殿:水母女皇

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L4_BEFORE_01 | jellyfish_queen | angry |  | 我撐了一百天。憑甚麼相信你們撐得住? |
| STORY_C9L4_BEFORE_02 | goldie | normal |  | 不用相信我一個。妳看後面。 |
| STORY_C9L4_BEFORE_03 | tristan | happy |  | 岸上的大家,也都在吹泡泡了喔! |
| STORY_C9L4_BEFORE_04 | jellyfish_queen | sleepy |  | 我……才沒有想睡…… |
| STORY_C9L4_BEFORE_05 | goldie | happy |  | 女皇陛下,來玩!輸的人要去睡午覺! |

### `c9l4_after`:第九章結局

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L4_AFTER_01 | narrator |  | c4_ending_1 | 女皇輸了。她放下第一根觸手。泡泡沒有塌。 |
| STORY_C9L4_AFTER_02 | narrator |  |  | 螃蟹、小水母、章魚王、圓桌騎士,全都在吹。 |
| STORY_C9L4_AFTER_03 | jellyfish_queen | normal |  | 泡泡……比我一個人撐的時候還要圓。 |
| STORY_C9L4_AFTER_04 | kraken | normal |  | 女皇,妳的床,我一直幫妳鋪著。 |
| STORY_C9L4_AFTER_05 | jellyfish_queen | sleepy |  | 那我就……只睡一下下…… |
| STORY_C9L4_AFTER_06 | narrator |  | c4_ending_2 | 她睡了整整三天。泡泡一次也沒有破。 |
| STORY_C9L4_AFTER_07 | goldie | normal |  | 守護大家,不是一個人不睡覺。 |
| STORY_C9L4_AFTER_08 | goldie | happy |  | 是大家輪流睡覺! |
| STORY_C9L4_AFTER_09 | merlin | proud |  | 新的約定:里昂尼斯的泡泡,大家輪流吹。 |

### `c9_teaser`:第十章預告

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9_TEASER_01 | narrator |  | teaser_1 | 回到卡美洛的那一晚,圓桌的桌面是燙的。 |
| STORY_C9_TEASER_02 | merlin | worried |  | 桌子底下……有東西醒了。是藍色的火。 |

## 26. 第十章「蒼焰與空盔甲」對白腳本(定稿,共 57 句;已做進遊戲)

格式同第 22 節。第十章是全劇的結局:空盔甲的信、蒼焰成為圓桌的爐火、四位舊王入座;`c10_teaser` 是終幕(結算之後、製作名單之前)。
旁白頁沿用既有的繪本插畫(沒有新畫的圖);蒼焰蜥王頭像由既有頭目圖裁切。
場景:城堡中庭 → 王家圖書館 → 地底的門(阿瓦隆之門的景)→ 水晶洞窟;外觀與音樂借第二章(原先規劃借第三章,
因為故事從卡美洛城裡往地底走,改借城堡的第二章)。同伴是貝德維爾與高文;最後一關蘭斯洛特、崔斯坦也到齊。
結局插畫 `c6_ending_3` 是第一部畫好的圓桌大廳(畫裡沒有蒼焰與四位舊王,他們只在對白裡入座)。

### `c10_prologue`:第十章開場繪本(第十章新遊戲時,10-1 之前)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10_PROLOGUE_01 | narrator |  | teaser_1 | 圓桌的桌面一天比一天燙。連金毛的碗都放不住。 |
| STORY_C10_PROLOGUE_02 | narrator |  | prologue_1 | 很久以前,老國王和地底的蒼焰立過最後一個約定。 |
| STORY_C10_PROLOGUE_03 | narrator |  |  | 圓桌是蓋子。石中劍,是壓住蓋子的那根釘。 |
| STORY_C10_PROLOGUE_04 | narrator |  | c6_ending_2 | 劍回到湖裡之後,蓋子下面的藍色火焰慢慢醒了。 |
| STORY_C10_PROLOGUE_05 | narrator |  | ending_1 | 通往地底的門前,站著一副很眼熟的空盔甲。 |

### `c10l1_before`:10-1 城堡中庭:發燙的城

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L1_BEFORE_01 | merlin | worried |  | 蒼焰是最老的火。沒有人陪,它就越燒越旺。 |
| STORY_C10L1_BEFORE_02 | gawain | serious |  | 城裡的井水都變溫泉了。再燙下去,麵包會烤焦。 |
| STORY_C10L1_BEFORE_03 | goldie | surprised |  | 麵包烤焦?這是國家大事! |
| STORY_C10L1_BEFORE_04 | lancelot | serious |  | 火蜥蜴從地板縫裡跑出來了。先守住中庭。 |

### `c10l1_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L1_AFTER_01 | bulldog | normal |  | 這些小火蜥蜴不兇。牠們只是在找出口。 |
| STORY_C10L1_AFTER_02 | goldie | normal |  | 梅林,圓桌底下到底有甚麼? |
| STORY_C10L1_AFTER_03 | merlin | worried |  | 老國王只交代過老夫一句:「別帶劍下去。」 |
| STORY_C10L1_AFTER_04 | mordred | normal |  | ……他也沒有告訴我。原來不是只瞞著我一個。 |

### `c10l2_before`:10-2 王家圖書館:書架後的樓梯

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L2_BEFORE_01 | merlin | normal |  | 圖書館的地板下,有一道往下的樓梯。 |
| STORY_C10L2_BEFORE_02 | morgana_true | smile |  | 我找了這麼多年的秘密,原來就在書架後面。 |
| STORY_C10L2_BEFORE_03 | lady_lake | normal |  | 劍在我的湖裡睡著。它說:這一次不要叫醒它。 |
| STORY_C10L2_BEFORE_04 | goldie | normal |  | 好。那我們就不帶劍下去。 |

### `c10l2_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L2_AFTER_01 | narrator |  | ending_1 | 樓梯的盡頭有一扇門。門前站著一副空盔甲。 |
| STORY_C10L2_AFTER_02 | goldie | surprised |  | 黑騎士先生?你不是在橋上嗎? |
| STORY_C10L2_AFTER_03 | black_knight | normal |  | ……帶劍者,不得通過。 |
| STORY_C10L2_AFTER_04 | bulldog | serious |  | 大王手上沒有劍!……大王,樹枝先放下。 |

### `c10_camp1`:第十章營地(10-2 之後)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10_CAMP1_01 | gawain | normal |  | 那副盔甲是老國王的。我認得肩膀上的凹痕。 |
| STORY_C10_CAMP1_02 | bulldog | happy |  | 那是末將小時候撞的。老國王一直沒有修。 |
| STORY_C10_CAMP1_03 | mordred | sad |  | 他寧願把盔甲留在這裡守門,也不告訴任何人。 |
| STORY_C10_CAMP1_04 | goldie | normal |  | 也許他不是不說。是還沒等到可以說的人。 |
| STORY_C10_CAMP1_05 | merlin | proud |  | 金毛,明天你要空著手進去。怕嗎? |
| STORY_C10_CAMP1_06 | goldie | happy |  | 不怕!空著手,才能握手呀! |

### `c10l3_before`:10-3 地底的門:空盔甲

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L3_BEFORE_01 | black_knight | normal |  | 帶劍者,不得通過。帶著害怕的,也不得通過。 |
| STORY_C10L3_BEFORE_02 | lancelot | serious |  | 那我們要怎麼證明? |
| STORY_C10L3_BEFORE_03 | goldie | normal |  | 像平常一樣呀。黑騎士先生,來玩! |
| STORY_C10L3_BEFORE_04 | black_knight | normal |  | ……「玩」。這個字,我等了很久。 |

### `c10l3_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L3_AFTER_01 | narrator |  | ending_1 | 盔甲跪了下來。胸甲打開,裡面只有一封信。 |
| STORY_C10L3_AFTER_02 | merlin | surprised |  | 是老國王的字。 |
| STORY_C10L3_AFTER_03 | narrator |  | prologue_1 | 「我去阿瓦隆,不是去休息。」 |
| STORY_C10L3_AFTER_04 | narrator |  |  | 「拿劍的國王,沒辦法跟火做朋友。」 |
| STORY_C10L3_AFTER_05 | narrator |  |  | 「我在等一個只會玩的。」 |
| STORY_C10L3_AFTER_06 | mordred | sad |  | ……他等的不是最強的。從來都不是。 |

### `c10l4_before`:10-4 水晶洞窟:蒼焰蜥王

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L4_BEFORE_01 | azure_salamander | normal |  | ……一百年了。……終於有人下來。 |
| STORY_C10L4_BEFORE_02 | azure_salamander | normal |  | ……劍呢。……你們是來換一根新釘子的嗎。 |
| STORY_C10L4_BEFORE_03 | goldie | normal |  | 沒有劍。我把它還回去了。 |
| STORY_C10L4_BEFORE_04 | azure_salamander | surprised |  | ……沒有劍。……那你拿甚麼壓住我。 |
| STORY_C10L4_BEFORE_05 | goldie | happy |  | 不壓!蒼焰先生,來玩!玩累了,就上來坐! |

### `c10l4_after`:第十章結局(全劇的結局)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L4_AFTER_01 | narrator |  | c6_prologue_2 | 蒼焰蜥王玩到連火焰都變成了暖暖的顏色。 |
| STORY_C10L4_AFTER_02 | azure_salamander | happy |  | ……一百年。……沒有人問過我,要不要上去。 |
| STORY_C10L4_AFTER_03 | goldie | normal |  | 圓桌還有位子。你坐中間,大家就不會冷。 |
| STORY_C10L4_AFTER_04 | narrator |  | c6_ending_3 | 那一天,蒼焰走上樓梯,成了圓桌中央的爐火。 |
| STORY_C10L4_AFTER_05 | narrator |  |  | 鴉王來了。月狼王來了。水母女皇裝在大泡泡裡,也來了。 |
| STORY_C10L4_AFTER_06 | crow_king | happy |  | 這張桌子,沒有欠任何人。我查過帳了。 |
| STORY_C10L4_AFTER_07 | moon_wolf | happy |  | 位子不是照強弱排的。很好。 |
| STORY_C10L4_AFTER_08 | jellyfish_queen | sleepy |  | 這裡好暖……我再睡一下下…… |
| STORY_C10L4_AFTER_09 | mordred | smirk |  | 沒有劍的國王。……虧你想得出來。 |
| STORY_C10L4_AFTER_10 | lady_lake | smile |  | 劍在湖底睡得很好。它說,這張桌子比它管用。 |
| STORY_C10L4_AFTER_11 | merlin | proud |  | 老國王等的,就是這一天。 |
| STORY_C10L4_AFTER_12 | goldie | happy |  | 桌子夠大,就不需要劍!……可以開飯了嗎? |

### `c10_teaser`:終幕(第十章結算之後、製作名單之前)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10_TEASER_01 | narrator |  | round_table_homecoming.webp | 很久以後,卡美洛的孩子們這樣說故事: |
| STORY_C10_TEASER_02 | narrator |  |  | 從前有一位國王。他沒有劍,只有一張很大的桌子。 |
| STORY_C10_TEASER_03 | narrator |  |  | 還有一根,他怎麼也不肯放下的樹枝。 |
