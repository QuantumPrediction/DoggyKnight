#!/usr/bin/env bash
set -euo pipefail
project=$(realpath "$1")
out=$(realpath -m "$2")
if test -e "$out"; then echo 'Use an unused output directory.' >&2; exit 2; fi
mkdir -p "$out/profile"
tool=$(cd "$(dirname "$0")" && pwd)
args=()
if test -n "${3:-}"; then
 pack=$(realpath "$3"); args+=(--main-pack "$pack"); sha256sum "$pack" > "$out/pack.sha256"
fi
CAMP_INK_OUT="$out/ink.json" XDG_DATA_HOME="$out/profile" timeout 60s godot --path "$project" "${args[@]}" --display-driver x11 --rendering-method gl_compatibility --disable-vsync --disable-render-loop --audio-driver Dummy --fixed-fps 60 --resolution 360x640 --script "$tool/ink.gd" > "$out/ink.log" 2>&1
if rg -q 'SCRIPT ERROR' "$out/ink.log" || ! test -s "$out/ink.json"; then tail -15 "$out/ink.log"; exit 2; fi
