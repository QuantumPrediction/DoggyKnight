#!/usr/bin/env bash
set -euo pipefail
project=$(realpath "$1")
out=$(realpath -m "$2")
edition=$3
if test -e "$out"; then echo 'Use a fresh output directory.' >&2; exit 2; fi
mkdir -p "$out/profile"
tool=$(cd "$(dirname "$0")" && pwd)
args=()
if test -n "${4:-}"; then
    pack=$(realpath "$4")
    args+=(--main-pack "$pack")
    sha256sum "$pack" > "$out/pack.sha256"
fi
sha256sum "$tool/probe.gd" "$tool/held.gd" > "$out/probe.sha256"
CAMP_PROOF_OUT="$out" CAMP_PROOF_EDITION="$edition" XDG_DATA_HOME="$out/profile" timeout 100s godot --headless --path "$project" "${args[@]}" --audio-driver Dummy --fixed-fps 60 --script "$tool/held.gd" > "$out/check.log" 2>&1
if rg -q 'SCRIPT ERROR|Parse Error' "$out/check.log" || ! test -s "$out/360.json"; then tail -18 "$out/check.log"; exit 2; fi
rg '^HELD_OBSERVED' "$out/check.log"
