#!/usr/bin/env python3
"""Local Android AAB and iOS Xcode export preflight.

Checks project inputs before signed native exports:
1. Export presets: Android AAB (API 36, Gradle, portrait-only, vibrate-only, zero secrets) & iOS Xcode.
2. App Store ITMS-90717 & Google Play icon family (100% opaque RGB 1024/512/feature graphic + safe-circle Adaptive).
3. All ART_ORDER_02 Part 1 & Part 2 commercial art deliverables + Lossy WebP q=0.90 compression.
4. 18 storefront promos and localized iPhone gameplay screenshots at two display sizes.
5. NativeStoreBridge 12/12 SKU parity with CommerceCatalog & fail-closed safety flags.
6. Delegates to export/release_audit.py for 500 MiB PCK budget and 100% trilingual i18n parity.
"""

from __future__ import annotations

import configparser
import json
import math
import re
import subprocess
import sys
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from store.ios_listing import check_listings
from store.generate_sku_pack import validate_app_store_products
from store.screenshots.render_action import IPHONE_SHOTS, IPHONE_SIZES


def check_icons() -> list[str]:
    errors: list[str] = []
    opaque_specs = {
        "assets/app_icon/icon_1024.png": (1024, 1024),
        "assets/app_icon/play_icon_512.png": (512, 512),
        "assets/app_icon/icon.png": (512, 512),
        "assets/app_icon/android_background.png": (432, 432),
        "assets/app_icon/feature_graphic_1024x500.png": (1024, 500),
    }
    for rel, exp_sz in opaque_specs.items():
        p = ROOT / rel
        if not p.is_file():
            errors.append(f"Missing store icon: {rel}")
            continue
        with Image.open(p) as im:
            if im.size != exp_sz or im.mode != "RGB":
                errors.append(f"Icon {rel} invalid: size={im.size} mode={im.mode} (expected {exp_sz} RGB)")

    for rel in ("assets/app_icon/android_foreground.png", "assets/app_icon/android_monochrome.png"):
        p = ROOT / rel
        if not p.is_file():
            errors.append(f"Missing adaptive layer: {rel}")
            continue
        with Image.open(p) as im:
            if im.size != (432, 432) or im.mode != "RGBA":
                errors.append(f"Adaptive layer {rel} invalid: size={im.size} mode={im.mode}")
                continue
            px = im.load()
            max_r = 0.0
            for y in range(432):
                for x in range(432):
                    if px[x, y][3] > 0:
                        r = math.hypot(x + 0.5 - 216.0, y + 0.5 - 216.0)
                        if r > max_r:
                            max_r = r
            if max_r > 138.0:
                errors.append(f"Adaptive layer {rel} exceeds 66% safe circle: max_r={max_r:.2f}px > 138px")
    return errors


def check_art_order_02() -> list[str]:
    errors: list[str] = []
    required_webps = [
        ("assets/illustrated/skins/royal_coronation.webp", (512, 256)),
        ("assets/illustrated/skins/sakura_samurai.webp", (512, 256)),
        ("assets/illustrated/skins/starlight_astral.webp", (512, 256)),
        ("assets/illustrated/shop/knights_pass_banner.webp", (512, 192)),
        ("assets/illustrated/vfx/round_table_ult_cutin.webp", (720, 320)),
        ("assets/illustrated/store/promo_frame_portrait.webp", (1080, 1920)),
    ]
    for rel, exp_sz in required_webps:
        p = ROOT / rel
        if not p.is_file():
            errors.append(f"Missing ART_ORDER_02 asset: {rel}")
            continue
        with Image.open(p) as im:
            if im.size != exp_sz:
                errors.append(f"{rel} wrong size {im.size}, expected {exp_sz}")
        imp = ROOT / (rel + ".import")
        if not imp.is_file():
            errors.append(f"Missing .import for {rel}")
        else:
            txt = imp.read_text(encoding="utf-8")
            if "compress/mode=1" not in txt:
                errors.append(f"{rel}.import must use Lossy WebP (compress/mode=1)")
    manifest = ROOT / "assets/illustrated/skins/skins_art.json"
    if not manifest.is_file():
        errors.append("Missing assets/illustrated/skins/skins_art.json")
    else:
        data = json.loads(manifest.read_text(encoding="utf-8"))
        skin_ids = {a.get("skin_id") for a in data.get("assets", [])}
        for req in ("royal_coronation", "sakura_samurai", "starlight_astral"):
            if req not in skin_ids:
                errors.append(f"skins_art.json missing skin_id '{req}'")
    return errors


def check_store_pack() -> list[str]:
    errors = check_listings()
    gen_root = ROOT / "store/screenshots/generated"
    if not (gen_root / ".gdignore").is_file():
        errors.append("Missing store/screenshots/generated/.gdignore")
    expected_portraits = [
        "01_combat_action.png",
        "02_six_heroes_wardrobe.png",
        "03_roguelite_tricks.png",
        "04_armory_forge.png",
        "05_knights_pass_camp.png",
    ]
    for loc in ("zh_TW", "en", "ja"):
        for fname in expected_portraits:
            p = gen_root / loc / fname
            if not p.is_file():
                errors.append(f"Missing generated store portrait: {p.relative_to(ROOT)}")
                continue
            with Image.open(p) as im:
                if im.size != (1080, 1920) or im.mode != "RGB":
                    errors.append(f"Store portrait {p.relative_to(ROOT)} invalid: {im.size} {im.mode}")
        fg = gen_root / loc / "feature_graphic_1024x500.png"
        if not fg.is_file():
            errors.append(f"Missing localized feature graphic: {fg.relative_to(ROOT)}")
        else:
            with Image.open(fg) as im:
                if im.size != (1024, 500) or im.mode != "RGB":
                    errors.append(f"Feature graphic {fg.relative_to(ROOT)} invalid: {im.size} {im.mode}")
        for width, height in IPHONE_SIZES:
            for name in IPHONE_SHOTS.values():
                p = gen_root / "iphone" / f"{width}x{height}" / loc / name
                try:
                    with Image.open(p) as im:
                        im.load()
                        if im.format != "JPEG" or im.mode != "RGB" or im.size != (width, height):
                            errors.append(f"Invalid iPhone capture {p.relative_to(ROOT)}: "
                                          f"{im.format} {im.mode} {im.size}")
                except OSError as exc:
                    errors.append(f"Unreadable iPhone capture {p.relative_to(ROOT)}: {exc}")
    return errors


def check_art_order_03() -> list[str]:
    import hashlib
    errors: list[str] = []
    for idx in range(1, 7):
        rel = f"assets/illustrated/story_{idx}.png"
        p = ROOT / rel
        if not p.is_file():
            errors.append(f"Missing story sheet: {rel}")
            continue
        with Image.open(p) as im:
            if im.size != (1774, 887) or im.mode != "RGB":
                errors.append(f"{rel} invalid dimensions/mode: {im.size} {im.mode} (expected (1774, 887) RGB)")
        imp = ROOT / (rel + ".import")
        if not imp.is_file() or "compress/mode=1" not in imp.read_text(encoding="utf-8"):
            errors.append(f"{rel}.import must use Lossy WebP (compress/mode=1)")

    manifest = ROOT / "assets/illustrated/class_codex/art_round_table_heroes.json"
    if not manifest.is_file():
        errors.append("Missing assets/illustrated/class_codex/art_round_table_heroes.json")
        return errors
    data = json.loads(manifest.read_text(encoding="utf-8"))
    by_id = {a.get("character_id"): a for a in data.get("assets", [])}
    for cid in ("lancelot_shiba", "tristan_corgi"):
        entry = by_id.get(cid)
        if not entry:
            errors.append(f"art_round_table_heroes.json missing character_id '{cid}'")
            continue
        rel = entry.get("repository_path", f"assets/illustrated/class_codex/{cid}.webp")
        p = ROOT / rel
        if not p.is_file():
            errors.append(f"Missing ART_ORDER_03 hero art: {rel}")
            continue
        with Image.open(p) as im:
            if im.size != (512, 256) or im.mode != "RGB":
                errors.append(f"{rel} invalid: {im.size} {im.mode} (expected (512, 256) RGB)")
        digest = hashlib.sha256(p.read_bytes()).hexdigest()
        if entry.get("sha256") and entry["sha256"] != digest:
            errors.append(f"{rel} SHA-256 mismatch: manifest={entry['sha256']} actual={digest}")
        imp = ROOT / (rel + ".import")
        if not imp.is_file() or "compress/mode=1" not in imp.read_text(encoding="utf-8"):
            errors.append(f"{rel}.import must use Lossy WebP (compress/mode=1)")
    return errors


def check_safety_flags() -> list[str]:
    errors: list[str] = []
    presets = configparser.ConfigParser(interpolation=None)
    presets.read(ROOT / "export_presets.cfg", encoding="utf-8")
    for section in presets.sections():
        preset = presets[section]
        if preset.get("name") == '"iOS"':
            features = preset.get("custom_features", "").strip('"').split(",")
            if "offline_ios" not in features:
                errors.append("iOS preset missing offline_ios for the offline TestFlight build")
    checks = [
        ("platform/native_store_bridge.gd", r"const\s+LIVE_BILLING_ENABLED:\s*bool\s*=\s*false"),
        ("platform/ads.gd", r"const\s+ENABLED:\s*bool\s*=\s*false"),
        ("platform/analytics.gd", r"const\s+ENABLED:\s*bool\s*=\s*false"),
        ("platform/cloud_save_bridge.gd", r"const\s+LIVE_CLOUD_ENABLED:\s*bool\s*=\s*false"),
        ("platform/game_center_service.gd", r"const\s+LIVE_GAME_CENTER_ENABLED:\s*bool\s*=\s*false"),
    ]
    for rel, pattern in checks:
        txt = (ROOT / rel).read_text(encoding="utf-8")
        if not re.search(pattern, txt):
            errors.append(f"Safety flag not fail-closed in {rel} (expected {pattern})")
    return errors


def check_launch_kit() -> list[str]:
    import csv as _csv
    errors: list[str] = []

    wf = ROOT / ".github/workflows/ios-testflight.yml"
    if not wf.is_file():
        errors.append("Missing .github/workflows/ios-testflight.yml")
    else:
        wtxt = wf.read_text(encoding="utf-8")
        template = ROOT / "export/ci/ios-testflight.yml"
        if not template.is_file() or template.read_text(encoding="utf-8") != wtxt:
            errors.append("export/ci/ios-testflight.yml differs from the active workflow")
        if "workflow_dispatch:" not in wtxt:
            errors.append("ios-testflight.yml must be manual workflow_dispatch")
        if "BEGIN PRIVATE KEY" in wtxt:
            errors.append("ios-testflight.yml must never contain private keys")

    for rel in (
        "store/privacy_policy_zh-Hant.md",
        "store/privacy_policy_en.md",
        "store/privacy_policy_ja.md",
        "store/privacy/index.html",
        "store/privacy/.gdignore",
        "store/APP_STORE_EDITORIAL_PITCH.md",
    ):
        p = ROOT / rel
        if not p.is_file():
            errors.append(f"Missing privacy/editorial kit file: {rel}")
    html_p = ROOT / "store/privacy/index.html"
    if html_p.is_file():
        htxt = html_p.read_text(encoding="utf-8")
        for marker in ("panel-zh-Hant", "panel-en", "panel-ja", "13+"):
            if marker not in htxt:
                errors.append(f"store/privacy/index.html missing marker '{marker}'")

    bridge_txt = (ROOT / "platform/native_store_bridge.gd").read_text(encoding="utf-8")
    m_pref = re.search(r'const\s+BUNDLE_PREFIX\s*:=\s*"([^"]+)"', bridge_txt)
    prefix = m_pref.group(1) if m_pref else ""
    expected_skus = {
        prefix + m.group(2)
        for m in re.finditer(r'"([^"]+)"\s*:\s*BUNDLE_PREFIX\s*\+\s*"([^"]+)"', bridge_txt)
    }

    if not (ROOT / "store/console/.gdignore").is_file():
        errors.append("Missing store/console/.gdignore")
    gp_csv = ROOT / "store/console/skus_google_play.csv"
    if not gp_csv.is_file():
        errors.append("Missing store/console/skus_google_play.csv")
    else:
        with gp_csv.open("r", encoding="utf-8", newline="") as fh:
            gp_skus = {row["Product ID"].strip() for row in _csv.DictReader(fh) if row.get("Product ID")}
        if gp_skus != expected_skus:
            errors.append(f"skus_google_play.csv SKU mismatch: diff={sorted(gp_skus ^ expected_skus)}")

    asc_json = ROOT / "store/console/skus_app_store.json"
    if not asc_json.is_file():
        errors.append("Missing store/console/skus_app_store.json")
    else:
        asc_data = json.loads(asc_json.read_text(encoding="utf-8"))
        products = asc_data.get("products", [])
        asc_skus = {p.get("product_id", "") for p in products}
        if len(asc_skus) != len(products) or asc_data.get("sku_count") != len(products):
            errors.append("skus_app_store.json duplicate IDs or incorrect sku_count")
        if asc_skus != expected_skus:
            errors.append(f"skus_app_store.json SKU mismatch: diff={sorted(asc_skus ^ expected_skus)}")
        errors.extend(validate_app_store_products(products))

    gc_json = ROOT / "store/console/game_center_manifest.json"
    if not gc_json.is_file():
        errors.append("Missing store/console/game_center_manifest.json")
    else:
        gc_data = json.loads(gc_json.read_text(encoding="utf-8"))
        if int(gc_data.get("total_achievements", 0)) != 30:
            errors.append(f"game_center_manifest.json expected 30 achievements, got {gc_data.get('total_achievements')}")
        if len(gc_data.get("leaderboards", [])) != 2:
            errors.append("game_center_manifest.json expected 2 leaderboards")

    if not (ROOT / "store/preview/.gdignore").is_file():
        errors.append("Missing store/preview/.gdignore")
    preview_mp4 = ROOT / "store/preview/app_preview_1080x1920.mp4"
    if not preview_mp4.is_file() or preview_mp4.stat().st_size < 200_000:
        errors.append("Missing or truncated store/preview/app_preview_1080x1920.mp4")
    return errors


def check_art_order_04() -> list[str]:
    import hashlib
    errors: list[str] = []
    manifest_p = ROOT / "docs/ART_MANIFEST.json"
    manifest_by_file: dict[str, dict] = {}
    if manifest_p.is_file():
        mdata = json.loads(manifest_p.read_text(encoding="utf-8"))
        manifest_by_file = {e.get("file", ""): e for e in mdata.get("textures", [])}
    specs = [
        ("assets/illustrated/combat/field_buff_medallions.webp", (512, 128)),
        ("assets/illustrated/ui/hud_storybook_plate.webp", (256, 128)),
        ("assets/illustrated/vfx/flagship_combat_vfx.webp", (512, 512)),
        ("assets/illustrated/ui/trophy_medallions.webp", (512, 256)),
    ]
    for rel, exp_sz in specs:
        p = ROOT / rel
        if not p.is_file():
            errors.append(f"Missing ART_ORDER_04 asset: {rel}")
            continue
        with Image.open(p) as im:
            if im.size != exp_sz or im.mode != "RGBA":
                errors.append(f"{rel} invalid: size={im.size} mode={im.mode} (expected {exp_sz} RGBA)")
        imp = ROOT / (rel + ".import")
        if not imp.is_file() or "compress/mode=1" not in imp.read_text(encoding="utf-8"):
            errors.append(f"{rel}.import must use Lossy WebP (compress/mode=1)")
        entry = manifest_by_file.get(rel)
        if not entry:
            errors.append(f"ART_MANIFEST.json missing entry for {rel}")
        else:
            digest = hashlib.sha256(p.read_bytes()).hexdigest()
            if entry.get("sha256") != digest:
                errors.append(f"{rel} SHA-256 mismatch vs ART_MANIFEST.json")
    return errors


def check_planb_hd_art() -> list[str]:
    import hashlib
    errors: list[str] = []
    manifest_p = ROOT / "docs/HD_ART_MANIFEST.json"
    if not manifest_p.is_file():
        return ["Missing docs/HD_ART_MANIFEST.json"]
    data = json.loads(manifest_p.read_text(encoding="utf-8"))
    assets = data.get("assets", [])
    if not assets:
        return ["docs/HD_ART_MANIFEST.json has no assets"]
    for entry in assets:
        rel = entry.get("file", "")
        p = ROOT / rel
        if not p.is_file():
            errors.append(f"Missing Plan B HD asset: {rel}")
            continue
        exp_sz = (int(entry["width"]), int(entry["height"]))
        with Image.open(p) as im:
            if im.size != exp_sz:
                errors.append(f"{rel} size={im.size}, expected {exp_sz}")
        digest = hashlib.sha256(p.read_bytes()).hexdigest()
        if entry.get("sha256") != digest:
            errors.append(f"{rel} SHA-256 mismatch vs HD_ART_MANIFEST.json")
        imp = ROOT / (rel + ".import")
        if not imp.is_file():
            errors.append(f"Missing .import for Plan B HD asset: {rel}")
        else:
            txt = imp.read_text(encoding="utf-8")
            if "mipmaps/generate=true" not in txt:
                errors.append(f"{rel}.import must enable mipmaps/generate=true")
    return errors


def main(argv: list[str] | None = None) -> int:
    args = argv if argv is not None else sys.argv[1:]
    allow_live_sdk = "--allow-live-sdk" in args
    print("=== Golden Knight Native Mobile Launch Preflight ===")
    all_errors: list[str] = []
    gates: list[tuple[str, object]] = [
        ("Store Icons & Adaptive Safe Circle", check_icons),
        ("ART_ORDER_02 Part 2 Deliverables", check_art_order_02),
        ("ART_ORDER_03 Story Continuity & Round Table Heroes", check_art_order_03),
        ("ART_ORDER_04 Flagship Painted Juice & Medals", check_art_order_04),
        ("Plan B Ultra-HD Storybook Tier (HD_ART_MANIFEST)", check_planb_hd_art),
        ("Trilingual Storefront Promos & iPhone Gameplay", check_store_pack),
        ("Store Console Kit (iOS CI, HTTPS Privacy & 12 SKUs)", check_launch_kit),
    ]
    if not allow_live_sdk:
        gates.append(("Pre-Launch Fail-Closed SDK Flags", check_safety_flags))
    else:
        print("  [SKIP] Pre-Launch Fail-Closed SDK Flags (--allow-live-sdk enabled for release branch)")

    for name, fn in gates:
        errs = fn()
        status = "PASS" if not errs else f"FAIL ({len(errs)})"
        print(f"  [{status}] {name}")
        all_errors.extend(errs)

    audit_args = [arg for arg in args if arg != "--allow-live-sdk"]
    res = subprocess.run([sys.executable, str(ROOT / "export/release_audit.py"), *audit_args], capture_output=True, text=True)
    print(res.stdout.strip())
    if res.returncode != 0:
        all_errors.append(f"release_audit.py failed (exit {res.returncode}) {res.stderr.strip()}".rstrip())

    if all_errors:
        print("\nPREFLIGHT FAILED:")
        for e in all_errors:
            print(f"  - {e}")
        return 1
    print("\nPREFLIGHT PASS: Local checks passed. Signing and device tests are separate.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
