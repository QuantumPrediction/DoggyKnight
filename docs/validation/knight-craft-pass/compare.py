"""Compare v25 and craft-pass observations made by the retained camp fixture."""
import argparse
import importlib.util
import json
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("control", type=Path)
parser.add_argument("candidate", type=Path)
parser.add_argument("output", type=Path)
args = parser.parse_args()
source = Path(__file__).parents[1] / "camp-keepsakes/tools/compare.py"
spec = importlib.util.spec_from_file_location("prior_camp_observations", source)
prior = importlib.util.module_from_spec(spec)
spec.loader.exec_module(prior)
pairs = []
for width in (360, 390):
    _, old = prior.read_batch(args.control, width)
    _, new = prior.read_batch(args.candidate, width)
    assert old.keys() == new.keys()
    for key, x in old.items():
        y = new[key]
        pairs.append({"viewport": width, "case": key,
                      "changed_formal_fields": [k for k in prior.FORMAL if x.get(k) != y.get(k)],
                      "score_before": x["score"], "score_after": y["score"],
                      "grade_before": x["grade"], "grade_after": y["grade"],
                      "rewards_identical": x["reward"] == y["reward"],
                      "bank_identical": x["result_bank"] == y["result_bank"],
                      "return_accepted_before": x["accepted"], "return_accepted_after": y["accepted"],
                      "focus_after": y["restored_focus"],
                      "result_overflows": prior.overrun(y["controls"], y["panel"])})
report = {"mode": "headless; no rendered frames", "formal_fields": list(prior.FORMAL),
          "pairs": len(pairs), "identical_formal_outcomes": sum(not p["changed_formal_fields"] for p in pairs),
          "accepted_returns": sum(p["return_accepted_after"] for p in pairs),
          "result_overflows": sum(bool(p["result_overflows"]) for p in pairs), "cases": pairs}
args.output.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n")
assert len(pairs) == 30 and report["identical_formal_outcomes"] == 30
assert report["accepted_returns"] == 30 and report["result_overflows"] == 0
print("30/30 identical formal outcomes; 30/30 returns; zero result-control overflows")
