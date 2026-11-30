"""Compare actual atelier probe records from the same installation/fixture.
Run: python compare.py control-dir candidate-dir output.json
A failing record stays in the output, with unfiltered first-comparison evidence.
"""
import hashlib
import json
import re
import sys
from collections import Counter
from pathlib import Path

NAMES = {"攻擊": "attack_damage", "攻擊間隔": "attack_interval", "攻擊範圍": "attack_range", "活力": "max_vigor", "移速": "move_speed", "承傷倍率": "damage_taken_mult", "拾取": "pickup_radius", "經驗倍率": "exp_mult"}
METRICS = re.compile(r"^(%s)\s+(.+?)\s*→\s*(.+?)$" % "|".join(sorted(NAMES,key=len,reverse=True)))
FIELDS = ("gold", "gems", "shards", "owned", "equipped", "profile_sha256", "confirm", "save_sha256")
EXTRA = ("equipped_common_next", "owned_epic_next")
PROJECTED = {"common_normal", "common_max", "epic_normal", "epic_max", "epic_armor_max", "equipped_common_entry", "equipped_common_mid", "equipped_common_max", "equipped_common_next", "owned_epic_mid", "owned_epic_next", "owned_epic_max", "owned_armor_cap"}
IDS = {"knight":("training_sword","sunblade","quilted_vest","oathplate"), "mage":("apprentice_staff","moonstaff","apprentice_robe","starrobe"), "archer":("ash_bow","stormbow","ranger_jacket","mistcloak")}
IDS_EPIC = {row[i] for row in IDS.values() for i in (1,3)}

def hashfile(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def key(row):
    return row["group"],row["device"],row["role"],row["state"]

def gather(path):
    data = json.loads((path / "checkpoints.json").read_text())
    rows = {key(r): r for r in data["records"]}
    assert len(rows) == len(data["records"]), "duplicate probe key"
    return data,rows

def extracted_stats(row):
    # Legacy detail appends a second hypothetical forge block. Only the first
    # block is the active dressing-room comparison. The new UI names its block.
    labels = row["labels"]
    scoped = [l["text"] for l in labels if l["path"].startswith("FittingStats/")]
    texts = scoped or [l["text"] for l in labels]
    parsed = {}
    for t in texts:
        if t.startswith("鍛造後（假設"):
            break
        m = METRICS.match(t)
        if m:
            parsed[NAMES[m[1]]] = [m[2],m[3]]
    return parsed

def rects_intersect(a,b):
    return max(a[0],b[0]) < min(a[0]+a[2],b[0]+b[2]) and max(a[1],b[1]) < min(a[1]+a[3],b[1]+b[3])

def encloses(a,b,e=1.1):
    return a[0]-e<=b[0] and a[1]-e<=b[1] and a[0]+a[2]+e>=b[0]+b[2] and a[1]+a[3]+e>=b[1]+b[3]

def grade(item,level):
    if not item:
        return 0
    return (5 if level>=9 else 4 if level>=6 else 3) if item in IDS_EPIC else (3 if level>=5 else 2 if level>=3 else 1)

def expected_layers(row, projected):
    role = row["role"]
    slots = row["equipped"].get(role,{})
    layers = {}
    for slot in ("armor","weapon"):
        item = slots.get(slot,"")
        level = row["owned"].get(item,0)
        if projected and slot == row["slot"]:
            item = row["item"]
            level = row["expected_level"]
        layers[slot+"_grade"] = grade(item,level)
    return layers

def action_map(row):
    return {b["text"]:[b["disabled"],b["physical_rect"]] for b in row["controls"] if not b["body"]}

def validate_pixels(path,rows,verify):
    # Fixed framing and unchanged worn gear must reproduce the left-hand stage
    # pixel for pixel. All three chosen opposite-side grades actually differ.
    from PIL import Image, ImageChops
    result=[]
    pairs=(("fresh","common_normal","common_max"),("fresh","epic_normal","epic_max"),("owned","owned_epic_mid","owned_epic_max"))
    for device in ("native360","notched390"):
        for role in IDS:
            for group,before,after in pairs:
                a,b=(rows.get((group,device,role,tag)) for tag in (before,after))
                if a is None or b is None or "png" not in a or "png" not in b:
                    continue
                tag=(group,device,role,before+"→"+after)
                entry={"key":"/".join(tag)}
                for side in ("EquippedHero","Hero"):
                    crops=[]
                    for r in (a,b):
                        f=next((f for f in r["figures"] if f["name"]==side),None)
                        if f is None or not encloses(r["scroll_px"],f["physical_rect"]):
                            break
                        x,y,w,h=f["physical_rect"]
                        with Image.open(path/r["png"]) as image:
                            crops.append(image.convert("RGB").crop((round(x),round(y),round(x+w),round(y+h))))
                    if len(crops)!=2 or crops[0].size!=crops[1].size:
                        verify(False,tag,"could not compare like-for-like rendered "+side)
                        continue
                    delta=ImageChops.difference(*crops)
                    pixels=sum(i!=(0,0,0) for i in delta.getdata())
                    entry[side]={"differing_pixels":pixels,"pixels":crops[0].width*crops[0].height,
                        "before_sha256":hashlib.sha256(crops[0].tobytes()).hexdigest(),"after_sha256":hashlib.sha256(crops[1].tobytes()).hexdigest()}
                    verify(pixels==0 if side=="EquippedHero" else pixels>0,tag,"rendered "+side+" changed unexpectedly" if side=="EquippedHero" else "projected gear looked pixel-identical across grades")
                result.append(entry)
    return result

def compare(a_path,b_path):
    a,old = gather(a_path)
    b,new = gather(b_path)
    observed_mismatches, remaining, violations = [],[],[]
    def verify(ok,k,message):
        if not ok:
            violations.append({"key":"/".join(k),"failure":message})
    def stats(row, sink):
        if "expected_level" not in row:
            return
        exp = row["profile_to_displayed_level"]
        shown = extracted_stats(row)
        if exp != shown:
            sink.append({"key":"/".join(key(row)),"level":row["expected_level"],"profile_to_rank":exp,"visible_rows":shown})
    verify(a["rendered"] == b["rendered"],("run",),"mismatched rendering modes")
    for version,path,data in (("control",a_path,a),("candidate",b_path,b)):
        verify(not data["failures"],(version,),"probe failures: "+str(data["failures"]))
        for r in data["records"]:
            if "png" in r:
                f=path/r["png"]
                verify(f.is_file() and hashfile(f)==r["png_sha256"],(version,)+key(r),"PNG SHA mismatch")
    for k,row in old.items():
        stats(row,observed_mismatches)
        if k[-1] != "current_alone":
            verify(k in new,k,"control state is missing")
    geometry = []
    fixed_controls_reflowed = []
    for k,row in new.items():
        if k not in old:
            verify(k[-1] in EXTRA,k,"unexpected candidate-only state")
        elif k[-1] != "current_alone":
            prior=old[k]
            for field in FIELDS:
                verify(row[field] == prior[field],k,"different "+field)
            new_actions,old_actions=action_map(row),action_map(prior)
            verify(set(new_actions)==set(old_actions),k,"changed fixed action labels")
            for name,(disabled,rect) in new_actions.items():
                verify(rect[2]>=47 and rect[3]>=47 and encloses(row["safe_px"],rect),k,"unsafe fixed button: "+name)
                if name not in old_actions:
                    continue
                old_disabled,old_rect=old_actions[name]
                verify(disabled==old_disabled,k,"changed availability: "+name)
                if rect!=old_rect:
                    fixed_controls_reflowed.append({"key":"/".join(k),"button":name,"before":old_rect,"after":rect})
                    verify(name.startswith(("鍛造","裝備至","卸下","元素刻印")),k,"purchase, confirmation or footer control moved: "+name)
            fixed=list(new_actions.items())
            for index,(name,(_,rect)) in enumerate(fixed):
                verify(all(not rects_intersect(rect,other[1][1]) for other in fixed[index+1:]),k,"overlapping fixed controls: "+name)
            for area in ("wallet_px","safe_px","window"):
                verify(row[area]==prior[area],k,"changed "+area)
        stats(row,remaining)
        if k[-1] not in PROJECTED:
            continue
        figures = {f["name"]:f for f in row["figures"]}
        verify(set(figures)=={"Hero","EquippedHero"},k,"missing or extra fitted hero")
        if set(figures)!={"Hero","EquippedHero"}:
            continue
        left,right=figures["EquippedHero"],figures["Hero"]
        verify(left["hero"]==right["hero"]==row["role"] and (left["atlas"],left["pose_region"])==(right["atlas"],right["pose_region"]),k,"unequal hero or pose")
        for figure,projected in ((left,False),(right,True)):
            expected = expected_layers(row,projected)
            verify(all(figure[k]==v for k,v in expected.items()),k,"incorrect "+("preview" if projected else "equipped")+" layers")
        l,r=left["physical_rect"],right["physical_rect"]
        verify(not rects_intersect(l,r) and l[0]<r[0],k,"figures overlapped or reversed")
        verify(abs(l[2]-r[2])<=1.1 and abs(l[3]-r[3])<=1.1 and abs(l[1]-r[1])<=1.1,k,"poses painted at unequal scales or baselines")
        verify(all(encloses(row["scroll_px"],f["physical_rect"]) for f in (left,right)),k,"initial figures clipped")
        geometry.append({"key":"/".join(k),"left":l,"right":r,"worn_grades":[left["weapon_grade"],left["armor_grade"]],"try_grades":[right["weapon_grade"],right["armor_grade"]]})
    for role in IDS:
        for device in ("native360","notched390"):
            for tag in EXTRA:
                verify(("owned",device,role,tag) in new,("owned",device,role,tag),"next-rank button state absent")
    pixels=validate_pixels(b_path,new,verify) if b["rendered"] else []
    result={"control_source":a["source"],"candidate_source":b["source"],"display":a["display"],"rendered":a["rendered"],"states":[len(old),len(new)],"coordinate_clicks":[len(a["inputs"]),len(b["inputs"])],"png_count":[sum("png" in r for r in data["records"]) for data in (a,b)],"paired_states":len(old.keys() & new.keys()),"paired_native_screenshots":sum("png" in new[k] and "png" in old[k] for k in old.keys() & new.keys()),"control_stat_mismatches":observed_mismatches,"candidate_stat_mismatches":remaining,"geometry":geometry,"failures":violations}
    result["rendered_same_pose_rank_changes"]=pixels
    result["fixed_controls_reflowed"]=fixed_controls_reflowed
    return result

if __name__=="__main__":
    result=compare(Path(sys.argv[1]),Path(sys.argv[2]))
    Path(sys.argv[3]).write_text(json.dumps(result,indent=2,ensure_ascii=False)+"\n")
    print("display",result["display"],"states",result["states"],"coordinate clicks",result["coordinate_clicks"],"stat mismatches",len(result["control_stat_mismatches"]),"→",len(result["candidate_stat_mismatches"]),"geometry/economy failures",len(result["failures"]))
    if result["failures"] or result["candidate_stat_mismatches"]:
        sys.exit(1)

