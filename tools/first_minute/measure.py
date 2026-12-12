#!/usr/bin/env python3
"""Measure rc15 or R16 after Godot import. Requires an X display, Pillow and numpy."""
import argparse
import ast
import itertools
import json
import os
from pathlib import Path
import re
import statistics
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SIZES = ("390x844", "360x640")
LANGS = ("zh_TW", "en", "ja")
KNIGHTS = list(itertools.product((7, 19), ("cautious", "escape")))


def run(args, **env):
    with tempfile.TemporaryDirectory() as home:
        proc = subprocess.run(args, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                              env=dict(os.environ, XDG_DATA_HOME=home, **env), cwd=ROOT, timeout=900)
        if proc.returncode or "SCRIPT ERROR" in proc.stdout:
            raise RuntimeError(f"{args}: {proc.returncode}\n{proc.stdout[-2500:]}")
        return proc.stdout.strip()


def scene(name, args=(), output=None, size=None, lang="zh_TW"):
    flags = ["--rendering-driver", "opengl3", "--resolution", size] if size else ["--headless"]
    if not size and name == "trace":
        flags.append("--disable-render-loop")
    if output:
        output.mkdir(parents=True, exist_ok=True)
    path = "perf/combat_bench" if name == "bench" else "first_minute/" + name
    return run(["godot", "--path", ".", "--audio-driver", "Dummy", "--fixed-fps", "60", "--max-fps", "0",
                *flags, f"res://tools/{path}.tscn", "--", *args],
               FIRST_LANG=lang, FIRST_OUT=str(output) if output else "")


def fields(log, tag):
    return [json.loads(s[len(tag)+1:]) for s in log.splitlines() if s.startswith(tag + " ")]


def trace(seed, policy, *args):
    log = scene("trace", ["--speed=1", "--chapter=1", "--route=0", "--build=route", "--gear=none",
                          "--guard=off", "--max-downs=3", "--max-sim-seconds=100", "--class=knight",
                          f"--seed={seed}", f"--policy={policy}"], *args)
    return fields(log, "TRACE")[0], fields(log, "COPY")


def perf():
    p99, boss = [], []
    for i in range(5):
        obs, _ = trace(*KNIGHTS[0])
        p99.append(obs["p99_us"])
        bench = scene("bench")
        boss.append(int(re.search(r"BENCH boss .*?elapsed_us=(\d+)", bench).group(1)))
        print("B12", i + 1, p99[-1], boss[-1], flush=True)
    return {"p99_us": p99, "boss_us": boss, "median_p99_us": statistics.median(p99),
            "median_boss_us": statistics.median(boss)}


def pace(out):
    run([sys.executable, "tools/measure_opening_pace.py", "--output", str(out), "--jobs", "4"])
    raw = json.loads(out.read_text())
    assert len(raw["cases"]) == 12
    for case in raw["cases"]:
        for a in case["attempts"]:
            h = a["active_enemy_histogram"]
            n = sum(h)
            a["mean"] = sum(i * count for i, count in enumerate(h)) / n
            a["peak"] = max(i for i, count in enumerate(h) if count)
            a["empty_pct"] = 100 * h[0] / n
    return raw


def rgb(path):
    with Image.open(path) as im:
        return np.asarray(im.convert("RGB"), dtype=np.int16)


def height(folder):
    actor = rgb(folder / "battle1.png")
    mask = rgb(folder / "mask.png")
    y, x = np.where(np.abs(actor - mask).max(axis=2) > 8)
    h = int(y.max() - y.min()) + 1
    return {"px": h, "pct": 100 * h / actor.shape[0], "bbox": list(map(int, [x.min(), y.min(), x.max(), y.max()]))}


def casts(ids, out):
    log = scene("visual", ["before"], out, SIZES[0])
    field = fields(log, "FIELD")[0]
    x, y, w, h = map(round, field)
    results = []
    for trick in ids:
        log = scene("visual", [trick], out, SIZES[0])
        assert fields(log, "FIELD")[0] == field
        samples = []
        for tick in range(0, 36, 2):
            a, b = [rgb(out / f"{name}-{tick:02d}.png")[y:y+h, x:x+w] for name in ("before", trick)]
            assert a.shape == b.shape == (h, w, 3)
            samples.append(int((np.abs(a-b).max(axis=2) > 8).sum()))
        peak = max(samples)
        results.append({"option": trick, "tick": 2 * samples.index(peak), "pixels": peak,
                        "pct": 100 * peak / (w*h), "samples": samples})
    return {"field": field, "max_channel_gt": 8, "options": results}


def audit(checks):
    # The integration suite is independent of the probe. Never infer passing tests.
    info = {"regression": None, "scripts": None, "web": None, "exit": None, "saves": []}
    mobile = run([sys.executable, "export/preflight_mobile.py"])
    info["mobile"] = mobile.count("[PASS]")
    info["sdk_off"] = "[PASS] Pre-Launch Fail-Closed SDK Flags" in mobile
    log = run([sys.executable, "export/release_audit.py"])
    info["i18n"] = ast.literal_eval(re.search(r"i18n stats: (.+)", log).group(1))
    info["mb"] = ast.literal_eval(re.search(r"Payload breakdown: (.+)", log).group(1))["estimated_pck_mb"]
    if checks:
        tests = (checks/"tests").read_text()
        info["regression"] = list(map(int, re.search(r"(\d+) tests, (\d+) failed, (\d+) broken", tests).groups()))
        info["scripts"] = tests.count("SCRIPT ERROR")
        info["web"] = list(map(int, re.findall(r"(?:pass|fail) (\d+)\s*$", (checks/"web").read_text(), re.M)))
        info["exit"] = dict(s.split() for s in (checks/"done").read_text().splitlines())
        if (checks/"saves").is_file():
            info["saves"] = [s for s in (checks/"saves").read_text().splitlines() if s.startswith(("RESTORED", "SAVED"))]
    return info


def measure(frames, checks):
    frames.mkdir(parents=True, exist_ok=True)
    result = {"commit": run(["git", "rev-parse", "HEAD"]), "engine": run(["godot", "--version"])}
    result["A1"] = sum((ROOT/f"data/story/{f}.tres").read_text().count("text_key =") for f in ("prologue", "l1_before"))
    result["B12"] = perf()
    print("Running original 12 cases", flush=True)
    result["pace"] = pace(frames/"pace.json")
    result["knight"] = [dict(seed=seed, policy=policy, **trace(seed, policy)[0]) for seed, policy in KNIGHTS]
    result["A2"] = fields(scene("intro", (), frames/"intro", SIZES[0]), "INTRO")[0]
    print("Opening", result["A2"], flush=True)
    result.update(B1={}, C2={}, C3={})
    for size, lang in itertools.product(SIZES, LANGS):
        path = frames / (lang + size)
        live, labels = trace(*KNIGHTS[0], path, size, lang)
        assert len(labels) == sum(2 if c["kind"].startswith("route_") else len(c["options"]) for c in live["cards"])
        if lang == LANGS[0]:
            result["B1"][size] = height(path)
        if size == SIZES[0]:
            result["C3"][lang] = labels
            result["C2"][lang] = [v["text"] for v in labels if re.search(
                r"[%％]|[-−－]\s*\d|受擊增加|take more damage|被ダメージ増", v["text"], re.I)]
        else:
            assert labels == result["C3"][lang]
        print("Rendered", lang, size, flush=True)
    ids = next(c["options"] for c in result["knight"][0]["cards"] if c["kind"] == "upgrade")
    result["C5"] = casts(ids, frames/"cast")
    result["boss"] = []
    for chapter in range(1, 7):
        log = scene("visual", [str(chapter)], frames/"boss", SIZES[0])
        result["boss"].append(next(s for s in log.splitlines() if s.startswith("BOSS ")))
    result["checks"] = audit(checks)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--frames", type=Path, help="Keep raw OpenGL frames outside the repository")
    parser.add_argument("--checks", type=Path, help="Include independent test logs (see validation README)")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        result = measure((args.frames or Path(tmp)).resolve(), args.checks)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n")
    print("commit", result["commit"])
    print("A1", result["A1"], "A2", result["A2"]["control"])
    print("B1", [b["px"] for b in result["B1"].values()], "B12", result["B12"]["median_p99_us"], result["B12"]["median_boss_us"])
    print("C5", [(s["option"], round(s["pct"], 3)) for s in result["C5"]["options"]])
    print("wrote", args.output)


if __name__ == "__main__":
    main()
