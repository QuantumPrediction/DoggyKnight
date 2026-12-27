#!/bin/bash
# Install just the engine and the matching iOS template in an ephemeral macOS runner.
set -euo pipefail
cd "$(mktemp -d "$RUNNER_TEMP/godot.XXXXXXXX")"
release=4.7.2-stable
base="https://github.com/godotengine/godot-builds/releases/download/$release/Godot_v$release"
curl -fsSL --retry 3 -o godot.zip "${base}_macos.universal.zip"
curl -fsSL --retry 3 -o templates.tpz "${base}_export_templates.tpz"
shasum -a 512 -c - <<'SUMS'
38aa16e5bba2083941fc5b3e54be0089bd4cc35e32415f5b9fd9a8a6a7b9818255d44532ea8ef94b5aef56c4b407c2d634fa4f657e4ebe681ebbf59b7bac69ca  godot.zip
ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079  templates.tpz
SUMS
unzip -q godot.zip
templates="$HOME/Library/Application Support/Godot/export_templates/4.7.2.stable"
mkdir -p "$templates"
unzip -joq templates.tpz templates/ios.zip -d "$templates"
echo "GODOT=$PWD/Godot.app/Contents/MacOS/Godot" >> "$GITHUB_ENV"
xcodebuild -version
xcrun --sdk iphoneos --show-sdk-version
test "$(xcodebuild -version | awk '/^Xcode / {print int($2)}')" -ge 26
test "$(xcrun --sdk iphoneos --show-sdk-version | cut -d. -f1)" -ge 26
