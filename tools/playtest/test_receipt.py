"""Compare the receipt captured by receipt_bot.tscn to the original in-memory fields."""
from pathlib import Path
import json
import sys
from aggregate import read, table

folder = Path(sys.argv[1])
raw = (folder/"robot.txt").read_text()
original = json.loads((folder/"robot.json").read_text())
valid, bad = read(raw)
assert valid == [original] and not bad
assert original["furthest"] == "1-3" and original["rooms"][-1]["result"] == "completed"
n = raw.index("DK1:") + 10
damaged = raw[:n] + ("A" if raw[n] != "A" else "B") + raw[n+1:]
valid, bad = read(raw + "\n" + damaged + "\n" + raw)
assert valid == [original] and len(bad) == 2 and "校驗" in bad[0][1] and "重複" in bad[1][1]
assert "未達標" in table(valid, bad)
assert "方向達標" in table([dict(original, vote=v) for v in (["yes","no"] * 3)], [])
print("DK1 robot: all fields, one-character corruption, duplicate, and G1 gates passed")
