"""Compare four actual title-to-camp journeys between two exported game packs."""
import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def fingerprint(value):
    return digest(json.dumps(value, separators=(",", ":"), sort_keys=True, ensure_ascii=False).encode())


def frame_index(case):
    result = {}
    for path in sorted(case.glob("*.png")):
        with Image.open(path) as picture:
            result[path.stem] = {"png": digest(path.read_bytes()), "rgb": digest(picture.convert("RGB").tobytes()),
                                 "size": list(picture.size)}
    return result


def inputs(dirname):
    return {key: (dirname / (filename + ".sha256")).read_text().split()[0]
            for key, filename in (("pck", "pack"), ("probe", "probe"))}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("control", type=Path)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    old_inputs, new_inputs = map(inputs, (args.control, args.candidate))
    assert old_inputs["probe"] == new_inputs["probe"] and old_inputs["pck"] != new_inputs["pck"]
    out = {"control": old_inputs, "candidate": new_inputs, "comparator": digest(Path(__file__).read_bytes()),
           "method": "Official Godot 4.7.2 on Linux X11 using each Web PCK. A new knight enters by mouse through title and profession. Click the first offered card after its guard. Fast-defeat targetable enemies (9999 as in test_real_flow.gd); all drops, rewards, saves, choices and destinations are production. Touch swipe, wheel and real continue button on both reports. Two camera sizes; tall notch is simulated. No target players.", "cases": {}, "published_frames": {}, "failures": []}
    failures = out["failures"]
    for case in ["360-47","360-83","390-47","390-83"]:
        paths = [arg / case for arg in [args.control, args.candidate]]
        old, new = [json.loads((p / "run.json").read_text()) for p in paths]
        fields = ("seed","loot_seed","safe","notch","resolution","engine","display","renderer","offers","chosen",
                  "presses","accelerated_kills","reached_camp","notes")
        different = [k for k in fields if old[k] != new[k]]
        frames_old, frames_new = map(frame_index, paths)
        if different or not new["reached_camp"] or new["notes"] or len(old["rooms"]) != 2 or len(new["rooms"]) != 2:
            failures.append([case,"run",different,old["notes"],new["notes"]])
        if set(frames_old) != set(frames_new) or len(frames_new) != 7:
            failures.append([case,"missing frames"])
        record = {"resolution":new["resolution"], "safe":new["safe"], "notch":new["notch"], "seed":new["seed"],
                  "loot_seed":new["loot_seed"], "engine":new["engine"], "renderer":new["renderer"], "display":new["display"],
                  "choice_ids":new["chosen"], "actual_card_presses":len(new["presses"]), "full_offer_sha":fingerprint(new["offers"]),
                  "old_full_offer_sha":fingerprint(old["offers"]), "forced_damage_calls":new["accelerated_kills"],"arrived_at_camp":new["reached_camp"],
                  "old_frames":frames_old,"new_frames":frames_new,"rooms":[]}
        out["cases"][case] = record
        for before, after in zip(old["rooms"], new["rooms"]):
            raw, bank = after["result"], after["save"]
            earned, funds, bonus = raw["snacks_earned"], raw["snacks"], raw["snack_bonus"]
            coins = raw["equipment_reward"]["coins"]
            expected = {"EarnedSnacks": f"零食 +{earned}", "SnackBalance": f"袋中零食 {funds}",
                        "SnackBreakdown": f"途中 {earned-bonus} ＋ 過關 {bonus}", "Coins": f"金幣 +{coins}"}
            receipt = {k:v for k,v in after["receipt"].items() if v["first_view"]}
            row = {"room":after["level"],"earned":earned,"included_clear":bonus,"in_play":earned-bonus,"wallet":funds,"gold":coins,
                   "old_first_view_fields":before["receipt"],"first_view_fields":receipt,"action":after["action_text"],"old_action":before["action_text"],
                   "original_target":before["action_rect"],"target":after["action_rect"],"target_after_wheel":after["button_after_wheel"],
                   "old_footer_on_open":before["footer_first_view"],"new_footer_on_open":after["footer_first_view"],
                   "old_footer_after_finger":before["footer_after_finger"],"new_footer_after_finger":after["footer_after_finger"],
                   "new_footer_after_wheel":after["footer_after_wheel"],"old_finger_offset":before["finger_scroll_offset"],
                   "new_finger_offset":after["finger_scroll_offset"],"accidental_departures":after["accidental_departures"],
                   "result_before":fingerprint(before["result"]),"result_after":fingerprint(raw),
                   "save_before":fingerprint(before["save"]),"save_after":fingerprint(bank)}
            record["rooms"].append(row)
            if any(receipt.get(k,{}).get("text") != v for k,v in expected.items()):
                failures.append([case,after["level"],"first-view data mismatch",expected,receipt])
            dest = "進入營地" if raw["next_is_camp"] else "前往 1-2 麥田小徑"
            if (before["result"] != raw or before["save"] != bank or funds != after["in_memory_balance"]
                    or bank["snacks"] != funds or after["entry_balance"]+earned != funds or after["action_text"] != dest
                    or not after["action_in_safe"] or not after["footer_after_finger"] or not after["footer_after_wheel"]
                    or after["offset_reset_by_wheel"] != 0 or after["accidental_departures"] != 0
                    or not (before["action_rect"] == after["action_rect"] == after["button_after_finger"] == after["button_after_wheel"])):
                failures.append([case,after["level"],"ledger, destination or geometry check"])
    for label, folder in (("before", args.control), ("after", args.candidate)):
        src = folder / "360-47/1-2-first.png"
        dst = args.output / f"opening-victory-{label}.webp"
        with Image.open(src) as picture:
            rgb = picture.convert("RGB")
            rgb.save(dst,lossless=True,quality=85,method=6)
            with Image.open(dst) as written:
                assert written.convert("RGB").tobytes() == rgb.tobytes()
        out["published_frames"][dst.name] = {"source":digest(src.read_bytes()),"webp":digest(dst.read_bytes()),"rgb_lossless":True}
    (args.output / "opening-route.json").write_text(json.dumps(out, ensure_ascii=False, separators=(",",":"))+"\n")
    print("4 opening-route pairs;",len(failures),"failures",failures)
    return bool(failures)


if __name__ == "__main__":
    raise SystemExit(main())
