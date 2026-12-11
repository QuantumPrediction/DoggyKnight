# 綠騎士第二鞭與貝德維爾的戰報

1.0.0-rc8 接續 PR #66 的 rc7（95a86e1）。在第二章綠禮拜堂，兩鞭會各自鎖定方向。玩家可以按第一鞭預警先移一步，再針對回鞭選第二次側移。回鞭瞄準主角而藤尖掃空時，藤尖會卡在地上，只留下無傷害的小結，Boss 在原有收招之外增加 0.55 秒基準破綻，實際長度按難度的收招倍率換算。第一鞭、回鞭打中主角、或回鞭原本瞄準隊友，均沒有額外破綻。

| 同一條鞭、同一站位 | rc7 | rc8 |
|---|---|---|
| 遠端角色在綠騎士出手的當格 | 100 → 84 活力 | 仍有 100 活力 |
| 角色繼續站立 | 早已結算整條攻擊 | 第 6 個物理幀藤尖碰到身體，100 → 84 |
| 主角及時橫移，第二鞭落空 | 正常收招 | 藤尖卡地、提示反攻、延長停頓 |
| 近端及已掃過區域 | 全線一次查詢 | 只查每一幀新掃過的路段，同一鞭每個身體最多命中一次；半血轉階會取消餘下攻擊 |

[回鞭前搖](tell-comparison.webp) · [閃過後的破綻](opening-comparison.webp) · [首章戰報](report-comparison.webp) · [逐場數據](checks.json) · [總進度追蹤表](../../status/LAUNCH_PROGRESS_ZH.md)

## 戰報來自哪一次出手

戰報按本關英雄實際獲得的護陣反擊機會，以及在命中路徑消耗的次數呈現。單純按召盾、裝備自行蓄力、機會過期或倒下都不會算成成功反擊。該關沒有護陣機會時隱藏整段。收到機會但沒有出手時，提供下一次靠近後停步的提示。結算頁將這次的合作與星級放在長線養成明細之前。

兩種種子各分借盾與不借盾，四個全新存檔均通過 1-3、零倒下。12 份逐關紀錄的次數逐一與戰鬥回呼對數；四次 1-3 的護陣／反擊分別是 3/3、5/5、5/5、2/2。結算畫面用同一種子在各版實際打出的 JSON，由各自版本的結算場景重新繪製。第二章戰鬥畫面則是固定起始站位的實際 OpenGL，引擎 4.7.2、60 Hz、360×640 及 390×844 模擬瀏海。

## 驗收及限制

- 全新普通騎士、種子 7，完成 36 關、12 次營地及六隻章末 Boss；兩次倒下，結局後回到標題。第二章末通關耗時 48.32 秒。另開程序讀回終局存檔。**真人首次通關**與這條自動化路線分開驗收。
- 正常計時的完整引擎測試 1,287/1,287 通過。Web 測試 24/24。Android／iOS 遊戲資源包分別為 79,790,716 與 79,790,780 bytes。從兩包各自打開 2-6、以弓手及隊友見到綠騎士，寫入短訪檢查點後核對原有第三章存檔的 SHA-256。六章及 24 個配樂聲部均能讀回。三語與手機預檢通過，付費等正式 SDK 維持關閉。
- Godot 在退出部分驗證場景時仍有資源釋放警告。額外以固定時鐘加速全套測試會令五項依賴真實秒數／音樂時間的測試失敗，全套回歸按專案的正常計時命令判定。實體 iPhone／Android 的觸控延遲、30 分鐘熱機及無提示玩家測試仍待進行。
- 測試工具在有顯示器的新檔拔劍畫面無法自動完成整段流程，故戰報採用各版無頭實戰結果再進入正常結算介面截圖。畫面與作戰數據可分開重現。

有顯示器時，從各自已匯入的版本執行以下命令。基線需放入本資料夾的兩個 capture 腳本及本版的 first_shield_probe（僅多記錄結算字典與逐關次數）。CAPTURE_DIR 指向存在的輸出目錄。SCREEN_WIDTH 可選 360／390。合成圖只有裁切、標籤及並排。

```sh
CAPTURE_DIR=/tmp/shots SCREEN_WIDTH=360 XDG_DATA_HOME="$(mktemp -d)" godot --audio-driver Dummy --fixed-fps 60 --rendering-method gl_compatibility --script docs/validation/chapel-counterplay/driver.gd
python3 tools/first_shield_trials.py --root . --out /tmp/shield-fresh --hero knight --borrow on off --response call --seed 7 19
CAPTURE_DIR=/tmp/shots SCREEN_WIDTH=360 ROOM_REPORT=/tmp/shield-fresh/knight-7-on-call.json XDG_DATA_HOME="$(mktemp -d)" godot --audio-driver Dummy --fixed-fps 60 --rendering-method gl_compatibility --script docs/validation/chapel-counterplay/driver.gd
TEST_TIMEOUT=1500 bash tools/run_tests.sh
```
