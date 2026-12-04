"""Compare camp_probe.gd output directories and the two PCKs that produced them."""
import argparse
import hashlib
import json
import struct
from pathlib import Path

BUTTONS = ("MinigameButton", "TrainingButton", "CompanionButton", "EquipmentButton", "ContinueButton")


def sha(path):
    with path.open("rb") as handle:
        return hashlib.file_digest(handle, "sha256").hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("control", "candidate", "control_pack", "candidate_pack", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    old, new = (json.loads(p.read_text()) for p in (args.control, args.candidate))
    expected = {f"{width}-c{ch}-stop{stop}" for width in (360, 390) for ch in range(1, 7) for stop in (1, 2)}
    notes = []
    rows = []
    for path, run in ((args.control,old), (args.candidate,new)):
        if run["display"].lower() != "x11":
            notes.append(f"{path.parent.name}: expected native X11")
        captures = 0
        for visit in run["rows"]:
            width = int(visit["id"].split("-")[0])
            for moment, digest in visit["picture"].items():
                shot = path.parent / (visit["id"] + "-" + moment + ".png")
                if not shot.exists() or sha(shot) != digest:
                    notes.append(f"{shot.name}: fingerprint mismatch")
                    continue
                with shot.open("rb") as handle:
                    header = handle.read(24)
                if (header[:8] != b"\x89PNG\r\n\x1a\n" or struct.unpack(">II", header[16:24]) != (width,640 if width==360 else 844)):
                    notes.append(f"{shot.name}: wrong portrait size")
                captures += 1
        if captures != 8:
            notes.append(f"{path.parent.name}: expected eight captures")
    controls = {item["id"]:item for item in old["rows"]}
    if (len(controls) != 24 or len(new["rows"]) != 24 or set(controls) != expected
            or {item["id"] for item in new["rows"]} != expected):
        raise ValueError("Incomplete or duplicated paired stops")
    for case in new["rows"]:
        name = case["id"]
        base = controls[name]
        for key in ("snapshot","cast","rank","departures","reached_room","expected_room","saved_after","result"):
            if case.get(key) != base.get(key):
                notes.append(f"{name}: changed {key}")
        d = case["settled"]
        if d["ContinueButton"]["note"] != case["expected_destination"] or case["departures"] != 1 or case["reached_room"] != case["expected_room"]:
            notes.append(f"{name}: destination")
        snack,vigor,maximum,satisfaction,_ = case["snapshot"]
        if (d["SnackBalance"] != str(snack) or d["VigorValue"] != f"{vigor}/{maximum}" or
                d["SatisfactionValue"] != f"{satisfaction}/100" or d["CompanionButton"]["note"] != f"{len(case['cast'])} 位在場"):
            notes.append(f"{name}: status")
        if case.get("result") and (not case["completed_focus"] or case["completed"]["MinigameButton"]["note"] != "今夜已完成"):
            notes.append(f"{name}: return")
        stable = all(case[when][b]["rect"] == d[b]["rect"] for when in ("first","early") for b in BUTTONS)
        if not stable:
            notes.append(f"{name}: moving touch targets")
        old_dy = base["early"]["ContinueButton"]["rect"][1] - base["settled"]["ContinueButton"]["rect"][1]
        rows.append({"id":name,"destination":case["expected_destination"],"reached":case["reached_room"],
                     "checkpoint_next_index":case["saved_after"],"wallet":snack,"vigor":d["VigorValue"],
                     "satisfaction":d["SatisfactionValue"],"activity":d["MinigameButton"]["title"],"availability":d["MinigameButton"]["note"],
                     "training":d["TrainingButton"]["note"],"guests":len(case["cast"]),"armory":d["EquipmentButton"]["note"],
                     "stable_all_five":stable,"v23_early_continue_y_delta_logic":old_dy,"after_play":case.get("result"),
                     "control_captures":base["picture"],"candidate_captures":case["picture"]})
    result = {"engine":new["engine"],"display":new["display"],
              "sha256":{"control_pck":sha(args.control_pack),"candidate_pck":sha(args.candidate_pack),
                        "control_raw":sha(args.control),"candidate_raw":sha(args.candidate),
                        "probe":sha(Path(__file__).with_name("camp_probe.gd"))},
              "protocol":"Production camp checkpoints for twelve stops, two Linux portrait sizes, six timed activity returns, actual mouse departure and save readback. 390 wide has a simulated notch.",
              "rows":rows,"rejected_wake_caption":new["rejected_long_wake_caption"],"control_failures":old["failures"],"candidate_failures":new["failures"],"mismatches":notes}
    args.output.write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n")
    print(f"{len(rows)} matched stops, {len(notes)} mismatches, {len(new['failures'])} candidate failures")
    return int(bool(notes or old["failures"] or new["failures"]))


if __name__ == "__main__":
    raise SystemExit(main())
