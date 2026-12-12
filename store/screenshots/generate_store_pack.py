#!/usr/bin/env python3
"""Automated Global Storefront Promo Pack Generator (1080x1920, zh_TW / en / ja).

Generates 5 store-ready 1080x1920 RGB opaque App Store & Google Play showcase cards
per locale (15 total) under `store/screenshots/generated/{zh_TW,en,ja}/`.

Auto-wires ChatGPT's ART_ORDER_02 portrait frame (`assets/illustrated/store/promo_frame_portrait.webp`)
when present, and otherwise renders a bespoke dark-emerald & brushed-gold medieval storybook frame.
Strictly enforces zero missing font glyphs (0 Tofu) and 100% opaque RGB output.
"""

from __future__ import annotations

import argparse
import tempfile
from pathlib import Path
from typing import Dict, List, Tuple

from fontTools.ttLib import TTCollection, TTFont
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
OUT_ROOT = ROOT / "store/screenshots/generated"
ART_ORDER_FRAME = ROOT / "assets/illustrated/store/promo_frame_portrait.webp"

CANVAS_W = 1080
CANVAS_H = 1920

NOTO_DIR = Path("/usr/share/fonts/opentype/noto")
BUNDLED_SERIF = ROOT / "assets/fonts/StorySerif.otf"
BUNDLED_SANS = ROOT / "assets/fonts/StorySans.otf"

# Noto CJK TTC face indices: 0=JP, 1=KR, 2=SC, 3=TC, 4=HK
LOCALE_TTC_INDEX = {"ja": 0, "zh_TW": 3, "en": 3}

CARDS = {
    "zh_TW": [
        {
            "file": "01_combat_action.png",
            "src": "knight.png",
            "tag": "金毛騎士",
            "title": "等牠們靠近，一劍掃開",
            "sub": "拖動走位，放手揮劍"
        },
        {
            "file": "02_six_heroes_wardrobe.png",
            "src": "mage.png",
            "tag": "法師",
            "title": "穿過包圍，回身施法",
            "sub": "引開前排，留出施法的空間"
        },
        {
            "file": "03_roguelite_tricks.png",
            "src": "archer.png",
            "tag": "弓手",
            "title": "拉開距離，瞄準後排",
            "sub": "閃過追兵，停步放箭"
        },
        {
            "file": "04_armory_forge.png",
            "src": "card1.png",
            "tag": "第一招",
            "title": "連雷、彗星還是迴風？",
            "sub": "每三擊，讓新招加入戰局"
        },
        {
            "file": "05_knights_pass_camp.png",
            "src": "card2.png",
            "tag": "第二招",
            "title": "敵人追上來了！",
            "sub": "吠叫震敵、翻滾閃避，或撲向最近的對手"
        }
    ],
    "en": [
        {
            "file": "01_combat_action.png",
            "src": "knight.png",
            "tag": "Knight",
            "title": "One swing, a whole crowd",
            "sub": "Drag to move. Lift your finger to swing."
        },
        {
            "file": "02_six_heroes_wardrobe.png",
            "src": "mage.png",
            "tag": "Mage",
            "title": "Slip through the line",
            "sub": "Draw the pack away and make room to cast."
        },
        {
            "file": "03_roguelite_tricks.png",
            "src": "archer.png",
            "tag": "Archer",
            "title": "Keep a step ahead",
            "sub": "Dodge the chase. Stop to fire."
        },
        {
            "file": "04_armory_forge.png",
            "src": "card1.png",
            "tag": "First trick",
            "title": "Lightning, stars or wind?",
            "sub": "Your third hit unleashes a new trick."
        },
        {
            "file": "05_knights_pass_camp.png",
            "src": "card2.png",
            "tag": "Second trick",
            "title": "Surrounded?",
            "sub": "Bark to stun, roll to dodge or pounce on a foe."
        }
    ],
    "ja": [
        {
            "file": "01_combat_action.png",
            "src": "knight.png",
            "tag": "騎士",
            "title": "引きつけて、一気になぎ払え",
            "sub": "指を動かして移動、離して攻撃"
        },
        {
            "file": "02_six_heroes_wardrobe.png",
            "src": "mage.png",
            "tag": "魔法使い",
            "title": "包囲を抜けて魔法を放て",
            "sub": "敵を誘い出し、魔法を放つ隙を作ろう"
        },
        {
            "file": "03_roguelite_tricks.png",
            "src": "archer.png",
            "tag": "弓使い",
            "title": "間合いを取って狙い撃ち",
            "sub": "追手をかわし、立ち止まって矢を放とう"
        },
        {
            "file": "04_armory_forge.png",
            "src": "card1.png",
            "tag": "一つ目の技",
            "title": "雷、彗星、それとも風？",
            "sub": "攻撃のたびに近づく、三撃目の大技"
        },
        {
            "file": "05_knights_pass_camp.png",
            "src": "card2.png",
            "tag": "二つ目の技",
            "title": "追いつかれたら？",
            "sub": "ほえてひるませるか、転がるか、飛びかかるか"
        }
    ]
}


def resolve_font(locale: str, serif: bool, bold: bool) -> Tuple[Path, int]:
    idx = LOCALE_TTC_INDEX.get(locale, 3)
    if serif:
        cand = NOTO_DIR / ("NotoSerifCJK-Bold.ttc" if bold else "NotoSerifCJK-Regular.ttc")
        if cand.exists():
            return cand, idx
        return BUNDLED_SERIF, 0
    cand = NOTO_DIR / ("NotoSansCJK-Bold.ttc" if bold else "NotoSansCJK-Regular.ttc")
    if cand.exists():
        return cand, idx
    return BUNDLED_SANS, 0


def verify_glyphs(font_path: Path, face_index: int, text: str) -> None:
    if font_path.suffix.lower() == ".ttc":
        ttc = TTCollection(font_path)
        cmap = set(ttc.fonts[face_index].getBestCmap())
    else:
        with TTFont(font_path) as tt:
            cmap = set(tt.getBestCmap())
    missing = [ch for ch in text if not ch.isspace() and ord(ch) not in cmap]
    if missing:
        raise RuntimeError(f"Font {font_path.name}[{face_index}] missing glyphs {missing} for: {text}")


def load_fitted_font(
    font_path: Path, face_index: int, text: str, max_px: int, start_size: int, min_size: int = 24
) -> ImageFont.FreeTypeFont:
    verify_glyphs(font_path, face_index, text)
    probe = ImageDraw.Draw(Image.new("RGB", (10, 10)))
    for size in range(start_size, min_size - 1, -2):
        font = ImageFont.truetype(str(font_path), size=size, index=face_index)
        bbox = probe.textbbox((0, 0), text, font=font)
        if (bbox[2] - bbox[0]) <= max_px:
            return font
    return ImageFont.truetype(str(font_path), size=min_size, index=face_index)


def draw_storybook_background(draw_border: bool = True) -> Image.Image:
    """Rich dark-emerald & antique-gold medieval storybook portrait backdrop (1080x1920)."""
    base = Image.new("RGB", (CANVAS_W, CANVAS_H), (13, 35, 37))
    draw = ImageDraw.Draw(base)
    # Smooth vertical emerald gradient
    for y in range(CANVAS_H):
        t = y / float(CANVAS_H - 1)
        r = int(12 + 12 * (1.0 - abs(t - 0.35)))
        g = int(32 + 26 * (1.0 - abs(t - 0.32)))
        b = int(34 + 22 * (1.0 - abs(t - 0.38)))
        draw.line([(0, y), (CANVAS_W, y)], fill=(r, g, b))

    # Subtle warm radial halo behind top header
    halo = Image.new("RGBA", (CANVAS_W, CANVAS_H), (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    hd.ellipse((140, -140, CANVAS_W - 140, 520), fill=(242, 201, 114, 42))
    hd.ellipse((120, 1520, CANVAS_W - 120, 2100), fill=(214, 168, 86, 28))
    halo = halo.filter(ImageFilter.GaussianBlur(radius=90))
    base = Image.alpha_composite(base.convert("RGBA"), halo).convert("RGB")
    if draw_border:
        draw = ImageDraw.Draw(base)
        # Outer double gilded storybook border (fallback when custom art frame is absent)
        draw.rounded_rectangle((22, 22, CANVAS_W - 22, CANVAS_H - 22), radius=34, outline=(228, 186, 102), width=5)
        draw.rounded_rectangle((36, 36, CANVAS_W - 36, CANVAS_H - 36), radius=26, outline=(136, 118, 76), width=2)
        # Corner gold rivets
        for cx, cy in [(56, 56), (CANVAS_W - 56, 56), (56, CANVAS_H - 56), (CANVAS_W - 56, CANVAS_H - 56)]:
            draw.ellipse((cx - 10, cy - 10, cx + 10, cy + 10), fill=(240, 200, 112), outline=(88, 64, 28), width=2)
    return base


def draw_centered_text(
    draw: ImageDraw.ImageDraw,
    center_x: int,
    y: int,
    text: str,
    font: ImageFont.FreeTypeFont,
    fill: Tuple[int, int, int],
    stroke_fill: Tuple[int, int, int] = (12, 24, 26),
    stroke_width: int = 4,
) -> int:
    bbox = draw.textbbox((0, 0), text, font=font, stroke_width=stroke_width)
    w = bbox[2] - bbox[0]
    h = bbox[3] - bbox[1]
    x = center_x - w // 2
    draw.text((x, y), text, font=font, fill=fill, stroke_width=stroke_width, stroke_fill=stroke_fill)
    return h


def render_card(locale: str, card: Dict[str, str], out_dir: Path, custom_frame: Image.Image | None, frames: Path) -> Path:
    src_path = frames / locale / card["src"]

    canvas = draw_storybook_background(draw_border=(custom_frame is None)).convert("RGBA")
    draw = ImageDraw.Draw(canvas)

    # Top header zone (y = 66 .. 390)
    tag_font_path, tag_idx = resolve_font(locale, serif=False, bold=True)
    title_font_path, title_idx = resolve_font(locale, serif=True, bold=True)
    sub_font_path, sub_idx = resolve_font(locale, serif=False, bold=False)

    tag_font = load_fitted_font(tag_font_path, tag_idx, card["tag"], max_px=760, start_size=34, min_size=22)
    title_font = load_fitted_font(title_font_path, title_idx, card["title"], max_px=940, start_size=76, min_size=40)
    sub_font = load_fitted_font(sub_font_path, sub_idx, card["sub"], max_px=920, start_size=36, min_size=22)

    # Tag pill
    tb = draw.textbbox((0, 0), card["tag"], font=tag_font)
    pill_w = (tb[2] - tb[0]) + 56
    pill_h = (tb[3] - tb[1]) + 24
    px0 = (CANVAS_W - pill_w) // 2
    py0 = 76
    draw.rounded_rectangle(
        (px0, py0, px0 + pill_w, py0 + pill_h),
        radius=pill_h // 2,
        fill=(240, 198, 108, 255),
        outline=(110, 78, 30, 255),
        width=3,
    )
    draw.text(
        (CANVAS_W // 2 - (tb[2] - tb[0]) // 2, py0 + 10 - tb[1]),
        card["tag"],
        font=tag_font,
        fill=(24, 34, 32),
    )

    # Title + subtitle
    title_y = py0 + pill_h + 30
    title_h = draw_centered_text(draw, CANVAS_W // 2, title_y, card["title"], title_font, (255, 240, 194), (11, 22, 24), 6)
    sub_y = title_y + title_h + 22
    draw_centered_text(draw, CANVAS_W // 2, sub_y, card["sub"], sub_font, (206, 232, 220), (11, 22, 24), 3)

    # Showcase phone bezel window (y = 398 .. 1786 -> 780x1386, crisp 9:16 aspect!)
    win_w, win_h = 774, 1376
    win_x = (CANVAS_W - win_w) // 2
    win_y = 408

    # Soft drop shadow behind device showcase
    shadow = Image.new("RGBA", (CANVAS_W, CANVAS_H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle(
        (win_x - 10, win_y + 12, win_x + win_w + 10, win_y + win_h + 24),
        radius=44,
        fill=(4, 12, 14, 175),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=24))
    canvas = Image.alpha_composite(canvas, shadow)
    draw = ImageDraw.Draw(canvas)

    # Device outer bezel
    draw.rounded_rectangle(
        (win_x - 14, win_y - 14, win_x + win_w + 14, win_y + win_h + 14),
        radius=42,
        fill=(18, 34, 36, 255),
        outline=(236, 194, 108, 255),
        width=6,
    )

    # Fit live OpenGL screenshot crisply inside rounded mask
    shot = Image.open(src_path).convert("RGBA")
    if shot.size != (CANVAS_W, CANVAS_H):
        raise ValueError(f"Expected a native portrait capture: {src_path} ({shot.size})")
    shot_resized = shot.resize((win_w, win_h), Image.Resampling.LANCZOS)
    mask = Image.new("L", (win_w, win_h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, win_w, win_h), radius=30, fill=255)
    canvas.paste(shot_resized, (win_x, win_y), mask)

    # Overlay GPT ART_ORDER_02 portrait frame if provided
    if custom_frame is not None:
        canvas = Image.alpha_composite(canvas, custom_frame)
        draw = ImageDraw.Draw(canvas)

    # Bottom storybook brand ribbon
    footer_copy = {
        "zh_TW": "★ 黃金騎士 · The Golden Knight ★",
        "en": "★ THE GOLDEN KNIGHT · STORYBOOK ARPG ★",
        "ja": "★ ゴールデンナイト · The Golden Knight ★",
    }[locale]
    foot_font = load_fitted_font(tag_font_path, tag_idx, footer_copy, max_px=900, start_size=30, min_size=20)
    draw_centered_text(draw, CANVAS_W // 2, CANVAS_H - 96, footer_copy, foot_font, (242, 206, 128), (10, 22, 24), 3)

    # Flatten strictly to opaque RGB (zero alpha channel for App Store / Play Store compliance)
    final_rgb = Image.new("RGB", (CANVAS_W, CANVAS_H), (13, 35, 37))
    final_rgb.paste(canvas, (0, 0), canvas)
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / card["file"]
    final_rgb.save(out_path, format="PNG", optimize=True)
    return out_path


FEATURE_GRAPHIC_SRC = ROOT / "assets/app_icon/feature_graphic_1024x500.png"
FEATURE_COPY: Dict[str, Dict[str, str]] = {
    "zh_TW": {
        "title_lines": ["黃金騎士"],
        "sub": "單手繪本動作 RPG",
        "pill": "六章 36 關 · 六大犬英雄",
    },
    "en": {
        "title_lines": ["THE GOLDEN", "KNIGHT"],
        "sub": "One-Hand Storybook ARPG",
        "pill": "6 Chapters · 6 Dog Heroes",
    },
    "ja": {
        "title_lines": ["ゴールデン", "ナイト"],
        "sub": "片手絵本アクションRPG",
        "pill": "全6章36ステージ・6人の犬騎士",
    },
}


def render_feature_graphic(locale: str, out_dir: Path) -> Path | None:
    if not FEATURE_GRAPHIC_SRC.exists():
        return None
    spec = FEATURE_COPY[locale]
    base = Image.open(FEATURE_GRAPHIC_SRC).convert("RGBA")
    if base.size != (1024, 500):
        base = base.resize((1024, 500), Image.Resampling.LANCZOS)
    draw = ImageDraw.Draw(base)

    # Right 35% safe sky/meadow zone verified by ART_ORDER_02: center_x=834, width<=310
    center_x = 834
    max_w = 304
    title_font_path, title_idx = resolve_font(locale, serif=True, bold=True)
    sub_font_path, sub_idx = resolve_font(locale, serif=False, bold=True)

    y = 64 if len(spec["title_lines"]) == 2 else 82
    ink = (23, 41, 43)       # #17292B verified >= 5.12:1 contrast against bright sky
    halo = (250, 243, 224)   # warm parchment sunlight rim
    for line in spec["title_lines"]:
        t_font = load_fitted_font(title_font_path, title_idx, line, max_px=max_w, start_size=64 if len(spec["title_lines"]) == 1 else 52, min_size=30)
        tb = draw.textbbox((0, 0), line, font=t_font, stroke_width=4)
        tw = tb[2] - tb[0]
        draw.text((center_x - tw // 2, y - tb[1]), line, font=t_font, fill=ink, stroke_width=4, stroke_fill=halo)
        y += (tb[3] - tb[1]) + 12

    # Subtle antique gold divider line
    y += 4
    draw.rounded_rectangle((center_x - 86, y, center_x + 86, y + 4), radius=2, fill=(178, 132, 48, 255))
    y += 16

    sub_font = load_fitted_font(sub_font_path, sub_idx, spec["sub"], max_px=max_w, start_size=26, min_size=16)
    sb = draw.textbbox((0, 0), spec["sub"], font=sub_font, stroke_width=3)
    draw.text((center_x - (sb[2] - sb[0]) // 2, y - sb[1]), spec["sub"], font=sub_font, fill=ink, stroke_width=3, stroke_fill=halo)
    y += (sb[3] - sb[1]) + 18

    # Compact dark-emerald + gold badge pill at base of sky zone
    pill_font = load_fitted_font(sub_font_path, sub_idx, spec["pill"], max_px=max_w - 28, start_size=19, min_size=13)
    pb = draw.textbbox((0, 0), spec["pill"], font=pill_font)
    pw = (pb[2] - pb[0]) + 32
    ph = (pb[3] - pb[1]) + 16
    draw.rounded_rectangle(
        (center_x - pw // 2, y, center_x + pw // 2, y + ph),
        radius=ph // 2,
        fill=(21, 45, 47, 232),
        outline=(232, 190, 102, 255),
        width=2,
    )
    draw.text((center_x - (pb[2] - pb[0]) // 2, y + 7 - pb[1]), spec["pill"], font=pill_font, fill=(255, 240, 198))

    out_rgb = Image.new("RGB", (1024, 500), (23, 41, 43))
    out_rgb.paste(base, (0, 0), base)
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / "feature_graphic_1024x500.png"
    out_rgb.save(out_path, format="PNG", optimize=True)
    return out_path


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate 1080x1920 trilingual storefront promo cards & 1024x500 feature graphics.")
    parser.add_argument("--out", type=Path, default=OUT_ROOT, help="Output root directory")
    parser.add_argument("--frames", type=Path, help="Native action captures, by locale. Default: render with Godot.")
    parser.add_argument("--portraits-only", action="store_true", help="Leave the existing feature graphics untouched")
    args = parser.parse_args()
    if args.frames:
        return generate(args)
    from render_action import render
    with tempfile.TemporaryDirectory() as tmp:
        args.frames = Path(tmp)
        render(args.frames)
        return generate(args)


def generate(args: argparse.Namespace) -> int:

    custom_frame = None
    if ART_ORDER_FRAME.exists():
        custom_frame = Image.open(ART_ORDER_FRAME).convert("RGBA").resize((CANVAS_W, CANVAS_H), Image.Resampling.LANCZOS)
        print(f"Using ART_ORDER_02 portrait frame: {ART_ORDER_FRAME.relative_to(ROOT)}")
    else:
        print("Using built-in storybook emerald & gold portrait frame (auto-wires promo_frame_portrait.webp when present)")

    args.out.mkdir(parents=True, exist_ok=True)
    gdignore = args.out / ".gdignore"
    if not gdignore.exists():
        gdignore.write_text("# Generated store-listing promo PNGs excluded from Godot imports.\n", encoding="utf-8")

    generated: List[Path] = []
    feature_count = 0
    for locale, cards in CARDS.items():
        loc_dir = args.out / locale
        for card in cards:
            out_path = render_card(locale, card, loc_dir, custom_frame, args.frames)
            with Image.open(out_path) as check:
                assert check.size == (CANVAS_W, CANVAS_H), f"Wrong size {check.size} for {out_path}"
                assert check.mode == "RGB", f"Must be opaque RGB, got {check.mode} for {out_path}"
            generated.append(out_path)
        if args.portraits_only:
            continue
        fg = render_feature_graphic(locale, loc_dir)
        if fg is not None:
            with Image.open(fg) as check:
                assert check.size == (1024, 500), f"Wrong feature size {check.size} for {fg}"
                assert check.mode == "RGB", f"Feature must be opaque RGB, got {check.mode} for {fg}"
            feature_count += 1
    print(f"GENERATED {len(generated)} portrait 1080x1920 cards + {feature_count} localized 1024x500 feature graphics under {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
