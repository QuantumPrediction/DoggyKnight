import hashlib
import json
import subprocess
import sys
from pathlib import Path

raw, log, project, probe = map(Path, sys.argv[1:])
d = json.loads(raw.read_text())
digest = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
out = {
    'commit': subprocess.check_output(['git', '-C', project, 'rev-parse', 'HEAD'], text=True).strip(),
    'engine': d['version'], 'logical_viewport': d['viewport'], 'rng_seed': d['minigame_rng_seed'],
    'method': d['method'], 'probe_sha256':digest(probe), 'cases': [],
}
for c in d['camps']:
    assert 'error' not in c and c['reached_results']
    out['cases'].append({
        'minigame':c['which'].replace('_minigame',''), 'chapter':c['chapter'],'capped':c['capped'],
        'entry': [c['entry_control'],c['entry_control_opened']],
        'focused_before_down_up':[c['focus_before'],c['focus_on_arrow_before_entry'],c['focus_on_reverse_arrow_before_entry']],
        'early_touch_closed':c['early_touch_closed'],'minimum_s':c['minimum_seconds'],'tested_after_s':c['first_test_seconds'],
        'confirm_after_wait': {k:c['after_input'][k]['dismissed'] for k in ['enter','space','pad_a','touch']},
        'result_labels':c['result_labels'], 'visible_result_buttons':c['visible_buttons'],
        'returned_to_menu':c['menu_after'], 'focus_after_return_down_up_tab':[c[k] for k in ['focus_after_animation','focus_after_arrow','focus_after_reverse_arrow','focus_after_tab']],
        'subsequent_enter_reopened':c['enter_reopens_from_returned_menu'],'finished_and_closed_events':c['signal_count'],
        'reward_on_close_unchanged':c['result_bank']==c['bank_after'],
    })
out['pause_default_focus']=d['pause']['focus_on_open']
out['pause']={k:{'labels':[x[n]['label'] for n in ['start','mouse','enter']], 'flags':[x[n]['flag'] for n in ['start','mouse','enter']],'unchanged_icon':len({tuple(x[n]['atlas_rect']) for n in ['start','mouse','enter']})==1} for k,x in d['pause']['changes'].items()}
out['exit_diagnostics']=[l for l in log.read_text().splitlines() if l.startswith(('WARNING:','ERROR:','SCRIPT ERROR:'))]
out['raw_sha256']=digest(raw)
print(json.dumps(out,ensure_ascii=False,indent=2))
