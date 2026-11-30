#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 3 ]; then
  echo "Usage: record-live-frames.sh GODOT_PROJECT OUTPUT MATCHED_CANDIDATE_CAPTURES" >&2
  exit 2
fi
root=$(realpath "$1")
mkdir -p "$2"
out=$(realpath "$2")
matched=$(realpath "$3")
scripts=$(cd "$(dirname "$0")" && pwd)
alias_root=$(mktemp -d "$out/native-project-XXXXXX")
python3 - "$root" "$alias_root" "$scripts" <<'PY'
import sys,shutil
from pathlib import Path
src,dst,tools=map(Path,sys.argv[1:])
for p in src.iterdir():
    if p.name not in ('.git','.godot','tools','docs'):
        (dst/p.name).symlink_to(p,target_is_directory=p.is_dir())
cache=dst/'.godot'
cache.mkdir()
for p in (src/'.godot').iterdir():
    if p.is_dir(): (cache/p.name).symlink_to(p,target_is_directory=True)
    else: shutil.copy2(p,cache/p.name)
tmp=dst/'tools'
tmp.mkdir()
for p in (src/'tools').iterdir():
    (tmp/p.name).symlink_to(p,target_is_directory=p.is_dir())
shutil.copy2(tools/'continuous-probe.gd',tmp/'continuous-probe.gd')
scene=(src/'tools'/'ultimate_scene_probe.tscn').read_text().replace('res://tools/ultimate_scene_probe.gd','res://tools/continuous-probe.gd')
(tmp/'continuous-probe.tscn').write_text(scene)
PY
for role in knight mage archer; do
  raw=$(mktemp -d "$out/native-$role-XXXXXX")
  XDG_DATA_HOME="$raw/profile" ULTIMATE_CAPTURE='' timeout 50s godot --display-driver x11 --rendering-method gl_compatibility --audio-driver Dummy --windowed --resolution 360x640 --path "$alias_root" --fixed-fps 60 --quit-after 180 res://tools/continuous-probe.tscn -- "--role=$role" "--out=$raw" > "$raw/engine.log" 2>&1 || { cat "$raw/engine.log"; exit 1; }
  rg ULTIMATE_PROBE "$raw/engine.log"
  cmp "$raw/physics.json" "$matched/$role/physics.json"
  python3 "$scripts/encode-native.py" "$role" "$raw" "$matched/$role" "$out"
done
