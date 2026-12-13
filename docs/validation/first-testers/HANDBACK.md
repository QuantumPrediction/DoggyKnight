先不要發 rc18 試玩連結。請決定是否撤回雙版本要求，批准丁允許驗收後以 rc18 替換 rc21，並追認戊。新版補回披風和觸手，把招式提示移到獨立一行。1-4 兩隻稻草人先包圍，其餘延後 3.5 秒接近。

## 線上現況報告

1. https://doggy-knight-playtest.quantumprediction.chatgpt.site/ 部署 53，來源 70e12e3a2d90f8bdeee47636c35242de26bd182c。主線、first、dojo、encounter、recruit、roundtable、shop、roster、lantern、tides、boss、chapel、bridge、trial、field、camp、pastime、training、journal 共用一包。first 清空 persistentPaths，check=1 只查檔。
2. rc21 是網站工具 tools/rc21/build_release.py 由 rc20 延伸的遊戲包，包含雙龍、莫德雷德與試煉改動。PCK 149,952,268 B，SHA-256 e1ff24f1c9dd72703f8da8df6f62e51f77d1502c126bb61f8afc17241f5b5ba8。
3. 遊戲 156,999,171，圖鑑 75,293,941，音樂 16,086,965，必殺 10,021,606，交手 3,452,266，試煉場 2,706,931，營地 1,490,611，無盡 1,034,471，工坊 804,759，圓桌 275,100。影片 10,614,317 已含。總和 268,165,821 B，部署封存 268,380,160 B。
4. R17 交回紀錄（2026-12-12 20:00 香港時間）報稱上限 256 MiB，未獲獨立官方憑據。
5. 最終本體 84,225,375 B，連附頁 122,921,603 B。
6. 擁有人於香港時間 2026-12-12 18:25 選擇「保留普通入口 rc21，兩個指定入口用 rc17」。
7. 方案一替換後約 195,392,025 B，按原指示跳過。方案二共存共 352,391,196 B，即使所有圖零位元組仍有 288,688,102 B。丙未批。方案三移除 rc21 後約 195,392,025 B，須批准丁，可從網站提交恢復。方案四保持原站，採用此項。以上未計新增轉址檔。

## R18 交回

int/first-testers → int/playtest-ready，草稿 https://github.com/QuantumPrediction/DoggyKnight/pull/69。基線 2cbdbe14db01d2c93d583ba30e21b81df1ad8536 → 7293c9abdcc4577ea2c5e9e2e2f9e7099e713c3a。依序由擁有人審核 #67（int/chapter-one-counterplay）、#68（int/first-minute-impact）和本輪。沒有合併。甲有條件允許，乙、丙、丁、戊未填。6b29ab4 和本輪驗收檔未推送。第四章字幕位置維持，仍待擁有人追認。已推送的提交如下。

```
10ca2f477ed2f3dd7025db26faa59dd4cadbc617 [INT][R18-W0] Accept the first-testers scope and fix the comparison baseline
6608934d5aa877215afb44710b3542d631c772b6 [INT][R18-W1] Hold invitations until the actual rc18 launch and document browser checks
55d93d7219042d05b74ee60a585d6280dc01294f [INT][R18-W2] Register connected atlas poses against their original drawing coordinates
60ab03279e7a710eb995ab33f3cc16f24dfcddb9 [INT][R18-W3] Give tactics a separate row and expose warning paths through the lower HUD
deaa48e07bfe5bbc705706ffd117e95cbacd9188 [INT][R18-W4] Split each surround into an opening pair and delayed rank without changing stats
6320f71c4215a6bafc0d7965a6f7508cb291aa5c [INT][R18-W5] Bind formation and caption settings to data, measure real controls and release the temporary fox
3671c123241af9b551ff29d1ed27e06194f382c7 [INT][R18-W6] Record first attempts, atlas registration, live tactics, warnings and exit diagnostics
d8433e206435eee1a4dbdba453d9934345a935b9 [INT][R18-W6] Wait for actual canvas redraws and verify every pose in a rendered reference frame
fe1940a9ba179d625ffd862decfc7bb07e7cbcc6 [INT][R18-W6] Record publication hold, release size, review order and remaining tester gates
75638015c915aa57677b228a50578b8255bfce8b [INT][R18-W2] Apply sprite translation after registration to preserve exact offset changes
7293c9abdcc4577ea2c5e9e2e2f9e7099e713c3a [INT][R18-W1] Record final code revision and all twenty generated web parts
```

## 指標表

|編號|基線|本輪|門檻|達標|
|---|---|---|---|---|
|L1|未核實|部署 53，共 268,165,821 B|七項含上限出處|部分，上限未獨立核實|
|L2|未發布|保留 rc21|按決定欄處理|方案四|
|L3|未發布|122,921,603 B，7+13 段全核，Web 32|建置成功及 19 段指紋|建置通過，實為 20 段|
|L4|欠 rc17|已補 rc17 及 rc18 的程式建置紀錄|一般說明文件|是|
|L5|錯稱可驗 rc17|兩份均首行暫停邀請，各五步|符合現況|是|
|L6|未獨立確認|WebKitGTK 2.54.3，5 種情況|真瀏覽器|是|
|L7|36 張原圖|63,703,094 B，未壓縮|逐張資料與壓後量測|部分，丙未授權|
|A1|158／77／2|全部 0|四邊 0|是|
|A2|23/32 組，79/128 格，最大 211|0/32、0/128，另 91 動作 0|0|是|
|A3|0|0|0|是|
|A4|最低 99.574%|全 100%|每張至少 99.5% 且不退步|是|
|A5|原位置|最大位移 0.00001074，縮放變化 0.00000564%|≤1 邏輯像素、≤2%|是|
|A6|可見碎片|3 頭目 × 4 姿勢無碎片|390×844 對照|是|
|A7|1 失敗|1 通過|先紅後綠|是|
|H1|1648|0，裁字 0|0，時長不減|否|
|H2|42 組皆 0|0|0|是|
|H3|0、507、942、1679、589、0、0|0、0、0、0、0、0、0|0、100、188、335、118、0、0|是|
|C1|3/2，最多倒 4|6/6，最多倒 0|弓法各 ≥5/6，每案倒地 ≤1|是|
|C2|97.0、92.5|33.0、31.5|弓 ≤59、法 ≤52|是|
|C3|騎士 10–25，最短 65.75 秒，遠程最低 46|騎士 15–25，最短 69.00 秒，遠程最低 0|騎士 8–40、≥55 秒、零倒，弓法各 ≥8|否|
|C4|54 筆|54 筆相同|前 3 關傷害與時間相同|是|
|C5|未查|稻草人橫掃佔弓 518/537、法 458/534|先追因|是|
|K1|敵人名稱寫死|walker 欄位|數據驅動且 N1 不變|是|
|K2|字幕前綴|場景設定 143，158×24 區域 0 差異|與舊版相同|是|
|K3|rc16 重疊 60|實際圖像 30 幀 0|先紅後綠|是|
|K4|27/21|0/0|完整回歸兩項均下降|是|
|N1|24+10+3|37 筆全同|五欄相同|是|
|N2|4 頁、11.0 秒、2 卡相隔至少 28.80 秒、橫額 2.45 秒、F2 最低 3.482%|4 頁、11.0 秒、2 卡相隔至少 28.80 秒、橫額 2.45 秒、F2 最低 3.482%|V4–6，≤4 頁、≤20 秒、≤2 卡、≥15 秒、≥1.5 秒、≥3%|是|
|N3|1327|1328，0 失敗，0 腳本錯，退出 0|≥1328 全過|是|
|N4|32，76.65 MB|32，6 項預檢與審核通過，76.65 MB|Web ≥32，≤78 MB|是|
|N5|1,773,333／3,424 μs|1,742,736／4,140 μs|頭目 ≤1.05 倍，p99 ≤1.5 倍|主量測通過，另測超限|
|N6|v13|v13，三檔可續|3/3|是|
|N7|四項關閉|四項關閉|全部 false|是|
|N8|1243、411 各三語|未改文字，數量相同|三語齊全|是|
|N9|四個原 SHA-256|4/4 一致|不得更動|是|
|N10|種子 7 三職進入第二章|三職通過，六章頭目啟動|3+6，無腳本錯|是|
|N11|無|本地 4 份驗收文件，未推送|≤15 份，≤4 MB|是|
|N12|6、75%、60%、30 秒、50%|維持，沒有真人回條|G1 不變|規則是，真人未驗|


## 實際執行的指令和結果尾段

TEST_TIMEOUT=1500 tools/run_tests.sh

```
rc17
Orphan StringName: target (static: 0, total: 3)
Orphan StringName: hit_victims_in_circle (static: 0, total: 1)
Orphan StringName: separation_radius (static: 0, total: 5)
StringName: 222 unclaimed string names at exit.
全部測試通過。
rc18
Orphan StringName: PackedInt32Array (static: 0, total: 1)
Orphan StringName: Rect2i (static: 0, total: 1)
Orphan StringName: PackedInt64Array (static: 0, total: 1)
StringName: 38 unclaimed string names at exit.
全部測試通過。
```

node --test tests/web/*.test.cjs

```
rc17
ℹ fail 0
ℹ cancelled 0
ℹ skipped 0
ℹ todo 0
ℹ duration_ms 261.123464
rc18
ℹ fail 0
ℹ cancelled 0
ℹ skipped 0
ℹ todo 0
ℹ duration_ms 377.703996
```

python3 export/preflight_mobile.py

```
rc17
Payload breakdown: {'ctex_mb': 38.67, 'audio_fonts_imported_mb': 25.72, 'raw_icon_splash_mb': 3.72, 'icu_and_meta_mb': 5.6, 'code_data_mb': 2.94, 'estimated_pck_mb': 76.65}
i18n stats: {'strings_total_keys': 1243, 'strings_en_translated': 1243, 'strings_ja_translated': 1243, 'story_total_keys': 411, 'story_en_translated': 411, 'story_ja_translated': 411}
AUDIT PASS: All pre-submission commercial gates satisfied.

PREFLIGHT PASS: Native Android AAB & iOS Xcode store package ready for signed export.
rc18
Payload breakdown: {'ctex_mb': 38.67, 'audio_fonts_imported_mb': 25.72, 'raw_icon_splash_mb': 3.72, 'icu_and_meta_mb': 5.6, 'code_data_mb': 2.95, 'estimated_pck_mb': 76.65}
i18n stats: {'strings_total_keys': 1243, 'strings_en_translated': 1243, 'strings_ja_translated': 1243, 'story_total_keys': 411, 'story_en_translated': 411, 'story_ja_translated': 411}
AUDIT PASS: All pre-submission commercial gates satisfied.

PREFLIGHT PASS: Native Android AAB & iOS Xcode store package ready for signed export.
```

python3 export/release_audit.py

```
rc17
=== Golden Knight Commercial Release Audit ===
Payload breakdown: {'ctex_mb': 38.67, 'audio_fonts_imported_mb': 25.72, 'raw_icon_splash_mb': 3.72, 'icu_and_meta_mb': 5.6, 'code_data_mb': 2.94, 'estimated_pck_mb': 76.65}
i18n stats: {'strings_total_keys': 1243, 'strings_en_translated': 1243, 'strings_ja_translated': 1243, 'story_total_keys': 411, 'story_en_translated': 411, 'story_ja_translated': 411}
AUDIT PASS: All pre-submission commercial gates satisfied.
rc18
=== Golden Knight Commercial Release Audit ===
Payload breakdown: {'ctex_mb': 38.67, 'audio_fonts_imported_mb': 25.72, 'raw_icon_splash_mb': 3.72, 'icu_and_meta_mb': 5.6, 'code_data_mb': 2.95, 'estimated_pck_mb': 76.65}
i18n stats: {'strings_total_keys': 1243, 'strings_en_translated': 1243, 'strings_ja_translated': 1243, 'story_total_keys': 411, 'story_en_translated': 411, 'story_ja_translated': 411}
AUDIT PASS: All pre-submission commercial gates satisfied.
```

python3 tools/measure_opening_pace.py --output <檔> --jobs 2

```
rc17
mage 19 cautious opening_complete
archer 7 escape opening_complete
archer 7 cautious opening_complete
archer 19 cautious opening_complete
archer 19 escape opening_complete
rc18
mage 19 cautious opening_complete
archer 7 escape opening_complete
archer 7 cautious opening_complete
archer 19 cautious opening_complete
archer 19 escape opening_complete
```

SLIP_ENGINE=webkit node --test tests/web/slip_browser.cjs

```
rc17
ℹ tests 1
ℹ suites 0
ℹ pass 1
ℹ fail 0
ℹ cancelled 0
ℹ skipped 0
ℹ todo 0
ℹ duration_ms 2989.555522
rc18
ℹ tests 1
ℹ suites 0
ℹ pass 1
ℹ fail 0
ℹ cancelled 0
ℹ skipped 0
ℹ todo 0
ℹ duration_ms 2847.558552
```

python3 tools/first_minute/measure.py --output docs/validation/first-testers/metrics.json --checks ../last --frames ../last/frames

```
rc17
commit 2cbdbe14db01d2c93d583ba30e21b81df1ad8536
A1 4 A2 11.0
B1 [82, 82] B12 3424 1773333
C5 [('arc_rune', 3.482), ('starfall', 3.75), ('gale_disc', 3.838)]
wrote ../b/baseline.json
rc18
commit 5690b9074db9bd4efc87fc265ae1d8f341553260
A1 4 A2 11.0
B1 [82, 82] B12 4140 1742736
C5 [('arc_rune', 3.482), ('starfall', 3.751), ('gale_disc', 3.838)]
wrote docs/validation/first-testers/metrics.json
```

完整測試使用 --verbose。站立及 original 由 threats 呼叫。壓測使用 combat_bench.tscn 及 trace，五輪各取中位數。整章按工作單原命令行，三職各六種子。18 次進入第二章後到 640 秒 simulation_limit，退出 1，沒有腳本錯誤。

```
B12 1 4452 1738324
B12 2 3237 1699829
B12 3 3514 1657127
B12 4 3254 1884592
B12 5 3290 1773048
B12 1 5988 1989193
B12 2 3994 1869020
B12 3 3989 1920896
B12 4 4771 1958767
B12 5 4939 1747908
0 base 3252 2086765
0 repo 4323 1761834
1 repo 3714 1701959
1 base 3966 1595074
2 base 3141 1699435
2 repo 3893 1712925
3 repo 4188 1909854
3 base 3277 1660637
4 base 5404 1731069
4 repo 3440 1833860
base [3277, 1699435]
repo [3893, 1761834]
```

A7 與 K3，分別用 --filter=test_atlas_cuts 和 --filter=test_visit_ui。

```
          - goldie/4 alpha on border: expected 0, got 14
          - goldie/5 alpha on border: expected 0, got 32
          - goldie/6 alpha on border: expected 0, got 20

1 tests, 1 failed, 0 broken files

res://tests/line_c/test_atlas_cuts.gd
  ok      test_actual_actor_regions

1 tests, 0 failed, 0 broken files
[platform/analytics] log_event(stage_start, { "chapter": 1, "level": 4, "hero": "golden_knight", "attempt": 1 }) consent=false
  FAIL    test_v1_entrance_stays_above_boss_image
          - V1 actual captain artwork: expected 0, got 60
  FAIL    test_v4_receipt_visible_without_scrolling
          - V4 dedicated action: expected a value, got null

3 tests, 3 failed, 0 broken files
[platform/analytics] log_event(stage_start, { "chapter": 1, "level": 4, "hero": "golden_knight", "attempt": 1 }) consent=false
  ok      test_v1_entrance_stays_above_boss_image
  ok      test_v4_receipt_visible_without_scrolling

3 tests, 0 failed, 0 broken files
WARNING: 8 ObjectDB instances were leaked at exit (run with `--verbose` for details).
   at: cleanup (core/object/object.cpp:2536)
ERROR: 4 resources still in use at exit (run with --verbose for details).
   at: clear (core/io/resource.cpp:822)
```

python3 export/build_web.py 和本機 WebKitGTK ?check=1

```
WARNING: 8 ObjectDB instances were leaked at exit (run with `--verbose` for details).
   at: cleanup (core/object/object.cpp:2536)
ERROR: 4 resources still in use at exit (run with --verbose for details).
   at: clear (core/io/resource.cpp:822)
Web playtest ready in export/build/web (122,921,603 bytes)
黃金騎士 · The Golden Knight
正在核對遊戲引擎…
正在核對六章遊戲資料…
檔案檢查通過。引擎已編譯，六章遊戲資料完整。
```

遊戲資料分段 SHA-256，前七段 WASM，其餘 PCK。

```
2098992a9f7264506a44890b8f046764043688e4969aacee8734a49b50167e76
18531f90c356ff48da2cc561683dd5f5878e2a28dd148ea01bbc3e50a6b6b554
b47a1b73a36d0753ba5898ae711c84342c319215197125f43018fb26d662ffed
e9cee5913e41d659c5fc0d40dfcd972ac958a84792c334e2d35c9e9baa4e93cc
6bda27ab837a6c39f2ce1f3bf6dc82df11f4210d93422cc34310748849d2d611
8ea7ec6cfc99c789e52565048422c91b9613ccdc3a45911fb59cef3e05458c1d
9022a4cf1c867184f14cbb01c07fe7e92ed0ebb629a5c87d6907f4d7e70c388f
90e9308a153eae21886cb5b594013016d8879a133c7c8a51044687ea65862dc9
bd1b177ef5fb7dd1968946a77b1cadcd1f42ded43f23bb50bf9bafa23483c994
69ce7065c618478fe07381014394f8d83401e807e0f1741b83d6dabb2c95c62d
d59566d38f97ca6190abf6cff36d718c0c7591b9479308497803034e81d9f30e
5f70f555f0ea006c198f105ac6d3c66fa1ed366d2fc17e4caafd81f33d608e20
d0a976c60be91fddf5c91266cd3d9f9989f526c7bb35621a5c8d7affa4ad30d3
c92dcd4c4c14787fdd82ab489296afff8f2dbc24959e66e22621922d3c216568
42bdee82084e8c96a3f45360aecb9d69a7f1afe83c445237c3f07f53d8cca299
412125965d990b3acaaabf36e7582b6fe7fe4fee83bb33364e928400d8f0f225
af691abd9d8c119854c4f83795c242d9a65f17aa0f918a596907fea361fc52ac
667ee77eb52243a2a480afa0cda9deaf9936f56d34c56ffc0c4984a17da7d2fd
0b1c85dd5c415146e966eb82b16c2aba2e66d8e19d6dae738ea5e7e34b94e534
332e91b551412350b40806a98e922063147183234b182b5dd9782929504a20b6
```

圖鑑路徑和位元組，各 887×1774。擬用 WebP q90，SSIM 須 ≥0.95。未批准實作，所有壓後大小未知，實際省 0。

```
dist/chapters/room-1-1.webp 2352288
dist/chapters/room-1-2.webp 2251752
dist/chapters/room-1-3.webp 2306558
dist/chapters/room-1-4.webp 2284182
dist/chapters/room-1-5.webp 2372282
dist/chapters/room-1-6.webp 2209014
dist/chapters/room-2-1.webp 1919584
dist/chapters/room-2-2.webp 1677688
dist/chapters/room-2-3.webp 1599834
dist/chapters/room-2-4.webp 1616318
dist/chapters/room-2-5.webp 1852168
dist/chapters/room-2-6.webp 1624222
dist/chapters/room-3-1.webp 1618684
dist/chapters/room-3-2.webp 1930518
dist/chapters/room-3-3.webp 1774802
dist/chapters/room-3-4.webp 1507258
dist/chapters/room-3-5.webp 1602530
dist/chapters/room-3-6.webp 1512726
dist/chapters/room-4-1.webp 1604140
dist/chapters/room-4-2.webp 1912542
dist/chapters/room-4-3.webp 1528744
dist/chapters/room-4-4.webp 2113896
dist/chapters/room-4-5.webp 2086450
dist/chapters/room-4-6.webp 1647666
dist/chapters/room-5-1.webp 1529632
dist/chapters/room-5-2.webp 1447666
dist/chapters/room-5-3.webp 1591164
dist/chapters/room-5-4.webp 1520332
dist/chapters/room-5-5.webp 1565070
dist/chapters/room-5-6.webp 1621284
dist/chapters/room-6-1.webp 1448888
dist/chapters/room-6-2.webp 1479124
dist/chapters/room-6-3.webp 1713742
dist/chapters/room-6-4.webp 1415038
dist/chapters/room-6-5.webp 1752908
dist/chapters/room-6-6.webp 1712400
```

## 證據檔案

本地 docs/validation/first-testers/{baseline.json,metrics.json,README.md,HANDBACK.md}。上層 b/、last/ 的 frames、poses、b/archer、last/proof/{poses,H1,H1-pair,H3,archer}.png，均未推送。舊弓手 44.5 秒倒地，第三格為倒地畫面。

## 被修改的既有測試

tests/line_b/test_visit_ui.gd 的 test_v1_entrance_stays_above_boss_image 由 48×48 假矩形改用實際頭目可見圖像，保留安全區和不重疊斷言。tests/line_a/test_v26_enemies.gd 的狐火測試保留 4.0±0.01，釋放第 286 行建立的臨時物件。

## 偏離本單的地方

使用 Xorg 虛擬顯示和 OpenGL。分數座標起點下取整、終點上取整，按原圖 alpha ≥128 檢查。未改舊量尺。固定攝影先等候重繪。完整回歸零物件資源洩漏，獨立測試與提早退出的探針另有警告。Git 命令列沒有登入，改用 GitHub 逐項提交，與本地 5690b9074db9bd4efc87fc265ae1d8f341553260 逐檔比對只有 export/WEB.md 不同。重建指紋及位元組有波動。H1 原始日文 640、638 幀，舊版 659，另測末段亦有波動。C3 法師種子 7 無傷。N5 獨立另測超限。

## 未驗證

真機、真人、聲音、長時熱機、公開 rc18、獨立驗收機器。

## 學習紀錄

1-4 首戰，種子 1、3、7、11、19、42。同步監聽 player_damaged，堆疊追到普通稻草人橫掃、弓兵箭、隊長投叉、隊長橫掃。按此順序，騎士 59/27/0/18，弓手 518/8/11/0，法師 458/48/0/28。數字逐局與 damage_taken 對上，法師含裝死保命 2 點。普通稻草人見 scarecrow.gd:238，隊長見 scarecrow_captain.gd:255，投射物見 enemy_projectile.gd:217–219。player.gd:299–315 與 level_session.gd:275–277 結算實傷，run_progression.gd:163–176 累加路線與把戲。本組騎士倍率 0.20–0.30，兩遠程 0.85–1.00。playthrough_bot.gd:380–390 在近身時讓遠程後退，遇包圍仍會被追上，逼近邊界也不能一直退。只調本關普通稻草人接近節奏，保留隊長、三組包圍、經驗及掉落。

同一個 2cbdbe1 起點，三職業、cautious、種子 1、3、7、11、19、42。追蹤首戰的實際受擊訊號後，三個方案均保留隊長全套招式。第一案只把關內普通稻草人移速乘 0.62。弓手和法師傷害中位數 67 和 62.5，騎士最低 6，未過 C2/C3。第二案每波先有兩隻包圍，餘下 3、4、3 隻改為 3.5 秒後成排走近，經驗、出場總數和數值不變。第三案僅拆前兩波，末波回到五隻同時包圍，弓手只過 3/6。保留第二案，先守首兩關和騎士威脅，再保遠程通關率。法師種子 7 無傷，未達 C3 每案至少 8 點。三案已用完，留待獨立覆核和真人試玩，不加第四輪。
平移記錄和搬前後共同指紋

```
foes_elements 11 dx -1 29721 96f74d1e201b71bf9826f27237acfd2bc5163f9efd72e3ef5b74a311b4d948be
bosses_royal 9 dx -15 35329 00e0150345e5548ba5e8368b9929c9f20dc88de967a896478599a37f52550a3b
bosses_royal 10 dx -10 33519 cd6725cdc3b2931ab13880f941b2392da0eb2389fc588dbce2fde171e56f21ac
bosses_avalon 3 dx -1 37926 7b8291a04c4411dfaeab92c09f37e0a6ecc76c39b720a05b7ad893b2badab669
bosses_avalon 7 dx -1 44701 e9a08fbcd44f20a5f5f25457d2b60b9bf0cf5feec4c9cf69c5d4f6c4e013697a

```
knight 首戰傷害 [10, 25, 12, 18, 19, 20] → [25, 17, 15, 18, 17, 19]

archer 首戰傷害 [76, 111, 92, 110, 102, 46] → [46, 9, 28, 38, 20, 77]

mage 首戰傷害 [99, 66, 87, 90, 97, 95] → [27, 36, 0, 40, 18, 64]

### ASGA 治理裁決

- 監證師　同機保留原始數據、紅綠紀錄及未通過事項。
- 架構師　保留站點、存檔、職業與既有機制。
- 代碼詩人　依實際繪圖切圖及測試，清除兩項寫死特例。
- 審計師　未通過。完整回歸及本機建置通過，H1、C3、效能重測與真人驗收仍待處理。
