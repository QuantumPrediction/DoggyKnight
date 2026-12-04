#!/usr/bin/env python3
"""Compare only gameplay invariants and correctly translated location data across two archived runs."""
import argparse
import hashlib
import json
from pathlib import Path


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def load(directory):
    raw = json.loads((directory / 'raw.json').read_text())
    if raw['probe_faults'] or len(raw['observations']) != 8:
        raise ValueError(f"Incomplete experiment in {directory}: {raw['probe_faults']}")
    return raw


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('control', type=Path)
    parser.add_argument('candidate', type=Path)
    parser.add_argument('out', type=Path)
    args = parser.parse_args()
    if args.out.exists():
        parser.error('Comparison output already exists')
    control, candidate = load(args.control), load(args.candidate)
    if (control['edition'], candidate['edition']) != ('control', 'candidate'):
        raise ValueError('Expected archived control and candidate')
    if control['engine'] != candidate['engine'] or control['fixture_inputs'] != candidate['fixture_inputs']:
        raise ValueError('Engine or fixtures changed')
    inputs = [args.control, args.candidate]
    summary = {
        'engine': control['engine'],
        'renderer': [control['display'], candidate['display']],
        'source_manifest_sha256': [digest(d / 'source.sha256') for d in inputs],
        'raw_sha256': [digest(d / 'raw.json') for d in inputs],
        'pack_sha256': [(d / 'pack.sha256').read_text().split()[0] if (d / 'pack.sha256').is_file() else None for d in inputs],
        'fixture_count': 0, 'matched_title_gate_rows': 0, 'matched_visits': 0,
        'identical_saved_bytes_before_after': 0, 'matched_departures': [],
        'catalog_by_chapter': {}, 'unmet_design': {}, 'mismatches': [],
    }
    for raw in (control, candidate):
        summary['unmet_design'][raw['edition']] = {k:len(v) for k,v in raw['unmet_design'].items()}
    prior = {r['case']: r for r in control['observations']}
    for current in candidate['observations']:
        case = current['case']
        old = prior.pop(case)
        summary['fixture_count'] += 1
        errors = summary['mismatches']
        for key in ('safe','screen','simulated_notch','before','after','bounds','wrap','uncovered_title_back','locked_click_blocked'):
            if current.get(key) != old.get(key):
                errors.append([case,key])
        if current['before']['save'] == current['after']['save'] == old['before']['save'] == old['after']['save']:
            summary['identical_saved_bytes_before_after'] += 1
        if old['departure'] == current['departure'] and current['departure']['arrived'] and current['departure']['checkpoint']:
            summary['matched_departures'].append([case,current['departure']['level']])
        else:
            errors.append([case,'arena_or_checkpoint'])
        title_fields = ('ch','label','locked','lock_icon','chosen','launch_disabled','picker_visible','label_visible')
        if len(current['title']) != 6 or len(old['title']) != 6 or len(current['levels']) != 36 or len(old['levels']) != 36:
            raise ValueError(f'Unexpected matrix size: {case}')
        for a,b in zip(old['title'],current['title']):
            if all(a[k]==b[k] for k in title_fields):
                summary['matched_title_gate_rows'] += 1
            else:
                errors.append([case,'title_gate',b['ch']])
        levels_by_chapter = {}
        for a,b in zip(old['levels'],current['levels']):
            fixed = ('id','chapter_key','level_key','catalog_chapter','catalog_place','selected_level','selected_chapter','level_enabled')
            if all(a[k]==b[k] for k in fixed) and b['chapter'] == b['catalog_chapter'] and b['place'] == b['catalog_place']:
                summary['matched_visits'] += 1
            else:
                errors.append([case,'playable_location',b['id']])
            levels_by_chapter.setdefault(b['chapter'], []).append(b['place'])
        if not summary['catalog_by_chapter']:
            summary['catalog_by_chapter']=levels_by_chapter
        elif levels_by_chapter != summary['catalog_by_chapter']:
            errors.append([case,'inconsistent_catalog'])
    if prior:
        raise ValueError(f'Missing fixtures {list(prior)}')
    summary['screens']=[control['screens'],candidate['screens']]
    args.out.write_text(json.dumps(summary,indent=2,ensure_ascii=False)+'\n')
    print(f"{summary['fixture_count']} paired boots; {summary['matched_title_gate_rows']}/48 title selections; {summary['matched_visits']}/288 location visits; {len(summary['matched_departures'])}/8 real departures. Candidate unmet: {summary['unmet_design']['candidate']}. Invariant mismatches: {len(summary['mismatches'])}.")
    return int(bool(summary['mismatches'] or summary['unmet_design']['candidate']))


if __name__ == '__main__':
    raise SystemExit(main())
