#!/usr/bin/env python3
"""高清角色圖產生之後的收尾:設定匯入參數,並把每一張記進 docs/HD_ART_MANIFEST.json。

先執行 `godot --headless --path . --import` 讓 Godot 產生 .import 檔,再執行這支腳本,
最後再匯入一次(讓 mipmaps 生效)。重複執行是安全的。
"""
from __future__ import annotations

import hashlib
import json
import re
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
HD = ROOT / "assets/illustrated/hd/sprites"
LEGACY = ROOT / "assets/illustrated"
MANIFEST = ROOT / "docs/HD_ART_MANIFEST.json"
BATCH = "planb_batch_4_v140_sprites"
METHOD = "Real-ESRGAN x4plus -> Lanczos 2x (tools/art/upscale_sprites.py)"
# 這些圖在放大之後再重新去背(清掉舊去背留下的整格霧邊),畫本身沒有重畫。
REMATTED = {
    "bosses_avalon": "; alpha re-matted per cell, ISNet-anime x old alpha + ML foreground estimate (tools/art/clean_boss_mattes.py)",
}
# 邊境討伐頭目:由既有小怪的畫放大並調色而來(不是新畫的圖)。
DERIVED = {
    "bosses/crow_king": "; derived from foes_meadow row 1 (crow), hue remap (tools/art/build_frontier_bosses.py)",
    "bosses/moon_wolf": "; derived from foes_magic row 1 (shadow_wolf), hue remap (tools/art/build_frontier_bosses.py)",
    "bosses/jellyfish_queen": "; derived from foes_magic row 3 (jellyfish), hue remap (tools/art/build_frontier_bosses.py)",
    "bosses/azure_salamander": "; derived from foes_elements row 2 (salamander), hue remap (tools/art/build_frontier_bosses.py)",
}
# 騎士的動作圖放大後再做墨線加工(加強原有的線稿與層次,沒有重畫)。
INKED = {"motion/knight", "motion/stride_knight", "motion/vertical_knight", "motion/settle_knight",
    "motion/diagonal_golden_knight", "motion/revive_golden_knight"}
INK_NOTE = "; ink finish: line art and local contrast reinforced on the existing painting (tools/art/ink_finish.py)"
# 順暢動作圖:既有姿勢之間的中間畫格是補幀算出來的(不是新畫的圖)。值是原姿勢所在的圖。
FLOW_KEYS = {"flow_stride_": "stride_", "flow_vertical_": "vertical_", "flow_diagonal_": "diagonal_", "flow_attack_": "",
    "flow_walk_": "diagonal_"}
FLOW_METHOD = ("in-between frames by RIFE v4.6 optical-flow interpolation between the existing 2x poses "
    "(tools/art/build_motion_flow.py, tools/art/build_cast_flow.py); key cells are the existing poses, no new illustration")
# 順暢動作圖的 1 倍底圖只在關掉高清圖時才畫得到:用有損壓縮,不讓安裝包多幾 MB。
BASE_PARAMS = {
    "compress/mode": "1",
    "compress/lossy_quality": "0.9",
    "mipmaps/generate": "true",
}
PARAMS = {
    "compress/mode": "1",
    "compress/lossy_quality": "0.95",
    "mipmaps/generate": "true",
}


def legacy_of(path: Path) -> Path:
    rel = path.relative_to(HD).with_suffix("")
    for ext in (".png", ".webp"):
        candidate = LEGACY / (str(rel) + ext)
        if candidate.exists():
            return candidate
    raise FileNotFoundError(rel)


def _set_params(imp: Path, params: dict[str, str]) -> None:
    if not imp.exists():
        raise SystemExit(f"{imp} is missing: run `godot --headless --path . --import` first")
    text = imp.read_text(encoding="utf-8")
    for key, value in params.items():
        text, count = re.subn(rf"^{re.escape(key)}=.*$", f"{key}={value}", text, flags=re.M)
        if count != 1:
            raise SystemExit(f"{imp}: expected exactly one {key}")
    imp.write_text(text, encoding="utf-8")


def _flow_source(rel: str) -> str | None:
    name = rel.split("/")[-1]
    for prefix, keys in FLOW_KEYS.items():
        if name.startswith(prefix):
            return f"assets/illustrated/hd/sprites/motion/{keys}{name[len(prefix):]}.webp"
    return None


def main() -> int:
    data = json.loads(MANIFEST.read_text(encoding="utf-8"))
    for base in sorted((LEGACY / "motion").glob("flow_*.webp")):
        _set_params(Path(str(base) + ".import"), BASE_PARAMS)
    kept = [a for a in data["assets"] if a.get("batch") != BATCH]
    added = []
    for path in sorted(HD.rglob("*.webp")):
        _set_params(Path(str(path) + ".import"), PARAMS)
        legacy = legacy_of(path)
        rel = str(path.relative_to(HD).with_suffix(""))
        flow_source = _flow_source(rel)
        method = METHOD + REMATTED.get(path.stem, "") + DERIVED.get(rel, "")
        if rel in INKED:
            method += INK_NOTE
        elif rel == "motion/reactions":
            method += INK_NOTE.replace("ink finish:", "ink finish (knight row only):")
        if flow_source is not None:
            method = FLOW_METHOD
        with Image.open(path) as im, Image.open(legacy) as old:
            if im.size != (old.size[0] * 2, old.size[1] * 2):
                raise SystemExit(f"{path}: {im.size} is not exactly 2x {old.size}")
            width, height = im.size
            legacy_size = old.size
        blob = path.read_bytes()
        added.append({
            "file": str(path.relative_to(ROOT)),
            "category": "combat_sprite_sheet",
            "width": width,
            "height": height,
            "legacy_dimensions": f"{legacy_size[0]}x{legacy_size[1]}",
            "pixel_multiplier": 4.0,
            "bytes": len(blob),
            "sha256": hashlib.sha256(blob).hexdigest(),
            "batch": BATCH,
            "source": flow_source if flow_source is not None else str(legacy.relative_to(ROOT)),
            "method": method,
        })
    data["assets"] = kept + added
    data["total_assets"] = len(data["assets"])
    data["total_source_mib"] = round(sum(int(a["bytes"]) for a in data["assets"]) / 1048576.0, 2)
    data["version"] = "1.4.0"
    status = data.setdefault("batch_status", {})
    status["batch_4_v140_sprites"] = (
        f"delivered ({len(added)} combat character sheets: the existing paintings rebuilt at 2x, plus "
        "motion-flow sheets whose in-between frames are interpolated from those poses; no new illustration, "
        "see docs/validation/v140-character-fidelity/README.md and docs/validation/v140-motion-flow/README.md)"
    )
    if "batch_4_v133" in status:
        status["batch_4_v133"] = (
            "planned (newly painted character/boss sheets & storefront refresh; "
            "the 2x rebuild of the existing combat sheets shipped as batch_4_v140_sprites)"
        )
    MANIFEST.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"HD sprites: {len(added)} sheets, {sum(a['bytes'] for a in added) / 1048576.0:.2f} MiB; manifest total {data['total_assets']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
