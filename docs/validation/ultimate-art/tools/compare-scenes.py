#!/usr/bin/env python3
"""Compare two runs of ultimate_scene_probe on the same Godot build + renderer."""
import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

ROLES = ('knight', 'mage', 'archer')
STAGES = ('ready', 'onset', 'charge', 'strike', 'follow', 'settle', 'clear')


def read(path):
    return json.loads(path.read_text())


def image(path):
    with Image.open(path) as file:
        return file.convert('RGB')


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def delta(a, b):
    red, green, blue = ImageChops.difference(a, b).split()
    return ImageChops.lighter(ImageChops.lighter(red, green), blue)


def lane_pixels(directory, name, sample, normal):
    # The capsule includes the arrows' tuning ticks, which extend outside the lane body.
    # Residual ink outside the capsule is checked separately as a capture sanity check.
    start, end, _ = sample['lane_px']
    mask = Image.new('L', normal.size, 0)
    ink = ImageDraw.Draw(mask)
    ink.line((tuple(start), tuple(end)), fill=255, width=40)
    for x, y in (start, end):
        ink.ellipse((x-20, y-20, x+20, y+20), fill=255)
    player = Image.new('L', normal.size, 0)
    x, y = sample['screen_hero']
    ImageDraw.Draw(player).ellipse((x-28, y-28, x+28, y+28), fill=255)
    raw = delta(normal, image(directory / (name + '-no-lane.png')))
    histogram = raw.histogram(mask=mask)
    in_player = raw.histogram(mask=ImageChops.darker(mask, player))
    off_lane = raw.histogram(mask=ImageChops.invert(mask))
    return {'any': sum(histogram[1:]), 'd12': sum(histogram[12:]),
            'd24': sum(histogram[24:]), 'd48': sum(histogram[48:]),
            'near_player_d24': sum(in_player[24:]), 'outside_capsule_d12': sum(off_lane[12:])}


def trajectory(data):
    rows = data['rows']
    def hp(row):
        return [body[1] if body else 0 for body in row[8]]
    damage = []
    for prev, curr in zip(rows, rows[1:]):
        delta_hp = [b - a for a, b in zip(hp(prev), hp(curr))]
        if any(delta_hp):
            damage.append([curr[0], delta_hp])
    return {'ticks': [rows[0][0], rows[-1][0]], 'row_count': len(rows),
            'release': data['release_tick'], 'directions': data['directions'],
            'hp_change_by_tick': damage, 'starting_hp': hp(rows[0]), 'ending_hp': hp(rows[-1])}


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('before', type=Path)
    ap.add_argument('after', type=Path)
    ap.add_argument('--out', type=Path, required=True)
    ap.add_argument('--headless', action='store_true', help='compare physics and placement without images')
    args = ap.parse_args()
    out = {'size': [360, 640], 'rows': {}, 'mismatches': []}
    for role in ROLES:
        a, b = args.before / role, args.after / role
        record = {'stages': {}}
        out['rows'][role] = record
        traces = [read(p/'physics.json') for p in (a, b)]
        record['physics_sha256'] = [sha(p/'physics.json') for p in (a, b)]
        record['physics_match'] = record['physics_sha256'][0] == record['physics_sha256'][1]
        if not record['physics_match']:
            out['mismatches'].append(role + ' physics')
        record['trajectory_before'] = trajectory(traces[0])
        record['trajectory_after'] = trajectory(traces[1])
        samples = [read(p/'samples.json') for p in (a, b)]
        for stage in STAGES:
            sample, current = [s[stage] for s in samples]
            keys = ('t', 'screen_hero', 'camera_offset', 'pause', 'ultimate', 'guard', 'true_bow_warning', 'lane_px')
            mismatch = [key for key in keys if sample.get(key) != current.get(key)]
            if mismatch:
                out['mismatches'].append(f'{role} {stage} ' + ','.join(mismatch))
            frame = {'tick': sample['t'], 'matching_placement': not mismatch}
            record['stages'][stage] = frame
            if args.headless:
                continue
            pngs = [p / (stage + '.png') for p in (a, b)]
            left, right = [image(p) for p in pngs]
            if left.size != (360, 640) or right.size != (360, 640):
                out['mismatches'].append(f'{role} {stage} viewport size')
            frame['png_sha256'] = [sha(p) for p in pngs]
            diff = delta(left, right)
            hist = diff.histogram()
            frame['changed_pixels'] = sum(hist[1:])
            frame['changed_d12'] = sum(hist[12:])
            if sample['true_bow_warning'] and current['true_bow_warning']:
                baseline = lane_pixels(a, stage, sample, left)
                candidate = lane_pixels(b, stage, current, right)
                frame['lane_before'], frame['lane_after'] = baseline, candidate
                if max(baseline['outside_capsule_d12'], candidate['outside_capsule_d12']) > 0:
                    out['mismatches'].append(f'{role} {stage} lane subtraction has out-of-capsule pixels')
                if min(baseline['d24'], candidate['d24']) == 0:
                    out['mismatches'].append(f'{role} {stage} warning pixels missing')
        ts=record['trajectory_after']
        print(f"{role}: {ts['row_count']} rows, match={record['physics_match']}, release={ts['release']}, arrows={len(ts['directions'])}, HP changes={ts['hp_change_by_tick']}")
        if not args.headless:
            for stage, frame in record['stages'].items():
                if 'lane_before' in frame:
                    pre, post = frame['lane_before'], frame['lane_after']
                    print(f"  {stage} t{frame['tick']}: scene Δ12 {frame['changed_d12']}, lane Δ24 {pre['d24']}→{post['d24']}, of which near hero {pre['near_player_d24']}→{post['near_player_d24']}, outside {pre['outside_capsule_d12']}/{post['outside_capsule_d12']}")
    args.out.write_text(json.dumps(out, ensure_ascii=False, indent=2) + '\n')
    if out['mismatches']:
        print('Mismatches:', ', '.join(out['mismatches']))
        return 1
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
