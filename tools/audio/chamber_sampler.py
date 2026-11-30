"""Stereo sampler, percussion and circular chamber acoustics for the chapter score."""
import json
from fractions import Fraction
from functools import lru_cache

import numpy as np
from scipy import signal
from scipy.io import wavfile


RATE = 44100
PLUCKED = {"harp", "bell", "pizz", "timpani", "snare", "cymbal"}
# Each chair has a position across a moderately narrow stage. The source mics
# remain stereo. Mono playback keeps the direct sound from every chair.
CHAIRS = {
    "violin": -.25, "viola": -.08, "cello": .17, "bass": .08,
    "flute": -.23, "oboe": .16, "clarinet": -.12, "bassoon": .23,
    "horn": -.24, "trumpet": .15, "harp": -.38, "bell": .36,
    "pizz": .20, "timpani": .02, "snare": -.14, "cymbal": .26,
    "frame": -.08, "rim": .24, "shaker": -.31, "brush": .34, "water": .21,
}


def add_circular(dest, start, sound):
    start %= len(dest)
    first = min(len(sound), len(dest) - start)
    dest[start:start + first] += sound[:first]
    if first < len(sound):
        dest[:len(sound) - first] += sound[first:]


class Sampler:
    def __init__(self, bank):
        self.directory = bank.parent
        self.mapping = json.loads(bank.read_text())["instruments"]

    @lru_cache(maxsize=24)
    def source(self, family, index):
        entry = self.mapping[family][index]
        rate, pcm = wavfile.read(self.directory / entry["file"])
        divisor = float(2 ** (8 * pcm.dtype.itemsize - 1))
        x = pcm.astype(np.float32) / divisor
        if x.ndim == 1:
            x = np.column_stack((x, x))
        # Preserve the real breath, bow, and room predating the attack while
        # removing variable silence left at the start of the original takes.
        size = max(1, rate // 250)
        energy = np.sqrt((x[:len(x) // size * size] ** 2).reshape(-1, size * 2).mean(axis=1))
        first = np.flatnonzero(energy > max(energy.max() * .027, .00003))
        offset = max(0, (int(first[0]) - 2) * size) if first.size else 0
        x = x[offset:offset + 5 * rate].copy()
        x -= x.mean(axis=0)
        peak = np.max(np.abs(x))
        body = np.percentile(energy[energy > energy.max() * .15], 70)
        # Keep mallet and harp transients; compensate recording-level differences
        # among quiet, naturally played samples, not the written dynamics.
        gain = min(.76 / max(peak, .0001), .20 / max(body, .0001))
        x *= gain
        return rate, x

    @lru_cache(maxsize=88)
    def pitched(self, family, midi):
        entries = self.mapping[family]
        i = min(range(len(entries)), key=lambda j: abs(entries[j]["midi"] - midi))
        entry = entries[i]
        rate, sound = self.source(family, i)
        interval = midi - entry["midi"] + entry.get("tune_cents", 0) / 100
        ratio = Fraction(RATE / (rate * 2 ** (interval / 12))).limit_denominator(256)
        if ratio.numerator != ratio.denominator:
            sound = signal.resample_poly(sound, ratio.numerator, ratio.denominator, axis=0)
        return sound

    def voice(self, family, midi, seconds, gain, pan, rng):
        if family in ("frame", "rim", "shaker", "brush", "water"):
            sound = struck(family, midi, rng)
        else:
            source = self.pitched(family, midi)
            pluck = family in PLUCKED
            releases = {"pizz": .15, "harp": .48, "bell": .81, "timpani": .51,
                        "snare": .18, "cymbal": 1.12}
            release = releases.get(family, min(.16, .053 + seconds * .096))
            hold = int(seconds * RATE)
            length = min(len(source), max(8, hold + round(release * RATE)))
            sound = source[:length].copy()
            # Slightly start each bow, not a synthetic attack replacing it.
            edge = min(90, length)
            sound[:edge] *= np.linspace(0, 1, edge, dtype=np.float32)[:, None]
            if not pluck and length > RATE * .38:
                phase = np.linspace(0, np.pi, length, dtype=np.float32)
                sound *= (.92 + .095 * np.sin(phase + rng.uniform(-.28, .28)))[:, None]
            tail = min(length, max(1, round(release * RATE)))
            env = np.linspace(1, 0, tail, dtype=np.float32)
            sound[-tail:] *= (env * env * (3 - 2 * env))[:, None]
        mid = (sound[:, 0] + sound[:, 1]) * .5
        side = (sound[:, 0] - sound[:, 1]) * .31
        result = np.empty_like(sound)
        result[:, 0] = gain * ((1 - pan) ** .5 * mid + side)
        result[:, 1] = gain * ((1 + pan) ** .5 * mid - side)
        return result


def struck(family, midi, rng):
    """Original hand-percussion resonators; seeded individual strike variation."""
    times = {"frame": .54, "rim": .16, "brush": .30, "shaker": .15, "water": .46}
    t = np.arange(round(RATE * times[family]), dtype=np.float32) / RATE
    noise = rng.standard_normal(len(t), dtype=np.float32)
    if family == "frame":
        pitch = rng.uniform(73, 78)
        phase = 2 * np.pi * (pitch * t + 1.4 * (1 - np.exp(-27 * t)))
        tone = .43 * np.sin(phase) * np.exp(-9 * t)
        tone += .17 * np.sin(phase * 1.57) * np.exp(-15 * t)
        tone += .12 * signal.lfilter([.13], [1, -.87], noise) * np.exp(-49 * t)
    elif family == "rim":
        tone = sum(a * np.sin(2*np.pi*f*t) * np.exp(-d*t)
                   for a, f, d in ((.35, 870, 62), (.22, 1472, 87), (.09, 2260, 109)))
        tone += .10 * noise * np.exp(-180 * t)
    elif family == "water":
        root = 440 * 2 ** ((midi - 69) / 12)
        tone = .28 * np.sin(2*np.pi*(root*2 * t + .43*(1 - np.exp(-14*t)))) * np.exp(-13*t)
        tone += .15 * np.sin(2*np.pi*root*3.02*t) * np.exp(-19*t)
    else:
        low, high = (2600, 9300) if family == "shaker" else (1100, 6600)
        sos = signal.butter(2, [low, high], btype="bandpass", fs=RATE, output="sos")
        filtered = signal.sosfilt(sos, noise)
        speed = 56 if family == "shaker" else 19
        tone = .29 * filtered * np.exp(-speed * t) * (1 - np.exp(-280*t))
    fade = min(220, len(tone))
    tone[:35] *= np.linspace(0, 1, 35)
    tone[-fade:] *= np.linspace(1, 0, fade)
    return np.column_stack((tone, tone)).astype(np.float32)


def chamber(sound, decay, seed):
    """True circular reverberation: fold the preceding loop's ring into bar one."""
    rng = np.random.default_rng(seed)
    t = np.arange(round(decay * RATE), dtype=np.float32) / RATE
    direct = sound.mean(axis=1)
    for channel in range(2):
        noise = rng.standard_normal(len(t), dtype=np.float32)
        diffuse = signal.lfilter([.22], [1, -.78], noise)
        ir = diffuse * np.exp(-7.1*t/decay) * (1 - np.exp(-34*t))
        ir *= .20 / np.linalg.norm(ir)
        for ms, amp in ((13, .115), (24, .086), (42, .062), (66, .046), (91, .032)):
            index = round((ms + channel * (ms % 7 + 1)) * RATE / 1000)
            ir[index] += amp
        tail = signal.oaconvolve(direct, ir.astype(np.float32))
        sound[:, channel] += tail[:len(sound)]
        extra = tail[len(sound):]
        sound[:len(extra), channel] += extra
