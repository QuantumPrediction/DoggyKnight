# 美術交件收件匣（不會進遊戲）

外部繪圖工具（ChatGPT／Codex 內建 GPT Image）的交件先放這裡，例如 `art05/`。整合線審過、裁切並轉成 WebP 之後，才移到 `assets/illustrated/hd/`，並登記到 `docs/HD_ART_MANIFEST.json`。

- 整個 `docs/` 不會匯出進遊戲包；`.gdignore` 讓 Godot 不匯入這裡的圖。
- 只收 WebP（品質 90）。超過 1 MB 的原始 PNG 不要提交，先轉檔。
- 不覆蓋、不刪除既有素材。
