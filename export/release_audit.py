#!/usr/bin/env python3
"""Pre-submission commercial release gate auditor for The Golden Knight (DoggyKnight).

Verifies native Android AAB & iOS Xcode package hygiene, payload budget (< 80 MB),
zero duplicate music .wav loops, zero leaked secrets, i18n placeholder parity across
all languages, and App Store / Google Play listing & compliance pack completeness.
"""
from __future__ import annotations

import configparser
import csv
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PAYLOAD_BUDGET_MB = 80.0
PH_RE = re.compile(r"%(?:0\d+)?[sdf]|%[a-z]|\{[a-z_]+\}")


def check_export_presets() -> list[str]:
    errors: list[str] = []
    cfg_path = ROOT / "export_presets.cfg"
    if not cfg_path.is_file():
        return ["Missing export_presets.cfg"]
    text = cfg_path.read_text(encoding="utf-8")
    sections = re.split(r"(?m)^\[([^\]]+)\]\s*$", text)
    parsed: dict[str, dict[str, str]] = {}
    for i in range(1, len(sections), 2):
        sec_name = sections[i]
        body = sections[i + 1]
        kv: dict[str, str] = {}
        for line in body.splitlines():
            line = line.strip()
            if "=" in line and not line.startswith(";"):
                k, v = line.split("=", 1)
                kv[k.strip()] = v.strip().strip('"')
        parsed[sec_name] = kv

    required_store = {"Android", "Android AAB", "iOS"}
    found = set()
    for sec, kv in parsed.items():
        if sec.endswith(".options"):
            for secret_key in ("keystore/release", "keystore/release_password", "keystore/debug_password", "keystore/release_user"):
                if kv.get(secret_key, ""):
                    errors.append(f"Secret key {secret_key} non-empty in [{sec}]")
            continue
        name = kv.get("name", "")
        if name in required_store:
            found.add(name)
            ex = kv.get("exclude_filter", "")
            for req in ("tests/*", "tools/*", "store/*", "export/*", "docs/*"):
                if req not in ex:
                    errors.append(f"Preset '{name}' missing '{req}' in exclude_filter")
    missing = required_store - found
    if missing:
        errors.append(f"Missing store presets: {sorted(missing)}")
    return errors


def check_mobile_payload_budget() -> tuple[list[str], dict[str, float]]:
    errors: list[str] = []
    imported = ROOT / ".godot/imported"
    if not imported.is_dir():
        return ["Missing .godot/imported (run godot --headless --path . --import first)"], {}
    excluded_roots = {"tests", "tools", "store", "export", "docs"}
    active_ctex: set[Path] = set()
    for imp in ROOT.rglob("*.import"):
        rel_parts = imp.relative_to(ROOT).parts
        if rel_parts and (rel_parts[0] in excluded_roots or rel_parts[0].startswith(".")):
            continue
        text = imp.read_text(encoding="utf-8", errors="ignore")
        for m in re.finditer(r'res://\.godot/imported/([^"\r\n]+\.ctex)', text):
            cand = imported / m.group(1)
            if cand.is_file():
                active_ctex.add(cand)
    ctex_bytes = sum(p.stat().st_size for p in active_ctex) if active_ctex else sum(p.stat().st_size for p in imported.glob("*.ctex"))
    audio_bytes = sum(p.stat().st_size for p in (ROOT / "assets/music").glob("*.ogg")) + sum(
        p.stat().st_size for p in (ROOT / "assets/music").glob("*.wav")
    )
    sfx_bytes = sum(p.stat().st_size for p in (ROOT / "assets/sfx").rglob("*") if p.is_file() and p.suffix != ".import")
    fonts_bytes = sum(p.stat().st_size for p in (ROOT / "assets/fonts").rglob("*") if p.is_file() and p.suffix in (".otf", ".ttf"))
    code_bytes = sum(
        p.stat().st_size
        for folder in ("core", "game", "ui", "data", "platform", "i18n")
        for p in (ROOT / folder).rglob("*")
        if p.is_file() and p.suffix not in (".import", ".uid")
    )
    total_mb = (ctex_bytes + audio_bytes + sfx_bytes + fonts_bytes + code_bytes) / (1024 * 1024)
    breakdown = {
        "ctex_mb": round(ctex_bytes / (1024 * 1024), 2),
        "music_mb": round(audio_bytes / (1024 * 1024), 2),
        "sfx_mb": round(sfx_bytes / (1024 * 1024), 2),
        "fonts_mb": round(fonts_bytes / (1024 * 1024), 2),
        "code_data_mb": round(code_bytes / (1024 * 1024), 2),
        "estimated_pck_mb": round(total_mb, 2),
    }
    if total_mb >= PAYLOAD_BUDGET_MB:
        errors.append(f"Estimated mobile PCK payload {total_mb:.2f} MB exceeds {PAYLOAD_BUDGET_MB:.0f} MB budget")
    return errors, breakdown


def check_no_duplicate_wav_loops() -> list[str]:
    errors: list[str] = []
    music_dir = ROOT / "assets/music"
    for wav in sorted(music_dir.glob("*.wav")):
        if wav.with_suffix(".ogg").exists():
            errors.append(f"Duplicate WAV loop alongside OGG: {wav.name}")
    return errors


def check_i18n_parity() -> tuple[list[str], dict[str, int]]:
    errors: list[str] = []
    stats: dict[str, int] = {}
    for rel, prefix in (("i18n/strings.csv", "strings"), ("i18n/story.csv", "story")):
        csv_path = ROOT / rel
        if not csv_path.is_file():
            errors.append(f"Missing {rel}")
            continue
        with csv_path.open(encoding="utf-8", newline="") as f:
            rows = list(csv.reader(f))
        header = rows[0]
        if len(header) < 4 or header[:4] != ["keys", "zh_TW", "en", "ja"]:
            errors.append(f"Invalid {rel} header (expected keys,zh_TW,en,ja): {header}")
            continue
        stats[f"{prefix}_total_keys"] = len(rows) - 1
        for col in range(2, len(header)):
            stats[f"{prefix}_{header[col]}_translated"] = 0
        for idx, row in enumerate(rows[1:], start=2):
            if not row:
                continue
            if len(row) != len(header):
                errors.append(f"{rel} line {idx}: expected {len(header)} cols, got {len(row)}")
                continue
            zh_ph = PH_RE.findall(row[1].replace("%%", ""))
            for col in range(2, len(header)):
                val = row[col].strip()
                if not val:
                    errors.append(f"{rel} missing {header[col]} translation for {row[0]}")
                    continue
                stats[f"{prefix}_{header[col]}_translated"] += 1
                col_ph = PH_RE.findall(val.replace("%%", ""))
                if col_ph != zh_ph:
                    errors.append(f"Placeholder mismatch {rel}:{row[0]} ({header[col]}): zh={zh_ph} vs {header[col]}={col_ph}")
    return errors, stats


def check_store_pack() -> list[str]:
    errors: list[str] = []
    required = [
        "store/listing_zh-Hant.md",
        "store/listing_en.md",
        "store/listing_ja.md",
        "store/privacy_policy_zh-Hant.md",
        "store/privacy_policy_en.md",
        "store/content_rating_answers.md",
        "store/data_safety_answers.md",
        "store/app_privacy_answers.md",
    ]
    for rel in required:
        if not (ROOT / rel).is_file():
            errors.append(f"Missing store asset: {rel}")
    # Verify non-Kids 13+ red-line guidance exists in compliance files
    for rel in ("store/content_rating_answers.md", "store/data_safety_answers.md", "store/privacy_policy_en.md"):
        p = ROOT / rel
        if p.is_file():
            txt = p.read_text(encoding="utf-8")
            if "13" not in txt:
                errors.append(f"Missing 13+ general-audience guidance in {rel}")
    return errors


def main() -> int:
    all_errors: list[str] = []
    all_errors.extend(check_export_presets())
    payload_errs, breakdown = check_mobile_payload_budget()
    all_errors.extend(payload_errs)
    all_errors.extend(check_no_duplicate_wav_loops())
    i18n_errs, i18n_stats = check_i18n_parity()
    all_errors.extend(i18n_errs)
    all_errors.extend(check_store_pack())

    print("=== Golden Knight Commercial Release Audit ===")
    print("Payload breakdown:", breakdown)
    print("i18n stats:", i18n_stats)
    if all_errors:
        print(f"AUDIT FAILED ({len(all_errors)} issues):")
        for e in all_errors:
            print("  -", e)
        return 1
    print("AUDIT PASS: All pre-submission commercial gates satisfied.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
