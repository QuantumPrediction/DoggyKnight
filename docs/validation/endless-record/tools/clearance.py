"""Measure actual status ink and inner frame colors in a captured native take."""
import argparse
import json
from pathlib import Path
from statistics import median

from PIL import Image

INK = (255, 220, 139)


def measure(card, bounds, labels):
    x, y, width, height = bounds
    # The bottom inner rule crosses this short strip, beyond the fixture's status copy.
    sample = range(int(width * 0.86), int(width * 0.88))
    rail = next(row for row in range(int(height * 0.87) + 1, height)
                if median(max(card.getpixel((column, row))) for column in sample) > 70)
    left, top, _, linesize = map(round, labels[-1]["rect_px"])
    status_x = range(max(0, left - x), int(width * 0.86))
    status_y = range(max(0, top - y), min(height, top - y + linesize))
    stroke_rows = [row for row in status_y if any(
        max(abs(c - target) for c, target in zip(card.getpixel((col, row)), INK)) <= 12
        for col in status_x)]
    bottom = max(stroke_rows) if stroke_rows else None
    rectangles = [label["rect_px"] for label in labels]
    return {
        "lines": len(labels),
        "font_boxes_inside": all(l >= x and t >= y and l + w <= x + width and t + h <= y + height
                                 for l, t, w, h in rectangles),
        "top_clearance_px": min(t-y for _, t, _, _ in rectangles),
        "bottom_clearance_px": min(y+height-t-h for _, t, _, h in rectangles),
        "bottom_inner_rule_card_row": rail,
        "last_status_ink_card_row": bottom,
        "empty_rows_before_inner_rule": None if bottom is None else rail - bottom - 1,
    }


def check(take, out):
    observations = json.loads((take / "observations.json").read_bytes())
    if not observations["native"] or observations["display"] != "X11":
        raise ValueError("A native X11 capture is required")
    rows = {}
    failed = []
    for obs in observations["records"]:
        if obs["case"] == "story":
            continue
        case = obs["device"] + "/" + obs["case"]
        bounds = [round(n) for n in obs["record_px"]]
        x, y, w, h = bounds
        with Image.open(take / (case.replace("/", "-") + ".png")) as im:
            row = measure(im.convert("RGB").crop((x, y, x+w, y+h)), bounds, obs["record_labels"])
        rows[case] = row
        gap = row["empty_rows_before_inner_rule"]
        if gap is None or gap < 2 or not row["font_boxes_inside"] or row["lines"] != 4:
            failed.append(case)
    out.write_text(json.dumps(rows, indent=2) + "\n")
    if len(rows) != 16 or failed:
        raise SystemExit("Invalid clearance in: " + ", ".join(failed))
    print("Validated native status ink and four label boxes in", len(rows), "cards.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("take", type=Path)
    parser.add_argument("out", type=Path)
    args = parser.parse_args()
    check(args.take, args.out)
