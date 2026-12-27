"""Make the six in-game loops from the original stereo takes (not shipped).
Run with the directory holding the six named WAVs. Requires ffmpeg, numpy, scipy.
Stereo transients and bass share a single phase-coherent attack envelope;
the player can raise them as danger rises without stacking a different tempo.
"""
from pathlib import Path
import argparse
import hashlib
import json
import subprocess

import numpy as np
from scipy import ndimage, signal

RATE = 44100
CUES = {
    # Output, source take, Traditional Chinese name, target stereo RMS in dBFS
    "title": ("sunrise", "初照圓桌", -20.0),
    "camp": ("hearth", "爐火旁的晚風", -22.0),
    "field": ("gallop", "迎風追麥浪", -20.5),
    "boss": ("storm", "黑橋交鋒", -19.0),
    "field_3": ("lake", "月落琉璃湖", -21.0),
    "boss_6": ("crown", "王冠與誓言", -19.0),
}


def decode(path):
    pcm = subprocess.check_output(["ffmpeg", "-v", "error", "-i", str(path),
                                   "-ac", "2", "-ar", str(RATE), "-f", "f32le", "-"])
    return np.frombuffer(pcm, "<f4").reshape(-1, 2)


def level(samples, target):
    # Light, slow stereo-linked levelling preserves dynamics within each phrase.
    mono_power = (samples ** 2).mean(axis=1)
    block = RATE // 10
    window = mono_power[:len(samples) // block * block].reshape(-1, block).mean(axis=1)
    contour = ndimage.gaussian_filter1d(window, sigma=13)
    gain = np.clip((window.mean() / np.maximum(contour, 1e-7)) ** .29, .63, 2.25)
    adjusted = samples * np.interp(np.arange(len(samples)), block * (np.arange(len(gain)) + .5), gain)[:, None]
    adjusted *= 10 ** (target / 20) / np.sqrt((adjusted ** 2).mean())
    return (.86 * np.tanh(adjusted / .86)).astype('f')


def loop(samples):
    # Match the end against the opening phrase at 10ms resolution, comparing
    # both harmonic colour and articulation. Join within the music, not at EOF.
    hop = RATE // 100
    width = 150
    def features(y):
        frames = np.lib.stride_tricks.sliding_window_view(y.mean(axis=1), 4096)[::hop]
        spectrum = abs(np.fft.rfft(frames * np.hanning(4096), axis=1))[:, 5:425]
        energy = np.log1p(np.linalg.norm(spectrum, axis=1))
        shape = np.sqrt(spectrum)
        shape /= np.maximum(np.linalg.norm(shape, axis=1)[:, None], 1e-8)
        return shape, energy
    first, env = features(samples[:RATE * 3])
    start = len(samples) - RATE * 11
    end, tail = features(samples[start:])
    def cost(i):
        colour = (first[:width] * end[i:i + width]).sum(axis=1)
        delta = np.abs(tail[i:i + width] - env[:width])
        return np.mean(.34 * delta - colour)
    offset = start + hop * min(range(len(end) - width), key=cost)
    n = width * hop
    a = np.linspace(0, np.pi / 2, n)[:, None]
    splice = samples[offset:offset+n] * np.cos(a) + samples[:n] * np.sin(a)
    return np.concatenate((samples[n:offset], splice)).astype('f')


def split_score(y):
    # Use the same temporal mask on both channels. At full strength the sum
    # reconstructs the source; quieter moments retain the tune but ease the pulse.
    def lowpass(hz):
        sos = signal.butter(2, hz, fs=RATE, output="sos")
        margin = RATE // 4
        return signal.sosfiltfilt(sos, np.pad(y, ((margin, margin), (0, 0)), mode="wrap"),
                                  axis=0)[margin:-margin].astype("f")
    bass = lowpass(190)
    attacks = y - lowpass(1800)
    power = (attacks ** 2).mean(axis=1)
    fast, slow = (ndimage.uniform_filter1d(power, n, mode="wrap") for n in (440, 6600))
    onset = np.clip((fast - slow) / (slow + 1e-6), 0, 1)
    mask = ndimage.uniform_filter1d(onset, 850, mode="wrap")[:, None]
    emphasis = .64 * bass + mask * (.44 * (y - bass) + .14 * attacks)
    return y - .65 * emphasis, emphasis


def encode(path, y, quality):
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", "2",
                    "-i", "-", "-map_metadata", "-1", "-c:a", "libvorbis", "-q:a", str(quality),
                    str(path)], input=y.astype("<f4").tobytes(), check=True)
    z = decode(path)
    assert abs(len(z) - len(y)) <= 128 and np.max(abs(z)) < .975
    return dict(seconds=round(len(z)/RATE, 4), frames=len(z), peak=round(float(np.max(abs(z))), 5),
                rms=round(float(np.sqrt(np.mean(z ** 2))), 5), seam_jump=round(float(np.max(abs(z[0]-z[-1]))), 6),
                sha256=hashlib.sha256(path.read_bytes()).hexdigest())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("takes", type=Path)
    parser.add_argument("--output", type=Path, default=Path(__file__).resolve().parents[2]/"assets/music")
    parser.add_argument("--cues", nargs="+", choices=CUES, default=list(CUES))
    args = parser.parse_args()
    manifest = args.output / "score_manifest.json"
    data = json.loads(manifest.read_text())
    for cue in args.cues:
        source, title, target = CUES[cue]
        path = args.takes / (source + ".wav")
        raw = decode(path)
        filtered = signal.sosfilt(signal.butter(2, 32, fs=RATE, btype="high", output="sos"), raw, axis=0)
        master = loop(level(filtered, target))
        row = dict(title=title, source="Original instrumental · Sound", sample_rate=RATE,
                   take_sha256=hashlib.sha256(path.read_bytes()).hexdigest())
        if cue.startswith(("field", "boss")):
            master, layer = split_score(master)
            row["pressure"] = encode(args.output / (cue + "_pressure.ogg"), layer, 2.8)
        row["core"] = encode(args.output / (cue + ".ogg"), master, 5)
        if "pressure" in row:
            assert row["pressure"]["frames"] == row["core"]["frames"]
        data[cue] = row
        print(cue, row["core"], flush=True)
    manifest.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    main()
