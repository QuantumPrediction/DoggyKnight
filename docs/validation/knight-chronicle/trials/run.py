"""Replay all four scenarios on a running desktop X11 display, or headless for logic only."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pack", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--headless", action="store_true")
    parser.add_argument("--widths", type=int, nargs="+", default=[360, 390])
    args = parser.parse_args()
    pack, output = args.pack.resolve(strict=True), args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    empty = output / "empty"
    empty.mkdir(exist_ok=True)
    surface = ["--headless"] if args.headless else [
        "--display-driver", "x11", "--rendering-method", "gl_compatibility",
        "--rendering-driver", "opengl3", "--disable-vsync"]
    version = subprocess.check_output(["godot", "--version"], text=True).strip()
    if not version.startswith("4.7.2.stable"):
        raise RuntimeError("Expected Godot 4.7.2 stable")
    for width in args.widths:
        for name in ("first", "tie", "record", "story"):
            case = output / f"{name}-{width}"
            case.mkdir()
            profile = case / "profile"
            profile.mkdir()
            command = ["godot", *surface, "--fixed-fps", "60", "--disable-render-loop",
                       "--audio-driver", "Dummy", "--path", str(empty), "--main-pack", str(pack),
                       "--script", str(HERE / "trial.gd"), "--", name, str(width), str(case)]
            with (case / "run.log").open("w") as log:
                proc = subprocess.run(command, env={**os.environ, "XDG_DATA_HOME": str(profile)},
                                      stdout=log, stderr=subprocess.STDOUT, timeout=90)
            lines = (case / "run.log").read_text()
            if proc.returncode or "SCRIPT ERROR" in lines or not (case / "replay.json").is_file():
                raise RuntimeError(f"{case.name}: {lines[-1200:]}")
            print(case.name, next(x for x in lines.splitlines() if x.startswith("TRIAL_REPLAY ")), flush=True)
    source = {"godot": version, "pck": digest(pack), "probe": digest(HERE / "trial.gd")}
    (output / "origin.json").write_text(json.dumps(source, indent=2) + "\n")


if __name__ == "__main__":
    main()
