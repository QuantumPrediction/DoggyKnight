#!/bin/bash
set -eu
project=$(realpath "$1")
out=$(realpath -m "$2")
edition=$3
render=${4:-headless}
if test -e "$out"; then echo 'Output path must be new.' >&2; exit 2; fi
mkdir -p "$out/profile"
probe_dir=$(cd "$(dirname "$0")" && pwd)
case "$edition" in control|candidate) ;; *) exit 2;; esac
case "$render" in headless) args=(--headless);; native) args=(--display-driver x11 --rendering-method gl_compatibility --disable-vsync);; *) exit 2;; esac
if test -n "${5:-}"; then
    pack=$(realpath "$5")
    args+=(--main-pack "$pack")
    sha256sum "$pack" > "$out/pack.sha256"
fi
(cd "$project" && git rev-parse HEAD 'HEAD^{tree}' && git status --short) > "$out/revision.txt"
(cd "$project" && sha256sum ui/illustrated/art_gallery.gd ui/screens/title.gd game/flow/flow_main.gd game/flow/save_store.gd core/app_lifecycle.gd core/safe_area.gd i18n/strings.csv data/levels/chapter_*.tres data/levels/level_*.tres) > "$out/source.sha256"
sha256sum "$probe_dir/probe.gd" > "$out/probe.sha256"
status=0
for w in 360 390; do
    for fixture in fresh partial legacy complete; do
        label="$w-$fixture"
        mkdir -p "$out/profile/$label"
        rc=0
        XDG_DATA_HOME="$out/profile/$label" GALLERY_WIDTH="$w" GALLERY_CASE="$fixture" GALLERY_EDITION="$edition" GALLERY_OUT="$out" timeout 180s godot --path "$project" "${args[@]}" --fixed-fps 60 --resolution 360x640 --audio-driver Dummy --script "$probe_dir/probe.gd" > "$out/$label.log" 2>&1 || rc=$?
        if rg -q 'SCRIPT ERROR|Parse Error' "$out/$label.log" || test ! -s "$out/$label.json"; then tail -24 "$out/$label.log"; exit 2; fi
        if test "$rc" -gt "$status"; then status=$rc; fi
    done
done
python3 - "$out" <<'MERGE'
import collections,json,sys
from pathlib import Path
out=Path(sys.argv[1]);parts=list(sorted(out.glob('[0-9]*-*.json'))); assert len(parts)==8
items=[json.loads(p.read_text()) for p in parts];r=items[0].copy(); r.update(observations=[],screens={},unmet_design={},probe_faults=[])
for it in items:
    assert (it['edition'],it['display'],it['engine'])==(r['edition'],r['display'],r['engine'])
    r['screens'].update(it['screens']);r['observations']+=it['observations'];r['probe_faults']+=it['probe_faults'];
    for name,ids in it['unmet_design'].items():r['unmet_design'].setdefault(name,[]).extend(ids)
(out/'raw.json').write_text(json.dumps(r,ensure_ascii=False,separators=(',',':'))+'\n');print(r['edition'],r['display'],'fixtures',len(r['observations']),'cells',sum(len(c['levels']) for c in r['observations']),'screen captures',len(r['screens']),'unmet',{k:len(v) for k,v in r['unmet_design'].items()},'faults',r['probe_faults'][:8]);
MERGE
exit "$status"
