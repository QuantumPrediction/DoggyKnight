# 《黃金騎士》第二部《無劍之王》故事設定與對白（第 7–10 章）

版本：v1.5.0（2026-12-23，依擁有人核准 [`20261216-INT-story-arc2-proposal.md`](requests/20261216-INT-story-arc2-proposal.md) 正式定案並實作）。

本文件為第二部《無劍之王》（第 7–10 章，接續於邊境討伐流程、不更動第一部 v13 存檔結構）之唯一對白依據，沿用 `StoryDoc.parse("res://docs/STORY_ARC2.md")` 表格格式，並由 `tools/build_arc2_story.py` 編譯至 `data/story/arc2/*.tres`，所有三語文字存放於 `i18n/story.csv`（每句嚴格 ≤ 26 個中文字、無血腥、以「邀請」收場）。

## 1. 核心命題

> **石中劍選了金毛，可是金毛把劍與劍鞘都還給了湖。沒有劍，還算是國王嗎？**

老犬王當年靠石中劍與邊境四位「舊王」各立一約；寶劍沉回阿瓦隆之湖後，四道古約同時失效。四位舊王依次來到邊境，不是為了侵略，而是來問同一句話——並由四位同伴的長處與金毛的「邀請」給出答案。

## 2. 新增四位舊王角色（`assets/portraits/<speaker>/normal.png`，`48×48` RGB）

| speaker 代號 | 名牌 | 性格與委屈 | 贈予稱號（英雄圖鑑來歷） |
| --- | --- | --- | --- |
| `crow_king` | 鴉王 | 甚麼都記在帳本上的老烏鴉；沒了劍光燈塔，鴉群迷路了一整個秋天 | 〈森林遊俠〉鴉王羽飾 |
| `moon_wolf` | 月狼王 | 贈予莫德雷德黑狼紋章的古狼；信奉「最強者為王」 | 〈月光賢者〉月狼認可 |
| `jellyfish_queen` | 水母女皇 | 劍鞘歸湖後獨自用觸手撐住里昂尼斯大泡泡，累到發脾氣 | 〈聖盾守衛〉泡泡護盾 |
| `azure_salamander` | 蒼焰蜥王 | 守在卡美洛圓桌地底水晶洞窟的古火看守者 | 〈風暴術士〉＆〈黎明騎士〉蒼焰光輝 |

## 3. 四章對白腳本（`data/story/arc2/*.tres`）

### `c7_before`:第 7 章〈鴉王的帳本〉——開打前

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C7_BEFORE_01 | crow | normal |
| STORY_C7_BEFORE_02 | crow_king | normal |
| STORY_C7_BEFORE_03 | crow_king | normal |
| STORY_C7_BEFORE_04 | bulldog | serious |
| STORY_C7_BEFORE_05 | crow_king | normal |
| STORY_C7_BEFORE_06 | crow_king | normal |
| STORY_C7_BEFORE_07 | goldie | surprised |
| STORY_C7_BEFORE_08 | crow_king | normal |
| STORY_C7_BEFORE_09 | goldie | serious |

### `c7_after`:第 7 章〈鴉王的帳本〉——和解結局

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C7_AFTER_01 | crow_king | normal |
| STORY_C7_AFTER_02 | goldie | happy |
| STORY_C7_AFTER_03 | bulldog | happy |
| STORY_C7_AFTER_04 | crow | normal |
| STORY_C7_AFTER_05 | crow_king | normal |
| STORY_C7_AFTER_06 | bulldog | normal |
| STORY_C7_AFTER_07 | crow_king | normal |
| STORY_C7_AFTER_08 | crow_king | normal |
| STORY_C7_AFTER_09 | goldie | happy |

### `c8_before`:第 8 章〈月狼王的嚎叫〉——開打前

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C8_BEFORE_01 | moon_wolf | normal |
| STORY_C8_BEFORE_02 | mordred | normal |
| STORY_C8_BEFORE_03 | moon_wolf | normal |
| STORY_C8_BEFORE_04 | lancelot | serious |
| STORY_C8_BEFORE_05 | moon_wolf | normal |
| STORY_C8_BEFORE_06 | mordred | angry |
| STORY_C8_BEFORE_07 | moon_wolf | normal |
| STORY_C8_BEFORE_08 | goldie | serious |
| STORY_C8_BEFORE_09 | bulldog | serious |

### `c8_after`:第 8 章〈月狼王的嚎叫〉——和解結局

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C8_AFTER_01 | moon_wolf | normal |
| STORY_C8_AFTER_02 | goldie | happy |
| STORY_C8_AFTER_03 | lancelot | surprised |
| STORY_C8_AFTER_04 | bulldog | happy |
| STORY_C8_AFTER_05 | mordred | normal |
| STORY_C8_AFTER_06 | moon_wolf | normal |
| STORY_C8_AFTER_07 | moon_wolf | normal |
| STORY_C8_AFTER_08 | mordred | normal |
| STORY_C8_AFTER_09 | mordred | sad |
| STORY_C8_AFTER_10 | moon_wolf | normal |

### `c9_before`:第 9 章〈水母女皇與泡泡之國〉——開打前

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C9_BEFORE_01 | tristan | serious |
| STORY_C9_BEFORE_02 | jellyfish_queen | normal |
| STORY_C9_BEFORE_03 | jellyfish_queen | normal |
| STORY_C9_BEFORE_04 | gawain | serious |
| STORY_C9_BEFORE_05 | jellyfish_queen | normal |
| STORY_C9_BEFORE_06 | tristan | surprised |
| STORY_C9_BEFORE_07 | jellyfish_queen | normal |
| STORY_C9_BEFORE_08 | goldie | serious |
| STORY_C9_BEFORE_09 | gawain | happy |

### `c9_after`:第 9 章〈水母女皇與泡泡之國〉——和解結局

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C9_AFTER_01 | tristan | happy |
| STORY_C9_AFTER_02 | kraken | normal |
| STORY_C9_AFTER_03 | gawain | happy |
| STORY_C9_AFTER_04 | jellyfish_queen | normal |
| STORY_C9_AFTER_05 | goldie | happy |
| STORY_C9_AFTER_06 | tristan | happy |
| STORY_C9_AFTER_07 | jellyfish_queen | normal |
| STORY_C9_AFTER_08 | goldie | happy |
| STORY_C9_AFTER_09 | jellyfish_queen | normal |

### `c10_before`:第 10 章〈蒼焰與空盔甲〉——終章開打前

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C10_BEFORE_01 | merlin | worried |
| STORY_C10_BEFORE_02 | morgana_true | angry |
| STORY_C10_BEFORE_03 | lady_lake | normal |
| STORY_C10_BEFORE_04 | black_knight | normal |
| STORY_C10_BEFORE_05 | merlin | surprised |
| STORY_C10_BEFORE_06 | black_knight | normal |
| STORY_C10_BEFORE_07 | black_knight | normal |
| STORY_C10_BEFORE_08 | azure_salamander | normal |
| STORY_C10_BEFORE_09 | azure_salamander | normal |
| STORY_C10_BEFORE_10 | morgana_true | normal |
| STORY_C10_BEFORE_11 | goldie | happy |

### `c10_after`:第 10 章〈蒼焰與空盔甲〉——第二部大結局

| 鍵 | speaker | 表情 |
| --- | --- | --- |
| STORY_C10_AFTER_01 | merlin | proud |
| STORY_C10_AFTER_02 | morgana_true | smile |
| STORY_C10_AFTER_03 | azure_salamander | normal |
| STORY_C10_AFTER_04 | goldie | happy |
| STORY_C10_AFTER_05 | azure_salamander | normal |
| STORY_C10_AFTER_06 | lady_lake | smile |
| STORY_C10_AFTER_07 | black_knight | normal |
| STORY_C10_AFTER_08 | bulldog | happy |
| STORY_C10_AFTER_09 | lancelot | happy |
| STORY_C10_AFTER_10 | mordred | normal |
| STORY_C10_AFTER_11 | goldie | happy |
| STORY_C10_AFTER_12 | merlin | proud |
