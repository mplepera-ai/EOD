"""R1 desk calculator. Run with Python 3.10+ from a checkout. No engine or saves."""
import argparse
import hashlib
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
OUTPUT = HERE / "evidence" / "results.md"
INPUTS = {
    "game/preview/village_life.gd": "b5212fcf57fa12a246c492eb4ddad6fdff504b13",
    "game/simulation/environment/dry_spell.gd": "1988861cdeb1f41fa5107eaa1d584bd4d800f7c0",
    "game/simulation/humans/human_config.gd": "1903c4e629098bb03d34f7e6b74e9132dbe3d40c",
    "game/simulation/humans/sacred_focus.gd": "c437fb3868e9fcf123fe4971a31527aca6a2368a",
    "game/simulation/humans/settlement_routine.gd": "4277c33e9a59968daefc5daba2cc070959d7715b",
    "game/tests/sacred_focus.gd": "aa08f05b0b262a7dc125507c16a961d27b3fe121",
    "game/app/gameplay/simulation_runner.gd": "64b48e19b5816ada7b7eaa9452953dd63707613d",
    "notes/1e-2/routes.gd": "37b6da9e9b50d8d43ef08646da8ed4eddc98b099",
    "notes/1e-2/audit-evidence/logs/rain-plain-1x.log": "df2dcf04504180b9221a9b9d6998b2d77bf9b14d",
    "notes/1e-2/audit-evidence/logs/rain-plain-Fast.log": "96c1fa73da3d35979af3ed62a52f0950e17d285f",
    "notes/1e-2/audit-evidence/logs/silence-plain-1x.log": "c4a7f643d8c0781854af4ab2636e9628ed8d0a78",
    "notes/1e-2/audit-evidence/logs/silence-plain-Fast.log": "d26339d42e7faec1ed3587c7c9ef92440a90c49f",
}
COST = dict(rain=2, growth=1, heal=2, move=1, sign=1)
UNIT, CAP = 360, 5
MODELS = ("Current", "Passive", "Prayer", "Mixed")
VILLAGES = ("support", "zero", "no site", "skeptical", "ruin")
PACES = {"quiet": 0, "sparse": 180, "frequent": 30}
MARKS = (600, 1800, 3600)
AUDIT = {20: "rain", 90: "rain", 210: "rain", 330: "sign", 450: "sign", 570: "sign"}


def inputs():
    """Authenticate the source excerpts and archived readings, allowing CRLF checkouts."""
    files = {}
    for path, sha in INPUTS.items():
        raw = (ROOT / path).read_bytes().replace(b"\r\n", b"\n")
        assert hashlib.sha1(b"blob %d\0" % len(raw) + raw).hexdigest() == sha, path
        key = path if path.startswith("game/tests/") else Path(path).name
        assert key not in files
        files[key] = raw.decode()
    assert 'awaken("village")' in files["village_life.gd"]
    assert "CADENCE: int = 12" in files["human_config.gd"]
    assert "const POWER_RESERVE := 5" in files["dry_spell.gd"]
    for power, cost in COST.items():
        assert f'"{power}":{cost}' in files["dry_spell.gd"]
    assert "const LIMIT := 3" in files["sacred_focus.gd"]
    return files


def support(village, tick):
    # Exogenous counts and distinct voluntary episodes. No villager model.
    assert village in VILLAGES or village == "west"
    if village == "zero" or (village == "west" and tick < 24):
        return 0, 0, None
    if village == "skeptical":
        return 1, 0, None
    if village == "no site":
        return 2, 1, 1 if tick % 240 == 0 else None
    stops = village == "ruin" and tick >= 300
    actor = 1 + (tick // 60 - 1) % 3 if not stops and tick % 60 == 0 else None
    return 6, 4, actor


def bonus(kind, tick, history, last):
    # Input is already one distinct, credited, helpful outcome, never merely a cast.
    recent = [t for t in history.get(kind, []) if tick - t < 300]
    history[kind] = (recent + [tick])[-2:]
    return (90, 45, 0)[len(recent)] if tick - last >= 60 else 0


def base_income(model, points, floor):
    # The accelerated portion fills only the gap to two. Saving cannot lose progress.
    gap = max(0, 2 * UNIT - points)
    if model == "Passive":
        return 3
    if model == "Prayer":
        return min(2, gap)
    if model == "Mixed":
        return max(1, min(floor, gap))
    raise ValueError(model)


def run(model, village, commands, end=3600, opening=5, earned=0, floor=4,
        help_after_cast=False, marks=MARKS):
    points = opening * UNIT
    waste = blocked = minted = spent = answers = successes = rains = 0
    zero_since = None if opening else 0
    longest = 0
    first = [None, None]
    depleted = zero_since
    pending = None
    active, history, snapshots = {}, {}, {}
    if 0 in marks:
        snapshots[0] = (opening, 0, 0)
    trace, awards = [], []
    last_prayer = last_bonus = -1000
    for tick in range(1, end + 1):
        r, d, actor = support(village, tick)
        income = 0 if model == "Current" else base_income(model, points, floor)
        before = points // UNIT
        if model == "Current":
            if tick % 12 == 0:
                # One carry point is 1/12 unit. Attribute overlap to lifetime first.
                income = 30 * min(4, r + 2*d)
                if earned == 3:
                    minted += income
                    blocked += income
                    income = 0
        elif model == "Prayer":
            if actor and tick - last_prayer >= 120:
                income += UNIT
                last_prayer = tick
        elif model == "Mixed":
            active = {k: t for k, t in active.items() if tick - t <= 180}
            income += 2 * min(3, d, len(active))
            if actor:
                active[actor] = tick
            if pending:
                credit = bonus(pending, tick, history, last_bonus)
                pending = None
                if credit:
                    last_bonus = tick
                income += credit
                answers += credit
        points += income
        minted += income
        waste += max(0, points - CAP * UNIT)
        points = min(points, CAP * UNIT)
        ready = points // UNIT
        if model == "Current" and ready > before:
            awards.append(tick)
            earned += 1
            if earned == 3:
                blocked += points % UNIT
                points = ready * UNIT
        if depleted is not None:
            for i in (0, 1):
                if first[i] is None and ready > i:
                    first[i] = tick - depleted
        if ready and zero_since is not None:
            longest = max(longest, tick - zero_since)
            zero_since = None
        if tick in commands:
            kind = commands[tick]
            cost = COST[kind]
            ok = ready >= cost
            if ok:
                points -= cost * UNIT
                if help_after_cast:
                    pending = kind
                spent += cost
                successes += 1
                rains += kind == "rain"
            trace.append((tick, ready, kind, ok, points // UNIT))
        if points < UNIT and zero_since is None:
            zero_since = tick
            if depleted is None:
                depleted = tick
        if tick in marks:
            snapshots[tick] = (points // UNIT, successes, rains)
        assert 0 <= points <= CAP * UNIT and 0 <= earned <= 3
    assert opening * UNIT + minted == points + spent * UNIT + waste + blocked
    if zero_since is not None:
        longest = max(longest, end - zero_since)
    return dict(marks=snapshots, first=first, depleted=depleted, longest=longest, open=zero_since is not None,
                waste=waste, blocked=blocked, spent=spent, points=points, bonus=answers,
                trace=trace, awards=awards, earned=earned, count=successes, rains=rains)


def plan(period, end=3600):
    if not period:
        return {}
    return {t: ("rain" if i % 2 == 0 else "sign")
            for i, t in enumerate(range(20, end + 1, period))}


def compare_logs(files):
    for route in ("rain", "silence"):
        logs = []
        for speed in ("1x", "Fast"):
            rows = files[f"{route}-plain-{speed}.log"].splitlines()
            readings = {int(s[1]): int(s[4]) for s in map(str.split, rows) if s and s[0] == "PROOF"}
            assert len(readings) == 14 and max(readings) == 1800
            logs.append(readings)
        assert logs[0] == logs[1]
        rain = route == "rain"
        test = run("Current", "west" if rain else "zero", {20: "rain"} if rain else {},
                   end=1800, marks=readings)
        assert {t: row[0] for t, row in test["marks"].items()} == readings
        yield route, readings


def checks():
    assert run("Current", "zero", {}, opening=0)["first"] == [None, None]
    assert run("Current", "skeptical", {}, opening=0)["first"] == [144, 288]
    assert run("Current", "support", {}, opening=0)["awards"] == [36, 72, 108]
    focus = run("Current", "west", {20: "rain", 21: "sign", 25: "sign", 29: "sign"})
    assert focus["awards"] == [48, 84, 120]
    for village, cmds in (("west", AUDIT), ("zero", dict.fromkeys(AUDIT, "sign"))):
        trace = run("Current", village, cmds)["trace"]
        assert [row[3] for row in trace] == [True]*5 + [False] and trace[4][-1] == 0
    assert run("Mixed", "zero", {}, opening=0)["first"] == [90, 180]
    assert run("Prayer", "zero", {}, opening=0)["first"] == [180, 360]
    assert run("Passive", "zero", {}, opening=0)["first"] == [120, 240]
    assert run("Mixed", "zero", {600: "rain"}, end=600)["points"] == 3 * UNIT
    history = {}
    assert [bonus("rain", t, history, -1000) for t in (1, 61, 121, 421)] == [90, 45, 0, 90]
    assert bonus("heal", 422, history, 421) == 0
    lost = run("Mixed", "ruin", {420: "rain"}, end=421)
    assert lost["points"] == 3 * UNIT + 1  # Last pre-ruin memory has expired.
    for model in MODELS:
        assert run(model, "support", {}, end=600)["points"] == CAP * UNIT
    assert run("Current", "west", AUDIT)["awards"] == [48, 84, 120]
    assert run("Current", "support", {}, end=36)["waste"] == UNIT
    assert run("Current", "support", {}, end=144, opening=0)["blocked"] == UNIT
    assert run("Prayer", "support", {60: "rain"}, end=179)["points"] == 3 * UNIT
    assert run("Mixed", "zero", {120: "sign"}, opening=0, end=120)["points"] == 120
    assert run("Mixed", "zero", {120: "rain"}, opening=0, end=120)["points"] == 480
    assert run("Mixed", "zero", plan(30))["rains"] == 2
    assert run("Mixed", "zero", plan(180))["count"] == 20
    for model in MODELS[1:]:
        values = [p + base_income(model, p, 4) for p in range(CAP * UNIT + 1)]
        assert values == sorted(values)  # Spending cannot get ahead of waiting.
    for floor in (3, 4, 6):
        for remainder in range(UNIT):
            first = (UNIT - remainder + floor - 1) // floor
            rain = (2 * UNIT - remainder + floor - 1) // floor
            assert 0 < first <= UNIT // floor and first < rain <= 2 * UNIT // floor

def units(points):
    return f"{points/UNIT:.2f}"


def report():
    files = inputs()
    checks()
    lines = ["# R1 · Reserve evidence", "",
             "Generated by [balance.py](../balance.py). [Assumptions and decision](../README.md).",
             "", "## Archived Village Life readings", "",
             "The 1× and Fast logs agree at all 14 marks per route. Each reserve reading also "
             "matches the conditional calculation. Only the readings here came from Godot.", ""]
    for route, data in compare_logs(files):
        lines.append(f"- {route.title()} · tick → reserve · " + ", ".join(f"{t} → {v}" for t, v in data.items()))
    lines += ["", "## Conditional checks of the audit times", "",
              "Both examples use current accounting. Neither identifies the historical inputs. "
              "Each cell shows the balance just before and after the request.", "",
              "| Tick | Three Rain then Signs, strong support after 20 | Only Signs, no support |",
              "|---:|---|---|"]
    west = run("Current", "west", AUDIT)
    zero = run("Current", "zero", dict.fromkeys(AUDIT, "sign"))
    for a, b in zip(west["trace"], zero["trace"]):
        pair = [f"{k.title()} {p} → {q}" + ("" if ok else " denied") for _, p, k, ok, q in (a, b)]
        lines.append(f"| {a[0]} | " + " | ".join(pair) + " |")
    lines += ["", "If the reserve is exactly empty after tick 450 with no partial credit, "
              "no further support and all historical awards spent, waiting gives the following.", "",
              "| Rule | First unit at tick | Rain at tick | Funds at 570 before spending |",
              "|---|---:|---:|---:|"]
    for model in MODELS:
        eligibility = 3 if model == "Current" else 0
        probe = run(model, "zero", {}, opening=0, earned=eligibility, marks=(120,))
        one, two = [450 + n if n else "never" for n in probe["first"]]
        lines.append(f"| {model} | {one} | {two} | {probe['marks'][120][0]} |")
    lines += ["", "## Empty reserve and no spending", "",
              "First affordable one-unit power / Rain in ticks, starting with no carry and fresh "
              "award eligibility. A dash means no inflow ever under that fixed history. "
              "With three lifetime awards used, **all current rows become — / —**.", "",
              "| History | Current | Passive | Prayer | Mixed |", "|---|---|---|---|---|"]
    for v in VILLAGES:
        cells = []
        for model in MODELS:
            wait = run(model, v, {}, opening=0)["first"]
            cells.append(" / ".join(str(n or "—") for n in wait))
            if model == "Mixed":
                assert wait[0] <= 90 and wait[1] <= 180
            assert run("Current", v, {}, opening=0, earned=3)["first"] == [None, None]
        lines.append(f"| {v} | " + " | ".join(cells) + " |")
    lines += ["", "## Synthetic demand from five units", "",
              "Cells show **reserve left / total successful casts / Rain casts** after that tick. "
              "Each run lasts 3,600 ticks. Quiet, sparse and frequent attempt 0, 20 and 120 casts "
              "respectively. Divide successes by attempts for access. No response bonuses assumed.", "",
              "After zero gives **ticks to one / ticks to Rain** from the first depletion, keeping "
              "the scheduled attempts. Read just before each tick's spending. A dash means no "
              "depletion and n.r. means the threshold was never reached within the run.", "",
              "Longest zero counts ticks to the next affordable instant, including the open tail "
              "through 3,600. A + marks a run ending empty. Full and limit are potential units "
              "discarded at the wallet and lifetime caps, respectively, rounded to two decimals. "
              "The lifetime cap takes precedence. A stopped safety floor offers no income to waste.", ""]
    for v in VILLAGES:
        lines += [f"### {v.title()}", "",
                  "| Demand | Rules | 10 min | 30 min | 60 min | After zero | Longest zero | Full | Limit |",
                  "|---|---|---|---|---|---|---:|---:|---:|"]
        for pace, period in PACES.items():
            for model in MODELS:
                trial = run(model, v, plan(period))
                if model == "Mixed":
                    assert trial["longest"] <= 90
                cells = [" / ".join(map(str, m)) for m in trial["marks"].values()]
                span = str(trial["longest"]) + ("+" if trial["open"] else "")
                recovery = " / ".join(str(n or "n.r.") for n in trial["first"]) if trial["depleted"] else "—"
                lines.append(" | ".join(["| " + pace, model, *cells, recovery, span, units(trial["waste"]),
                                         units(trial["blocked"]) + " |"]))
        lines.append("")
    lines += ["## Waiting versus spending", "",
              "From five, attempt Sign every four ticks (900 attempts) or Rain every 30 ticks "
              "(120 attempts). Each count is a separate 60-minute affordability ceiling with assumed "
              "valid targets. Spamming Sign earns zero direct credit. Support is fixed in both runs.", "",
              "| History | Rules | Signs | Longest zero during Signs | Rain only |",
              "|---|---|---:|---:|---:|"]
    for v in ("zero", "support"):
        for model in MODELS:
            signs = run(model, v, dict.fromkeys(range(4, 3601, 4), "sign"))
            rain = run(model, v, dict.fromkeys(range(30, 3601, 30), "rain"))
            assert signs["bonus"] == 0
            assert signs["spent"] == signs["count"]
            lines.append(f"| {v} | {model} | {signs['count']} | {signs['longest']} | {rain['count']} |")
    # An extreme upper bound. Every affordable Growth would independently help a new episode.
    commands = dict.fromkeys(range(3, 3601, 3), "growth")
    # Build the bonus schedule from successful commands only. Rejects earn nothing.
    stress = run("Mixed", "support", commands, help_after_cast=True)
    assert stress["bonus"] == 90  # Second within global lockout still counts as a repeat.
    lines += ["", f"Under the generous Growth stress assumption, {stress['count']} of 1,200 requests "
              f"succeed. Each success gets its own qualifying outcome one tick later. Repetition "
              f"returns {stress['bonus']}/360 of a unit in total against {stress['spent']} spent.", "",
              "## Mixed floor sensitivity", "",
              "Zero support. Waits are from empty. Frequent runs start full and use the same schedule as above.", "",
              "| Points per tick below two | First unit | Rain | Frequent casts in 60 min | Of which Rain | Sparse longest zero |",
              "|---:|---:|---:|---:|---:|---:|"]
    for rate in (3, 4, 6):
        a, b = run("Mixed", "zero", {}, opening=0, floor=rate)["first"]
        case = run("Mixed", "zero", plan(30), floor=rate)
        sparse = run("Mixed", "zero", plan(180), floor=rate)
        lines.append(f"| {rate} | {a} | {b} | {case['count']} | {case['rains']} | {sparse['longest']} |")
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable Python assertions.")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="regenerate the evidence table")
    args = parser.parse_args()
    data = report()
    if args.write:
        OUTPUT.parent.mkdir(exist_ok=True)
        OUTPUT.write_bytes(data.encode())
    elif data != OUTPUT.read_text(encoding="utf-8"):
        raise SystemExit("Evidence mismatch. Inspect before regenerating.")
    print("PASS: 12 input blobs, 56 archive readings, audit constraints, 60 curves, "
          "wait bounds, cap and repeat controls. Results SHA-256", hashlib.sha256(data.encode()).hexdigest())
