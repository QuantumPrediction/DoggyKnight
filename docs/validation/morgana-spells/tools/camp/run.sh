#!/usr/bin/env bash
set -euo pipefail
audit_dir="$(cd "$(dirname "$0")" && pwd)"
game_dir="$(cd "${1:-$audit_dir/../control}" && pwd)"
out_dir="${2:-$audit_dir/retest}"
mkdir -p "$out_dir"
out_dir="$(cd "$out_dir" && pwd)"
XDG_DATA_HOME="$out_dir/userdata" godot --headless --fixed-fps 60 --audio-driver Dummy --path "$game_dir" --script "$audit_dir/camp_inputs.gd" -- "$out_dir/observed.json" > "$out_dir/engine.log" 2>&1
python "$audit_dir/summarize.py" "$out_dir/observed.json" "$out_dir/engine.log" "$game_dir" "$audit_dir/camp_inputs.gd" > "$out_dir/surface-ux.json"
