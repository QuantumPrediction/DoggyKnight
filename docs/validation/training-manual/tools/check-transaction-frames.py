#!/usr/bin/env python3
"""Compare each transaction's 65 rendered frames to its own settled frame. A native run needs Pillow."""
import argparse
import hashlib
import json
from pathlib import Path

NAMES = ('title-360','camp-360','title-390','camp-390')
PARTICLES = {'res://assets/fx/particles/sparkle.tscn','res://assets/fx/particles/star_burst.tscn'}


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def box(rect):
    x,y,w,h=rect
    assert all(x==int(x) for x in rect), f'Fractional raster edge for mask {rect}'
    return int(x),int(y),int(x+w),int(y+h)


def diff_mask(a,b):
    from PIL import ImageChops
    red,green,blue=ImageChops.difference(a,b).split()
    return ImageChops.lighter(ImageChops.lighter(red,green),blue)


def painted(mask):
    return mask.width*mask.height-mask.histogram()[0]


def blank_outside(mask,boundary):
    result=mask.copy()
    result.paste(0,boundary)
    return result


def audit(folder, partial=False):
    result={'pack_sha256':None,'cases':{},'faults':[]}
    if (folder/'pack.sha256').exists(): result['pack_sha256']=(folder/'pack.sha256').read_text().split()[0]
    for case in NAMES:
        path=folder/case/'trace.json'
        if not path.exists():
            if not partial: result['faults'].append(case+' missing')
            continue
        d=json.loads(path.read_text())
        record={'trace_sha256':digest(path),'expected_badge_physical':d['regions_physical_px']['allowed_strength_badge'],
                'driver':d['driver'],'engine':d['engine'],'particles':d['on_accept_particles'],'failures':[]}
        result['cases'][case]=record
        fail=record['failures'].append
        if d['harness_faults']: fail({'harness':d['harness_faults']})
        def semantic(s,paid):
            wallet,rank=(15,1) if paid else (25,0)
            expected={'wallet':wallet,'disk_wallet':wallet,'strength':rank,'disk_strength':rank,
                      'wallet_events':[15] if paid else [],'upgrade_events':[['strength',1]] if paid else [],
                      'price':'20' if paid else '10','effect':'攻擊力 +8%→+16%' if paid else '攻擊力 +0%→+8%','background':[]}
            if paid: expected.update(shortage='還差 5',hint='力量升至 1 級 · 零食 −10',focus='strength')
            return {k:s.get(k) for k,v in expected.items() if s.get(k)!=v}
        record['pre_release_unspent']=True
        for name in ['before','mouse_held_before_release']:
            snapshot=d[name]
            if bad:=semantic(snapshot,False): fail({name:bad});record['pre_release_unspent']=False
            if snapshot['shown']!='25':fail({name+'_shown':snapshot['shown']});record['pre_release_unspent']=False
        if [s['t'] for s in d['frames']]!=list(range(1,66)): fail({'missing_physics_order':[s['t'] for s in d['frames']]})
        snapshots=[d['immediate_after_release'],*d['frames'],d['settled']]
        record['mismatching_wallet_ticks']={s['t']:s['shown'] for s in snapshots if s['shown']!=str(s['wallet'])}
        if record['mismatching_wallet_ticks']:fail({'displayed_wallet_vs_ledger':len(record['mismatching_wallet_ticks'])})
        record['receipt_mismatch_ticks']=[{'t':s['t'],'fields':bad} for s in snapshots if (bad:=semantic(s,True))]
        if record['receipt_mismatch_ticks']:fail({'transaction_receipt':len(record['receipt_mismatch_ticks'])})
        if {p['resource'] for p in d['on_accept_particles']}!=PARTICLES or len(d['on_accept_particles'])!=2:fail({'spawned_both_authored_particles':False})
        clip=d['regions_physical_px']['allowed_strength_badge']
        if any(clip not in p['clip_control_rects'] for p in d['on_accept_particles']):fail({'both_under_badge_clip':False})
        if d['driver']!='X11':
            if d['photo_sha256']:fail({'unexpected_headless_images':True})
            continue
        from PIL import Image
        images=d['photo_sha256']
        expected_names={'before','idle-early','settled-150','settled-165'}|{f'frame-{tick:03d}' for tick in range(1,66)}
        if set(images)!=expected_names: fail({'incorrect_frame_set':sorted(set(images)^expected_names)});continue
        record['reference_frame']=images['settled-150']
        record['image_hash_errors']=[k for k,v in images.items() if not (folder/case/(k+'.png')).is_file() or digest(folder/case/(k+'.png'))!=v]
        if record['image_hash_errors']:fail({'hash_errors':record['image_hash_errors']});continue
        def load(tag):
            with Image.open(folder/case/(tag+'.png')) as image:
                if image.size!=(d['width'],d['height']):fail({'unexpected_size':{tag:image.size}})
                return image.convert('RGB')
        reference=load('settled-150')
        boundary=box(clip)
        record['idle_change_px']=painted(diff_mask(load('idle-early'),load('before')))
        record['settled_change_px']=painted(diff_mask(reference,load('settled-165')))
        if record['idle_change_px'] or record['settled_change_px']:fail({'static_controls':[record['idle_change_px'],record['settled_change_px']]})
        mentioned={k:box(v) for k,v in d['regions_physical_px'].items() if k!='allowed_strength_badge'}
        ticks=[]
        for tick in range(1,66):
            tag=f'frame-{tick:03d}'
            difference=diff_mask(load(tag),reference)
            outer=blank_outside(difference,boundary)
            inside=painted(difference.crop(boundary))
            outside=painted(outer)
            regions={name:n for name,b in mentioned.items() if (n:=painted(outer.crop(b)))}
            ticks.append({'t':tick,'inside_px':inside,'outside_px':outside,'outside_bounds':outer.getbbox(),
                          'affected_authored_regions':regions,'sha256':images[tag]})
        record['frames']=ticks
        record['animated_inside_frames']=sum(t['inside_px']>0 for t in ticks)
        record['frames_with_outside_differences']=[t['t'] for t in ticks if t['outside_px']]
        if record['frames_with_outside_differences']:fail({'outside_badge_frames':len(record['frames_with_outside_differences'])})
        if not record['animated_inside_frames']:fail({'no_visible_badge_animation':True})
    if not result['cases']:result['faults'].append('no cases found')
    return result


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('rejected',type=Path)
    p.add_argument('candidate',type=Path,nargs='?')
    p.add_argument('--output',type=Path)
    p.add_argument('--partial',action='store_true')
    args=p.parse_args()
    results={'rejected':audit(args.rejected,args.partial)}
    if args.candidate: results['candidate']=audit(args.candidate,args.partial)
    accepted=True
    for stage,entry in results.items():
        for name,test in entry['cases'].items():
            bad=len(test['mismatching_wallet_ticks'])
            outer=len(test.get('frames_with_outside_differences',[]))
            visible=test.get('animated_inside_frames')
            print(f'{stage} {name} {test["driver"]} · mismatched wallet {bad}, outside badge {outer if visible is not None else "(not rendered)"}, active badge {visible}, gate failures {len(test["failures"])}')
        if stage=='candidate' and (entry['faults'] or any(t['failures'] for t in entry['cases'].values())):accepted=False
    if args.candidate and set(results['candidate']['cases'])!=set(results['rejected']['cases']):accepted=False
    if args.output:args.output.write_text(json.dumps(results,ensure_ascii=False,separators=(',',':'))+'\n')
    return int(not accepted)


if __name__=='__main__':
    raise SystemExit(main())
