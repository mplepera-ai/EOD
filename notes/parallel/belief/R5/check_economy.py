"""R5 stress checks. Run with Python 3.10+ and assertions enabled."""
import argparse
from dataclasses import replace
from hashlib import sha256
from itertools import islice, permutations
from pathlib import Path

from budgets import (CAP, DELAY, END, MARKS, OPTIONS, RAIN, UNIT, Case,
                     histories, income, ledger, rates, sample, sweep, r1, r2, r3, r4)

OUT = Path(__file__).resolve().parent / "evidence/results.md"


def reference(case, option, limit=3):
    """Independent arithmetic. Expand contribution intervals, compare every tick.
    At selected cuts rebuild the price inputs from the balance and earlier receipts.
    """
    active = [set() for _ in range(END+1)]
    paid = []
    for at, who in sorted(case.prayers.items()):
        for t in range(at+1, min(at+180, END)+1):
            active[t].update(who)
        if who and (not paid or at+1 >= paid[-1]+120):
            paid.append(at+1)
    balance = case.opening * 360
    accepted, previous = [], {}
    waste = cost = rain = 0
    cuts = {1, 20, 36, 60, 119, 120, 179, 180, 300, 301, 305, 720, 780, 900, 1799, 1800, 3599}
    for t, actual in enumerate(ledger(case, option, limit=limit), 1):
        if t-1 in cuts:
            balance = actual_before[0]
            previous = {kind: at for at, kind in accepted}
        if option == "Flat":
            balance += 4
        elif option == "Pulse":
            balance = max(balance, min(720, balance+4)) + 360*(t in paid)
        else:
            balance = (min(720, balance+4) if balance < 720 else balance+1)
            balance += min(2*limit, 2*len(active[t]))
        waste += max(0, balance-1800)
        balance = min(1800, balance)
        p = case.bids.get(t)
        if p and t not in case.blocked and t-previous.get(p, -100) >= DELAY[p]:
            price = 720 if p in ("rain", "heal") else 360
            if balance >= price:
                accepted.append((t, p))
                previous[p] = t
                balance -= price
                cost += price
                rain += p == "rain"
        expected = (balance, len(accepted), rain, cost, waste)
        assert actual == expected, (case.label, option, t, actual, expected)
        actual_before = actual
    assert t == END


def bounds():
    # No income bonus or intervening spend. Exhaust all integer starting balances.
    for option in OPTIONS:
        for opening in range(RAIN):
            pts, first = opening, 0 if opening >= UNIT else None
            for t in range(1, 181):
                pts += income(option, pts, 0, False)
                if first is None and pts >= UNIT:
                    first = t
                if pts >= RAIN:
                    break
            assert first == max(0, (UNIT-opening+3)//4)
            assert pts >= RAIN and t == (RAIN-opening+3)//4
        # More money cannot cause a lower next balance under fixed exogenous inputs.
        for people in range(4):
            for pulse in (False, True):
                after = [min(CAP, x+income(option, x, people, pulse)) for x in range(CAP+1)]
                assert all(a <= b for a, b in zip(after, after[1:]))
    assert r1.run("Passive", "zero", {}, opening=0)["first"] == [120, 240]
    assert r1.run("Prayer", "zero", {}, opening=0)["first"] == [180, 360]
    assert r1.run("Current", "zero", {}, opening=0)["first"] == [None, None]


def claims():
    # Deliberately invalid reopening after a shared enabling cast.
    a = r2.C
    b = replace(a, key="X2", episode="other", **r2.evidence("Iris", "rain20", "other20"))
    c = replace(b, key="X3", ask=78, expiry=97, cast=80, met=80, thanks=81,
                cause="rain80", **r2.evidence("Iris", "rain80", "other80"))
    # Known first relief IDs supplied by this paper case. First closure must include
    # X2 even though it shares C1's cast and earns nothing. No fresh onset exists.
    closed = {a.episode: a.relief_id, b.episode: b.relief_id}
    for order in permutations((a, b, c)):
        assert r2.awards(order) == [("C1", 22, 90), ("X3", 82, 45)]
        valid = [x for x in order if closed[x.episode] == x.relief_id]
        assert r2.awards(valid) == [("C1", 22, 90)]
    assert r2.awards([a]*10000) == [("C1", 22, 90)]
    assert not r2.awards([r2.I, r2.CASES[5], replace(a, unknown=True)])
    assert r2.admissible([(18, "independent onset", 1), (20, "clear", 1),
                          (78, "independent onset", 2)]) == [18]
    def bonus_stream(kinds):
        history, last, total = {}, -1000, 0
        for i, t in enumerate(range(22, END+1, 60)):
            kind = kinds[i % len(kinds)]
            amount = r1.bonus(kind, t, history, last)
            if amount:
                last = t
            assert 0 <= amount <= 90 and amount <= UNIT*r1.COST[kind]//4
            total += amount
        return total
    # Price-function ceilings only. No histories of valid needs are inferred.
    totals = [bonus_stream(keys) for keys in (["move"], ["rain", "heal", "move"], list(DELAY))]
    # Three kinds are 180 ticks apart. From the fourth bid on, exactly one prior
    # same-kind payment is still inside 300 ticks. At five kinds none is inside.
    assert totals == [90+45, 3*90+57*45, 60*90], totals
    return totals


def commands(case):
    for p in DELAY:
        bids = {1: p, DELAY[p]: p, DELAY[p]+1: p}
        test = Case(p, 5, bids, {})
        rows = list(islice(ledger(test, "Mixed"), DELAY[p]+1))
        assert rows[0][1] == rows[-2][1] == 1 and rows[-1][1] == 2
        assert sample(replace(test, blocked=frozenset(bids))) == sample(case["Quiet"])
    # Abstract valid targets for each power throughout this purchasing-power test.
    for p in ("move", "growth", "sign"):
        flooded = replace(case["Cheap"], bids=dict.fromkeys(range(1, END+1), p))
        for option in OPTIONS:
            assert sample(flooded, option)[END][1] == 44
    rotation = ("move", "growth", "sign")
    rotating = replace(case["Cheap"], bids={t: rotation[t % 3] for t in range(1, END+1)})
    assert sample(rotating)[END][1] == 44
    # At cap, no amount of earlier excess buys a sixth one-unit cast in this burst.
    for option in OPTIONS:
        assert next(islice(ledger(case["Full"], option), 320, 321))[1] == 5
    # An optional gratitude payment due at full is lost before the next command.
    late = Case("waste", 5, {23: "sign"}, {})
    assert sample(late, bonus={22: 90})[END][4] == sample(late)[END][4]+90


def worship(case, data):
    hall, lost, limit = case["Hall"], case["Lost site"], case["Ceiling"]
    assert list(rates(lost))[899][0] == 3 and list(rates(lost))[900][0] == 0
    assert data["Hall", "Mixed"][900] == data["Lost site", "Mixed"][900]
    assert list(rates(case["Shortage"]))[899][0] == 0
    assert list(rates(case["Shortage"]))[900][0] == 1
    removal = list(rates(hall, losses={60: (11,), 61: (14, 15)}))
    assert [removal[t-1][0] for t in (59, 60, 61, 180, 360, 361)] == [3, 2, 0, 0, 0, 3]
    assert all(sample(replace(hall, prayers={t: (11, 14, 15, 6, 7, 8) for t in hall.prayers}), m)
               == data["Hall", m] for m in OPTIONS)
    crowded = replace(limit, prayers={t: (11,)*100 for t in range(END)})
    assert sample(crowded)[END][2] == 30
    assert sample(crowded, "Pulse")[END][2] == 35
    assert sum(len(v) for v in case["Stagger"].prayers.values()) == 30
    assert sum(len(v) for v in hall.prayers.values()) == 30
    # Counterfactual wiring error. A Sign must never inject devotional completions.
    base = Case("sign", 2, {1: "sign"}, {})
    net = []
    for n in (0, 1, 3, 6):
        row = next(islice(ledger(replace(base, prayers={1: range(n)}), "Mixed"), 180, 181))
        net.append(row[0])
    # At tick 1: 720 + 1 - 360 = 361. The 359-point gap takes 90, 60 or 36 ticks.
    # The first case clamps to 720. In the other cases worship carries it to 721.
    hold = next(islice(ledger(replace(base, bids={}), "Mixed"), 180, 181))[0]
    assert hold == 901
    assert net == [720+90, 721+120*3, 721+144*7, 721+144*7]
    return [hold] + net


def boundaries(case):
    # Hold all other facts still. A failed bid, a rejected target and an empty
    # hand must never advance the cooldown or postpone the first affordable cast.
    offers = dict.fromkeys(range(1, 181), "rain")
    offers[300] = "sign"
    for t in range(301, 451):
        offers[t] = "rain"
    buy = Case("take Sign", 0, offers, {})
    keep = replace(buy, blocked=frozenset({300}))
    for mode in OPTIONS:
        left = list(islice(ledger(buy, mode), 450))
        right = list(islice(ledger(keep, mode), 450))
        assert left[179][:3] == right[179][:3] == (0, 1, 1)
        assert left[299][0] == 120 and right[299][0] == 480
        assert next(i+1 for i, row in enumerate(left) if row[2] == 2) == 450
        assert next(i+1 for i, row in enumerate(right) if row[2] == 2) == 360
    # A boundary pulse, including one wasted at the cap, consumes its 120-tick window.
    pulse = Case("full", 5, {2: "rain"}, {0: (11,), 119: (14,), 120: (15,)})
    at = list(islice(ledger(pulse, "Pulse"), 121))
    assert at[119][0] == 1080 and at[120][0] == 1440 and at[120][4] == 360
    # A closed hall cannot generate a new invitation. Outdoor prayer is still possible.
    personal = replace(case["Lost site"], prayers={**case["Lost site"].prayers, 960: (11,)})
    assert sample(personal)[END][2] == 25
    # The full history of each accepted prayer can be reconstructed from the
    # preceding 180 ticks in Mixed. Deliberately discard all older completions.
    for label in ("Hall", "Lost site", "Stagger", "Shortage"):
        c = case[label]
        recorded = list(rates(c))
        for cut in (1, 179, 180, 181, 719, 720, 779, 780, 899, 900, 901, 3480, 3599):
            remaining = {t: ids for t, ids in c.prayers.items() if t >= cut-179}
            rebuilt = list(rates(replace(c, prayers=remaining)))
            assert [n for n, _ in recorded[cut:]] == [n for n, _ in rebuilt[cut:]]


def timing_pressure():
    """Hold each person's ten completions fixed. Change only their phase."""
    hall = next(c for c in histories() if c.label == "Hall")
    results = []
    for size in (3, 6):
        group = (11, 14, 15, 6, 8, 10)[:size]
        gap = 360//size
        together = dict.fromkeys(range(0, END, 360), group)
        apart = {t: (group[(t//gap) % size],) for t in range(0, END, gap)}
        values = []
        for limit in (2, 3):
            for prayers in (together, apart):
                assert all(sum(i in row for row in prayers.values()) == 10 for i in group)
                c = replace(hall, prayers=prayers)
                values.append(sample(c, limit=limit)[END][2])
        results.append(values)
    assert results == [[30, 34, 35, 34], [30, 39, 35, 49]]
    return results


def prior_examples(home):
    # Evaluate the earlier paper boundaries. No sibling code or receipt authority.
    r2.reference_checks(home)
    assert len(list(r2.controls())) == 9
    visits, _ = r3.histories()
    assert not r3.count_support(visits*100, [], 1800)[2]
    assert r3.count_support(visits, r3.VOICES+[r3.WITHDRAW], 396)[2] is False
    r4.social_checks()
    r4.ornament_checks()
    assert r4.review(r4.VOICES, 12, 8, hungry=True) == "Food first"
    assert r4.review(r4.VOICES, 12, 8, route=False) == "Site held"
    assert r4.review(r4.VOICES, 6, 4) == "Shortfall"
    assert r4.review(r4.YES+r4.NO, 12, 8) == "No mandate"
    assert r4.service(1800, 2, 2) == ("Abandoned", 2, 2, 0)
    assert r4.service(1800, 2, 2, renewed=True) == ("Open", 0, 0, 2)


def verify(data, home):
    source = r1.inputs()["dry_spell.gd"]
    assert all(f'"{p}":{d}' in source.split("const DELAY :=")[1].splitlines()[0]
               for p, d in DELAY.items())
    prior_examples(home)
    bounds()
    case = {c.label: c for c in histories()}
    for c in case.values():
        for option in OPTIONS:
            reference(c, option)
        reference(c, "Mixed", limit=2)
    for village in r1.VILLAGES:
        prayers = {}
        for t in range(1, END+1):
            who = r1.support(village, t)[2]
            if who:
                prayers[t] = (who,)
        for pace in (0, 30, 180):
            inputs = r1.plan(pace)
            old = r1.run("Mixed", village, inputs, marks=MARKS)
            new = sample(Case(village, 5, inputs, prayers))
            assert {t: (r[0]//UNIT, r[1], r[2]) for t, r in new.items()} == old["marks"]
            assert (new[END][0], new[END][4]) == (old["points"], old["waste"])
    expected = {
        "Cheap": (44, 44, 44), "Doubters": (20, 20, 20), "Shortage": (25, 20, 26),
        "Lost site": (24, 20, 21), "Hall": (35, 20, 25), "Stagger": (34, 20, 35),
        "Ceiling": (50, 20, 30), "Full": (5, 5, 5), "Split": (40, 40, 40),
    }
    for label, totals in expected.items():
        assert tuple(data[label, m][END][1] for m in OPTIONS) == totals
    for opt in OPTIONS:
        assert data["Too late", opt] == data["Save", opt]
        assert data["Quiet", opt][END][:2] == (CAP, 0)
        assert data["Split", opt][END][2] == 0
    commands(case)
    boundaries(case)
    return claims(), worship(case, data)


def report(home):
    data = sweep()
    totals, trap = verify(data, home)
    timings = timing_pressure()
    capped = {c.label: sample(c, limit=2) for c in histories()}
    assert [capped[k][END][2] for k in ("Doubters", "Lost site", "Hall", "Ceiling")] == [20, 23, 30, 40]
    assert all(capped[k] == data[k, "Mixed"] for k in capped if k not in ("Full", "Lost site", "Hall", "Ceiling"))
    lines = [
        "# R5 · What the reserve buys", "",
        "[Recommendation and scenario definitions](../README.md) · [Review gates](../review.md)", "",
        "Desk arithmetic at 1×. Each cell is **successful casts / whole units still held** after "
        "the bid at that minute. Reuse one history across columns. The last two columns are cumulative "
        "Rains and points lost to the cap through 60 minutes. 360 points buy one unit.", "",
        "With zero whole units no power is funded. With one, Sign, Growth and Move are in budget. "
        "At two or more, Rain and Heal join them. A target and a ready power are still required. "
        "Growth, Move and Heal were checked separately. No fresh crops or injuries were simulated.", "",
        "All three candidates meet the 180-tick Rain target from empty while saving. "
        "Initial reserve is five or zero as shown. The Rain pressure rows request a valid target every "
        "tick to measure capacity. These counts are conditional opportunities.", "",
    ]
    for opt in OPTIONS:
        lines += [f"## {opt}", "",
                  "| History | Start | 1 min | 5 min | 15 min | 30 min | 60 min | Rains | Overflow pts |",
                  "|---|---:|---:|---:|---:|---:|---:|---:|---:|"]
        for case in histories():
            rows = data[case.label, opt]
            cells = [f"{count}/{points//UNIT}" for points, count, *_ in rows.values()]
            end = rows[END]
            lines.append(f"| {case.label} | {case.opening} | " + " | ".join(cells)
                         + f" | {end[2]} | {end[4]:,} |")
        lines += [""]
    lines += [
        "## What changes a decision", "",
        "- From empty with nobody praying, saving reaches the first unit at 90 and Rain at 180. "
        "Mixed reaches the third at 540 and the fifth at 1260. Flat fills by 450. Pulse stops at two.",
        "- At tick 300 in Doubters, Mixed has already funded one Rain and holds 480 points. "
        "A Sign now leaves 120. With no future worship, saving buys Rain at 360. "
        "Spending that Sign moves it to 450.",
        "- In Split, Signs consume every affordable unit before Rain. In Cheap, the same 44 casts "
        "are affordable over an hour even when rotating the three one-unit powers in Mixed. "
        "Target failures and cooldowns can only restrict this example.",
        "- Hall and Stagger each supply 30 prayers by three people. Stagger's last prayer has "
        "60 ticks left at the cutoff. Mixed ends with 34 Rains plus 600 points, 120 points "
        "short of Hall. Pulse lets the same 30 prayers buy ten more Rains by staggering.",
        "- The lost site and maintained hall have identical balances through 900. Contributions "
        "from tick 720 end after tick 900. A hall that misses its first service also loses the "
        "next hosted opportunity at 1080 in this example. One outdoor prayer at 960 after the "
        "loss is enough to cross the next spending threshold and finish at 25 Rains.", "",
        "## Sensitivity to the contributor cap", "",
        "Identical histories in Mixed. Each cell gives cumulative Rains with **two / three** "
        "active contributors allowed. The number of people free to pray never changes.", "",
        "| History | 1 min | 5 min | 15 min | 30 min | 60 min |",
        "|---|---:|---:|---:|---:|---:|",
        *["| " + key + " | " + " | ".join(f"{capped[key][t][2]}/{data[key, 'Mixed'][t][2]}"
                                           for t in MARKS) + " |"
          for key in ("Doubters", "Shortage", "Lost site", "Hall", "Stagger", "Ceiling")],
        "", "Full also changes in overflow but still funds five Signs. Withdrawing personal "
        "eligibility before accrual removes those specific contributions. Reinstatement alone "
        "does not restore them. Loss of the building alone has no such effect.", "",
        "### Same people, different timing", "",
        "Ten completions per person. Together means a common completion every 360 ticks. "
        "Apart means voluntary outdoor acts evenly spaced across that interval. Counts are "
        "Rains funded in one hour from zero, with the same demand and no thanks payments.", "",
        "| People | Cap 2 together | Cap 2 apart | Cap 3 together | Cap 3 apart |",
        "|---|---:|---:|---:|---:|",
        *[f"| {size} | " + " | ".join(map(str, row)) + " |" for size, row in zip((3, 6), timings)],
        "", "Timing still matters above the cap. A player-controlled schedule would create a "
        "reason to split the congregation. This is a pressure test, not a demonstrated control.", "",
        "## Counterexamples", "",
        "These isolate failure modes. The three candidates above have no spendable thanks and "
        "no command that creates a prayer.", "",
        "| Injected failure | Observed result | Required defense |", "|---|---|---|",
        "| Repeat one thank-you 10,000 times | The R2 calculator issues one 90-point receipt. "
        "| Use stable identities across views and restores. |",
        "| Two needs resolved by a single Rain, then a stale second claim with new IDs | "
        "R2 pricing alone admits 90 + 45. Matching first relief before pricing admits only 90 "
        "in all six input orders. | Close both needs even when one cannot be paid. |",
        f"| Feed the earlier price rule 60 qualifying outcomes at 60-tick intervals | One power "
        f"gives {totals[0]:,} points. Rotating three gives {totals[1]:,}. Five gives {totals[2]:,}. "
        "| The five-kind case is a formula ceiling. There is no demonstrated five-power route. "
        "Retain thanks as testimony. |",
        f"| Treat a Sign as an automatic worship trigger | From two units, the tick 181 balances "
        f"are {trap[0]} points for waiting and {trap[1]} for Sign alone. Injecting one, three or six "
        f"worshippers yields {trap[2]}, {trap[3]} or {trap[4]}. | Never manufacture worship from a "
        "cast, reaction, petition, visit or thanks. |",
        "| One person copied 100 times every tick | Mixed stays at 30 Rains. Pulse gives 35 "
        "with the same person. | Count distinct people and refresh only their own windows. |", "",
        "## Coverage and limits", "",
        f"- {len(data)} history and rule combinations, {len(data)*len(MARKS)} timed observations "
        f"and {len(data)*END:,} tick comparisons against separately computed intervals and costs. "
        "Balance, overflow, spending, successes and Rain counts agree. Repeated the 13 Mixed "
        "histories under a two-person cap for 46,800 more tick comparisons.",
        "- 2,160 empty-to-Rain starting states across the three options. Checked that an extra point "
        "never lowers the next balance for 1,800 adjacent balance pairs under each of 24 input combinations.",
        "- Matched all 15 R1 mixed schedules across the five requested marks, including terminal "
        "partial points and overflow. Rechecked the R2, R3 and R4 examples named in the review.",
        "- The comparison reconstructs cooldowns from earlier accepted bids at 17 cuts per run. "
        "With the preceding 180 ticks of prayer history, the remaining Mixed contribution counts "
        "also match at 52 additional restart boundaries. These checks do not exercise engine saves, paths, agency, "
        "causal discovery, wall-clock speed or player comprehension.",
    ]
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--home", type=Path, help="also check the complete first-home.json")
    parser.add_argument("--write", action="store_true", help="regenerate R5 evidence after review")
    args = parser.parse_args()
    result = report(args.home)
    if args.write:
        OUT.parent.mkdir(exist_ok=True)
        OUT.write_bytes(result.encode())
    elif OUT.read_text(encoding="utf-8") != result:
        raise SystemExit("Unexpected R5 evidence difference")
    print("PASS R5", "pinned home" if args.home else "home excerpt", sha256(result.encode()).hexdigest())
