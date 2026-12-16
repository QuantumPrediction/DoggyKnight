#!/usr/bin/env python3
"""大招特寫用的角色畫:把職業圖鑑的畫(assets/illustrated/class_codex/*.webp)重建成 2 倍高清版。

輸出到 assets/illustrated/hd/cutins/<代號>.webp(WebP Q94),原圖完全不動。
做法與戰鬥角色圖相同:Real-ESRGAN(x4plus)放大 4 倍再縮成 2 倍。畫沒有重畫。
需要的工具與環境變數見 tools/art/upscale_sprites.py 開頭。

用法:
  PYTHONPATH=<資料夾> REALESRGAN_MODELS=<models 資料夾> python3 tools/art/build_ultimate_cutins.py [代號 ...]
之後執行 godot --headless --path . --import,再執行本腳本加 --finish(設定匯入參數並記進高清清單),
最後再匯入一次。
"""
from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "assets/illustrated/class_codex"
OUT = ROOT / "assets/illustrated/hd/cutins"
MANIFEST = ROOT / "docs/HD_ART_MANIFEST.json"
BATCH = "planb_batch_5_v140_cutins"
FACTOR = 2


def build(name: str) -> None:
    import upscale_sprites as up

    image = Image.open(SRC / f"{name}.webp").convert("RGB")
    rgb = np.asarray(image).astype(np.float32) / 255.0
    big = up._run(rgb, np.ones(rgb.shape[:2], np.float32))
    out = Image.fromarray((big * 255.0 + 0.5).astype(np.uint8), "RGB").resize(
        (image.width * FACTOR, image.height * FACTOR), Image.LANCZOS)
    OUT.mkdir(parents=True, exist_ok=True)
    out.save(OUT / f"{name}.webp", quality=up.QUALITY, method=6)
    print(name, image.size, "->", out.size, flush=True)


def finish() -> None:
    import finish_hd_sprites as fin

    data = json.loads(MANIFEST.read_text(encoding="utf-8"))
    kept = [a for a in data["assets"] if a.get("batch") != BATCH]
    added = []
    for path in sorted(OUT.glob("*.webp")):
        fin._set_params(Path(str(path) + ".import"), fin.PARAMS)
        legacy = SRC / path.name
        with Image.open(path) as im, Image.open(legacy) as old:
            if im.size != (old.size[0] * FACTOR, old.size[1] * FACTOR):
                raise SystemExit(f"{path}: {im.size} is not exactly 2x {old.size}")
            size, legacy_size = im.size, old.size
        blob = path.read_bytes()
        added.append({
            "file": str(path.relative_to(ROOT)),
            "category": "ultimate_cut_in",
            "width": size[0],
            "height": size[1],
            "legacy_dimensions": f"{legacy_size[0]}x{legacy_size[1]}",
            "pixel_multiplier": 4.0,
            "bytes": len(blob),
            "sha256": hashlib.sha256(blob).hexdigest(),
            "batch": BATCH,
            "source": str(legacy.relative_to(ROOT)),
            "method": "Real-ESRGAN x4plus -> Lanczos 2x (tools/art/build_ultimate_cutins.py); the existing painting, not repainted",
        })
    data["assets"] = kept + added
    data["total_assets"] = len(data["assets"])
    data["total_source_mib"] = round(sum(int(a["bytes"]) for a in data["assets"]) / 1048576.0, 2)
    data.setdefault("batch_status", {})["batch_5_v140_cutins"] = (
        f"delivered ({len(added)} class-codex paintings rebuilt at 2x for the ultimate cut-in band; no new illustration, "
        "see docs/validation/v140-ultimate-cinema/README.md)"
    )
    MANIFEST.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"cut-ins: {len(added)} paintings, {sum(a['bytes'] for a in added) / 1048576.0:.2f} MiB; manifest total {data['total_assets']}")


if __name__ == "__main__":
    if "--finish" in sys.argv:
        finish()
    else:
        for name in sys.argv[1:] or sorted(p.stem for p in SRC.glob("*.webp")):
            build(name)
