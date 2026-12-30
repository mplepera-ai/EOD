"""R4 design arithmetic on supplied examples. No simulation, world state or save writes."""
import argparse
from hashlib import sha256
from itertools import combinations, product
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
OUT = HERE / "evidence/results.md"
sys.path[:0] = [str(HERE.parent / name) for name in ("R1", "R3")]
import balance as r1
import check_shrine as r3
import layout

# Synthetic public evidence for one plan only. Event ID, tick, person.
ROUNDS = (((91001, 480, 11), (91002, 504, 14), (91003, 528, 15)),
          ((91004, 720, 11), (91005, 744, 14), (91006, 768, 8)))
# Last column is the public position. +1 endorses, 0 withdraws, -1 objects.
YES = [(91101, 780, 11, 1), (91102, 792, 14, 1), (91103, 804, 6, 1),
       (91104, 816, 8, 1), (91105, 828, 10, 1), (91106, 840, 15, 1)]
NO = [(91107, 798, 7, -1), (91108, 810, 9, -1), (91109, 822, 12, -1), (91110, 834, 13, -1)]
VOICES = YES + NO[:1]
PRICE = ((9, 6), (12, 8), (15, 10))
HOME = (6, 4)
REVIEW = 840


def mandate(t, voices=VOICES, rounds=ROUNDS, started=False):
    # Only evidence of prior use is fixed once work starts. Positions must stay current.
    when = REVIEW if started else t
    first, second = [[(at, who) for _, at, who in group if when-720 < at <= when]
                     for group in rounds]
    old, new = [{i for _, i in group} for group in (first, second)]
    if min(len(old), len(new)) < 3 or min(second)[0] - max(first)[0] < 180:
        return False
    last = {}
    for key, at, who, position in sorted(voices, key=lambda row: (row[1], row[0])):
        if max(second)[0] < at <= t and t-720 < at:
            last[who] = position
    backers = {i for i, p in last.items() if p == 1}
    against = sum(p == -1 for p in last.values())
    return len(backers & old & new) >= 2 and len(backers) >= max(6, 2*against)


def social_checks():
    assert not mandate(839) and mandate(840) and mandate(1199) and not mandate(1200)
    assert mandate(1200, started=True) and mandate(1499, started=True)
    assert not mandate(1500, started=True)
    assert not mandate(864, VOICES + [(91111, 864, 10, 0)], started=True)
    assert not mandate(840, YES[:-1]*10)
    assert not mandate(840, rounds=(ROUNDS[0], ROUNDS[0]))
    assert not mandate(840, rounds=(ROUNDS[0][:1]*3, ROUNDS[1]))
    changed = tuple((k, t, 10 if i == 14 else i) for k, t, i in ROUNDS[1])
    assert not mandate(840, rounds=(ROUNDS[0], changed))
    for gap in (179, 180):
        shifted = tuple((k, t - 192 + gap, i) for k, t, i in ROUNDS[1])
        assert mandate(840, rounds=(ROUNDS[0], shifted)) == (gap == 180)
    assert mandate(840, VOICES + [(91112, 841, 14, 0)])  # later withdrawal is not yet known
    for yes, no in product(range(7), range(5)):
        rows = YES[:yes] + NO[:no]
        expected = yes == 6 and no <= 3
        assert mandate(840, rows) == mandate(840, rows[::-1]*2) == expected


def ornament_checks():
    # Separate art study. Rows are episode, witness, public permission.
    # The motif decision must itself be recorded. Nothing reads a belief field.
    def eligible(accounts, chosen):
        return chosen and any(a != b and i != j and public_a and public_b
                              for (a, i, public_a), (b, j, public_b) in combinations(accounts, 2))

    pair = [(92001, 11, True), (92002, 14, True)]
    assert eligible(pair, True) and not eligible(pair, False)
    assert not eligible([(92001, 11, True), (92001, 14, True)]*100, True)
    assert not eligible([(92001, 11, True), (92002, 11, True)], True)
    assert not eligible([(92001, 11, True), (92002, 14, False)], True)


def review(voices, wood, work, hungry=False, homeless=False, route=True, crew=True):
    # Priority comparison for a hypothetical budget. It spends nothing.
    if hungry:
        return "Food first"
    if homeless:
        return "Home first"
    if not mandate(REVIEW, voices):
        return "No mandate"
    if not route:
        return "Site held"
    if wood < 12 or work < 8:
        return "Shortfall"
    return "Eligible" if crew else "No crew"


def budget_checks(home):
    remaining, _ = r3.budget(home)  # exact starter example or verified excerpt
    assert remaining == 0
    assert review(VOICES, 12, 8) == "Eligible"
    assert review(VOICES, 12, 8, True, True) == "Food first"
    assert review(VOICES, 12, 8, False, True) == "Home first"
    assert review(VOICES, 12-HOME[0], 8-HOME[1]) == "Shortfall"
    assert review(YES+NO, 12, 8) == "No mandate"
    assert review(VOICES, 12, 8, route=False) == "Site held"
    assert review(VOICES, 12, 8, crew=False) == "No crew"
    tested = 0
    for wood, labor, holds in product(range(19), range(13), product((False, True), repeat=4)):
        food, housing, blocked, absent = holds
        allowed = review(VOICES, wood, labor, food, housing, not blocked, not absent)
        assert (allowed == "Eligible") == (wood >= 12 and labor >= 8 and not any(holds))
        tested += 1
    assert tested == 3952
    return tested


def work_checks():
    # Enumerate the six deliveries among 14 serial receipts. Each of the first
    # six work units installs two. The last two secure the roof and inspect.
    good = total = 0
    for drops in combinations(range(1, 15), 6):
        total += 1
        for step in range(1, 15):
            loads = sum(i <= step for i in drops)
            labor = step - loads
            loose, installed = 12 - 2*loads, 2*min(6, labor)
            at_site = 2*loads - installed
            if not 0 <= at_site <= 4:
                break
            assert loose + at_site + installed == 12
            if step in drops:
                assert at_site >= 2
                assert loose + 2 + (at_site-2) + installed == 12  # before unload
        else:
            good += 1
            assert (loose, at_site, installed, labor) == (0, 0, 12, 8)
    assert (good, total) == (32, 3003)
    example = "D W D D W W D D W W D W W W".split()
    stages = [(0, 0, 0), (2, 2, 1), (6, 6, 3), (10, 10, 5), (13, 12, 7), (14, 12, 8)]
    for step, installed, labor in stages:
        prefix = example[:step]
        assert prefix.count("D")*2 == installed and prefix.count("W") == labor
    assert max(2*(example[:k].count("D") - min(6, example[:k].count("W"))) for k in range(15)) == 4
    assert REVIEW + len(example)*24 == 1176
    for timber, effort in PRICE:
        assert 2*timber == 3*effort
        assert ((timber + 1)//2 + effort) in (11, 14, 18)
    assert not mandate(1176+24) and mandate(1176+24, started=True)
    return good, total


def condition(age):
    assert age >= 0
    if age < 900:
        return "Open"
    if age < 1260:
        return "Service due"
    return "Closed" if age < 1800 else "Abandoned"


def service(age, wood, work, clear=True, renewed=False):
    """A single hypothetical maintenance budget, no stock changes outside this sum."""
    state = condition(age)
    cost = 2 if state == "Abandoned" else 1
    if (state == "Open" or not clear or min(wood, work) < cost
            or (state == "Abandoned" and not renewed)):
        return state, wood, work, 0
    return "Open", wood-cost, work-cost, cost


def care_checks():
    assert [condition(t) for t in (899, 900, 1259, 1260, 1799, 1800)] == [
        "Open", "Service due", "Service due", "Closed", "Closed", "Abandoned"]
    assert service(899, 1, 1) == ("Open", 1, 1, 0)
    assert service(900, 1, 1) == service(1799, 1, 1) == ("Open", 0, 0, 1)
    assert service(1800, 2, 2) == ("Abandoned", 2, 2, 0)
    assert service(1800, 2, 2, renewed=True) == ("Open", 0, 0, 2)
    cases = 0
    for age, wood, work, ok, renewal in product((900, 1260, 1799, 1800), range(4), range(4),
                                               (False, True), (False, True)):
        state, loose, unused, loss = service(age, wood, work, ok, renewal)
        assert wood+12 == loose+12+loss and work-unused == loss
        assert min(loose, unused) >= 0
        assert (state == "Open") == (ok and wood > 0 and work > 0 and
                                      (age < 1800 or (renewal and wood >= 2 and work >= 2)))
        cases += 1
    assert [t for t in range(0, 1800, 360) if condition(t) == "Open"] == [0, 360, 720]
    assert [3600 // interval for interval in (600, 900, 1200)] == [6, 4, 3]
    return cases


def savings(prayers, end=360, opening=0):
    """R1 mixed, no casts or thanks. Supplied completions are by living devotees.
    Each (tick, person) contributes on the following 180 ticks, once per person.
    """
    points, worship, waste = opening*r1.UNIT, 0, 0
    first = rain = None
    latest = {}
    for tick in range(1, end+1):
        for who in prayers.get(tick-1, ()):
            latest[who] = tick-1
        active = sum(tick-when <= 180 for when in latest.values())
        extra = 2*min(3, active)
        worship += extra
        points += r1.base_income("Mixed", points, 4) + extra
        waste += max(0, points - r1.CAP*r1.UNIT)
        points = min(points, r1.CAP*r1.UNIT)
        if first is None and points >= r1.UNIT:
            first = tick
        if rain is None and points >= r1.COST["rain"]*r1.UNIT:
            rain = tick
    return first, rain, points, worship, waste


def power_checks():
    assert (r1.CAP, r1.UNIT, r1.COST["rain"]) == (5, 360, 2)
    for village in ("zero", "support", "no site", "skeptical", "ruin"):
        supplied = {}
        for t in range(1, 1801):
            actor = r1.support(village, t)[2]
            if actor:
                supplied[t] = [actor]
        probe = savings(supplied, 1800)
        ref = r1.run("Mixed", village, {}, end=1800, opening=0)
        assert (*probe[:3], probe[4]) == (*ref["first"], ref["points"], ref["waste"])
    rows = [savings({0: range(n)}) for n in range(7)]
    assert [row[:2] for row in rows[:4]] == [(90, 180), (60, 120), (45, 90), (36, 72)]
    assert rows[3:] == [rows[3]] * 4
    assert savings({0: [11]*1000}) == rows[1]
    assert savings({0: [11]}, 180)[3] == savings({0: [11]}, 181)[3] == 360
    assert savings({0: [11], 1: [11]}, 181)[3] == 362
    assert savings({0: [6, 11, 14], 1: [15, 8, 10]}, 180)[3] == 1080
    assert savings({0: range(6)}, opening=5)[2:] == (1800, 1080, 1440)
    assert all(savings({delay: range(n)}, 360)[1] <= 180
               for delay in range(361) for n in range(7))
    # Three distinct participants at each scheduled opportunity. Gross before cap.
    gross = [savings({t: range(3) for t in range(0, 1080, gap)}, 1080)[3]
             for gap in (180, 360, 540)]
    assert gross == [6480, 3240, 2160]
    return rows, gross


def report(home):
    social_checks()
    ornament_checks()
    budgets, service_cases = budget_checks(home), care_checks()
    good, total = work_checks()
    power, gross = power_checks()
    gaps = layout.check(r3)
    lines = [
        "# R4 · Temple balance checks", "",
        "These are paper comparisons. Only the geography, old movement samples and shared home "
        "inputs come from existing fixtures. No temple appeared in a game run.", "",
        "## Three outcomes with the same starting budget", "",
        "Each example starts with 12 loose timber, eight potential units of site labor and an "
        "assumed usable site. Labor still needs volunteers. No work is paid for a vote.", "",
        "| Village | Support / objections | Review at 840 | Assumed follow-through | Loose / installed |",
        "|---|---|---|---|---|",
        f"| Thriving | 6 / 1 | {review(VOICES, 12, 8)} | Six deliveries and eight work receipts | 0 / 12 hall |",
        f"| Hungry | 6 / 1 | {review(VOICES, 12, 8, True, True)} | "
        "Food secured, then one home. Six timber and four work short of a hall. | 6 / 6 home |",
        f"| Divided | 6 / 4 | {review(YES+NO, 12, 8)} | No hall work or hosted gathering | 12 / 0 |", "",
        "In the separate starter budget the two marked trees yield six, home 501 uses six "
        "and nothing remains. Tree 303 stands.", "",
        "## Cost and time sensitivity", "",
        "Prices are separate quotes for comparison. The end ticks assume full funding and a "
        "serial stream of successful receipts after tick 840. Each trip carries at most two. "
        "The times are estimates, never promised travel times.", "",
        "| Timber / work | Home equivalents | Trips | Receipts | At 18 ticks each | At 24 | At 30 |",
        "|---|---:|---:|---:|---:|---:|---:|",
    ]
    for wood, work in PRICE:
        trips = (wood+1)//2
        n = trips+work
        lines.append(f"| {wood} / {work} | {wood/6:g} | {trips} | {n} | {840+18*n} | "
                     f"{840+24*n} | {840+30*n} |")
    lines += [
        "", "One missed 24-tick slot moves the middle inspection from 1176 to **1200**. "
        "The first use evidence expires exactly then. Freezing the initial use evidence at commitment "
        "allows the inspection. Losing enough current supporters still stops new work.", "",
        f"Of {total:,} ways to order six full loads and eight work receipts, **{good}** fit a four-unit "
        "staging area without using undelivered wood. These counts describe orderings, not probabilities. "
        "Delivering every load first would overflow the site.", "",
        "## Power from empty with no spending", "",
        "One voluntary group at tick 0. Each person is an eligible devotee in this upper-bound example. "
        "One unit costs 360 points. The same prayers outdoors give exactly the same result.", "",
        "| People praying | One unit at | Rain at | Gross worship points | Total held at 360 |",
        "|---:|---:|---:|---:|---:|",
    ]
    for n in (0, 1, 2, 3, 6):
        first, rain, held, worship, _ = power[n]
        lines.append(f"| {n} | {first} | {rain} | {worship} | {held} |")
    lines += [
        "", "The gross column cannot be added to the zero-prayer balance. Getting to two units "
        "earlier slows base income sooner. Three people add **756 held points** by 360. "
        "Starting full, all 1,440 incoming points are discarded in the six-person case.", "",
        "| Interval between gatherings | Gross worship points over 1,080 ticks | Mean per tick |",
        "|---:|---:|---:|",
        *[f"| {gap} | {amount} | {amount//1080} |" for gap, amount in zip((180, 360, 540), gross)],
        "", "Each eligible gathering has three distinct people praying. These are nominal contributions "
        "before the five-unit cap, with no ordinary prayers competing for the same slots.", "",
        "## Care and access", "",
        "| Check | Result |", "|---|---|",
        "| On-time upkeep through age 3600 | At intervals of 600, 900 and 1200 ticks, respectively "
        "6, 4 and 3 services. Each uses one work and one replacement timber. |",
        "| No service | Due at 900, closed at 1260, abandoned at 1800. Only opportunities at "
        "0, 360 and 720 remain before the first service is due. |",
        "| Reopening | At age 1799 one service suffices. At 1800 require renewed backing, "
        "a safe site, two work and two replacement timber. No automatic salvage. |",
        f"| Smallest gap to any of 18 protected circles | Roof {gaps[0]} cm, aisle {gaps[1]} cm, "
        f"stock {gaps[2]} cm, rounded. The roof clears the cairn's protected edge by 120 cm. |",
        "| Rejected moves | Moving the roof 160 cm toward the stones overlaps the clearing by 40 cm. "
        "Moving it 320 cm west overlaps the wilderness by 200 cm. |",
        "| Recorded travel | Zero intersections with any of the three rectangles across two "
        "72,000-segment surveys. Each segment is enclosed in a box padded by 45 cm. |", "",
        "## Verification coverage", "",
        "- 35 combinations of support and opposition, duplicate and reordered evidence, withdrawal, "
        "future statements, repeat participants, the 179/180 gap and the 720-tick cutoff.",
        "- A two-episode motif with two separate speakers and a public choice. Repeated stories, "
        "one witness, a private account or no decision are insufficient.",
        f"- {budgets:,} resource and hold combinations. {service_cases} maintenance comparisons across "
        "stock, work, clearance, renewal and missed deadlines.",
        "- 2,527 timing and attendance combinations from empty. Five matched R1 comparisons "
        "through tick 1800. Duplicate prayers, the 180/181 cutoff, overlap and full reserve checked.",
        "- Both pinned R3 movement archives, six source blobs, large preview trees, an intentional "
        "crossing and two conflicting plots. No new route, collision, visibility or engine test.", "",
        "See the [proposal](../README.md) for assumptions and [session packet](../B-G-V.md) "
        "for the staged budget, named decisions and limits of this evidence.",
    ]
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--home", type=Path, help="verify the complete pinned first-home.json")
    parser.add_argument("--write", action="store_true", help="rebuild R4 evidence after review")
    args = parser.parse_args()
    result = report(args.home)
    if args.write:
        OUT.parent.mkdir(exist_ok=True)
        OUT.write_bytes(result.encode())
    elif OUT.read_text(encoding="utf-8") != result:
        raise SystemExit("R4 evidence mismatch")
    print("PASS R4", "pinned home" if args.home else "home excerpt", sha256(result.encode()).hexdigest())
