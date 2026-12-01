"""Frozen thresholds for the final fade and the retained sliding candidate, first frame included."""
import argparse
import hashlib
import json
from pathlib import Path


def summarize(file):
    data = file.read_bytes()
    frames = json.loads(data)
    cards = {tuple(f["card"]) for f in frames}
    buttons = {tuple(f["return_rect"]) if f["return_rect"] else None for f in frames}
    enabled = [f["sec"] for f in frames if f["enabled"]]
    alphas = [f["card_alpha"] for f in frames]
    observed = {
        "raw_sha256": hashlib.sha256(data).hexdigest(),
        "ticks": len(frames), "first_s": frames[0]["sec"], "last_s": frames[-1]["sec"],
        "different_card_rectangles": len(cards), "different_button_rectangles": len(buttons),
        "first_alpha": alphas[0], "full_alpha_at_s": next((f["sec"] for f in frames if f["card_alpha"] >= 0.99999), None),
        "first_enabled_s": enabled[0] if enabled else None,
    }
    checks = {
        "recorded_every_frame": len(frames) == 101 and all(abs(f["sec"]-t/60) <= 0.0001 for t, f in enumerate(frames)),
        "card_fixed": len(cards) == 1,
        "return_fixed_from_first_frame": len(buttons) == 1 and None not in buttons,
        "paper_fade": abs(alphas[0] - .8) < .00001 and abs((observed["full_alpha_at_s"] or 0) - .25) < .0001 and all(a <= b for a, b in zip(alphas, alphas[1:])),
        "gate_unchanged_and_stays_open": bool(enabled) and 1.3999 <= enabled[0] <= 1.4168 and len(enabled) == sum(f["sec"] >= enabled[0] for f in frames)
    }
    if "fish" in frames[0]:
        fish = [f["fish"] for f in frames]
        measured = {
            "smallest_pile": min(f["pile"] for f in fish),
            "overlap_dog_ticks": sum(f["dog_bbox_fraction"] > 0 for f in fish),
            "bowl_center_under_card_ticks": sum(f["bowl_under_card"] for f in fish),
            "pile_under_card_ticks": sum(f["gap_to_card"] < 0 for f in fish),
            "pile_under_shadow_ticks": sum(f["gap_including_card_shadow"] < 0 for f in fish),
            "minimum_gap_to_pile_logical": min(f["gap_to_card"] for f in fish),
            "minimum_gap_including_shadow_logical": min(f["gap_including_card_shadow"] for f in fish),
        }
        checks["dog_and_filled_bowl_and_pile_clear_even_through_shadow"] = measured["smallest_pile"] > 0 and not any(measured[k] for k in ("overlap_dog_ticks", "bowl_center_under_card_ticks", "pile_under_shadow_ticks"))
        observed.update(measured)
    return {"observed": observed, "checks": checks}


def main():
    args = argparse.ArgumentParser()
    args.add_argument("batch", type=Path)
    args.add_argument("result", type=Path)
    opt = args.parse_args()
    rows = {}
    for width in (360, 390):
        for game in ("scroll","wake","fish"):
            name = f"{width}-{game}"
            rows[name] = summarize(opt.batch / (name+"-motion.json"))
    failures = [f"{name}/{key}" for name, row in rows.items() for key, ok in row["checks"].items() if not ok]
    count = sum(len(row["checks"]) for row in rows.values())
    with opt.result.open("x") as f:
        json.dump({"total_ticks": sum(row["observed"]["ticks"] for row in rows.values()), "checks": count, "passed": count-len(failures), "failures": failures, "cases": rows}, f, indent=2)
        f.write("\n")
    print(f"{count-len(failures)}/{count} checks")
    if failures:
        print(failures)
    raise SystemExit(1 if failures else 0)


if __name__ == "__main__":
    main()
