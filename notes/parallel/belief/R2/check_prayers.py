"""R2 paper examples, no engine. Check fixed evidence and R1 arithmetic with Python 3.10+."""
import argparse
import hashlib
import json
import sys
from dataclasses import dataclass, replace
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
OUT = HERE / "evidence" / "results.md"
BLOBS = {
    "notes/1e-2/audit-evidence/candidate/d1-port/drought_boundaries.log": "962a7ba4097671dcd7c23bab63b54bf04621f395",
    "game/tests/drought_boundaries.gd": "6e0f86bb14731693fcb71e16f807c4d711adc8ce",
    "game/simulation/environment/power_targets.gd": "729f6731aad72f5df93745dc0f7cd23fd2728a5a",
    "game/simulation/humans/local_sight.gd": "7ea3ed52e14735a864556cad2407a0a190b86a1e",
    "game/simulation/humans/local_readings.gd": "a2a7ab5986c71d5bcf2c72cd16f43e1a45347468",
}
HOME_SHA = "c6b5fac2f6244de9f786d2651a8c64f264b23a4f"
STAGES = [["footprint", 0, 0], ["frame", 2, 1], ["walls", 4, 2],
          ["roof", 6, 3], ["occupied", 6, 4]]

sys.dont_write_bytecode = True
sys.path.insert(0, str(HERE.parent / "R1"))
import balance as r1


def blob(path, sha):
    b = path.read_bytes().replace(b"\r\n", b"\n")
    assert hashlib.sha1(b"blob %d\0" % len(b) + b).hexdigest() == sha, path
    return b.decode()


def reference_checks(home):
    r1.inputs()
    files = {Path(p).name: blob(ROOT / p, sha) for p, sha in BLOBS.items()}
    log = files["drought_boundaries.log"]
    assert "water=263 cells=[[1, 1150, 5950], [2, 1360, 6160], [3, 1570, 6370]]" in log
    assert "RAIN t=34 supply=[1, 0, 0, 1]" in log and "failures=0" in log
    assert "delivery precedes same tick command" in files["drought_boundaries.gd"]
    # Independent, conditional physical arithmetic, not a simulation of the village.
    start = [4800 + x * 210 - 140 for x in (-1, 0, 1)]
    assert [w - 20 * 100 + 5200 for w in start] == [7650, 7860, 8070]
    assert [w - 33 * 100 + 4800 for w in start] == [5950, 6160, 6370]
    assert next(t for t in range(1, 67) if start[0] - 100*t < 1400) + 6 == 37
    assert [max(0, 1800 - 2000), min(10000, 7400 + 2000)] == [0, 9400]
    assert r1.run("Mixed", "zero", {}, opening=0)["first"] == [90, 180]
    if home:
        f = json.loads(blob(home, HOME_SHA))
        assert f["fixture"] == "eod.first-home.v1" and f["home"]["stages"] == STAGES
        assert (f["household"]["id"], f["household"]["shelter_shortfall"]) == (101, 1)
        assert (f["home"]["id"], f["home"]["added_shelter"], f["carry_limit"]) == (501, 1, 2)
        assert [(x["id"], x["yield_timber"]) for x in f["trees"]] == [(301, 3), (302, 3), (303, 3)]
        assert f["trees"][2]["control"] and f["loose_timber"] == 0
    assert 3 + 3 == 4 + 2 == STAGES[-1][1]
    assert STAGES[-1][2] == 4


@dataclass(frozen=True)
class Row:
    key: str
    episode: str
    ask: int
    expiry: int
    met: int | None
    outcome: str
    # A verified enabling chain is an input, never inferred from nearby times.
    cause: str = ""
    power: str = ""
    cast: int | None = None
    statement: str = "silent"
    thanks: int | None = None
    relief_id: str = ""  # Canonical physical outcome, separate from the display text.
    speaker: str = ""
    # Direct evidence pairs supplied by the fixture, not exposed to another observer.
    witnessed: tuple = ()
    unknown: bool = False

    def result(self):
        if self.met is None or self.met >= self.expiry:
            return "unmet at expiry"
        assert self.met >= self.ask
        if self.unknown:
            return "cause unknown"
        if self.cause:
            assert self.power and self.ask < self.cast <= self.met
            return "assisted"
        return "independent"

    def due(self):
        if (self.result() == "assisted" and self.statement == "direct thanks"
                and self.speaker and self.relief_id
                and (self.speaker, self.cause) in self.witnessed
                and (self.speaker, self.relief_id) in self.witnessed
                and self.thanks is not None and self.met <= self.thanks <= self.met + 24):
            return self.thanks + 1
        return None


# Branches are alternatives, not nine sequential events in a single world.
def evidence(person, action, relief):
    return dict(speaker=person, relief_id=relief, witnessed=((person, action), (person, relief)))


C = Row("C1", "ridge", 18, 37, 20, "row lifts", "rain20", "rain", 20, "direct thanks", 21,
        **evidence("Fern", "rain20", "wet-row20"))
I = Row("I1", "Dara", 3, 63, 10, "steadier", "heal10", "heal", 10, "unsure",
        **evidence("Dara", "heal10", "steady10"))
H = Row("H1", "home101", 240, 336, 288, "place assigned", "move252", "move", 252, "direct thanks", 289,
        **evidence("Sela", "move252", "occupied288"))
CASES = (
    C,
    Row("C2", "ridge", 18, 37, None, "row still dry"),
    Row("C3", "ridge", 18, 37, 34, "delivered water", statement="credits carrier"),
    I,
    Row("I2", "Dara", 3, 63, None, "urgency persists"),
    Row("I3", "Dara", 3, 63, 36, "ordinary care", statement="direct thanks", thanks=37,
        **evidence("Dara", "care36", "steady36")),
    H,
    Row("H2", "home101", 240, 336, None, "load blocked"),
    Row("H3", "home101", 240, 336, 312, "detour then occupancy", statement="credits crew"),
)


def awards(rows):
    # Labels stand for canonical IDs in one test history. Start with room for credit.
    consumed, history, last, receipts = set(), {}, -1000, []
    for row in sorted((x for x in rows if x.due()), key=lambda x: (x.due(), x.ask, x.key)):
        keys = {("episode", row.episode), ("outcome", row.relief_id), ("cast", row.cause)}
        if consumed & keys:
            continue
        consumed.update(keys)  # A suppressed opportunity also consumes its keys.
        amount = r1.bonus(row.power, row.due(), history, last)
        if amount:
            last = row.due()
        receipts.append((row.key, row.due(), amount))
    return receipts


def admissible(alerts):
    # Test rows are (tick, kind, onset ID) for one fixed need and target.
    seen, asks, active = set(), [], None
    for tick, kind, origin in alerts:
        if kind == "clear" and origin == active:
            active = None
        elif kind == "independent onset" and origin not in seen:
            seen.add(origin)
            if active is None:
                active = origin
                if not asks or tick - asks[-1] >= 180:
                    asks.append(tick)
    return asks


def controls():
    assert [r.result() for r in CASES] == ["assisted", "unmet at expiry", "independent"] * 3
    assert [sum(x[2] for x in awards([r])) for r in CASES] == [90, 0, 0, 0, 0, 0, 90, 0, 0]
    yield "Three needs × three branches", "Only C1 and H1 qualify in separate fresh histories."
    earlier = replace(CASES[2], power="rain", cast=34, statement="direct thanks", thanks=35,
                      **evidence("Fern", "rain34", "water34"))
    assert earlier.result() == "independent" and not awards([earlier])
    assert r1.COST[earlier.power] == 2
    unproven = replace(H, cause="", unknown=True)
    assert unproven.result() == "cause unknown" and not awards([unproven])
    yield "Carrier delivers before same-tick Rain", "Two units spent on Rain. No gratitude credit for the row."
    assert not awards([replace(H, met=None), replace(H, met=336, thanks=337)])
    assert replace(H, met=335, thanks=336).result() == "assisted"
    assert not awards([replace(I, met=None, statement="direct thanks", thanks=11)])
    yield "Partial, late or unproven relief", "No credit for a stone alone, occupancy at expiry or an unknown cause."
    assert not awards([replace(C, statement=x) for x in ("hearsay", "private belief", "unsure")])
    assert not awards([replace(C, thanks=19), replace(C, thanks=45)])
    assert not awards([replace(C, witnessed=()), replace(H, witnessed=())])
    assert awards([replace(C, thanks=44)]) == [("C1", 45, 90)]
    yield "Attribution and timing", "Public direct thanks through relief +24 qualifies. Private belief or hearsay does not."
    assert not awards([replace(C, speaker="Holly"), replace(C, witnessed=C.witnessed[:1])])
    assert not awards([replace(H, witnessed=(("Sela", "move252"), ("202", "occupied288")))])
    yield "Someone else's evidence", "Two partial accounts cannot be combined into one direct witness."
    for name in ("episode", "relief_id", "cause"):
        alias = replace(H, **{name: getattr(C, name)})
        alias = replace(alias, **evidence("Sela", alias.cause, alias.relief_id))
        assert awards([alias]) and awards([alias, C, C]) == awards([C]) == awards([C, alias])
    yield "Duplicate, shared outcome or shared cast", "One receipt even with reversed input and different request labels."
    variants = [replace(C, key=str(i), episode=f"e{i}", cause=f"r{i}",
                        **evidence("Fern", f"r{i}", f"o{i}"),
                        ask=t-2, cast=t, met=t, expiry=t+17, thanks=t+1)
                for i, t in enumerate((20, 80, 140, 440))]
    assert [x[2] for x in awards(variants)] == [90, 45, 0, 90]
    lock = replace(I, statement="direct thanks", thanks=11)
    assert [x[2] for x in awards([C, lock, C])] == [90, 0]
    yield "R1 repeat and global limits", "Same power gives 90, 45, 0 and 90 after a 300-tick gap. A second power inside 60 gives zero."
    flood = [(18, "independent onset", 1)] + [
        (t, ("report", "expired", "thanks", "retry")[t % 4], t) for t in range(19, 3619)]
    assert admissible(flood + [(3619, "independent onset", 2)]) == [18]
    assert admissible(flood + [(3620, "clear", 1), (3621, "independent onset", 1),
                               (3622, "independent onset", 2)]) == [18, 3622]
    prefix = [(1, "independent onset", 1), (10, "clear", 1)]
    assert admissible(prefix + [(180, "independent onset", 2)]) == [1]
    assert admissible(prefix + [(181, "independent onset", 2), (200, "clear", 1),
                                (400, "independent onset", 3)]) == [1, 181]
    yield "3,600 feedback events", "One request until a real clearance and fresh onset. Retries and expired timers cannot rearm it."
    # A tiny example of the information boundary, not Godot perception or scoring.
    def observer_input(cue, owner, memory):
        if owner != memory[0]:
            return None
        return (cue["sight"], cue["place"], cue["wet"], cue["lifting"], memory[1])
    cue = dict(sight="shower", place="West Ridge", wet=True, lifting=True, cause="player")
    own = ("Fern", "wilting")
    mine = observer_input(cue, "Fern", own)
    for private in ("cloud", "keeper"):
        assert observer_input(cue, "Fern", ("Holly", private)) is None
    assert mine == observer_input(dict(cue, cause="cloud"), "Fern", own)
    assert mine == ("shower", "West Ridge", True, True, "wilting")
    yield "Hidden cause and another person's belief changed", "Fern receives the same allowed cue and her own memory in both examples."


def report(home):
    reference_checks(home)
    rows = list(controls())
    lines = ["# R2 · Prayer checks", "", "[Worked stories](../README.md) · [Standalone calculation](../check_prayers.py)", "",
             "Synthetic alternatives. Times are simulation ticks. Each starts with room for a credit, "
             "a fresh repetition history and no lockout. Points are provisional gratitude only, "
             "separate from the cost and base recovery. 360 points make one reserve unit.", "",
             "| Case | Asked | Relief or expiry | Example result | Cause class | Stated reading | Cost | Points |",
             "|---|---:|---:|---|---|---|---:|---:|"]
    for r in CASES:
        receipt = awards([r])
        paid = f"{receipt[0][2]} at {receipt[0][1]}" if receipt else "0"
        lines.append(f"| {r.key} | {r.ask} | {r.met or r.expiry} | {r.outcome} | {r.result()} | "
                     f"{r.statement} | {r1.COST.get(r.power, 0)} | {paid} |")
    lines += ["", "## Boundary checks", "", "| Challenge | Expected and observed |", "|---|---|"]
    lines.extend(f"| {k} | {v} |" for k, v in rows)
    lines += ["", "The archived Drought log records water event 263 for three beds, and one delivery "
              "when Rain occurs at tick 34. Only the inherited water facts are historical. "
              "Actors' proposed prayers, causal links and readings are supplied examples. "
              "These checks cannot establish NPC behavior, save continuity or player comprehension."]
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--home", type=Path, help="also verify first-home.json from the pinned roadmap")
    parser.add_argument("--write", action="store_true", help="regenerate results in the R2 directory")
    args = parser.parse_args()
    result = report(args.home)
    if args.write:
        OUT.parent.mkdir(exist_ok=True)
        OUT.write_bytes(result.encode())
    elif OUT.read_text(encoding="utf-8") != result:
        raise SystemExit("Unexpected evidence difference")
    print("PASS", len(CASES), "branches,", len(list(controls())), "control groups,",
          "pinned home" if args.home else "home excerpt", hashlib.sha256(result.encode()).hexdigest())
