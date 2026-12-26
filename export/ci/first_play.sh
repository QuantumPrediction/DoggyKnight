#!/bin/bash
# Exercise the exported offline game, outside the source tree, with a fresh
# profile for each action and screen size.
set -euo pipefail
pack="${1:?pass absolute iOS PCK path}"
probe="$PWD/tools/qa/ios_first_play.gd"
checker="$PWD/export/ci/check_ios_menu.py"
mkdir -p "${FIRST_PLAY_FRAMES:?}"
test -s "$pack"
cd "$(dirname "$pack")"
run_case() {
  export FIRST_PLAY_MODE="$1" FIRST_PLAY_LOCALE="$2" FIRST_PLAY_VIEW="$3"
  local log="$PWD/$1-$3.log"
  XDG_DATA_HOME="$(mktemp -d)" timeout 100 xvfb-run -a -s '-screen 0 1280x1024x24' \
    "$GODOT" --main-pack "$pack" --rendering-driver opengl3 --audio-driver Dummy \
    --fixed-fps 60 --resolution "$3" --language "$2" --script "$probe" 2>&1 | tee "$log"
  if grep -Eq 'SCRIPT ERROR|^ERROR:|FIRST_PLAY_FAILED' "$log"; then exit 1; fi
  grep -q "^FIRST_PLAY_OK $1 " "$log"
  python3 "$checker" "$FIRST_PLAY_FRAMES/$1-$3-title.png"
}
for size in 360x640 390x844; do
  run_case hold zh_TW "$size"
  run_case tap en "$size"
  run_case skip ja "$size"
done
python3 - "$FIRST_PLAY_FRAMES" <<'PY'
from pathlib import Path
import sys
from PIL import Image, ImageStat

frames = Path(sys.argv[1])
def contrast(name):
    with Image.open(frames / (name + ".png")) as image:
        return ImageStat.Stat(image.convert("L")).stddev[0]

# Reject blank screenshots independently of button positions and level signals.
for size in ("360x640", "390x844"):
    for mode in ("hold", "tap", "skip"):
        for stage in ("sword", "level"):
            name = f"{mode}-{size}-{stage}"
            if contrast(name) < 15:
                sys.exit("Blank screen in " + name)
print("FIRST_PLAY_RENDER_OK")
PY
