#!/bin/bash
# Exercise an iPhone simulator without contacting the Developer portal or using an Apple ID.
# Use a disposable simulator only. A fresh install and a cold relaunch must both stay alive.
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
for phase in install relaunch; do
  launch="$(xcrun simctl launch --terminate-running-process "$udid" "$bundle" -AppleLanguages '(zh-Hant)' -AppleLocale zh_HK)"
  pid="$(echo "$launch" | awk -v name="$bundle:" '$1 == name {print $2}')"
  [[ "$pid" =~ ^[0-9]+$ ]]
  for t in 1 2; do
    sleep 12
    xcrun simctl io "$udid" screenshot --type=png "$frames/$phase-$t.png"
    if ! kill -0 "$pid" 2>/dev/null; then
      xcrun simctl spawn "$udid" log show --last 1m --style compact --predicate 'process == "DoggyKnight"' | tail -60 || true
      exit 1
    fi
  done
  xcrun simctl terminate "$udid" "$bundle"
  echo "SIMULATOR_PROCESS_OK $phase"
done
