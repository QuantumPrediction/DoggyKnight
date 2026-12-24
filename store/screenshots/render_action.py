"""Render gameplay sources for promo cards or capture iPhone-sized gameplay.

For App Store Connect, run from the repo root after Godot import:
xvfb-run -a -s "-screen 0 1440x3000x24" python3 store/screenshots/render_action.py --iphone
"""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
HERE = ROOT / "store/screenshots"
SCENE = "res://store/screenshots/action.tscn"
LANGUAGES = ("zh_TW", "en", "ja")
IPHONE_SIZES = ((1206, 2622), (1320, 2868))  # Dynamic Island, medium and large
IPHONE_SHOTS = {"knight": "01_combat.jpg", "card1": "02_choice.jpg"}


def capture(frames: Path, lang: str, role: str, resolution: str, *, iphone=False) -> str:
    with tempfile.TemporaryDirectory() as save:
        result = subprocess.run(["godot", "--path", ".", "--rendering-driver", "opengl3",
            "--fixed-fps", "60", "--audio-driver", "Dummy", "--resolution", resolution, SCENE,
            "--", "--speed=1", "--chapter=1", "--route=0", "--build=route", "--gear=none",
            "--guard=off", "--seed=7", "--policy=cautious", "--class="+role, "--max-sim-seconds=110"],
            cwd=ROOT, env=dict(os.environ, FIRST_OUT=str(frames), FIRST_LANG=lang,
                               FIRST_IPHONE="1" if iphone else "0", XDG_DATA_HOME=save),
            capture_output=True, text=True, timeout=300)
    trace = next((s for s in result.stdout.splitlines() if s.startswith("PROMO ")), None)
    if result.returncode or "ERROR:" in result.stderr or trace is None:
        raise RuntimeError(result.stdout[-1000:] + result.stderr[:1500])
    print(lang, trace, flush=True)
    return trace


def render_iphone(out: Path) -> None:
    """Capture the opening level directly at each target size, without promo overlays."""
    for width, height in IPHONE_SIZES:
        resolution = f"{width}x{height}"
        for lang in LANGUAGES:
            destination = out / resolution / lang
            destination.mkdir(parents=True, exist_ok=True)
            with tempfile.TemporaryDirectory() as frames:
                capture(Path(frames), lang, "knight", resolution, iphone=True)
                for source, filename in IPHONE_SHOTS.items():
                    with Image.open(Path(frames) / f"{source}.png") as image:
                        if image.size != (width, height):
                            raise ValueError(f"Expected {resolution} gameplay, got {image.size}")
                        image.convert("RGB").save(destination / filename, quality=95, subsampling=0)


def render(out):
    manifest = {}
    for lang in LANGUAGES:
        frames = out / lang
        frames.mkdir(parents=True, exist_ok=True)
        manifest[lang] = {}
        for role in ("knight", "mage", "archer"):
            manifest[lang][role] = capture(frames, lang, role, "1080x1920")
        for name in ("knight", "mage", "archer", "card1", "card2"):
            p = frames / (name+".png")
            with Image.open(p) as im:
                assert im.size == (1080,1920)
            manifest[lang][p.name] = hashlib.sha256(p.read_bytes()).hexdigest()
    (HERE/"action_sources.json").write_text(json.dumps(manifest, indent=2)+"\n")


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path, nargs="?")
    parser.add_argument("--iphone", action="store_true")
    args = parser.parse_args()
    if args.iphone:
        render_iphone((args.folder or HERE / "generated/iphone").resolve())
    elif args.folder:
        render(args.folder.resolve())
    else:
        parser.error("Specify a folder for promo sources or use --iphone for App Store captures.")
