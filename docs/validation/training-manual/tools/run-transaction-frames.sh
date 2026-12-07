#!/usr/bin/env bash
# USAGE: run-transaction-frames.sh PROJECT FRESH_OUTPUT PCK_OR_DASH [native|headless]
set -euo pipefail
project=$(realpath "$1"); out=$(realpath -m "$2"); pack=$3; mode=${4:-native}
probe_dir=$(cd "$(dirname "$0")" && pwd)
test ! -e "$out" || { echo "Use a fresh output path" >&2; exit 2; }
mkdir -p "$out"
case "$mode" in
    native) args=(--display-driver x11 --rendering-method gl_compatibility --disable-vsync --disable-render-loop) ;;
    headless) args=(--headless) ;;
    *) exit 2 ;;
esac
if [[ $pack != - ]]; then
    pack=$(realpath "$pack"); sha256sum "$pack" > "$out/pack.sha256"; args+=(--main-pack "$pack")
fi
sha256sum "$probe_dir/training.gd" "$probe_dir/transaction-frames.gd" > "$out/probes.sha256"
for size in ${TRAINING_WIDTHS:-360 390}; do
    for entry in ${TRAINING_ENTRIES:-title camp}; do
        folder="$out/$entry-$size"; mkdir -p "$folder/profile"
        XDG_DATA_HOME="$folder/profile" godot "${args[@]}" --path "$project" --fixed-fps 60 --audio-driver Dummy --script "$probe_dir/transaction-frames.gd" -- "$entry" "$size" "$folder" > "$folder/engine.log" 2>&1 || { tail -15 "$folder/engine.log"; exit 2; }
        if rg -n 'SCRIPT ERROR|Parse Error' "$folder/engine.log" || ! test -s "$folder/trace.json"; then tail -16 "$folder/engine.log";exit 2; fi
        rg '^TRAINING_TRANSACTION_FRAMES' "$folder/engine.log"
    done
done
if [[ $pack != - ]]; then sha256sum --check "$out/pack.sha256" > "$out/pack-after.txt"; fi
sha256sum --check "$out/probes.sha256" > "$out/probes-after.txt"
