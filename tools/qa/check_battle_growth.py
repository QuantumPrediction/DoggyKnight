"""Verify a continuous campaign and all six opening routes using isolated saves."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

GODOT = os.environ.get("GODOT", "godot")
ROOT = Path(__file__).resolve().parents[2]
ERRORS = ("ERROR:", "leaked at exit", "still in use at exit", "Audio playback still referenced")
COMMON = ("--speed=1", "--policy=escape", "--guard=reactive", "--seed=7")


def run(output, name, profile, *args):
    result = subprocess.run([GODOT, "--headless", "--fixed-fps", "60", "--resolution", "360x640",
                             "--path", ".", *args], cwd=ROOT, env=dict(os.environ, XDG_DATA_HOME=profile),
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=680)
    (output / f"{name}.log").write_text(result.stdout, encoding="utf-8")
    if result.returncode or any(message in result.stdout for message in ERRORS):
        raise RuntimeError(f"{name} exited {result.returncode}\n{result.stdout[-1800:]}")
    return result.stdout


def campaign(output):
    journal = output / "campaign.jsonl"
    with tempfile.TemporaryDirectory() as profile:
        run(output, "campaign", profile, "res://tests/integration/six_episode_campaign.tscn", "--",
            *COMMON, "--class=knight", "--route=0", "--verify-epilogue", f"--report={journal}")
        log = run(output, "reopen", profile, "--script", "res://tests/integration/check_six_episode_save.gd")
    reopened = json.loads(next(line.split(" ", 1)[1] for line in log.splitlines() if line.startswith("SAVED_CAMPAIGN ")))
    rows = [json.loads(line) for line in journal.read_text().splitlines()]
    end = rows[-1]
    if not end.get("complete") or not reopened["passed"] or end["save"]["sha256"] != reopened["before_sha256"]:
        raise RuntimeError("Campaign completion and save readback do not match")
    upgrades = [row for row in rows if row["type"] == "upgrade"]
    evolutions = [row for row in rows if row["type"] == "evolution"]
    supplies = [row for row in rows if row["type"] == "supply"]
    attempts = [row for row in rows if row["type"] == "attempt"]
    cleared = [row["id"] for row in attempts if row["won"]]
    expected = [f"{chapter}-{level}" for chapter in range(1, 7) for level in range(1, 7)]
    if cleared != expected or end["chapter_boss_wins"] != 6:
        raise RuntimeError("A room or chapter boss was missed")
    if any(row["route"] != "bulwark" for row in attempts if row["id"] != "1-1"):
        raise RuntimeError("The chosen route was lost after the opening lesson")
    if any(row["type"] in ("event_offered", "event_chosen") for row in rows):
        raise RuntimeError("An encounter opened a blocking choice")
    if not supplies or any(row["paused"] for row in supplies):
        raise RuntimeError("Missing supplies or paused while applying supplies")
    if not upgrades or not evolutions or any(row["paused"] or row["event"] for row in upgrades):
        raise RuntimeError("Missing upgrades/evolutions or paused while growing")
    print("CAMPAIGN_OK", end["rooms_won"], end["chapter_boss_wins"], "grants", len(upgrades),
          "supplies", len(supplies), "evolutions", len(evolutions), "pauses", 0,
          "route", attempts[-1]["route"], "downs", end["downs"], flush=True)


def routes(output):
    selected = set()
    expected = {"knight": ("bulwark", "vanguard"), "mage": ("spellweaver", "mistwalker"),
                "archer": ("marksman", "outrider")}
    for hero in expected:
        for option in (0, 1):
            name = f"{hero}-{option}"
            path = output / f"{name}.json"
            with tempfile.TemporaryDirectory() as profile:
                run(output, name, profile, "res://tests/integration/playthrough_bot.tscn", "--",
                    *COMMON, "--stop-after-chapter", "--gear=none", "--max-downs=5", "--chapter=1",
                    f"--class={hero}", f"--route={option}", f"--report={path}")
            data = json.loads(path.read_text())
            wins = [row for row in data["attempts"] if row["victory"]]
            route = wins[-1]["route"]
            if (not data["finished"] or route != expected[hero][option] or route in selected or data["hero"] != hero
                    or [row["level_id"] for row in wins] != [f"1-{i}" for i in range(1, 7)]
                    or any(row["route"] != route for row in wins[1:])):
                raise RuntimeError(f"{name} failed route continuity: {route}")
            selected.add(route)
            print("ROUTE_OK", name, route, "wins", len(wins), "downs", data["downs"], flush=True)


if __name__ == "__main__":
    folder = Path(sys.argv[1]).resolve()
    folder.mkdir(parents=True, exist_ok=False)
    routes(folder)
    campaign(folder)
