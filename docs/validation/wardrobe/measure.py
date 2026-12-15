"""Read original Godot PNGs only. Compare a fixed character region, never sales intent."""
import argparse
import csv
import json
import sys
from pathlib import Path

from PIL import Image

LOOKS = ("default", "royal_coronation", "sakura_samurai", "starlight_astral")
# Logical hero box projected to phone pixels for the seed-7 staging in tools/wardrobe.
RECT = (68, 286, 180, 412)


def measure(root, dims, out):
    w, h = map(int, dims.split("x"))
    x, y = (w - 360) // 2, (h - 640) // 2
    box = tuple(v + delta for v, delta in zip(RECT, [x, y, x, y]))
    traces = []
    for look in LOOKS:
        lines = (root / f"{look}-{dims}" / "run.log").read_text().splitlines()
        trace, = [json.loads(line[7:]) for line in lines if line.startswith("PARITY ")]
        traces.append(trace)
    if any(trace != traces[0] for trace in traces):
        raise ValueError(f"Combat changed at {dims}")
    for pose in ("run", "hit", "ultimate"):
        counters = []
        for look in LOOKS:
            with Image.open(root / f"{look}-{dims}" / f"{pose}.png") as frame:
                if frame.size != (w, h):
                    raise ValueError(f"Wrong capture size {frame.size}")
                rgb = frame.convert("RGB").crop(box).tobytes()
            if look == "default":
                reference = rgb
                continue
            differences = [abs(a - b) for a, b in zip(reference, rgb)]
            counters.append(sum(max(differences[i:i+3]) >= 40 for i in range(0, len(differences), 3)))
        out.writerow([dims, pose, *counters])
        if min(counters) == 0:
            raise ValueError(f"No visible change at {dims} {pose}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("captures", type=Path, help="Unzipped wardrobe-preview artifact directory")
    root = parser.parse_args().captures
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(["resolution", "action", *LOOKS[1:]])
    for dimensions in ("360x640", "390x844"):
        measure(root, dimensions, writer)
