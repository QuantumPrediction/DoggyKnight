#!/bin/bash
set -eu
project=$(realpath "$1")
out=$(realpath -m "$2")
render=${3:-headless}
if test -e "$out"; then echo "Choose a fresh output directory." >&2; exit 1; fi
mkdir -p "$out/profile"
here=$(cd "$(dirname "$0")" && pwd)
args=(--headless)
case "$render" in
    headless) ;;
    native) args=(--display-driver x11 --rendering-method gl_compatibility --disable-vsync) ;;
    *) echo "Choose headless or native." >&2; exit 1 ;;
esac
git -C "$project" rev-parse HEAD 'HEAD^{tree}' > "$out/source.txt"
sha256sum "$project/game/flow/flow_main.gd" "$project/ui/screens/failure.gd" "$project/i18n/strings.csv" "$here/capture.gd" > "$out/source.sha256"
if test -f "$project/assets/illustrated/endless/trial_folio.webp"; then
    sha256sum "$project/assets/illustrated/endless/trial_folio.webp" "$project/ui/screens/endless_record.gd" >> "$out/source.sha256"
fi
XDG_DATA_HOME="$out/profile" TRIAL_CAPTURE_OUT="$out" timeout 150s godot --path "$project" "${args[@]}" --fixed-fps 60 --resolution 360x640 --audio-driver Dummy --script "$here/capture.gd" > "$out/engine.log" 2>&1
if rg -q 'SCRIPT ERROR|Parse Error' "$out/engine.log"; then exit 1; fi
python3 - "$out/observations.json" "$render" <<'CHECK'
import json
import sys
with open(sys.argv[1]) as stream:
    take = json.load(stream)
assert take["native"] == (sys.argv[2] == "native")
assert len(take["records"]) == len(take["clicks"]) == 18 and not take["failures"]
CHECK
