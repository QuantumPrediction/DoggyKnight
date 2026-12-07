#!/bin/bash
set -euo pipefail
probe=$(cd "$(dirname "$0")" && pwd)/training-probe.gd
source_tree=$(realpath "$1")
out=$(realpath -m "$2")
extra=()
if [ -n "${3:-}" ]; then extra=(--main-pack "$(realpath "$3")"); fi
if [ -e "$out" ]; then echo 'Choose a fresh output path.' >&2; exit 2; fi
mkdir -p "$out"
for entry in title camp; do
    for size in 360 390; do
        id="$entry-$size"
        mkdir -p "$out/$id-user"
        XDG_DATA_HOME="$out/$id-user" godot --headless --fixed-fps 60 --audio-driver Dummy --path "$source_tree" "${extra[@]}" --script "$probe" -- "$entry" "$size" "$out/$id.json" > "$out/$id.log" 2>&1
        if rg -n 'SCRIPT ERROR|Parse Error' "$out/$id.log" || ! test -s "$out/$id.json"; then tail -16 "$out/$id.log"; exit 2; fi
    done
done
