"""Join by event identity. Keep the baseline and the alternate rankings separate."""
import csv
import gzip
import json
import sys
from collections import Counter
from pathlib import Path


def read(path):
    with path.open(newline="") as stream:
        return list(csv.DictReader(stream))


def ordered(rows):
    ids = [int(row["event"]) for row in rows]
    assert ids == sorted(set(ids))
    return {int(row["event"]): row for row in rows}


def check_scores(trace):
    scores = {}
    for item in trace["candidates"]:
        value = item["base_desire"]
        for term in item["modifiers"]:
            assert value == term["input"]
            value = (value * term["bps"] + 5000) // 10000
            assert value == term["output"]
        value += item["continuation_component"]
        assert value == item["final_score"]
        scores[item["action_key"]] = value
    tied = sorted(k for k in scores if scores[k] == max(scores.values()))
    tie = trace["tie_break"]
    assert bool(tie) == (len(tied) > 1)
    if tie:
        assert tie["action_keys"] == tied
        assert tie["selected_index"] == tie["draw"] % len(tied)
    assert trace["selected_action"] == tied[tie.get("selected_index", 0)]
    return scores


def compare(out, route, drivers):
    base = ordered(read(out / (route + "-legacy.csv")))
    service = ordered(read(out / (route + "-visits.csv")))
    assert set(service) <= set(base)
    counts = Counter(len(r["offers_without_idle"].split("|")) if r["offers_without_idle"]
                     else 0 for r in base.values())
    assert [counts[i] for i in range(3)] == (
        [1404, 4060, 0] if route == "quiet" else [1396, 4113, 1])
    if route == "rain":
        assert base[751]["selected"] == "socialize" and 751 not in service
    else:
        assert all(i not in service for i in (46, 110, 219))
    for event, row in service.items():
        original = base[event]
        assert row["worker"] == original["worker"] and row["tick"] == original["tick"]
        assert original["offers_without_idle"] == original["selected"] == row["service"]
        assert bool(row["excluded"]) == (row["partner"] == "0")
    path = out / (route + "-pairs.jsonl")
    pairs = [json.loads(line) for line in path.read_text().splitlines()]
    assert [r["event"] for r in pairs] == [e for e, r in service.items() if not r["excluded"]]
    by_worker = {(r["tick"], r["worker"]): r for r in pairs}
    assert len(by_worker) == len(pairs)
    choices, sides, bases = Counter(), Counter(), Counter()
    for r in pairs:
        peer = by_worker[r["tick"], r["partner"]]
        assert (peer["partner"], peer["home"], peer["place"]) == (r["worker"], r["home"], r["place"])
        assert r["existing_visits"] < r["place"] <= 3
        original, alt = r["original"], r["proposal"]
        before, after = check_scores(original), check_scores(alt)
        assert all(after[k] == v for k, v in before.items())
        assert after.keys() - before.keys() == {"socialize"}
        inp = alt["input"]
        assert inp["context"]["social_partner_id"] == r["partner"]
        inp["context"]["social_partner_id"] = 0
        assert original["input"] == inp
        changed = alt["selected_action"] == "socialize"
        assert changed == (alt["selected_action"] != original["selected_action"])
        assert r["mutual"] == (changed and peer["proposal"]["selected_action"] == "socialize")
        choices["changed"] += changed
        choices["ties"] += bool(alt["tie_break"])
        choices["mutual"] += r["mutual"]
        action = original["selected_action"]
        sides[action, changed] += 1
        raw = {row["action_key"]: row["base_desire"] for row in alt["candidates"]}
        diff = raw["socialize"] - raw[action]
        bases[action, (diff > 0) - (diff < 0)] += 1
    for action in ("eat", "rest"):
        drivers.writerow([route, action, sides[action, True] + sides[action, False],
                          bases[action, 1], bases[action, 0], bases[action, -1], sides[action, True]])
    print(route, "excluded", dict(Counter(r["excluded"] for r in service.values() if r["excluded"])))
    print(route, "service -> talk", dict(sides))
    # Stable gzip bytes, independent of directory and clock.
    path.with_suffix(".jsonl.gz").write_bytes(gzip.compress(path.read_bytes(), mtime=0))
    path.unlink()
    return [route, len(base), counts[0], counts[1], counts[2], len(service), len(pairs),
            counts[2] + len(pairs), choices["ties"], choices["changed"],
            choices["mutual"] // 2, choices["changed"] - choices["mutual"]]


def main(out):
    assert __debug__
    with (out / "comparison.csv").open("w", newline="") as summary, (out / "drivers.csv").open("w", newline="") as factors:
        drivers = csv.writer(factors, lineterminator="\n")
        drivers.writerow(["route", "service", "paired", "social_base_higher", "equal_base",
                          "social_base_lower", "prefer_visit_after_modifiers_and_ties"])
        writer = csv.writer(summary, lineterminator="\n")
        writer.writerow(["route", "decisions", "zero", "single", "multiple", "meal_or_rest_reviewed",
                         "new_two_offer_decisions", "total_multiple_in_preview", "new_ties",
                         "prefer_visit", "mutual_pairs", "one_sided"])
        for route in ("quiet", "rain"):
            writer.writerow(compare(out, route, drivers))
    print("COMPARISON_OK")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
