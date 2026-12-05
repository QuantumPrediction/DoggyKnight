#!/usr/bin/env python3
"""Replay one capture script against two sources or two unmodified exported PCKs.

Requires Godot 4.7.2, a normal OpenGL display (for example CI Xvfb), and Pillow.
Produces raw logs, renderer receipts, PNGs, per-frame comparisons and a summary.
Automation never marks visual review or physical-device performance as passed.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
from datetime import datetime, timezone

from PIL import Image, ImageChops


def sha(path):
    digest = hashlib.sha256()
    with Path(path).open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def write_json(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n")


def run_logged(command, folder, name, env, timeout):
    write_json(folder / (name + "-command.json"), command)
    with (folder / (name + ".log")).open("w") as log:
        try:
            result = subprocess.run(command, stdout=log, stderr=subprocess.STDOUT,
                                    env=env, timeout=timeout, check=False)
            code = result.returncode
        except subprocess.TimeoutExpired:
            code = 124
    log_text = (folder / (name + ".log")).read_text(errors="replace")
    errors = [line for line in log_text.splitlines()
              if re.search(r"SCRIPT ERROR|Parse Error|Failed to load script|^ERROR:", line)]
    return {"exit_code": code, "errors": errors,
            "log_sha256": sha(folder / (name + ".log"))}


def source_receipt(path):
    def git(*args):
        return subprocess.check_output(["git", "-C", str(path), *args], text=True).strip()
    return {"path": str(path), "commit": git("rev-parse", "HEAD"),
            "tree": git("rev-parse", "HEAD^{tree}"),
            "tracked_changes": git("status", "--porcelain", "--untracked-files=no")}


def check_frames(folder, expected):
    actual = {str(path.relative_to(folder)) for path in folder.rglob("*.png")}
    required = {item["file"] for item in expected}
    errors = []
    if actual != required:
        errors.append({"missing": sorted(required - actual), "extra": sorted(actual - required)})
    rows = []
    for spec in expected:
        path = folder / spec["file"]
        row = {"file": spec["file"], "expected_size": [spec["width"], spec["height"]],
               "expected_simulated_notch": spec.get("simulated_notch"), "status": "FAIL"}
        if path.is_file():
            try:
                with Image.open(path) as image:
                    image.load()
                    row.update({"actual_size": list(image.size), "sha256": sha(path),
                                "bytes": path.stat().st_size})
                    rgb = image.convert("RGB")
                    nonuniform = any(low != high for low, high in rgb.getextrema())
                    visible = "A" not in image.getbands() or image.getchannel("A").getextrema()[1] > 0
                    if image.size == (spec["width"], spec["height"]) and nonuniform and visible:
                        row["status"] = "PASS"
                    else:
                        row["reason"] = "Wrong dimensions or uniform/blank/transparent frame"
            except (OSError, ValueError) as exc:
                row["reason"] = str(exc)
        else:
            row["reason"] = "Missing frame"
        rows.append(row)
    return rows, errors


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--before", type=Path, required=True)
    parser.add_argument("--after", type=Path, required=True)
    parser.add_argument("--mode", choices=["source", "pack"], default="source")
    parser.add_argument("--capture-script", type=Path, required=True)
    parser.add_argument("--expected", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--display-driver")
    parser.add_argument("--timeout", type=int, default=180)
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=False)
    expected = json.loads(args.expected.read_text())["frames"]
    names = [item["file"] for item in expected]
    if not expected or len(names) != len(set(names)):
        raise ValueError("Expected frame manifest must be nonempty and contain unique names")
    for item in expected:
        relative = Path(item["file"])
        if relative.is_absolute() or ".." in relative.parts or relative.suffix != ".png":
            raise ValueError("Expected frames must use safe relative PNG filenames")
    if {(item["width"], item["height"]) for item in expected} != {(360, 640), (390, 844)}:
        raise ValueError("Both required phone dimensions must be explicitly covered")
    engine = shutil.which(args.godot)
    if engine is None:
        raise ValueError("Godot executable not found")
    engine = str(Path(engine).resolve())
    version = subprocess.check_output([engine, "--version"], text=True).strip()
    if not version.startswith("4.7.2.stable"):
        raise ValueError("Use the project's Godot 4.7.2 stable engine")
    capture = output / "capture_camp_workshop.gd"
    shutil.copyfile(args.capture_script.resolve(), capture)
    shutil.copyfile(args.expected.resolve(), output / "expected-frames.json")
    loader = Path(__file__).with_name("loader.gd").resolve()
    summary = {"created_at": datetime.now(timezone.utc).isoformat(), "mode": args.mode,
               "engine": version, "engine_sha256": sha(engine),
               "capture_script_sha256": sha(capture), "loader_sha256": sha(loader),
               "expected_manifest_sha256": sha(args.expected), "cases": {},
               "automation_status": "FAIL", "visual_review": "NOT_RUN",
               "browser_gameplay": "NOT_RUN", "physical_devices": "NOT_RUN"}
    failed = False
    with tempfile.TemporaryDirectory(prefix="camp-render-") as temporary:
        for label, input_path in [("before", args.before), ("after", args.after)]:
            folder = output / label
            frames = folder / "frames"
            frames.mkdir(parents=True)
            source = input_path.resolve()
            env = dict(os.environ, XDG_DATA_HOME=str(Path(temporary) / (label + "-profile")),
                       CAMP_WORKSHOP_CAPTURE_SCRIPT=str(capture),
                       CAMP_WORKSHOP_FRAMES=str(frames), CAMP_WORKSHOP_AUDIT_DIR=str(folder),
                       LIBGL_ALWAYS_SOFTWARE="1")
            case = {}
            summary["cases"][label] = case
            if args.mode == "source":
                case["input"] = source_receipt(source)
                if case["input"]["tracked_changes"]:
                    raise ValueError("Capture source checkout contains tracked changes")
                command = [engine, "--headless", "--path", str(source), "--import"]
                case["cold_import"] = run_logged(command, folder, "cold-import", env, 300)
                case["second_import"] = run_logged(command, folder, "second-import", env, 300)
                ready = case["second_import"]["exit_code"] == 0 and not case["second_import"]["errors"]
                game_args = ["--path", str(source)]
            else:
                case["input"] = {"path": str(source), "bytes": source.stat().st_size,
                                 "sha256": sha(source)}
                empty = Path(temporary) / (label + "-pack-host")
                empty.mkdir()
                game_args = ["--path", str(empty), "--main-pack", str(source)]
                ready = True
            if ready:
                command = [engine, *game_args, "--script", str(loader), "--audio-driver", "Dummy",
                           "--rendering-method", "gl_compatibility", "--rendering-driver", "opengl3",
                           "--resolution", "360x640", "--fixed-fps", "60"]
                if args.display_driver:
                    command += ["--display-driver", args.display_driver]
                case["render"] = run_logged(command, folder, "render", env, args.timeout)
            else:
                case["render"] = {"exit_code": 2, "errors": ["Import did not pass"]}
            receipt = folder / "renderer.json"
            case["renderer"] = json.loads(receipt.read_text()) if receipt.is_file() else {}
            case["frames"], case["inventory_errors"] = check_frames(frames, expected)
            case["status"] = "PASS" if (
                case["render"]["exit_code"] == 0 and not case["render"]["errors"]
                and case["renderer"].get("status") == "RENDERER_READY"
                and case["renderer"].get("capture_script_sha256") == sha(capture)
                and not case["inventory_errors"]
                and all(row["status"] == "PASS" for row in case["frames"])) else "FAIL"
            failed |= case["status"] != "PASS"
            write_json(folder / "results.json", case)
    comparisons = []
    for spec in expected:
        name = spec["file"]
        row = {"file": name, "visual_review": "NOT_RUN"}
        before = output / "before/frames" / name
        after = output / "after/frames" / name
        if before.is_file() and after.is_file():
            try:
                with Image.open(before) as first, Image.open(after) as second:
                    if first.size == second.size:
                        difference = ImageChops.difference(first.convert("RGB"), second.convert("RGB"))
                        changed = sum(1 for pixel in difference.getdata() if pixel != (0, 0, 0))
                        row.update({"changed_pixels": changed,
                                    "changed_fraction": changed / (first.width * first.height),
                                    "before_sha256": sha(before), "after_sha256": sha(after)})
            except (OSError, ValueError) as exc:
                row["comparison_error"] = str(exc)
        comparisons.append(row)
    summary["comparisons"] = comparisons
    summary["automation_status"] = "FAIL" if failed else "PASS"
    write_json(output / "summary.json", summary)
    print(json.dumps({"output": str(output), "automation_status": summary["automation_status"],
                      "visual_review": "NOT_RUN", "expected_frames_per_version": len(expected)}))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
