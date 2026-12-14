#!/usr/bin/env python3
"""Recheck the v1.1.0 follow-up with the unmodified first-minute bot and camera."""
import argparse
import itertools
import json
import statistics
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import measure as m

SEEDS = (1, 3, 7, 11, 19, 42)
CASES = list(itertools.product(("archer", "mage", "knight"), SEEDS))
VIEWS = list(itertools.product(m.STAGES, m.SIZES, m.LANGS))
EVIDENCE = m.ROOT / "docs/validation/flagship-rewards/metrics.json"


def require(ok, detail):
    if not ok:
        raise ValueError(detail)


def layout(task):
    stage, size, lang = task
    w, h = size.split("x")
    log = m.run(["godot", "--headless", "--fixed-fps", "60", "--max-fps", "0",
                 "--audio-driver", "Dummy", "--path", ".",
                 "res://tools/first_minute/flagship_layout.tscn", "--", stage],
                VW=w, VH=h, FIRST_LANG=lang)
    return parse_layout(task, log)


def parse_layout(task, log):
    stage, size, lang = task
    dims = size.replace("x", ", ")
    require(f"DIM ({dims})" in log and "SCRIPT ERROR" not in log, task)
    frames = m.fields(log, "FRAME")
    require(frames and all(m.fields(log, "VIS")[0][1:4]), task)
    return dict(stage=stage, viewport=size, locale=lang,
                commands=m.fields(log, "COMMANDS")[0],
                tactic=m.fields(log, "TACTIC")[0],
                entrance_overlap=[max(row[-1][i] for row in frames) for i in range(4)],
                clipping=log.count("CLIP "), projection=m.fields(log, "PROJECTION")[0],
                exit_warning="leaked at exit" in log)


def verify(data):
    def by_case(rows):
        result = {(r["hero"], r["seed"]): r["attempts"] for r in rows}
        require(len(rows) == len(result) == 18 and set(result) == set(CASES), "chapter cases")
        return result

    base = by_case(data["baseline"])
    now = by_case(data["chapter"])
    for key, attempts in now.items():
        def early(rows):
            return [(a["level_id"], a["victory"], a["time_sec"], a["damage_taken"]) for a in rows
                    if a["level_id"] in ("1-1", "1-2", "1-3")]
        require(len(early(attempts)) == 3 and early(base[key]) == early(attempts), (key, "1-1..3"))
        for i in range(1, 7):
            require(any(a["level_id"] == f"1-{i}" and a["victory"] for a in attempts), (key, i))
        require(any(a["level_id"].startswith("2-") for a in attempts), (key, "chapter 2"))
    for hero, limit in (("archer", 59), ("mage", 52), ("knight", 40)):
        runs = [[a for a in now[hero, seed] if a["level_id"] == "1-4"] for seed in SEEDS]
        damage = [r[0]["damage_taken"] for r in runs]
        wins = sum(r[0]["victory"] for r in runs)
        require(wins >= (6 if hero == "knight" else 5) and max(map(len, runs)) <= 2, hero)
        require(min(damage) >= 8 and statistics.median(damage) <= limit, damage)
        if hero == "knight":
            require(max(damage) <= 40 and min(r[0]["time_sec"] for r in runs) >= 55, hero)
        print(hero, wins, damage, statistics.median(damage))
    expected = {v: 3 if v[0] == "1-4" else 1 for v in VIEWS}
    for row in data["layout"]:
        key = row["stage"], row["viewport"], row["locale"]
        expected[key] -= 1
        visible, overlap, clip = row["tactic"]
        require(visible >= (659 if key[0] == "1-4" else data["previous_tactics"]["/".join(key)]), key)
        require(not (overlap or clip or any(row["entrance_overlap"]) or row["clipping"]), key)
        if "commands" in row:  # Historical geometry-only evidence predates the cue probe.
            check_commands(row)
        samples, marks, mismatches = row["projection"]
        require(samples > 0 and marks > 0 and mismatches == 0, (key, row["projection"]))
    require(not any(expected.values()), expected)
    print("54 unchanged opening stages, 42 layout combinations, 54 geometry probes. Pixels untested.")


def check_commands(row):
    checked, conflicts, overflow, _ = row["commands"]
    require(checked > 0, ("missing warnings", row))
    require(not conflicts and not overflow, ("danger instructions", row))


def paired_perf(old):
    """Run one old and one new trace per pair. Neither runner renders the HUD."""
    current = m.ROOT
    readings = {"old": [], "new": []}
    try:
        for i in range(5):
            for name, root in (("old", old.resolve()), ("new", current)):
                m.ROOT = root
                trace, _ = m.trace(7, "cautious")
                readings[name].append(trace["p99_us"])
                print(name, i + 1, trace["p99_us"], flush=True)
    finally:
        m.ROOT = current
    readings["median_ratio"] = statistics.median(readings["new"]) / statistics.median(readings["old"])
    return readings


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--replay", action="store_true", help="Run all bots and layout probes")
    group.add_argument("--render", type=Path, help="Render original 42 pixel comparisons to a new directory")
    group.add_argument("--paired-perf", type=Path, help="Imported old checkout for alternating p99 traces")
    parser.add_argument("--jobs", type=int, default=3)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    if args.paired_perf:
        paired = paired_perf(args.paired_perf)
        print(json.dumps(paired))
        if args.output:
            args.output.write_text(json.dumps(paired, indent=2) + "\n")
        require(paired["median_ratio"] <= 1.1, paired)
        return
    if args.render:
        dest = args.render.resolve()
        dest.mkdir(parents=True, exist_ok=False)
        rows = m.visibility(dest)
        (dest / "render.json").write_text(json.dumps(rows, indent=2) + "\n")
        require(len(rows) == 42, "missing view")
        for r in rows:
            check_commands(r)
            if r["stage"] == "1-4":
                require(r["tactic_frames"] >= 659, r)
            require(r["warning"] and r["warning"]["ink"] > 0 and not r["warning"]["covered"], r)
            require(not any(r["max_px"]) and not r["tactic_overlap"] and not r["tactic_clip"]
                    and not r["clipped_frames"], r)
        print("42 rendered views checked")
        return
    data = json.loads(EVIDENCE.read_text())
    if args.replay:
        data = {k: data[k] for k in ("baseline", "previous_tactics")}
        with ThreadPoolExecutor(args.jobs) as pool:
            data["chapter"] = list(pool.map(m.chapter, CASES))
            data["layout"] = list(pool.map(layout, VIEWS + [v for v in VIEWS if v[0] == "1-4"] * 2))
        if args.output:
            args.output.write_text(json.dumps(data, indent=2) + "\n")
    verify(data)


if __name__ == "__main__":
    main()
