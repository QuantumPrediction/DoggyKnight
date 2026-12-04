"""Verify both native recovery takes, retaining per-image and formal-result fingerprints."""
import argparse
import hashlib
import json
from pathlib import Path


def digest(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def take(probe_dir):
    data = json.loads((probe_dir / 'recovery.json').read_text())
    assert data['native'] and not data['failures']
    assert len(data['screens']) == 12
    for row in data['screens']:
        assert digest(probe_dir / f"{row['device']}-{row['case']}.png") == row['sha256']
    return data['screens']


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ('base_dir', 'candidate_dir', 'base_pck', 'candidate_pck', 'receipt'):
        parser.add_argument(key, type=Path)
    args = parser.parse_args()
    old, new = take(args.base_dir), take(args.candidate_dir)
    rows = []
    for a, b in zip(old, new):
        for key in ('device', 'case', 'result', 'wallet', 'outcome'):
            assert a[key] == b[key], (b['device'], b['case'], key)
        assert b['focus'] == 'RetryButton' and b['steady'] == 30 and b['notes_scroll'] == 0
        assert set(a['buttons']) == set(b['buttons'])
        rows.append({
            'device': b['device'], 'case': b['case'], 'formal_result_sha256': hashlib.sha256(
                json.dumps(b['result'], ensure_ascii=False, sort_keys=True, separators=(',', ':')).encode()).hexdigest(),
            'wallet': b['wallet'], 'outcome': b['outcome'], 'new_notes': b['notes'],
            'before': {k: a[k] for k in ('sha256', 'focus', 'buttons', 'panel', 'steady')},
            'after': {k: b[k] for k in ('sha256', 'focus', 'buttons', 'panel', 'steady')},
        })
    summary = {
        'control_pck_sha256': digest(args.base_pck), 'candidate_pck_sha256': digest(args.candidate_pck),
        'probe_sha256': digest(Path(__file__).with_name('failure_probe.gd')),
        'native': 'Godot 4.7.2 X11/GL Compatibility llvmpipe, fixed 60fps. Physical 360x640 and 390x844 with a simulated notch.',
        'fixture': 'Entry wallet, waves, clock and kills staged. Actual player damage, pickup, write, debit, retry, revive and title. Keyboard, mouse, simulated pad and synthetic touch via Godot input.',
        'samples_per_version': len(rows) * 30,
        'stationary': {name: sum(s['steady'] for s in data) for name, data in [('before', old), ('after', new)]},
        'initial_free_retry_focus': {name: sum(s['focus'] == 'RetryButton' for s in data) for name, data in [('before', old), ('after', new)]},
        'matched_formal_results': len(rows),
        'matched_actions_and_wallets': len(rows),
        'limits': 'Fresh packed takes. The historical prototype staged a second story down at 2/2 waves, when the room would have ended. This fixture keeps both story downs at 1/2. Linux exit resource warnings remain. Real phone, physical controller and target-player understanding await independent testing.',
        'screens': rows,
    }
    args.receipt.write_text(json.dumps(summary, ensure_ascii=False, indent=2) + '\n')


if __name__ == '__main__':
    main()
