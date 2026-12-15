# The Golden Knight (`DoggyKnight`) — Commercial v1.1.0 Go-Live Runbook

> **Scope**: Exact operator checklist to take the verified Flagship Release (`v1.1.0`, merged on `claude/sleepy-hawking-8cvkvl`, unifying `rc6–rc18` + Sprint 14–15 App Store Flagship Polish + Single Sovereign Studio Takeover `ART_ORDER_04`) from **fail-closed staging** to **Google Play (Android AAB) + App Store (iOS Xcode)** global launch.  
> **Current Code Guardrails (DO NOT flip until Step 3 below)**:
> - `platform/native_store_bridge.gd`: `LIVE_BILLING_ENABLED = false`
> - `platform/ads.gd`: `PlatformAds.ENABLED = false`
> - `platform/analytics.gd`: `PlatformAnalytics.ENABLED = false`
> - `platform/cloud_save_bridge.gd`: `LIVE_CLOUD_ENABLED = false`
> - `platform/game_center_service.gd`: `LIVE_GAME_CENTER_ENABLED = false`
> - `export_presets.cfg`: keystores & Apple Team ID intentionally blank (no secrets in git).

---

## Step 1 — Pre-Submission Automated Gate (Run Locally / CI)

```bash
godot --headless --path . --import
pack_dir="$(mktemp -d)"
godot --headless --export-pack "Android" "$pack_dir/android.pck"
godot --headless --export-pack "iOS" "$pack_dir/ios.pck"
python3 export/preflight_mobile.py --pck "$pack_dir/android.pck" --pck "$pack_dir/ios.pck"
TEST_TIMEOUT=1200 bash tools/run_tests.sh
node --test tests/web/*.test.cjs
```

Required green thresholds before signing any store build:
- `export/preflight_mobile.py` (7/7 gates, includes `export/release_audit.py`): **PREFLIGHT PASS** (estimated and exported mobile PCKs under 500 MiB Plan B project budget with Android `assetPackInstallTime` PAD support, all `ART_ORDER_02` icons/skins/banners/frames, `ART_ORDER_03` story sheets + playable Round Table heroes, `ART_ORDER_04` painted buff medallions / 9-slice HUD plate / combat VFX / trophy medallions, and `docs/HD_ART_MANIFEST.json` Plan B Ultra-HD assets verified with exact dimensions & SHA-256 parity, Android Adaptive safe circle `<= 138px`, 18 trilingual store promo assets + 16.0s `1080×1920` App Preview MP4 + 30-trophy Game Center manifest present, 100% `zh_TW` / `en` / `ja` parity across `strings.csv` + `story.csv`, `docs/*` and offline store assets excluded on all mobile presets, zero secret keys in `export_presets.cfg`, zero duplicate `.wav` loops, all 5 live SDK flags verified fail-closed before Step 3).
- `tools/run_tests.sh` (`1,341 / 1,341 PASS`) & `tests/web/*.test.cjs` (`32 / 32 PASS`): **0 failed, 0 broken files, 0 script errors**.

---

## Step 2 — Store Console & Compliance Configuration (Red Lines!)

1. **Age Rating / Audience Red Line (CRITICAL FOR REVENUE)**:
   - **Target Audience**: **13+ / General Audience** (DO **NOT** select Google Play *Designed for Families* or Apple *Kids Category* — doing so slashes rewarded video eCPM and fill rates by 70–85%).
   - Reference pre-filled answers in [`store/content_rating_answers.md`](../store/content_rating_answers.md), [`store/data_safety_answers.md`](../store/data_safety_answers.md), and [`store/app_privacy_answers.md`](../store/app_privacy_answers.md).
   - In-app compliance verified: Royal Forge Drop Rates & Pity disclosure (`Shop -> Gems -> Drop Rates & Pity`, Apple Guideline 3.1.1 / Google Play) and opt-in Gameplay Analytics consent toggle + Privacy & Safety summary (`Settings -> Privacy & Safety`, default OFF).
2. **Host Privacy Policies (HTTPS)**:
   - Publish [`store/privacy/index.html`](../store/privacy/index.html) (zero-dependency trilingual `#zh-Hant` / `#en` / `#ja` static page, synced with [`store/privacy_policy_zh-Hant.md`](../store/privacy_policy_zh-Hant.md), [`store/privacy_policy_en.md`](../store/privacy_policy_en.md), and [`store/privacy_policy_ja.md`](../store/privacy_policy_ja.md)) to GitHub Pages / Cloudflare Pages after replacing the placeholder support email, and enter the HTTPS URL in Google Play Console & App Store Connect.
3. **Storefront Metadata, Pre-Built Visual Pack & App Preview (`zh-Hant` / `en-US` / `ja-JP`)**:
   - Copy approved ASO titles, subtitles, keywords, and descriptions from [`store/listing_zh-Hant.md`](../store/listing_zh-Hant.md), [`store/listing_en.md`](../store/listing_en.md), and [`store/listing_ja.md`](../store/listing_ja.md).
   - Upload the **18 pre-generated, zero-Tofu opaque RGB store assets** under `store/screenshots/generated/{zh_TW,en,ja}/` (15 `1080×1920` portrait cards framed with `promo_frame_portrait.webp` + 3 localized `1024×500` Excalibur Feature Graphics), the **16s `1080×1920` App Preview trailer** (`store/preview/app_preview_1080x1920.mp4`), and `assets/app_icon/icon_1024.png` (App Store) / `assets/app_icon/play_icon_512.png` (Google Play).
   - Import the **30 achievements (970 pts) + 2 Endless leaderboards** from [`store/console/game_center_manifest.json`](../store/console/game_center_manifest.json) in App Store Connect → Game Center (and Play Games Services), and submit [`store/APP_STORE_EDITORIAL_PITCH.md`](../store/APP_STORE_EDITORIAL_PITCH.md) via Apple's *Promote Your App* form 6–8 weeks before global launch.
4. **Create Canonical 12 In-App Product SKUs** (import directly via [`store/console/skus_google_play.csv`](../store/console/skus_google_play.csv) & [`store/console/skus_app_store.json`](../store/console/skus_app_store.json), generated from SSOT via `python3 store/generate_sku_pack.py` matching `NativeStoreBridge.SKU_MAP` 1-to-1):

| Internal ID | Store SKU (`com.quantumprediction.doggyknight.*`) | Type | Ref USD (SSOT `catalog.tres`) |
| :--- | :--- | :--- | :--- |
| `starter_pack` | `com.quantumprediction.doggyknight.starter_pack` | Non-Consumable | $1.99 |
| `remove_ads` | `com.quantumprediction.doggyknight.remove_ads` | Non-Consumable | $4.99 |
| `hero_moon_sage` | `com.quantumprediction.doggyknight.hero_moon_sage` | Non-Consumable | $1.99 |
| `hero_forest_ranger` | `com.quantumprediction.doggyknight.hero_forest_ranger` | Non-Consumable | $2.99 |
| `hero_shield_warden` | `com.quantumprediction.doggyknight.hero_shield_warden` | Non-Consumable | $3.99 |
| `hero_storm_weaver` | `com.quantumprediction.doggyknight.hero_storm_weaver` | Non-Consumable | $3.99 |
| `all_heroes` | `com.quantumprediction.doggyknight.all_heroes` | Non-Consumable | $11.99 |
| `growth_fund` | `com.quantumprediction.doggyknight.growth_fund` | Non-Consumable | $8.99 |
| `gems_120` | `com.quantumprediction.doggyknight.gems_120` | Consumable | $1.99 |
| `gems_360` | `com.quantumprediction.doggyknight.gems_360` | Consumable | $4.99 |
| `gems_800` | `com.quantumprediction.doggyknight.gems_800` | Consumable | $9.99 |
| `gems_1800` | `com.quantumprediction.doggyknight.gems_1800` | Consumable | $19.99 |

---

## Step 3 — Activate Native SDKs (Authorized Release Branch Only)

1. Install official Godot 4.7.2 Android `GodotGooglePlayBilling` plugin & iOS `InAppStore` (StoreKit 2) + GameKit (`GameCenter`) plugin + AdMob / AppLovin MAX rewarded-video plugin (no forced interstitials or banners) + optional Firebase Analytics / Cloud Save plugins.
2. Configure server receipt validation endpoint & live Rewarded Ad Unit IDs (placements: `revive`, `double_victory`, `daily_supply`).
3. Flip `NativeStoreBridge.LIVE_BILLING_ENABLED = true`, `PlatformAds.ENABLED = true`, `GameCenterService.LIVE_GAME_CENTER_ENABLED = true`, and (when ready) `PlatformAnalytics.ENABLED = true` / `CloudSaveBridge.LIVE_CLOUD_ENABLED = true` on the signed release branch only.

---

## Step 4 — Native Build & Verification

### Android AAB (Google Play — API 36 + 16 KB Page Size)
```bash
export UPLOAD_KEYSTORE=/secure/path/upload.keystore
export UPLOAD_KEY_ALIAS=upload
export UPLOAD_KEY_PASSWORD='***'
export/build_android.sh aab
export/build_android.sh verify
```
Confirm `zipalign -c -P 16` PASS and `check_16k.py` PASS before uploading `export/build/doggyknight-release.aab` to Play Console Internal Testing.

### iOS Xcode Archive & TestFlight
1. [`.github/workflows/ios-testflight.yml`](../.github/workflows/ios-testflight.yml) is already installed and preflight-gated (synced with [`export/ci/ios-testflight.yml`](ci/ios-testflight.yml); local macOS steps in [`export/IOS.md`](IOS.md)).
2. Populate GitHub Actions Secrets: `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64`.
3. Trigger `workflow_dispatch` from GitHub Actions (`iOS TestFlight`), optionally unchecking `upload_to_testflight` for an archive dry-run or setting `allow_live_sdk=true` on the final commercial release branch.

---

## Step 5 — Physical Device QA Sign-Off (Before 100% Rollout)
- [ ] Cold launch < 3s on mid-range Android & iPhone (no WebView / zero Jetsam OOM).
- [ ] Language switcher (`繁體中文 ↔ English ↔ 日本語`) persists across relaunch with zero clipped labels or Tofu boxes across Title, Shop, Armory, 6-Hero Select, Camp, Combat, Failure, Results, and Story Dialogue.
- [ ] Sandbox purchase + Restore Purchases (`remove_ads`, `growth_fund`, `starter_pack`) grants atomically and survives offline relaunch.
- [ ] Ad-Free VIP instantly claims Daily +15 Gems, Free Revive (0 snacks), and 2× Victory Coins (3/day cap); non-VIP completes opt-in rewarded video without forced ads.
- [ ] 7-Day Welcome Carnival & 12h Offline Royal Patrol award cleanly across UTC day rollover.
