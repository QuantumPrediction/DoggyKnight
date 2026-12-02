#!/usr/bin/env bash
# PACKAGE (- for source), output directory, project path (only for source). Use an X11 display.
set -euo pipefail
out=$(realpath -m "$2")
script=$(cd "$(dirname "$0")" && pwd)/opening_route.gd
test ! -e "$out"
mkdir -p "$out/empty"
if [[ "$1" == - ]]; then
  args=(--path "$(realpath "$3")")
else
  pack=$(realpath "$1")
  args=(--path "$out/empty" --main-pack "$pack")
  sha256sum "$pack" > "$out/pack.sha256"
fi
sha256sum "$script" > "$out/probe.sha256"
for width in ${WIDTHS:-360 390}; do
  for seed in ${SEEDS:-47 83}; do
    run="$out/$width-$seed"
    mkdir -p "$run/profile"
    XDG_DATA_HOME="$run/profile" godot --display-driver x11 --rendering-method gl_compatibility --disable-vsync --disable-render-loop --fixed-fps 60 --audio-driver Dummy \
       "${args[@]}" --script "$script" -- "$width" "$seed" "$run" >"$run/run.log" 2>&1
    test -s "$run/run.json" && ! rg 'SCRIPT ERROR|Parse Error' "$run/run.log"
    rg '^OPENING_ROUTE' "$run/run.log"
  done
done
sha256sum --check "$out/probe.sha256"
if [[ "$1" != - ]]; then sha256sum --check "$out/pack.sha256"; fi
