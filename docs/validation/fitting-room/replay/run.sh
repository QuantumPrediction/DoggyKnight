#!/bin/bash
set -euo pipefail
probe_dir=$(cd -- "$(dirname -- "$0")" && pwd)
project=$(realpath -- "$1")
dest=$(realpath -m -- "$2")
render_mode=${3:-headless}
entry=probe.gd
if [[ "${4:-main}" == edge ]]; then
    entry=edge.gd
fi
mkdir -p "$dest"
profile_dir=$(mktemp -d "$dest/isolated-profile-XXXXXXXX")
rev=$(git -C "$project" rev-parse HEAD)
mode_flag=(--headless)
if [[ "$render_mode" == native ]]; then
    mode_flag=(--display-driver x11 --rendering-method gl_compatibility --gpu-index 0 --disable-vsync)
elif [[ "$render_mode" != headless ]]; then
    echo "Expected native or headless" >&2
    exit 2
fi
sha256sum "$probe_dir/probe.gd" > "$dest/probe-source.sha256"
if [[ "$entry" == edge.gd ]]; then
    sha256sum "$probe_dir/edge.gd" >> "$dest/probe-source.sha256"
fi
git -C "$project" status --short > "$dest/project-status.txt"
git -C "$project" rev-parse HEAD HEAD^{tree} > "$dest/project-source.txt"
git -C "$project" diff --binary HEAD -- game ui core data project.godot | sha256sum >> "$dest/project-source.txt"
XDG_DATA_HOME="$profile_dir" ATELIER_PROBE_REV="$rev" ATELIER_PROBE_OUTPUT="$dest" ATELIER_PROBE_RENDER="$render_mode" \
    timeout 260s godot --path "$project" "${mode_flag[@]}" --audio-driver Dummy \
        --fixed-fps 60 --resolution 360x640 --script "$probe_dir/$entry" > "$dest/godot.log" 2>&1
python3 -c 'import json,sys; x=json.load(open(sys.argv[1])); print("renderer",x["display"],"records",len(x["records"]),"failures",len(x["failures"]),"PNGs",sum("png" in r for r in x["records"])); assert x["records"] and not x["failures"]' "$dest/checkpoints.json"

