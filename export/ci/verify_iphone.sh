#!/bin/bash
# Run in a fresh directory. This never requests provisioning or uploads a build.
set -euo pipefail
root="$(mktemp -d "$RUNNER_TEMP/iphone.XXXXXXXX")"
ios="$root/ios"
"$GODOT" --headless --path . --import
python3 export/preflight_mobile.py
python3 export/ios_candidate.py "$ios"
plutil -lint "$ios"/DoggyKnight/*.lproj/InfoPlist.strings
xcodebuild -quiet -project "$ios/DoggyKnight.xcodeproj" -scheme DoggyKnight \
  -configuration Release -destination 'generic/platform=iOS' \
  -derivedDataPath "$root/derived" CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO \
  DEVELOPMENT_TEAM= CONFIGURATION_BUILD_DIR="$root/products" build
python3 export/ios_candidate.py "$ios" --check-app "$root/products/DoggyKnight.app"
if [[ -n "${GITHUB_ENV:-}" ]]; then
  echo "VERIFIED_IOS_PROJECT=$ios" >> "$GITHUB_ENV"
fi
