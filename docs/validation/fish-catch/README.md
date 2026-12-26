# 接住跳跳魚 · 畫面驗收

金毛沿著魚影跑，躍起用嘴接魚。畫面下方依序記錄最近接到的六尾魚，暫停頁與結算卡都用同一尾躍起的金魚。營地網頁也改用第六章的新畫面。左右拖曳、落點判定、舊靴子障礙、分數和獎勵規則維持原設定。

![第六章的接魚、暫停與結算，上排為修改前，下排為修改後](overview.webp)

## 二十組小遊戲畫面

每張對比圖左側為 [#94 的 6b6aabf](https://github.com/QuantumPrediction/DoggyKnight/commit/6b6aabfb6e7f1f59aa881d4adea182082d9ac427)，右側為新版。兩版使用相同擷取腳本、亂數種子 77 和操作時序。大螢幕一欄啟用模擬瀏海。

| 畫面 | 360 × 640 | 390 × 844 |
|---|---|---|
| 倒數 | [對比](frames/360x640-countdown.webp) | [對比](frames/390x844-countdown.webp) |
| 第四章・夏日海灘 | [對比](frames/360x640-shore-4.webp) | [對比](frames/390x844-shore-4.webp) |
| 第五章・雪岸 | [對比](frames/360x640-shore-5.webp) | [對比](frames/390x844-shore-5.webp) |
| 第六章・秋日河岸 | [對比](frames/360x640-shore-6.webp) | [對比](frames/390x844-shore-6.webp) |
| 準備起跳 | [對比](frames/360x640-ready.webp) | [對比](frames/390x844-ready.webp) |
| 躍起接魚 | [對比](frames/360x640-landing.webp) | [對比](frames/390x844-landing.webp) |
| 連續接魚與漁獲紀錄 | [對比](frames/360x640-catch.webp) | [對比](frames/390x844-catch.webp) |
| 暫停 | [對比](frames/360x640-pause.webp) | [對比](frames/390x844-pause.webp) |
| 歡呼 | [對比](frames/360x640-cheer.webp) | [對比](frames/390x844-cheer.webp) |
| 結算 | [對比](frames/360x640-result.webp) | [對比](frames/390x844-result.webp) |

## 四位舊王的對白頭像

[第七章・鴉王](frames/360x640-chapter-7.webp)　[第八章・月狼王](frames/360x640-chapter-8.webp)　[第九章・水母女皇](frames/360x640-chapter-9.webp)　[第十章・蒼焰蜥王](frames/360x640-chapter-10.webp)

![四位舊王的對白框，左側為原版，右側為新版](portraits.webp)

四個頭像區域的原始截圖逐像素相同。第七、九章的完整畫面僅右下角翻頁動畫有差異。四張 48 × 48 全彩頭像仍沿用原畫，驗收會核對裁切設定、檔案雜湊、尺寸、不透明度及各自的高解析度圖集。其餘 43 張像素頭像與 38 張插畫仍逐像素比對調色盤。

## 重現方式

本次使用 Linux 上的 Godot 4.7.2、X11、OpenGL 3 與 Mesa llvmpipe。這些畫面用於檢查遊戲排版與動作，尚未在 iOS 裝置上測試。

從新版倉庫根目錄複製一次 [capture.gd](capture.gd)，保留同一個 shell。在兩版各自的根目錄分別執行第二段指令，各會輸出 24 張 PNG 及一份渲染環境紀錄。

```bash
export CAMP_WORKSHOP_CAPTURE_SCRIPT="$(mktemp --suffix=.gd)"
cp docs/validation/fish-catch/capture.gd "$CAMP_WORKSHOP_CAPTURE_SCRIPT"
```

```bash
export CAMP_WORKSHOP_FRAMES="$(mktemp -d)"
export CAMP_WORKSHOP_AUDIT_DIR="$CAMP_WORKSHOP_FRAMES"
export XDG_DATA_HOME="$(mktemp -d)"
godot --headless --path . --import
xvfb-run -a -s "-screen 0 1200x2000x24 -ac +extension GLX +render" \
  godot --path . --rendering-method gl_compatibility --rendering-driver opengl3 \
  --audio-driver Dummy --script res://tools/render_validation/loader.gd
echo "$CAMP_WORKSHOP_FRAMES"
```

在新版根目錄可執行以下檢查。全套 Godot 測試亦可依 tests 下的目錄分組執行。

```bash
python3 tools/art/build_arc2_portraits.py --check
python3 tools/art/story_2k_pipeline.py --audit --require-wave all
python3 export/preflight_mobile.py
node --test tests/web/*.test.cjs
TEST_TIMEOUT=1800 bash tools/run_tests.sh
```
