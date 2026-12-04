#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then
  echo "Usage: run-scenes.sh PROJECT OUTPUT" >&2
  exit 2
fi
project=$(realpath "$1")
mkdir -p "$2"
out=$(realpath "$2")
scene_rel=${ULTIMATE_SCENE:-tools/ultimate_scene_probe.tscn}
test -f "$project/$scene_rel"
flags=(--display-driver x11 --rendering-method gl_compatibility --windowed --resolution 360x640)
if [ "${ULTIMATE_HEADLESS:-0}" = 1 ]; then
  flags=(--headless)
  capture=''
else
  capture=1
fi
for role in knight mage archer; do
  mkdir -p "$out/$role"
  profile=$(mktemp -d "$out/profile-$role-XXXXXX")
  XDG_DATA_HOME="$profile" ULTIMATE_CAPTURE="$capture" timeout 45s godot "${flags[@]}" --audio-driver Dummy --path "$project" --fixed-fps 60 --quit-after 180 "res://$scene_rel" -- "--role=$role" "--out=$out/$role" > "$out/$role.log" 2>&1 || { cat "$out/$role.log"; exit 1; }
  rg ULTIMATE_PROBE "$out/$role.log" || { cat "$out/$role.log"; exit 1; }
done
