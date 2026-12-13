"""Offline DK1 reader. One unassisted player per slip, no remote services."""
import argparse
import base64
import binascii
import hashlib
import hmac
import json
import re
import statistics
import zlib
from collections import Counter
from pathlib import Path

ACTIONS = ("guard", "dash", "ultimate")
TRACKED = ("1-1", "1-3", "1-6")
MAX_BYTES = 512 * 1024


def number(n):
    return type(n) in (int, float) and 0 <= n < 10**10


def decode(line):
    match = re.fullmatch(r"DK1:([A-Za-z0-9+/=]+)\.([a-f0-9]{12})", line)
    if not match:
        raise ValueError("格式或校驗碼有誤")
    body, checksum = match.groups()
    if len(body) > MAX_BYTES or not hmac.compare_digest(hashlib.sha256(body.encode()).hexdigest()[:12], checksum):
        raise ValueError("格式或校驗碼有誤")
    data = base64.b64decode(body, validate=True)
    stream = zlib.decompressobj()
    payload = stream.decompress(data, MAX_BYTES)
    if not stream.eof or stream.unused_data:
        raise ValueError("壓縮內容不完整")
    r = json.loads(payload)
    if (r["vote"] not in ("yes", "maybe", "no") or not number(r["control_ms"])
            or r["screen"] not in ("failure", "pause", "results")
            or not r["rooms"] or not r["v"] or not r["platform"]
            or len(r["viewport"]) != 2 or not all(number(v) and v > 0 for v in r["viewport"])):
        raise ValueError("回條資料不完整")
    seen = Counter()
    for a in r["rooms"]:
        stage = a["stage"]
        seen[stage] += 1
        if (not re.fullmatch(r"[1-6]-[1-6]", stage) or a["attempt"] != seen[stage]
                or a["result"] not in ("playing", "failed", "completed")
                or any(not number(a[f]) for f in ("seconds", "cards", "card_ms", "downs"))
                or set(a["actions"]) != (set(ACTIONS) if stage in TRACKED else set())):
            raise ValueError("關卡資料有誤")
        for counts in a["actions"].values():
            if len(counts) != 2 or not all(number(v) for v in counts) or counts[1] > counts[0]:
                raise ValueError("動作資料有誤")
    if max(seen) != r["furthest"]:
        raise ValueError("關卡進度有誤")
    return r


def read(text):
    valid, invalid, seen = [], [], set()
    for i, line in enumerate(text.splitlines(), 1):
        if "DK1:" not in line:
            continue
        token = line[line.index("DK1:"):].strip()
        try:
            r = decode(token)
            if token in seen:
                raise ValueError("重複回條")
            seen.add(token)
            valid.append(r)
        except (ValueError, KeyError, TypeError, zlib.error, binascii.Error, RecursionError) as error:
            invalid.append((i, str(error)[:60]))
    return valid, invalid


def table(receipts, invalid):
    n = len(receipts)
    clear, lost, answers = Counter(), Counter(), Counter()
    skills = {k: Counter() for k in TRACKED}
    for r in receipts:
        answers[r["vote"]] += 1
        cleared = {a["stage"] for a in r["rooms"] if a["result"] == "completed"}
        clear.update(cleared)
        # A player who stops on the result page drops out after this room.
        if "1-6" not in cleared:
            lost[r["furthest"]] += 1
        for a in r["rooms"]:
            for name, (attempts, successes) in a["actions"].items():
                skills[a["stage"]][name] += attempts
                skills[a["stage"]][name + "_ok"] += successes
    t = statistics.median([r["control_ms"] for r in receipts]) / 1000 if n else None
    rows = [("有效回條", str(n)), ("首次操控中位秒數", f"{t:.2f}" if n else "無資料")]
    for stage in TRACKED:
        rows.append((stage + " 自行通關", f"{clear[stage]}/{n}"))
        for key, label in zip(ACTIONS, ("召盾", "閃避", "必殺")):
            rows.append((stage + " " + label + " 嘗試／成功", f"{skills[stage][key]} / {skills[stage][key + '_ok']}"))
    for k in range(1, 7):
        stage = f"1-{k}"
        rows.append((stage + " 停玩人數", str(lost[stage])))
    for vote, name in zip(("yes", "maybe", "no"), ("會", "可能", "不會")):
        rows.append(("明天再玩 · " + name, str(answers[vote])))
    checks = [n >= 6, clear["1-1"] >= .75*n, clear["1-3"] >= .6*n,
              t is not None and t <= 30, answers["yes"] >= .5*n]
    rows.append(("G1", "方向達標" if all(checks) else "未達標，先修核心"))
    output = ["| 指標 | 結果 |", "|---|---:|"] + [f"| {k} | {v} |" for k,v in rows]
    output.append(f"無效回條 {len(invalid)}")
    output.extend(f"第 {i} 行 · {reason}" for i,reason in invalid)
    return "\n".join(output)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("slips", type=Path)
    args = parser.parse_args()
    print(table(*read(args.slips.read_text(encoding="utf-8-sig"))))
