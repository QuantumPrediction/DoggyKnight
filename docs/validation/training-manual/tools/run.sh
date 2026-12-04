#!/usr/bin/env bash
# run.sh PROJECT OUT PCK [headless|native] ; use '-' for installed source/imports.
set -euo pipefail
project=$(realpath "$1")
output=$(realpath -m "$2")
pack=$3
mode=${4:-headless}
probe=$(cd "$(dirname "$0")" && pwd)/training.gd
test ! -e "$output" || { echo "Use a fresh output path $output" >&2; exit 2; }
mkdir -p "$output"
args=(--headless)
if [[ $mode == native ]]; then
    args=(--display-driver x11 --rendering-method gl_compatibility --disable-vsync --disable-render-loop)
elif [[ $mode != headless ]]; then exit 2; fi
if [[ $pack != - ]]; then
    pack=$(realpath "$pack")
    sha256sum "$pack" > "$output/pack.sha256"
    args+=(--main-pack "$pack")
fi
fingerprint() {
    (cd "$project" && for path in game/camp/training.gd game/camp/camp.gd game/camp/training_shop.gd game/camp/training_config.tres data/progression/meta_upgrades.tres game/flow/flow_main.gd game/flow/save_store.gd ui/screens/title.gd i18n/strings.csv assets/illustrated/camp/training_insignia.webp; do
        if [[ -f $path ]]; then sha256sum "$path"; fi
    done)
}
fingerprint > "$output/source-before.sha256"
sha256sum "$probe" > "$output/probe.sha256"
(cd "$project" && git rev-parse HEAD 'HEAD^{tree}' && git status --porcelain) > "$output/source.txt"
for w in ${TRAINING_WIDTHS:-360 390}; do
    for entry in ${TRAINING_ENTRIES:-title camp}; do
        key=$entry-$w
        mkdir -p "$output/profiles/$key"
        status=0
        XDG_DATA_HOME="$output/profiles/$key" godot "${args[@]}" --path "$project" --fixed-fps 60 --audio-driver Dummy --script "$probe" -- "$entry" "$w" "$output" > "$output/$key.log" 2>&1 || status=$?
        if [[ $status != 0 ]] || rg -n 'SCRIPT ERROR|Parse Error' "$output/$key.log" || ! test -s "$output/$key.json"; then
            tail -28 "$output/$key.log"; exit 2
        fi
        rg '^TRAINING_EVIDENCE' "$output/$key.log"
    done
done
fingerprint > "$output/source-after.sha256"
if [[ $pack == - ]]; then
    cmp "$output/source-before.sha256" "$output/source-after.sha256"
else
    sha256sum --check "$output/pack.sha256" > "$output/pack-after.txt"
fi
sha256sum --check "$output/probe.sha256" > "$output/probe-after.txt"
