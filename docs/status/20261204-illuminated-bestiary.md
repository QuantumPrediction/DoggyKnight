# v32 實戰與補給繪本交接

[獨立 PR #58](https://github.com/QuantumPrediction/DoggyKnight/pull/58) 等候 Antigravity 實機驗收。

本輪在 `codex/storybook-fieldcraft` 的 `b622b85` 上建立 `codex/illuminated-bestiary`。遊戲實作提交為 `65f2cbd855c289cbfa7e7bed9891b8c29fc26bc7`，檔案樹為 `b1e618c4c11af39817941e84e2396aa5f3eb1f66`。玩家可見的 60 項改進有各自的正式場景入口。 [逐項改動、同場畫面與 ASGA 裁決](../validation/illuminated-bestiary/README.md)

公開試玩 v32 的來源提交為 `c341874846acef6213c9ba8ba43d701146035600`。正式封包含六章 36 關，PCK 為 91,148,876 位元組，SHA-256 為 `82e8c2c0a2543f01ee432ec56289e4934489e40219db0193bf01c1b6d233b712`。公開診斷已成功編譯引擎並核對六章資料。 [試玩](https://doggy-knight-playtest.quantumprediction.chatgpt.site/) · [公開診斷](https://doggy-knight-playtest.quantumprediction.chatgpt.site/?check=1)

Godot 原生 PR 1,216 項、公開試玩來源 1,210 項、Web 21 項全數通過。固定種子騎士從首關到結局連過 36 關，法師從第三章到結局通過 24 關，弓箭手從第六章到結局通過 6 關，倒下一次。 [逐關紀錄](../validation/illuminated-bestiary/journeys.csv)

實機交接請先比較亮草地上的稻草箭與回程草叉，再到冰地看拋射首幀、最高點和落地。升級時要在窄屏讀完整長招名，同一部機再測試三種倒下狀態及營地起身。請分別記錄實體 iPhone／Android 的裝置型號、持續戰鬥幀時間、觸控與發熱。這輪公開版本沿用開發用商店服務。
