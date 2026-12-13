# 7346a3a 本機重跑

Godot 4.7.2，獨立 worktree。五項均 exit 0。資源匯入前的預檢低估包體，以下手機預檢和審核都在匯入後重跑。兩次固定 12 案以 --compare 比較，12 案遊戲欄位完全相同。弓手 19 cautious 在 1-2 倒一次後過關，弓手 7 cautious 首次過關。未能重現工作單的 11/12，原因未確定，還會和本機 12/12 比較。退出時有資源釋放警告。

## TEST_TIMEOUT=1500 tools/run_tests.sh

```
1320 tests, 0 failed, 0 broken files
WARNING: 3 RIDs of type "CanvasItem" were leaked.
   at: _free_rids (servers/rendering/renderer_canvas_cull.cpp:2735)
WARNING: 39 ObjectDB instances were leaked at exit (run with `--verbose` for details).
   at: cleanup (core/object/object.cpp:2536)
ERROR: 27 resources still in use at exit (run with --verbose for details).
   at: clear (core/io/resource.cpp:822)
ERROR: 1 RID allocations of type 'P11GodotBody2D' were leaked at exit.
ERROR: 1 RID allocations of type 'PN13RendererDummy14TextureStorage12DummyTextureE' were leaked at exit.
全部測試通過。
```

## node --test tests/web/*.test.cjs

```
✔ the trial gallery selects only recorded frames and describes the correct wave outcome (4.505006ms)
✔ each on-demand film and poster belongs to its matched native take (5.021703ms)
ℹ tests 29
ℹ suites 0
ℹ pass 29
ℹ fail 0
ℹ cancelled 0
ℹ skipped 0
ℹ todo 0
ℹ duration_ms 190.397985
```

## python3 export/preflight_mobile.py

```
  [PASS] ART_ORDER_03 Story Continuity & Round Table Heroes
  [PASS] 18 Trilingual Storefront Promo Assets
  [PASS] Store Console Kit (iOS CI, HTTPS Privacy & 12 SKUs)
  [PASS] Pre-Launch Fail-Closed SDK Flags
=== Golden Knight Commercial Release Audit ===
Payload breakdown: {'ctex_mb': 38.67, 'audio_fonts_imported_mb': 25.72, 'raw_icon_splash_mb': 3.72, 'icu_and_meta_mb': 5.6, 'code_data_mb': 2.91, 'estimated_pck_mb': 76.62}
i18n stats: {'strings_total_keys': 1217, 'strings_en_translated': 1217, 'strings_ja_translated': 1217, 'story_total_keys': 411, 'story_en_translated': 411, 'story_ja_translated': 411}
AUDIT PASS: All pre-submission commercial gates satisfied.

PREFLIGHT PASS: Native Android AAB & iOS Xcode store package ready for signed export.
```

## python3 export/release_audit.py

```
=== Golden Knight Commercial Release Audit ===
Payload breakdown: {'ctex_mb': 38.67, 'audio_fonts_imported_mb': 25.72, 'raw_icon_splash_mb': 3.72, 'icu_and_meta_mb': 5.6, 'code_data_mb': 2.91, 'estimated_pck_mb': 76.62}
i18n stats: {'strings_total_keys': 1217, 'strings_en_translated': 1217, 'strings_ja_translated': 1217, 'story_total_keys': 411, 'story_en_translated': 411, 'story_ja_translated': 411}
AUDIT PASS: All pre-submission commercial gates satisfied.
```

## python3 tools/measure_opening_pace.py --output /tmp/pace.json --jobs 4

```
knight 19 cautious opening_complete
knight 7 escape opening_complete
mage 7 cautious opening_complete
mage 19 escape opening_complete
mage 7 escape opening_complete
mage 19 cautious opening_complete
archer 19 escape opening_complete
archer 7 escape opening_complete
archer 7 cautious opening_complete
archer 19 cautious opening_complete
```
