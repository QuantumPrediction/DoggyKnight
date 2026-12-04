# 三職必殺技的原速演出

騎士從自己身邊揮出金弧。法師的星核對準當次選中的目標，沒有敵人時落在自己身邊。弓手的五道風尾各掛在原來的實箭上，跟隨實箭回收。三職蓄力、就緒印記和一行招式名都採用這輪 GPT Image 繪製的兩張原稿。原稿與遊戲用圖尺寸、SHA-256 均可查閱。[原速示範](https://doggy-knight-playtest.quantumprediction.chatgpt.site/ultimates/) · [原稿指紋](source/art.json) · [八組畫面巡查](surfaces.md)

對照組為 [#40](https://github.com/QuantumPrediction/DoggyKnight/pull/40) 的 `085e6ba4cce580be125ef2688136fce91559d957`，tree `3c5d9979a68ff7419e45e9496edcf46936440158`。專項使用 Linux、Godot 4.7.2、X11、Mesa llvmpipe、GL Compatibility、360×640、固定 60 Hz。每個職業在獨立程序中重開同一片戰場，以實際 Space 輸入啟動必殺。四名敵人由固定位置開始，其中一名為真正射出箭線的敵弓手。這是設置好的遭遇，可檢查演出與判定的關係。目標玩家試玩仍為 0。

## 招式與危險同時發生的瞬間

同一物理幀內擷取兩次渲染，第二張只暫停繪製那名敵弓手的預警。下表量度以角色為中心、半徑 28 實體像素內，兩張圖至少一個 RGB 通道相差 24 或以上的像素。正值表示在該位置可歸因於敵方箭線的畫素數。真人能否認出危險，要另外觀察。

| 職業 | 起手後第 10 幀，舊 → 新 | 第 20 幀出招，舊 → 新 | 第 26 幀，舊 → 新 |
| --- | ---: | ---: | ---: |
| 騎士 | 0 → 234 | 0 → 74 | 0 → 202 |
| 法師 | 0 → 201 | 0 → 62 | 0 → 246 |
| 弓箭手 | 0 → 177 | 0 → 52 | 0 → 161 |

三職各 92 幀的戰鬥軌跡逐位元組吻合。騎士和法師都在第 20 幀擊倒兩隻稻草人。法師印記中心為 (100.80534, 148.65773)，角色在 (70, 159)，法陣半徑為 48 個世界單位。弓手在第 20 幀放出五箭，所選稻草人在第 26 及 27 幀分別受到 20、11 傷害。暫停、必殺及護陣按鈕的矩形、鏡頭與射線幾何逐樣本吻合。第 90 幀三職整幅畫面都與舊版逐像素相同。[完整量測](comparison.json) · [警示差值圖](warning-deltas.png) · [逐幀紀錄](paired-traces.json.gz)

## 曾經失敗的候選

第一版在命中時出現連擊數，招式畫幅跟著縮小並換位。最終版本在出招前已為連擊預留右欄，同一次施放保留原來的畫幅位置。頭目意圖與觸控元件優先，若安全區找不到空位，當次只顯示場內演出。

第一版把法師的爆發粒子提早建立，也省去了弓手弓身的放光。這改變了經驗珠使用的隨機序列。法師從第 20 幀起有 71 個經驗珠狀態不同，弓手從第 27 幀起有 64 個。部分珠子到第 90 幀仍未收取。最終版恢復原有粒子建立順序，保留各招式的落點、色調及尺度。三職各 92 幀的珠子位置、散落終點、價值與收取狀態再次完全吻合。[三版經驗珠對照](loot-comparison.json)及[逐幀原始記錄](loot-traces.json.gz)保留了這次失敗。首輪弓手擷取亦曾出現 X11 BadShmSeg；最終三職擷取均完成，繪圖驅動程式仍報告不支援變更 VSync。

## 重跑

在對照與候選兩個工作樹使用同一份 [Godot 探針](../../../tools/ultimate_scene_probe.gd) 和 [場景](../../../tools/ultimate_scene_probe.tscn)，都放在各自的 `tools/`，各自以 Godot 匯入專案。於可開 X11 視窗的終端執行以下指令。兩組輸出和玩家資料分開存放。

```sh
bash docs/validation/ultimate-art/tools/run-scenes.sh "$CONTROL_PROJECT" "$OUT/before"
bash docs/validation/ultimate-art/tools/run-scenes.sh "$CANDIDATE_PROJECT" "$OUT/after"
python docs/validation/ultimate-art/tools/compare-scenes.py "$OUT/before" "$OUT/after" --out "$OUT/comparison.json"
python docs/validation/ultimate-art/tools/make-previews.py "$OUT/before" "$OUT/after" --project "$CANDIDATE_PROJECT" --out "$OUT/stills"
```

連續實錄另外以相同輸入逐幀讀取原生 viewport。每職 123 幀、60 fps、2.05 秒，三支影片的七個對照時點全部和獨立擷取逐 RGB 位元組吻合。最初 Movie Maker 沿用 540×960 視窗設定；公開版本取自 360×640 viewport。重跑工具與成片指紋均已保存。[錄影腳本](tools/record-live-frames.sh) · [影片與海報指紋](movies.json) · [三職定格](three-ultimates.webp)

下一次在實體手機保留第一輪無提示試玩，記錄玩家首次看不清的是哪個職業、哪個出招階段，以及當時第一個移動方向。這組固定鏡頭尚未涵蓋所有關卡、頭目意圖或各種瀏海尺寸。手機幀時間、真人可讀性與獨立評分待驗。

完整 Godot 回歸 1,062/1,062，0 個損壞測試檔；網頁測試 11/11。全套退出仍報告資源與 RID 未釋放。獨立封包用正式資源跑過六章 36 關、24 個音軌層、兩張新圖集的載入檢查。網頁首輪乾淨匯入曾有尚未生成字體／翻譯等初始化錯誤，第二次匯入後的正式封包通過。完整紀錄摘要在[發佈檢查](checks.json)。

另外重跑經驗珠及原速錄影時使用下列命令。經驗珠場景與其腳本亦放入兩份工作樹的 `tools/`。

```sh
ULTIMATE_HEADLESS=1 ULTIMATE_SCENE=tools/ultimate_loot_probe.tscn bash docs/validation/ultimate-art/tools/run-scenes.sh "$CONTROL_PROJECT" "$OUT/loot-before"
ULTIMATE_HEADLESS=1 ULTIMATE_SCENE=tools/ultimate_loot_probe.tscn bash docs/validation/ultimate-art/tools/run-scenes.sh "$CANDIDATE_PROJECT" "$OUT/loot-after"
bash docs/validation/ultimate-art/tools/record-live-frames.sh "$CANDIDATE_PROJECT" "$OUT/movies" "$OUT/after"
```
