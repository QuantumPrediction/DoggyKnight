#!/usr/bin/env python3
"""Audit two release/source reports and optional actual X11 images; plain JSON, no pytest dependency."""
import argparse
import copy
import hashlib
import itertools
import json
import re
from collections import Counter
from pathlib import Path

ROWS = ("vitality", "strength", "agility", "loyalty", "luck")
ROUTES = (*ROWS, "return")
COSTS = {
    "vitality": [10, 20, 35, 55, 80], "strength": [10, 20, 35, 55, 80],
    "agility": [8, 16, 28, 45, 65], "loyalty": [8, 16, 28, 45, 65],
    "luck": [12, 24, 40, 60, 90],
}
BONUS = dict(zip(ROWS, (10, 8, 5, 10, 15)))
STATE_CASES = ("empty", "affordable", "near_cap", "max")
SIZES = ("title-360", "camp-360", "title-390", "camp-390")
LABELS = {"title": 1, "camp": 5}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def encloses(outer, inner, epsilon=0.15):
    x, y, w, h = outer
    a, b, c, d = inner
    return x-epsilon <= a and y-epsilon <= b and a+c <= x+w+epsilon and b+d <= y+h+epsilon


def intersects(a, b):
    return (min(a[0]+a[2], b[0]+b[2])-max(a[0], b[0]) > 0.25 and
            min(a[1]+a[3], b[1]+b[3])-max(a[1], b[1]) > 0.25)


def cost(row, level):
    return COSTS[row][level] if 0 <= level < 5 else None


def expected_effect(text, row, level):
    printed = [int(x) for x in re.findall(r'(\d+)\s*%', text)]
    return printed == ([level*BONUS[row]] if level == 5 else [level*BONUS[row], (level+1)*BONUS[row]])


def receipt_expected(before, row, gestures):
    result = copy.deepcopy(before)
    for _ in range(gestures):
        level = result["levels"][row]
        price = cost(row, level)
        if price is None or price > result["wallet"]:
            continue
        result["wallet"] -= price
        result["levels"][row] += 1
        result["wallet_events"].append(result["wallet"])
        result["upgrades"].append([row, level+1])
        result["disk"]["wallet"] = result["wallet"]
        result["disk"]["levels"][row] += 1
    return result


def active_leaks(case):
    return [t for t in case["background_changes"] if t["active"]]


class Audit:
    def __init__(self):
        self.count = Counter()
        self.pass_count = Counter()
        self.failures = []
        self.notes = {}
        self.location = ""

    def want(self, group, name, value, observed=None):
        self.count[group] += 1
        if value:
            self.pass_count[group] += 1
        else:
            self.failures.append({"family": group, "place": self.location, "test": name, "observed": observed})

    def finish(self):
        return {"checks": {key: {"pass": self.pass_count[key], "total": self.count[key]} for key in self.count},
                "failures": self.failures, "observations": self.notes}


def verify_view(a, sample, case):
    view = case["view"]
    safe = view["safe"]
    width = sample["width"]
    scale = width / view["viewport"][2]
    rows = view["rows"]
    for row in ROWS:
        status = rows[row]
        level = case["before"]["levels"][row]
        price = cost(row, level)
        text = status["price"]
        expected_price = (text == "滿級" if price is None else re.findall(r'\d+', text) == [str(price)])
        a.want("geometry", row+" inside safe area", encloses(safe, status["rect"]), [safe,status["rect"]])
        a.want("geometry", row+" at least 44 physical px each way", min(status["rect"][2:])*scale >= 44, status["rect"])
        a.want("economy", row+" current level", status["level"] == level, status)
        a.want("economy", row+" advertised price", expected_price, text)
        a.want("economy", row+" advertised cumulative effect", expected_effect(status["effect"],row,level),status["effect"])
        disabled = price is None or price > case["before"]["wallet"]
        a.want("economy", row+" buy availability", status["disabled"] == disabled,status["disabled"])
    targets = [r["rect"] for r in rows.values()] + [view["close"]]
    a.want("geometry","return inside safe area",encloses(safe,view["close"]),view["close"])
    a.want("geometry","return at least 44 physical px each way",min(view["close"][2:])*scale>=44,view["close"])
    a.want("geometry","six hit targets pairwise disjoint",not any(intersects(x,y) for i,x in enumerate(targets) for y in targets[i+1:]),targets)
    a.want("economy","shown balance after opening",str(case["before"]["wallet"])==view["visible_balance"],view["visible_balance"])
    for label in view["labels"]:
        a.want("geometry","label within safe area "+label["node"],encloses(safe,label["rect"]),label)
        if label["wrap"] == 0:
            a.want("geometry","single-line horizontal fit "+label["node"],label["ink"] <= label["rect"][2]+0.5,label)
    # In both authored scenes the name/effect labels are left aligned. Price
    # and shortage are centered. Use the measured advance width and their
    # actual y/typographic size to detect intersecting neighbours, including
    # auto-grown Godot label rectangles that each pass a single-box fit check.
    for row in ROWS:
        labels = [x for x in view["labels"] if "/Row_"+row+"/" in x["node"]]
        def body(label):
            x,y,w,h = label["rect"]
            line_w, line_h = label["ink"], label["font"]
            if label["node"].rsplit("/",1)[-1] in ("Price","Reason"):
                x += (w-line_w)/2
            return (x, y+(h-line_h)/2, line_w, line_h)
        for first,second in itertools.combinations(labels,2):
            left,right=body(first),body(second)
            horizontal=max(left[0]-right[0]-right[2],right[0]-left[0]-left[2])
            vertical=max(left[1]-right[1]-right[3],right[1]-left[1]-left[3])
            a.want("lettering",row+" "+first["node"].split("/")[-1]+" vs "+second["node"].split("/")[-1]+" 2 logical px type clearance",max(horizontal,vertical)>=2,
                   {"texts":[first["text"],second["text"]],"horizontal_gap":horizontal,"vertical_gap":vertical,"text_bodies":[left,right]})


def verify_pictures(a, folder, sample, case):
    if sample["driver"] != "X11":
        return
    from PIL import Image
    for pic in case["captures"]:
        path = folder/pic["file"]
        a.want("capture",pic["file"]+" exists",path.is_file())
        if not path.is_file():
            continue
        a.want("capture",pic["file"]+" SHA-256",pic["sha256"]==sha(path))
        with Image.open(path) as frame:
            a.want("capture",pic["file"]+" full viewport",frame.size==(sample["width"],sample["height"]),frame.size)
            extrema = frame.convert("RGB").getextrema()
            a.want("capture",pic["file"]+" nonuniform frame",max(b-a for a,b in extrema)>40,extrema)


def audit(folder, allow_partial=False):
    records={}
    a=Audit()
    for key in SIZES:
        path=folder/(key+".json")
        a.location=key
        if not path.is_file():
            if not allow_partial: a.want("coverage","report exists",False)
            continue
        sample=json.loads(path.read_text())
        records[key]=sample
        a.want("coverage","harness faults absent",not sample["harness_faults"],sample["harness_faults"])
        a.want("coverage","correct entry and width",f'{sample["entry"]}-{sample["width"]}'==key)
        a.want("coverage","all ten independently loaded saves",set(sample["cases"])==set((*STATE_CASES,"routing","presses","inspection","double_exact","write_failure","strength_25")))
        for name,case in sample["cases"].items():
            a.location=f"{key}/{name}"
            if "before" not in case:
                a.want("coverage","training opens",False,case)
                continue
            a.want("coverage","real FlowMain state",case["flow_state"]==LABELS[sample["entry"]])
            a.want("modal","opens focused on first stat",case["focus_on_open"]=="vitality",case["focus_on_open"])
            a.want("modal","no background overlay or state changes",not active_leaks(case),active_leaks(case))
            a.want("modal","dismiss exactly once to true launcher",case["return"]["closed"] and case["return"]["launcher"] and case["return"]["count"]==1 and not case["return"]["active_background"] and case["return"]["state"]==case["flow_state"],case["return"])
            verify_pictures(a,folder,sample,case)
            if name in STATE_CASES:
                verify_view(a,sample,case)
                fixture=case["fixture"]
                initial=case["before"]
                expected_levels={r:fixture["meta_upgrades"].get(r,0) for r in ROWS}
                a.want("economy","fresh wallet/levels loaded",initial["wallet"]==fixture["snacks"] and initial["levels"]==expected_levels)
                a.want("coverage","all five pointer transactions",[(t["row"],t["mode"]) for t in case["transactions"]]==[(r,"touch" if i%2 else "mouse") for i,r in enumerate(ROWS)])
                for t in case["transactions"]:
                    row=t["row"]
                    oracle=receipt_expected(t["before"],row,1)
                    a.want("economy",row+" one pointer transaction, disk and signals",t["after"]==oracle,{"got":t["after"],"want":oracle})
                    view=t["view_after"]
                    a.want("economy",row+" settled new displayed balance",view["visible_balance"]==str(t["after"]["wallet"]),view["visible_balance"])
                    a.want("economy",row+" updated displayed effect",expected_effect(view["effect"],row,t["after"]["levels"][row]),view["effect"])
                if name in ("empty","max"):
                    for t in case["blocked_keys"]:
                        a.want("modal",t["row"]+" focusable while unavailable",t["selected"])
                        a.want("economy",t["row"]+" blocked confirmation keeps primary and signals",t["before"]==t["after"])
            if name=="routing":
                a.notes[key+"/launcher"]={"input":case["opened_with"],"tab_path":case["launcher_tab_path"]}
                for step in case["steps"]:
                    before,after=step["from"],step["to"]
                    if before not in ROUTES:
                        a.want("navigation",step["key"]+" begins inside training",False,step)
                        continue
                    if step["key"]=="enter":
                        a.want("navigation","Enter stays in modal",step["open"] and after in ROUTES and not step["background"],step)
                        continue
                    direction=-1 if step["key"] in ("up","pad_up","shift_tab") else 1
                    expected=ROUTES[(ROUTES.index(before)+direction)%len(ROUTES)]
                    a.want("navigation",step["key"]+" traverses expected destination",after==expected and step["open"] and not step["background"],step)
            if name=="inspection":
                a.want("navigation","all five schools reached in display order by arrows",all(x["requested"]==x["observed"] for x in case["selected"]),case["selected"])
            if name=="presses":
                for press in case["presses"]:
                    method=press["method"]
                    a.want("activation",method+" reached intended control",press["selected"],press["row"])
                    if press["selected"]:
                        a.want("activation",method+" never buys on down or OS echo",press["at_down"]==press["before"]==press["after_hold"],press)
                        a.want("activation",method+" releases one matching transaction",press["after"]==receipt_expected(press["before"],press["row"],1),press)
            if "quick_double" in case:
                test=case["quick_double"]
                oracle=receipt_expected(test["before"],test["row"],2)
                a.want("economy",test["mode"]+" two complete quick gestures obey cost and cap",test["after"]==oracle,test)
            if name=="strength_25":
                t=case["transactions"][0]
                a.want("economy","25 to 15 strength receipt and saved rank",t["before"]["wallet"]==25 and t["after"]==receipt_expected(t["before"],"strength",1) and t["after"]["wallet"]==15)
            if name=="write_failure":
                t=case["transactions"][0]
                receipt=t["after"]
                old=t["before"]
                a.notes[key+"/interrupted_save"]={"before":{"memory_wallet":old["wallet"],"disk_wallet":old["disk"]["wallet"]},
                    "after":{"memory_wallet":receipt["wallet"],"disk_wallet":receipt["disk"]["wallet"],
                    "memory_strength":receipt["levels"]["strength"],"disk_strength":receipt["disk"]["levels"]["strength"],
                    "spend_signals":receipt["wallet_events"],"upgrade_signals":receipt["upgrades"]},"partial_temp_present":case["partial_temp_present"]}
                a.want("persistence","injected interrupted write preserves complete primary",old["disk"]==receipt["disk"],t)
                a.want("persistence","failed purchase also preserves wallet, levels and signals",old==receipt,receipt)
                a.want("persistence","failed purchase still displays 25",t["view_after"]["visible_balance"]=="25",t["view_after"])
                feedback=case.get("hint_after_interrupt",{})
                message=feedback.get("text","")
                retry_hint=case.get("hint_after_retry",{})
                a.want("persistence","visible failed-save notice",feedback.get("visible") and message!=case.get("hint_initial") and
                       re.search("存|儲|寫入|重試|再試",message) and re.search("未|無法|失敗|再試|重試",message),feedback)
                retry=case["transactions"][1] if len(case["transactions"])>1 else {}
                a.want("persistence","one fresh retry saves 25 to 15, rank one and exactly one of each event",retry.get("after")==receipt_expected(old,"strength",1),retry)
                a.want("persistence","successful retry removes temp and visibly acknowledges strength",
                       case.get("temp_after_retry",True) is False and retry_hint.get("visible") and "力量" in retry_hint.get("text","") and retry_hint.get("text")!=message,retry_hint)
                a.notes[key+"/interrupted_save"]["failure_hint"]=feedback
                a.notes[key+"/interrupted_save"]["retry"]={"receipt":retry.get("after"),"hint":retry_hint,"remaining_temp":case.get("temp_after_retry")}
        if sample["driver"]=="X11":
            a.want("capture","exactly 11 scenario pictures",sum(len(c["captures"]) for c in sample["cases"].values())==11)
    return records,a.finish()


def semantic(records):
    """Normal economy never depends on presentation, entry or input device."""
    result={}
    for key,sample in records.items():
        for name in STATE_CASES:
            case=sample["cases"][name]
            if "before" not in case:
                continue
            result[key+"/"+name]=[case["before"]]+[t["after"] for t in case["transactions"]]
        if "strength_25" in sample["cases"]:
            result[key+"/strength_25"]=[t["after"] for t in sample["cases"]["strength_25"]["transactions"]]
    return result


def compare_frames(left, right, a, b):
    if not all(r["driver"]=="X11" for r in [*a.values(),*b.values()]):
        return {}
    from PIL import Image,ImageChops
    measures={}
    for key in sorted(set(a)&set(b)):
        for name,case in a[key]["cases"].items():
            for img in case["captures"]:
                file=img["file"]
                if not (right/file).exists():
                    measures[file]={"missing":True}
                    continue
                with Image.open(left/file) as first, Image.open(right/file) as second:
                    first,second=first.convert("RGB"),second.convert("RGB")
                    if first.size!=second.size:
                        measures[file]={"size_mismatch":[first.size,second.size]}
                        continue
                    diff=ImageChops.difference(first,second)
                    r,g,b_=diff.split()
                    hist=ImageChops.lighter(ImageChops.lighter(r,g),b_).histogram()
                    w,h=first.size
                    measures[file]={"pixels_changed":w*h-hist[0],"pixels_total":w*h,"bounds":diff.getbbox(),
                                    "before_sha256":img["sha256"],"after_sha256":sha(right/file)}
    return measures


def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument("original",type=Path)
    cli.add_argument("candidate",type=Path,nargs="?")
    cli.add_argument("--output",type=Path)
    cli.add_argument("--allow-partial",action="store_true",help="for one entry or size during development")
    args=cli.parse_args()
    old,original=audit(args.original,args.allow_partial)
    report={"original":original}
    success=True
    if args.candidate:
        new,candidate=audit(args.candidate,args.allow_partial)
        before,after=semantic(old),semantic(new)
        common=sorted(set(before)&set(after))
        differences=[k for k in common if before[k]!=after[k]]
        report.update(candidate=candidate, paired={"semantic_fixtures":len(common),
            "missing_or_unpaired":sorted(set(before)^set(after)), "economic_differences":differences,
            "interrupted_save":{k:{"original":v,"candidate":candidate["observations"].get(k)}
                                for k,v in original["observations"].items() if k.endswith("/interrupted_save")},
            "native_frames":compare_frames(args.original,args.candidate,old,new)})
        success=not candidate["failures"] and not differences and set(before)==set(after)
    if args.output:
        args.output.write_text(json.dumps(report,ensure_ascii=False,indent=2)+"\n")
    for stage in ("original","candidate"):
        if stage not in report:
            continue
        body=report[stage]
        print(stage+": "+", ".join(f'{group} {v["pass"]}/{v["total"]}' for group,v in body["checks"].items()))
        print("  failures "+str(len(body["failures"]))+"; "+json.dumps(Counter(f["family"] for f in body["failures"])))
        for f in body["failures"][:3]: print("  "+f["place"]+" · "+f["test"])
    if args.candidate:
        paired=report["paired"]
        print(f'{paired["semantic_fixtures"]} paired economic fixtures; {len(paired["economic_differences"])} differences; {len(paired["native_frames"])} paired images')
    return int(not success)


if __name__=="__main__":
    raise SystemExit(main())
