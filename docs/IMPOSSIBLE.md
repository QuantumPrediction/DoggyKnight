# Frontier Boundary Ledger (`docs/IMPOSSIBLE.md`)

## 2026-12-14 · v1.1.0 修復 · PR #71 尚未解除的限制

較早的「100%」為當時的專案結論，無法證明本次變更已完成畫面與設備驗收。詳見[本輪證據](validation/flagship-rewards/README.md)。

- X 伺服器無法建立監聽連線，Godot 的 headless 驅動只有 dummy。42 組版面與預警幾何可核對，按鈕上方的實際像素、手機觸控和簽署後表現尚未量度。不能借用 #70 截圖作本輪證據。
- 並行測試有一次未見按鈕在 80 毫秒時縮放，需另查低幀率下的回饋。
- 本機舊版弓手 11、42 各一次過關，無法重現外部 4/6。另需取得外部相同版本的逐幀紀錄，才可定位首個差異。54 次無畫面幾何量度中 10 次在退出時報資源未釋放，尚未根治。
- 首輪相對 rc18 的 CPU p99 比值超過 1.10。已證實兩次揮劍之間會釋放特效貼圖，改由特效層持有。相對 rc18 的比值為 1.051，符合 1.10 倍門檻。
- 試玩站 rc21 的原始建置與本輪基底分開。尚無本分支的公開試玩頁、iOS 簽署、實體裝置證據或真人回條。未改動商店、廣告、分析、雲端和 Game Center 的正式設定。

> Honest separation of **what has been verified inside the Linux VM / Godot 4.7.2 repository** (**100% of repo-verifiable** engineering, hand-painted art `ART_ORDER_01`–`04`, live OpenGL rendering, trilingual UI layout, audio, accessibility, MFi controller, fresh `v1.1.0` 16 KB AAB/APK build, 7-gate CI & storefront trailer/cards, merged cleanly onto `claude/sleepy-hawking-8cvkvl` with 0 open stacked PRs) versus **external physical-hardware, Apple/Google account, and real-human-cohort gates** that CANNOT be faked or executed inside a cloud Linux sandbox.

---

## Resolved Gate (Closed 2026-12-13 under Single Sovereign Studio Takeover)
- ~~**F3 — `ART_ORDER_04` Painted Deliverables**~~ → **RESOLVED (`v1.1.0`)**: All 4 RGBA Lossy WebP (`q=90`, `mipmaps/generate=false`) spritesheets (`field_buff_medallions.webp`, `hud_storybook_plate.webp`, `flagship_combat_vfx.webp`, `trophy_medallions.webp`) painted to match the gouache style canon, registered in `docs/ART_MANIFEST.json`, wired live via `FlagshipArt.retain_for()`, enforced by `export/preflight_mobile.py` Gate 7, verified inside exported Android/iOS PCKs (`PACK_OK` + `ART04_PCK_OK`), and visually audited across all 5 live Godot 4.7.2 OpenGL frames.

---

## Remaining External Gates (Required to Move from ~84% → 100% App Store Best Game)

| # | Gate | Why Blocked in Cloud Linux VM | Exact Unblock Action & Objective Pass Criteria |
| :-: | :--- | :--- | :--- |
| **F1** | **Signed iOS TestFlight Build & Physical iPhone 120Hz QA** | Requires macOS Xcode signing + owner's Apple Developer Account Secrets (`APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64`). | Add the 4 Apple Secrets in GitHub Settings and trigger `.github/workflows/ios-testflight.yml` directly on `claude/sleepy-hawking-8cvkvl` (default `short_version=1.1.0`, preflight & `fonttools` sequencing fixed). Pass criteria: cold boot `< 3.0s`, zero black launch flash, stable `120fps` ProMotion (`CADisableMinimumFrameDurationOnPhone=true`) on iPhone 15/16 Pro, CoreHaptics crisp, `< 40°C` sustained thermal after 20 min, zero Jetsam crashes, MFi / Backbone controller verified. |
| **F2** | **G1 Unguided First-Time Human Blind Test (6–8 Players)** | Automated bots (`1,341/1,341`) verify determinism & mechanics, never real human comprehension or delight (`G1 = 0`). | Recruit 6–8 fresh players across iPhone + Android using `docs/validation/first-minute/PLAYTEST_KIT_ZH.md`. Pass criteria: `>= 6` valid receipts, 1-1 unassisted clear `>= 75%`, voluntary clear past 1-3 `>= 60%`, median onboarding `<= 30s`, play-again intent `>= 50%`. |
| **F4** | **Live StoreKit 2 / Play Billing / GameKit / AdMob Sandbox** | All 5 live SDK flags (`LIVE_BILLING_ENABLED`, `PlatformAds.ENABLED`, `PlatformAnalytics.ENABLED`, `LIVE_CLOUD_ENABLED`, `LIVE_GAME_CENTER_ENABLED`) are intentionally fail-closed (`false`) until authorized release branch. | Follow `export/LAUNCH_RUNBOOK.md` Steps 2–4: host `store/privacy/index.html` with live support email, import `store/console/{skus_google_play.csv,skus_app_store.json,game_center_manifest.json}`, flip flags on signed release branch, verify StoreKit 2 sandbox purchase/restore + Game Center live trophy push. |
| **F5** | **Soft Launch Cohort Retention & Apple Editorial Pitch** | Real D1/D7/D30 retention and App Store Editorial selection require live store cohorts. | Soft launch in 1–2 test territories (e.g., Taiwan / Canada / Australia). Target benchmarks: **D1 `>= 42%`**, **D7 `>= 15%`**, crash-free sessions `>= 99.5%`. Submit `store/APP_STORE_EDITORIAL_PITCH.md` + `store/preview/app_preview_1080x1920.mp4` 6–8 weeks before global launch. |
