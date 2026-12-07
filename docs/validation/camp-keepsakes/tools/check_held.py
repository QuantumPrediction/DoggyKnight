#!/usr/bin/env python3
"""Compare pre- and post-gate input transitions independently of the main matrix."""
import argparse
import hashlib
import json
from pathlib import Path

p=argparse.ArgumentParser(description=__doc__)
for label in ('control','candidate','out'):
    p.add_argument(label,type=Path)
args=p.parse_args()
if args.out.exists():
    p.error("Use a fresh summary path.")
hashes=[]
records=[]
for folder in [args.control,args.candidate]:
    raw=(folder/'360.json').read_bytes()
    hashes.append(hashlib.sha256(raw).hexdigest())
    data=json.loads(raw)
    assert not data['faults']
    records.append(data)
assert len(records[0]['cases'])==len(records[1]['cases'])==3
rows=[]
for a,b in zip(records[0]['cases'],records[1]['cases']):
    for k in ['activity','fresh_command','score','grade','bank_at_result','previous_playing_touch_released_on_action_kept_open','early_fresh_rejected','held_from_play_seconds_left','early_fresh_sec','late_release_sec','next_down_sec']:
        assert a[k]==b[k], k
    assert b['previous_playing_touch_released_on_action_kept_open'] and b['early_fresh_rejected']
    assert 0 < b['held_from_play_seconds_left'] < .034 and 1.35 < b['early_fresh_sec'] < 1.4 <= b['late_release_sec'] < b['next_down_sec'] < 1.46
    assert b['fresh_return_works'] and not a['fresh_return_works']
    assert b['focus_on_menu']=='MinigameButton' and a['focus_on_menu']==''
    assert b['during_echo']['opened']==1 and b['after_release']==b['before_fresh_reentry']=={'opened':1,'finished':1,'closed':1}
    assert a['bank_at_result']==a['bank_on_menu']==a['bank_after_reentry']==b['bank_at_result']==b['bank_on_menu']==b['bank_after_reentry']
    assert b['after_fresh_press']=={'closed':1,'opened':2,'finished':1} and a['after_fresh_press']=={'closed':1,'opened':1,'finished':1}
    rows.append(b)
report={'probe_sha256':(args.candidate/'probe.sha256').read_text().splitlines()[-1].split()[0],'control_raw_sha256':hashes[0],'candidate_raw_sha256':hashes[1],'matched_activity_count':len(rows),'rows':rows}
args.out.write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
print('All three last-game touches and post-return repeat/re-entry cases passed.')
