"""Exercise real game exits and catch diagnostics emitted after Godot's last frame.

Run after importing the project. Pass --pack to exercise an exported data pack.
"""
import argparse
import os
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
PROBE = Path(__file__).with_name("probe_shutdown.gd").resolve()
ERRORS = ("SCRIPT ERROR", "ERROR:", "leaked at exit", "still in use at exit",
          "still referenced at shutdown")


def check(pack, route, expected):
    with tempfile.TemporaryDirectory() as home:
        cmd = [os.environ.get("GODOT", "godot"), "--headless", "--verbose", "--path"]
        cmd += [home, "--main-pack", str(pack.resolve())] if pack else [str(ROOT)]
        cmd += ["--script", str(PROBE)]
        if route:
            cmd += ["--", route]
        result = subprocess.run(cmd, env=dict(os.environ, XDG_DATA_HOME=home),
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                timeout=90, text=True)
    if (result.returncode != expected or "SHUTDOWN_OK:" not in result.stdout
            or any(error in result.stdout for error in ERRORS)):
        raise SystemExit(f"Shutdown failed (route={route}, exit={result.returncode})\n"
                         + result.stdout[-6000:])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pack", type=Path)
    parser.add_argument("--repeat", type=int, default=1)
    args = parser.parse_args()
    if args.repeat < 1:
        parser.error("--repeat must be positive")
    for i in range(args.repeat):
        check(args.pack, "--title", 0)
        check(args.pack, "--window", 0)
        check(args.pack, "", 23)
        print(f"PASS {i + 1}/{args.repeat} title save, paused window close, explicit exit 23", flush=True)


if __name__ == "__main__":
    main()
