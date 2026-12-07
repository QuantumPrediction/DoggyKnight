#!/usr/bin/env python3
"""Compare paired production arena traces and expand each compact label timeline to physics frames."""
import argparse
import gzip
import hashlib
import json
from collections import Counter
from pathlib import Path

MIRROR = '鏡像・一擊打散'
MOON = '月光・避開扇面'


def sha(data):
    return hashlib.sha256(data).hexdigest()


def expected_sign(row):
    if row['hp'] <= 0:
        return ''
    if row['move'] == 10:
        return {'clone': MIRROR, 'beam': MOON}.get(row['next'], '')
    if row['move'] == 6:
        return MIRROR
    return MOON if row['move'] in (7, 8) else ''


def check_clips(path):
    meta = json.loads((path/'frames.json').read_text()); result={}
    assert meta['physics_hz'] == 60 and meta['fps'] == 12 and meta['stride'] == 5
    for name,frames in meta['segments'].items():
        assert meta['complete'][name] and frames
        ticks = [f['sample_tick'] for f in frames]
        drawn = [f['draw_tick'] for f in frames]
        assert ticks == list(range(ticks[0], ticks[-1]+1,5))
        assert drawn == list(range(drawn[0], drawn[-1]+1,5))
        images=sorted((path/name).glob('*.png')); assert len(images)==len(frames)
        for index,(f,image) in enumerate(zip(frames,images)):
            assert f['index']==index and image.name==f'{index:05d}.png'
            data=image.read_bytes(); assert sha(data)==f['sha256'] and tuple(int.from_bytes(data[i:i+4],'big') for i in [16,20])==(360,640)
        result[name]={'start_sample':ticks[0],'end_sample':ticks[-1],'start_draw':drawn[0],'end_draw':drawn[-1],'frames':len(frames),'fps':12}
    return result


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('control',type=Path);parser.add_argument('candidate',type=Path);parser.add_argument('output',type=Path)
    parser.add_argument('--clips',type=Path)
    args=parser.parse_args()
    if args.output.exists(): parser.error('Comparison output must be fresh')
    problems=[];cases=[]; total=0; expected_cells={MIRROR:(0,0,192,192),MOON:(192,0,192,192)}
    def check(ok, name):
        if not ok: problems.append(name)
    check((args.control/'probe.sha256').read_text().split()[0]==(args.candidate/'probe.sha256').read_text().split()[0],'different probe inputs')
    for width in [360,390]:
        for scenario in ['staged','direct','cancel','knight']:
            tag=f'{width}-{scenario}'
            records=[];traces=[];hashes=[]
            for d in [args.control,args.candidate]:
                run=json.loads((d/(tag+'.json')).read_text());raw=gzip.decompress((d/(tag+'.frames.jsonl.gz')).read_bytes()); records.append(run)
                hashes.append(sha(raw));traces.append(list(map(json.loads,raw.splitlines())))
                check(sha(raw)==run['formal_sha256'] and not run['faults'],f'{tag}: invalid raw evidence in {d.name}')
                for key,v in run['screens'].items(): check(sha((d/(key+'.png')).read_bytes())==v['sha256'],f'{tag}: changed PNG {key}')
            a,b=records;old,rows=traces
            check(a['edition']=='control' and b['edition']=='candidate',f'{tag}: swapped editions')
            check(a['engine']==b['engine'],f'{tag}: changed engine')
            check(hashes[0]==hashes[1] and old==rows,f'{tag}: formal physics trace differs')
            check(not a['covered_ticks'] and not b['covered_ticks'], f'{tag}: choice or pause screen covered actors')
            check(all(p[2] for p in a['ui_selections'] + b['ui_selections']),f'{tag}: selected card remained visible')
            for field in ['ui_selections','level','enemy','path','interventions','states','total_player_damage','events']:
                check(a[field]==b[field],f'{tag}: differing {field}')
            check([r['t'] for r in rows]==list(range(len(rows))),f'{tag}: skipped physics tick')
            check(not any(r['paused'] for r in rows),f'{tag}: paused while measuring')
            total+=len(rows);changes={e[0]:e[4] for e in b['sign_changes']}; last=None; visible_counts=Counter(); mismatched=[]; geometry=[]
            for row in rows:
                t=row['t'];last=changes.get(t,last); truth=expected_sign(row) if scenario!='knight' else ''
                actual=last['text'] if last['visible'] else ''; visible_counts[actual]+=1
                if truth!=actual: mismatched.append(t)
            for t,_,_,_,s in b['sign_changes']:
                if not s['visible']: continue
                if not all([s['within_safe'],s['words_within_sign'],not s['name_overlap'],not s['hp_bar_overlap'],not s['words_hp_overlap'],s['words_text_width']<=s['words'][2]+.1,tuple(s['seal'])==expected_cells.get(s['text'],())]):geometry.append(t)
            check(not mismatched,f'{tag}: incorrect cue ticks {mismatched[:12]}');check(not geometry,f'{tag}: cue/seal clearance ticks {geometry}')
            if scenario=='knight':
                check(a['visible_changes']==b['visible_changes'] and a['samples']['first_cue']['banner']==b['samples']['first_cue']['banner'],f'{tag}: unaffected boss presentation changed')
            else:
                check(not any('認真起來了' in s for _,msgs in b['visible_changes'] for s in msgs),f'{tag}: generic fury label still shown')
            initial=a['samples']['trigger']; old_message=next((s for s in initial['queue'] if '認真起來了' in s),'')
            check(bool(old_message),f'{tag}: absent old generic comparator')
            if scenario=='staged':
                check(any(row['boss']==2 and row['summons']==2 for row in rows) and any(row['boss']==3 and row['move']==8 for row in rows),f'{tag}: staged actions missing')
            if scenario=='direct':
                phases=[(t,v) for t,op,v in b['events'] if op=='phase' and t>=0]
                check(phases==[(20,2),(20,3)] and sum(1 for _,_,_,_,x in b['sign_changes'] if x['visible'] and x['text']==MOON)>=2,f'{tag}: direct or recurring cast not verified')
            if scenario=='cancel': check(any(r['hp']==0 and r['move']!=7 for r in rows),f'{tag}: real cancellation missing')
            timings=[]
            if scenario=='staged':
                for cue,phase,mode,hazard in [(MIRROR,2,6,False),(MOON,3,7,True)]:
                    first=next(r['t'] for r in rows if r['boss']==phase and r['move']==mode and any(m[1]==hazard for m in r['boss_marks']))
                    start=next((r[0] for r in b['sign_changes'] if r[-1]['visible'] and r[-1]['text']==cue),None)
                    off=next((r[0] for r in b['sign_changes'] if start is not None and r[0]>start and not r[-1]['visible']),None)
                    timings.append({'cue':cue,'cue_visible':start,'first_formal_mark':first,'mark_is_damaging':hazard,'lead_physics_frames':first-start if start is not None else None,'cue_cleared':off})
            cases.append({'case':tag,'level':b['level'],'ui_selections':b['ui_selections'],'covered_physics_ticks':len(b['covered_ticks']),'frames':len(rows),'raw_control_sha256':hashes[0],'raw_candidate_sha256':hashes[1],'physics_identical':hashes[0]==hashes[1],'timing':timings,'input_hp':b['interventions'],'visible_frame_counts':dict(visible_counts),'generic_control':old_message,'damages':[(t,v) for t,op,v in b['events'] if op=='damage'],'cue_mismatch_ticks':mismatched,'geometry_mismatch_ticks':geometry})
    clips=check_clips(args.clips) if args.clips else {}
    report={'total_compared_physics_ticks':total,'cases':cases,'native_clips':clips,'failures':problems}
    args.output.write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
    print(f'{len(cases)} paired bouts, {total} physics frames. {len(problems)} discrepancy groups.',problems[:8])
    return int(bool(problems))

if __name__=='__main__':
    raise SystemExit(main())
