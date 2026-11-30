#!/bin/bash
set -eu
project=$(realpath "$1")
out=$(realpath -m "$2")
render=${3:-headless}
if test -e "$out"; then echo "Choose a fresh observation directory." >&2; exit 1; fi
mkdir -p "$out/profile"
here=$(cd "$(dirname "$0")" && pwd)
args=(--headless)
case "$render" in
  native) args=(--display-driver x11 --rendering-method gl_compatibility --disable-vsync) ;;
  headless) ;;
  *) exit 1 ;;
esac
if test -n "${4:-}"; then args+=(--main-pack "$(realpath "$4")"); fi
XDG_DATA_HOME="$out/profile" CAMP_CAPTURE_OUT="$out" timeout 150s godot --path "$project" "${args[@]}" --fixed-fps 60 --resolution 360x640 --audio-driver Dummy --script "$here/capture.gd" > "$out/engine.log" 2>&1
if rg -q 'SCRIPT ERROR|Parse Error' "$out/engine.log"; then exit 1; fi
