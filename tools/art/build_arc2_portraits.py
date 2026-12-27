#!/usr/bin/env python3
"""Build Arc 2 dialogue portraits and their source index, or verify both with --check."""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
BOSS_DIR = ROOT / "assets/illustrated/bosses"
OUT_DIR = ROOT / "assets/portraits"
INDEX = Path(__file__).with_name("arc2_portraits.json")

# Idle-frame portrait focal crops (left, top, right, bottom) within each 1280x320 boss sprite sheet,
# paired with an atmospheric storybook vignette tone matching each Old King's chapter.
SPECS = {
    "crow_king": {
        "crop": (36, 86, 260, 290),
        "bg_top": (48, 36, 44),
        "bg_bot": (22, 18, 26),
        "rim": (196, 152, 82),
    },
    "moon_wolf": {
        "crop": (24, 80, 268, 300),
        "bg_top": (30, 40, 68),
        "bg_bot": (16, 20, 38),
        "rim": (156, 194, 240),
    },
    "jellyfish_queen": {
        "crop": (42, 34, 242, 234),
        "bg_top": (22, 58, 76),
        "bg_bot": (12, 30, 46),
        "rim": (124, 224, 226),
    },
    "azure_salamander": {
        "crop": (28, 86, 278, 306),
        "bg_top": (22, 54, 72),
        "bg_bot": (18, 24, 42),
        "rim": (106, 214, 255),
    },
}


def build_portrait(boss_id: str, spec: dict) -> Path:
    src = BOSS_DIR / f"{boss_id}.webp"
    sheet = Image.open(src).convert("RGBA")
    sub = sheet.crop(spec["crop"])
    # Fit tightly to its non-transparent bounding box with slight breathing room
    alpha = sub.getchannel("A")
    bbox = alpha.getbbox()
    if bbox:
        sub = sub.crop(bbox)
    # Build 96x96 super-sampled backdrop then downsample cleanly to 48x48 RGB
    size = 96
    bg = Image.new("RGBA", (size, size), (0, 0, 0, 255))
    draw = ImageDraw.Draw(bg)
    top = spec["bg_top"]
    bot = spec["bg_bot"]
    for y in range(size):
        t = y / float(size - 1)
        col = tuple(int(top[i] * (1.0 - t) + bot[i] * t) for i in range(3)) + (255,)
        draw.line([(0, y), (size, y)], fill=col)

    scale = min((size - 10) / float(sub.width), (size - 10) / float(sub.height))
    nw = max(1, int(round(sub.width * scale)))
    nh = max(1, int(round(sub.height * scale)))
    resized = sub.resize((nw, nh), Image.Resampling.LANCZOS)
    ox = (size - nw) // 2
    oy = (size - nh) // 2 + 2
    bg.alpha_composite(resized, (ox, oy))

    # Subtle inner painted border matching storybook portrait cards
    rim = spec["rim"]
    draw.rectangle((1, 1, size - 2, size - 2), outline=rim + (190,), width=2)

    final = bg.convert("RGB").resize((48, 48), Image.Resampling.LANCZOS)
    out_path = OUT_DIR / boss_id / "normal.png"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    final.save(out_path, format="PNG", optimize=True)
    return out_path


def portrait_index() -> dict:
    """Bind each full-colour fallback to its source sheet and the selected idle crop."""
    entries = {}
    for boss_id, spec in SPECS.items():
        source = BOSS_DIR / f"{boss_id}.webp"
        portrait = OUT_DIR / boss_id / "normal.png"
        entries[portrait.relative_to(ROOT).as_posix()] = {
            "source": source.relative_to(ROOT).as_posix(),
            "crop": list(spec["crop"]),
            "source_sha256": hashlib.sha256(source.read_bytes()).hexdigest(),
            "sha256": hashlib.sha256(portrait.read_bytes()).hexdigest(),
        }
    return entries


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verify the committed index without writing files")
    if parser.parse_args().check:
        if portrait_index() != json.loads(INDEX.read_text(encoding="utf-8")):
            raise SystemExit("Arc 2 portrait, source or crop differs from the committed index")
        print(f"Verified {len(SPECS)} Arc 2 portraits and their source sheets")
        return 0

    for boss_id, spec in SPECS.items():
        p = build_portrait(boss_id, spec)
        print(f"Built portrait: {p.relative_to(ROOT)}")
    INDEX.write_text(json.dumps(portrait_index(), indent=2) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
