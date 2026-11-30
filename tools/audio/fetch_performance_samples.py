#!/usr/bin/env python3
"""Reconstruct the chamber orchestra used to render the chapter scores."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
from http.client import IncompleteRead
import json
from pathlib import Path
import tempfile
from time import sleep
from urllib.error import HTTPError, URLError
from urllib.parse import quote
from urllib.request import Request, urlopen


MANIFEST = Path(__file__).with_name("performance_samples.json")
UPSTREAM = "https://raw.githubusercontent.com/sgossner/VSCO-2-CE"


def write_atomic(destination, data):
    handle = tempfile.NamedTemporaryFile(dir=destination.parent, delete=False)
    staging = Path(handle.name)
    try:
        with handle:
            handle.write(data)
        staging.replace(destination)
    finally:
        staging.unlink(missing_ok=True)


def fetch_recording(directory, revision, row):
    destination = directory / row["file"]
    if destination.is_file() and destination.stat().st_size == row["bytes"]:
        if hashlib.sha256(destination.read_bytes()).hexdigest() == row["sha256"]:
            return

    url = f'{UPSTREAM}/{revision}/{quote(row["path"])}'
    request = Request(url, headers={"User-Agent": "GoldenKnight-score-render"})
    for attempt in range(3):
        try:
            with urlopen(request, timeout=45) as response:
                data = response.read(row["bytes"] + 1)
            break
        except (HTTPError, URLError, TimeoutError, IncompleteRead) as error:
            if isinstance(error, HTTPError) and error.code not in (408, 429) and error.code < 500:
                raise
            if attempt == 2:
                raise
            sleep(attempt + 1)
    if len(data) != row["bytes"] or hashlib.sha256(data).hexdigest() != row["sha256"]:
        raise ValueError(f'Recording size or SHA-256 mismatch: {row["path"]}')

    destination.parent.mkdir(parents=True, exist_ok=True)
    write_atomic(destination, data)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path, help="sample cache outside the Godot project")
    directory = parser.parse_args().directory
    directory.mkdir(parents=True, exist_ok=True)

    manifest_bytes = MANIFEST.read_bytes()
    manifest = json.loads(manifest_bytes)
    rows = [row for family in manifest["instruments"].values() for row in family]
    with ThreadPoolExecutor(max_workers=6) as workers:
        jobs = [workers.submit(fetch_recording, directory, manifest["revision"], row) for row in rows]
        for job in jobs:
            job.result()
    write_atomic(directory / "bank.json", manifest_bytes)
    print(f"Verified {len(rows)} recordings ({sum(row['bytes'] for row in rows):,} bytes) in {directory}")


if __name__ == "__main__":
    main()
