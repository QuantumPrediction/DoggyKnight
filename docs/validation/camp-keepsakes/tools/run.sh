#!/usr/bin/env bash
set -euo pipefail
project=$(realpath "$1")
out=$(realpath -m "$2")
edition=$3
render=${4:-headless}
case "$edition" in control|candidate) ;; *) exit 2;; esac
case "$render" in headless) args=(--headless);; native) args=(--display-driver x11 --rendering-method gl_compatibility --disable-vsync --disable-render-loop);; *) exit 2;; esac
if test -e "$out"; then echo "Output exists: $out" >&2; exit 2; fi
mkdir -p "$out/profiles"
probe=$(cd "$(dirname "$0")" && pwd)/probe.gd
if test -n "${5:-}"; then
    pack=$(realpath "$5")
    args+=(--main-pack "$pack")
    sha256sum "$pack" > "$out/pack.sha256"
fi
(cd "$project" && git rev-parse HEAD 'HEAD^{tree}' && git status --short) > "$out/revision.txt"
fingerprint() {
    (cd "$project" && sha256sum game/minigames/{minigame_base,minigame_grading,minigame_ui}.gd game/minigames/{scroll/scroll,wake/wake,fish/fish}_minigame.gd game/minigames/{scroll/scroll,wake/wake,fish/fish}_{config,grading}.tres game/camp/{camp.gd,camp_config.tres} i18n/strings.csv &&
        for path in game/minigames/camp_result_card.gd assets/illustrated/camp/pastime_keepsakes.webp; do
            if test -f "$path"; then sha256sum "$path"; fi
        done)
}
fingerprint > "$out/source.sha256"
sha256sum "$probe" > "$out/probe.sha256"
for width in ${CAMP_PROOF_WIDTHS:-360 390}; do
    mkdir -p "$out/profiles/$width"
    rc=0
    CAMP_PROOF_OUT="$out" CAMP_PROOF_WIDTH="$width" CAMP_PROOF_EDITION="$edition" XDG_DATA_HOME="$out/profiles/$width" timeout 360s godot --path "$project" "${args[@]}" --fixed-fps 60 --audio-driver Dummy --resolution 360x640 --script "$probe" > "$out/$width.log" 2>&1 || rc=$?
    if rg -q 'SCRIPT ERROR|Parse Error' "$out/$width.log" || ! test -s "$out/$width.json" || test "$rc" -ne 0; then
        tail -24 "$out/$width.log"; exit 2
    fi
    rg '^CAMP_OBSERVED' "$out/$width.log"
done
fingerprint > "$out/source-after.sha256"
cmp "$out/source.sha256" "$out/source-after.sha256"
