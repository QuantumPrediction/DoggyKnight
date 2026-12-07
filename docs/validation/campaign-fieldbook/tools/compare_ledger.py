"""Validate paired 360/390 chapter-six result cases and save lossless native frames."""
import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def compare(before, after):
    shared = ("case", "deltas", "owned_before", "owned_after", "actions", "safe")
    assert all(before[key] == after[key] for key in shared), after["case"]
    assert not before["labels"]
    assert after["action_safe"] and after["footer_readable"] and after["continue_stable_while_reading"]
    assert after["continue_position_span_all_100"][2:] == [0, 0]
    assert all(at == after["actions"][0][:2] for at in after["first_four_process_positions"])
    assert all(v["safe"] and v["on_receipt"] for v in after["labels"].values())
    text = {name: v["text"] for name, v in after["labels"].items()}
    assert text["EarnedSnacks"] == "零食 +33"
    assert text["SnackBreakdown"] == "途中 16 ＋ 過關 17"
    assert text["SnackBalance"] == "袋中零食 65"
    assert after["reported"]["item"] == before["reported"]["item"] == "moonstaff"
    assert text["RelicName"] == "月環法杖"
    assert text["RelicStatus"] == {"new": "新收藏", "duplicate": "重複收藏・已換星鐵", "capped": "重複收藏・星鐵已滿"}[after["case"]]
    assert all(after["reported"][key] == n for key, n in after["deltas"].items())
    assert (before["reported"] == after["reported"]) == (after["case"] != "capped")
    assert text["Coins"] == f"金幣 +{after['deltas']['coins']}"
    for key, title in (("shards", "星鐵"), ("gems", "寶石")):
        earned = after["deltas"][key]
        if earned:
            assert text[key.title()] == f"{title} +{earned}"
        else:
            assert key.title() not in text
    if after["case"] == "new":
        assert len({after["labels"][k]["rect"][1] for k in ("Coins", "Shards", "Gems")}) == 1


def save_render(source, destination):
    with Image.open(source) as shot:
        shot.save(destination, format="WEBP", lossless=True, method=6)
        with Image.open(destination) as output:
            assert output.convert("RGBA").tobytes() == shot.convert("RGBA").tobytes()
    return {"file": destination.name, "sha256": digest(destination)}


def run():
    parser = argparse.ArgumentParser()
    for name in ("before", "after", "old_pack", "new_pack", "out"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    evidence = {
        "method": "Two sizes and three staged chapter 6-6 result cases each. Real result scene and background; RNG seed 49 on the real guaranteed inventory grant. These inputs do not simulate a boss fight.",
        "engine": "4.7.2.stable.official.ed1daf0bf", "display": "Linux X11 / GL Compatibility / Mesa llvmpipe",
        "v23_pack_sha256": digest(args.old_pack), "candidate_pack_sha256": digest(args.new_pack),
        "probe_sha256": digest(Path(__file__).with_name("ledger_probe.gd")), "cases": [], "images": [],
    }
    for width in (360, 390):
        name = f"ledger-{width}.json"
        old = json.loads((args.before / name).read_text())
        new = json.loads((args.after / name).read_text())
        assert old["physical"] == new["physical"] == [width, 640 if width == 360 else 844]
        assert old["notch_simulated"] == new["notch_simulated"] == (width == 390)
        assert old["driver"] == new["driver"] == "X11"
        assert [r["case"] for r in old["cases"]] == [r["case"] for r in new["cases"]] == ["new", "duplicate", "capped"]
        for original, candidate in zip(old["cases"], new["cases"]):
            compare(original, candidate)
            for row, path in ((original, args.before), (candidate, args.after)):
                row["png_sha256"] = digest(path / row["filename"])
            evidence["cases"].append({"width": width, "kind": candidate["case"], "v23": original, "candidate": candidate})
    images = ((args.before, "boss-new-360.png", "boss-ledger-before.webp"),
              (args.after, "boss-new-360.png", "boss-ledger.webp"), (args.after, "boss-capped-360.png", "boss-ledger-full.webp"))
    for directory, name, filename in images:
        evidence["images"].append(save_render(directory / name, args.out / filename))
    (args.out / "boss-ledger.json").write_text(json.dumps(evidence, ensure_ascii=False, indent=2) + "\n")
    print(f"{len(evidence['cases'])} paired native cases passed")


if __name__ == "__main__":
    run()
