#!/usr/bin/env python3
"""同伴、小怪、尊爵角色的順暢跑步圖:在既有的兩個跑步姿勢之間補上中間畫格。

沒有重畫:做法與 tools/art/build_motion_flow.py 相同(RIFE 光流補幀,顏色與去背遮罩分開補)。
這些角色原本只有兩個跑步姿勢,所以每個角色產生一列四格:姿勢一、補間、補間、姿勢二;
遊戲端來回播放(一、補、補、二、補、補)。

每一格都把原本大小不一的切割圖放回同一張對位好的畫布(原格子置中,四周留邊),
所以四格可以直接畫在同一個位置,腳底不會跳。

產生的圖(只有 1 倍:來源圖本身就是 1 倍,不放進高清圖資料夾):
  motion/flow_party_sheet     4×4 格(每格 384):鬥牛犬、蘭斯洛特、崔斯坦、高文
  motion/flow_foes_meadow     4×4 格:稻草人、烏鴉、空殼盔甲、石像鬼
  motion/flow_foes_magic      4×4 格:魔法書、影狼、狐火、水母
  motion/flow_foes_elements   4×4 格:寄居蟹、雪人、火蜥蜴、影子騎士
  motion/flow_extra_cast      4×1 格(每格 512):稻草人弓兵
  motion/flow_run_<尊爵角色>  4×3 格(每格 384):側面、正面、背面跑步
  motion/flow_walk_<走位角色> 4×2 格(每格 256×192;高清版 512×384):斜向走位,正面一列、背面一列

用法(在 repo 根目錄;環境需求同 build_motion_flow.py):
  RIFE_DIR=/path/to/rife-ncnn-vulkan-20221029-ubuntu python3 tools/art/build_cast_flow.py [名稱開頭...]
之後執行 `godot --headless --path . --import`、`python3 tools/art/finish_hd_sprites.py`,再匯入一次。
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image

import build_motion_flow as flow

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "assets/illustrated"
CATALOG = ROOT / "ui/illustrated/art_catalog.gd"
QUALITY = 94
# [圖集, 橫列數, 畫布邊長]
SHEETS = [("party_sheet", 4, 384), ("foes_meadow", 4, 384), ("foes_magic", 4, 384), ("foes_elements", 4, 384),
    ("extra_cast", 1, 512)]
SHEET_ROWS = {"extra_cast": 2}
PREMIUM = ["shield_warden", "storm_weaver", "dawn_knight"]
# 尊爵角色圖(4×4)裡三個方向的兩個跑步姿勢。
PREMIUM_RUNS = [(1, 2), (9, 10), (13, 14)]
PREMIUM_CANVAS = 384
WALKERS = ["bulldog", "scarecrow", "scarecrow_archer"]
# 補出來不夠乾淨的地方改用較近的那張原姿勢。值是橫列。
HOLD: dict[str, set[int]] = {
    "flow_run_dawn_knight": {2},   # 背面兩個姿勢是左右對調的(手臂換邊),光流對不上
    "flow_walk_scarecrow_archer": {0},   # 正面走位兩步的腿前後對調,補出來會糊成一團
}
# 上半身在兩個姿勢之間換了道具(弓出現/消失):上半身用較近的原姿勢,只有腿用補出來的畫格。值是 {橫列: 腰線高度}。
BODY_FROM_KEY: dict[str, dict[int, int]] = {"flow_extra_cast": {0: 318}}


def cuts(sheet: str) -> list[list[int]]:
    source = CATALOG.read_text(encoding="utf-8")
    found = re.search(r'"%s": \[\n(.*?)\n\t\],' % re.escape(sheet), source, re.S)
    if found is None:
        raise SystemExit(f"CAST_CUTS has no {sheet}")
    return [[int(value) for value in entry.split(",")] for entry in re.findall(r"\[([-\d, ]+)\]", found.group(1))]


def soles(character: str) -> list[float]:
    text = (ROOT / f"data/player/characters/{character}.tres").read_text(encoding="utf-8")
    found = re.search(r"motion_soles = Array\[float\]\(\[(.*?)\]\)", text)
    if found is None:
        raise SystemExit(f"{character}: motion_soles missing")
    return [float(value) for value in found.group(1).split(",")]


def registered(sheet: Image.Image, cut: list[int], column: int, row: int, columns: int, rows: int, side: int) -> Image.Image:
    """把一張切割圖放回它在格子裡的位置(與遊戲的 registration 相同),格子置中在 side×side 的畫布上。"""
    grid_w, grid_h = sheet.size[0] / columns, sheet.size[1] / rows
    x, y, width, height, shift = cut
    canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    left = int(round(x - shift - column * grid_w)) + (side - int(round(grid_w))) // 2
    top = int(round(y - row * grid_h)) + (side - int(round(grid_h))) // 2
    canvas.alpha_composite(sheet.crop((x, y, x + width, y + height)), (left, top))
    return canvas


def _premultiplied(image: Image.Image) -> np.ndarray:
    rgba = np.asarray(image).astype(np.float32)
    return np.dstack([rgba[..., :3] * rgba[..., 3:4] / 255, rgba[..., 3]])


def split(upper: Image.Image, lower: Image.Image, hip: int) -> Image.Image:
    """腰線以上用 upper,以下用 lower;交界用一小段漸層接起來。"""
    band = 10.0
    rows = np.arange(upper.size[1], dtype=np.float32)[:, None, None]
    mask = np.clip((rows - (hip - band)) / (2 * band), 0, 1)
    mixed = _premultiplied(upper) * (1 - mask) + _premultiplied(lower) * mask
    alpha = np.maximum(mixed[..., 3:4], 1e-3) / 255
    return Image.fromarray(np.clip(np.dstack([mixed[..., :3] / alpha, mixed[..., 3]]) + 0.5, 0, 255).astype(np.uint8), "RGBA")


def quartet(name: str, row: int, first: Image.Image, second: Image.Image) -> list[Image.Image]:
    if row in HOLD.get(name, set()):
        return [first, first.copy(), second.copy(), second]
    early, late = flow.tween(first, second, 1 / 3), flow.tween(first, second, 2 / 3)
    hip = BODY_FROM_KEY.get(name, {}).get(row, -1)
    if hip >= 0:
        early, late = split(first, early, hip), split(second, late, hip)
    return [first, early, late, second]


def save(name: str, frames: list[Image.Image], columns: int, folder: Path = ART / "motion") -> Image.Image:
    width, height = frames[0].size
    rows = (len(frames) + columns - 1) // columns
    sheet = Image.new("RGBA", (width * columns, height * rows), (0, 0, 0, 0))
    for index, frame in enumerate(frames):
        sheet.paste(frame, ((index % columns) * width, (index // columns) * height))
    sheet.save(folder / (name + ".webp"), "WEBP", quality=QUALITY, method=6, exact=False)
    print(f"{name}: {len(frames)} cells", flush=True)
    return sheet


def cast(sheet_id: str, rows: int, side: int) -> None:
    name = "flow_" + sheet_id
    sheet = Image.open(ART / (sheet_id + ".png")).convert("RGBA")
    sheet_rows = SHEET_ROWS.get(sheet_id, rows)
    boxes = cuts(sheet_id)
    frames: list[Image.Image] = []
    for row in range(rows):
        first = registered(sheet, boxes[row * 4 + 1], 1, row, 4, sheet_rows, side)
        second = registered(sheet, boxes[row * 4 + 2], 2, row, 4, sheet_rows, side)
        frames += quartet(name, row, first, second)
    save(name, frames, 4)


def premium(character: str) -> None:
    name = "flow_run_" + character
    sheet = Image.open(ART / f"characters/{character}_motion.webp").convert("RGBA")
    grid = sheet.size[0] / 4
    baseline = soles(character)
    frames: list[Image.Image] = []
    for row, (one, two) in enumerate(PREMIUM_RUNS):
        poses: list[Image.Image] = []
        for pose in (one, two):
            box = [int(round((pose % 4) * grid)) + 1, int(round((pose // 4) * grid)) + 1, int(round(grid)) - 2, int(round(grid)) - 2, 0]
            canvas = registered(sheet, box, pose % 4, pose // 4, 4, 4, PREMIUM_CANVAS)
            # 遊戲把每個姿勢的腳底對到同一條線:第二個姿勢先移到第一個姿勢的腳底高度,四格就能共用同一個位置。
            lift = int(round((baseline[one] - baseline[pose]) * grid))
            moved = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
            moved.alpha_composite(canvas, (0, lift)) if lift >= 0 else moved.alpha_composite(canvas.crop((0, -lift, canvas.size[0], canvas.size[1])), (0, 0))
            poses.append(moved)
        frames += quartet(name, row, poses[0], poses[1])
    save(name, frames, 4)


def walker(code: str) -> None:
    name = "flow_walk_" + code
    keys = flow.cells("diagonal_" + code, 4, 1)
    frames: list[Image.Image] = []
    for view in range(2):
        frames += quartet(name, view, keys[view * 2], keys[view * 2 + 1])
    sharp = save(name, frames, 4, flow.HD)
    flow._halve(sharp).save(flow.BASE / (name + ".webp"), "WEBP", quality=QUALITY, method=6, exact=False)


def main(argv: list[str]) -> int:
    jobs: list[tuple[str, object, tuple]] = [("flow_" + sheet, cast, (sheet, rows, side)) for sheet, rows, side in SHEETS]
    jobs += [("flow_run_" + character, premium, (character,)) for character in PREMIUM]
    jobs += [("flow_walk_" + code, walker, (code,)) for code in WALKERS]
    for name, build, args in jobs:
        if argv and not any(name.startswith(prefix) for prefix in argv):
            continue
        build(*args)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
