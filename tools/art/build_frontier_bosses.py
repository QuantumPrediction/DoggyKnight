#!/usr/bin/env python3
"""由既有的小怪插畫做出「邊境討伐」四隻頭目的圖(離線工具,不隨遊戲出貨)。

這不是新畫的圖:取 assets/illustrated/foes_*.png 裡四種小怪各 4 個姿勢,
放大(Real-ESRGAN,與 upscale_sprites.py 同一套)、重新上色,排成每隻頭目一張 4 格的圖。
原圖完全不動。

  鴉王       crow_king         <- foes_meadow 第 2 列(烏鴉):靛藍羽毛改成墨綠
  月狼王     moon_wolf         <- foes_magic 第 2 列(影狼):紫色身體改成月白
  水母女皇   jellyfish_queen   <- foes_magic 第 4 列(水母):藍紫改成玫瑰色
  蒼焰蜥王   azure_salamander  <- foes_elements 第 3 列(火蜥蜴):橘紅火焰改成蒼藍

輸出(每隻一組):
  assets/illustrated/bosses/<代號>.webp               1 倍(格子 320×320,共 4 格;地面線在第 312 列)
  assets/illustrated/hd/sprites/bosses/<代號>.webp    2 倍高清版(剛好 2 倍)
並印出要貼進 ui/illustrated/art_catalog.gd 的 CAST_CUTS。

需要與用法同 upscale_sprites.py:
  PYTHONPATH=<資料夾> REALESRGAN_MODELS=<models 資料夾> python3 tools/art/build_frontier_bosses.py
之後:godot --headless --path . --import;python3 tools/art/finish_hd_sprites.py;再 import 一次。
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from upscale_sprites import upscale  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "assets/illustrated"
CATALOG = ROOT / "ui/illustrated/art_catalog.gd"
CELL = 320
GROUND = 312          # 腳底的地面線(由格子上緣起算)
QUALITY = 94


def _rgb_to_hsv(a: np.ndarray) -> np.ndarray:
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    mx = a.max(-1)
    mn = a.min(-1)
    d = mx - mn
    safe = np.where(d > 1e-6, d, 1.0)
    rc, gc, bc = (mx - r) / safe, (mx - g) / safe, (mx - b) / safe
    h = np.where(mx == r, bc - gc, np.where(mx == g, 2.0 + rc - bc, 4.0 + gc - rc))
    h = np.where(d > 1e-6, (h / 6.0) % 1.0, 0.0)
    s = np.where(mx > 1e-6, d / np.where(mx > 1e-6, mx, 1.0), 0.0)
    return np.stack([h, s, mx], -1)


def _hsv_to_rgb(a: np.ndarray) -> np.ndarray:
    h, s, v = a[..., 0], a[..., 1], a[..., 2]
    i = np.floor(h * 6.0).astype(int)
    f = h * 6.0 - i
    p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
    i = i % 6
    r = np.choose(i, [v, q, p, p, t, v])
    g = np.choose(i, [t, v, v, q, p, p])
    b = np.choose(i, [p, p, t, v, v, q])
    return np.stack([r, g, b], -1)


def _band(h: np.ndarray, centre: float, width: float, soft: float) -> np.ndarray:
    """色相落在 centre ± width 以內是 1,往外 soft 的範圍內漸漸降到 0。"""
    d = np.abs(h - centre)
    d = np.minimum(d, 1.0 - d)
    return np.clip((width + soft - d) / soft, 0.0, 1.0)


def crow_king(hsv: np.ndarray) -> np.ndarray:
    h, s, v = hsv[..., 0], hsv[..., 1], hsv[..., 2]
    feathers = _band(h, 0.68, 0.10, 0.06)
    hsv[..., 0] = (h - feathers * 0.21) % 1.0
    hsv[..., 1] = np.clip(s * (1.0 + feathers * 0.10) + feathers * 0.08 * v, 0, 1)
    hsv[..., 2] = v * (1.0 - feathers * 0.06)
    return hsv


def moon_wolf(hsv: np.ndarray) -> np.ndarray:
    h, s, v = hsv[..., 0], hsv[..., 1], hsv[..., 2]
    body = _band(h, 0.70, 0.08, 0.06)
    hsv[..., 0] = (h - body * 0.10) % 1.0
    hsv[..., 1] = s * (1.0 - body * 0.70)
    hsv[..., 2] = np.clip(v + body * (0.28 + 0.40 * (1.0 - v)), 0, 1)
    return hsv


def jellyfish_queen(hsv: np.ndarray) -> np.ndarray:
    h, s = hsv[..., 0], hsv[..., 1]
    glow = _band(h, 0.70, 0.16, 0.08)
    hsv[..., 0] = (h + glow * 0.22) % 1.0
    hsv[..., 1] = np.clip(s * (1.0 + glow * 0.05), 0, 1)
    return hsv


def azure_salamander(hsv: np.ndarray) -> np.ndarray:
    h = hsv[..., 0]
    fire = _band(h, 0.06, 0.12, 0.06)
    hsv[..., 0] = (h + fire * 0.52) % 1.0
    return hsv


BOSSES = [
    ("crow_king", "foes_meadow", 1, crow_king),
    ("moon_wolf", "foes_magic", 1, moon_wolf),
    ("jellyfish_queen", "foes_magic", 3, jellyfish_queen),
    ("azure_salamander", "foes_elements", 2, azure_salamander),
]


def cuts_of(sheet: str) -> list[list[int]]:
    text = CATALOG.read_text(encoding="utf-8")
    block = re.search(r'"%s": \[\n(.*?)\n\t\],' % re.escape(sheet), text, re.S)
    if block is None:
        raise SystemExit(f"CAST_CUTS for {sheet} not found")
    return [[int(n) for n in m.split(",")] for m in re.findall(r"\[([-\d, ]+)\]", block.group(1))]


def recolour(image: Image.Image, recipe) -> Image.Image:
    rgba = np.asarray(image).astype(np.float32) / 255.0
    rgb = _hsv_to_rgb(np.clip(recipe(_rgb_to_hsv(rgba[..., :3])), 0.0, 1.0))
    out = np.concatenate([np.clip(rgb, 0.0, 1.0), rgba[..., 3:]], -1)
    return Image.fromarray((out * 255.0 + 0.5).astype(np.uint8), "RGBA")


def main() -> int:
    lines = []
    for code, sheet, row, recipe in BOSSES:
        source = Image.open(ART / f"{sheet}.png").convert("RGBA")
        grid_w, grid_h = source.size[0] / 4.0, source.size[1] / 4.0
        cuts = cuts_of(sheet)[row * 4:row * 4 + 4]
        # 每個姿勢相對於原格子「中線、腳底」的位置;四個姿勢共用同一條地面線(最低的腳底)。
        centre = [x + w / 2.0 - (column + 0.5) * grid_w for column, (x, _y, w, _h, _s) in enumerate(cuts)]
        ground = max(y + h for _x, y, _w, h, _s in cuts)
        gap = (CELL * 4 - sum(w for _x, _y, w, _h, _s in cuts)) // 5
        if gap < 6:
            raise SystemExit(f"{code}: the four poses do not fit in {CELL * 4} px")
        sharp = Image.new("RGBA", (CELL * 8, CELL * 2), (0, 0, 0, 0))
        placed = []
        cursor = gap
        for column, (x, y, w, h, _shift) in enumerate(cuts):
            pose = recolour(upscale(source.crop((x, y, x + w, y + h))), recipe)
            # 圖在整張圖裡由左到右緊排(寬的出招姿勢會超出自己那一格);
            # 第 5 個數字是水平位移,讓遊戲把它畫回「以格子中線為身體中線」的位置。
            ny = GROUND - (ground - y)
            if ny < 1:
                raise SystemExit(f"{code} pose {column} is too tall: {h}")
            wanted = round(CELL / 2.0 + centre[column] - w / 2.0)       # 相對於格子左邊(扣掉 1 px 內縮)
            shift = cursor - (column * CELL + 1) - wanted
            sharp.alpha_composite(pose, (cursor * 2, ny * 2))
            # 切割框四邊各多留 1 px 透明,縮小後的柔邊才不會貼在框邊上。
            placed.append([cursor - 1, ny - 1, w + 2, h + 2, shift])
            print(f"{code} pose {column}: {w}x{h} at {cursor},{ny} shift {shift}", flush=True)
            cursor += w + gap
        plain = sharp.resize((CELL * 4, CELL), Image.LANCZOS)
        (ART / "bosses").mkdir(parents=True, exist_ok=True)
        (ART / "hd/sprites/bosses").mkdir(parents=True, exist_ok=True)
        plain.save(ART / "bosses" / f"{code}.webp", "WEBP", quality=QUALITY, method=6, exact=True)
        sharp.save(ART / "hd/sprites/bosses" / f"{code}.webp", "WEBP", quality=QUALITY, method=6, exact=True)
        lines.append('\t"bosses/%s": [%s],' % (code, ", ".join(str(c) for c in placed)))
    print("\nCAST_CUTS:\n" + "\n".join(lines))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
