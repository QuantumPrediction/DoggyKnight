"""Recover our unchanged 4.7.2 web runtime from an existing Sites source checkout.

The release build still uses Godot's exporter and our current custom HTML shell.
This is a bootstrap alternative when the official template installation is absent.
Only the pinned runtime shipped in v25 is accepted; game data is always rebuilt.
"""
import argparse
import gzip
import hashlib
import json
from pathlib import Path
import zipfile

WASM_SHA256 = "fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0"
ROOT = Path(__file__).resolve().parents[1]


def recover(site, destination):
    script = (site / "index.js").read_text()
    manifest = json.loads(script.split("\nconst payload = ", 1)[1].split(";\nwindow.checkGameFiles", 1)[0])
    metadata = manifest["index.wasm"]
    wasm = b""
    for part in metadata["parts"]:
        source = (site / part).resolve()
        if not source.is_relative_to(site.resolve()):
            raise ValueError("Runtime part is outside the selected source")
        wasm += gzip.decompress(source.read_bytes())
    if len(wasm) != metadata["size"] or hashlib.sha256(wasm).hexdigest() != WASM_SHA256 or metadata["sha256"] != WASM_SHA256:
        raise ValueError("Not the verified Golden Knight 4.7.2 web runtime")
    engine = script.split("\n(function (fetch) {\n", 1)[1].rsplit("\n})((request, options) => gameFetch(payload, request, options));", 1)[0]
    destination.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(destination, "w", zipfile.ZIP_DEFLATED) as archive:
        archive.writestr("godot.wasm", wasm)
        archive.writestr("godot.js", engine)
        archive.writestr("godot.html", (ROOT / "export/web/shell.html").read_bytes())
        for suffix in ("audio.worklet.js", "audio.position.worklet.js"):
            archive.writestr("godot." + suffix, (site / ("index." + suffix)).read_bytes())
    print(f"Recovered the pinned web runtime: {destination}; wasm SHA256 {WASM_SHA256}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("site", type=Path)
    parser.add_argument("template", type=Path)
    args = parser.parse_args()
    recover(args.site, args.template)
