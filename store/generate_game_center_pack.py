#!/usr/bin/env python3
"""Generate App Store Connect & Google Play Games Achievement + Leaderboard Manifest.

Reads SSOT definitions directly from `platform/game_center_service.gd` and trilingual
copy from `i18n/strings.csv`, writing `store/console/game_center_manifest.json`.
"""

from __future__ import annotations

import csv
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SERVICE_GD = ROOT / "platform/game_center_service.gd"
STRINGS_CSV = ROOT / "i18n/strings.csv"
OUT_JSON = ROOT / "store/console/game_center_manifest.json"


def load_strings() -> dict[str, dict[str, str]]:
    table: dict[str, dict[str, str]] = {}
    with STRINGS_CSV.open("r", encoding="utf-8", newline="") as fh:
        rows = list(csv.reader(fh))
    for row in rows[1:]:
        if len(row) >= 4:
            table[row[0].strip()] = {
                "zh-Hant": row[1].strip(),
                "en": row[2].strip(),
                "ja": row[3].strip(),
            }
    return table


def main() -> int:
    src = SERVICE_GD.read_text(encoding="utf-8")
    strings = load_strings()

    m_pref = re.search(r'const\s+BUNDLE_PREFIX\s*:=\s*"([^"]+)"', src)
    prefix = m_pref.group(1) if m_pref else "com.quantumprediction.doggyknight."

    ach_pattern = re.compile(
        r'\{"id":\s*"([^"]+)",\s*"cat":\s*"([^"]+)",\s*"pts":\s*(\d+),\s*'
        r'"title_key":\s*"([^"]+)",\s*"desc_key":\s*"([^"]+)"\}'
    )
    achievements = []
    for m in ach_pattern.finditer(src):
        aid, cat, pts, tkey, dkey = m.groups()
        achievements.append(
            {
                "id": aid,
                "apple_game_center_id": f"{prefix}ach.{aid}",
                "google_play_reference": f"ach_{aid}",
                "category": cat,
                "points": int(pts),
                "localizations": {
                    loc: {
                        "title": strings.get(tkey, {}).get(loc, tkey),
                        "description": strings.get(dkey, {}).get(loc, dkey),
                    }
                    for loc in ("zh-Hant", "en", "ja")
                },
            }
        )

    lb_pattern = re.compile(
        r'"id":\s*"([^"]+)",\s*"store_id":\s*BUNDLE_PREFIX\s*\+\s*"([^"]+)",\s*'
        r'"title_key":\s*"([^"]+)",\s*"sort":\s*"([^"]+)"'
    )
    leaderboards = []
    for m in lb_pattern.finditer(src):
        lid, suffix, tkey, sort_order = m.groups()
        leaderboards.append(
            {
                "id": lid,
                "apple_game_center_id": prefix + suffix,
                "sort_order": sort_order,
                "localizations": {
                    loc: {"title": strings.get(tkey, {}).get(loc, tkey)}
                    for loc in ("zh-Hant", "en", "ja")
                },
            }
        )

    manifest = {
        "schema_version": 1,
        "bundle_prefix": prefix,
        "total_achievements": len(achievements),
        "total_points": sum(a["points"] for a in achievements),
        "leaderboards": leaderboards,
        "achievements": achievements,
    }
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(
        f"Generated {OUT_JSON.relative_to(ROOT)}: "
        f"{len(achievements)} achievements ({manifest['total_points']} pts), "
        f"{len(leaderboards)} leaderboards."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
