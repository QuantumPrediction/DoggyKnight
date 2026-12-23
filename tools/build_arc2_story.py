#!/usr/bin/env python3
"""Compile docs/STORY_ARC2.md into data/story/arc2/*.tres (DialogueScript resources)."""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DOC = ROOT / "docs/STORY_ARC2.md"
OUT_DIR = ROOT / "data/story/arc2"


def parse_doc(path: Path) -> dict[str, list[dict[str, str]]]:
    result: dict[str, list[dict[str, str]]] = {}
    heading_re = re.compile(r"^###\s+`([a-z0-9_]+)`")
    current = ""
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        m = heading_re.match(line)
        if m:
            current = m.group(1)
            continue
        if line.startswith("## "):
            current = ""
            continue
        if not current or not line.startswith("| STORY_"):
            continue
        cells = [c.strip() for c in line.split("|")[1:-1]]
        if len(cells) < 3:
            continue
        result.setdefault(current, []).append({
            "key": cells[0],
            "speaker": cells[1],
            "expression": cells[2],
        })
    return result


def build_tres(script_id: str, lines: list[dict[str, str]]) -> str:
    out = [
        '[gd_resource type="Resource" script_class="DialogueScript" format=3]',
        "",
        '[ext_resource type="Script" path="res://core/data/dialogue_script.gd" id="1_script"]',
        '[ext_resource type="Script" path="res://core/data/dialogue_line.gd" id="2_line"]',
    ]
    refs: list[str] = []
    for idx, line in enumerate(lines, start=1):
        sub_id = f"line_{idx:02d}"
        refs.append(f'SubResource("{sub_id}")')
        out.extend([
            "",
            f'[sub_resource type="Resource" id="{sub_id}"]',
            'script = ExtResource("2_line")',
            f'speaker = &"{line["speaker"]}"',
            f'expression = &"{line["expression"]}"',
            f'text_key = "{line["key"]}"',
        ])
    out.extend([
        "",
        "[resource]",
        'script = ExtResource("1_script")',
        f'id = &"{script_id}"',
        f'lines = Array[ExtResource("2_line")]([{", ".join(refs)}])',
        "skippable = true",
        "",
    ])
    return "\n".join(out)


def main() -> int:
    scripts = parse_doc(DOC)
    if not scripts:
        raise SystemExit("No scripts parsed from docs/STORY_ARC2.md")
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    total_lines = 0
    for script_id, lines in scripts.items():
        path = OUT_DIR / f"{script_id}.tres"
        path.write_text(build_tres(script_id, lines), encoding="utf-8")
        total_lines += len(lines)
        print(f"  {path.relative_to(ROOT)}: {len(lines)} lines")
    print(f"Compiled {len(scripts)} Arc 2 scripts ({total_lines} lines).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
