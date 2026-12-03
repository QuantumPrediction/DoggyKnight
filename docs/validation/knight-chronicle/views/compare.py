"""Verify matching exported game sessions and save lossless, unretouched in-game frames."""
import argparse
import gzip
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageChops


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def rows(path):
    with (path / "metrics.json").open() as source:
        report = json.load(source)
    assert report["display"] == "X11" and report["errors"] == []
    assert [row["window"] for row in report["cases"]] == [[360, 640], [390, 844]]
    assert "SCRIPT ERROR" not in (path / "run.log").read_text()
    for case in report["cases"]:
        files = [case["pause"][k] for k in ("pause", "paused_off", "guide")]
        files.extend([case["difficulty"]["sheet"], case["credits"]["sheet"]])
        for frame in files:
            picture = path / frame["name"]
            assert sha(picture) == frame["sha256"]
            with Image.open(picture) as image:
                assert list(image.size) == case["window"]
    return report


def contained(rect, safe):
    left, top, w, h = rect
    x, y, sw, sh = safe
    return x - 0.01 <= left and y - 0.01 <= top and left+w <= x+sw+0.01 and top+h <= y+sh+0.01


def different_icons(pause):
    return sum(a["icon_rgba_sha256"] != b["icon_rgba_sha256"] for a, b in zip(pause["on"], pause["off"]))


def displaced(samples):
    settled = samples[-1]
    return sum(a != settled for a in samples), max(
        abs(b[i] - target[i]) for a in samples for b, target in zip(a, settled) for i in range(4)
    )


def summary(row):
    p, d, c = row["pause"], row["difficulty"], row["credits"]
    return {
        "window": row["window"], "safe": row["safe"],
        "resume_first_and_settled": [p["first_24_button_rects"][i][0] for i in (0, -1)],
        "menu_changed_samples_and_max_delta_logical": displaced(p["first_24_button_rects"]),
        "difficulty_changed_samples_and_max_delta_logical": displaced(d["opening_rects"]),
        "settings_distinct_icon_pairs": different_icons(p),
        "settings_disk_after_saving": p["disk_off"], "level_chapter_profession": p["saved_chapter_level_role"],
        "guide_available_muted": [not b for b in p["muted"]["disabled"]],
        "keyboard_guide_back": p["guide_back"], "controller_guide_back": p["pad_back"],
        "battle_time_before_after_guide_back": [p["before_guide_back"]["time_sec"], p["after_guide_back"]["time_sec"]],
        "input_hints": p["input_hints"], "difficulty_initial_focus": d["initial_focus"],
        "difficulty_tabs_outside_of_9": d["outside"], "difficulty_escape_closes": d["back_closed"],
        "credits_initial_focus": c["entry_focus"], "credits_page_down": [c["page_down_before"], c["page_down_after"]],
        "credits_shoulder_reading": [c["pad_page_before"], c["pad_page_after"], c["pad_page_return"]],
        "credits_held_at_frame_0_180_241": c["hold"], "credits_after_release": c["after_release"],
        "credits_returned_to_title": c["returned_to_title"],
        "credits_roll": [c.get("roll_clicked"), c.get("roll_after_wait")],
        "credits_index_licenses_team": [c.get("index_to_licenses"), c.get("index_to_team")],
    }


def verify(old, new):
    assert old["safe"] == new["safe"]
    for row in (old, new):
        p, d, c = row["pause"], row["difficulty"], row["credits"]
        assert [p["level"], p["role"]] == ["1-2", "archer"]
        assert p["initial_focus"] == "ResumeButton" and p["ducked"] and p["resumed"]
        assert p["all_on"] == [True] * 3 and p["all_off"] == p["disk_off"] == [False] * 3
        assert not p["music_off_playing"] and p["saved_chapter_level_role"] == [1, 1, "archer"]
        expected_sounds = [("straw_windup", "straw_windup.wav", -4.0), ("bow_lock", "bow_lock.wav", -7.0)]
        assert [(x["cue"], x["resource"], x["gain_db"]) for x in p["guide_replays"]] == expected_sounds
        assert all(x["playing"] for x in p["guide_replays"])
        assert all(not x["playing"] for x in p["muted"]["cards"])
        assert all(contained(x["rect"], row["safe"]) for x in p["on"] + p["off"] + [d["normal"], d["hard"], c["close"]])
        assert all(c["license_checks"]) and c["returned_to_title"] and d["open"]
    a, b = old["pause"], new["pause"]
    assert different_icons(a) == 0 and different_icons(b) == 3
    assert displaced(a["first_24_button_rects"])[0] > 0
    assert displaced(b["first_24_button_rects"]) == (0, 0.0)
    assert any(label[0] == "1-2 麥田小徑 · 弓箭手" for label in b["labels"])
    assert all(x["accessible"] == x["text"] for x in b["on"] + b["off"])
    assert a["muted"]["disabled"] == [True, True] and b["muted"]["disabled"] == [False, False]
    assert not a["guide_back"]["pause_visible"] and b["guide_back"]["pause_visible"]
    assert b["guide_back"]["ducked"] and not b["guide_back"]["guide_audio_playing"]
    assert a["after_guide_back"]["time_sec"] > a["before_guide_back"]["time_sec"]
    assert b["before_guide_back"] == b["after_guide_back"]
    assert b["guide_back"]["focus"] == "GuideButton"
    assert a["pad_back"]["guide"] and b["pad_back"] == {"pause": True, "guide": False, "focus": "GuideButton"}
    hints = b["input_hints"]
    assert hints["keyboard"] == hints["keyboard_again"] and len(set(hints.values())) == 3
    assert b["tab_outside"] == 0
    for audible, muted in zip(b["guide_replays"], b["muted"]["cards"]):
        assert audible["poses"] == muted["poses"] and len(audible["poses"]) == 3
        assert len(set(json.dumps(pose, ensure_ascii=False) for pose in audible["poses"])) == 3
    assert b["guide_replays"][0]["poses"] != b["guide_replays"][1]["poses"]
    a, b = old["difficulty"], new["difficulty"]
    assert a["outside"] == 9 and not a["back_closed"] and not a["initial_focus"]
    assert b["initial_focus"] == "NormalButton" and b["outside"] == 0 and b["back_closed"]
    assert displaced(b["opening_rects"]) == (0, 0.0)
    assert a["logo_over_briefing"] and not b["logo_over_briefing"] and b["logo_after_dismiss"]
    assert all(contained(label[2], new["safe"]) for label in b["labels"])
    assert any("第二章 圓桌騎士 · 法師" in label[0] for label in b["labels"])
    assert {"本章已得 5 / 18 星", "本章已得 1 / 18 星", "小怪活力 ×1.8 · 頭目 ×1.45\n傷害 ×1.75 · 預警時長 80%",
            "過關獎勵\n金幣 ×1.25 · 零食 ×1.5"} <= {label[0] for label in b["labels"]}
    a, b = old["credits"], new["credits"]
    assert a["page_down_before"] == a["page_down_after"] and a["hold"][-1] > a["hold"][0]
    assert b["page_down_after"] > b["page_down_before"] and len(set(b["hold"])) == 1
    assert b["pad_page_after"] > b["pad_page_before"] and b["pad_page_return"] == 0
    assert b["roll_after_wait"][1] == b["roll_clicked"][1]
    assert b["index_to_licenses"][1] > 0 and b["index_to_team"][1] == 0


def lossless_frame(source, destination):
    with Image.open(source) as loaded:
        rgb = loaded.convert("RGB")
    rgb.save(destination, "WEBP", lossless=True, method=6)
    with Image.open(destination) as decoded:
        assert decoded.size == rgb.size and not ImageChops.difference(rgb, decoded.convert("RGB")).getbbox()
    return {"file": destination.name, "sha256": sha(destination), "capture_png_sha256": sha(source)}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    for name in ("control", "candidate", "control-pack", "candidate-pack", "output"):
        p.add_argument("--" + name, type=Path, required=True)
    args = p.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    old, new = rows(args.control), rows(args.candidate)
    assert sha(args.control_pack) == "805b89cf7cc4cbcff9a41866fd89a3325b963ef0f93e1ccee3be242ce2079d64"
    for a, b in zip(old["cases"], new["cases"]):
        verify(a, b)
    checks = {
        "control_source": "fe4fa1da1603e55fa3f637e5178fda3f21b927b1",
        "control_pack_sha256": sha(args.control_pack), "candidate_pack_sha256": sha(args.candidate_pack),
        "engine": new["engine"], "display": new["display"], "renderer": new["renderer"],
        "probe_sha256": sha(Path(__file__).with_name("input.gd")), "comparator_sha256": sha(Path(__file__)),
        "method": "The same exported-game probe opens three real saved adventures per viewport via title buttons: a returning archer at 1-2, an unlocked difficulty choice and the sixth chapter homecoming. The two releases share all inputs and fixture values. Pointer, keyboard and virtual pad actions are dispatched to the viewport. Held mouse at scroll body for 242 fixed 60 Hz updates. Both original warning WAVs tracked with Dummy audio output.",
        "control": [summary(row) for row in old["cases"]],
        "candidate": [summary(row) for row in new["cases"]], "frames": [],
        "limits": ["390x844 uses simulated notch in Linux, no physical phone or controller.",
                   "Original audio streams, gain and playing state were recorded. No listening panel or performance rating.",
                   "End-screen path resumes a real completed chapter six checkpoint. This probe did not play through all six chapters."],
    }
    for tag, run in [("before-", args.control), ("", args.candidate)]:
        for name, suffix in [("pause", "pause"), ("switches-off", "settings-off"), ("guide", "sound-guide"), ("difficulty", "difficulty"), ("credits", "credits")]:
            checks["frames"].append(lossless_frame(run / f"360-{suffix}.png", args.output / f"{tag}{name}.webp"))
        (args.output / (("control" if tag else "candidate") + "-input.json.gz")).write_bytes(
            gzip.compress((run / "metrics.json").read_bytes(), compresslevel=9, mtime=0))
    (args.output / "checks.json").write_text(json.dumps(checks, ensure_ascii=False, indent=2) + "\n")
    print("Two releases, six ordinary returns in each, twenty rendered frames, ten lossless public selections.")


if __name__ == "__main__":
    main()
