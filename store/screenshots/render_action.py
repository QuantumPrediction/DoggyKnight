"""Run with a real X display or xvfb-run. Produce the native sources and fifteen cards."""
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


def render(out):
    manifest = {}
    for lang in ("zh_TW", "en", "ja"):
        frames = out / lang
        frames.mkdir(parents=True, exist_ok=True)
        manifest[lang] = {}
        for role in ("knight", "mage", "archer"):
            with tempfile.TemporaryDirectory() as save:
                result = subprocess.run(["godot", "--path", ".", "--rendering-driver", "opengl3",
                    "--fixed-fps", "60", "--audio-driver", "Dummy", "--resolution", "1080x1920", SCENE,
                    "--", "--speed=1", "--chapter=1", "--route=0", "--build=route", "--gear=none",
                    "--guard=off", "--seed=7", "--policy=cautious", "--class="+role, "--max-sim-seconds=110"],
                    cwd=ROOT, env=dict(os.environ, FIRST_OUT=str(frames), FIRST_LANG=lang, XDG_DATA_HOME=save),
                    capture_output=True, text=True, timeout=180)
                if result.returncode or "SCRIPT ERROR" in result.stderr:
                    raise RuntimeError(result.stdout[-1000:] + result.stderr[:1500])
                trace = next(s for s in result.stdout.splitlines() if s.startswith("PROMO "))
                print(lang, trace, flush=True)
                manifest[lang][role] = trace
        for name in ("knight", "mage", "archer", "card1", "card2"):
            p = frames / (name+".png")
            with Image.open(p) as im:
                assert im.size == (1080,1920)
            manifest[lang][p.name] = hashlib.sha256(p.read_bytes()).hexdigest()
    (HERE/"action_sources.json").write_text(json.dumps(manifest, indent=2)+"\n")


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    render(parser.parse_args().folder.resolve())
