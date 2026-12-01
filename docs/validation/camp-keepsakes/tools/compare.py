#!/usr/bin/env python3
"""Match a complete pair of camp result observations and validate visible controls."""
import argparse
import hashlib
import itertools
import json
import re
import struct
from pathlib import Path

METHODS = ("enter", "space", "pad_a", "mouse", "touch")
ACTIVITIES = ("scroll", "wake", "fish")
FORMAL = ("activity", "input", "unlimited", "strength", "capped", "entry", "starting",
          "elapsed_ticks", "playing_ticks", "play_inputs", "result_bank", "reward",
          "score", "grade", "transitions_to_result", "result_delay", "min_sec", "stars",
          "extra", "original_rank", "at_seconds", "window", "safe", "after_close",
          "camp_plays", "closed_payload", "all_states", "signals_after_close",
          "after_reentry")

def canonical(data):
    return json.dumps(data, sort_keys=True, ensure_ascii=False, separators=(",", ":")).encode()

def sha(data):
    return hashlib.sha256(data).hexdigest()

def encloses(outer, inner, tolerance=.15):
    x,y,w,h = outer
    a,b,c,d = inner
    return a >= x-tolerance and b >= y-tolerance and a+c <= x+w+tolerance and b+d <= y+h+tolerance

def overlaps(r,s):
    x,y,w,h = r
    a,b,c,d = s
    return min(x+w,a+c)-max(x,a)>.2 and min(y+h,b+d)-max(y,b)>.2

def read_batch(folder, width):
    result = json.loads((folder / f"{width}.json").read_text())
    return result, {row["case"]:row for row in result["cases"]}

def form(row):
    return {name:row.get(name) for name in FORMAL}

def overrun(controls, panel):
    return [dict(name=c["name"],bottom=round(c['rect'][1]+c['rect'][3]-panel[1]-panel[3],3)) for c in controls
            if c["type"] in ("label","button","keepsake") and not encloses(panel,c["rect"])]

def picture(folder, record):
    if not record:
        return
    file = folder / record['file']
    data = file.read_bytes()
    wh = struct.unpack(">II", data[16:24])
    assert wh == (record['width'],record['height']) and sha(data)==record['sha256'], file

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('control', type=Path)
    parser.add_argument('candidate', type=Path)
    parser.add_argument('out', type=Path)
    args=parser.parse_args()
    if args.out.exists():
        parser.error('Select a fresh output document.')
    faults, pairs = [], []
    def check(ok, label):
        if not ok: faults.append(label)
    probe = (args.control/'probe.sha256').read_text().split()[0]
    check(probe==(args.candidate/'probe.sha256').read_text().split()[0],'probe differs')
    seals = {}
    for width in (360,390):
        old, a=read_batch(args.control,width)
        new, b=read_batch(args.candidate,width)
        check(old['edition']=='control' and new['edition']=='candidate',f'{width} edition')
        check(old['version']==new['version'] and old['seed']==new['seed']==461,f'{width} runtime/seed')
        check(old['driver']==new['driver'] and old['simulated_notch']==new['simulated_notch']==(width==390),f'{width} driver/notch')
        check(not old['faults'] and not new['faults'],f'{width} runner faults')
        expected=set(f'{width}-{game}-{method}' for game,method in itertools.product(ACTIVITIES,METHODS))
        check(set(a)==set(b)==expected,f'{width} incomplete input coverage')
        for tag in sorted(expected & a.keys() & b.keys()):
            x,y=a[tag],b[tag]
            identity=x['activity'];controls=y['controls'];panel=y['panel'];gate=y['min_sec']
            delta = [k for k in FORMAL if x.get(k)!=y.get(k)]
            check(not delta,tag+' changed gameplay '+str(delta) if delta else tag)
            check(y['playing_ticks']==900 and y['min_sec']==1.4 and y['result_delay']==1.2,tag+' timing')
            check(y['camp_plays']==1 and y['start_focus']=='MinigameButton',tag+' camp visit')
            check(y['accepted'] and y['menu_again'],tag+' fresh return action')
            check(all(x['early'].values()) and all(y['early'].values()),tag+' accepted premature or held action')
            check(y['ready_focus']=='ReturnToCamp',tag+' result focus')
            check(y['restored_focus']=='MinigameButton',tag+' launcher focus')
            check(y['focus_after_down'] and y['focus_after_down']!='MinigameButton' and y['focus_after_up']=='MinigameButton',tag+' returned menu navigation')
            check(y['fresh_enter_reopened']==y['unlimited'],tag+' visit limit/reopen')
            if not y['unlimited']:
                check(bool(y['menu_toast']),tag+' exhausted visit lacked feedback')
            counts=y['signals_after_close']
            check(counts['finished']==counts['event']==counts['opened']==counts['closed']==1,tag+' duplicate/missing event')
            check(counts['snack']==(1 if y['reward']['snacks'] else 0),tag+' unexpected snacks event')
            check(y['signals_after_reentry']['opened']==1+int(y['unlimited']),tag+' wrong open count')
            for key in ('vigor','satisfaction','snacks'):
                check(y['result_bank'][key]-y['starting'][key]==y['reward'][key],tag+' wrong '+key)
            check(y['result_bank']==y['after_close']==y['after_reentry'] and y['result_bank']['bonus']==y['reward']['bonus'],tag+' payout at wrong point')
            check(encloses(y['safe'],panel),tag+' panel outside safe area')
            overflow=overrun(controls,panel)
            check(not overflow,tag+' content outside panel '+str(overflow) if overflow else tag)
            labels=[c for c in controls if c['type']=='label']
            check(labels and all(c['measured_text_width']<=c['rect'][2]+1 for c in labels),tag+' text width')
            for c,d in itertools.combinations(controls,2):
                check(not overlaps(c['rect'],d['rect']),tag+' same-space controls '+c['name']+'/'+d['name'])
            buttons=[c for c in controls if c['type']=='button']
            check(len(buttons)==1 and buttons[0]['name']=='ReturnToCamp' and buttons[0]['text']=='返回營地' and not buttons[0]['disabled'],tag+' visible named return')
            if buttons:
                check(min(buttons[0]['rect'][2:])*2>=44,tag+' touch target under 44 px')
            icons=[c for c in controls if c['type']=='keepsake']
            check(len(icons)==1 and bool(icons[0].get('texture')),tag+' missing painted result')
            if icons:
                cell=icons[0].get('region',[])
                signature=[icons[0].get('texture'),cell]
                if identity in seals:
                    check(signature==seals[identity],tag+' inconsistent activity art')
                else: seals[identity]=signature
            reward=y['reward']; copy=y['reward_text']
            check(not re.search(r'\+\s*0(?:\D|$)',copy),tag+' zero reward line')
            for k,n in [('vigor',reward['vigor']),('satisfaction',reward['satisfaction']),('snacks',reward['snacks']),('bonus',round(reward['bonus']*100))]:
                if n:
                    ident={'vigor':'活力','satisfaction':'滿意','snacks':'零食','bonus':'攻擊'}[k]
                    check(any(ident in line and re.search(r'\+\s*'+str(n)+r'(?:%|\D|$)',line) for line in copy.splitlines()),tag+' missing earned '+k)
            if all(v==0 for v in reward.values()):
                check('滿' in copy and '0' not in copy,tag+' ambiguous full feedback')
            if x['input']=='touch':
                check(x['accepted'],tag+' original touch control')
            else:
                check(not x['accepted'],tag+' baseline changed')
            check(x['restored_focus']=='',tag+' prior lost focus not reproduced')
            same_pre=None
            for folder,r in ((args.control,x),(args.candidate,y)):
                for image in r['screens'].values(): picture(folder,image)
            if x['screens'].get('playing') and y['screens'].get('playing'):
                same_pre=x['screens']['playing']['sha256']==y['screens']['playing']['sha256']
            pairs.append({'case':tag,'formal_control':sha(canonical(form(x))),'formal_candidate':sha(canonical(form(y))),'changed_formal_fields':delta,'playing_ticks':y['playing_ticks'],'score':y['score'],'grade':y['grade'],'bank':y['result_bank'],'credited':y['reward'],'input':y['input'],'old_return':x['accepted'],'new_return':y['accepted'],'ready_after_sec':y['at_seconds'],'all_early_or_held_kept_open':all(y['early'].values()),'focus_before':x['restored_focus'],'focus_after':y['restored_focus'],'fresh_confirm_reopened':y['fresh_enter_reopened'],'limited':not y['unlimited'],'reward_display_before':x['reward_text'],'reward_display_after':copy,'prior_overrun':overrun(x['controls'],x['panel']),'candidate_overrun':overflow,'before_screens':x['screens'],'after_screens':y['screens'],'active_screen_sha_equal':same_pre})
    check(len({str(v) for v in seals.values()})==3,'expected three distinguishable illustrations')
    result={'probe_sha256':probe,'engine':new['version'],'driver':new['driver'],'dimensions':[[360,640],[390,844]],'activities':seals,'pairs':len(pairs),'identical_formal_outcomes':sum(not y['changed_formal_fields'] for y in pairs),'playing_ticks':sum(y['playing_ticks'] for y in pairs),'input_before':sum(y['old_return'] for y in pairs),'input_after':sum(y['new_return'] for y in pairs),'returned_focus_after':sum(y['focus_after']=='MinigameButton' for y in pairs),'panel_overruns_before':sum(bool(y['prior_overrun']) for y in pairs),'panel_overruns_after':sum(bool(y['candidate_overrun']) for y in pairs),'zero_reward_wording_before':sum('+0' in y['reward_display_before'] for y in pairs),'zero_reward_wording_after':sum('+0' in y['reward_display_after'] for y in pairs),'cases':pairs,'failures':faults}
    args.out.write_text(json.dumps(result,indent=2,ensure_ascii=False)+'\n')
    print({k:v for k,v in result.items() if k not in ['cases','failures','activities']})
    print(f'{len(faults)} failure(s)',faults[:12])
    return int(bool(faults))

if __name__ == '__main__':
    raise SystemExit(main())
