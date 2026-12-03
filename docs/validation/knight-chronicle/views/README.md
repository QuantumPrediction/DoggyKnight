# 兩個直向尺寸的 Linux 原生重播

以公開 v24 遊戲檔為對照，在同一台 Linux X11、軟體 OpenGL 和繁中環境跑正式遊戲。短視窗為 360×640，長視窗為 390×844 並模擬瀏海。每個版本都另開一份遊戲資料目錄，從標題實點三條路。

- 弓手繼續 1-2「麥田小徑」，點過開場對白，進入可控制的戰場後按 Esc。實點三組設定、開啟聲音指南、重播兩種敵招、返回戰鬥，然後關掉三項並核對磁碟存檔。
- 已解鎖第二章的存檔選擇出征，再選法師、打開難度單。從面板第一次能接受輸入起取樣，按 Tab 九次和 Esc，記錄每次焦點去向。
- 已通第六章並讀過終幕的存檔按繼續，依正式流程進片尾。測鍵盤翻頁、模擬手把肩鍵、按住滑鼠、暫停自動捲動、跳至授權與返回團隊，最後實點回標題。

## 玩家能看見甚麼

| 360×640 原生截圖 | v24 | 本輪 |
| --- | --- | --- |
| 戰鬥暫停 | ![原本暫停單](before-pause.webp) | ![麥田的暫停單](pause.webp) |
| 音效、音樂與震動關閉 | ![開關沿用同圖](before-switches-off.webp) | ![三款關閉圖示](switches-off.webp) |
| 弓手預警 | ![舊版試聽](before-guide.webp) | ![弓手的三階段與退出路徑](guide.webp) |
| 法師出征 | ![舊版難度選擇](before-difficulty.webp) | ![第二章難度與回報](difficulty.webp) |
| 第六章回家 | ![舊版片尾](before-credits.webp) | ![阿瓦隆歸途與閱讀控制](credits.webp) |

所有圖取自引擎視窗，原 PNG 與展示用無損 WebP 的 RGB 逐像素核對。兩個尺寸的二十個原始影格均有檔案指紋。[逐項結果](checks.json) · [v24 原始觀察](control-input.json.gz) · [本輪原始觀察](candidate-input.json.gz)

音效、音樂與震動的六個開關狀態均實點操作。v24 的開關三對圖形均相同，新版三對均不同，單枚最大顯示寬由 10 增至 14 個邏輯像素。關閉三項、回到戰場後，兩版磁碟資料中的三個值都是關，仍是同一個 1-2 弓手。靜音時，兩種敵招各有三張可讀的姿勢。恢復音效後選同一招，兩版均讀取原有 WAV，以 -4 dB 及 -7 dB 播放。測試使用 Dummy 音訊輸出，真人聆聽與實體震動待驗。

在 v24 的聲音指南按 Esc，等 14 個固定重播幀，關卡時間從 1.750 秒走到 1.983333 秒。新版回到保持暫停的選單，兩次取樣均為 1.750 秒，角色位置、擊倒、傷害及已過波數相同。再次返回可以繼續戰鬥。遊戲開窗時，舊版的按鈕在變大動畫中移位；新版六個暫停按鈕在兩尺寸各 24 個幀點的矩形都相同，含收到輸入的同步首筆。

舊難度單打開後沒有焦點，兩尺寸各九次 Tab 都在面板以外，Esc 無法關閉。新版先選中一般，九次留在一般、困難與返回，Esc 回到出征。第二章法師的兩種難度按鈕在各 20 個幀點保持原位。這組存檔第二章的一般 5/18、困難 1/18，第一章的 3 星不會加在其中。出征時暫收標題徽字，返回後再顯示。

片尾按 Page Down 或右肩鍵，新版在短、長視窗分別捲動 204、262 個邏輯像素。按住正文 242 幀，舊版移動了 13，新版停在同一行。兩個版本都能正常回到標題。這裡使用正常格式的通關存檔，未在這項對照重新打通全部六章。

第一個擷取腳本錯過戰鬥前對白，新版初稿則重複列出關卡編號，並在同步開窗時留下舊按鈕座標。[初次失敗與修正前實拍](iterations.json) · [初稿暫停畫面](rejected-pause.webp)

## 重跑

需要可用的 X11、對應版本的 Godot 4.7.2、兩份遊戲資料檔和 Python Pillow。每版各使用新的空目錄。手把與觸控輸入由引擎事件模擬。

```sh
probe="$PROJECT/docs/validation/knight-chronicle/views"
for version in control candidate; do
  run="$OBS/$version"
  mkdir -p "$run/empty" "$run/profile"
  XDG_DATA_HOME="$run/profile" godot --display-driver x11 --rendering-driver opengl3 \
    --rendering-method gl_compatibility --audio-driver Dummy --disable-vsync \
    --disable-render-loop --fixed-fps 60 --path "$run/empty" --main-pack "$PACKS/$version.pck" \
    --script "$probe/input.gd" -- "$run" >"$run/run.log" 2>&1
done
python3 "$probe/compare.py" --control "$OBS/control" --candidate "$OBS/candidate" \
  --control-pack "$PACKS/control.pck" --candidate-pack "$PACKS/candidate.pck" --output "$OBS/verified"
```

完成這組操作後引擎關閉時仍列出未釋放資源。沒有真人、實體手機或手把在這組重播中參與。
