"""Compare runtime observations and native 1-5, 5-6 and 6-5 frames from probe.gd."""
import argparse
import hashlib
import json
import math
import re
from collections import Counter
from pathlib import Path

from PIL import Image, ImageChops


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def overlap(a, b):
    x, y, w, h = a
    i, j, u, v = b
    return max(0, min(x + w, i + u) - max(x, i)) * max(0, min(y + h, j + v) - max(y, j))


def position_ok(item):
    return item["inside_page"] and item["before_tabs"] and item["beside_landscape"]


def read_take(folder):
    data = json.loads((folder / "journal.json").read_text())
    if data["display"].lower() != "x11" or data["errors"] or len(data["entries"]) != 72:
        raise ValueError("An X11 take with all 72 pages is required")
    return data


def right_image(item, target):
    if item["texture"] == target["texture"]:
        return True
    # The HUD and all actors still use their original regions. Only the two named journal cells
    # may discard the documented neighbouring sprite, at the original position and scale.
    crop_axis = {"shadow_wolf": (2, 284), "foxfire": (3, 276)}.get(target["id"])
    if not crop_axis:
        return False
    expected_sheet, original = target["texture"].split("@")
    actual_sheet, cropped = item["texture"].split("@")
    if expected_sheet != actual_sheet:
        return False
    original_rect = list(map(float, re.findall(r"[-.0-9]+", original)))
    cropped_rect = list(map(float, re.findall(r"[-.0-9]+", cropped)))
    axis, size = crop_axis
    restore_margin = [0., 0., 0., 0.]
    restore_margin[axis] = original_rect[axis] - size
    original_rect[axis] = size
    return cropped_rect == original_rect and item.get("margin", []) == restore_margin


def written_names(labels):
    names = []
    for label in labels:
        if label.get("node_name") == "PortraitCaption":
            names.append(label["text"].replace("\n", "").replace("\u200b", ""))
        else:
            names.extend(label["text"].splitlines())
    return names


def assess(data):
    tally = Counter()
    outcome = {}
    for page in data["entries"]:
        labels = page["labels"]
        art = page["portraits"]
        want = page["expected"]
        want_names = [enemy["name"] for enemy in want]
        have_names = written_names(labels)
        descriptions = [item["accessibility_name"] for item in art]
        valid_text = all(item["lines"] == item["visible_lines"] and
                         (item["wrapping"] != 0 or item["unwrapped_max_width"] <= item["usable_width"] + 0.01)
                         for item in labels)
        bounds = [item["bounds"] for item in art + labels]
        separate = all(overlap(rect, other) <= 0.1 for i, rect in enumerate(bounds) for other in bounds[i + 1:])
        key = (page["viewport"][0], page["room"])
        outcome[key] = {
            "expected_enemies": [enemy["id"] for enemy in want],
            "displayed": len(art),
            "names": have_names,
            "all_images": len(art) == len(want) and all(right_image(item, target) for item, target in zip(art, want)),
            "all_text": Counter(want_names) == Counter(have_names) and valid_text,
            "all_portraits_named_for_accessibility": descriptions == want_names,
            "labels_and_images_clear": all(position_ok(item) for item in art + labels) and separate,
            "one_name_per_image": len(labels) == len(art) == len(want) and have_names == want_names and all(
                len(want) == 1 or label.get("parent_name") == target["id"] for label, target in zip(labels, want)),
            "room_navigation": page["place_matches"] and page["room_selected"],
        }
        row = outcome[key]
        tally["expected_portraits"] += len(want)
        tally["shown_portraits"] += len(art)
        if len(want) > 2:
            tally["multi_enemy_pages"] += 1
            tally["multi_enemy_pages_with_individual_captions"] += int(row["one_name_per_image"])
        for measurement in ("all_images", "all_text", "labels_and_images_clear", "one_name_per_image",
                            "all_portraits_named_for_accessibility", "room_navigation"):
            tally[measurement] += int(bool(row[measurement]))
    tally["saves_identical"] = sum(v["save_before"] == v["save_after"] for v in data["visits"])
    tally["back_focused_and_lock_intact"] = sum(v["closed"] and v["return_focus"] and v["lock_gate_preserved"]
                                                for v in data["visits"])
    return dict(tally), outcome


def render_diff(name, before, after, page):
    if digest(before / name) == digest(after / name):
        return {"frame": name, "changed": 0, "outside_roster": 0, "outside_right_page": 0}
    left = Image.open(before / name).convert("RGB")
    right = Image.open(after / name).convert("RGB")
    difference = ImageChops.difference(left, right)
    red, green, blue = difference.split()
    mask = ImageChops.lighter(red, ImageChops.lighter(green, blue))
    x, y, w, h = page["page_bounds"]
    # The visible enemy section is on the right-hand page, between the title rule and the thumbnails.
    roster = (math.floor(x + w * 99 / 180), math.floor(y + h * 140 / 320),
              math.ceil(x + w * 176 / 180), math.ceil(y + h * 252 / 320))
    changed = mask.width * mask.height - mask.histogram()[0]
    inside = mask.crop(roster)
    outside = changed - (inside.width * inside.height - inside.histogram()[0])
    right_page = (roster[0], math.floor(y + h * 39 / 320), roster[2], roster[3])
    right_page_mask = mask.crop(right_page)
    outside_page = changed - (right_page_mask.width * right_page_mask.height - right_page_mask.histogram()[0])
    return {"frame": name, "size": list(left.size), "changed": changed, "outside_roster": outside,
            "roster_rect": list(roster), "outside_right_page": outside_page, "right_page_rect": list(right_page)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("control", type=Path)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    before = read_take(args.control)
    after = read_take(args.candidate)
    control_totals, control_pages = assess(before)
    new_totals, new_pages = assess(after)
    if set(control_pages) != set(new_pages):
        raise ValueError("unmatched pages")
    checks = {size: {} for size in (360, 390)}
    for (size, room), left in control_pages.items():
        right = new_pages[(size, room)]
        if left["expected_enemies"] != right["expected_enemies"]:
            raise ValueError(f"control and candidate enemy data diverge at {size} {room}")
        checks[size][room] = {
            "ids": right["expected_enemies"],
            "images_before": left["displayed"],
            "images_after": right["displayed"],
            "names_after": right["names"],
            "individually_captioned": right["one_name_per_image"],
            "all_accessibility_names": right["all_portraits_named_for_accessibility"],
            "all_images_names_clear": all(right[x] for x in ("all_images", "all_text", "labels_and_images_clear",
                                                             "room_navigation")),
        }
    both_frames = {x["file"] for x in before["frames"]} & {x["file"] for x in after["frames"]}
    if len(both_frames) != 6:
        raise ValueError("missing same-room native captures")
    indexed = {(entry["viewport"][0], entry["room"]): entry for entry in after["entries"]}
    diffs = []
    for name in sorted(both_frames):
        width, room = Path(name).stem.split("-", 1)
        frame = render_diff(name, args.control, args.candidate, indexed[int(width), room])
        frame.update({tag: digest(path / name) for tag, path in (("control_png", args.control),
                                                                 ("candidate_png", args.candidate))})
        diffs.append(frame)
    out = {"runtime": after["engine"], "display": after["display"], "control": control_totals, "candidate": new_totals,
           "sizes": checks, "frames": diffs, "control_visits": before["visits"], "candidate_visits": after["visits"],
           "raw_observations": {"control": digest(args.control / "journal.json"),
                                "candidate": digest(args.candidate / "journal.json")}}
    args.output.write_text(json.dumps(out, ensure_ascii=False, indent=2) + "\n")
    print(json.dumps({"control": control_totals, "candidate": new_totals, "frames": len(diffs)}, ensure_ascii=False))


if __name__ == "__main__":
    main()
