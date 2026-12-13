# 首分鐘驗收 · 1.0.0-rc16

玩家現在翻 4 頁、長按拔劍後就能走動。固定點按測試從 24.2 秒縮至 11 秒，首次擊倒由 29.25 秒提前至 13.27 秒。第一關由 16 隻增至 76 隻，首次升級可選連雷、彗星或迴風。兩次選卡最少相隔約 28 秒。

**整體沿用 rc15 整合版上次記錄的 70%，餘下 30%。** 這輪沒有新增真人驗收分數。章末提示仍會遮擋部分畫面，rc16 未發布，請先不要轉發公開試玩連結。

[基線](baseline.json) · [最終量度](metrics.json) · [完整交回](HANDBACK.md) · [遮擋紀錄](../../IMPOSSIBLE.md)

## 指標表

390×844 在前，360×640 在後。三語字數按繁中、日、英排列。秒數取戰鬥時鐘，A2 由按下開始計算。

| 編號 | 基線 | 本輪 | 門檻 | 達標 |
|---|---|---|---|---|
| A1 開戰前頁數 | 12 | 4 | ≤4 | 是 |
| A2 可操控 | 24.2 秒 | 11.0 秒 | ≤20 秒 | 是 |
| A3 故事 | 411 鍵／語 | 411 鍵／語，8 頁後移 | 不減 | 是 |
| B1 主角高度 | 62 px，7.35%／9.69% | 82 px，9.72%／12.81% | 9–13%，六戰無遮擋 | 高度過，遮擋未過 |
| B2 擊倒 | 16 | 76 | ≥40 | 是 |
| B3 平均同屏 | 1.05–1.79 | 4.43–8.31 | ≥4 | 是 |
| B4 同屏峰值 | 4 | 10–19 | ≥8 | 是 |
| B5 空場 | 15.3–38.7% | 2.5–6.0% | ≤10% | 是 |
| B6 首殺／第十殺 | 5.08–5.73／30.70–31.58 秒 | 2.28–2.92／7.08–10.83 秒 | ≤3／15 秒 | 是 |
| B7 通關 | 40.7–49.7 秒 | 46.7–56.7 秒 | 45–75 秒 | 是 |
| B8 通關／倒地／最大受傷 | 12/12、0、16 | 12/12、0、0 | 12/12、0、≤16 | 是 |
| B9 等級／零食 | 3／22 | 3／22–26 | 3／18–26 | 是 |
| B10 整體／1-2 | 12/12，首試 11/12，通關擊倒 24 | 12/12，首試 12/12，擊倒 60 | ≥11/12，兩項不退步 | 是 |
| B11 1-2 密度／空場 | 1.47–3.86／14.1–28.6% | 5.40–9.45／4.1–6.4% | ≥3／≤15% | 是 |
| B12 p99／頭目中位數 | 2,070／1,678,492 µs | 3,188／1,719,144 µs | ≤2 倍／≤1.05 倍 | 是 |
| C1 開卡／最短間隔／首卡擊倒 | 3／0.03 秒／7 | 2／27.97 秒／29–34 | ≤2／≥15 秒／≥10 | 是 |
| C2 百分比或代價 | 有 | 無 | 無 | 是 |
| C3 說明最長 | 35／26／67 | 13／16／51 | ≤16／24／60 | 是 |
| C4 起步路線 | 1-1 | 1-2 第一波前 | 首關結算後，效果不變 | 是 |
| C5 三招差異 | 0／0／1.47% | 3.482／3.750／3.838% | 每招 ≥3% | 是 |
| D1 Godot | 1,320 通過 | 1,325 通過，0 失敗，0 腳本錯誤 | ≥1,325，退出碼 0 | 是 |
| D2 Web／預檢／審核 | 29／6／76.62 MB | 31／6／76.65 MB | 全過，≤78 MB | 是 |
| D3 舊存檔 | v13 產生 3 份 | v13 續玩 3/3 | 不升版，3/3 | 是 |
| D4 付款／廣告／上報 | 全關 | 全關 | 全關 | 是 |
| D5 三語介面 | 各 1,217 鍵 | 各 1,243 鍵 | 全覆蓋 | 是 |
| D6 文件 | 本輪新增 0 | 含合約及止損紀錄共 21 份，少於 4.60 MB | ≤30 份、≤6 MB | 是，按第 8 節另記遮擋 |

D6 按分支相對基線新增的文件實際點算。其餘數值取自兩份量度 JSON。基線重試計入 B11。C5 基線為吠叫、尋回、迴風刃。兩欄分別列出各版首張升級卡的三個選項。

## 重跑

由 PR #67 分支根目錄執行。需要 Godot 4.7.2 stable、Python 3、Pillow、NumPy、fontTools、Node.js 及 OpenGL 3 桌面。以下採用 Xvfb。本次機器沒有 xvfb-run，改用隔離的 Xorg 虛擬顯示器配 Mesa llvmpipe，遊戲本身仍以 OpenGL 4.5 Compatibility 實際渲染。請保留全新輸出路徑。時間測量用固定 60 fps，B12 記錄實際耗時。

```bash
godot --headless --path . --import
xvfb-run -a python3 tools/first_minute/measure.py --output docs/validation/first-minute/metrics.json
```

要一併保留原始畫面和外部測試紀錄，可用以下流程。每次執行量度器都會直接再調用原本的 12 案程式。單用上面指令時，沒有傳入的外部測試欄位會留空。量度檔記下當下的 HEAD，交回後如有純文件提交，雜湊會有差異。

```bash
set -eu
repo=$PWD
work=$(mktemp -d)
git worktree add --detach "$work/old" 7346a3a06c52837ac9c5a119cfdae3de9eeef7ec
cp -R tools/first_minute "$work/old/tools/"
mkdir -p "$work/legacy" "$work/base" "$work/current"
check() {
  name=$1
  shift
  "$@" > "$log/$name" 2>&1
  echo "$name 0" >> "$log/done"
}
for build in base current; do
  log="$work/$build"
  if [ "$build" = base ]; then
    cd "$work/old"
    file=baseline
  else
    cd "$repo"
    file=metrics
  fi
  check tests env TEST_TIMEOUT=1500 tools/run_tests.sh
  check web node --test tests/web/*.test.cjs
  check mobile python3 export/preflight_mobile.py
  check audit python3 export/release_audit.py
  check pace python3 tools/measure_opening_pace.py --output "$log/pace.json" --jobs 4
  export FIRST_OUT="$work/legacy"
  if [ "$build" = base ]; then
    XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --disable-render-loop res://tools/first_minute/saves.tscn -- --speed=1 --class=knight --seed=7 --policy=escape --guard=reactive --build=route --gear=none --max-downs=6 --max-sim-seconds=1200 > "$log/saves"
  else
    for stage in 1-1 1-3 chapter; do
      FIRST_READ=$stage XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --fixed-fps 60 --disable-render-loop res://tools/first_minute/saves.tscn >> "$log/saves"
    done
  fi
  unset FIRST_OUT
  xvfb-run -a python3 tools/first_minute/measure.py --output "$repo/docs/validation/first-minute/$file.json" --frames "$log/raw" --checks "$log"
done
export FIRST_OUT="$work/slip"
mkdir -p "$FIRST_OUT"
XDG_DATA_HOME=$(mktemp -d) xvfb-run -a godot --path . --fixed-fps 60 --audio-driver Dummy --rendering-driver opengl3 --resolution 390x844 res://tools/playtest/receipt_bot.tscn -- --speed=1 --seed=7 --class=knight --chapter=1 --route=0 --build=route --guard=reactive --policy=escape --max-sim-seconds=450 --max-downs=3 --visit=first
python3 tools/playtest/test_receipt.py "$FIRST_OUT"
python3 tools/playtest/aggregate.py "$FIRST_OUT/robot.txt"
xvfb-run -a python3 store/screenshots/render_action.py "$work/store"
python3 store/screenshots/generate_store_pack.py --frames "$work/store" --portraits-only
```

## 量法與看圖

- [開場](intro.webp)從按下開始到首次擊倒，左至右逐行每半秒一張，最後一張為擊倒時刻。每隔 72 幀點一下，長按拔劍，記錄首個有效搖桿輸入並驗證位移。故事文字鍵的合計與每鍵只出現一次另有測試。
- [390×844](battle-390x844.webp)有模擬瀏海，[360×640](battle-360x640.webp)無瀏海。上排基線，下排新版。均為騎士 7 cautious 的第 5、15、30 秒。B1 在第 1 秒，僅隱藏金毛繪圖節點重繪同幀，取最大 RGB 通道差大於 8 的可見像素上下界，排除影子及獨立特效。[三款取景](framing-variants.webp)從左至右為 1.61、1.85、1.55 倍，第 5 秒，同一種子與波次。最後一欄是採用版本。各欄僅改角色顯示比例。
- [章末預警](boss.webp)依第一至六章排列，截取場上有敵人後的預警，記錄見 JSON 的 boss。靜態圖只覆蓋該一刻。
- B2–B5、B7–B11 保留 pace.cases 原始所有嘗試。直方圖以每格敵數乘幀數，除以總幀數。空場為第 0 格所佔比例。B10 按案例通關並另核算首試。B11 包含失敗嘗試。B6、C1 用同一機器人的子類，在戰鬥時鐘觀察里程碑與開卡時刻。B12 每版各 5 次，第一關騎士 7 cautious 記錄每幀牆鐘差，取第 ceil(0.99n) 個排序值。頭目採原場景 BENCH boss elapsed_us，兩項各取中位數。共享主機負載會影響讀數。
- [390 選卡](cards-390x844.webp)和 [360 選卡](cards-360x640.webp)由左至右繁中、英、日，上下為第一次與第二次。C3 讀 Description 節點，包含標點與空格。C2 另目讀全卡。基線路線有兩項，升級各三項。
- [招式對照](techniques.webp)由左至右連雷符、彗星印、迴風刃，上排未升級，下排已升級。以同一金毛、四隻固定位置稻草人及同一出手次序，在第三擊後的第 0、2 至 34 幀取樣。比較相同戰場矩形和同一時刻，最大 RGB 通道差大於 8 的像素除以戰場面積，報最高值。基線是它自己首張升級卡的三個選項。這個指標無法判斷玩家是否看得懂。
- [回條](receipts.webp)同樣按繁中、英、日排列，兩排為 390 和 360。機器人略讀對話，執行秒數不是 A2。每幀都可以發出請求，成功數是實際啟動次數。[統計](robot-aggregate.md)不可計入 G1。漏斗的三項未接事件是兩個正式交易事件及獎勵廣告。其餘清單與呼叫點由 Web 測試比對。
- [三語首圖](store.webp)按繁中、英、日排列。首三張各有 6、6、7 名可攻擊敵人，繪本框內縮小展示。原生來源雜湊及戰鬥時間見 [來源清單](../../../store/screenshots/action_sources.json)。所有併圖只拼接引擎輸出及以 WebP 編碼，不另加文字或修圖。
- [基線紀錄](checks.md)及 [交回](HANDBACK.md)附上舊測試差異、命令、退出警告及未驗證範圍。[首批試玩](PLAYTEST_KIT_ZH.md)供版本確認後使用。

## 未驗證

rc16 未發布。沒有 iPhone 或 Android 實機、實體觸控、真機無障礙、聲音、長時間熱機或瀏覽器剪貼簿權限結果。真人回條 0 份，不能判斷 G1。沒有啟用付款、廣告或數據上報，未作商店或正式環境驗收。
