"""Summarize live foreground geometry, retaining upper bounds and inspecting both revisions."""
import argparse
import hashlib
import json
from pathlib import Path


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    args = argparse.ArgumentParser()
    args.add_argument("control", type=Path)
    args.add_argument("candidate", type=Path)
    args.add_argument("output", type=Path)
    opt = args.parse_args()
    rows = []
    for width in (360, 390):
        for game in ("scroll", "wake", "fish"):
            files = [folder / f"{width}-{game}-foreground.json" for folder in (opt.control, opt.candidate)]
            old, new = (json.loads(f.read_bytes()) for f in files)
            assert old["size"] == new["size"] and old["seconds"] == new["seconds"] and old["activity"] == new["activity"] == game
            observations = {}
            for subject in old["observed"]:
                a, b = (scene["observed"][subject] for scene in (old, new))
                if subject in ("merlin", "goldie"):
                    assert a["alpha_bounds"] == b["alpha_bounds"], (width, game, subject)
                    get = lambda x: round(100 * x["bounding_box_fraction"], 4)
                    field = "sprite_alpha_bounding_box_area_intersecting_card_percent"
                elif subject == "merlin_quote":
                    assert a["text"] == b["text"] and a["box_with_tail"] == b["box_with_tail"] and all(x["showing"] and not x["plaque_overlap"] for x in (a, b))
                    get = lambda x: x["vertical_gap_including_tail"]
                    field = "quote_with_tail_gap_to_card_in_logical_pixels"
                elif subject == "knight_anchors":
                    assert [x["nominal_anchor"] for x in a] == [x["nominal_anchor"] for x in b]
                    get = lambda x: sum(h["covered_by_plaque"] for h in x)
                    field = "nominal_head_anchors_under_card_of_three"
                elif subject == "bowl":
                    assert a["point"] == b["point"]
                    get = lambda x: x["covered_by_plaque"]
                    field = "bowl_center_under_card"
                observations[subject] = {"measurement": field, "control": get(a), "candidate": get(b)}
            rows.append({"activity": game, "viewport_px": old["size"], "result_elapsed_sec": round(old["seconds"], 4), "control_raw_sha256": digest(files[0]), "candidate_raw_sha256": digest(files[1]), "features": observations})
    out = {"method": "One genuine high-score replay per game and viewport. The sprite measurement intersects its alpha bounding rectangle with the card rectangle, and therefore is not the precise percentage of a character's painted pixels. Knight heads and bowl are nominal anchor points.", "matched_cases": len(rows), "measurements": rows}
    with opt.output.open("x") as f:
        json.dump(out, f, ensure_ascii=False, indent=2)
        f.write("\n")


if __name__ == "__main__":
    main()
