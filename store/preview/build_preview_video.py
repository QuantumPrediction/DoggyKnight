#!/usr/bin/env python3
"""Build a real 1080x1920 30fps App Store Preview Trailer (H.264 + AAC) from live OpenGL frames.

Reads sequential rendered frames from `/tmp/doggyknight_preview_frames/frame_*.png`,
composites crisp App Store caption banners and a gilded storybook key-art outro using
`assets/illustrated/store/promo_frame_portrait.webp` + `assets/app_icon/icon_1024.png`,
mixes real game orchestral music (`assets/music/boss_5.ogg`), and outputs:
  - `store/preview/app_preview_1080x1920.mp4`
  - `docs/validation/dual-ai-foundation/frames/app_preview_contact_sheet.png` (for visual audit)
"""

from __future__ import annotations

import shutil
import subprocess
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
IN_DIR = Path("/tmp/doggyknight_preview_frames")
OUT_MP4 = ROOT / "store/preview/app_preview_1080x1920.mp4"
CONTACT_OUT = ROOT / "docs/validation/dual-ai-foundation/frames/app_preview_contact_sheet.png"
FRAME_ART = ROOT / "assets/illustrated/store/promo_frame_portrait.webp"
ICON_ART = ROOT / "assets/app_icon/icon_1024.png"
BGM_PATH = ROOT / "assets/music/boss_5.ogg"
FONT_SERIF = Path("/usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc")
FONT_SANS = Path("/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc")

BEATS = [
    (0, 36, "DRAW THE LEGENDARY BLADE", 1475),
    (36, 84, "ONE-HAND 2K STORYBOOK ACTION", 1765),
    (84, 126, "LIVING BOSSES · THRONE CLASH", 435),
    (126, 162, "COZY CAMPFIRE & 30 TROPHIES", 415),
]


def load_font(path: Path, size: int) -> ImageFont.FreeTypeFont:
    if path.exists():
        return ImageFont.truetype(str(path), size=size, index=3)
    return ImageFont.truetype(str(ROOT / "assets/fonts/StorySerif.otf"), size=size)


def caption_for(idx: int) -> tuple[str, int]:
    for lo, hi, txt, py in BEATS:
        if lo <= idx < hi:
            return txt, py
    return "", 1745


def make_outro_frame() -> Image.Image:
    # Warm royal forest-emerald vertical gradient so the transparent portrait window
    # inside promo_frame_portrait.webp glows seamlessly with zero black band.
    base = Image.new("RGBA", (1080, 1920), (14, 38, 35, 255))
    bdraw = ImageDraw.Draw(base)
    for y in range(1920):
        t = abs(y - 960.0) / 960.0
        r = int(24 * (1.0 - t) + 11 * t)
        g = int(58 * (1.0 - t) + 30 * t)
        b = int(52 * (1.0 - t) + 28 * t)
        bdraw.line((0, y, 1080, y), fill=(r, g, b, 255))
    if FRAME_ART.exists():
        frame = Image.open(FRAME_ART).convert("RGBA").resize((1080, 1920), Image.Resampling.LANCZOS)
        comp = Image.alpha_composite(base, frame)
    else:
        comp = base
    draw = ImageDraw.Draw(comp)
    f_pill = load_font(FONT_SANS, 34)
    f_title = load_font(FONT_SERIF, 74)
    f_sub = load_font(FONT_SANS, 44)
    f_tag = load_font(FONT_SANS, 34)
    # Top header pill + title inside the gilded storybook header zone (y = 75..355)
    pill_txt = "HAND-PAINTED STORYBOOK ARPG"
    pb = draw.textbbox((0, 0), pill_txt, font=f_pill)
    pw = pb[2] - pb[0]
    px = (1080 - pw) // 2
    draw.rounded_rectangle((px - 28, 88, px + pw + 28, 146), radius=29, fill=(242, 202, 114, 255))
    draw.text((px, 95), pill_txt, font=f_pill, fill=(20, 44, 40, 255))
    tb = draw.textbbox((0, 0), "THE GOLDEN KNIGHT", font=f_title)
    tx = (1080 - (tb[2] - tb[0])) // 2
    draw.text((tx + 4, 194), "THE GOLDEN KNIGHT", font=f_title, fill=(8, 20, 18, 230))
    draw.text((tx, 190), "THE GOLDEN KNIGHT", font=f_title, fill=(255, 244, 206, 255))
    if ICON_ART.exists():
        icon = Image.open(ICON_ART).convert("RGBA").resize((460, 460), Image.Resampling.LANCZOS)
        mask = Image.new("L", (460, 460), 0)
        ImageDraw.Draw(mask).rounded_rectangle((0, 0, 459, 459), radius=102, fill=255)
        draw.rounded_rectangle((302, 572, 778, 1048), radius=108, outline=(242, 202, 114, 255), width=8)
        comp.paste(icon, (310, 580), mask)
    for txt, font, y, col in [
        ("黃金騎士 · ゴールデンナイト", f_sub, 1140, (242, 210, 130, 255)),
        ("★  APP STORE & GOOGLE PLAY  ★", f_tag, 1275, (218, 240, 228, 255)),
    ]:
        bbox = draw.textbbox((0, 0), txt, font=font)
        tw = bbox[2] - bbox[0]
        x = (1080 - tw) // 2
        draw.text((x + 3, y + 4), txt, font=font, fill=(10, 22, 20, 220))
        draw.text((x, y), txt, font=font, fill=col)
    return comp.convert("RGB")


def main() -> int:
    frames = sorted(IN_DIR.glob("frame_*.png"))
    if not frames:
        raise SystemExit(f"No preview frames found in {IN_DIR}")
    f_cap = load_font(FONT_SANS, 42)
    total_frames = len(frames) + 30
    duration = total_frames / 12.0
    OUT_MP4.parent.mkdir(parents=True, exist_ok=True)

    cmd = [
        "ffmpeg", "-y",
        "-f", "rawvideo", "-vcodec", "rawvideo", "-pix_fmt", "rgb24",
        "-s", "1080x1920", "-r", "12", "-i", "pipe:0",
        "-i", str(BGM_PATH),
        "-t", f"{duration:.2f}",
        "-vf", "fps=30,format=yuv420p",
        "-af", f"afade=t=in:st=0:d=0.6,afade=t=out:st={max(0.5, duration - 1.2):.2f}:d=1.2",
        "-c:v", "libx264", "-profile:v", "high", "-level", "4.1", "-crf", "23", "-preset", "fast",
        "-c:a", "aac", "-ar", "48000", "-ac", "2", "-b:a", "192k",
        "-movflags", "+faststart",
        str(OUT_MP4),
    ]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    assert proc.stdin is not None
    contact_picks: list[Image.Image] = []
    sample_indices = {18, 32, 54, 72, 102, 118, 148}

    for idx, fp in enumerate(frames):
        im = Image.open(fp).convert("RGB").resize((1080, 1920), Image.Resampling.LANCZOS)
        cap, py = caption_for(idx)
        if cap:
            rgba = im.convert("RGBA")
            d = ImageDraw.Draw(rgba)
            bbox = d.textbbox((0, 0), cap, font=f_cap)
            tw = bbox[2] - bbox[0]
            th = bbox[3] - bbox[1]
            px = (1080 - tw) // 2
            d.rounded_rectangle(
                (px - 32, py - 16, px + tw + 32, py + th + 22),
                radius=22,
                fill=(14, 36, 34, 222),
                outline=(232, 192, 104, 240),
                width=3,
            )
            d.text((px, py), cap, font=f_cap, fill=(255, 244, 206, 255))
            im = rgba.convert("RGB")
        if idx in sample_indices:
            contact_picks.append(im.copy())
        proc.stdin.write(im.tobytes())

    outro = make_outro_frame()
    contact_picks.append(outro.copy())
    outro_bytes = outro.tobytes()
    for _ in range(30):
        proc.stdin.write(outro_bytes)
    proc.stdin.close()
    stderr_out = proc.stderr.read().decode("utf-8", errors="replace") if proc.stderr else ""
    rc = proc.wait()
    if rc != 0:
        raise RuntimeError(stderr_out)

    sheet = Image.new("RGB", (4 * 270, 2 * 480), (12, 26, 24))
    for k, shot in enumerate(contact_picks[:8]):
        thumb = shot.resize((270, 480), Image.Resampling.LANCZOS)
        sheet.paste(thumb, ((k % 4) * 270, (k // 4) * 480))
    CONTACT_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(CONTACT_OUT)

    size_mb = OUT_MP4.stat().st_size / (1024 * 1024)
    print(f"Built App Preview trailer: {OUT_MP4.relative_to(ROOT)} ({duration:.1f}s, {size_mb:.2f} MiB)")
    print(f"Saved contact sheet: {CONTACT_OUT.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
