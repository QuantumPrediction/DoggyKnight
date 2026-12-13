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
    (36, 84, "ONE-HAND STORYBOOK ACTION", 1765),
    (84, 126, "6 HAND-PAINTED BOSS CLASHES", 435),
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
    if FRAME_ART.exists():
        bg = Image.open(FRAME_ART).convert("RGB").resize((1080, 1920), Image.Resampling.LANCZOS)
    else:
        bg = Image.new("RGB", (1080, 1920), (16, 40, 38))
    # Darken center nicely so the emblem & title shine
    overlay = Image.new("RGBA", (1080, 1920), (12, 32, 30, 185))
    comp = Image.alpha_composite(bg.convert("RGBA"), overlay)
    draw = ImageDraw.Draw(comp)
    if ICON_ART.exists():
        icon = Image.open(ICON_ART).convert("RGBA").resize((420, 420), Image.Resampling.LANCZOS)
        # Rounded mask for App Store icon polish
        mask = Image.new("L", (420, 420), 0)
        ImageDraw.Draw(mask).rounded_rectangle((0, 0, 419, 419), radius=92, fill=255)
        draw.rounded_rectangle((322, 492, 758, 928), radius=98, outline=(242, 202, 114, 255), width=8)
        comp.paste(icon, (330, 500), mask)
    f_title = load_font(FONT_SERIF, 78)
    f_sub = load_font(FONT_SANS, 44)
    f_tag = load_font(FONT_SANS, 34)
    for txt, font, y, col in [
        ("THE GOLDEN KNIGHT", f_title, 1020, (255, 240, 196, 255)),
        ("黃金騎士 · ゴールデンナイト", f_sub, 1135, (238, 206, 126, 255)),
        ("★  APP STORE & GOOGLE PLAY  ★", f_tag, 1275, (214, 236, 224, 255)),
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
        im = Image.open(fp).convert("RGB").resize((1080, 1920), Image.Resampling.BILINEAR)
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
