# The Golden Knight (`DoggyKnight`) — TestFlight and store release

> **First offline TestFlight build** — Run Step 1, then the iOS instructions in Step 4. Keep `offline_ios` on the iOS preset and all five SDK flags off. Skip commerce configuration and live SDK activation. The first manual run creates a signed archive only. Select upload separately after authorization.
> Keep these defaults for offline tests.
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
- Run `python3 tests/tools/test_testflight.py` and require `PREFLIGHT PASS`. The local checks cover the 500 MiB project budget, localized store assets, product copy, translation parity, and offline settings. Signing, Apple processing and physical device tests are separate.
- Require zero failures, broken files or script errors from the Godot and web suites.

---

## Step 2 — Store Console & Compliance Configuration (Red Lines!)

1. **Age Rating / Audience Red Line (CRITICAL FOR REVENUE)**:
   - **Target Audience**: **13+ / General Audience** (DO **NOT** select Google Play *Designed for Families* or Apple *Kids Category* — doing so slashes rewarded video eCPM and fill rates by 70–85%).
   - Reference pre-filled answers in [`store/content_rating_answers.md`](../store/content_rating_answers.md), [`store/data_safety_answers.md`](../store/data_safety_answers.md), and [`store/app_privacy_answers.md`](../store/app_privacy_answers.md).
   - Before a commercial launch, verify drop-rate disclosures, consent controls and data collection against the shipped build.
2. **Host Privacy Policies (HTTPS)**:
   - After merge, open the [English](https://github.com/QuantumPrediction/DoggyKnight/blob/HEAD/store/privacy_policy_en.md), [Chinese](https://github.com/QuantumPrediction/DoggyKnight/blob/HEAD/store/privacy_policy_zh-Hant.md) and [Japanese](https://github.com/QuantumPrediction/DoggyKnight/blob/HEAD/store/privacy_policy_ja.md) policies and [support page](https://github.com/QuantumPrediction/DoggyKnight/issues) while signed out. Confirm they are current and publicly accessible before entering them in a store console.
3. **Storefront Metadata, Pre-Built Visual Pack & App Preview (`zh-Hant` / `en-US` / `ja-JP`)**:
   - Copy approved ASO titles, subtitles, keywords, and descriptions from [`store/listing_zh-Hant.md`](../store/listing_zh-Hant.md), [`store/listing_en.md`](../store/listing_en.md), and [`store/listing_ja.md`](../store/listing_ja.md).
   - For iPhone, use the two gameplay images per locale under [`store/screenshots/generated/iphone/`](../store/screenshots/generated/iphone/) at 1206×2622 and 1320×2868. These RGB JPEGs come from the Godot renderer with simulated safe areas. Compare them with the signed build on a physical phone before submission. To regenerate after import, run `xvfb-run -a -s "-screen 0 1440x3000x24" python3 store/screenshots/render_action.py --iphone`. See [Apple screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/).
   - Reserve the 1080×1920 promotional cards, 1024×500 feature graphics and 1080×1920 trailer for separate marketing review. Some show commercial features outside the offline build.
   - Import the **30 achievements (970 pts) + 2 Endless leaderboards** from [`store/console/game_center_manifest.json`](../store/console/game_center_manifest.json) in App Store Connect → Game Center (and Play Games Services), and submit [`store/APP_STORE_EDITORIAL_PITCH.md`](../store/APP_STORE_EDITORIAL_PITCH.md) via Apple's *Promote Your App* form 6–8 weeks before global launch.
4. **Commercial in-app products** — Run `python3 store/generate_sku_pack.py` to regenerate [Google Play CSV](../store/console/skus_google_play.csv) and [App Store reference JSON](../store/console/skus_app_store.json). Match each SKU to the corresponding product in the store console. The JSON validates localized name and description lengths. Apple review screenshots and sandbox purchases still require a commerce-enabled build.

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
3. Register the final Bundle ID and matching App Store Connect record. Use the manual `iOS TestFlight` workflow. Leave both options off for the initial signed archive. Enabling `upload_to_testflight` sends the build to Apple. The separate `allow_live_sdk` option only bypasses the local development flag check.

---

## Step 5 — Physical Device QA Sign-Off (Before 100% Rollout)
- [ ] Cold launch < 3s on mid-range Android & iPhone (no WebView / zero Jetsam OOM).
- [ ] Language switcher (`繁體中文 ↔ English ↔ 日本語`) persists across relaunch with zero clipped labels or Tofu boxes across Title, Shop, Armory, 6-Hero Select, Camp, Combat, Failure, Results, and Story Dialogue.
- [ ] Sandbox purchase + Restore Purchases (`remove_ads`, `growth_fund`, `starter_pack`) grants atomically and survives offline relaunch.
- [ ] Ad-Free VIP instantly claims Daily +15 Gems, Free Revive (0 snacks), and 2× Victory Coins (3/day cap); non-VIP completes opt-in rewarded video without forced ads.
- [ ] 7-Day Welcome Carnival & 12h Offline Royal Patrol award cleanly across UTC day rollover.
