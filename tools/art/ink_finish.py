#!/usr/bin/env python3
"""墨線加工:把放大後偏軟的騎士動作圖補上線稿與層次,讓跑步、出招的畫格接近站立圖的細緻度。

沒有重畫:只在既有的高清圖上加強原本就有的輪廓線與明暗(差分高斯取線、亮度的局部對比、
沿著去背輪廓的一圈墨線)。法師與弓箭手的動作圖本來就有線稿,不處理。

用法(在 repo 根目錄):
  python3 tools/art/ink_finish.py            # 處理 SHEETS 內所有圖
  之後照 tools/art/finish_hd_sprites.py 的說明更新匯入設定與 docs/HD_ART_MANIFEST.json。

同一張圖只能加工一次。腳本會看 HD_ART_MANIFEST.json 的 method 欄位,已經記為 ink finish 的圖
會跳過;若用 upscale_sprites.py 重新產生了未加工的圖,加 --force 再跑一次。
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
HD = ROOT / "assets/illustrated/hd/sprites"
MANIFEST = ROOT / "docs/HD_ART_MANIFEST.json"
QUALITY = 94
MARK = "ink finish"
LINE = 0.6
CLARITY = 0.4
RIM = 0.6
INK = np.array([58, 38, 30], np.float32)
# 值是要處理的列範圍(起, 止, 總列數);None 代表整張。reactions 一列是一個職業,只處理騎士那一列。
SHEETS: dict[str, tuple[int, int, int] | None] = {
    "motion/knight": None,
    "motion/stride_knight": None,
    "motion/vertical_knight": None,
    "motion/settle_knight": None,
    "motion/diagonal_golden_knight": None,
    "motion/revive_golden_knight": None,
    "motion/reactions": (0, 1, 3),
}


def _blur(arr: np.ndarray, radius: float) -> np.ndarray:
    return np.asarray(Image.fromarray(arr).filter(ImageFilter.GaussianBlur(radius))).astype(np.float32)


def ink_finish(image: Image.Image, line: float = LINE, clarity: float = CLARITY, rim: float = RIM) -> Image.Image:
    rgba = np.asarray(image.convert("RGBA")).astype(np.float32)
    rgb, alpha = rgba[..., :3], rgba[..., 3] / 255.0
    lum = rgb @ np.array([0.299, 0.587, 0.114], np.float32)
    lum8 = lum.astype(np.uint8)
    # 層次:只調亮度的中半徑對比,顏色不變。
    out = np.clip(rgb * (1.0 + clarity * (lum - _blur(lum8, 6.0)) / 255.0 * 2.2)[..., None], 0, 255)
    out = np.clip(out + 0.6 * (rgb - _blur(rgb.astype(np.uint8), 1.0)), 0, 255)
    # 線稿:差分高斯較暗的一側,以暖色墨色相乘。
    dog = _blur(lum8, 1.1) - _blur(lum8, 2.6)
    k = (line * np.clip((-dog - 2.0) / 14.0, 0, 1) ** 0.8)[..., None]
    out = out * (1 - k) + (out * INK / 255.0) * k
    # 輪廓:沿著去背邊緣的一圈墨線。
    a8 = (alpha * 255).astype(np.uint8)
    contour = (np.clip((alpha - _blur(a8, 1.6) / 255.0) * 3.2, 0, 1) * rim)[..., None]
    out = out * (1 - contour) + (out * INK / 255.0 * 0.9) * contour
    return Image.fromarray(np.clip(np.dstack([out, rgba[..., 3]]) + 0.5, 0, 255).astype(np.uint8), "RGBA")


def main(argv: list[str]) -> int:
    force = "--force" in argv
    listed = {a["file"]: a for a in json.loads(MANIFEST.read_text(encoding="utf-8"))["assets"]}
    for name, rows in SHEETS.items():
        path = HD / (name + ".webp")
        entry = listed.get(str(path.relative_to(ROOT)), {})
        if MARK in str(entry.get("method", "")) and not force:
            print(f"skip {name}: already finished")
            continue
        sheet = Image.open(path).convert("RGBA")
        box = (0, 0, *sheet.size)
        if rows is not None:
            height = sheet.size[1] // rows[2]
            box = (0, rows[0] * height, sheet.size[0], rows[1] * height)
        sheet.paste(ink_finish(sheet.crop(box)), box[:2])
        sheet.save(path, "WEBP", quality=QUALITY, method=6, exact=False)
        print(f"inked {name}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
