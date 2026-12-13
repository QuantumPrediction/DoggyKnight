"""Compare live battle outcomes across revisions, render sizes and exported packs."""
import argparse
import json
from pathlib import Path


def records(path, prefix):
    return [json.loads(line[len(prefix):]) for line in path.read_text().splitlines()
            if line.startswith(prefix)]


def verify(frames, packs, mark_log):
    reference = records(frames / 'rc10/360.log', 'CAST ')
    heroes = {row[0] for row in reference}
    assert len(heroes) == 8 and len(reference) == 16
    for hero in heroes:
        standard, reduced = [row for row in reference if row[0] == hero]
        assert (standard[1], reduced[1]) == (False, True)
        assert standard[2:] == reduced[2:]
        ticks, arrows, damage, casts, heal = standard[2:]
        assert ticks == 20 and casts == 1
        assert arrows == (5 if hero == 'forest_ranger' else 0)
        assert damage == (75 if hero in ('moon_sage', 'storm_weaver', 'tristan_corgi') else 60)
        assert heal == (10 if hero == 'tristan_corgi' else 0)
    for version in ('rc10', 'rc11'):
        for width in (360, 390):
            assert records(frames / version / f'{width}.log', 'CAST ') == reference
            for hero in heroes:
                for mode in ('full', 'quiet'):
                    for phase in ('charge', 'release', 'recover'):
                        image = frames / version / f'{width}-{hero}-{mode}-{phase}.png'
                        assert image.stat().st_size > 0, image
    for platform in ('Android', 'iOS', 'web'):
        assert records(packs / platform / 'cast.log', 'CAST ') == reference
    marks = records(mark_log, 'MARK ')
    assert len(marks) == 16
    assert {r[0] for r in marks[:8]} == {r[0] for r in marks[8:]}
    assert len({r[0] for r in marks}) == 8
    assert all(q is False and delta > 0 for _, q, delta in marks[:8])
    assert all(q is True and delta == 0 for _, q, delta in marks[8:])
    return {'cast_columns': ['id', 'reduced', 'release_tick', 'arrows', 'damage', 'casts', 'vigor_gained'],
            'matched_casts_per_run': reference, 'mark_columns': ['id', 'reduced', 'changed_pixels'],
            'marks': marks, 'compared_frames': 192, 'packed_casts': 48,
            'screen_sizes': ['360x640', '390x844 simulated notch'], 'physical_devices': 0, 'first_time_players': 0}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('frames', 'packs', 'mark_log'):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    print(json.dumps(verify(args.frames, args.packs, args.mark_log), indent=2))
