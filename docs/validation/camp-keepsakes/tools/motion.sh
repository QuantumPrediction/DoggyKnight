#!/usr/bin/env bash
set -euo pipefail
project=$(realpath "$1")
out=$(realpath -m "$2")
edition=$3
if test -e "$out"; then echo 'Use an unused output directory.' >&2; exit 2; fi
mkdir -p "$out"
tool=$(cd "$(dirname "$0")" && pwd)
args=()
if test -n "${4:-}"; then
 pack=$(realpath "$4"); args+=(--main-pack "$pack"); sha256sum "$pack" > "$out/pack.sha256"
fi
sha256sum "$tool"/{probe,foreground,motion}.gd > "$out/probe.sha256"
for width in 360 390; do
 mkdir -p "$out/profile/$width"
 CAMP_PROOF_QUICK=1 CAMP_PROOF_OUT="$out" CAMP_PROOF_WIDTH="$width" CAMP_PROOF_EDITION="$edition" XDG_DATA_HOME="$out/profile/$width" timeout 60s godot --path "$project" "${args[@]}" --headless --audio-driver Dummy --fixed-fps 60 --script "$tool/motion.gd" > "$out/$width.log" 2>&1
 if rg -q 'SCRIPT ERROR' "$out/$width.log" || ! test -s "$out/$width-fish-motion.json"; then tail -15 "$out/$width.log"; exit 2; fi
done
