#!/usr/bin/env python3
"""Decode and measure the actual Godot chapter Oggs. Requires FFmpeg, ffprobe and NumPy."""

import argparse
import hashlib
import json
import math
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

import numpy as np


ROOT = Path(__file__).resolve().parents[2]
MUSIC = Path('assets/music')
TRACKS = [f'{kind}{"" if chapter == 1 else f"_{chapter}"}'
          for chapter in range(1, 7) for kind in ('field', 'boss')]
# Music._process: -12 + 9 * pressure. At maximum pressure the stem is 3 dB below the base.
STEM_DB = -3.0
STEM_GAIN = 10 ** (STEM_DB / 20)
MIN_LENGTH = 58.0            # Existing tests/line_c/test_class_select_score.gd contract.
PEAK_LIMIT = -1.0            # dBTP before the game's additional -9 dB trim.
MONO_LIMIT = 3.0             # Whole-cue power loss in the equal-weight stereo fold.
SEAM_WINDOW = 0.25           # Seconds of musical context on each side of the wrap.
SEAM_RATIO = 3.0             # An outlier relative to the local p99 adjacent step.
SEAM_FLOOR = 0.002           # Small absolute floor for a nearly silent boundary (-54 dBFS).


def output(*command):
    return subprocess.check_output(command, cwd=ROOT)


def decode(path):
    probe = json.loads(output('ffprobe', '-v', 'error', '-select_streams', 'a:0',
                              '-show_entries', 'stream=codec_name,channels,sample_rate,duration_ts,time_base',
                              '-of', 'json', str(path)))['streams'][0]
    data = output('ffmpeg', '-nostdin', '-v', 'error', '-threads', '1', '-i', str(path),
                  '-map', '0:a:0', '-f', 'f32le', '-acodec', 'pcm_f32le', '-')
    return probe, np.frombuffer(data, '<f4').reshape(-1, probe['channels'])


def ebu(samples, rate):
    process = subprocess.run(['ffmpeg', '-nostdin', '-hide_banner', '-nostats', '-loglevel', 'info',
                              '-f', 'f32le', '-ar', str(rate), '-ac', '2', '-i', 'pipe:0',
                              '-af', 'ebur128=peak=true:framelog=verbose', '-f', 'null', '-'],
                             input=memoryview(samples).cast('B'), stdout=subprocess.DEVNULL,
                             stderr=subprocess.PIPE, check=True)
    summary = process.stderr.decode().rsplit('Summary:', 1)[1]

    def reading(label):
        match = re.search(r'\b' + label + r':\s*(-?[\d.]+|-inf)\b', summary)
        if match is None or match.group(1) == '-inf':
            raise ValueError(f'Invalid {label} in EBU summary: {summary}')
        return float(match.group(1))

    return {'I_LUFS': reading('I'), 'true_peak_dBTP': reading('Peak')}


def seam(samples, rate):
    count = min(round(rate * SEAM_WINDOW), len(samples) // 2)
    if count < 2:
        raise ValueError('Too few samples to compare a loop boundary')
    steps = np.concatenate([np.abs(np.diff(samples[:count], axis=0)),
                            np.abs(np.diff(samples[-count:], axis=0))])
    p99 = np.percentile(steps, 99, axis=0)
    limits = np.maximum(SEAM_FLOOR, SEAM_RATIO * p99)
    return float(np.max(np.abs(samples[0] - samples[-1]) / limits))


def fold_loss(samples):
    stereo_power = np.mean(np.square(samples, dtype=np.float64))
    mono_power = np.mean(np.square(np.mean(samples, axis=1, dtype=np.float64)))
    if not stereo_power > 0 or not mono_power > 0:
        raise ValueError('Silent stereo or mono mix')
    return -10.0 * math.log10(mono_power / stereo_power)


def measure_pair(directory, track):
    errors = []
    metadata = {}
    arrays = []
    for name in (track, track + '_pressure'):
        path = directory / (name + '.ogg')
        data = path.read_bytes()
        info, samples = decode(path)
        rate = int(info['sample_rate'])
        if info['codec_name'] != 'vorbis' or info['channels'] != 2:
            raise ValueError(f'{name}: expected stereo Vorbis')
        if len(samples) / rate <= MIN_LENGTH:
            errors.append(f'{name}: duration must exceed {MIN_LENGTH}s')
        # ffprobe reports the intended Ogg granule. Verify the decoder returns that exact length.
        if info['time_base'] != f'1/{rate}' or len(samples) != info['duration_ts']:
            errors.append(f'{name}: decoded frame count differs from Ogg duration')
        metadata[name] = {'sha256': hashlib.sha256(data).hexdigest(), 'bytes': len(data),
                          'rate': rate, 'frames': len(samples)}
        arrays.append(samples)
    core, pressure = arrays
    if core.shape != pressure.shape or metadata[track]['rate'] != metadata[track + '_pressure']['rate']:
        raise ValueError(f'{track}: core and pressure are on different sample grids')
    mix = core + pressure * np.float32(STEM_GAIN)
    waves = {'base': core, 'pressure': pressure, 'max_mix': mix}
    metrics = {}
    for name, signal in waves.items():
        reading = ebu(signal, rate)
        loss, jump = fold_loss(signal), seam(signal, rate)
        reading.update({'mono_loss_dB': round(loss, 2), 'seam_fraction': round(jump, 3)})
        metrics[name] = reading
        if jump > 1.0:
            errors.append(f'{track}/{name}: seam exceeds local gate ({jump:.3f})')
        if loss > MONO_LIMIT:
            errors.append(f'{track}/{name}: mono loss {loss:.2f} dB exceeds {MONO_LIMIT}')
        if reading['true_peak_dBTP'] > PEAK_LIMIT:
            errors.append(f'{track}/{name}: true peak {reading["true_peak_dBTP"]} dBTP exceeds {PEAK_LIMIT}')
    return {'duration_s': round(len(core) / rate, 6), 'assets': metadata, 'signal': metrics}, errors


def measure(directory):
    cues, failures = {}, []
    for track in TRACKS:
        try:
            cues[track], errors = measure_pair(directory, track)
            failures.extend(errors)
        except (OSError, ValueError, subprocess.CalledProcessError) as error:
            failures.append(f'{track}: {error}')
    files = [asset for cue in cues.values() for asset in cue['assets'].values()]
    if len(files) != 24 or len({asset['sha256'] for asset in files}) != 24:
        failures.append('Expected 24 distinct encoded assets')
    return {'total_bytes': sum(asset['bytes'] for asset in files), 'failures': failures, 'cues': cues}


def from_git(revision, target):
    for track in TRACKS:
        for name in (track, track + '_pressure'):
            file = name + '.ogg'
            (target / file).write_bytes(output('git', 'show', f'{revision}:{MUSIC / file}'))


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def read_native(log, audio, expected_runtime=None):
    prefix = 'CHAPTER_SCORE_PROBE '
    lines = [line[len(prefix):] for line in log.read_text().splitlines() if line.startswith(prefix)]
    if len(lines) != 1:
        raise ValueError('Expected one complete CHAPTER_SCORE_PROBE line from Godot')
    native = json.loads(lines[0])
    seen = []
    for chapter in native['chapters']:
        for key in ('field_playback', 'boss_playback'):
            playback = chapter[key]
            track = playback['track']
            seen.append(track)
            cue = audio['cues'].get(track)
            if not cue or playback.get('loaded') is False:
                native['failures'].append(f'{track}: missing native or PCM result')
                continue
            for field, name in [('base_sha256', track), ('pressure_sha256', track + '_pressure')]:
                if playback[field] != cue['assets'][name]['sha256']:
                    native['failures'].append(f'{name}: native and decoded files differ')
            if abs(playback['length_s'] - cue['duration_s']) >= 0.001:
                native['failures'].append(f'{track}: Godot and FFmpeg duration differs by at least 1 ms')
    if sorted(seen) != sorted(TRACKS):
        native['failures'].append('Expected native playback of all 12 chapter cues')
    if native.get('probe_sha256') != digest(Path(__file__).with_name('probe_chapter_score.gd')):
        native['failures'].append('Probe fingerprint differs from the current locked-position reader or is unavailable')
    if expected_runtime and native.get('playback_source_sha256') != expected_runtime:
        native['failures'].append('Runtime fingerprint differs from the expected player or is unavailable')
    return native


def cold_starts(logs, audio, runtime=None):
    rows = []
    for log in logs:
        native = read_native(log, audio, runtime)
        offsets = {}
        for chapter in native['chapters']:
            for key in ('field_playback', 'boss_playback'):
                row = chapter[key]
                reads = row['startup_skew_ms']
                if not isinstance(reads, list):
                    reads = [reads]  # Single reading from the earliest exploratory probe.
                if any(abs(value) > 2.0 for value in reads):
                    offsets[row['track']] = reads
        other = [error for error in native['failures'] if 'same-block startup positions differ' not in error]
        rows.append({'log': log.name, 'cue_starts': len(native['chapters']) * 2,
                     'offsets_above_2ms': offsets, 'other_findings': list(dict.fromkeys(other))})
    return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--music-dir', type=Path, default=ROOT / MUSIC)
    parser.add_argument('--baseline-ref', help='Compare the same 24 files from this Git commit')
    parser.add_argument('--native-log', type=Path, help='Output of the native Godot probe for these candidate files')
    parser.add_argument('--original-starts', type=Path, nargs='+', help='Fresh-process logs with baseline assets and original runtime')
    parser.add_argument('--fixed-starts', type=Path, nargs='+', help='Fresh-process logs with baseline assets and corrected runtime')
    parser.add_argument('--exploratory-starts', type=Path, nargs='+', help='Earlier exploratory logs, including stale-import failures')
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    report = {'scope': 'Decoded stereo PCM. Engineering checks only. No listener or device results.',
              'ffmpeg': output('ffmpeg', '-version').decode().splitlines()[0],
              'audit_sha256': digest(Path(__file__)),
              'playback_source_sha256': digest(ROOT / 'ui/audio/music.gd'),
              'config_sha256': digest(ROOT / 'ui/audio/music_config.tres'),
              'method': {'max_mix_pressure_relative_dB': STEM_DB, 'mix_measured_before_deck': True,
                         'shipped_normal_deck_dB': -9, 'peak_limit_dBTP': PEAK_LIMIT,
                         'mono_loss_limit_dB': MONO_LIMIT, 'min_exclusive_duration_s': MIN_LENGTH,
                         'seam_window_each_side_s': SEAM_WINDOW, 'seam_local_p99_multiplier': SEAM_RATIO,
                         'seam_absolute_floor': SEAM_FLOOR,
                         'seam_fraction': 'largest channel wrap step divided by max(floor,multiplier*local p99). Limit 1.',
                         'mono_loss': 'power of L,R compared with equal-weight (L+R)/2 in both channels.'}}
    if args.baseline_ref:
        baseline = output('git', 'rev-parse', '--verify', args.baseline_ref + '^{commit}').decode().strip()
        report['baseline_ref'] = baseline
        with TemporaryDirectory() as directory:
            from_git(baseline, Path(directory))
            report['baseline'] = measure(Path(directory))
    report['candidate'] = measure(args.music_dir.resolve())
    if 'baseline' in report:
        for track, cue in report['candidate']['cues'].items():
            reference = report['baseline']['cues'].get(track, {}).get('assets', {})
            for name, asset in cue['assets'].items():
                if asset['sha256'] == reference.get(name, {}).get('sha256'):
                    report['candidate']['failures'].append(f'{name}: identical encoded bytes to baseline')
    if args.native_log:
        report['native'] = read_native(args.native_log, report['candidate'], report['playback_source_sha256'])
    fixed_errors = []
    if args.original_starts or args.fixed_starts or args.exploratory_starts:
        if 'baseline' not in report:
            parser.error('Startup comparisons require --baseline-ref for asset identity checks')
        old_runtime = hashlib.sha256(output('git', 'show', f'{baseline}:ui/audio/music.gd')).hexdigest()
        trials = {'baseline_runtime_sha256': old_runtime, 'fixed_runtime_sha256': report['playback_source_sha256'],
                  'method': 'Each log is a fresh Godot process with twelve chapter cue launches. The controlled reads lock the mixer and sample five positions per cue. Lists retain every read of cues exceeding 2 ms. Original and fixed controls use identical original assets.'}
        for label, logs, runtime in [('original', args.original_starts, old_runtime),
                                     ('fixed', args.fixed_starts, report['playback_source_sha256']),
                                     ('exploratory', args.exploratory_starts, None)]:
            if logs:
                trials[label] = cold_starts(logs, report['baseline'], runtime)
        fixed_errors = [run for run in trials.get('fixed', []) if run['offsets_above_2ms'] or run['other_findings']]
        report['cold_start_control'] = trials
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, indent=2, allow_nan=False) + '\n')
    for version in ('baseline', 'candidate'):
        if version in report:
            result = report[version]
            print(f'{version}: {len(result["cues"])}/12 cues, {result["total_bytes"]} bytes, {len(result["failures"])} failures')
            for failure in result['failures']:
                print(f'  {failure}')
    if 'native' in report:
        print(f'native: {len(report["native"]["failures"])} failures')
        for failure in report['native']['failures']:
            print(f'  {failure}')
    if fixed_errors:
        print('Corrected-runtime control failures:', [run['log'] for run in fixed_errors])
    raise SystemExit(1 if report['candidate']['failures'] or report.get('native', {}).get('failures') or fixed_errors else 0)


if __name__ == '__main__':
    main()
