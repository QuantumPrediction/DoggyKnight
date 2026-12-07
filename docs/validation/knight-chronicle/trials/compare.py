"""Compare both packs' native observations with the first-save, tie and record contracts."""
import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageChops


def read(path):
    return json.loads(path.read_text())


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def hashes_of(data):
    return hashlib.sha256(json.dumps(data, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode()).hexdigest()


def write(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")


def inspect(old, new, summary):
    assert old["errors"] == new["errors"] == [], (old["errors"], new["errors"])
    assert old["engine"] == new["engine"] and old["display"] == new["display"] == "X11"
    assert old["renderer"] == new["renderer"] and old["size"] == new["size"]
    name, prior = new["case"], new["prior"]
    gameplay = ("wave_events", "choices", "forced_enemy_dispatches", "downs")
    for key in gameplay:
        assert old[key] == new[key], (name, key, old[key], new[key])
    assert len(old["observations"]) == len(new["observations"])
    tallies = {"edges": len(new["wave_events"]), "hud_observations": 0, "old_best_mismatches": 0,
               "new_best_mismatches": 0, "old_wrong_record_edges": 0, "new_wrong_record_edges": 0,
               "settlements": len(new["downs"]), "real_button_revives": 0, "real_button_retries": 0}
    expected_awards = []
    old_awards = []
    new_awards = []
    flags = [False, False]
    for before, now in zip(old["observations"], new["observations"]):
        immutable = ("event", "index", "attempt", "current", "cleared", "disk_best", "counters_visible")
        assert [before[k] for k in immutable] == [now[k] for k in immutable], (name, before, now)
        if name == "story":
            assert not now["counters_visible"] and before["banners"] == now["banners"]
            continue
        tallies["hud_observations"] += 1
        assert now["counters_visible"] and int(now["hud_wave"]) == now["current"]
        assert before["hud_wave"] == now["hud_wave"]
        if now["attempt"] == 1 and now["event"] == "start" and now["index"] == 1:
            prior = new["downs"][-1]["result"]["endless_best"]
            flags = [False, False]
        earned = max(now["cleared"], prior)
        assert earned == now["disk_best"]
        tallies["old_best_mismatches"] += int(int(before["hud_best"]) != earned)
        tallies["new_best_mismatches"] += int(int(now["hud_best"]) != earned)
        tag = [now["attempt"], now["event"], now["index"]]
        if now["event"] == "clear" and now["index"] == prior + 1:
            expected_awards.append(tag)
        for i, (obs, awards) in enumerate(((before, old_awards), (now, new_awards))):
            if obs["announced_record"] and not flags[i]:
                awards.append(tag)
                assert any(("紀錄" in text or "首" in text) for text in obs["banners"]), (name, obs)
            flags[i] = obs["announced_record"]
    if name != "story":
        tallies["old_wrong_record_edges"] = len([x for x in old_awards if x not in expected_awards]) + len([x for x in expected_awards if x not in old_awards])
        tallies["new_wrong_record_edges"] = len([x for x in new_awards if x not in expected_awards]) + len([x for x in expected_awards if x not in new_awards])
        assert tallies["new_best_mismatches"] == 0 and new_awards == expected_awards, (name, tallies, new_awards, expected_awards)
        expected_scores = {"first": [0,1], "tie": [3,4], "record": [4,5]}[name]
        assert [d["result"]["endless_wave"] for d in new["downs"]] == expected_scores
        assert [d["action"] for d in new["downs"]] == ["revive_button", "retry_button"]
        for d in new["downs"]:
            assert d["disk_best"] == d["result"]["endless_best"]
            if d["action"] == "revive_button":
                assert d["same_hud"] and d["wallet_after"] == d["wallet"] - d["result"]["revive_cost"]
                tallies["real_button_revives"] += 1
            else:
                tallies["real_button_retries"] += 1
    for key, value in tallies.items():
        summary[key] = summary.get(key, 0) + value
    return {**tallies, "old_record_banner_edges": old_awards, "new_record_banner_edges": new_awards,
            "expected_record_banner_edges": expected_awards,
            "matched_full_result_payloads": [hashes_of(d["result"]) for d in new["downs"]],
            "matched_disk_saves": [d["save_sha256"] for d in new["downs"]],
            "matched_tick_series": hashes_of(new["wave_events"])}


def frames(before, after, out):
    output = {}
    for width in [360, 390]:
        for stem, label in [("entered-four", "entry"), ("cleared-four", "clear")]:
            key = f"{width}-{stem}"
            pair = []
            observations = []
            output[key] = {}
            for build, folder in [("before", before), ("after", after)]:
                p = folder / f"tie-{width}"
                picture = p / f"{stem}.png"
                info = next(row for row in read(p / "replay.json")["pictures"] if row["id"] == stem)
                assert not info["choice"] and not info["pause"] and not any(v >= 9999 for v in info["damage_values"])
                if stem == "entered-four":
                    assert info["current"] == 4 and info["cleared"] == 3
                    assert info["best"] == ("4" if build == "before" else "3")
                    assert info["banner_opacity"] > .95 and info["banner_visible"]
                else:
                    assert info["current"] == info["cleared"] == 4 and info["best"] == "4"
                    assert info["banner_visible"] == (build == "after")
                    if build == "after":
                        assert info["banner_opacity"] > .95
                snap = Image.open(picture).convert("RGB")
                pair.append(snap)
                observations.append(info)
                measures = {"png": sha(picture), "pixels": hashlib.sha256(snap.tobytes()).hexdigest(), **info}
                if width == 360:
                    saved = out / f"{build}-{label}.webp"
                    snap.save(saved, "WEBP", lossless=True, method=6)
                    assert not ImageChops.difference(snap, Image.open(saved).convert("RGB")).getbbox()
                    measures.update(file=saved.name, webp=sha(saved))
                output[key][build] = measures
            diff = ImageChops.difference(*pair)
            assert diff.getbbox()
            output[key]["different_rgb_box"] = list(diff.getbbox())
            red, green, blue = diff.split()
            strongest_change = ImageChops.lighter(red, ImageChops.lighter(green, blue))
            output[key]["different_pixels"] = diff.width * diff.height - strongest_change.histogram()[0]
            assert observations[0]["best_rect_px"] == observations[1]["best_rect_px"]
    return output


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("before", "after", "out"):
        parser.add_argument(key, type=Path)
    args = parser.parse_args()
    args.out.mkdir(exist_ok=True)
    origins = [read(p / "origin.json") for p in (args.before, args.after)]
    assert origins[0]["probe"] == origins[1]["probe"] == sha(Path(__file__).with_name("trial.gd"))
    tallies, comparisons = {}, {}
    for build, root in [("before", args.before), ("after", args.after)]:
        cases = {p.parent.name: read(p) for p in sorted(root.glob("*/replay.json"))}
        assert len(cases) == 8
        # Keep all recorded reports, including the old display's wrong answers.
        (args.out / f"{build}-observations.json").write_text(json.dumps(cases, ensure_ascii=False, separators=(",",":")) + "\n")
    for name in ("first", "tie", "record", "story"):
        for width in (360,390):
            case = f"{name}-{width}"
            comparisons[case] = inspect(read(args.before / case / "replay.json"), read(args.after / case / "replay.json"), tallies)
    assert tallies["old_best_mismatches"] > 0 and tallies["old_wrong_record_edges"] > 0
    write(args.out / "checks.json", {"control": origins[0], "candidate": origins[1],
        "tallies": tallies, "cases": comparisons, "frames": frames(args.before,args.after,args.out)})
    print(tallies)


if __name__ == "__main__":
    main()
