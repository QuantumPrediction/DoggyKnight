#!/usr/bin/env python3
"""Measure rc17 or rc18 after Godot import. Requires an X display, Pillow and numpy."""
import argparse
import ast
from concurrent.futures import ThreadPoolExecutor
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
                              env=dict(os.environ, XDG_DATA_HOME=home, **env), cwd=ROOT, timeout=1800)
        if proc.returncode or "SCRIPT ERROR" in proc.stdout:
            raise RuntimeError(f"{args}: {proc.returncode}\n{proc.stdout[-2500:]}")
        return proc.stdout.strip()


def scene(name, args=(), output=None, size=None, lang="zh_TW"):
    flags = ["--rendering-driver", "opengl3", "--resolution", size] if size else ["--headless"]
    if not size and name in ("trace", "trace_still"):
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


def casts(ids, out, stage=1):
    log = scene("visual", ["before", str(stage)], out, SIZES[0])
    field = fields(log, "FIELD")[0]
    x, y, w, h = map(round, field)
    results = []
    for trick in ids:
        log = scene("visual", [trick, str(stage)], out, SIZES[0])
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


def leakage(tests):
    def count(pattern):
        match = re.search(pattern, tests)
        return int(match[1]) if match else 0
    if not re.search(r"\d+ tests, \d+ failed, \d+ broken", tests):
        raise ValueError("Missing suite summary")
    return {"objects": count(r"(\d+) ObjectDB instances"), "resources": count(r"(\d+) resources still")}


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
        info["leaks"] = leakage(tests)
        info["regression"] = list(map(int, re.search(r"(\d+) tests, (\d+) failed, (\d+) broken", tests).groups()))
        info["scripts"] = tests.count("SCRIPT ERROR")
        info["web"] = list(map(int, re.findall(r"(?:pass|fail) (\d+)\s*$", (checks/"web").read_text(), re.M)))
        info["exit"] = dict(s.split() for s in (checks/"done").read_text().splitlines())
        if (checks/"saves").is_file():
            info["saves"] = [s for s in (checks/"saves").read_text().splitlines() if s.startswith(("RESTORED", "SAVED"))]
    else:
        with tempfile.TemporaryDirectory() as d:
            engine = Path(d) / "verbose-godot"
            engine.write_text('#!/bin/sh\nexec godot --verbose "$@"\n')
            engine.chmod(0o700)
            tests = run(["tools/run_tests.sh"], TEST_TIMEOUT="1500", GODOT=str(engine))
        info["leaks"] = leakage(tests)
        info["regression"] = list(map(int, re.search(r"(\d+) tests, (\d+) failed, (\d+) broken", tests).groups()))
        info["scripts"] = tests.count("SCRIPT ERROR")
        web = run(["node", "--test", *map(str, sorted(ROOT.glob("tests/web/*.test.cjs")))])
        info["web"] = list(map(int, re.findall(r"(?:pass|fail) (\d+)\s*$", web, re.M)))
    info["leaked_items"] = [s for s in tests.splitlines()
                            if s.startswith(("Leaked instance:", "Resource still in use:"))]
    if sum(info["leaks"].values()) and not info["leaked_items"]:
        raise ValueError("Leak attribution requires a --verbose suite log")
    return info


FIXED = ["--speed=1", "--chapter=1", "--route=0", "--build=route", "--gear=none", "--guard=off",
         "--max-downs=3", "--max-sim-seconds=360"]
STAGES = ["1-4"] + [f"{chapter}-6" for chapter in range(1, 7)]


def extra_case(case):
    hero, seed, policy = case
    probe = "tools/first_minute/still" if policy == "still" else "tests/integration/opening_pace_probe"
    with tempfile.TemporaryDirectory() as tmp:
        report = Path(tmp) / "run.json"
        run(["godot", "--headless", "--path", ".", "--fixed-fps", "60", "--max-fps", "0",
             "--disable-render-loop", f"res://{probe}.tscn", "--", *FIXED, f"--class={hero}",
             f"--seed={seed}", "--policy=original", f"--report={report}"])
        result = json.loads(report.read_text())
        return dict(hero=hero, seed=seed, policy=policy, outcome=result["outcome"],
                    downs=result["downs"], attempts=result["attempts"])


def threats(pace_cases, details=None):
    cases = [("knight", seed, policy) for policy in ("still", "original") for seed in (1, 7, 19)]
    cases += [(h, s, "still") for h in ("archer", "mage") for s in (7, 19)]
    with ThreadPoolExecutor(4) as pool:
        trials = list(pool.map(extra_case, cases))
    output = []
    if details is not None:
        details.extend(trials)
    for case in trials + pace_cases:
        for a in case["attempts"]:
            row = {k: case[k] for k in ("hero", "policy", "seed", "downs", "outcome")}
            row.update({k: a[k] for k in ("level_id", "damage_taken", "time_sec", "stars", "victory")})
            output.append(row)
    return output


def entrance(task):
    root, stage, size, lang = task
    folder = root / (lang + size) / stage
    log = scene("visibility", [stage], folder, size, lang)
    rows = fields(log, "FRAME")
    (folder / "bounds.jsonl").write_text("".join(json.dumps(r) + "\n" for r in rows))
    ticks, seen, shot, done, warning = fields(log, "VIS")[0]
    if not rows or not seen or not done or not shot or not (folder / "entrance.png").is_file():
        raise ValueError((stage, size, lang, log[-550:]))
    maximum = [max(row[-1][i] for row in rows) for i in range(4)]
    # At the first visible warning after 75 ticks, measure actual ink beneath
    # lower controls, excluding every unchanged background pixel.
    sample = None
    if warning:
        a, b, c = [rgb(folder / (f + ".png")) for f in ("warning", "uncovered", "unmarked")]
        hud = np.abs(a-b).max(axis=2) > 8
        ink = np.abs(b-c).max(axis=2) > 8
        sample = dict(ink=int(ink.sum()), covered=int((hud & ink).sum()))
    visible, h1, clip = fields(log, "TACTIC")[0]
    return dict(commands=fields(log, "COMMANDS")[0], tactic_frames=visible, tactic_overlap=h1, tactic_clip=clip, stage=stage, viewport=size, locale=lang, frames=len(rows), max_px=maximum,
                full_seconds=ticks/60, clipped_frames=log.count("CLIP "), warning=sample)


def visibility(root):
    jobs = list(itertools.product([root], STAGES, SIZES, LANGS))
    with ThreadPoolExecutor(3) as pool:
        return list(pool.map(entrance, jobs))


def buttons(root):
    log = scene("results_run", [*FIXED, "--seed=7", "--policy=escape", "--class=knight", "--visit=first"],
                root, SIZES[0])
    if "FIRST true" not in log:
        raise ValueError(log[-500:])
    screens = []
    for size, lang in itertools.product(SIZES, LANGS):
        log = scene("buttons", [str(root)], root/(lang+size), size, lang)
        views = fields(log, "BUTTON")
        assert len(views) == 5
        screens.extend(dict(viewport=size, locale=lang, **view) for view in views)
    return screens


def layout_tests(result):
    rows = result["visibility"]
    first = [b for b in result["buttons"] if b["page"].startswith("1-")]
    others = [b for b in result["buttons"] if b["page"] in ("pause", "failure")]
    normal = [b for b in result["buttons"] if b["page"] == "ordinary"]
    return {"V1": len(rows) == 42 and all(max(r["max_px"]) == 0 for r in rows),
            "V2": len(rows) == 42 and all(r["full_seconds"] >= 1.5 and not r["clipped_frames"] for r in rows),
            "V4": len(first) == 12 and all(b["receipt"] and b["visible"] and not b["share"] for b in first),
            "V5": len(others) == 12 and all(b["receipt"] and b["visible"] for b in others),
            "V6": len(normal) == 6 and all(b["share"] and not b["receipt"] for b in normal)}


def chapter(task):
    hero, seed = task
    with tempfile.TemporaryDirectory() as tmp:
        report = Path(tmp) / "chapter.json"
        args = ["godot", "--headless", "--path", ".", "--fixed-fps", "60", "--max-fps", "0",
                "--disable-render-loop", "res://tests/integration/playthrough_bot.tscn", "--",
                *FIXED[:6], "--max-downs=6", "--max-sim-seconds=640", f"--class={hero}",
                f"--seed={seed}", "--policy=cautious", f"--report={report}"]
        p = subprocess.run(args, cwd=ROOT, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                           env=dict(os.environ, XDG_DATA_HOME=tmp), timeout=900)
        if not report.exists() or "SCRIPT ERROR" in p.stdout:
            raise RuntimeError((task, p.stdout[-1000:]))
        raw = json.loads(report.read_text())
        # Without --stop-after-chapter the stock bot goes on into chapter two.
        if p.returncode and not (p.returncode == 1 and raw["outcome"] in ("simulation_limit", "down_limit")):
            raise RuntimeError((task, p.returncode, raw["outcome"]))
        rows, counts = [], {}
        for a in raw["attempts"]:
            stage = a["level_id"]
            counts[stage] = counts.get(stage, 0) + 1
            rows.append(dict(attempt=counts[stage], **{k: a[k] for k in (
                "level_id", "victory", "damage_taken", "max_vigor", "time_sec", "kills", "hero_level")}))
        if not counts.get("1-4"):
            raise ValueError((task, counts))
        print(hero, seed, raw["outcome"], counts, flush=True)
        return dict(hero=hero, seed=seed, exit=p.returncode, outcome=raw["outcome"], attempts=rows)


def atlas(reference, frames=None):
    rows = fields(scene("atlas", (), frames, SIZES[0] if frames else None), "ATLAS")
    if frames:
        with Image.open(frames/"poses.png") as image:
            for i, row in enumerate(rows):
                x, y = i % 16 * 96, i // 16 * 96
                tile = image.crop((x, y, x+96, y+96)).convert("RGBA")
                row["rendered_pixels"] = int((np.asarray(tile)[:, :, 3] >= 128).sum())
                if not row["rendered_pixels"]:
                    raise ValueError(("Empty pose", row))
    if len(rows) < 128:
        raise ValueError("Incomplete atlas probe")
    by_key = {(r["sheet"], r["actor"], r["pose"]): r for r in reference or rows}
    coverage = {}
    for sheet in sorted({r["sheet"] for r in rows}):
        path = next(p for p in (ROOT/"assets/illustrated").glob(sheet+".*") if p.suffix in (".png", ".webp"))
        alpha = np.array(Image.open(path).convert("RGBA"))[:, :, 3] >= 128
        mask = np.zeros_like(alpha)
        for r in (r for r in rows if r["sheet"] == sheet):
            x, y, w, h = r["region"]
            mask[int(y):int(np.ceil(y+h)), int(x):int(np.ceil(x+w))] = True
            old = by_key[sheet, r["actor"], r["pose"]]
            def transform(row):
                region, draw = np.array(row["region"]), np.array(row["draw"])
                scale = draw[2:] / region[2:]
                return scale, draw[:2] - (region[:2] - [row["shift"], 0]) * scale
            scale, pos = transform(r)
            before, origin = transform(old)
            r["scale"] = scale.tolist()
            r["relative_scale_change"] = float(np.abs(scale / before - 1).max())
            r["drift"] = float(np.abs(pos - origin).max())
        coverage[sheet] = dict(total=int(alpha.sum()), covered=int((mask & alpha).sum()),
                               fraction=float((mask & alpha).sum() / alpha.sum()))
    return dict(poses=rows, coverage=coverage, compared=bool(reference))


def measure_chapter_and_art(result, reference, frames):
    ref = json.loads(reference.read_text()) if reference else None
    result["atlas"] = atlas(ref["atlas"]["poses"] if ref else None, frames/"atlas")
    tasks = list(itertools.product(("knight", "archer", "mage"), (1, 3, 7, 11, 19, 42)))
    with ThreadPoolExecutor(4) as pool:
        result["chapter"] = list(pool.map(chapter, tasks))


def measure(frames, checks, reference):
    frames.mkdir(parents=True, exist_ok=True)
    result = {"commit": run(["git", "rev-parse", "HEAD"]), "engine": run(["godot", "--version"])}
    result["A1"] = sum((ROOT/f"data/story/{f}.tres").read_text().count("text_key =") for f in ("prologue", "l1_before"))
    result["B12"] = perf()
    print("Running original 12 cases", flush=True)
    result["pace"] = pace(frames/"pace.json")
    print("Threats and first-visit run", flush=True)
    result["threats"] = threats(result["pace"]["cases"], result.setdefault("opening_detail", []))
    result["buttons"] = buttons(frames / "buttons")
    scene("trace_still", [*FIXED, "--seed=7", "--policy=original", "--class=knight"], frames / "still", SIZES[0])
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
    upgrades = result["knight"][0]["upgrades"]
    assert upgrades and not any(row["paused"] for row in upgrades)
    ids = list(dict.fromkeys(row["id"] for row in upgrades))
    result["C5"] = casts(ids, frames/"cast")
    result["F2"] = {"1-1": result["C5"]}
    for stage in (2, 3):
        result["F2"][f"1-{stage}"] = casts(ids, frames/f"cast{stage}", stage)
    print("Captured paired attacks", flush=True)
    result["boss"] = []
    for chapter in range(1, 7):
        log = scene("visual", [str(chapter)], frames/"boss", SIZES[0])
        result["boss"].append(next(s for s in log.splitlines() if s.startswith("BOSS ")))
    print("Measuring entrances", flush=True)
    result["visibility"] = visibility(frames / "visibility")
    result["layout"] = layout_tests(result)
    result["checks"] = audit(checks)
    measure_chapter_and_art(result, reference, frames)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path)
    parser.add_argument("--test-layout", type=Path, help="Assert V1/V2/V4/V5/V6 on a completed measurement")
    parser.add_argument("--frames", type=Path, help="Keep raw OpenGL frames outside the repository")
    parser.add_argument("--checks", type=Path, help="Include independent test logs (see validation README)")
    parser.add_argument("--reference", type=Path, help="Reference metrics for rendered pose alignment")
    args = parser.parse_args()
    if args.test_layout:
        checks = layout_tests(json.loads(args.test_layout.read_text()))
        for name, ok in checks.items():
            print(name, "PASS" if ok else "FAIL")
        sys.exit(0 if all(checks.values()) else 1)
    if not args.output:
        parser.error("--output required for a measurement")
    with tempfile.TemporaryDirectory() as tmp:
        default = args.output.with_name("baseline.json")
        ref = args.reference or (default if default != args.output and default.exists() else None)
        result = measure((args.frames or Path(tmp)).resolve(), args.checks, ref)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n")
    print("commit", result["commit"])
    print("A1", result["A1"], "A2", result["A2"]["control"])
    print("B1", [b["px"] for b in result["B1"].values()], "B12", result["B12"]["median_p99_us"], result["B12"]["median_boss_us"])
    print("C5", [(s["option"], round(s["pct"], 3)) for s in result["C5"]["options"]])
    print("wrote", args.output)


if __name__ == "__main__":
    main()
