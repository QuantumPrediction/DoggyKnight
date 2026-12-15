# 鍛造保底與扣款驗收

2026-12-14 · `int/forge-pity-isolation` · 從 [#72 合併點](https://github.com/QuantumPrediction/DoggyKnight/commit/cefffb9319be3224880470b7627952d0d1197860) 至[修復程式 0c627d3](https://github.com/QuantumPrediction/DoggyKnight/commit/0c627d32c8f3bae71f500cd0d878d69240f1a39a)

**離線交易測試通過。保留草稿，待桌面 OpenGL 覆核。** 本輪沿用 v1.1.1、原有價格和關閉的 SDK 設定。未發行、未接通收費，亦未量度玩家付費意願。

## 玩家拿到甚麼

- 單抽 40 寶石、十連 360 寶石，累計每十抽固定保底一次。提前抽中史詩不重置倒數，亦不顯示「保底觸發」。已集齊時，重複史詩照舊轉為 35 星鐵和 250 金幣。
- 通關保留 `reward_serial`。原版 `game/equipment/equipment_inventory.gd:288` 與 `game/commerce/forge_exchange.gd:75,150,180` 共用序號，導致普通掉落可以用掉保底。現在只有鍛造寶箱推進 `equipment.forge.position`。獨立亂數狀態用十進位字串保存，避免 JSON 浮點精度損失。
- [商店](../../../ui/shop/shop_panel.gd)只在 `SaveService.commit` 成功後更新畫面及發獎。存檔失敗、服務缺失或錢包容量不足時保留原餘額。同一張已換掉的商品卡再送出信號不會再扣。玩家主動按新卡仍是新交易。

## 實測結果

[修復前](baseline.json)與[修復後](after.json)執行[同一支探針](forge_probe.gd)。基準重跑與原始 JSON 完全相符。候選重跑三次，各有 63 條交錯路徑、2 條對照及 1 條第九抽後干擾。普通抽各輪結果容許不同。

| 每輪檢查 | 修復前 | 修復後每輪 |
|---|---:|---:|
| 倒數異常的交錯路徑 | 63 / 63 | 0 / 63 |
| 十次單抽沒有史詩的交錯路徑 | 7 / 63 | 0 / 63 |
| 第九抽後通關一次，再抽前顯示 | 剩 10 抽 | 剩 1 抽 |
| 從最初倒數到末抽命中及讀檔重置均符合的路徑 | 2 / 66 | 66 / 66 |

[普通抽與保底分開統計](forge_rates.gd)使用種子 1 至 10,000，每個新檔連抽十次。前九次共有 18,008 / 90,000 命中史詩（20.0089%），第十次為 10,000 / 10,000。測試直接執行本機交易，不讀寫平台收據。這是重現用樣本，不能推算真實玩家受影響比例或證明線上隨機公平性。

| 回歸範圍 | 通過條件與結果 |
|---|---|
| [存檔遷移](../../../tests/mobile/test_forge_exchange.gd) | 缺少鍛造欄的 v13 依原序號餘數 0–9 保留畫面倒數。包含餘數 9 從備份還原、普通獎勵、重啟和再抽。新檔、缺序號及測試的 v12 舊檔從 10 開始 |
| 單抽及十連 | 逐一測試全部十個起點。固定初始亂數後，十連與十次單抽的命中、物品、星鐵、金幣、倒數及亂數一致，寶石分別扣 360 及 400 |
| 失敗與重試 | 單抽和十連寫檔中斷均保留原檔，重試僅扣一次。餘額不足、容量不足、服務缺失和失效按鈕不重扣。非寶箱兌換不推進保底 |
| [模擬購買](../../../tests/mobile/test_purchase_service.gd) | 取得 120 寶石、保底花費 40、重送同一收據並恢復購買後仍有 80，物品及保底不變 |
| 專案回歸 | Godot 4.7.2 共 1,369 / 1,369，含 mobile 162 項及其中鍛造 15 項。零腳本錯誤、零損壞測試檔。Web 32 / 32、手機預檢 7 / 7 |

首次整套回歸揭示開箱結果未帶回 `pity_hits`。補上欄位並保留標籤回歸測試後全套通過。`test_failed_backup_never_removes_primary` 刻意令備份無法開啟，日誌有預期的檔案錯誤。

## 三語商店畫面

另用獨立測試入口，在 Chromium 載入 Godot WebGL 2 相容渲染，掛載原版面元件 `ShopPanel` 和模擬存檔。繁中、英文、日文各跑 360×640 和 390×844（模擬瀏海）。逐一檢視 30 張畫面，檢查餘額、提示、按鈕與保底標記。[記錄](after.json)包含測試包指紋及各狀態實測值。未將測試入口放入發行版本。

| 場景（起始 800 寶石） | 剩餘寶石 | 距保底 | 畫面 |
|---|---:|---:|---|
| 第十抽 | 760 | 10 | 史詩及保底標記 |
| 第三抽提前命中 | 760 | 7 | 史詩，無保底標記 |
| 模擬寫檔中斷 | 800 | 1 | 無法儲存，未扣款 |
| 星鐵已滿 | 800 | 1 | 容量不足，未扣款 |
| 展開機率 | 800 | 1 | 顯示基礎 20% 和剩餘 1 抽 |

360×640 英文版需在捲動區繼續往下看才能讀完獎勵說明。WebGL 觀察不涵蓋桌面原生輸出或實機觸控。此環境缺少 `xvfb-run`，本地 X 伺服器亦未能建立顯示連線。

## 重跑與待驗

在專案根目錄執行。獨立 UI 場景使用模擬檔，請保留隔離資料目錄。要求退出碼 0、無腳本錯誤且各有完整摘要。影像需另作人工檢查。

```bash
export XDG_DATA_HOME="$(mktemp -d)"
TEST_TIMEOUT=900 bash tools/run_tests.sh
bash tools/run_tests.sh test_forge_exchange
node --test tests/web/*.test.cjs
python3 export/preflight_mobile.py
timeout 60 godot --headless --path . res://docs/validation/commerce-plan/forge_probe.tscn
timeout 120 godot --headless --path . --script res://docs/validation/commerce-plan/forge_rates.gd
timeout 60 godot --headless --path . res://docs/validation/commerce-plan/forge_ui.tscn
```

[專項場景](forge_ui.gd)已通過無畫面邏輯測試（15 組）。以下為桌面待跑步驟，請在隔離工作目錄及具備顯示服務的環境執行。首行使用專案標準場景，次行應在主控台列出的目錄產生 30 張 PNG，摘要為 `FORGE_UI cases=30 png=true`。

```bash
xvfb-run -a godot --path . --rendering-driver opengl3 --audio-driver Dummy res://tools/visual_audit_capture.tscn
xvfb-run -a godot --path . --rendering-driver opengl3 --audio-driver Dummy res://docs/validation/commerce-plan/forge_ui.tscn
```

**限制與下一步**　首次成功寫入才固定獨立版本標記。舊序號沒有交易歷史，無法推算過往損失，未補發。已帶損壞或未支援標記的存檔會拒絕交易及一般寫入，保留原檔。正式推出前需確認這類玩家的存檔復原流程，並實測 iOS、Android 的中斷和恢復。戰鬥線下一項為 1-4 即時危險與停步提示互相矛盾，另案處理。

## ASGA 治理裁決

| 項目 | 判定 | 憑據 |
|---|---|---|
| Forensic | PASS | 原探針重現基準，修復後三輪各 66 條通過 |
| Architect | PASS | 獨立版本、交易存檔、遷移和重送回歸通過 |
| Poet | PASS（WebGL） | 三語成功、提前命中、兩種失敗及機率說明逐幀檢查 |
| Sentry | 待驗 | 自動回歸通過。桌面原生 OpenGL 待驗，保留草稿 |
