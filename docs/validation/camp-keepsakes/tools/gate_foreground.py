"""Predeclared gate for revision four (after the third candidate covered the fish)."""
import argparse
import json
from pathlib import Path


def main():
    args = argparse.ArgumentParser()
    args.add_argument("pairs", type=Path)
    args.add_argument("out", type=Path)
    opt = args.parse_args()
    evidence = json.loads(opt.pairs.read_text())
    checks = []

    def record(name, actual, limit, ok):
        checks.append({"gate": name, "observed": actual, "threshold": limit, "pass": ok})

    record("six matched high-score results", evidence["matched_cases"], 6, evidence["matched_cases"] == 6)
    for pair in evidence["measurements"]:
        kind = pair["activity"]
        width = int(pair["viewport_px"][0])
        data = pair["features"]
        if kind == "scroll":
            for actor in ("merlin", "goldie"):
                row = data[actor]
                # Numbers are reported to 0.0001 percentage points in foreground pairs.
                record(f"{width} scroll {actor} card area <= v20", row["candidate"], row["control"], row["candidate"] <= row["control"])
            quote = data["merlin_quote"]["candidate"]
            record(f"{width} scroll speech and tail clear", quote, "> 0 logical px", quote > 0)
        elif kind == "wake":
            row = data["knight_anchors"]
            record(f"{width} wake does not newly cover any knight head anchor", row["candidate"], row["control"], row["candidate"] <= row["control"])
        elif kind == "fish":
            dog = data["goldie"]["candidate"]
            dish = data["bowl"]["candidate"]
            record(f"{width} fish dog entirely clear of the plaque", dog, 0.0, dog == 0.0)
            record(f"{width} fish bowl center clear of the plaque", dish, False, not dish)
    failures = [check["gate"] for check in checks if not check["pass"]]
    with opt.out.open("x") as f:
        json.dump({"checks": checks, "failures": failures}, f, indent=2)
        f.write("\n")
    print(f"{len(checks) - len(failures)}/{len(checks)}", failures)
    raise SystemExit(1 if failures else 0)


if __name__ == "__main__":
    main()
