#!/bin/bash
# Exercise an iPhone simulator without contacting the Developer portal or using an Apple ID.
# Use a disposable simulator only. A fresh install and a cold relaunch must both show the title controls.
set -euo pipefail
work="$(mktemp -d "$RUNNER_TEMP/simcheck.XXXXXXXX")"
ios="${1:?Pass the already verified project directory}"
frames="$RUNNER_TEMP/ios-launch"
mkdir -p "$frames"
test -s "$ios/DoggyKnight.pck"
# The template's Info.plist advertises two slices. Verify the archive itself.
host_arch="$(uname -m)"
sim_lib="$ios/DoggyKnight.xcframework/ios-arm64_x86_64-simulator/libgodot.a"
xcrun lipo -info "$sim_lib"
xcrun lipo "$sim_lib" -verify_arch "$host_arch"
xcrun simctl list -j devices available > "$work/devices.json"
read -r device runtime < <(python3 - "$work/devices.json" <<'PY'
import json, sys, re
options = []
for runtime, entries in json.load(open(sys.argv[1]))["devices"].items():
    match = re.search(r"\.iOS-(\d+)-(\d+)", runtime)
    if not match or int(match[1]) < 26:
        continue
    for d in entries:
        if d.get("isAvailable") and "iPhone" in d["name"] and d.get("deviceTypeIdentifier"):
            options.append((tuple(map(int,match.groups())),d["name"] in ("iPhone 17","iPhone 16"),d["deviceTypeIdentifier"],runtime))
if not options:
    sys.exit("No available iPhone on iOS 26 or later")
print(*max(options)[2:])
PY
)
echo "iOS simulator $device $runtime $(uname -m)"
udid="$(xcrun simctl create GoldenKnightQA "$device" "$runtime")"
trap 'xcrun simctl shutdown "$udid" || true; xcrun simctl delete "$udid" || true' EXIT
xcrun simctl boot "$udid"
xcodebuild -quiet -project "$ios/DoggyKnight.xcodeproj" -scheme DoggyKnight \
  -configuration Release -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$work/derived" ARCHS="$host_arch" VALID_ARCHS="$host_arch" ONLY_ACTIVE_ARCH=NO \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO DEVELOPMENT_TEAM= \
  CONFIGURATION_BUILD_DIR="$work/products" build
app="$work/products/DoggyKnight.app"
cmp "$ios/DoggyKnight.pck" "$app/DoggyKnight.pck"
bundle="$(plutil -extract CFBundleIdentifier raw -o - "$app/Info.plist")"
test "$bundle" = com.quantumprediction.doggyknight
xcrun simctl bootstatus "$udid" -b
xcrun simctl install "$udid" "$app"
python3 -m unittest export.ci.test_ios_menu
# The previous PID-only check accepted four identical screenshots of the launch
# storyboard. Require two rendered menu frames per independent process instead.
diagnose() {
  for log in "$work/$phase.out" "$work/$phase.err"; do
    if [[ -f "$log" ]]; then
      grep -Ei 'godot|opengl|render|error|exception|fatal|warning|fail' "$log" | tail -35 | cut -c1-300 || true
    fi
  done
  if kill -0 "$pid" 2>/dev/null; then
    sample "$pid" 2 -file "$work/$phase.sample" 2>/dev/null || true
    grep -A32 'Call graph:' "$work/$phase.sample" | cut -c1-220 || true
  fi
  xcrun simctl spawn "$udid" log show --last 2m --style compact \
    --predicate 'process == "DoggyKnight" AND (messageType == error OR messageType == fault)' | tail -30 | cut -c1-300 || true
}

for phase in install relaunch; do
  launch="$(xcrun simctl launch --terminate-running-process --stdout="$work/$phase.out" --stderr="$work/$phase.err" \
    "$udid" "$bundle" -AppleLanguages '(zh-Hant)' -AppleLocale zh_HK)"
  pid="$(echo "$launch" | awk -v name="$bundle:" '$1 == name {print $2}')"
  [[ "$pid" =~ ^[0-9]+$ ]]
  start=$SECONDS
  consecutive=0
  while (( SECONDS - start < 120 )); do
    sleep 4
    if ! kill -0 "$pid" 2>/dev/null; then
      echo "Simulator terminated during $phase"
      diagnose
      exit 1
    fi
    rm -f "$work/current.png"
    frame="$frames/$phase-$((consecutive + 1)).png"
    xcrun simctl io "$udid" screenshot --type=png "$work/current.png"
    cp "$work/current.png" "$frame"
    if python3 export/ci/check_ios_menu.py "$frame"; then
      consecutive=$((consecutive + 1))
      if (( consecutive == 2 )); then break; fi
    else
      status=$?
      if [[ "$status" != 3 ]]; then exit "$status"; fi
      consecutive=0
    fi
  done
  if [[ "$consecutive" != 2 ]] || ! kill -0 "$pid" 2>/dev/null; then
    echo "No stable title controls on $phase in $((SECONDS - start)) seconds"
    diagnose
    exit 1
  fi
  xcrun simctl terminate "$udid" "$bundle"
  echo "SIMULATOR_MENU_OK $phase $((SECONDS - start))s"
done
