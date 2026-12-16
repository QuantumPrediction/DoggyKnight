#!/usr/bin/env python3
"""第二部對白頭像:由四位舊王既有的高清戰鬥圖裁切、縮成 48×48(和 assets/portraits 其他頭像同尺寸)。

沒有新畫的圖:每個表情是同一個裁切,只換背景色調與一個小記號(生氣的眉線、驚訝的亮點、開心的星光)。
用法:python3 tools/art/build_story_portraits.py [speaker…]   然後 godot --headless --path . --import
"""
from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "assets/illustrated/hd/sprites/bosses"
OUT = ROOT / "assets/portraits"
SIZE = 48

# speaker -> (圖檔, 高清圖上的正方形裁切 x, y, 邊長, 眼睛在 48×48 上的位置)
CROPS = {
    "crow_king": ("crow_king.webp", 318, 150, 300, (27, 13)),
    "moon_wolf": ("moon_wolf.webp", 330, 170, 240, (30, 23)),
    "jellyfish_queen": ("jellyfish_queen.webp", 140, 80, 350, (24, 15)),
    "azure_salamander": ("azure_salamander.webp", 345, 315, 255, (32, 23)),
}
# 表情 -> (背景上色, 背景下色, 整體色調 RGB 倍率)
MOODS = {
    "normal": ((34, 44, 78), (112, 70, 112), (1.0, 1.0, 1.0)),
    "angry": ((74, 26, 44), (176, 72, 58), (1.08, 0.94, 0.92)),
    "surprised": ((44, 72, 120), (150, 142, 190), (1.04, 1.04, 1.08)),
    "happy": ((70, 58, 92), (232, 168, 92), (1.06, 1.03, 0.96)),
    "sleepy": ((26, 34, 66), (70, 74, 124), (0.92, 0.94, 1.04)),
}
EXPRESSIONS = {
    "crow_king": ["normal", "angry", "surprised", "happy"],
    "moon_wolf": ["normal", "angry", "happy"],
    "jellyfish_queen": ["normal", "angry", "sleepy"],
    "azure_salamander": ["normal", "surprised", "happy"],
}


def palette() -> list[tuple[int, int, int]]:
    """全遊戲的像素調色盤(assets/palette.png,每 8 像素一格);頭像只能用這些顏色。"""
    img = Image.open(ROOT / "assets/palette.png").convert("RGB")
    seen: list[tuple[int, int, int]] = []
    for x in range(0, img.width, 8):
        colour = img.getpixel((x, 0))
        if colour not in seen:
            seen.append(colour)
    return seen


def to_palette(img: Image.Image, colours: list[tuple[int, int, int]]) -> Image.Image:
    """每個像素換成調色盤上最接近的顏色(按人眼對紅綠藍的敏感度加權),不抖色。"""
    out = img.convert("RGB")
    px = out.load()
    cache: dict[tuple[int, int, int], tuple[int, int, int]] = {}
    for y in range(out.height):
        for x in range(out.width):
            c = px[x, y]
            if c not in cache:
                cache[c] = min(colours, key=lambda k: 3 * (k[0] - c[0]) ** 2 + 4 * (k[1] - c[1]) ** 2
                        + 2 * (k[2] - c[2]) ** 2)
            px[x, y] = cache[c]
    return out


def backdrop(top: tuple, bottom: tuple) -> Image.Image:
    img = Image.new("RGBA", (SIZE, SIZE))
    px = img.load()
    for y in range(SIZE):
        band = (y * 6) // SIZE / 5.0          # 六條色帶,像其他頭像的像素漸層
        colour = tuple(round(top[i] + (bottom[i] - top[i]) * band) for i in range(3))
        for x in range(SIZE):
            checker = 6 if (x + y) % 2 == 0 and (y * 6) % SIZE >= SIZE - 12 else 0
            px[x, y] = tuple(min(255, c + checker) for c in colour) + (255,)
    return img


def mark(img: Image.Image, mood: str, eye: tuple) -> None:
    draw = ImageDraw.Draw(img)
    ex, ey = eye
    if mood == "angry":
        draw.line([(ex - 5, ey - 5), (ex + 2, ey - 2)], fill=(40, 18, 24, 255), width=2)
        draw.point([(ex, ey)], fill=(255, 110, 70, 255))
    elif mood == "surprised":
        draw.point([(ex - 1, ey - 1), (ex, ey - 1)], fill=(255, 255, 240, 255))
        draw.line([(42, 4), (42, 9)], fill=(255, 244, 170, 255), width=2)
        draw.point([(42, 12), (43, 12)], fill=(255, 244, 170, 255))
    elif mood == "happy":
        for cx, cy in ((7, 8), (41, 6)):
            draw.line([(cx - 2, cy), (cx + 2, cy)], fill=(255, 240, 170, 255))
            draw.line([(cx, cy - 2), (cx, cy + 2)], fill=(255, 240, 170, 255))
    elif mood == "sleepy":
        draw.line([(ex - 3, ey), (ex + 2, ey)], fill=(30, 30, 60, 255), width=2)


def build(speaker: str) -> None:
    name, x, y, side, eye = CROPS[speaker]
    if side <= 0:
        raise SystemExit(f"{speaker}: 還沒有標定裁切")
    sheet = Image.open(SRC / name).convert("RGBA")
    crop = sheet.crop((x, y, x + side, y + side)).resize((SIZE, SIZE), Image.LANCZOS)
    alpha = crop.getchannel("A").point(lambda a: 255 if a >= 110 else 0)   # 硬邊,配合像素頭像
    colours = palette()
    out_dir = OUT / speaker
    out_dir.mkdir(parents=True, exist_ok=True)
    for mood in EXPRESSIONS[speaker]:
        top, bottom, tint = MOODS[mood]
        figure = crop.copy()
        r, g, b, _ = figure.split()
        r, g, b = (ch.point(lambda v, k=k: min(255, round(v * k))) for ch, k in zip((r, g, b), tint))
        figure = Image.merge("RGBA", (r, g, b, alpha))
        img = backdrop(top, bottom)
        img.alpha_composite(figure)
        mark(img, mood, eye)
        img = to_palette(img, colours)
        img.save(out_dir / f"{mood}.png", optimize=True)
        print(f"  {out_dir.relative_to(ROOT)}/{mood}.png")


if __name__ == "__main__":
    for who in (sys.argv[1:] or ["crow_king"]):
        build(who)
