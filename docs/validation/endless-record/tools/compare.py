"""Validate two native takes. Save every mismatch and preserve the underlying observations."""
import argparse
import gzip
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageChops

CASES = {
    "below": (37, 41, "距最佳差 4 波"),
    "record": (43, 41, "突破紀錄 · 多 2 波"),
    "tie": (41, 41, "追平紀錄"),
    "first": (1, 0, "首次立下紀錄"),
    "zero": (0, 0, "首波尚未通過"),
    "zero-prior": (0, 41, "距最佳差 41 波"),
    "revive-offer": (43, 41, "突破紀錄 · 多 2 波"),
    "second-down": (44, 41, "突破紀錄 · 多 3 波"),
    "story": (0, 0, ""),
}
DEVICES = {"base360": (360, 640), "notch390": (390, 844)}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def encloses(outer, inner, tolerance=1):
    x, y, w, h = outer
    u, v, a, b = inner
    return u >= x-tolerance and v >= y-tolerance and u+a <= x+w+tolerance and v+b <= y+h+tolerance


def changed_pixels(image):
    red, green, blue = image.split()
    maximum = ImageChops.lighter(red, ImageChops.lighter(green, blue))
    return image.width * image.height - maximum.histogram()[0]


def check(control, candidate, output):
    output.mkdir(parents=True, exist_ok=True)
    errors, rows, image_hashes = [], {}, {}
    all_records = []
    images = []
    def require(condition, message):
        if not condition:
            errors.append(message)
    for version, directory in [("control",control),("candidate",candidate)]:
        log = (directory/"engine.log").read_text()
        raw = (directory/"observations.json").read_bytes()
        packet = json.loads(raw)
        require("SCRIPT ERROR" not in log, version+" engine script error")
        require(packet["native"] and packet["display"]=="X11", version+" requires real X11 take")
        require(len(packet["records"])==18 and not packet["failures"],version+" incomplete/failed observation")
        require(len(packet["clicks"])==18,version+" input count")
        all_records.append({(r["device"],r["case"]):r for r in packet["records"]})
        require(set(all_records[-1])=={(d,c) for d in DEVICES for c in CASES},version+" missing or unexpected device/case")
        (output/(version+".json.gz")).write_bytes(gzip.compress(raw,mtime=0))
        (output/(version+"-engine.log")).write_text(log)
        images.append({})
        image_hashes[version] = {}
        # The capture script may be in a separate checkout when rendering the historical control.
        fingerprints = []
        for entry in (directory/"source.sha256").read_text().splitlines():
            digest, path = entry.split(maxsplit=1)
            parts = Path(path).parts
            start = next(i for i in range(len(parts)-1, -1, -1)
                         if parts[i] in {"docs", "game", "ui", "i18n", "assets"})
            fingerprints.append(digest+"  "+str(Path(*parts[start:])))
        (output/(version+"-sources.txt")).write_text((directory/"source.txt").read_text() +
            "\n".join(fingerprints)+"\n")
        for r in packet["records"]:
            key=r["device"],r["case"]
            filename="-".join(key)+".png"
            img_path=directory/filename
            digest=sha(img_path.read_bytes())
            require(r["png_sha256"]==digest,version+" SHA mismatch "+filename)
            image_hashes[version][filename]=digest
            with Image.open(img_path) as im:
                im=im.convert("RGB")
                require(im.size==DEVICES[key[0]],version+" wrong viewport "+filename)
                images[-1][key]=im
    before, after = all_records
    for device in DEVICES:
        require(before[device,"below"]["labels"]==before[device,"record"]["labels"],device+" control displays record distinction")
        for case,(wave,previous,status) in CASES.items():
            key=device,case
            name="/".join(key)
            old, new = before[key],after[key]
            old_result=dict(old["result"])
            new_result=dict(new["result"])
            new_result.pop("endless_previous_best",None)
            require(old_result==new_result,name+" changed result beyond entry-best field")
            require(old["disk_best"]==new["disk_best"],name+" changed persisted best")
            require("1:08" in new["labels"] and "11" in new["labels"],name+" missing time/kills")
            require(set(old["buttons"])==set(new["buttons"]),name+" lost actions")
            row=rows[name]={"action_rects_identical":old["buttons"]==new["buttons"]}
            if case=="story":
                require(not new["record_px"] and new["labels"]==old["labels"] and row["action_rects_identical"],name+" story control differs")
            else:
                expected=["無盡試煉",f"清除 {wave} 波",f"個人最佳 {max(wave,previous)} 波",status]
                require([item["text"] for item in new["record_labels"]]==expected,name+" incorrect record text")
                require(new["result"].get("endless_previous_best")==previous,name+" changed pre-run record")
                bounds=new["record_px"]
                require(bool(bounds),name+" missing record")
                for line in new["record_labels"]:
                    require(encloses(bounds,line["rect_px"]),name+" clipped label "+line["text"])
            diff=ImageChops.difference(images[0][key],images[1][key])
            row["different_rgb_pixels"]=changed_pixels(diff)
            if case=="story":
                require(row["different_rgb_pixels"]==0,name+" story pixels changed")
        below, record=after[device,"below"], after[device,"record"]
        require(below["record_px"]==record["record_px"],device+" record panel shifted")
        x,y,w,h=below["record_px"]
        box=tuple(round(v) for v in (x,y,x+w,y+h))
        diff=ImageChops.difference(images[1][device,"below"].crop(box),images[1][device,"record"].crop(box))
        changed=changed_pixels(diff)
        rows[device+"/record"]["record_region_vs_below_different_rgb_pixels"]=changed
        require(changed>0,device+" same rendered result despite different wave")
    (output/"comparison.json").write_text(json.dumps({"failures":errors,"observations":rows,"png_sha256":image_hashes},indent=2,ensure_ascii=False)+"\n")
    if errors:
        raise SystemExit("\n".join(errors))
    print("Validated",len(rows),"paired screens and both sets of 18 real button presses.")


if __name__ == "__main__":
    p=argparse.ArgumentParser(__doc__)
    for name in ["control","candidate","output"]:
        p.add_argument(name,type=Path)
    a=p.parse_args()
    check(a.control,a.candidate,a.output)
