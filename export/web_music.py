"""Prepare the six-chapter listening room from the actual shipped game masters."""
import csv
from html import escape
import json
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools/audio"))
from chapter_scores import SCORES



def build_music_room(site):
    target = site / "music"
    target.mkdir()
    art = ROOT / "assets/illustrated"
    audio = ROOT / "assets/music"
    with (ROOT / "i18n/strings.csv").open(newline="", encoding="utf-8-sig") as text:
        names = {row["keys"]: row["zh_TW"] for row in csv.DictReader(text)}
    masters = json.loads((audio / "score_manifest.json").read_text())
    chapters = []
    for chapter in range(1, 7):
        chapter_label, title = names[f"CHAPTER_{chapter}"].split(" ", 1)
        # The same first landscape panel used by ArtCatalog.world(chapter, 0).
        subprocess.run(["magick", str(art / f"chapter_{chapter}.png"), "-crop", "3x2@",
                        "+repage", "-delete", "1--1", "-resize", "600x600>", "-strip",
                        "-quality", "84", str(target / f"chapter-{chapter}.webp")], check=True)
        buttons = []
        for kind, label in [("field", "探索"), ("boss", "頭目")]:
            cue = kind if chapter == 1 else f"{kind}_{chapter}"
            score = SCORES[cue]
            # One full loop for audition. Only this standalone player fades the last bar.
            duration = masters[cue]["core"]["seconds"]
            minutes, seconds = divmod(round(duration), 60)
            inputs = ["-i", str(audio / f"{cue}.ogg")]
            shape = f"afade=t=out:st={duration - 1.25:.4f}:d=1.25"
            if kind == "boss":
                inputs.extend(["-i", str(audio / f"{cue}_pressure.ogg")])
                shape = "[1:a]volume=-3dB[stem];[0:a][stem]amix=inputs=2:normalize=0," + shape
            subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", *inputs,
                            "-filter_complex", shape,
                            "-map_metadata", "-1", "-codec:a", "libmp3lame", "-b:a", "192k",
                            str(target / f"{cue}.mp3")], check=True)
            name = escape(score.title, quote=True)
            buttons.append(f'<button type="button" data-cue="{cue}" data-chapter="{chapter}" '
                           f'data-place="{escape(title, quote=True)}" data-kind="{label}" '
                           f'data-title="{name}" aria-pressed="false" '
                           f'aria-label="{escape(title)}，{label}，{name}"><span>{label}</span>{name}<time>{minutes}:{seconds:02d}</time></button>')
        chapters.append(f'<section class="chapter"><header><img src="chapter-{chapter}.webp" alt="" '
                        f'width="64" height="64" loading="lazy"><div><p>{escape(chapter_label)}</p>'
                        f'<h3>{escape(title)}</h3></div></header>{"".join(buttons)}</section>')
    template = (ROOT / "export/web/music.html").read_text()
    for cue, sheet, column in [("straw_windup", "scarecrow_swing", 0), ("bow_lock", "archer_draw", 1)]:
        # Side view of the exact pose used on the audible physics transition.
        subprocess.run(["magick", str(art / "motion" / (sheet + ".png")), "-crop",
                        f"192x192+{column * 192}+0", "+repage", "-strip", "-define", "webp:lossless=true",
                        str(target / f"{cue}.webp")], check=True)
        shutil.copyfile(ROOT / "assets/sfx" / f"{cue}.wav", target / f"{cue}.wav")
    first = escape(SCORES["field"].title)
    (target / "index.html").write_text(template.replace("{{TRACKS}}", "\n".join(chapters))
                                      .replace("{{FIRST_TITLE}}", first))
