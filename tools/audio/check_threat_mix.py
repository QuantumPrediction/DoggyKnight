"""Measure chapter-one threat cues against every sample placement of its full-pressure score.

Requires an imported Godot project, FFmpeg, NumPy and SciPy. Temporary native capture files
are raw stereo float32 from the production audio players. No normalization or auto-leveling.
"""
import argparse
import hashlib
import json
import os
import re
from pathlib import Path
import subprocess
import tempfile

import numpy as np
from scipy import signal


RATE = 44100
CUES = ("straw_windup", "bow_lock")
GAINS = {"field": -9.0, "field_pressure": -12.0, "straw_windup": -4.0, "bow_lock": -7.0}
BAND = signal.butter(4, (300, 4000), btype="bandpass", fs=RATE, output="sos")


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def db(amplitude):
    return round(float(20 * np.log10(amplitude)), 3) if amplitude > 0 else None


def windows(samples, size):
    energy = np.r_[0.0, np.cumsum(samples * samples, dtype=np.float64)]
    return np.sqrt(np.maximum(0.0, (energy[size:] - energy[:-size]) / size))


def stereo_score(path):
    raw = subprocess.check_output(["ffmpeg", "-v", "error", "-i", str(path), "-map", "0:a:0",
                                   "-ar", str(RATE), "-ac", "2", "-f", "f32le", "pipe:1"])
    return np.frombuffer(raw, dtype="<f4").reshape(-1, 2).astype(np.float64)


def captured(directory, take, bus):
    return np.fromfile(directory / f"{take}-{bus}.f32", dtype="<f4").reshape(-1, 2).astype(np.float64)


def audit(project, scratch, godot):
    masters = {name: project / "assets/music" / f"{name}.ogg" for name in ("field", "field_pressure")}
    files = {**masters, **{name: project / "assets/sfx" / f"{name}.wav" for name in CUES}}
    imported = {}
    for name in CUES:
        path = files[name]
        match = re.search(r'^path="res://(.+)"$', Path(str(path) + ".import").read_text(), re.MULTILINE)
        if not match:
            raise ValueError(f"Missing native remap for {path}")
        sample = project / match.group(1)
        fingerprint = hashlib.md5(path.read_bytes()).hexdigest()
        if f'source_md5="{fingerprint}"' not in sample.with_suffix(".md5").read_text():
            raise ValueError(f"Stale native import for {path}; reimport before measuring")
        imported[name] = digest(sample)
    score = sum(stereo_score(path) * 10 ** (GAINS[name] / 20) for name, path in masters.items())
    mono = score.mean(axis=1)
    # Both filter pre-roll and the longest window wrap across the loop boundary.
    filtered = signal.sosfilt(BAND, np.r_[mono[-RATE:], mono, mono[:RATE]])[RATE:]
    bed = windows(filtered, RATE // 20)[:len(mono)]
    dense = int(windows(filtered, RATE // 5)[:len(mono)].argmax())
    env = dict(os.environ, XDG_DATA_HOME=str(scratch / "profile"))
    probe = Path(__file__).with_name("probe_threat_mix.gd")
    run = subprocess.run([godot, "--headless", "--audio-driver", "Dummy", "--path", str(project),
                          "--script", str(probe), "--", str(scratch), str(dense / RATE)],
                         capture_output=True, text=True, timeout=30, env=env)
    if run.returncode or "SCRIPT ERROR" in run.stderr:
        raise RuntimeError(run.stdout + run.stderr)
    native = json.loads((scratch / "native.json").read_text())
    if native["rate"] != RATE or native["gain_db"] != GAINS:
        raise ValueError(f"Unexpected native mixer calibration: {native}")
    report = {"file_sha256": {name: digest(path) for name, path in files.items()},
              "native_sample_sha256": imported,
              "engine": native["engine"], "driver": native["driver"], "rate_hz": RATE,
              "pressure": native["pressure"], "gain_db": GAINS, "loop_frames": len(mono),
              "band_hz": [300, 4000], "cue_window_ms": 50, "quietest_required_margin_db": 0,
              "hottest_200ms_starts_s": round(dense / RATE, 6),
              "hottest_50ms_starts_s": round(int(bed.argmax()) / RATE, 6), "cues": {}}
    checks = [native["pressure"] == 1, native["played"] == [*CUES, *CUES]]
    isolated_peaks = []
    for name in CUES:
        take = captured(scratch, name, "fx")
        isolated_peaks.append(abs(take).max())
        audible = np.flatnonzero(abs(take).max(axis=1) > 0.00001)
        if not len(audible):
            raise ValueError(f"The native {name} voice produced no signal")
        cue = take[audible[0]:, :].mean(axis=1)
        cue_windows = windows(signal.sosfilt(BAND, cue), RATE // 20)
        strongest = int(cue_windows.argmax())
        worst = db(cue_windows[strongest] / bed.max())
        report["cues"][name] = {
            "strongest_50ms_start_ms_from_signal": round(strongest * 1000 / RATE, 2),
            "strongest_50ms_margin_db": {"worst": worst, "median": db(cue_windows[strongest] / np.median(bed))},
            "first_50ms_margin_db": {"worst": db(cue_windows[0] / bed.max()), "median": db(cue_windows[0] / np.median(bed))},
            "native_solo_sample_peak_dbfs": db(isolated_peaks[-1]),
        }
        checks.append(cue_windows[strongest] >= bed.max())
    silence = captured(scratch, "muted", "master")
    report["muted_control"] = {"sample_peak": float(abs(silence).max()), "passes_cue_margin": bool(abs(silence).max() >= bed.max())}
    checks.append(not report["muted_control"]["passes_cue_margin"])
    music, fx, master = (captured(scratch, "together", bus) for bus in ("music", "fx", "master"))
    residual = abs(master - music - fx).max()
    # Account for a short resampler history after seeking. Verify the actual music under
    # the effects against the offline score using a stable segment from the native take.
    native_excerpt = music[1024:4096].mean(axis=1)
    margin = RATE // 5
    nearby = mono[dense - margin:dense + margin + len(native_excerpt)]
    hit = int(signal.correlate(nearby, native_excerpt, mode="valid").argmax())
    correlation = float(np.corrcoef(nearby[hit:hit + len(native_excerpt)], native_excerpt)[0, 1])
    seek_error = (hit - margin - 1024) * 1000 / RATE
    bound = abs(score).max() + sum(isolated_peaks)
    report["both_cues_native"] = {"sample_peak_dbfs": db(abs(master).max()), "clipped_samples": int((abs(master) >= 1).sum()),
                                  "bus_sum_max_error": float(residual), "reference_correlation": round(correlation, 7),
                                  "measured_music_seek_error_ms": round(seek_error, 3)}
    report["one_of_each_plus_bed_arbitrary_alignment_upper_bound_dbfs"] = db(bound)
    checks.extend([bool(abs(fx).max() > 0), bool(abs(master).max() < 1), residual < 1e-5,
                   abs(seek_error) < 15, correlation > .995, bound < 1])
    report["engine_warnings"] = [line for line in (run.stderr + run.stdout).splitlines()
                                 if line.startswith(("WARNING:", "ERROR:"))]
    report["pass"] = all(checks)
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--out", type=Path)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        report = audit(args.project.resolve(), Path(tmp), args.godot)
    result = json.dumps(report, indent=2, ensure_ascii=False) + "\n"
    if args.out:
        args.out.write_text(result)
    else:
        print(result, end="")
    return 0 if report["pass"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
