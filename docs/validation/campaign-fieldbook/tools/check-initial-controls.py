"""Verify both real-input runs and save the failure and two release frames."""
import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageChops


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def verify(folder, candidate):
    data = json.loads((folder / "inputs.json").read_text())
    assert data["display"] == "X11" and not data["errors"]
    assert [r["size"] for r in data["cases"]] == [[360, 640], [390, 844]]
    for row in data["cases"]:
        width = row["size"][0]
        picker, endless, story = row["selection"], row["endless_selection"], row["prologue"]
        assert row["notch"] == (width == 390)
        assert picker["reverse_outside"] == (0 if candidate else 6)
        assert picker["forward_outside"] == ([] if candidate else [6, 7, 8])
        assert picker["journal_over_picker"] == (not candidate)
        for sheet in [picker, endless]:
            assert sheet["role_facts"] == [
                ["knight", "100", "28", "王者之劍", "knight.webp"],
                ["mage", "75", "88", "星落術", "mage.webp"],
                ["archer", "85", "116", "疾風箭陣", "archer.webp"]]
            assert not sheet["quit_dialog"] and sheet["key_choice"] == "mage"
            assert sheet["pad_choice"] == ("archer" if candidate else "mage")
        assert picker["cancelled"] and picker["focus_restored"]
        assert endless["cancelled"] == endless["focus_restored"] == candidate
        assert story["story"] == "prologue" and story["page"] == story["hold"] == story["orphan_release"] == 0
        assert [story[k] for k in ["enter", "reveal", "space", "pad_a", "pointer", "touch"]] == (
            [1, 1, 2, 3, 4, 5] if candidate else [0, 0, 0, 0, 1, 2])
        assert story["typing_before_confirm"] == candidate and not story["typing_after_confirm"]
        assert story["focus_skip"] == story["prologue_completed"] == candidate
        for kind, record in [("class", picker), ("story", story)]:
            assert digest(folder / f"{kind}-{width}.png") == record["frame"]
    return data


def save_frame(source, target):
    raw = Image.open(source).convert("RGB")
    raw.save(target, "WEBP", lossless=True, method=6)
    decoded = Image.open(target).convert("RGB")
    assert raw.size == decoded.size and not ImageChops.difference(raw, decoded).getbbox()
    return {"file": target.name, "sha256": digest(target), "png_sha256": digest(source)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ["before", "after", "before-pack", "after-pack", "output"]:
        parser.add_argument("--" + name, type=Path, required=True)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    report = {
        "control_commit": "01e4bce7909bcb1a639f472a93fd0e9a051856e8",
        "control_pck_sha256": digest(args.before_pack), "candidate_pck_sha256": digest(args.after_pack),
        "probe_sha256": digest(Path(__file__).with_name("surface-input.gd")),
        "control": verify(args.before, False), "candidate": verify(args.after, True),
        "frames": [save_frame(folder / original, args.output / name) for folder, original, name in [
            (args.before, "class-360.png", "before-journal.webp"), (args.after, "class-360.png", "after-picker.webp"),
            (args.after, "story-360.png", "story.webp")]],
        "limits": ["X11, software GL and externally driven viewport events; no hardware pad, phone or target player.",
                   "Retained preliminary measurement failures: incorrect gallery node type, inherited cleared-state autoload, and an offscreen label midpoint. Final cases load independent profiles, inspect the actual CanvasLayer and tap visible parchment."],
    }
    (args.output / "checks.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n")
    print("INITIAL_CONTROLS_OK two viewports, both departures, six prologue gestures, three lossless game frames")


if __name__ == "__main__":
    main()

