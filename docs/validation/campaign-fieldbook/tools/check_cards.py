"""Compare the two pairs of native cards_probe.gd captures and record fingerprints."""
import argparse
import hashlib
import json
from pathlib import Path


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def compare(control, candidate):
    rows = []
    all_names = [0, 0]
    movement = [0, 0]
    seen = 0
    for width in (360, 390):
        file = f"cards-{width}.json"
        before, after = [json.loads((directory / file).read_text()) for directory in (control, candidate)]
        assert before["failures"] == after["failures"] == []
        assert before["actions"] == after["actions"]
        assert before["actions"]["rank"] == {"offer_ids": ["spin", "roll", "bark"], "spin": 3}
        assert before["actions"]["supply"]["after"] == [44, 100, 37]
        assert before["actions"]["lake"]["after"] == [100, 100, 47]
        assert before["actions"]["route"]["actual_route"] == "vanguard"
        assert [o["offer"] for o in before["offers"]] == [o["offer"] for o in after["offers"]] == [
            "rank", "evolution", "supply", "lake", "route"
        ]
        captures = {}
        for old, new in zip(before["offers"], after["offers"]):
            assert old["paused"] and new["paused"]
            assert old["observed_frames"] == new["observed_frames"] == 40
            assert old["cards"].keys() == new["cards"].keys()
            assert new["frames_different_from_open"] == 0
            seen += 40
            for index, offer in enumerate((old, new)):
                all_names[index] += sum(bool(card["accessible_name"]) for card in offer["cards"].values())
                movement[index] += offer["frames_different_from_open"]
            for card in new["cards"].values():
                assert card["accessible_name"] and card["accessible_description"]
            old_cards, new_cards = old["cards"], new["cards"]
            if new["offer"] == "rank":
                assert new_cards["轉圈"]["words"]["Badge/Text"] == "3級"
                assert new_cards["打滾"]["words"]["Badge/Text"] == "2級"
            if new["offer"] == "evolution":
                assert new_cards["暴衝"]["words"]["Badge/Text"] == "新招"
            if new["offer"] == "route":
                assert new_cards["守陣"]["words"]["Tone"] == "吠叫 · 滿級"
                assert new_cards["追擊"]["words"]["Tone"].endswith("0→1")
            if new["offer"] == "lake":
                assert "/merlin/" in old_cards["泡泡腳"]["option_icon"]
                assert "/lady_lake/" in new_cards["泡泡腳"]["option_icon"]
            if new["offer"] == "supply":
                assert new_cards["圍坐分享"]["words"]["Projection"] == "選後活力 100/100"
                assert new_cards["搬走補給"]["words"]["Projection"] == "選後活力 44/100"
            captures[new["offer"]] = [digest(control / old["capture"]), digest(candidate / new["capture"])]
        rows.append({"width": width, "actions": after["actions"], "captures_control_candidate_sha256": captures,
                     "probe_outputs_sha256": [digest(control / file), digest(candidate / file)]})
    return {"source": "Linux Godot 4.7.2 / GL Compatibility, five staged offers on a real opening arena per size",
            "widths": rows, "frames_sampled_per_version": seen,
            "frames_with_any_card_rectangle_different_from_first_sample": movement,
            "explicitly_named_cards_control_candidate": all_names}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("control", type=Path)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("summary", type=Path)
    options = parser.parse_args()
    result = compare(options.control, options.candidate)
    options.summary.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n")
    print("Matched", result["frames_sampled_per_version"], "snapshots per version;",
          result["explicitly_named_cards_control_candidate"], "explicitly named cards.")
