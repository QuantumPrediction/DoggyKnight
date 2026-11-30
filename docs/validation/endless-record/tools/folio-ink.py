"""Measure space between live type and the painted inner rules in native PNGs.

python folio-ink.py <capture directory> <shipped texture> <result.json>
Requires NumPy and Pillow. Reports all cases even if one misses a threshold.
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image


def image(path):
    return np.asarray(Image.open(path).convert("RGB"), dtype=float)


def linear_card(source, width, height):
    # GL linear minification with half-texel centers, on the recorded screen rect.
    u = (np.arange(width) + 0.5) * source.shape[1] / width - 0.5
    v = (np.arange(height) + 0.5) * source.shape[0] / height - 0.5
    x, y = np.meshgrid(u, v)
    i, j = np.floor(x).astype(int), np.floor(y).astype(int)
    u, v = (x - i)[:, :, None], (y - j)[:, :, None]
    return ((1-u)*(1-v)*source[j, i] + u*(1-v)*source[j, i+1]
            + (1-u)*v*source[j+1, i] + u*v*source[j+1, i+1])


def measure(folder, source, row):
    name = row["device"] + "-" + row["case"]
    x, y, w, h = map(round, row["record_px"])
    frame = image(folder / (name + ".png"))[y:y+h, x:x+w]
    plate = linear_card(source, w, h)
    delta = np.max(np.abs(frame - plate), axis=2)
    labels = {item["path"].split("/")[-1]: item["rect_px"] for item in row["record_labels"]}
    # Inspect the horizontal rule across the writing field, away from the crest.
    left = round(labels["RecordStatus"][0]) - x
    right = round(sum(labels["RecordStatus"][::2])) - x
    red = np.median(plate[:, left:right, 0], axis=1)
    top = int(np.where(red[:h//8] >= 60)[0][-1])
    bottom = int(np.where(red[-h//8:] >= 60)[0][0] + h - len(red[-h//8:]))
    # A quiet strip inside the right edge checks alignment and texture identity.
    quiet = float(np.max(delta[h//8:-h//8, -30:-16]))
    extents = {}
    for label in ("RecordTitle", "RecordStatus"):
        lx, ly, lw, lh = map(round, labels[label])
        lx, ly = lx - x, ly - y
        # A 4/255 change accounts for antialiasing beyond the fully opaque strokes;
        # this is above the tolerated 2/255 reconstruction error in the blank strip.
        ink = np.nonzero(delta[ly:ly+lh, lx:lx+lw] >= 4)[0]
        extents[label] = [int(ly + ink.min()), int(ly + ink.max())]
    head = extents["RecordTitle"][0] - top - 1
    foot = bottom - extents["RecordStatus"][1] - 1
    return dict(case=name, inner_rules_y=[top, bottom], ink_y=extents,
                quiet_max_rgb_error=round(quiet, 3), top_clear_rows=head, bottom_clear_rows=foot,
                passed=quiet <= 2 and min(head, foot) >= 4)


def main():
    folder, asset, destination = map(Path, sys.argv[1:])
    source = image(asset)
    capture = json.loads((folder / "observations.json").read_text())
    rows = [measure(folder, source, r) for r in capture["records"] if r["case"] != "story"]
    result = dict(ink_rgb_threshold=4, inner_rule_median_red_threshold=60, required_clear_rows=4,
                  cases=rows, failed=sum(not r["passed"] for r in rows))
    destination.write_text(json.dumps(result, indent=2) + "\n")
    print("cases", len(rows), "failed", result["failed"], "minimum clear rows",
          min(r["top_clear_rows"] for r in rows), min(r["bottom_clear_rows"] for r in rows))
    return bool(result["failed"])


if __name__ == "__main__":
    sys.exit(main())
