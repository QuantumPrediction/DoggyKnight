# 《金毛騎士》故事設定與對白(第一章「石中劍」、第二章「圓桌騎士」、第三章「湖中仙女」、第四章「沉沒之國」、第五章「紅龍與白龍」、第六章「卡姆蘭之戰」)

版本:v2.3,2026-11-16,整合工作階段撰寫。擁有人要求「故事要夠豐富、好玩」。

本文件是故事的唯一依據:角色設定(C 線畫頭像與插畫)、對白腳本(B 線轉成 `data/story/*.tres`,D 線在營地播放)。對白文字全部在 `i18n/story.csv`,鍵名與下表一致。改對白只改 `i18n/story.csv`;改次序或說話者要同時改本文件與 `data/story/`。

> **2026-12-17 十章故事重編**(擁有人要求「劇情太簡單,重新編寫第一至十章」):主線改成一個貫穿十章的謎題——
> **「那根樹枝是誰丟的?」** 總綱、三幕結構與每一條「先埋、後收」的線見
> `docs/requests/20261217-INT-story-recompose.md`。十章 140 段對白全部重寫(747 句,三語);關卡、頭目、場景、
> 插畫與數值不變。本文件第 2、9、14、19、21 節已改寫成新劇情;各章對白表格的最後一欄是繁體中文定稿。
> 第一章現在照實際演出次序寫:開場繪本 2 句 → 1-1 前 2 句 → 打完第一場才講石中劍的來歷。

## 1. 基調

- 亞瑟王傳說(公有領域)的狗狗版:可愛、溫暖、帶點傻氣的幽默,但主線認真。
- 對白短:每句不超過 26 個中文字,手機上一頁就讀完;每段 2 至 7 句,隨時可以跳過。
- 狗不會受傷:任何畫面都不可以有血或受傷;黑騎士是「空盔甲」,倒下時散成碎片。
- **原創設計**:不要模仿任何電影或動畫版本的亞瑟王、梅林或石中劍(例如不要讓梅林有貓頭鷹助手、不要用「此路不通」之類的著名台詞)。

## 2. 世界

狗狗的王國「卡美洛」的老國王去了阿瓦隆,沒說為甚麼,也沒說誰來接位。第二天,城外山丘上多了一塊石頭,插著他的劍:
「拔出此劍者,即為卡美洛之王。」驕傲的騎士排隊拔了三年,劍一動也不動——直到一隻追樹枝的金毛尋回犬,把劍柄當成樹枝咬了出來。

**沒有誰看見那根樹枝是誰丟的。** 這是全劇的謎題。真相分三層揭開:

1. 老國王是靠那把劍治國的:他用劍和邊境四位舊王立約,把說「桌子不需要劍」的摩根娜趕出圓桌,把蒼焰壓在圓桌底下。
2. 石頭上還有第二行字,藏在青苔下:**「放得下此劍者,才是王。」** 石頭只對「不想要劍」的放手,所以最努力的莫德雷德永遠拔不出來。
3. 梅林照老國王的吩咐,在山丘上丟了三年樹枝,等一隻「只會玩」的狗。金毛不是被劍選中的;他是唯一一個沒有把劍當成劍的。

狐狸女巫摩根娜一路阻止金毛帶劍進城,不是要搶王國,而是不想再有一位「戴上王冠就背起老國王舊帳」的國王。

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

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_PROLOGUE_01 | narrator |  | prologue_4 | 山丘上,一根樹枝飛過清晨的天空…… |
| STORY_PROLOGUE_02 | narrator |  |  | 金毛追上去,一口咬住的,卻是劍柄! |

### `l1_before`:1-1 開打前

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_L1_BEFORE_01 | merlin | surprised |  | 拔、拔出來了?!那可是石中劍啊! |
| STORY_L1_BEFORE_02 | merlin | normal |  | 稻草人來了!拖動走位,放手揮劍! |

### `l1_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_L1_AFTER_01 | merlin | normal |  | 做得好!這些稻草人,是被誰施了魔法。 |
| STORY_L1_AFTER_02 | goldie | happy |  | 汪!這根樹枝好重,還會發光! |
| STORY_L1_AFTER_03 | merlin | proud |  | 那不是樹枝。老夫是魔法師梅林,聽好了。 |
| STORY_L1_AFTER_04 | narrator |  | prologue_1 | 老國王去了阿瓦隆。沒說為甚麼,也沒說誰來接。 |
| STORY_L1_AFTER_05 | narrator |  | prologue_2 | 第二天,山丘上多了一塊石頭,插著他的劍。 |
| STORY_L1_AFTER_06 | narrator |  |  | 石上刻著:「拔出此劍者,即為卡美洛之王。」 |
| STORY_L1_AFTER_07 | narrator |  | prologue_3 | 驕傲的騎士排隊來拔。三年了,劍一動也不動。 |
| STORY_L1_AFTER_08 | narrator |  | prologue_4 | 直到今天早上。沒有誰看見,樹枝是誰丟的。 |
| STORY_L1_AFTER_09 | goldie | surprised |  | 所以我是國王?……那可以丟給我撿嗎? |
| STORY_L1_AFTER_10 | merlin | worried |  | 當然不行!滿月之前,要把劍帶到圓桌。 |
| STORY_L1_AFTER_11 | goldie | normal |  | 梅林爺爺,青苔下面好像還有一行字耶。 |
| STORY_L1_AFTER_12 | merlin | surprised |  | 那、那個不重要!快走快走! |

### `l2_before`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_L2_BEFORE_01 | goldie | happy |  | 好香的麥田! |
| STORY_L2_BEFORE_02 | merlin | worried |  | 小心,天上的烏鴉一直在偷看我們。 |
| STORY_L2_BEFORE_03 | crow | normal |  | 嘎——!看到了,看到了!劍出來了! |
| STORY_L2_BEFORE_04 | merlin | normal |  | 烏鴉俯衝前會先畫出紅線,看到紅線就快閃開! |

### `l2_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_L2_AFTER_01 | goldie | tired |  | 跑了一整天……肚子好餓。 |
| STORY_L2_AFTER_02 | merlin | worried |  | 滿月一過,石頭會把劍收回去。不能停太久。 |
| STORY_L2_AFTER_03 | merlin | normal |  | 不過天黑了。今晚就在這裡紮營吧。 |

### `camp1`:第一次營地(D 線,進營地時播放一次)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_CAMP1_01 | merlin | proud |  | 看!這張圓桌是老夫的寶貝。 |
| STORY_CAMP1_02 | merlin | proud |  | 圓的桌子沒有上座。誰坐下來,都一樣大。 |
| STORY_CAMP1_03 | merlin | normal |  | 對了,當國王要先讀完《王室守則》。 |
| STORY_CAMP1_04 | goldie | surprised |  | 這……這卷東西也太長了吧! |
| STORY_CAMP1_05 | merlin | normal |  | 向下拉卷軸,看到墨水漬就停一下。拉得越長越好! |

### `l3_before`:貝德維爾登場

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_L3_BEFORE_01 | bulldog | serious |  | 站住!誰敢拿那把劍——咦?金毛? |
| STORY_L3_BEFORE_02 | goldie | happy |  | 貝德維爾! |
| STORY_L3_BEFORE_03 | merlin | surprised |  | 你們認識? |
| STORY_L3_BEFORE_04 | goldie | happy |  | 小時候一起偷吃香腸的好朋友! |
| STORY_L3_BEFORE_05 | bulldog | serious |  | 那把劍我拔過三次。第三次還閃到腰。 |
| STORY_L3_BEFORE_06 | bulldog | serious |  | 你居然……算了。我的盾就為你而舉! |
| STORY_L3_BEFORE_07 | merlin | normal |  | 小心,稻草人帶了弓箭!看到紅線就換個位置。 |

### `l3_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_L3_AFTER_01 | bulldog | normal |  | 奇怪。這些稻草人不搶劍,只是擋路。 |
| STORY_L3_AFTER_02 | merlin | worried |  | ……我聞到一股熟悉的狐狸魔法。 |
| STORY_L3_AFTER_03 | goldie | normal |  | 梅林爺爺認識那隻狐狸嗎? |
| STORY_L3_AFTER_04 | merlin | worried |  | 老夫……忘了。年紀大了,忘了。 |

### `l4_before`:稻草人隊長

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_L4_BEFORE_01 | bulldog | serious |  | 不好,我們被包圍了! |
| STORY_L4_BEFORE_02 | scarecrow_captain | angry |  | 沙沙……摩根娜大人有令:那把劍,不准進城! |
| STORY_L4_BEFORE_03 | goldie | serious |  | 這是我撿到的!我要帶它去圓桌! |
| STORY_L4_BEFORE_04 | bulldog | happy |  | 說得好!金毛,上吧! |

### `l4_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_L4_AFTER_01 | merlin | worried |  | 隊長身上有紫色羽毛……是摩根娜的記號。 |
| STORY_L4_AFTER_02 | bulldog | serious |  | 狐狸女巫摩根娜?她不是要搶王國嗎? |
| STORY_L4_AFTER_03 | bulldog | normal |  | 那她怎麼說「不准進城」,不說「交出來」? |
| STORY_L4_AFTER_04 | merlin | normal |  | ……今晚先休息。明天要穿過烏鴉之林。 |

### `camp2`:第二次營地

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_CAMP2_01 | bulldog | normal |  | 金毛……你真的想當國王嗎? |
| STORY_CAMP2_02 | goldie | normal |  | 我只想大家都可以安心地玩撿樹枝。 |
| STORY_CAMP2_03 | bulldog | normal |  | 老實說,你拔出來的時候,我有點不服氣。 |
| STORY_CAMP2_04 | goldie | surprised |  | 那現在呢? |
| STORY_CAMP2_05 | bulldog | happy |  | 現在覺得幸好是你。換成我,早拿去換香腸了。 |
| STORY_CAMP2_06 | merlin | proud |  | 圓桌今晚多了一位騎士呢。 |

### `l5_before`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_L5_BEFORE_01 | merlin | normal |  | 穿過這片森林,就是通往卡美洛的石橋。 |
| STORY_L5_BEFORE_02 | crow | normal |  | 嘎嘎!摩根娜大人有令,誰都不准過! |
| STORY_L5_BEFORE_03 | crow | normal |  | 要是讓我們大王知道我在這裡打工…… |
| STORY_L5_BEFORE_04 | goldie | happy |  | 你在打工?那我用餅乾請你讓路好不好? |
| STORY_L5_BEFORE_05 | crow | normal |  | 嘎?……先、先打完再說! |
| STORY_L5_BEFORE_06 | bulldog | serious |  | 小心那些發藍光的空盔甲,牠們推不動! |

### `l5_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_L5_AFTER_01 | crow | normal |  | 嘎……餅乾收到。我甚麼都沒看見。 |
| STORY_L5_AFTER_02 | goldie | surprised |  | 看!是卡美洛城! |
| STORY_L5_AFTER_03 | merlin | worried |  | 可是橋上……有甚麼在等著我們。 |

### `l6_before`:黑騎士

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_L6_BEFORE_01 | black_knight | normal |  | ……此橋,由我守護。 |
| STORY_L6_BEFORE_02 | black_knight | normal |  | 帶劍者,先勝過我。 |
| STORY_L6_BEFORE_03 | bulldog | serious |  | 牠衝過來時,叫我架盾! |
| STORY_L6_BEFORE_04 | goldie | serious |  | 汪! |

### `l6_after`:結局

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_L6_AFTER_01 | narrator |  | ending_1 | 黑騎士倒下了。金毛沒有再揮劍,先伸出了爪子。 |
| STORY_L6_AFTER_02 | black_knight | normal |  | ……你沒有補上最後一劍。……過。 |
| STORY_L6_AFTER_03 | narrator |  |  | 盔甲散落一地——裡面空空如也。 |
| STORY_L6_AFTER_04 | merlin | worried |  | 盔甲裡誰也沒有。只有一縷紫色的魔法。 |
| STORY_L6_AFTER_05 | morgana | smirk | ending_2 | 呵呵……被寶劍選中的小狗嗎? |
| STORY_L6_AFTER_06 | morgana | smirk |  | 小狗,你問過那根樹枝是誰丟的嗎? |
| STORY_L6_AFTER_07 | goldie | surprised |  | 咦?樹枝不是自己飛的嗎? |
| STORY_L6_AFTER_08 | narrator |  | ending_3 | 月亮還沒有圓。城門打開,狗狗們歡呼著迎接他。 |
| STORY_L6_AFTER_09 | merlin | proud |  | 黃金騎士,歡迎來到卡美洛! |
| STORY_L6_AFTER_10 | goldie | happy |  | ……那現在可以玩撿樹枝了嗎? |

### `teaser`:第二章預告（第一章結算之後）

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_TEASER_01 | narrator |  | teaser_1 | 可是第二天早上,全城沒有一隻狗醒來。 |
| STORY_TEASER_02 | narrator |  |  | 第二章「圓桌騎士」已經開啟! |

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
| 1 | 石中劍 | 金毛把劍當樹枝咬了出來;滿月之前要把劍帶到圓桌。一路上的敵人不搶劍,只是「不准劍進城」 | 黑騎士(中頭目:稻草人隊長) | 貝德維爾(1-3 起) |
| 2 | 圓桌騎士 | 全城中了午睡咒,卻沒有一隻狗受傷;書庫裡《老國王的約定》被撕光;綠騎士留下「一年又一天」的約 | 綠騎士(中頭目:石像鬼統領) | 蘭斯洛特(2-3 起) |
| 3 | 湖中仙女 | 梅林被帶走;湖只回答「問對的問題」;摩根娜要的不是王國,是「別戴那頂王冠」 | 摩根娜(中頭目:幻影黑騎士) | (貝德維爾與蘭斯洛特一起) |

**第一幕的意思**:金毛以為自己是「被選上的狗」。摩根娜不是壞人:圓桌是她和梅林一起做的,她因為一句真話被趕走。
金毛沒有趕走她,而是邀請她一起玩撿樹枝;梅林一直把她的椅子收在閣樓。她送的賀禮是一句話:「帳單會來的。」
黑騎士的空盔甲不是她派的——「那副盔甲在等別人」(第十章收)。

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

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2_PROLOGUE_01 | narrator |  | c2_prologue_1 | 黃金騎士進城的第二天,卡美洛安靜得出奇。 |
| STORY_C2_PROLOGUE_02 | narrator |  |  | 一夜之間,紫色的荊棘爬滿了城牆。 |
| STORY_C2_PROLOGUE_03 | narrator |  | c2_prologue_2 | 圓桌旁的騎士們,全都趴在桌上呼呼大睡。 |
| STORY_C2_PROLOGUE_04 | narrator |  |  | 這是摩根娜的「百年午睡咒」。 |
| STORY_C2_PROLOGUE_05 | narrator |  |  | 圓桌要坐滿清醒的騎士,才能舉行加冕禮。 |
| STORY_C2_PROLOGUE_06 | narrator |  | c2_prologue_1 | 奇怪的是:沒有一隻狗受傷。連麵包都還是熱的。 |

### `c2l1_before`:2-1 城下町

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2L1_BEFORE_01 | goldie | surprised |  | 大家怎麼都睡在街上? |
| STORY_C2L1_BEFORE_02 | merlin | worried |  | 是午睡咒……連麵包師傅都睡著了。 |
| STORY_C2L1_BEFORE_03 | bulldog | serious |  | 有東西從屋頂飛下來了! |
| STORY_C2L1_BEFORE_04 | merlin | normal |  | 是石像鬼!變成石頭時打不動,等牠變回來! |

### `c2l1_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2L1_AFTER_01 | goldie | normal |  | 石像鬼本來是守護城堡的吧? |
| STORY_C2L1_AFTER_02 | merlin | worried |  | 對。牠們只聽老國王的命令……照理說。 |
| STORY_C2L1_AFTER_03 | bulldog | normal |  | 睡著的大家身上,都蓋了小毯子。誰蓋的? |
| STORY_C2L1_AFTER_04 | bulldog | serious |  | 先去中庭!騎士們都在城堡裡。 |

### `c2l2_before`:2-2 城堡中庭:蘭斯洛特登場

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2L2_BEFORE_01 | lancelot | serious |  | 站住!擅闖城堡的是誰? |
| STORY_C2L2_BEFORE_02 | goldie | happy |  | 我是金毛!我來叫醒大家! |
| STORY_C2L2_BEFORE_03 | lancelot | serious |  | 拔出石中劍的,竟然是一隻追樹枝的狗? |
| STORY_C2L2_BEFORE_04 | bulldog | serious |  | 喂!蘭斯洛特,說話客氣點! |
| STORY_C2L2_BEFORE_05 | lancelot | normal |  | 那就讓我看看你的本事。清掉中庭的敵人吧! |

### `c2l2_after`:蘭斯洛特加入(2-3 起成為第二位同伴)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2L2_AFTER_01 | lancelot | surprised |  | 竟然……比我還快? |
| STORY_C2L2_AFTER_02 | goldie | happy |  | 因為我每天都追樹枝! |
| STORY_C2L2_AFTER_03 | lancelot | normal |  | 那把劍我拔了一百次。每天清晨都去。 |
| STORY_C2L2_AFTER_04 | lancelot | serious |  | 你拔出來的那天,山丘上只有我。沒有誰在丟樹枝。 |
| STORY_C2L2_AFTER_05 | merlin | worried |  | 咳、咳咳!書庫!我們該去書庫了! |
| STORY_C2L2_AFTER_06 | lancelot | happy |  | ……哼。我的長槍,先借給你。 |

### `c2_camp1`:第二章第一次營地

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2_CAMP1_01 | lancelot | normal |  | 我在山丘守了一夜,沒睡午覺,所以沒有中咒。 |
| STORY_C2_CAMP1_02 | bulldog | happy |  | 原來不睡午覺也有好處…… |
| STORY_C2_CAMP1_03 | goldie | tired |  | 可是午覺很舒服啊。 |
| STORY_C2_CAMP1_04 | lancelot | serious |  | 這個咒不傷誰,還替大家蓋毯子。不像要搶王國。 |
| STORY_C2_CAMP1_05 | merlin | normal |  | 書庫裡應該有解咒的方法。明天去找找。 |

### `c2l3_before`:2-3 王家書庫

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2L3_BEFORE_01 | merlin | surprised |  | 不得了,書本自己飛起來了! |
| STORY_C2L3_BEFORE_02 | lancelot | serious |  | 魔法書會射出光球,別站著發呆! |
| STORY_C2L3_BEFORE_03 | merlin | normal |  | 光球會散開來飛,從空隙鑽過去! |
| STORY_C2L3_BEFORE_04 | goldie | serious |  | 我邊閃邊找解咒書! |

### `c2l3_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2L3_AFTER_01 | merlin | proud |  | 找到了!《解除午睡咒》第一步…… |
| STORY_C2L3_AFTER_02 | merlin | worried |  | 「打倒施咒的源頭」……這不是廢話嗎! |
| STORY_C2L3_AFTER_03 | goldie | surprised |  | 這本《老國王的約定》,裡面的頁全被撕光了。 |
| STORY_C2L3_AFTER_04 | lancelot | serious |  | 夾著一根狐狸毛。她趁全城睡著,是來找這個的。 |
| STORY_C2L3_AFTER_05 | goldie | normal |  | 梅林爺爺,老國王跟誰約定了甚麼? |
| STORY_C2L3_AFTER_06 | merlin | worried |  | 老夫……忘了。荊棘是從花園長出來的,走吧! |

### `c2l4_before`:2-4 城牆之上:石像鬼統領

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2L4_BEFORE_01 | crow | normal |  | 嘎!統領大人,就是那隻狗! |
| STORY_C2L4_BEFORE_02 | gargoyle | normal |  | 吼……百年來,我守護這面城牆。 |
| STORY_C2L4_BEFORE_03 | gargoyle | normal |  | 帶劍來的,都要先過我這一關。 |
| STORY_C2L4_BEFORE_04 | goldie | serious |  | 你的眼睛是紫色的。你還好嗎? |
| STORY_C2L4_BEFORE_05 | lancelot | serious |  | 別擔心對手了!上吧! |

### `c2l4_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2L4_AFTER_01 | gargoyle | normal |  | 吼……頭腦,清醒了。對不起…… |
| STORY_C2L4_AFTER_02 | gargoyle | normal |  | 不過就算沒中咒,我也得擋你一次。老國王交代的。 |
| STORY_C2L4_AFTER_03 | goldie | surprised |  | 老國王叫你擋我?那我過關了嗎? |
| STORY_C2L4_AFTER_04 | gargoyle | normal |  | 打之前,你先問我好不好。……過關了。 |
| STORY_C2L4_AFTER_05 | merlin | normal |  | 好孩子。今晚就在城牆下紮營。 |

### `c2_camp2`:第二章第二次營地

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2_CAMP2_01 | lancelot | normal |  | 金毛,你為甚麼不生氣?牠們攻擊了你。 |
| STORY_C2_CAMP2_02 | goldie | normal |  | 牠們只是被魔法騙了啊。 |
| STORY_C2_CAMP2_03 | lancelot | happy |  | ……我開始明白,石中劍為甚麼選你了。 |
| STORY_C2_CAMP2_04 | bulldog | happy |  | 嘿,我早就知道了! |
| STORY_C2_CAMP2_05 | lancelot | serious |  | 可是橋上的盔甲、牆上的石像鬼,都在「考」你。 |
| STORY_C2_CAMP2_06 | lancelot | serious |  | 梅林。老國王到底留下了甚麼? |
| STORY_C2_CAMP2_07 | merlin | worried |  | ……等加冕之後,老夫一定想起來。 |

### `c2l5_before`:2-5 魔法花園

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2L5_BEFORE_01 | merlin | worried |  | 好濃的魔法……荊棘還在長。 |
| STORY_C2L5_BEFORE_02 | goldie | surprised |  | 稻草人又來了!還有魔法書! |
| STORY_C2L5_BEFORE_03 | lancelot | serious |  | 這是最後一道防線。衝過去! |

### `c2l5_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2L5_AFTER_01 | goldie | surprised |  | 好大的……綠色騎士? |
| STORY_C2L5_AFTER_02 | merlin | worried |  | 是綠騎士!花園的守護者,連他也中咒了。 |

### `c2l6_before`:2-6 綠色禮拜堂:綠騎士

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2L6_BEFORE_01 | green_knight | normal |  | 哈哈哈!來者是誰? |
| STORY_C2L6_BEFORE_02 | goldie | happy |  | 金毛!來叫醒大家的! |
| STORY_C2L6_BEFORE_03 | green_knight | normal |  | 好!來玩「葉子帽遊戲」!打掉我的帽子就算你贏! |
| STORY_C2L6_BEFORE_04 | green_knight | normal |  | 不過一年又一天之後,換我打掉你的! |
| STORY_C2L6_BEFORE_05 | goldie | happy |  | 好啊!可是我沒有帽子耶。到時候我戴一頂! |
| STORY_C2L6_BEFORE_06 | lancelot | serious |  | 別亂答應!……小心藤鞭,地上出現紅線就閃開! |
| STORY_C2L6_BEFORE_07 | goldie | serious |  | 汪! |

### `c2l6_after`:第二章結局

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2L6_AFTER_01 | narrator |  | c2_ending_1 | 綠騎士頭上的紫色荊棘碎了,花園開滿了花。 |
| STORY_C2L6_AFTER_02 | green_knight | normal |  | 哈哈……好久沒玩得這麼開心了。記得,一年又一天! |
| STORY_C2L6_AFTER_03 | narrator |  | c2_ending_2 | 午睡咒解除了。騎士們伸著懶腰醒來。 |
| STORY_C2L6_AFTER_04 | lancelot | happy |  | 圓桌終於坐滿了! |
| STORY_C2L6_AFTER_05 | merlin | proud |  | 明天,就為金毛舉行加冕禮! |
| STORY_C2L6_AFTER_06 | narrator |  | c2_ending_3 | 可是那天晚上,紫色的霧飄進了梅林的房間…… |
| STORY_C2L6_AFTER_07 | morgana | smirk |  | 老魔法師,借你一用。 |
| STORY_C2L6_AFTER_08 | morgana | smirk |  | 你「忘掉」的那些事,該想起來了。 |

### `c2_teaser`:第三章預告

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C2_TEASER_01 | narrator |  | teaser_2 | 加冕禮的早上,梅林的床上只剩下一頂帽子。 |
| STORY_C2_TEASER_02 | narrator |  |  | 第三章「湖中仙女」已經開啟! |

### `c3_prologue`:第三章開場繪本(第三章新遊戲時,3-1 之前)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3_PROLOGUE_01 | narrator |  | c3_prologue_1 | 梅林被帶走了,加冕禮只好延期。 |
| STORY_C3_PROLOGUE_02 | narrator |  |  | 摩根娜的高塔,在迷霧湖中央的小島上。 |
| STORY_C3_PROLOGUE_03 | narrator |  | c3_prologue_2 | 湖邊,一位毛色如雪的白犬仙女從水中升起。 |
| STORY_C3_PROLOGUE_04 | lady_lake | normal |  | 咬著劍來的孩子,我等你很久了。 |

### `c3l1_before`:3-1 迷霧湖畔:湖中仙女

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3L1_BEFORE_01 | lady_lake | normal |  | 我是湖中仙女。湖上的霧,是摩根娜的魔法。 |
| STORY_C3L1_BEFORE_02 | lady_lake | normal |  | 先說好:湖只回答問對的問題。 |
| STORY_C3L1_BEFORE_03 | goldie | serious |  | 那……梅林爺爺還好嗎? |
| STORY_C3L1_BEFORE_04 | lady_lake | smile |  | 他很好,還有茶喝。這一題問對了。 |
| STORY_C3L1_BEFORE_05 | lady_lake | worried |  | 小心狐火。牠們會追著你,碰到就會爆開。 |
| STORY_C3L1_BEFORE_06 | bulldog | serious |  | 會爆的小火球?我最討厭這種東西了! |

### `c3l1_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3L1_AFTER_01 | lancelot | normal |  | 霧散了一點。看見對岸的森林了。 |
| STORY_C3L1_AFTER_02 | lancelot | serious |  | 仙女。那根樹枝是誰丟的? |
| STORY_C3L1_AFTER_03 | lady_lake | normal |  | 這一題,不該由我來答。 |
| STORY_C3L1_AFTER_04 | lady_lake | normal |  | 穿過妖精森林,就能找到渡湖的路。 |

### `c3l2_before`:3-2 妖精森林

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3L2_BEFORE_01 | goldie | surprised |  | 樹影在動……是狼? |
| STORY_C3L2_BEFORE_02 | lady_lake | worried |  | 那是影狼,摩根娜用影子做的,會成群衝來! |
| STORY_C3L2_BEFORE_03 | lancelot | serious |  | 看到紅線就往旁邊閃,別被包圍! |

### `c3l2_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3L2_AFTER_01 | bulldog | normal |  | 呼……影子打起來好不踏實。 |
| STORY_C3L2_AFTER_02 | goldie | normal |  | 影狼散掉的時候……好像很寂寞。 |
| STORY_C3L2_AFTER_03 | lady_lake | normal |  | ……你注意到了呢。 |

### `c3_camp1`:第三章第一次營地

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3_CAMP1_01 | lady_lake | normal |  | 金毛,你知道摩根娜為甚麼被趕出圓桌嗎? |
| STORY_C3_CAMP1_02 | goldie | normal |  | 因為她做了壞事? |
| STORY_C3_CAMP1_03 | lady_lake | worried |  | 圓桌是她和梅林一起做的。沒有上座的桌子。 |
| STORY_C3_CAMP1_04 | lady_lake | worried |  | 桌子做好那天,老國王把劍放了上去。 |
| STORY_C3_CAMP1_05 | lady_lake | normal |  | 她說:「桌子不需要劍。」第二天,她的椅子就不見了。 |
| STORY_C3_CAMP1_06 | lancelot | serious |  | ……只因為說了一句真話? |
| STORY_C3_CAMP1_07 | goldie | normal |  | 那她一個人在塔上,多久了? |
| STORY_C3_CAMP1_08 | lady_lake | smile |  | 這一題也問對了。很久。久到她忘了怎麼開口。 |

### `c3l3_before`:3-3 月光石陣

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3L3_BEFORE_01 | lady_lake | normal |  | 月光石陣,是古老魔法的通道。 |
| STORY_C3L3_BEFORE_02 | crow | normal |  | 嘎!摩根娜大人說,你們會迷路到天亮! |
| STORY_C3L3_BEFORE_03 | crow | normal |  | 順便一提,餅乾我只收大塊的。 |
| STORY_C3L3_BEFORE_04 | goldie | serious |  | 我的鼻子很靈,才不會迷路! |

### `c3l3_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3L3_AFTER_01 | lancelot | surprised |  | 石頭上……刻著圓桌的圖案? |
| STORY_C3L3_AFTER_02 | lady_lake | normal |  | 這裡是老國王和別人立約的地方。 |
| STORY_C3L3_AFTER_03 | goldie | surprised |  | 立約?跟誰? |
| STORY_C3L3_AFTER_04 | lady_lake | normal |  | 你們有沒有問過,圓桌底下是甚麼? |
| STORY_C3L3_AFTER_05 | goldie | normal |  | 是……桌腳嗎? |
| STORY_C3L3_AFTER_06 | lady_lake | smile |  | 問得不對。不過,很接近了。 |

### `c3l4_before`:3-4 水晶洞窟:幻影黑騎士

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3L4_BEFORE_01 | goldie | surprised |  | 這個身影……是黑騎士? |
| STORY_C3L4_BEFORE_02 | black_knight | normal |  | ……帶劍者。此路,由我守護。 |
| STORY_C3L4_BEFORE_03 | bulldog | serious |  | 不是已經被打散了嗎? |
| STORY_C3L4_BEFORE_04 | lady_lake | worried |  | 是水晶照出來的幻影!他比以前更快! |

### `c3l4_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3L4_AFTER_01 | black_knight | normal |  | ……小狗。去吧。她在等你。 |
| STORY_C3L4_AFTER_02 | black_knight | normal |  | ……下一次,別帶劍來。 |
| STORY_C3L4_AFTER_03 | goldie | surprised |  | 下一次?我們還會再見面嗎? |
| STORY_C3L4_AFTER_04 | lady_lake | normal |  | 那副盔甲,從來不聽狐狸的話。記住這件事。 |
| STORY_C3L4_AFTER_05 | lady_lake | normal |  | 今晚在洞口休息。明天,就是高塔了。 |

### `c3_camp2`:第三章第二次營地

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3_CAMP2_01 | bulldog | normal |  | 金毛,打完這一仗,你就是國王了。 |
| STORY_C3_CAMP2_02 | goldie | normal |  | 嗯……當了國王,我想先邀請一位特別的夥伴。 |
| STORY_C3_CAMP2_03 | lancelot | surprised |  | 誰? |
| STORY_C3_CAMP2_04 | goldie | happy |  | 秘密! |
| STORY_C3_CAMP2_05 | lancelot | serious |  | 你不會是想……她可是把全城弄睡的狐狸。 |
| STORY_C3_CAMP2_06 | goldie | normal |  | 可是她替大家蓋了毯子啊。 |
| STORY_C3_CAMP2_07 | lady_lake | smile |  | ……石頭沒有放錯手。 |

### `c3l5_before`:3-5 摩根娜之塔

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3L5_BEFORE_01 | morgana | smirk |  | 呵呵,竟然來到這裡了。 |
| STORY_C3L5_BEFORE_02 | morgana | smirk |  | 狐火、影狼、石像鬼,全部送給你們! |
| STORY_C3L5_BEFORE_03 | morgana | smirk |  | 回去吧,小狗。那頂王冠,你戴不起。 |
| STORY_C3L5_BEFORE_04 | lancelot | serious |  | 金毛,一路衝上塔頂吧! |

### `c3l5_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3L5_AFTER_01 | goldie | happy |  | 梅林爺爺!我來救你了! |
| STORY_C3L5_AFTER_02 | merlin | worried |  | 金、金毛?其實她天天泡熱茶給老夫…… |
| STORY_C3L5_AFTER_03 | merlin | worried |  | 還一直逼老夫「想起來」。老夫甚麼都沒說! |
| STORY_C3L5_AFTER_04 | lancelot | serious |  | ……所以你記得。 |

### `c3l6_before`:3-6 塔頂:摩根娜(最終頭目)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3L6_BEFORE_01 | morgana_true | normal |  | 終於見面了,咬著劍來的小狗。 |
| STORY_C3L6_BEFORE_02 | morgana_true | angry |  | 我不要你的王國。我要你別戴那頂王冠! |
| STORY_C3L6_BEFORE_03 | morgana_true | angry |  | 戴上的那一刻,老國王欠的,全都算你的! |
| STORY_C3L6_BEFORE_04 | merlin | worried |  | 摩根娜,別說了! |
| STORY_C3L6_BEFORE_05 | goldie | serious |  | 我先打贏妳。然後,妳慢慢說給我聽! |
| STORY_C3L6_BEFORE_06 | merlin | normal |  | 她瞬間移動前,地上會亮起月光圈! |

### `c3l6_after`:最終結局

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3L6_AFTER_01 | narrator |  | c3_ending_1 | 摩根娜的法杖落在地上,紫色的霧散了。 |
| STORY_C3L6_AFTER_02 | morgana_true | sad |  | ……為甚麼不趕我走? |
| STORY_C3L6_AFTER_03 | goldie | happy |  | 要不要一起玩撿樹枝? |
| STORY_C3L6_AFTER_04 | morgana_true | sad |  | ……從來沒有誰邀請過我。 |
| STORY_C3L6_AFTER_05 | merlin | proud |  | 妳的椅子,老夫一直收在閣樓。每年都擦。 |
| STORY_C3L6_AFTER_06 | goldie | normal |  | 橋上的黑騎士,是妳派的嗎? |
| STORY_C3L6_AFTER_07 | morgana_true | normal |  | 不是。我只借住了一晚。那副盔甲在等別人。 |
| STORY_C3L6_AFTER_08 | narrator |  | c3_ending_2 | 三天後金毛戴上王冠。仙女贈他阿瓦隆的劍鞘。 |
| STORY_C3L6_AFTER_09 | lady_lake | normal |  | 劍和劍鞘,天下太平時要一起還給湖。 |
| STORY_C3L6_AFTER_10 | morgana_true | normal |  | 我的賀禮是一句話:帳單會來的。 |
| STORY_C3L6_AFTER_11 | morgana_true | smile |  | 來的時候,我幫你一起看。傻國王。 |
| STORY_C3L6_AFTER_12 | goldie | happy |  | 國王的第一道命令:每天都是撿樹枝日! |
| STORY_C3L6_AFTER_13 | narrator |  | c3_ending_3 | 從此,卡美洛的每一天都充滿了笑聲。 |

### `c3_teaser`:第四章預告(v2.7 起;原本是全破之後)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C3_TEASER_01 | narrator |  | teaser_3 | 而第一張帳單,是從海上漂來的。 |
| STORY_C3_TEASER_02 | narrator |  |  | 第四章「沉沒之國」已經開啟! |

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
| 1 | 石中劍 | 把劍當樹枝咬出來;沒有誰看見樹枝是誰丟的 | 稻草人隊長 / 黑騎士 | 貝德維爾 |
| 2 | 圓桌騎士 | 不傷一隻狗的午睡咒;被撕光的《老國王的約定》 | 石像鬼統領 / 綠騎士 | 貝德維爾、蘭斯洛特 |
| 3 | 湖中仙女 | 摩根娜:「我要你別戴那頂王冠」;加冕;「帳單會來的」 | 幻影黑騎士 / 摩根娜 | 貝德維爾、蘭斯洛特 |
| 4 | 沉沒之國 | 第一張帳單:老國王每年送去海底的糧船停了三年。金毛把吃不完的黃金狗碗**留在海底** | 寄居蟹將軍 / 章魚王 | 貝德維爾、崔斯坦(4-3 起) |
| 5 | 紅龍與白龍 | 卡美洛排隊領半碗飯;莫德雷德把老國王問過的「哪一條龍最強」再問一次;金毛:「我兩條都要」。城門從裡面打開 | 雪人隊長 / 紅龍與白龍(雙頭目) | 蘭斯洛特、高文(5-3 起) |
| 6 | 卡姆蘭之戰 | 梅林承認樹枝是他丟的;金毛放下王冠;石頭的第二行字;把劍和劍鞘還給湖 | 莫德雷德(第一戰)/ 莫德雷德(最終) | 貝德維爾、蘭斯洛特;6-6 四位同伴全員 |

**第二幕的主線(帳單來了)**:金毛每做一次「對的事」都要付代價——把狗碗留在海底,卡美洛就只剩半碗飯;
居民餓怕了,自己打開城門迎接答應「碗會是滿的」的莫德雷德(他的城裡碗是滿的,可是不准搖尾巴)。
莫德雷德是老國王親手教出來、最努力的騎士,老國王臨走前只對他說了三個字:「不是你。」蘭斯洛特收到他的信,
到王座大廳才當面回覆。真相揭開後,金毛問的不是「我還算不算國王」,而是把劍還給湖——明知道老國王靠劍立的約定會全部鬆開:
「那就一個一個重新約。這一次,不用劍。」結尾一句:劍沉下去的時候,邊境熄了四盞光。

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

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4_PROLOGUE_01 | narrator |  | c4_prologue_1 | 金毛當上國王之後,卡美洛過著快樂的日子。 |
| STORY_C4_PROLOGUE_02 | narrator |  |  | 直到有一天,全國的狗碗一夜之間都空了。 |
| STORY_C4_PROLOGUE_03 | narrator |  |  | 糧倉裡只留下一張貝殼收據:「已收訖。里昂尼斯。」 |
| STORY_C4_PROLOGUE_04 | narrator |  | c4_prologue_2 | 這時,一隻柯基坐著小船,漂到了岸邊。 |

### `c4l1_before`:4-1 金色沙灘:崔斯坦登場

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4L1_BEFORE_01 | tristan | surprised |  | 呼……終於到了。這裡是卡美洛嗎? |
| STORY_C4L1_BEFORE_02 | goldie | happy |  | 歡迎!我是金毛!你是誰? |
| STORY_C4L1_BEFORE_03 | tristan | normal |  | 我是吟遊騎士崔斯坦。我在追一艘螃蟹船。 |
| STORY_C4L1_BEFORE_04 | tristan | serious |  | 牠們載著滿船的食物!啊,追過來了! |
| STORY_C4L1_BEFORE_05 | merlin | normal |  | 螃蟹舉起鉗子時打不痛,等牠夾完再打! |

### `c4l1_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4L1_AFTER_01 | tristan | happy |  | 謝謝你們!我的豎琴總算保住了。 |
| STORY_C4L1_AFTER_02 | bulldog | serious |  | 大王,螃蟹為甚麼要搬走我們的晚餐? |
| STORY_C4L1_AFTER_03 | goldie | normal |  | 貝德維爾,叫我金毛就好啦。 |
| STORY_C4L1_AFTER_04 | bulldog | serious |  | 不行。加冕了,規矩就是規矩,大王。 |
| STORY_C4L1_AFTER_05 | tristan | normal |  | 那艘船開往海底的里昂尼斯。……我的故鄉。 |

### `c4l2_before`:4-2 海邊懸崖

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4L2_BEFORE_01 | tristan | normal |  | 沿著懸崖走,就能看見螃蟹船。 |
| STORY_C4L2_BEFORE_02 | goldie | surprised |  | 天上飄著……會發光的水母? |
| STORY_C4L2_BEFORE_03 | merlin | worried |  | 水母會放電!看到地上的圓圈就走開! |
| STORY_C4L2_BEFORE_04 | tristan | serious |  | 交給我!我的琴聲能從遠處打到牠們! |

### `c4l2_after`:崔斯坦加入(4-3 起成為同伴)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4L2_AFTER_01 | tristan | happy |  | 金毛,讓我跟你們一起去吧! |
| STORY_C4L2_AFTER_02 | goldie | happy |  | 好啊!你可以邊走邊彈歌嗎? |
| STORY_C4L2_AFTER_03 | tristan | happy |  | 當然!冒險怎麼可以沒有音樂! |
| STORY_C4L2_AFTER_04 | merlin | proud |  | 圓桌又多一位騎士了。 |

### `c4_camp1`:第四章第一次營地

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4_CAMP1_01 | tristan | normal |  | 里昂尼斯以前是一座美麗的海上之國。 |
| STORY_C4_CAMP1_02 | tristan | serious |  | 有一晚,海水把整個國家吞沒了。 |
| STORY_C4_CAMP1_03 | tristan | normal |  | 那時我在外面的船上學唱歌。回來,只剩下海。 |
| STORY_C4_CAMP1_04 | goldie | surprised |  | 那裡的大家呢? |
| STORY_C4_CAMP1_05 | tristan | normal |  | 聽說還住在海底的大泡泡裡。我找了很多年。 |
| STORY_C4_CAMP1_06 | tristan | normal |  | 還聽說,有誰一直在外面替泡泡擋著海。 |
| STORY_C4_CAMP1_07 | merlin | worried |  | 老國王每年秋天,都會派一艘糧船出海…… |
| STORY_C4_CAMP1_08 | goldie | normal |  | 派去哪裡? |
| STORY_C4_CAMP1_09 | merlin | worried |  | ……老夫忘了。 |

### `c4l3_before`:4-3 海盜船

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4L3_BEFORE_01 | goldie | serious |  | 找到了!那艘就是螃蟹船! |
| STORY_C4L3_BEFORE_02 | bulldog | happy |  | 船上一定有香腸的味道! |
| STORY_C4L3_BEFORE_03 | tristan | serious |  | 甲板上全是螃蟹和水母,小心! |

### `c4l3_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4L3_AFTER_01 | bulldog | serious |  | 船艙是空的!食物早就運走了。 |
| STORY_C4L3_AFTER_02 | tristan | serious |  | 艙壁上刻滿了記號。一年一道,最後三道是空的。 |
| STORY_C4L3_AFTER_03 | goldie | normal |  | 老國王的糧船……已經三年沒有來了。 |
| STORY_C4L3_AFTER_04 | goldie | surprised |  | 所以牠們不是偷。是來拿我們忘記送的! |
| STORY_C4L3_AFTER_05 | merlin | worried |  | ……摩根娜說的帳單,就是這個。 |
| STORY_C4L3_AFTER_06 | merlin | proud |  | 咳。泡泡咒交給老夫!大家可以在水裡呼吸! |

### `c4l4_before`:4-4 海底珊瑚礁:寄居蟹將軍

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4L4_BEFORE_01 | goldie | happy |  | 哇,在泡泡裡可以看見魚! |
| STORY_C4L4_BEFORE_02 | tristan | surprised |  | 前面那個大殼……在動! |
| STORY_C4L4_BEFORE_03 | merlin | worried |  | 是寄居蟹將軍!牠的殼比城牆還硬! |
| STORY_C4L4_BEFORE_04 | goldie | serious |  | 那就等牠伸出鉗子的時候打! |

### `c4l4_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4L4_AFTER_01 | tristan | normal |  | 將軍的殼上,刻著一個黑色的狼頭。 |
| STORY_C4L4_AFTER_02 | merlin | worried |  | 黑狼頭……那是莫德雷德的紋章。 |
| STORY_C4L4_AFTER_03 | goldie | surprised |  | 莫德雷德是誰? |
| STORY_C4L4_AFTER_04 | merlin | worried |  | 一個拔不出石中劍的騎士。今晚再說吧。 |

### `c4_camp2`:第四章第二次營地

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4_CAMP2_01 | merlin | normal |  | 莫德雷德是王城最嚴厲的杜賓犬騎士。 |
| STORY_C4_CAMP2_02 | merlin | worried |  | 老國王親自教他。大家都以為,劍會是他的。 |
| STORY_C4_CAMP2_03 | merlin | worried |  | 老國王臨走前,只對他說了三個字:「不是你。」 |
| STORY_C4_CAMP2_04 | goldie | normal |  | ……只有三個字?他一定很難過吧。 |
| STORY_C4_CAMP2_05 | merlin | worried |  | 他離開了卡美洛。那個黑狼紋章,是有誰給他的。 |
| STORY_C4_CAMP2_06 | bulldog | serious |  | 難過也不能教螃蟹把晚餐全部搬光! |
| STORY_C4_CAMP2_07 | tristan | happy |  | 哈哈,說得對! |

### `c4l5_before`:4-5 沉沒之城

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4L5_BEFORE_01 | tristan | surprised |  | 這裡就是里昂尼斯……房子都被海草纏住了。 |
| STORY_C4L5_BEFORE_02 | tristan | surprised |  | 那根煙囪……是我家。還在冒泡泡。 |
| STORY_C4L5_BEFORE_03 | merlin | normal |  | 城中央的宮殿,食物應該都在那裡。 |
| STORY_C4L5_BEFORE_04 | goldie | serious |  | 先把事情弄清楚。然後,大家一起吃飯! |

### `c4l5_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4L5_AFTER_01 | goldie | surprised |  | 宮殿裡……有好多觸手! |
| STORY_C4L5_AFTER_02 | tristan | serious |  | 是章魚王!傳說中的海之王! |

### `c4l6_before`:4-6 海底宮殿:章魚王

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4L6_BEFORE_01 | kraken | normal |  | 咕嚕嚕……陸地上的小狗,來做甚麼? |
| STORY_C4L6_BEFORE_02 | goldie | serious |  | 我來問清楚!這些食物,是老國王欠的嗎? |
| STORY_C4L6_BEFORE_03 | kraken | normal |  | 黑狼騎士說:陸上的國王不會還。能拿就全拿! |
| STORY_C4L6_BEFORE_04 | tristan | serious |  | 小心觸手!地上出現紅線就閃開! |
| STORY_C4L6_BEFORE_05 | goldie | serious |  | 汪! |

### `c4l6_after`:第四章結局

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4L6_AFTER_01 | narrator |  | c4_ending_1 | 章魚王身上的黑色紋章碎了,牠縮成了一團。 |
| STORY_C4L6_AFTER_02 | kraken | normal |  | 咕嚕……對不起。泡泡裡的孩子,餓了三年了。 |
| STORY_C4L6_AFTER_03 | goldie | normal |  | 對不起的是我們。那艘船,我們忘了。 |
| STORY_C4L6_AFTER_04 | narrator |  | c4_ending_2 | 宮殿深處,有一個閃閃發光的黃金狗碗。 |
| STORY_C4L6_AFTER_05 | tristan | happy |  | 只要大家一起吃,它就不會空!帶回卡美洛吧! |
| STORY_C4L6_AFTER_06 | goldie | serious |  | 不。它留在這裡。欠了三年的,要先還。 |
| STORY_C4L6_AFTER_07 | bulldog | serious |  | 大王……那可是吃不完的香腸啊…… |
| STORY_C4L6_AFTER_08 | bulldog | normal |  | ……好。留下。末將去搬我們自己那一份。 |
| STORY_C4L6_AFTER_09 | tristan | normal |  | 我媽媽的搖籃曲,這裡還有誰會唱。家還在。 |
| STORY_C4L6_AFTER_10 | tristan | happy |  | 那我就可以放心,跟你去更遠的地方了! |
| STORY_C4L6_AFTER_11 | narrator |  | c4_ending_3 | 遠方的懸崖上,一個黑色身影靜靜看著。 |
| STORY_C4L6_AFTER_12 | mordred | smirk |  | 把全國的晚餐送給海底……這也配當國王? |

### `c4_teaser`:第五章預告

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C4_TEASER_01 | narrator |  | teaser_4 | 「國王空著手回來了。」這句話,比國王先到卡美洛。 |
| STORY_C4_TEASER_02 | narrator |  |  | 第五章「紅龍與白龍」已經開啟! |

### `c5_prologue`:第五章開場繪本(第五章新遊戲時,5-1 之前)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5_PROLOGUE_01 | narrator |  | c5_prologue_1 | 黃金狗碗留在了海底。卡美洛的碗,只剩半碗。 |
| STORY_C5_PROLOGUE_02 | narrator |  |  | 排隊領飯的隊伍裡,開始有了小小的抱怨聲。 |
| STORY_C5_PROLOGUE_03 | narrator |  | c5_prologue_2 | 就在這時,大地搖晃,北方的山冒出了煙。 |
| STORY_C5_PROLOGUE_04 | merlin | worried |  | 不好……山裡沉睡的兩條龍,醒過來了。 |
| STORY_C5_PROLOGUE_05 | bulldog | serious |  | 大王放心去。末將留下來,一碗一碗分給大家。 |

### `c5l1_before`:5-1 雪原:高文登場

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5L1_BEFORE_01 | gawain | happy |  | 喂——!你們是從卡美洛來的嗎? |
| STORY_C5L1_BEFORE_02 | goldie | surprised |  | 好大的狗狗!你脖子上掛著小木桶耶! |
| STORY_C5L1_BEFORE_03 | gawain | normal |  | 我是山之騎士高文,專門救援迷路的旅人。 |
| STORY_C5L1_BEFORE_04 | gawain | serious |  | 雪人會丟雪球!地上出現影子就閃開! |

### `c5l1_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5L1_AFTER_01 | gawain | happy |  | 你們要上山?那就讓我帶路吧! |
| STORY_C5L1_AFTER_02 | lancelot | normal |  | 高文……這個名字,圓桌的舊名冊上有。 |
| STORY_C5L1_AFTER_03 | gawain | normal |  | 哈哈……那是很久以前的事了。走吧走吧! |

### `c5l2_before`:5-2 冰之洞窟

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5L2_BEFORE_01 | goldie | surprised |  | 好冷!地板滑溜溜的! |
| STORY_C5L2_BEFORE_02 | gawain | normal |  | 小心,火蜥蜴躲在冰縫裡取暖。 |
| STORY_C5L2_BEFORE_03 | gawain | serious |  | 牠們跑過的地方會留下火苗,別踩上去! |

### `c5l2_after`:高文加入(5-3 起成為同伴)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5L2_AFTER_01 | gawain | happy |  | 你們很能打嘛!我的大鐵鎚也算我一份! |
| STORY_C5L2_AFTER_02 | lancelot | normal |  | 哼,總算來了個像樣的騎士。 |
| STORY_C5L2_AFTER_03 | goldie | happy |  | 歡迎加入! |

### `c5_camp1`:第五章第一次營地

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5_CAMP1_01 | gawain | normal |  | 傳說山裡住著紅龍和白龍。 |
| STORY_C5_CAMP1_02 | gawain | normal |  | 牠們吵了一千年的架,才累得睡著了。 |
| STORY_C5_CAMP1_03 | goldie | surprised |  | 吵一千年?在吵甚麼? |
| STORY_C5_CAMP1_04 | gawain | normal |  | 聽說是在吵……誰的尾巴比較長。 |
| STORY_C5_CAMP1_05 | lancelot | normal |  | ……真是無聊的理由。 |
| STORY_C5_CAMP1_06 | gawain | normal |  | 我也欠花園裡一位大個子一場遊戲。欠了十年。 |
| STORY_C5_CAMP1_07 | goldie | surprised |  | 綠騎士?「一年又一天」?我也跟他約了耶! |
| STORY_C5_CAMP1_08 | gawain | serious |  | 我那時候……沒有去。就躲到山上來了。 |

### `c5l3_before`:5-3 溫泉谷

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5L3_BEFORE_01 | goldie | happy |  | 是溫泉!可以泡一下嗎? |
| STORY_C5L3_BEFORE_02 | gawain | serious |  | 等等!溫泉旁邊有好多火蜥蜴! |
| STORY_C5L3_BEFORE_03 | goldie | serious |  | 先打完再泡! |

### `c5l3_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5L3_AFTER_01 | goldie | happy |  | 呼……溫泉好舒服。 |
| STORY_C5L3_AFTER_02 | crow | normal |  | 嘎。蘭斯洛特先生,有你的信。 |
| STORY_C5L3_AFTER_03 | crow | normal |  | 寄件人付了三塊餅乾。黑色信封。再見。 |
| STORY_C5L3_AFTER_04 | goldie | normal |  | 蘭斯洛特,是誰寄來的? |
| STORY_C5L3_AFTER_05 | lancelot | serious |  | ……沒甚麼。雪坡上有東西,走了。 |

### `c5l4_before`:5-4 雪崩山道:雪人隊長

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5L4_BEFORE_01 | gawain | serious |  | 雪人隊長會叫來一大群雪人! |
| STORY_C5L4_BEFORE_02 | merlin | normal |  | 雪球掉下來之前,地上會先出現影子! |
| STORY_C5L4_BEFORE_03 | goldie | serious |  | 看影子閃開,再衝過去打! |

### `c5l4_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5L4_AFTER_01 | gawain | serious |  | 雪人的帽子上……也有黑狼頭。 |
| STORY_C5L4_AFTER_02 | lancelot | serious |  | 又是莫德雷德。 |
| STORY_C5L4_AFTER_03 | merlin | worried |  | 他沒有動手。他只是問了兩條龍一個問題。 |
| STORY_C5L4_AFTER_04 | merlin | worried |  | 一個老國王問過的問題。 |

### `c5_camp2`:第五章第二次營地:摩根娜的水晶球

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5_CAMP2_01 | morgana_true | normal |  | 金毛,聽得見嗎?我用水晶球跟你說話。 |
| STORY_C5_CAMP2_02 | goldie | happy |  | 摩根娜! |
| STORY_C5_CAMP2_03 | morgana_true | sad |  | 莫德雷德偷走了阿瓦隆的劍鞘。 |
| STORY_C5_CAMP2_04 | merlin | surprised |  | 劍鞘?!那裡面封著護身與喚影的古老魔法啊! |
| STORY_C5_CAMP2_05 | morgana_true | normal |  | 還有。卡美洛在排隊領半碗飯。他在廣場上說話。 |
| STORY_C5_CAMP2_06 | morgana_true | sad |  | 他說:「跟著我,碗會是滿的。」 |
| STORY_C5_CAMP2_07 | goldie | tired |  | ……是我把狗碗留在海底的。 |
| STORY_C5_CAMP2_08 | lancelot | serious |  | 金毛。那封信是莫德雷德寄的。 |
| STORY_C5_CAMP2_09 | lancelot | serious |  | 他請我當他的第一騎士。 |
| STORY_C5_CAMP2_10 | goldie | normal |  | ……你要去嗎? |
| STORY_C5_CAMP2_11 | lancelot | normal |  | ……我還沒有回信。 |

### `c5l5_before`:5-5 火山口

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5L5_BEFORE_01 | goldie | surprised |  | 好熱!剛才明明還在下雪! |
| STORY_C5L5_BEFORE_02 | gawain | serious |  | 這裡是紅龍的地盤,火蜥蜴特別多! |
| STORY_C5L5_BEFORE_03 | goldie | serious |  | 一鼓作氣,衝上山頂! |

### `c5l5_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5L5_AFTER_01 | red_dragon | normal |  | 吼!是誰?是白龍派來的嗎? |
| STORY_C5L5_AFTER_02 | white_dragon | normal |  | 呼——明明是紅龍叫來的! |
| STORY_C5L5_AFTER_03 | goldie | surprised |  | 兩條龍……在吵架? |

### `c5l6_before`:5-6 雙龍之巢:紅龍與白龍

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5L6_BEFORE_01 | red_dragon | normal |  | 老國王問過:哪一條龍最強? |
| STORY_C5L6_BEFORE_02 | white_dragon | normal |  | 最強的,才能當卡美洛的守護龍! |
| STORY_C5L6_BEFORE_03 | red_dragon | normal |  | 黑狼騎士說,新國王今天就要選!選我! |
| STORY_C5L6_BEFORE_04 | goldie | serious |  | 我不選!你們把整座山都弄壞了! |
| STORY_C5L6_BEFORE_05 | white_dragon | normal |  | 不選?那就先打倒你,再分高下! |
| STORY_C5L6_BEFORE_06 | gawain | serious |  | 打倒一條龍,另一條會生氣,要小心! |

### `c5l6_after`:第五章結局

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5L6_AFTER_01 | narrator |  | c5_ending_1 | 兩條龍累得坐了下來,尾巴纏在了一起。 |
| STORY_C5L6_AFTER_02 | goldie | happy |  | 我用樹枝量過了,你們的尾巴一樣長! |
| STORY_C5L6_AFTER_03 | red_dragon | normal |  | ……一樣長?那誰才是最強的? |
| STORY_C5L6_AFTER_04 | goldie | normal |  | 我不知道。可是圓桌有兩扇窗。 |
| STORY_C5L6_AFTER_05 | goldie | happy |  | 我兩條都要! |
| STORY_C5L6_AFTER_06 | white_dragon | normal |  | ……一千年了,從來沒有誰這樣回答。 |
| STORY_C5L6_AFTER_07 | narrator |  | c5_ending_2 | 兩條龍哈哈大笑。山上的雪停了,火也熄了。 |
| STORY_C5L6_AFTER_08 | red_dragon | normal |  | 小狗國王,騎上來!我們送你飛回卡美洛! |
| STORY_C5L6_AFTER_09 | narrator |  | c5_ending_3 | 可是這時,卡美洛的城牆上,升起了黑狼的旗子。 |
| STORY_C5L6_AFTER_10 | narrator |  |  | 城門沒有破。城門,是從裡面打開的。 |
| STORY_C5L6_AFTER_11 | lancelot | serious |  | 我的回信,我要當面交給他。 |

### `c5_teaser`:最終章預告

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C5_TEASER_01 | narrator |  | teaser_5 | 國王回來了。可是卡美洛,已經有了另一位國王。 |
| STORY_C5_TEASER_02 | narrator |  |  | 第一部最終章「卡姆蘭之戰」已經開啟! |

### `c6_prologue`:最終章開場繪本(第六章新遊戲時,6-1 之前)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6_PROLOGUE_01 | narrator |  | c6_prologue_1 | 卡美洛的城門,是居民自己打開的。 |
| STORY_C6_PROLOGUE_02 | narrator |  |  | 莫德雷德答應大家:碗會是滿的,夜裡會是安全的。 |
| STORY_C6_PROLOGUE_03 | narrator |  |  | 他用劍鞘召來影子大軍,在每條街上「維持秩序」。 |
| STORY_C6_PROLOGUE_04 | narrator |  | c6_prologue_2 | 金毛的朋友們,從四面八方趕了回來。 |
| STORY_C6_PROLOGUE_05 | bulldog | serious |  | 大王,大家是餓怕了,不是不要你。 |
| STORY_C6_PROLOGUE_06 | bulldog | serious |  | 這一次,大家一起上! |

### `c6l1_before`:6-1 卡姆蘭平原

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6L1_BEFORE_01 | lancelot | serious |  | 前面就是影子大軍。 |
| STORY_C6L1_BEFORE_02 | goldie | serious |  | 影子騎士舉著大盾牌…… |
| STORY_C6L1_BEFORE_03 | merlin | normal |  | 盾牌擋得住正面,繞到旁邊或背後打! |
| STORY_C6L1_BEFORE_04 | bulldog | happy |  | 繞圈圈末將最拿手了! |

### `c6l1_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6L1_AFTER_01 | tristan | normal |  | 第一道防線突破了! |
| STORY_C6L1_AFTER_02 | bulldog | serious |  | 可是影子打倒了,好像又會冒出來…… |

### `c6l2_before`:6-2 影之營地

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6L2_BEFORE_01 | merlin | worried |  | 看!提燈的小鬼火在幫影子回復力氣! |
| STORY_C6L2_BEFORE_02 | goldie | serious |  | 那就先打提燈的! |
| STORY_C6L2_BEFORE_03 | lancelot | happy |  | 聰明!我掩護你! |

### `c6l2_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6L2_AFTER_01 | gawain | happy |  | 營地清空了!下一站就是城下町! |
| STORY_C6L2_AFTER_02 | tristan | serious |  | 大家都被關在屋裡。他說是「為了大家的安全」。 |
| STORY_C6L2_AFTER_03 | gawain | normal |  | 橋上那副空盔甲,又站起來了。 |
| STORY_C6L2_AFTER_04 | gawain | normal |  | 影子一步也過不了橋。它到底在幫誰? |

### `c6_camp1`:最終章第一次營地

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6_CAMP1_01 | goldie | normal |  | 莫德雷德……為甚麼這麼想當國王? |
| STORY_C6_CAMP1_02 | merlin | worried |  | 他從小就是最努力的騎士。 |
| STORY_C6_CAMP1_03 | lancelot | serious |  | 我拔了一百次。他練了一千次。 |
| STORY_C6_CAMP1_04 | lancelot | serious |  | ……那種心情,我明白。所以我沒有馬上回信。 |
| STORY_C6_CAMP1_05 | goldie | normal |  | 那我更要跟他好好談一談。 |
| STORY_C6_CAMP1_06 | merlin | worried |  | 金毛。明天不管聽到甚麼,別怪他。 |
| STORY_C6_CAMP1_07 | merlin | worried |  | 要怪,就怪老夫。 |

### `c6l3_before`:6-3 被佔領的城下町

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6L3_BEFORE_01 | goldie | surprised |  | 大家的家……都掛上了黑旗。 |
| STORY_C6L3_BEFORE_02 | crow | normal |  | 嘎。免費送一句:這裡的碗是滿的。 |
| STORY_C6L3_BEFORE_03 | crow | normal |  | 可是不准搖尾巴。 |
| STORY_C6L3_BEFORE_04 | bulldog | serious |  | 不准搖尾巴?!這算甚麼國家! |
| STORY_C6L3_BEFORE_05 | tristan | happy |  | 用琴聲讓城裡的大家打起精神吧! |

### `c6l3_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6L3_AFTER_01 | goldie | happy |  | 大家都從屋子裡出來了! |
| STORY_C6L3_AFTER_02 | tristan | happy |  | 看,尾巴都在搖! |
| STORY_C6L3_AFTER_03 | lancelot | serious |  | 莫德雷德在王座大廳等著。 |

### `c6l4_before`:6-4 王座大廳:莫德雷德

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6L4_BEFORE_01 | mordred | smirk |  | 歡迎回來,追樹枝的國王。 |
| STORY_C6L4_BEFORE_02 | mordred | normal |  | 蘭斯洛特。我的信,你還沒有回。 |
| STORY_C6L4_BEFORE_03 | lancelot | serious |  | 現在回:我的長槍,已經借出去了。 |
| STORY_C6L4_BEFORE_04 | mordred | angry |  | ……梅林!那天早上的樹枝,是誰丟的? |
| STORY_C6L4_BEFORE_05 | merlin | worried |  | ……是老夫。 |
| STORY_C6L4_BEFORE_06 | mordred | angry |  | 聽見了嗎?劍沒有選牠!用劍說話吧! |

### `c6l4_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6L4_AFTER_01 | mordred | angry |  | ……可惡!只要有劍鞘,我就不會輸! |
| STORY_C6L4_AFTER_02 | mordred | smirk |  | 來阿瓦隆吧。在那裡做個了斷! |
| STORY_C6L4_AFTER_03 | goldie | normal |  | 梅林爺爺……是真的嗎? |
| STORY_C6L4_AFTER_04 | merlin | worried |  | 老夫在山丘上,丟了三年的樹枝。 |
| STORY_C6L4_AFTER_05 | merlin | worried |  | 別的狗都把樹枝撿回來。只有你,咬回了劍。 |
| STORY_C6L4_AFTER_06 | goldie | tired |  | 所以……我不是被選中的。 |

### `c6_camp2`:最終章第二次營地:全員到齊

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6_CAMP2_01 | narrator |  | c6_prologue_2 | 那天晚上,金毛把王冠放在草地上,看了很久。 |
| STORY_C6_CAMP2_02 | bulldog | serious |  | 大王。末將跟的不是那把劍。 |
| STORY_C6_CAMP2_03 | bulldog | normal |  | 是把最後一根香腸分我一半的那隻狗。 |
| STORY_C6_CAMP2_04 | lancelot | normal |  | 我是輸給了你的樹枝。不是劍。 |
| STORY_C6_CAMP2_05 | morgana_true | smile |  | 我說過別戴王冠。可是你戴著,倒也不難看。 |
| STORY_C6_CAMP2_06 | goldie | normal |  | ……嗯。那我當金毛就好。大家,明天也一起嗎? |
| STORY_C6_CAMP2_07 | lady_lake | normal |  | 阿瓦隆是我的故鄉。我帶你們去。 |
| STORY_C6_CAMP2_08 | goldie | happy |  | 還有,梅林爺爺,你樹枝丟得很準喔! |
| STORY_C6_CAMP2_09 | merlin | surprised |  | ……這、這孩子! |

### `c6l5_before`:6-5 阿瓦隆之門

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6L5_BEFORE_01 | lady_lake | normal |  | 穿過這片蘋果林,就是阿瓦隆。 |
| STORY_C6L5_BEFORE_02 | goldie | surprised |  | 影子騎士、鬼火,還有……以前的敵人? |
| STORY_C6L5_BEFORE_03 | morgana_true | angry |  | 是劍鞘造出的幻影!全部打散吧! |

### `c6l5_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6L5_AFTER_01 | morgana_true | sad |  | 劍鞘只會照出主人害怕的東西。 |
| STORY_C6L5_AFTER_02 | goldie | normal |  | 莫德雷德怕的……是「全部都贏不了」的自己? |
| STORY_C6L5_AFTER_03 | lancelot | happy |  | 去吧,金毛。這次我們全都在你身邊。 |

### `c6l6_before`:6-6 阿瓦隆之丘:莫德雷德(最終頭目)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6L6_BEFORE_01 | mordred | normal |  | 終於來了。這裡,劍鞘的力量最強。 |
| STORY_C6L6_BEFORE_02 | goldie | serious |  | 莫德雷德,我們不一定要打的。 |
| STORY_C6L6_BEFORE_03 | mordred | angry |  | 少廢話!打倒你,石頭就會承認我! |
| STORY_C6L6_BEFORE_04 | morgana_true | normal |  | 劍鞘的護盾,要靠大家一起打破! |
| STORY_C6L6_BEFORE_05 | goldie | serious |  | 大家,上吧! |

### `c6l6_after`:最終結局

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6L6_AFTER_01 | narrator |  | c6_ending_1 | 劍鞘裂開了,影子大軍化成落葉飛走。 |
| STORY_C6L6_AFTER_02 | mordred | sad |  | ……我練了一千次。為甚麼不是我? |
| STORY_C6L6_AFTER_03 | lady_lake | normal |  | 因為石頭上,還有第二行字。 |
| STORY_C6L6_AFTER_04 | narrator |  | prologue_2 | 青苔底下刻著:「放得下此劍者,才是王。」 |
| STORY_C6L6_AFTER_05 | lady_lake | worried |  | 石頭只對不想要劍的放手。你太想要了。 |
| STORY_C6L6_AFTER_06 | mordred | sad |  | ……那我這一千次,算甚麼? |
| STORY_C6L6_AFTER_07 | goldie | happy | c6_ending_1 | 算你保護大家的本事呀!那個不用石頭選。 |
| STORY_C6L6_AFTER_08 | goldie | happy |  | 一起當騎士吧? |
| STORY_C6L6_AFTER_09 | mordred | sad |  | ……你這隻傻狗。 |
| STORY_C6L6_AFTER_10 | narrator |  | c6_ending_2 | 戰爭結束了。金毛帶著劍和劍鞘,來到湖邊。 |
| STORY_C6L6_AFTER_11 | morgana_true | sad |  | 先聽清楚。劍一還,老國王靠劍立的約定全都會鬆開。 |
| STORY_C6L6_AFTER_12 | goldie | serious |  | 那就一個一個重新約。這一次,不用劍。 |
| STORY_C6L6_AFTER_13 | bulldog | serious |  | 大王……末將捨不得。這是大王拔出來的劍。 |
| STORY_C6L6_AFTER_14 | goldie | happy |  | 那一起拿。我咬這邊,你扶那邊! |
| STORY_C6L6_AFTER_15 | lady_lake | smile |  | 劍和劍鞘,湖都收下了。放得下的小國王。 |
| STORY_C6L6_AFTER_16 | goldie | happy |  | 我找到了比寶劍更重要的東西。是大家! |
| STORY_C6L6_AFTER_17 | narrator |  | c6_ending_3 | 從此,圓桌多了好多位子,每個位子都坐著朋友。 |
| STORY_C6L6_AFTER_18 | mordred | normal |  | ……今天的巡邏,就交給我吧。 |
| STORY_C6L6_AFTER_19 | narrator |  | c6_ending_4 | 夕陽下,金毛又追著樹枝跑。莫德雷德悄悄搖了尾巴。 |
| STORY_C6L6_AFTER_20 | narrator |  |  | 沒有誰注意到:劍沉下去的時候,邊境熄了四盞光。 |

### `c6_teaser`:終幕（第六章結算之後、製作名單之前）

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C6_TEASER_01 | narrator |  | round_table_homecoming.webp | 樹枝又飛了出去。莫德雷德拍拍身旁的空位,等你入座。 |
| STORY_C6_TEASER_02 | narrator |  |  | 《黃金騎士》第一部完。秋天,還有新的故事。 |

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
| 7 | 鴉王的帳本 | 麥田、烏鴉之林、山丘 | 每年秋天劍在山丘發光,替鴉群指路 | 鴉王(甚麼都記帳;打工的烏鴉原來是他的小帳房) | 金毛的一堆營火不夠亮(失敗);上次開錯門的居民一人提一盞燈上山;鴉王撕掉「卡美洛」那一頁 | 債與禮物 |
| 8 | 月狼王的嚎叫 | 妖精森林、月光石陣 | 狼群不越過石陣,條件是「下一個王由月狼王來教」——那個學生就是莫德雷德 | 月狼王(給莫德雷德黑狼紋章的人) | 莫德雷德想獨自還帳,大家追上去;整個圓桌一起亂嚎;他自己把紋章還回去 | 被選上與自己選 |
| 9 | 水母女皇與泡泡之國 | 珊瑚礁、沉沒之城 | 劍的魔法撐著里昂尼斯的大泡泡,女皇在外面擋海,老國王每年送糧 | 水母女皇(認得崔斯坦:「那個跑去學唱歌的小短腿」) | 第一次幫忙反而弄破一角;崔斯坦媽媽的搖籃曲讓大家對上拍子;女皇終於睡了一覺 | 守護不是一個人硬撐 |
| 10 | 蒼焰與空盔甲 | 城堡中庭、王家圖書館、地底的門、水晶洞窟 | 圓桌是壓住地底「蒼焰」的蓋子,靠劍鎮著 | 蒼焰蜥王(蒼焰的看守者) | 前三位舊王不請自來幫忙(「不是欠的,是送的」);金毛空著手請蒼焰上來坐;綠騎士來收「一年又一天」,把葉子帽戴在金毛頭上 | 沒有劍的國王,靠一張坐得下所有人的桌子 |

**空盔甲的真相(第十章)**:黑騎士的空盔甲是老犬王留下的盔甲,一直守著洞窟的門,等一個「不帶劍來的國王」。
盔甲裡的信:「我用劍立了四個約定。劍一鬆手,帳就會來。拿劍的國王,沒辦法跟火做朋友。所以我請梅林丟樹枝。等一個只會玩的。
莫德雷德:不是你——因為我捨不得你握一輩子的劍。」莫德雷德:「這種事,當面說啊。笨蛋老頭。」
全劇最後一句:「山丘上,又有一根樹枝飛了出去。這一次,大家都看見是誰丟的。」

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

## 21. 貫穿十章的線(先埋、後收;已做進遊戲)

2026-12-17 重編後,前六章不再只是「補四句伏筆」,而是每一條線都有埋有收。`tests/line_b/test_story_arc2.gd` 逐條核對。

| 線 | 埋在哪(段落 · 鍵) | 收在哪 |
| --- | --- | --- |
| 樹枝是誰丟的 | `l1_after` · `STORY_L1_AFTER_08`;摩根娜 `l6_after` · `STORY_L6_AFTER_06`;蘭斯洛特 2-2、3-1 | `c6l4_before` · `STORY_C6L4_BEFORE_05` 梅林:「……是老夫。」;`c10l3_after` 老國王的信;`c10_teaser` 最後一句 |
| 石頭的第二行字 | `l1_after` · `STORY_L1_AFTER_11`(青苔下面還有一行字) | `c6l6_after` · `STORY_C6L6_AFTER_04`「放得下此劍者,才是王。」 |
| 梅林的「老夫忘了」 | 1-3、2-3、2 營地、4 營地 | 6-4 承認;`c10l3_after`:「總算可以真的忘了」→ 金毛:「不要忘。講給大家聽。」 |
| 摩根娜的警告「帳單會來」 | 1-4「那把劍,不准進城」;3-6「我要你別戴那頂王冠」;加冕賀禮 | 4 章糧船;6-6 她先說清楚還劍的代價;第二部四筆舊帳 |
| 「不是你」 | `c4_camp2` · `STORY_C4_CAMP2_03` | 8 章(那句話也毀了月狼王的約);`c10l3_after` · `STORY_C10L3_AFTER_06` |
| 蘭斯洛特的信 | 5-3 烏鴉送信;5 營地「我還沒有回信」 | 6-4:「我的長槍,已經借出去了。」 |
| 空盔甲 | 1-6「你沒有補上最後一劍……過」;3-4「下一次,別帶劍來」;3-6「那副盔甲在等別人」;6-2 守著橋不讓影子過 | 10 章:老國王的盔甲與信 |
| 打工的烏鴉 | `l5_before` · `STORY_L5_BEFORE_03`;5-3 送信;6-3「免費送一句」 | 7 章:鴉王的小帳房;牠帳本上那一欄「無」 |
| 高文與綠騎士 | 2-6「一年又一天之後,換我打掉你的」;5 營地高文:「我那時候沒有去」 | 10 章結局:葉子帽;罰高文每年去修樹籬 |
| 崔斯坦的故鄉 | 4-1「……我的故鄉」;4 營地;4-6「家還在」 | 9 章:女皇認得他;媽媽的搖籃曲是吹泡泡的拍子 |
| 卡美洛的居民 | 5 章排隊領半碗;5-6「城門是從裡面打開的」 | 7-4:「上次開錯了門。這次來開燈。」 |
| 圓桌底下 | `c3l3_after` · `STORY_C3L3_AFTER_04` | 10 章蒼焰 |
| 四位舊王 | `c4_camp1` · `STORY_C4_CAMP1_06`(擋著海);`c4_camp2` · `STORY_C4_CAMP2_05`(紋章是誰給的);`c6l6_after` · `STORY_C6L6_AFTER_20`(熄了四盞光) | 7–10 章;`c7l2_after` · `STORY_C7L2_AFTER_03` 帳本上一共四行 |

第六章是**第一部完**:`c6_teaser` 的兩句照舊(「《黃金騎士》第一部完。秋天,還有新的故事。」),之後照樣播製作名單;
回到標題時第七章已經開放。每一章的預告(`*_teaser`)現在都是「一句鉤子 + 下一章開啟通知」。

## 22. 第七章「鴉王的帳本」對白腳本(2026-12-17 重編定稿,共 65 句;已做進遊戲)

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
| STORY_C7L1_BEFORE_05 | goldie | normal |  | 摩根娜說會鬆開的約定……第一個來了。 |
| STORY_C7L1_BEFORE_06 | merlin | worried |  | 靠那把劍立的約定,一共有四個。 |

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
| STORY_C7L2_BEFORE_01 | crow | normal |  | 救命!牠們說我偷偷兼差了三次! |
| STORY_C7L2_BEFORE_02 | bulldog | normal |  | 一次是為了香腸。那次我也在場。 |
| STORY_C7L2_BEFORE_03 | crow | normal |  | 另外兩次是餅乾和……更大的餅乾。 |
| STORY_C7L2_BEFORE_04 | merlin | proud |  | 這隻烏鴉,原來是鴉王的小帳房。 |
| STORY_C7L2_BEFORE_05 | goldie | happy |  | 那我們去跟他說,烏鴉是我們的朋友! |

### `c7l2_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7L2_AFTER_01 | narrator |  | teaser_2 | 烏鴉被鴉群叼走了。樹上只剩一頁帳本。 |
| STORY_C7L2_AFTER_02 | goldie | tired |  | 「卡美洛:欠光一道。欠了一整個秋天。」 |
| STORY_C7L2_AFTER_03 | merlin | worried |  | 下面還有三行。月光、海、火。全是老國王簽的。 |
| STORY_C7L2_AFTER_04 | bulldog | serious |  | 大王,劍已經還給湖了。 |
| STORY_C7L2_AFTER_05 | goldie | normal |  | 我知道。可是欠人家的,不能假裝沒有。 |

### `c7_camp1`:第七章營地(7-2 之後;第二部每章只有一次營地)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7_CAMP1_01 | goldie | tired |  | 沒有劍,四筆帳……我還得起嗎? |
| STORY_C7_CAMP1_02 | bulldog | normal |  | 大王,我從來沒有記過誰欠我香腸。 |
| STORY_C7_CAMP1_03 | goldie | surprised |  | 咦?為甚麼不記? |
| STORY_C7_CAMP1_04 | bulldog | happy |  | 因為那些香腸不是借出去的,是送的。 |
| STORY_C7_CAMP1_05 | merlin | proud |  | 嗯。帳本記不了禮物。記住這一句。 |
| STORY_C7_CAMP1_06 | goldie | happy |  | 營火好亮……等一下。營火會發光! |

### `c7l3_before`:7-3 鴉群法庭

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7L3_BEFORE_01 | crow_king | normal |  | 被告:我的小帳房。為了零食兼差三次。認不認? |
| STORY_C7L3_BEFORE_02 | crow | normal |  | 認……可是第四次我沒有走。 |
| STORY_C7L3_BEFORE_03 | crow_king | normal |  | 第四次沒有記在帳上。不算。 |
| STORY_C7L3_BEFORE_04 | goldie | serious |  | 那就現在記。我來當證人! |
| STORY_C7L3_BEFORE_05 | crow_king | angry |  | 沒有劍的小狗,拿甚麼作證? |

### `c7l3_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7L3_AFTER_01 | crow | normal |  | 大王,我有記。我自己的小帳本,每一筆都在。 |
| STORY_C7L3_AFTER_02 | crow_king | normal |  | 「金毛:給餅乾一塊。要我做的事:無。」 |
| STORY_C7L3_AFTER_03 | crow_king | surprised |  | 「無」?帳上怎麼可以有「無」? |
| STORY_C7L3_AFTER_04 | crow | normal |  | 我也不會記。所以那一欄,我一直空著。 |
| STORY_C7L3_AFTER_05 | crow_king | normal |  | 哼。這案先放著。債呢?光在哪裡? |
| STORY_C7L3_AFTER_06 | goldie | happy |  | 請到山丘上來。今晚就還給你。 |

### `c7l4_before`:7-4 山丘:鴉王

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7L4_BEFORE_01 | goldie | happy |  | 看!我在山丘上生了一堆營火! |
| STORY_C7L4_BEFORE_02 | crow_king | angry |  | 一堆?你當我的鴉群是飛蛾嗎? |
| STORY_C7L4_BEFORE_03 | crow_king | angry |  | 劍的光照得到海邊。你的火,照不到麥田! |
| STORY_C7L4_BEFORE_04 | crow_king | angry |  | 那就用你的國家來抵債! |
| STORY_C7L4_BEFORE_05 | bulldog | serious |  | 大王,先陪他把氣出完吧。 |
| STORY_C7L4_BEFORE_06 | goldie | serious |  | 好!鴉王,來玩!玩完我再想辦法! |

### `c7l4_after`:第七章結局

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7L4_AFTER_01 | goldie | tired |  | 一堆營火不夠……我沒有別的光了。 |
| STORY_C7L4_AFTER_02 | narrator |  | c6_prologue_2 | 這時,山腳下亮起了一盞燈。然後是第二盞。 |
| STORY_C7L4_AFTER_03 | narrator |  |  | 是卡美洛的居民。每一隻狗,都提著自家的燈。 |
| STORY_C7L4_AFTER_04 | bulldog | happy |  | 大王,他們說:上次開錯了門。這次來開燈。 |
| STORY_C7L4_AFTER_05 | narrator |  |  | 一盞、十盞、一百盞。整座山丘亮得像一顆星。 |
| STORY_C7L4_AFTER_06 | crow_king | surprised |  | ……這不是劍的光。 |
| STORY_C7L4_AFTER_07 | goldie | happy |  | 是大家的光。以後每年秋天都點。 |
| STORY_C7L4_AFTER_08 | crow_king | normal |  | 這一筆,帳上要怎麼記? |
| STORY_C7L4_AFTER_09 | bulldog | happy |  | 不用記。這不是欠的,是送的。 |
| STORY_C7L4_AFTER_10 | crow | normal |  | 大王,那一欄空著就好。我教你。 |
| STORY_C7L4_AFTER_11 | narrator |  |  | 鴉王把寫著「卡美洛」的那一頁撕了下來。 |
| STORY_C7L4_AFTER_12 | crow_king | happy |  | 帳本不記禮物。小狗國王,明年見。 |
| STORY_C7L4_AFTER_13 | crow_king | normal |  | 下一行是月光。那一筆,欠的不只是你。 |
| STORY_C7L4_AFTER_14 | crow | normal |  | 大王!這次沒有零食,我也想留下來! |

### `c7_teaser`:第八章預告

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C7_TEASER_01 | narrator |  | c4_ending_3 | 鴉群回家的那一晚,石陣那邊傳來一聲長長的狼嚎。 |
| STORY_C7_TEASER_02 | mordred | normal |  | ……那個聲音。老國王答應過牠:下一個王,是牠的學生。 |
| STORY_C7_TEASER_03 | mordred | sad |  | ……那個學生,就是我。 |

## 23. 第八至十章的對白

第八、九、十章的逐句腳本在各章動工時補進本文件(第 24 至 26 節),寫法與第 22 節相同。大綱以第 19 節為準。

## 24. 第八章「月狼王的嚎叫」對白腳本(2026-12-17 重編定稿,共 58 句;已做進遊戲)

格式同第 22 節。第八章的同伴是貝德維爾與蘭斯洛特;莫德雷德同行(只在對白出現,不是戰鬥同伴);湖中仙女在 8-1、
摩根娜在 8-3 出場。場景沿用第三章的外觀(迷霧湖畔、妖精森林、摩根娜之塔、月光石陣)。
旁白頁沿用既有的繪本插畫(沒有新畫的圖);月狼王頭像由既有頭目圖裁切。

### `c8_prologue`:第八章開場繪本(第八章新遊戲時,8-1 之前)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8_PROLOGUE_01 | narrator |  | ending_3 | 鴉群回家之後，卡美洛的夜晚多了一百盞小燈。 |
| STORY_C8_PROLOGUE_02 | narrator |  | teaser_2 | 可是月光石陣那邊，每晚都傳來狼嚎。 |
| STORY_C8_PROLOGUE_03 | narrator |  | prologue_1 | 很久以前，老國王和月狼王在石陣立過約定。 |
| STORY_C8_PROLOGUE_04 | narrator |  |  | 狼群不越過石陣。條件是:下一個王,由月狼王來教。 |
| STORY_C8_PROLOGUE_05 | narrator |  | c6_ending_2 | 劍回到湖裡的那一天，石陣上的月光也熄了。 |

### `c8l1_before`:8-1 迷霧湖畔:湖畔的爪印

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L1_BEFORE_01 | lady_lake | worried |  | 金毛，石陣的月光熄了。狼群正在過來。 |
| STORY_C8L1_BEFORE_02 | goldie | surprised |  | 是因為我把劍還給妳了嗎？ |
| STORY_C8L1_BEFORE_03 | lady_lake | normal |  | 劍沒有錯。只是有人還在等一個答案。 |
| STORY_C8L1_BEFORE_04 | mordred | normal |  | ……是我的老師。月狼王。 |
| STORY_C8L1_BEFORE_05 | lancelot | serious |  | 腳印很新。牠們已經到湖邊了。 |

### `c8l1_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L1_AFTER_01 | goldie | normal |  | 這些影子狼只是來探路的。 |
| STORY_C8L1_AFTER_02 | mordred | sad |  | 他教了我十年,要我當下一個王。 |
| STORY_C8L1_AFTER_03 | mordred | sad |  | 「不是你。」那句話,也毀了他的約定。 |
| STORY_C8L1_AFTER_04 | goldie | normal |  | 所以這一筆,老國王欠的是你們兩個。 |

### `c8l2_before`:8-2 妖精森林:越界的狼群

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L2_BEFORE_01 | moon_wolf | normal |  | 莫德雷德。你居然在替撿樹枝的狗巡邏？ |
| STORY_C8L2_BEFORE_02 | mordred | angry |  | 我是自己要來的。沒有人命令我。 |
| STORY_C8L2_BEFORE_03 | moon_wolf | angry |  | 最強的才配帶路。這是我教你的第一課。 |
| STORY_C8L2_BEFORE_04 | goldie | normal |  | 月狼王先生，你也是迷路了嗎？ |
| STORY_C8L2_BEFORE_05 | moon_wolf | normal |  | 我沒有迷路。我來帶我的學生回家。 |

### `c8l2_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L2_AFTER_01 | narrator |  | c3_prologue_1 | 月狼王退回霧裡，只留下一句話。 |
| STORY_C8L2_AFTER_02 | moon_wolf | normal |  | 月亮升到石陣正上方時，讓你們的王一個人來。 |
| STORY_C8L2_AFTER_03 | mordred | sad |  | 他要單挑。輸的那一邊，要跟著贏的走。 |
| STORY_C8L2_AFTER_04 | goldie | surprised |  | 一個人？可是玩要大家一起才好玩呀。 |

### `c8_camp1`:第八章營地(8-2 之後)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8_CAMP1_01 | mordred | normal |  | 那個黑狼紋章，是他給我的。 |
| STORY_C8_CAMP1_02 | mordred | sad |  | 他說：戴著它，就不用等別人選你。 |
| STORY_C8_CAMP1_03 | goldie | normal |  | 那你現在還在等嗎？ |
| STORY_C8_CAMP1_04 | mordred | smirk |  | ……你問問題的方式，真的很討厭。 |
| STORY_C8_CAMP1_05 | merlin | proud |  | 老國王從來沒有贏過月狼王。一次也沒有。 |
| STORY_C8_CAMP1_06 | bulldog | happy |  | 可是他們一起嚎過。我在門外聽見的。 |
| STORY_C8_CAMP1_07 | mordred | normal |  | ……這是我的帳。不該由你們來還。 |

### `c8l3_before`:8-3 摩根娜之塔:塔下的試煉

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L3_BEFORE_01 | bulldog | serious |  | 大王!莫德雷德的鋪蓋是空的! |
| STORY_C8L3_BEFORE_02 | bulldog | serious |  | 巡邏表上只有一行:「今晚,石陣。一個人。」 |
| STORY_C8L3_BEFORE_03 | morgana_true | smile |  | 哎呀,整個狼群都圍到我的塔下來了。 |
| STORY_C8L3_BEFORE_04 | lancelot | serious |  | 他想一個人把帳還掉。跟以前一樣,全都自己扛。 |
| STORY_C8L3_BEFORE_05 | goldie | serious |  | 不行。他已經不是一個人了。 |
| STORY_C8L3_BEFORE_06 | bulldog | serious |  | 圓桌的規矩:要去,就一起去。 |

### `c8l3_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L3_AFTER_01 | goldie | surprised |  | 狼群……讓路了。 |
| STORY_C8L3_AFTER_02 | lancelot | normal |  | 狼只替牠們認可的對手讓路。 |
| STORY_C8L3_AFTER_03 | morgana_true | smile |  | 快去。他已經一個人站在石陣裡了。 |
| STORY_C8L3_AFTER_04 | goldie | happy |  | 走!大家一起去,一個也不能少! |

### `c8l4_before`:8-4 月光石陣:月狼王

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L4_BEFORE_01 | mordred | angry |  | 老師。我一個人來了。約定由我來還! |
| STORY_C8L4_BEFORE_02 | moon_wolf | normal |  | 你還不了。你不是王。讓王來。 |
| STORY_C8L4_BEFORE_03 | goldie | normal |  | 我來了!不過不是一個人。他們自己跟來的。 |
| STORY_C8L4_BEFORE_04 | moon_wolf | angry |  | 那就證明給我看。你憑甚麼走在最前面? |
| STORY_C8L4_BEFORE_05 | mordred | angry |  | 老師!這一場,我站在他這一邊! |
| STORY_C8L4_BEFORE_06 | goldie | happy |  | 月狼王,來玩!贏的人教輸的人嚎! |

### `c8l4_after`:第八章結局

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8L4_AFTER_01 | narrator |  | c6_prologue_2 | 金毛仰起頭，對著月亮嚎了一聲。難聽極了。 |
| STORY_C8L4_AFTER_02 | narrator |  |  | 貝德維爾跟著嚎。蘭斯洛特也嚎。沒有一個在調上。 |
| STORY_C8L4_AFTER_03 | moon_wolf | happy |  | 哈哈哈！我一百年沒聽過這麼難聽的嚎叫！ |
| STORY_C8L4_AFTER_04 | moon_wolf | normal |  | 狼群也不是最強的那一隻在帶。 |
| STORY_C8L4_AFTER_05 | moon_wolf | happy |  | 是嚎得最難聽，大家還願意跟著嚎的那一隻。 |
| STORY_C8L4_AFTER_06 | mordred | normal |  | 老師。這個紋章，還給你。 |
| STORY_C8L4_AFTER_07 | mordred | smirk |  | 這一次是我自己選的。不是等著被選。 |
| STORY_C8L4_AFTER_08 | moon_wolf | normal |  | 石陣裡你的位子，我替你留著。想嚎就回來。 |
| STORY_C8L4_AFTER_09 | moon_wolf | normal |  | 老國王欠我一個學生。你還了我一個會自己選的。 |
| STORY_C8L4_AFTER_10 | goldie | happy |  | 約定改一下：誰想嚎，就一起嚎！ |

### `c8_teaser`:第九章預告

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C8_TEASER_01 | narrator |  | teaser_3 | 那一晚，湖面浮起一顆顆發光的泡泡。 |
| STORY_C8_TEASER_02 | lady_lake | worried |  | 是里昂尼斯的泡泡……水母女皇快撐不住了。 |

## 25. 第九章「水母女皇與泡泡之國」對白腳本(2026-12-17 重編定稿,共 63 句;已做進遊戲)

格式同第 22 節。第九章的同伴是貝德維爾與崔斯坦;章魚王帶路(只在對白出現)。場景沿用第四章的外觀(黃金海灘、珊瑚礁、
沉沒之城、沉沒宮殿)。旁白頁沿用既有的繪本插畫(沒有新畫的圖);水母女皇頭像由既有頭目圖裁切。

### `c9_prologue`:第九章開場繪本(第九章新遊戲時,9-1 之前)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9_PROLOGUE_01 | narrator |  | c3_ending_3 | 狼群學會新的嚎法之後，邊境安靜了三天。 |
| STORY_C9_PROLOGUE_02 | narrator |  | c4_prologue_1 | 第四天，湖面、井裡、連湯碗裡，都冒出發光的泡泡。 |
| STORY_C9_PROLOGUE_03 | narrator |  | prologue_1 | 很久以前,老國王用劍的魔法,替里昂尼斯撐起大泡泡。 |
| STORY_C9_PROLOGUE_04 | narrator |  |  | 水母女皇在外面擋海。老國王每年送一船糧食。 |
| STORY_C9_PROLOGUE_05 | narrator |  | c6_ending_2 | 劍回到湖裡之後，泡泡一天比一天薄。 |

### `c9l1_before`:9-1 黃金海灘:滿地的泡泡

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L1_BEFORE_01 | tristan | surprised |  | 海灘上全是泡泡！連我的豎琴裡都有！ |
| STORY_C9L1_BEFORE_02 | merlin | worried |  | 那是里昂尼斯的求救信號。大泡泡在漏氣。 |
| STORY_C9L1_BEFORE_03 | goldie | normal |  | 泡泡破掉的話，裡面的大家會怎樣？ |
| STORY_C9L1_BEFORE_04 | merlin | worried |  | 會濕掉。全部。包括他們的床。 |
| STORY_C9L1_BEFORE_05 | goldie | serious |  | 那不行！睡覺的地方不可以濕！ |

### `c9l1_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L1_AFTER_01 | bulldog | normal |  | 螃蟹們不是來打架的。牠們在搬家。 |
| STORY_C9L1_AFTER_02 | tristan | serious |  | 連螃蟹都往岸上逃……下面一定很糟。 |
| STORY_C9L1_AFTER_03 | kraken | normal |  | 金毛！這邊！我載你們下去！ |
| STORY_C9L1_AFTER_04 | goldie | happy |  | 章魚王！你的觸手剛好當滑梯！ |

### `c9l2_before`:9-2 珊瑚礁:不睡覺的女皇

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L2_BEFORE_01 | kraken | normal |  | 女皇一個人在外面擋著海，一百天沒睡了。 |
| STORY_C9L2_BEFORE_02 | goldie | surprised |  | 一百天？我一天要睡三次耶！ |
| STORY_C9L2_BEFORE_03 | jellyfish_queen | angry |  | 誰在那裡吵？陸上的，回去！這裡不需要你們。 |
| STORY_C9L2_BEFORE_04 | tristan | normal |  | 女皇陛下，我們是來幫忙的。 |
| STORY_C9L2_BEFORE_05 | jellyfish_queen | normal |  | 崔斯坦?那個跑去學唱歌的小短腿? |
| STORY_C9L2_BEFORE_06 | jellyfish_queen | angry |  | 幫忙？上一個說要幫忙的，把劍丟回湖裡了！ |

### `c9l2_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L2_AFTER_01 | narrator |  | teaser_3 | 女皇的觸手一直舉著。放下一根，泡泡就凹下去一塊。 |
| STORY_C9L2_AFTER_02 | jellyfish_queen | sleepy |  | 我沒有累。我只是……讓眼睛休息一下。 |
| STORY_C9L2_AFTER_03 | goldie | normal |  | 妳舉著的那些，可以分我們一根嗎？ |
| STORY_C9L2_AFTER_04 | jellyfish_queen | angry |  | 不行！你們舉不好！這是我的工作！ |
| STORY_C9L2_AFTER_05 | narrator |  |  | 金毛還是伸手去扶。「啵」——泡泡破了一個角。 |
| STORY_C9L2_AFTER_06 | goldie | tired |  | ……對不起。我以為只要用力就好。 |
| STORY_C9L2_AFTER_07 | jellyfish_queen | angry |  | 看見了嗎?這就是我不放手的原因! |

### `c9_camp1`:第九章營地(9-2 之後)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9_CAMP1_01 | tristan | normal |  | 金毛,那不是力氣的問題。是拍子不對。 |
| STORY_C9_CAMP1_02 | tristan | happy |  | 我媽媽的搖籃曲,就是里昂尼斯吹泡泡的拍子! |
| STORY_C9_CAMP1_03 | tristan | happy |  | 歌詞是：泡泡要大家一起吹，才不會破。 |
| STORY_C9_CAMP1_04 | bulldog | serious |  | 她不是不要幫忙。她是怕一放手，就全塌了。 |
| STORY_C9_CAMP1_05 | goldie | normal |  | 我懂。我叼著太多樹枝的時候，也不敢張嘴。 |
| STORY_C9_CAMP1_06 | merlin | proud |  | 這大概是老夫聽過最準確的比喻。 |
| STORY_C9_CAMP1_07 | goldie | happy |  | 所以要有人先幫她接住一根！ |

### `c9l3_before`:9-3 沉沒之城:泡泡的裂縫

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L3_BEFORE_01 | kraken | normal |  | 糟了！泡泡頂上裂了一條縫！ |
| STORY_C9L3_BEFORE_02 | jellyfish_queen | angry |  | 都是你們吵的！走開，我自己補！ |
| STORY_C9L3_BEFORE_03 | goldie | serious |  | 貝德維爾,盾牌頂住那邊!崔斯坦,唱! |
| STORY_C9L3_BEFORE_04 | tristan | happy |  | 大家跟著拍子——吸,呼!吸,呼! |
| STORY_C9L3_BEFORE_05 | bulldog | happy |  | 末將頂住了！泡泡好軟！ |

### `c9l3_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L3_AFTER_01 | narrator |  | c4_ending_1 | 裂縫合起來了。這一次，不是女皇一個人補的。 |
| STORY_C9L3_AFTER_02 | jellyfish_queen | normal |  | ……你們舉得，還可以。 |
| STORY_C9L3_AFTER_03 | jellyfish_queen | normal |  | ……那首歌。我以為早就沒有誰記得了。 |
| STORY_C9L3_AFTER_04 | goldie | happy |  | 那妳可以放下一根觸手了嗎？ |
| STORY_C9L3_AFTER_05 | jellyfish_queen | angry |  | 得寸進尺！要我放手，先贏過我再說！ |

### `c9l4_before`:9-4 沉沒宮殿:水母女皇

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L4_BEFORE_01 | jellyfish_queen | angry |  | 我撐了一百天。憑甚麼相信你們撐得住？ |
| STORY_C9L4_BEFORE_02 | goldie | normal |  | 不用相信我一個。妳看後面。 |
| STORY_C9L4_BEFORE_03 | tristan | happy |  | 岸上的大家，也都在吹泡泡了喔！ |
| STORY_C9L4_BEFORE_04 | jellyfish_queen | sleepy |  | 我……才沒有想睡…… |
| STORY_C9L4_BEFORE_05 | goldie | happy |  | 女皇陛下，來玩！輸的人要去睡午覺！ |

### `c9l4_after`:第九章結局

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9L4_AFTER_01 | narrator |  | c4_ending_1 | 女皇輸了。她放下第一根觸手。泡泡沒有塌。 |
| STORY_C9L4_AFTER_02 | narrator |  |  | 螃蟹、小水母、章魚王、圓桌騎士，全都在吹。 |
| STORY_C9L4_AFTER_03 | jellyfish_queen | normal |  | 泡泡……比我一個人撐的時候還要圓。 |
| STORY_C9L4_AFTER_04 | jellyfish_queen | normal |  | 小短腿。你去學唱歌,學對了。 |
| STORY_C9L4_AFTER_05 | tristan | happy |  | 下次守夜算我一份,女皇陛下! |
| STORY_C9L4_AFTER_06 | kraken | normal |  | 女皇，妳的床，我一直幫妳鋪著。 |
| STORY_C9L4_AFTER_07 | jellyfish_queen | sleepy |  | 那我就……只睡一下下…… |
| STORY_C9L4_AFTER_08 | narrator |  | c4_ending_2 | 她睡了整整三天。泡泡一次也沒有破。 |
| STORY_C9L4_AFTER_09 | goldie | normal |  | 守護大家，不是一個人不睡覺。 |
| STORY_C9L4_AFTER_10 | goldie | happy |  | 是大家輪流睡覺！ |
| STORY_C9L4_AFTER_11 | merlin | proud |  | 新的約定：里昂尼斯的泡泡，大家輪流吹。 |
| STORY_C9L4_AFTER_12 | bulldog | happy |  | 糧船也照舊。末將親自押船! |

### `c9_teaser`:第十章預告

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C9_TEASER_01 | narrator |  | teaser_1 | 回到卡美洛的那一晚，圓桌的桌面是燙的。 |
| STORY_C9_TEASER_02 | merlin | worried |  | 桌子底下……有東西醒了。是藍色的火。 |

## 26. 第十章「蒼焰與空盔甲」對白腳本(2026-12-17 重編定稿,共 76 句;已做進遊戲)

格式同第 22 節。第十章是全劇的結局:空盔甲的信、蒼焰成為圓桌的爐火、四位舊王入座;`c10_teaser` 是終幕(結算之後、製作名單之前)。
旁白頁沿用既有的繪本插畫(沒有新畫的圖);蒼焰蜥王頭像由既有頭目圖裁切。
場景:城堡中庭 → 王家圖書館 → 地底的門(阿瓦隆之門的景)→ 水晶洞窟;外觀與音樂借第二章(原先規劃借第三章,
因為故事從卡美洛城裡往地底走,改借城堡的第二章)。同伴是貝德維爾與高文;最後一關蘭斯洛特、崔斯坦也到齊。
結局插畫 `c6_ending_3` 是第一部畫好的圓桌大廳(畫裡沒有蒼焰與四位舊王,他們只在對白裡入座)。

### `c10_prologue`:第十章開場繪本(第十章新遊戲時,10-1 之前)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10_PROLOGUE_01 | narrator |  | teaser_1 | 圓桌的桌面一天比一天燙。連金毛的碗都放不住。 |
| STORY_C10_PROLOGUE_02 | narrator |  | prologue_1 | 很久以前，老國王和地底的蒼焰立過最後一個約定。 |
| STORY_C10_PROLOGUE_03 | narrator |  |  | 圓桌是蓋子。石中劍，是壓住蓋子的那根釘。 |
| STORY_C10_PROLOGUE_04 | narrator |  | c6_ending_2 | 劍回到湖裡之後，蓋子下面的藍色火焰慢慢醒了。 |
| STORY_C10_PROLOGUE_05 | narrator |  | ending_1 | 通往地底的門前，站著一副很眼熟的空盔甲。 |

### `c10l1_before`:10-1 城堡中庭:發燙的城

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L1_BEFORE_01 | merlin | worried |  | 蒼焰是最老的火。沒有人陪，它就越燒越旺。 |
| STORY_C10L1_BEFORE_02 | gawain | serious |  | 城裡的井水都變溫泉了。再燙下去，麵包會烤焦。 |
| STORY_C10L1_BEFORE_03 | goldie | surprised |  | 麵包烤焦？這是國家大事！ |
| STORY_C10L1_BEFORE_04 | green_knight | normal |  | 哈哈哈!小狗國王!一年又一天到了,該我啦! |
| STORY_C10L1_BEFORE_05 | goldie | normal |  | 可是我沒有帽子……而且城堡快燒起來了! |
| STORY_C10L1_BEFORE_06 | green_knight | normal |  | 那我等!先幫你們搬水。高文!別躲了,一起來! |
| STORY_C10L1_BEFORE_07 | lancelot | serious |  | 火蜥蜴從地板縫裡跑出來了。先守住中庭。 |

### `c10l1_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L1_AFTER_01 | bulldog | normal |  | 這些小火蜥蜴不兇。牠們只是在找出口。 |
| STORY_C10L1_AFTER_02 | goldie | normal |  | 梅林，圓桌底下到底有甚麼？ |
| STORY_C10L1_AFTER_03 | merlin | worried |  | 這一次老夫不是「忘了」。是他真的沒有說。 |
| STORY_C10L1_AFTER_04 | merlin | worried |  | 他只交代過一句:「別帶劍下去。」 |
| STORY_C10L1_AFTER_05 | mordred | normal |  | ……他也沒有告訴我。原來不是只瞞著我一個。 |

### `c10l2_before`:10-2 王家圖書館:書架後的樓梯

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L2_BEFORE_01 | merlin | normal |  | 圖書館的地板下，有一道往下的樓梯。 |
| STORY_C10L2_BEFORE_02 | morgana_true | smile |  | 我找了這麼多年的秘密，原來就在書架後面。 |
| STORY_C10L2_BEFORE_03 | lady_lake | normal |  | 劍在我的湖裡睡著。它說：這一次不要叫醒它。 |
| STORY_C10L2_BEFORE_04 | goldie | normal |  | 好。那我們就不帶劍下去。 |

### `c10l2_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L2_AFTER_01 | narrator |  | ending_1 | 樓梯的盡頭有一扇門。門前站著一副空盔甲。 |
| STORY_C10L2_AFTER_02 | goldie | surprised |  | 黑騎士先生？你不是在橋上嗎？ |
| STORY_C10L2_AFTER_03 | black_knight | normal |  | ……帶劍者，不得通過。 |
| STORY_C10L2_AFTER_04 | bulldog | serious |  | 大王手上沒有劍！……大王，樹枝先放下。 |

### `c10_camp1`:第十章營地(10-2 之後)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10_CAMP1_01 | gawain | normal |  | 那副盔甲是老國王的。我認得肩膀上的凹痕。 |
| STORY_C10_CAMP1_02 | bulldog | happy |  | 那是末將小時候撞的。老國王一直沒有修。 |
| STORY_C10_CAMP1_03 | mordred | sad |  | 他寧願把盔甲留在這裡守門，也不告訴任何人。 |
| STORY_C10_CAMP1_04 | goldie | normal |  | 也許他不是不說。是還沒等到可以說的人。 |
| STORY_C10_CAMP1_05 | crow | normal |  | 嘎!報告!鴉群提燈帶大家出城,一隻都沒少! |
| STORY_C10_CAMP1_06 | crow | normal |  | 狼群在趕羊。女皇的泡泡罩住了水井。免費的。 |
| STORY_C10_CAMP1_07 | goldie | surprised |  | 大家……都來了? |
| STORY_C10_CAMP1_08 | merlin | proud |  | 「不是欠的,是送的。」這句話,他們也學會了。 |
| STORY_C10_CAMP1_09 | merlin | proud |  | 金毛，明天你要空著手進去。怕嗎？ |
| STORY_C10_CAMP1_10 | goldie | happy |  | 不怕！空著手，才能握手呀！ |

### `c10l3_before`:10-3 地底的門:空盔甲

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L3_BEFORE_01 | black_knight | normal |  | 帶劍者，不得通過。帶著害怕的，也不得通過。 |
| STORY_C10L3_BEFORE_02 | lancelot | serious |  | 那我們要怎麼證明？ |
| STORY_C10L3_BEFORE_03 | goldie | normal |  | 像平常一樣呀。黑騎士先生，來玩！ |
| STORY_C10L3_BEFORE_04 | black_knight | normal |  | ……「玩」。這個字，我等了很久。 |

### `c10l3_after`

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L3_AFTER_01 | narrator |  | ending_1 | 盔甲跪了下來。胸甲打開，裡面只有一封信。 |
| STORY_C10L3_AFTER_02 | merlin | surprised |  | 是老國王的字。 |
| STORY_C10L3_AFTER_03 | narrator |  | prologue_1 | 「我用劍立了四個約定。劍一鬆手,帳就會來。」 |
| STORY_C10L3_AFTER_04 | narrator |  |  | 「拿劍的國王,沒辦法跟火做朋友。」 |
| STORY_C10L3_AFTER_05 | narrator |  |  | 「所以我請梅林丟樹枝。等一個只會玩的。」 |
| STORY_C10L3_AFTER_06 | narrator |  |  | 「莫德雷德:不是你——因為我捨不得你握一輩子的劍。」 |
| STORY_C10L3_AFTER_07 | mordred | sad |  | ……這種事,當面說啊。笨蛋老頭。 |
| STORY_C10L3_AFTER_08 | merlin | worried |  | 老夫守了這個秘密十年。總算……可以真的忘了。 |
| STORY_C10L3_AFTER_09 | goldie | normal |  | 梅林爺爺,不要忘。講給大家聽。 |

### `c10l4_before`:10-4 水晶洞窟:蒼焰蜥王

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L4_BEFORE_01 | azure_salamander | normal |  | ……一百年了。……終於有人下來。 |
| STORY_C10L4_BEFORE_02 | azure_salamander | normal |  | ……劍呢。……你們是來換一根新釘子的嗎。 |
| STORY_C10L4_BEFORE_03 | goldie | normal |  | 沒有劍。我把它還回去了。 |
| STORY_C10L4_BEFORE_04 | azure_salamander | surprised |  | ……沒有劍。……那你拿甚麼壓住我。 |
| STORY_C10L4_BEFORE_05 | goldie | happy |  | 不壓！蒼焰先生，來玩！玩累了，就上來坐！ |

### `c10l4_after`:第十章結局(全劇的結局)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10L4_AFTER_01 | narrator |  | c6_prologue_2 | 蒼焰蜥王玩到連火焰都變成了暖暖的顏色。 |
| STORY_C10L4_AFTER_02 | azure_salamander | happy |  | ……一百年。……沒有人問過我，要不要上去。 |
| STORY_C10L4_AFTER_03 | goldie | normal |  | 圓桌還有位子。你坐中間，大家就不會冷。 |
| STORY_C10L4_AFTER_04 | narrator |  | c6_ending_3 | 那一天，蒼焰走上樓梯，成了圓桌中央的爐火。 |
| STORY_C10L4_AFTER_05 | narrator |  |  | 鴉王來了。月狼王來了。水母女皇裝在大泡泡裡，也來了。 |
| STORY_C10L4_AFTER_06 | crow_king | happy |  | 這張桌子，沒有欠任何人。我查過帳了。 |
| STORY_C10L4_AFTER_07 | moon_wolf | happy |  | 位子不是照強弱排的。很好。 |
| STORY_C10L4_AFTER_08 | jellyfish_queen | sleepy |  | 這裡好暖……我再睡一下下…… |
| STORY_C10L4_AFTER_09 | green_knight | normal |  | 等等!還有我的帳!一年又一天,該我打你的帽子! |
| STORY_C10L4_AFTER_10 | goldie | normal |  | 可是我沒有帽子呀。王冠早就放下了。 |
| STORY_C10L4_AFTER_11 | narrator |  |  | 綠騎士摘下自己的葉子帽,輕輕放在金毛頭上。 |
| STORY_C10L4_AFTER_12 | green_knight | normal |  | 沒有劍,總要有頂帽子!……好,打過了。哈哈哈! |
| STORY_C10L4_AFTER_13 | green_knight | normal |  | 高文!你欠了十年。罰你每年來幫我修樹籬! |
| STORY_C10L4_AFTER_14 | gawain | happy |  | 是!……這是我聽過最好的處罰! |
| STORY_C10L4_AFTER_15 | mordred | smirk |  | 沒有劍的國王。……虧你想得出來。 |
| STORY_C10L4_AFTER_16 | lady_lake | smile |  | 劍在湖底睡得很好。它說，這張桌子比它管用。 |
| STORY_C10L4_AFTER_17 | merlin | proud |  | 老國王等的，就是這一天。 |
| STORY_C10L4_AFTER_18 | goldie | happy |  | 桌子夠大，就不需要劍！……可以開飯了嗎？ |

### `c10_teaser`:終幕(第十章結算之後、製作名單之前)

| 鍵 | speaker | 表情 | 插畫 | 對白(繁體中文定稿) |
| --- | --- | --- | --- | --- |
| STORY_C10_TEASER_01 | narrator |  | round_table_homecoming.webp | 很久以後，卡美洛的孩子們這樣說故事： |
| STORY_C10_TEASER_02 | narrator |  |  | 從前有一位國王。他沒有劍，只有一張很大的桌子。 |
| STORY_C10_TEASER_03 | narrator |  |  | 一頂葉子做的帽子,和一根怎麼也不肯放下的樹枝。 |
| STORY_C10_TEASER_04 | narrator |  | prologue_4 | 山丘上,又有一根樹枝飛了出去。 |
| STORY_C10_TEASER_05 | narrator |  |  | 這一次,大家都看見是誰丟的。 |
