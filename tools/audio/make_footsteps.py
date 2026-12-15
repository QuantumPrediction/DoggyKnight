#!/usr/bin/env python3
"""Synthesize the biome footstep foley (v1.4 Phase 2).

Original procedural audio: filtered noise and damped sine bursts from a fixed
seed. No recordings or third-party samples. Re-running reproduces the same files.

    python3 tools/audio/make_footsteps.py            # writes assets/sfx/steps/step_<surface>.wav
"""
from __future__ import annotations

import sys
import wave
from pathlib import Path

import numpy as np

RATE = 22050
ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets" / "sfx" / "steps"


def envelope(n: int, attack: float, decay: float) -> np.ndarray:
    t = np.arange(n) / RATE
    return np.minimum(1.0, t / max(attack, 1e-4)) * np.exp(-t / decay)


def one_pole_low(x: np.ndarray, cutoff: float) -> np.ndarray:
    a = np.exp(-2.0 * np.pi * cutoff / RATE)
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc = (1.0 - a) * v + a * acc
        y[i] = acc
    return y


def high(x: np.ndarray, cutoff: float) -> np.ndarray:
    return x - one_pole_low(x, cutoff)


def band(x: np.ndarray, low_cut: float, high_cut: float) -> np.ndarray:
    return high(one_pole_low(x, high_cut), low_cut)


def tone(n: int, freq: float, decay: float, bend: float = 0.0) -> np.ndarray:
    t = np.arange(n) / RATE
    f = freq * (1.0 + bend * np.exp(-t / 0.012))
    return np.sin(2.0 * np.pi * np.cumsum(f) / RATE) * np.exp(-t / decay)


def grass(rng: np.random.Generator) -> np.ndarray:
    n = int(RATE * 0.085)
    rustle = band(rng.standard_normal(n), 1400.0, 6500.0) * envelope(n, 0.006, 0.022)
    thud = tone(n, 95.0, 0.018, 0.6) * 0.35
    return rustle * 1.6 + thud


def stone(rng: np.random.Generator) -> np.ndarray:
    n = int(RATE * 0.07)
    click = band(rng.standard_normal(n), 1800.0, 7000.0) * envelope(n, 0.001, 0.007)
    knock = tone(n, 210.0, 0.014, 0.9) * 0.8
    return click * 1.1 + knock


def wood(rng: np.random.Generator) -> np.ndarray:
    n = int(RATE * 0.11)
    hollow = tone(n, 165.0, 0.032, 0.5) + tone(n, 330.0, 0.018) * 0.4
    tap = band(rng.standard_normal(n), 700.0, 3200.0) * envelope(n, 0.001, 0.009)
    return hollow * 0.9 + tap * 0.7


def sand(rng: np.random.Generator) -> np.ndarray:
    n = int(RATE * 0.12)
    shush = band(rng.standard_normal(n), 500.0, 2600.0) * envelope(n, 0.016, 0.034)
    return shush * 2.0


def snow(rng: np.random.Generator) -> np.ndarray:
    n = int(RATE * 0.12)
    grains = rng.standard_normal(n) * (rng.random(n) > 0.55)
    crunch = band(grains, 900.0, 4200.0) * envelope(n, 0.01, 0.03)
    squeak = tone(n, 620.0, 0.03, -0.25) * 0.12
    return crunch * 2.2 + squeak


def water(rng: np.random.Generator) -> np.ndarray:
    n = int(RATE * 0.13)
    splash = band(rng.standard_normal(n), 900.0, 5200.0) * envelope(n, 0.008, 0.03)
    t = np.arange(n) / RATE
    blip = np.sin(2.0 * np.pi * np.cumsum(380.0 + 900.0 * t / 0.13) / RATE) * np.exp(-t / 0.03) * 0.4
    return splash * 1.5 + blip


SURFACES = {"grass": grass, "stone": stone, "wood": wood, "sand": sand, "snow": snow, "water": water}


def write(path: Path, samples: np.ndarray) -> None:
    peak = float(np.max(np.abs(samples))) or 1.0
    # Leave headroom: footsteps sit quietly under music and combat sounds.
    pcm = np.clip(samples / peak * 0.62, -1.0, 1.0)
    fade = min(64, len(pcm))
    pcm[-fade:] *= np.linspace(1.0, 0.0, fade)
    with wave.open(str(path), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes((pcm * 32767.0).astype("<i2").tobytes())


def main() -> int:
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else OUT
    out.mkdir(parents=True, exist_ok=True)
    for index, (name, make) in enumerate(SURFACES.items()):
        rng = np.random.default_rng(20261215 + index)
        target = out / f"step_{name}.wav"
        write(target, make(rng))
        print(f"{target.name}: {target.stat().st_size} bytes")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
