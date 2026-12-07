#!/usr/bin/env python3
"""Render the game's independently written chapter scores, with NumPy, SciPy and FFmpeg.

python3 tools/audio/fetch_performance_samples.py ../score-samples
python3 tools/audio/render_chapter_scores.py --bank ../score-samples/bank.json --jobs 2
Pass one or more cue IDs to rebuild selected cues. Use --output for an isolated rebuild.
"""
import argparse
from concurrent.futures import ProcessPoolExecutor
from dataclasses import dataclass
import json
import math
from pathlib import Path
import re
import subprocess
import tempfile

import numpy as np

from chapter_scores import SCORES, TWO_DRAGONS
from chamber_sampler import RATE, CHAIRS, Sampler, add_circular, chamber


ROOT = Path(__file__).resolve().parents[2]
MUSIC = ROOT / "assets/music"
PITCHES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
CHORDS = {"": (0, 4, 7), "m": (0, 3, 7), "5": (0, 7, 12),
          "7": (0, 4, 7, 10), "m7": (0, 3, 7, 10), "maj7": (0, 4, 7, 11),
          "6": (0, 4, 7, 9), "m6": (0, 3, 7, 9),
          "sus2": (0, 2, 7), "sus4": (0, 5, 7), "dim": (0, 3, 6),
          "add9": (0, 4, 7, 14), "m9": (0, 3, 7, 10, 14)}
MAX_PRESSURE = 10 ** (-3 / 20)


def pitch_class(spelling):
    return (PITCHES[spelling[0]] + spelling.count("#") - spelling.count("b")) % 12


def midi(spelling):
    name, octave = re.fullmatch(r"([A-G][#b]?)(-?\d+)", spelling).groups()
    return pitch_class(name) + 12 * (int(octave) + 1)


def near(pitch, target):
    return int(pitch + 12 * math.floor((target - pitch + 6) / 12))


@dataclass
class Chord:
    root: int
    notes: tuple
    bass: int

    @classmethod
    def read(cls, symbol):
        name, quality, bass = re.fullmatch(r"([A-G][#b]?)([^/]*)(?:/([A-G][#b]?))?", symbol).groups()
        return cls(pitch_class(name), CHORDS[quality], near(pitch_class(bass or name), 43))

    def at(self, index, root_target):
        return (near(self.root, root_target) + self.notes[index % len(self.notes)]
                + 12 * (index // len(self.notes)))


def melody(text, bar_length):
    result = []
    for bar in text.split("|"):
        notes, onset = [], 0.0
        for token in bar.split():
            spelling, _, duration = token.partition(":")
            length = float(duration or "1")
            if spelling != "_":
                notes.append((onset, midi(spelling), length))
            onset += length
        if onset > bar_length or not notes:
            raise ValueError(f"Invalid {bar_length}-eighth bar: {bar}")
        result.append(notes)
    if len(result) != 4:
        raise ValueError("Each written phrase must have four bars")
    return result


def pattern(text):
    result = []
    for token in text.split():
        onset, index, length = token.split(":")
        result.append((float(onset), int(index), float(length)))
    return result


def strokes(text):
    result = []
    for token in text.split():
        family, _, placement = token.partition(":")
        onset, _, level = placement.partition("@")
        result.append((family, float(onset), float(level)))
    return result


class Performance:
    def __init__(self, cue, name, bank):
        self.cue = cue
        self.eighth = 30 / cue.bpm
        self.meter = sum(cue.grouping)
        self.bars = len(cue.form.split()) * 4
        count = round(RATE * self.eighth * self.meter * self.bars)
        self.base = np.zeros((count, 2), np.float32)
        self.pressure = np.zeros_like(self.base)
        self.seed = 31007 + sum(i * ord(c) for i, c in enumerate(name, 1))
        self.rng = np.random.default_rng(self.seed)
        self.sampler = Sampler(bank)
        self.boss = name.startswith("boss")
        self.accents = np.concatenate(([0], np.cumsum(cue.grouping)[:-1])).tolist()

    def play(self, dest, family, note, start, duration, gain, pan_offset=0):
        rng = self.rng
        time = start * self.eighth + rng.uniform(-.005, .006)
        pan = np.clip(CHAIRS[family] + pan_offset + rng.uniform(-.035, .035), -.65, .65)
        sound = self.sampler.voice(family, int(note), duration * self.eighth,
                                   gain * rng.uniform(.95, 1.04), float(pan), rng)
        add_circular(dest, round(RATE * time), sound)

    def line(self, voice, notes, at, gain, counter=False):
        for index, (onset, note, length) in enumerate(notes):
            accent = 1.06 if onset in self.accents else .96
            # Lean into an ascending note, then breathe at the end of the line.
            if index and note - notes[index - 1][1] >= 4:
                accent *= 1.06
            gate = .86 if index == len(notes) - 1 else .96
            self.play(self.base, voice, note, at + onset + (.045 if counter else 0),
                      length * gate, gain * accent, .15 if counter else .04)

    def arrange(self):
        c, beats = self.cue, self.meter
        bass, pluck, inner, answer = c.palette
        foundation = pattern(c.bass_line)
        pulses = [pattern(c.pulse), pattern(c.alternate)]
        percussion = strokes(c.percussion)
        for section, row in enumerate(c.form.split()):
            letter, solo, density, dynamic = row.split(":")
            density, dynamic = int(density), float(dynamic)
            phrase = c.phrases[letter]
            lead_bars = melody(phrase.tune, beats)
            answer_bars = melody(phrase.answer, beats) if phrase.answer else None
            chords = [Chord.read(symbol) for symbol in phrase.chords.split()]
            if len(chords) != 4:
                raise ValueError(f"Expected four chords in {c.title} phrase {letter}")
            for position, chord in enumerate(chords):
                bar = section * 4 + position
                at = beats * bar
                # A four-bar contour puts a small breath before a section changes.
                dynamic_bar = dynamic * (1, 1.012, 1.04, .98)[position]
                self.line(solo, lead_bars[position], at, .87 * dynamic_bar)
                if answer_bars:
                    answering_voice = "violin" if c is TWO_DRAGONS and solo == "horn" else answer
                    self.line(answering_voice, answer_bars[position], at, .54 * dynamic_bar, True)
                for index, (onset, degree, duration) in enumerate(foundation):
                    if density == 1 and index:
                        continue
                    pitch = chord.bass if degree == 0 else near(chord.at(degree, 44), chord.bass + 4)
                    self.play(self.base, bass, pitch, at + onset, duration * (1.19 if density == 1 else .95),
                              dynamic_bar * (.41 if index == 0 else .32), -.04)
                pulse = pulses[int((letter in ("b", "Z") and position % 2 == 0) or
                                   (position == 3 and density >= 3))]
                for index, (onset, degree, duration) in enumerate(pulse):
                    if density == 1 and index % 2:
                        continue
                    self.play(self.base, pluck, chord.at(degree, 52), at + onset + .025,
                              duration, dynamic_bar * (.33 if index == 0 else .27))
                # Midrange guide tones follow the inversion. Thinner measures
                # leave the melody exposed; dense reprises add a higher desk.
                if density >= 2:
                    self.play(self.base, inner, near(chord.at(1, 54), 55), at + .095,
                              beats - .36, dynamic_bar * .24, .08)
                if density >= 3:
                    upper = 3 if len(chord.notes) >= 4 else 2
                    self.play(self.base, inner, near(chord.at(upper, 59), 62), at + .16,
                              beats - .7, dynamic_bar * .16, -.10)
                if density >= 3 and not answer_bars and position in (1, 3):
                    # A short response at the end of alternating bars leaves the
                    # written soloist first in the mix.
                    onset = self.accents[-1]
                    self.play(self.base, answer, near(chord.at(2 - position % 2, 57), 59),
                              at + onset, beats - onset - .15, dynamic_bar * .31, .15)
                self.adaptive_bar(chord, at, position, density, dynamic_bar, percussion, bass)
        chamber(self.base, c.room, self.seed)
        chamber(self.pressure, c.room, self.seed)

    def adaptive_bar(self, chord, at, position, density, dynamic, percussion, bass):
        for index, (family, onset, amplitude) in enumerate(percussion):
            if density == 1 and index % 2:
                continue
            if family == "snare":
                note, length = 38, .44
            elif family == "bell":
                note, length = near(chord.at(2, 70), 76), .95
            elif family == "timpani":
                note, length = near(chord.bass, 47), 1.09
            else:
                note, length = near(chord.at(0, 57), 57), .82
            self.play(self.pressure, family, note, at + onset, length,
                      amplitude * dynamic * (1.03 if self.boss else .84))
        bass_voice = "pizz" if bass != "pizz" else "cello"
        for index, onset in enumerate(self.accents):
            if density == 1 and index:
                continue
            pitch = chord.bass if index % 2 == 0 else near(chord.at(2, 41), chord.bass + 2)
            self.play(self.pressure, bass_voice, pitch, at + onset + .03,
                      .91 if self.boss else 1.15, dynamic * (.59 if self.boss else .47), -.14)
        # A shared downbeat and differently voiced turnaround per ensemble let
        # the stem arrive at any point. No tape is started or stopped mid-loop.
        if density >= 3 and position == 3:
            approach = self.meter - .6
            self.play(self.pressure, "snare" if self.boss else "rim", 38, at + approach,
                      .38, dynamic * (.36 if self.boss else .22))
        if self.boss and density == 4 and position == 0:
            self.play(self.pressure, "cymbal", 49, at, 1.8, dynamic * .36, .08)


def rms(signal):
    return float(np.sqrt(np.mean(np.square(signal), dtype=np.float64)))


def master(base, pressure):
    # Use one gain for each entire take. Preserve phrase dynamics and reserve
    # headroom for simultaneous stems, Ogg reconstruction and gameplay sounds.
    base *= .115 / max(rms(base), .001)
    pressure *= .063 / max(rms(pressure), .001)
    peak = max(float(np.abs(base).max()), float(np.abs(pressure).max()),
               float(np.abs(base + MAX_PRESSURE * pressure).max()))
    trim = min(1, .79 / peak)
    base *= trim
    pressure *= trim


def encode(path, title, sound):
    subprocess.run([
        "ffmpeg", "-nostdin", "-v", "error", "-y",
        "-f", "f32le", "-ar", str(RATE), "-ac", "2", "-i", "pipe:0",
        "-map_metadata", "-1", "-metadata", "title=" + title,
        "-fflags", "+bitexact", "-flags:a", "+bitexact", "-c:a", "libvorbis",
        "-q:a", "3", "-f", "ogg", str(path),
    ], input=memoryview(sound).cast("B"), check=True)
    return {
        "seconds": round(len(sound) / RATE, 4), "frames": len(sound),
        "peak": round(float(np.abs(sound).max()), 5), "rms": round(rms(sound), 5),
        "seam_jump": round(float(np.abs(sound[0] - sound[-1]).max()), 5),
    }


def render(args):
    name, bank, output = args
    cue = SCORES[name]
    take = Performance(cue, name, bank)
    take.arrange()
    master(take.base, take.pressure)
    result = {
        "title": cue.title, "bpm": cue.bpm, "bpm_unit": "quarter note", "bars": take.bars,
        "meter": cue.meter, "grouping_in_eighths": cue.grouping,
        "form": " / ".join(block.split(":")[0] for block in cue.form.split()),
        "mode": cue.tonality,
        "lead": ", ".join(dict.fromkeys(block.split(":")[1] for block in cue.form.split())),
        "sample_rate": RATE,
        "core": encode(output / (name + ".ogg"), cue.title, take.base),
        "pressure": encode(output / (name + "_pressure.ogg"), cue.title + " · 戰況", take.pressure),
    }
    # The function can also run sequentially, so do not retain prior cue PCM.
    take.sampler.source.cache_clear()
    take.sampler.pitched.cache_clear()
    print(f"{name}: {cue.title}, {result['core']['seconds']} s", flush=True)
    return name, result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("cues", nargs="*", help="Cue IDs (default: all twelve)")
    parser.add_argument("--bank", required=True, type=Path, help="Verified sample bank.json")
    parser.add_argument("--output", type=Path, default=MUSIC)
    parser.add_argument("--jobs", type=int, default=1)
    args = parser.parse_args()
    names = list(dict.fromkeys(args.cues or SCORES))
    unknown = set(names) - SCORES.keys()
    if unknown:
        parser.error("Unknown cue(s): " + ", ".join(sorted(unknown)))
    args.output.mkdir(parents=True, exist_ok=True)
    if args.jobs < 1:
        parser.error("--jobs must be positive")
    # Encode the entire requested set before exposing it to Godot's importer:
    # a failed decode, sample fetch, or stem encode leaves the old set usable.
    with tempfile.TemporaryDirectory(prefix=".score-", dir=args.output) as temporary:
        stage = Path(temporary)
        tasks = [(name, args.bank, stage) for name in names]
        if args.jobs > 1:
            with ProcessPoolExecutor(max_workers=args.jobs) as pool:
                results = dict(pool.map(render, tasks))
        else:
            results = dict(map(render, tasks))
        path = args.output / "score_manifest.json"
        manifest = json.loads(path.read_text()) if path.is_file() else {}
        manifest.update(results)
        staged_manifest = stage / path.name
        staged_manifest.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n")
        for name in names:
            for suffix in (".ogg", "_pressure.ogg"):
                (stage / (name + suffix)).replace(args.output / (name + suffix))
        staged_manifest.replace(path)


if __name__ == "__main__":
    main()
