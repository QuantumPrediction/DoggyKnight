#!/usr/bin/env python3
"""Check the generated iOS plist and apply the project's localized display names."""

import argparse
import json
import plistlib
import re
from pathlib import Path

PROJECT = Path(__file__).resolve().parents[1] / "project.godot"


def project_names() -> dict[str, str]:
    text = PROJECT.read_text(encoding="utf-8")

    def setting(key: str):
        match = re.search(rf"^config/{key}=\s*", text, re.M)
        if not match:
            raise ValueError(f"Missing config/{key} in project.godot")
        return json.JSONDecoder().raw_decode(text, match.end())[0]

    names = setting("name_localized")
    return {"en": names["en"], "ja": names["ja"], "zh_TW": names.get("zh_TW", setting("name"))}


def check_plist(app_dir: Path) -> None:
    plist = (app_dir / f"{app_dir.name}-Info.plist").read_bytes()
    key = "CADisableMinimumFrameDurationOnPhone"
    # plistlib alone would silently accept duplicate dictionary keys.
    if plist.count(f"<key>{key}</key>".encode()) != 1 or plistlib.loads(plist).get(key) is not True:
        raise ValueError(f"Expected exactly one enabled {key} in the exported Info.plist")


def localize(app_dir: Path) -> None:
    # Godot 4.7.2 writes config/name into en.lproj and leaves zh_TW.lproj blank.
    for locale, name in project_names().items():
        path = app_dir / f"{locale}.lproj" / "InfoPlist.strings"
        original = path.read_text(encoding="utf-8")
        entry = f"CFBundleDisplayName = {json.dumps(name, ensure_ascii=False)};"
        updated, count = re.subn(r'^[ \t]*"?CFBundleDisplayName"?\s*=.*?;[ \t]*$', lambda _: entry,
                                 original, flags=re.M)
        if count > 1:
            raise ValueError(f"Duplicate CFBundleDisplayName in {path}")
        if count == 0:
            updated = f"{original.rstrip()}\n{entry}"
        path.write_text(updated.rstrip() + "\n", encoding="utf-8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("app_dir", type=Path, help="e.g. build/ios/DoggyKnight")
    app_dir = parser.parse_args().app_dir
    check_plist(app_dir)
    localize(app_dir)
