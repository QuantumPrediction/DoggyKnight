#!/bin/bash
set -eu
project=$(realpath "$1")
out=$(realpath -m "$2")
edition=$3
render=${4:-headless}
case "$edition" in control|candidate) ;; *) exit 2;; esac
case "$render" in headless) args=(--headless);; native) args=(--display-driver x11 --rendering-method gl_compatibility --disable-vsync);; *) exit 2;; esac
if test -e "$out"; then echo 'Choose a fresh output directory.' >&2; exit 2; fi
mkdir -p "$out/profile"
probe=$(cd "$(dirname "$0")" && pwd)/probe.gd
if test -n "${5:-}"; then pack=$(realpath "$5"); args+=(--main-pack "$pack"); sha256sum "$pack" > "$out/pack.sha256"; fi
(cd "$project" && git rev-parse HEAD 'HEAD^{tree}' && git status --short) > "$out/revision.txt"
fingerprint() {
 (cd "$project" &&
   sha256sum game/flow/flow_main.gd game/flow/level_session.gd game/actors/enemies/{enemy_base,boss_base,morgana,black_knight}.gd game/combat/{attack_telegraph,difficulty_scaling}.gd ui/hud/{hud,boss_bar}.gd i18n/strings.csv data/levels/level_{3,1}_6.tres data/enemies/{morgana,black_knight,difficulty_scaling}.tres core/event_bus.gd &&
   for f in ui/hud/morgana_spell_sign.gd assets/illustrated/bosses/morgana_spell_seals.webp; do if test -f "$f"; then sha256sum "$f"; fi; done)
}
fingerprint > "$out/source.sha256"
sha256sum "$probe" > "$out/probe.sha256"
if test -n "${MORGANA_CLIP_DIR:-}"; then
    if test "$edition" != candidate || test "$render" != native || test -z "${5:-}" || test -e "$MORGANA_CLIP_DIR"; then echo 'Clip takes require a fresh directory, candidate native mode and release pack.' >&2; exit 2; fi
    export MORGANA_CLIP_DIR=$(realpath -m "$MORGANA_CLIP_DIR")
    mkdir -p "$MORGANA_CLIP_DIR/mirrors" "$MORGANA_CLIP_DIR/moon"
fi
for w in 360 390; do
  for fixture in staged direct cancel knight; do
    id="$w-$fixture"
    mkdir -p "$out/profile/$id"
    rc=0
    XDG_DATA_HOME="$out/profile/$id" MORGANA_WIDTH="$w" MORGANA_CASE="$fixture" MORGANA_EDITION="$edition" MORGANA_OUT="$out" timeout 120s godot --path "$project" "${args[@]}" --fixed-fps 60 --resolution 360x640 --audio-driver Dummy --script "$probe" > "$out/$id.log" 2>&1 || rc=$?
    if rg -q 'SCRIPT ERROR|Parse Error' "$out/$id.log" || test ! -s "$out/$id.json" || test "$rc" -ne 0; then tail -20 "$out/$id.log"; exit 2; fi
    gzip -n -9 "$out/$id.frames.jsonl"
    rg '^BOSS_CUE' "$out/$id.log"
  done
done
fingerprint > "$out/source-after.sha256"
if ! cmp -s "$out/source.sha256" "$out/source-after.sha256"; then echo 'Observed sources changed while sampling.' >&2; exit 2; fi
