"""Distinguish the rendered Golden Knight menu from the static iOS launch image."""
from pathlib import Path
import sys

import numpy as np
from PIL import Image


def has_title_controls(path: Path) -> bool:
    # StoryTheme fills at title.gd's two top shortcuts and the wide Start button.
    # Scan rows instead of fixed positions to tolerate the phone's safe insets,
    # translated text, display colour conversion and integer scale factors.
    with Image.open(path) as frame:
        if frame.width >= frame.height:
            return False
        pixels = np.asarray(frame.convert("RGB"), dtype=np.int16)[::3, ::3]
    h, w, _ = pixels.shape
    upper = pixels[:h // 4]
    lower = pixels[h // 2:9 * h // 10]
    green = np.max(np.abs(upper - [35, 61, 60]), axis=2) <= 10
    gold = np.max(np.abs(lower - [211, 170, 97]), axis=2) <= 12
    paired = (green[:, :w // 2].mean(axis=1) > .28) & (green[:, w // 2:].mean(axis=1) > .28)
    # A single full-width banner (for example on the revive screen) is not two buttons.
    paired &= green[:, 43 * w // 100:53 * w // 100].mean(axis=1) < .12
    wide = gold.mean(axis=1) > .47
    return bool(paired.sum() >= h * .014 and wide.sum() >= h * .014)


if __name__ == "__main__":
    sys.exit(0 if has_title_controls(Path(sys.argv[1])) else 3)
