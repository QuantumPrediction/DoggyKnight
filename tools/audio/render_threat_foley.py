"""Render two original mono enemy tells from resonators and seeded friction noise.

Run with Python, NumPy and SciPy. No recordings, soundfonts or musical samples.
"""
import wave
from pathlib import Path

import numpy as np
from scipy import signal


RATE = 44_100
OUT = Path(__file__).resolve().parents[2] / "assets" / "sfx"


def clock(seconds):
    return np.arange(round(seconds * RATE)) / RATE


def contact(t, start, attack, decay):
    age = np.maximum(t - start, 0.0)
    return -np.expm1(-age / attack) * np.exp(-age / decay)


def friction(rng, t, low, high):
    sections = signal.butter(2, (low, high), fs=RATE, btype="bandpass", output="sos")
    noise = signal.sosfilt(sections, rng.standard_normal(len(t)))
    return noise / np.sqrt(np.mean(noise ** 2))


def straw_windup():
    """A haft rocks in a binding: light ferrule contact, heavier wooden knock."""
    rng = np.random.default_rng(219_041)
    t = clock(.213)
    body = np.zeros_like(t)
    wood_grain = friction(rng, t, 480, 2400)
    for start, weight, pitch in [(.002, .68, 1.09), (.078, 1.0, .97)]:
        age = np.maximum(t - start, 0.0)
        for hz, decay, gain in [(395, .024, .53), (754, .018, .56),
                                (1232, .014, .44), (2087, .008, .20)]:
            body += weight * gain * contact(t, start, .0014, decay) * np.sin(
                2 * np.pi * hz * pitch * age)
        body += weight * .20 * wood_grain * contact(t, start, .0015, .012)

    # Individual fibres catch on the wrapping between contacts and brush free.
    fibres = friction(rng, t, 1500, 4900)
    for start, gain, decay in [(.001, .15, .018), (.034, .23, .021),
                               (.053, .12, .016), (.095, .16, .023), (.124, .08, .016)]:
        body += gain * contact(t, start, .003, decay) * fibres
    return body


def bow_lock():
    """A gut bowstring comes under tension and settles against the archer's glove."""
    rng = np.random.default_rng(219_042)
    t = clock(.231)
    # The string rises with the draw and settles a little when the grip seats.
    hz = 870 + 350 * (1 - np.exp(-t / .061)) - 60 / (1 + np.exp(-((t - .113) / .006)))
    hz += 7 * np.sin(2 * np.pi * 27 * t) * np.exp(-t / .092)
    phase = 2 * np.pi * np.cumsum(hz) / RATE
    strain = np.interp(t, [0, .004, .031, .078, .098, .113, .146, .202, .231],
                       [0, .24, .54, .83, 1.0, .48, .22, .025, 0])
    fibre_slip = friction(rng, t, 55, 175)
    string = (.76 * np.sin(phase) + .26 * np.sin(2.005 * phase + .6)
              + .09 * np.sin(3.018 * phase + .3))
    body = strain * (1 + .10 * fibre_slip) * string
    thread_rasp = friction(rng, t, 1850, 4400)
    body += thread_rasp * (strain * .135 + .19 * contact(t, .001, .0016, .014))
    leather = friction(rng, t, 630, 1700)
    body += .29 * leather * contact(t, .099, .0018, .015)
    return body


def write_wav(name, samples):
    samples[:45] *= np.linspace(0, 1, 45)
    samples[-441:] *= np.linspace(1, 0, 441)
    samples *= .68 / np.max(np.abs(samples))
    pcm = np.rint(samples * 32767).astype("<i2")
    with wave.open(str(OUT / f"{name}.wav"), "wb") as f:
        f.setparams((1, 2, RATE, len(pcm), "NONE", "not compressed"))
        f.writeframes(pcm.tobytes())


if __name__ == "__main__":
    write_wav("straw_windup", straw_windup())
    write_wav("bow_lock", bow_lock())
