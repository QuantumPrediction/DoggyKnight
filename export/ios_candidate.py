"""Export an isolated offline iPhone project and check the bytes that Xcode receives."""
import argparse
import hashlib
import json
import os
import plistlib
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from export import localize_ios, preflight_mobile

NAME = "DoggyKnight"
UNSIGNED_TEAM = "UNSIGNED00"
DEFAULT_BUNDLE = "com.quantumprediction.doggyknight"
UNUSED_PERMISSIONS = ("NSCameraUsageDescription", "NSPhotoLibraryUsageDescription",
                      "NSMicrophoneUsageDescription")
GAME_DIRS = ("assets", "core", "data", "game", "i18n", "platform", "ui")
REQUIRED_REASONS = {"FileTimestamp", "SystemBootTime", "DiskSpace"}


def require(test, message):
    if not test:
        raise ValueError(message)


def project_version():
    matches = re.findall(r'^config/version="(\d+\.\d+\.\d+)"$', (ROOT / "project.godot").read_text(), re.M)
    require(len(matches) == 1, "Expected one project version")
    return matches[0]


def configured_preset(text, team, bundle, version, build):
    require(re.fullmatch(r"[A-Z0-9]{10}", team), "Invalid team ID")
    require(re.fullmatch(r"[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+", bundle)
            and "prototype" not in bundle.lower(), "Invalid or prototype bundle identifier")
    require(version == project_version(), "Marketing version must match project.godot")
    require(re.fullmatch(r"[1-9]\d{0,3}(?:\.\d{1,2}){0,2}", build), "Invalid build number")
    sections = re.split(r"(?=^\[preset\.\d+(?:\.options)?\]$)", text, flags=re.M)
    presets = [i for i, s in enumerate(sections) if '\nname="iOS"\n' in s]
    require(len(presets) == 1, "Expected one iOS preset")
    idx = presets[0]
    prefix = sections[idx].split("]", 1)[0]
    require('\ncustom_features="offline_ios"\n' in sections[idx] and idx + 1 < len(sections)
            and sections[idx+1].startswith(prefix + ".options]"), "Missing offline iOS options")
    fields = {"app_store_team_id": json.dumps(team), "bundle_identifier": json.dumps(bundle),
              "short_version": json.dumps(version), "version": json.dumps(build),
              "export_project_only": "true"}
    for key, value in fields.items():
        sections[idx+1], changed = re.subn(rf'^application/{key}=.*$', f'application/{key}={value}',
                                          sections[idx+1], flags=re.M)
        require(changed == 1, f"Expected a single iOS application/{key}")
    return "".join(sections)


def check_privacy(data):
    require(data.get("NSPrivacyTracking") is False, "Tracking must be explicitly off")
    for key in ("NSPrivacyTrackingDomains", "NSPrivacyCollectedDataTypes"):
        require(data.get(key, []) == [], f"Unexpected {key} in offline build")
    entries = data.get("NSPrivacyAccessedAPITypes", [])
    reasons = set()
    for entry in entries:
        codes = entry.get("NSPrivacyAccessedAPITypeReasons")
        require(isinstance(codes, list) and codes and all(isinstance(c, str) and c.strip() for c in codes),
                "Every accessed API needs a reason")
        reasons.add(entry["NSPrivacyAccessedAPIType"].removeprefix("NSPrivacyAccessedAPICategory"))
    require(REQUIRED_REASONS <= reasons, "Missing Godot required-reason API declaration")


def clean_offline_permissions(app, info_path):
    # The stock template emits three *empty* usage strings even without camera support.
    # Never silently remove a declared purpose. New capabilities require explicit review.
    info = plistlib.loads(info_path.read_bytes())
    for key in UNUSED_PERMISSIONS:
        require(info.get(key, "") == "", f"Unexpected purpose string for {key}")
        info.pop(key, None)
    info_path.write_bytes(plistlib.dumps(info, sort_keys=False))
    for path in app.glob("*.lproj/InfoPlist.strings"):
        text = path.read_text()
        for key in UNUSED_PERMISSIONS:
            text = re.sub(rf'(?m)^[ \t]*"?{key}"?[ \t]*=[ \t]*"";[ \t]*\n?', "", text)
            require(key not in text, f"Nonempty {key} in {path.name}")
        path.write_text(text)


def check_info(info):
    require(info.get("UISupportedInterfaceOrientations") == ["UIInterfaceOrientationPortrait"],
            "Only portrait is supported")
    require(info.get("CADisableMinimumFrameDurationOnPhone") is True, "ProMotion setting missing")
    require(not any(info.get(k) for k in ("UIFileSharingEnabled", "LSSupportsOpeningDocumentsInPlace")),
            "Game saves may not be exposed")
    for key in (*UNUSED_PERMISSIONS, "NSUserTrackingUsageDescription"):
        require(key not in info, f"Unexpected offline permission {key}")


def check_project(folder, bundle, version, build, team):
    app = folder / NAME
    info_path = app / f"{NAME}-Info.plist"
    localize_ios.check_plist(app)
    localize_ios.localize(app)
    clean_offline_permissions(app, info_path)
    check_info(plistlib.loads(info_path.read_bytes()))
    check_privacy(plistlib.loads((folder / "PrivacyInfo.xcprivacy").read_bytes()))
    require(not plistlib.loads((app / f"{NAME}.entitlements").read_bytes()), "Unexpected entitlements")
    project = (folder / f"{NAME}.xcodeproj/project.pbxproj").read_text()
    expected = {"PRODUCT_BUNDLE_IDENTIFIER": bundle, "MARKETING_VERSION": version,
                "CURRENT_PROJECT_VERSION": build, "DEVELOPMENT_TEAM": team,
                "IPHONEOS_DEPLOYMENT_TARGET": "15.0", "TARGETED_DEVICE_FAMILY": "1"}
    for key, value in expected.items():
        actual = re.findall(rf'^\s*{key} = "?([^";]+)"?;', project, re.M)
        require(len(actual) >= 2 and set(actual) == {value}, f"Xcode settings mismatch: {key}")
    for name in ("PrivacyInfo.xcprivacy", f"{NAME}.pck"):
        require(project.count(f"{name} in Resources") >= 2, f"{name} missing from Copy Bundle Resources")
    for locale in localize_ios.project_names():
        require(f"{locale}.lproj/InfoPlist.strings" in project, f"Missing Xcode locale {locale}")
    with Image.open(app / "Images.xcassets/AppIcon.appiconset/Icon-1024.png") as icon:
        require(icon.mode == "RGB" and icon.size == (1024, 1024), "Store icon must be opaque 1024 RGB")
    require('contentMode="scaleAspectFit"' in (app / "Launch Screen.storyboard").read_text(),
            "Launch image may be distorted")


def digest(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def check_built_app(app, folder, bundle, version, build):
    info = plistlib.loads((app / "Info.plist").read_bytes())
    check_info(info)
    expected = {"CFBundleIdentifier": bundle, "CFBundleShortVersionString": version,
                "CFBundleVersion": build, "UIDeviceFamily": [1], "MinimumOSVersion": "15.0"}
    for key, value in expected.items():
        require(info.get(key) == value, f"Built app mismatch: {key}")
    require(int(info.get("DTXcode", "0")) >= 2600 and
            re.match(r"^iphoneos(\d+)", info.get("DTSDKName", "")) and
            int(re.match(r"^iphoneos(\d+)", info["DTSDKName"])[1]) >= 26, "Need Xcode and iPhoneOS SDK 26+")
    check_privacy(plistlib.loads((app / "PrivacyInfo.xcprivacy").read_bytes()))
    require(digest(app / f"{NAME}.pck") == digest(folder / f"{NAME}.pck"), "Pack changed during build")
    require((app / NAME).stat().st_size > 0, "Missing executable")
    for locale, name in localize_ios.project_names().items():
        path = app / f"{locale}.lproj/InfoPlist.strings"
        data = subprocess.check_output(["plutil", "-convert", "json", "-o", "-", str(path)])
        require(json.loads(data).get("CFBundleDisplayName") == name, f"Incorrect display name: {locale}")
    print("IPHONE_APP_OK", version, build, digest(app / f"{NAME}.pck"))


def godot(engine, folder, *args, isolated=False):
    env = os.environ.copy()
    if isolated:
        env.update(HOME=str(folder), XDG_DATA_HOME=str(folder / "data"))
    result = subprocess.run([engine, "--headless", "--path", str(folder), *map(str, args)],
                            cwd=folder, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            text=True, timeout=600)
    fatal = ("ERROR:", "Parse Error", "leaked at exit", "still in use at exit",
             "Audio playback still referenced at shutdown")
    errors = [line for line in result.stdout.splitlines() if any(err in line for err in fatal)]
    if result.returncode or errors:
        print("\n".join(errors[:20]), result.stdout[-2500:], file=sys.stderr)
        raise RuntimeError(f"Godot {args[0]} failed")
    return result.stdout


def export_project(folder, team, bundle, version, build):
    require(not folder.exists() or not any(folder.iterdir()), "Use an empty export directory")
    require(not folder.is_relative_to(ROOT) or folder.is_relative_to(ROOT / "export/build"),
            "Keep builds outside the game or in export/build")
    engine = shutil.which(os.environ.get("GODOT", "godot"))
    require(engine and subprocess.check_output([engine, "--version"], text=True).strip()
            == "4.7.2.stable.official.ed1daf0bf", "Use the pinned Godot 4.7.2 release")
    errors = preflight_mobile.check_safety_flags()
    require(not errors, "; ".join(errors))
    preset = configured_preset((ROOT / "export_presets.cfg").read_text(), team, bundle, version, build)
    folder.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="doggy-ios-") as tmp:
        source = Path(tmp) / "game-src"
        source.mkdir()
        for name in GAME_DIRS:
            shutil.copytree(ROOT / name, source / name)
        shutil.copy2(ROOT / "project.godot", source)
        (source / "export_presets.cfg").write_text(preset)
        # Initial import produces the CSV translations needed by scripts during editor startup.
        subprocess.run([engine, "--headless", "--path", str(source), "--import"],
                       stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT, check=True, timeout=600)
        godot(engine, source, "--import")
        godot(engine, source, "--export-release", "iOS", folder / f"{NAME}.ipa")
        check_project(folder, bundle, version, build, team)
        pack = folder / f"{NAME}.pck"
        subprocess.run([sys.executable, ROOT / "export/release_audit.py", "--pck", pack], check=True)
        verify = Path(tmp) / "readback"
        verify.mkdir()
        log = godot(engine, verify, "--main-pack", pack, "--verbose", "--script",
                    ROOT / "export/verify_packed_game.gd", isolated=True)
        for marker in ("MOBILE_SHOP_OK offline iOS", "PACK_OK:"):
            require(any(line.startswith(marker) for line in log.splitlines()), f"Missing {marker}")
        print("\n".join(line for line in log.splitlines() if "_OK" in line))
        print("IOS_PROJECT_OK unsigned", version, build, pack.stat().st_size, digest(pack))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--bundle", default=DEFAULT_BUNDLE)
    parser.add_argument("--version", default=project_version())
    parser.add_argument("--build", default="1")
    parser.add_argument("--signed-project", action="store_true", help="Read APPLE_TEAM_ID for later Xcode signing")
    parser.add_argument("--check-app", type=Path, help="Check the compiled iphoneos .app instead of exporting")
    args = parser.parse_args()
    if args.check_app:
        check_built_app(args.check_app, args.output.resolve(), args.bundle, args.version, args.build)
        return
    team = os.environ.get("APPLE_TEAM_ID", "") if args.signed_project else UNSIGNED_TEAM
    require(not args.signed_project or team != UNSIGNED_TEAM, "Need a real signing team")
    export_project(args.output.resolve(), team, args.bundle, args.version, args.build)


if __name__ == "__main__":
    main()
