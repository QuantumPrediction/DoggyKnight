"""Create the chapter-one and endgame comparison from unmodified playthrough reports."""
import argparse
import json
from pathlib import Path
from statistics import median

HEROES = ("golden_knight", "moon_sage", "forest_ranger", "shield_warden",
          "storm_weaver", "dawn_knight", "lancelot_shiba", "tristan_corgi")
ROUTES = {"knight": ("bulwark", "vanguard"), "mage": ("spellweaver", "mistwalker"),
          "archer": ("marksman", "outrider")}


def measured(path, hero, chapter, seed, route=None, gear="none"):
    data = json.loads(path.read_text())
    assert (data["chapter"], data["seed"], data["equipment_preset"]) == (chapter, seed, gear)
    attempts = data["attempts"]
    assert attempts and all(a["combat_hero"] == hero and a["chapter"] == chapter for a in attempts)
    if route is not None:
        assert data["route_choice"] == route
        assert data["route"] == ROUTES[data["hero"]][route]
    else:
        equipment = data["starting_equipment"]
        gear_key = hero if hero in ("shield_warden", "storm_weaver", "dawn_knight") else data["hero"]
        equipped = equipment["loadouts"][gear_key]
        assert len(equipped) == (2 if gear == "common5" else 4)
        assert all(equipment["owned"][item] == (5 if gear == "common5" else 1)
                   for item in equipped.values())
    won = [a for a in attempts if a["victory"]]
    if data["finished"]:
        assert [a["level_id"] for a in won] == [f"{chapter}-{i}" for i in range(1, 7)]
    return {"hero": hero, "chapter": chapter, "seed": seed, "route": data["route"], "gear": gear,
            "outcome": data["outcome"], "wins": len(won), "attempts": len(attempts), "downs": data["downs"],
            "last_room": attempts[-1]["level_id"], "damage_taken": sum(a["damage_taken"] for a in attempts),
            "fight_seconds": round(sum(a["time_sec"] for a in attempts), 1),
            "coins_awarded": sum(a["equipment_reward"].get("coins", 0) for a in won),
            "shards_awarded": sum(a["journey_reward"].get("shards", 0) for a in won),
            "final_tricks": attempts[-1]["build_tricks"]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("work", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    rows = []
    for hero in HEROES:
        for choice in (0, 1):
            for seed in (7, 19):
                name = f"{hero}-{choice}-{seed}"
                rows.append(measured(args.work / "matrix" / name / "report.json", hero, 1, seed, choice))
        for gear in ("common5", "epic1"):
            rows.append(measured(args.work / "late" / f"{hero}-{gear}" / "report.json", hero, 6, 7, gear=gear))
    # Report time outliers against successful peers. Failed or truncated attempts stay in the data.
    slow = []
    for r in rows:
        peers = [x["fight_seconds"] for x in rows if x["outcome"] == "chapter_complete"
                 and (x["chapter"], x["seed"], x["gear"]) == (r["chapter"], r["seed"], r["gear"])]
        if peers and r["outcome"] == "chapter_complete" and r["fight_seconds"] > 2 * median(peers):
            slow.append([r["hero"], r["chapter"], r["seed"], r["gear"], r["fight_seconds"]])
    summary = {"runs": len(rows), "complete": sum(r["outcome"] == "chapter_complete" for r in rows),
               "wins": sum(r["wins"] for r in rows), "attempts": sum(r["attempts"] for r in rows),
               "downs": sum(r["downs"] for r in rows), "over_twice_group_median_seconds": slow, "rows": rows}
    args.output.write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n")


if __name__ == "__main__":
    main()
