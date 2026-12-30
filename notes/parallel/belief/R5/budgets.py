"""Session 5 R5. Fixed histories and integer budget arithmetic only. No game or save IO."""
from dataclasses import dataclass
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
sys.path[:0] = [str(HERE.parent / name) for name in ("R1", "R2", "R3", "R4")]
import balance as r1
import check_prayers as r2
import check_shrine as r3
import check_temple as r4

UNIT = r1.UNIT
CAP = r1.CAP * UNIT
RAIN = r1.COST["rain"] * UNIT
DELAY = dict(rain=6, growth=3, heal=5, move=2, sign=4)
MARKS = (60, 300, 900, 1800, 3600)
END = MARKS[-1]
OPTIONS = ("Mixed", "Flat", "Pulse")


@dataclass(frozen=True)
class Case:
    label: str
    opening: int
    bids: dict             # One quoted bid per tick, valid target unless marked otherwise
    prayers: dict          # Completion tick -> distinct eligible volunteers in this history
    blocked: frozenset = frozenset()


def histories():
    def bids(kind):
        return dict.fromkeys(range(1, END+1), kind)

    signs, rain = bids("sign"), bids("rain")
    group = (11, 14, 15)
    hall = dict.fromkeys(range(0, END, 360), group)
    lost = {t: people for t, people in hall.items() if t < 780}
    outside = {t: (11,) for t in range(900, END, 240)}
    stagger = {t: (group[(t//120) % 3],) for t in range(0, END, 120)}
    ceiling = dict.fromkeys(range(0, END, 180), group)
    return (
        Case("Quiet", 5, {}, {}),
        Case("Save", 0, {}, {}),
        Case("Cheap", 5, signs, {}),
        Case("Doubters", 0, rain, {}),
        Case("Reports", 5, {20: "rain"}, {}),
        Case("Shortage", 0, rain, outside),
        Case("Lost site", 0, rain, lost),
        Case("Too late", 0, dict.fromkeys(range(18, 37), "rain"), {}),
        Case("Full", 5, dict.fromkeys(range(301, 322, 4), "sign"), ceiling),
        Case("Hall", 0, rain, hall),
        Case("Stagger", 0, rain, stagger),
        Case("Ceiling", 0, rain, ceiling),
        Case("Split", 0, {t: "rain" if t % 2 else "sign" for t in rain}, {}),
    )


def income(option, points, people, pulse):
    if option == "Mixed":
        return r1.base_income("Mixed", points, 4) + 2*min(3, people)
    if option == "Flat":
        return 4
    assert option == "Pulse"
    return min(4, max(0, RAIN-points)) + UNIT*int(pulse)


def rates(case, losses=None):
    # A completed prayer at t is eligible at t+1 through t+180 inclusive.
    # Reconstruct entirely from supplied events. There is no site multiplier.
    latest, last_pulse = {}, -1000
    for t in range(1, END+1):
        # Optional loss of personal eligibility before this accrual. Regaining
        # eligibility never revives an old completion. Site loss alone is separate.
        removed = losses.get(t, ()) if losses else ()
        new = set(case.prayers.get(t-1, ())).difference(removed)
        latest = {who: at for who, at in latest.items() if t-at <= 180 and who not in removed}
        latest.update(dict.fromkeys(new, t-1))
        pulse = bool(new) and t-last_pulse >= 120
        if pulse:  # Even when full, a missed award is never banked.
            last_pulse = t
        yield len(latest), pulse


def ledger(case, option, *, bonus=None, limit=3):
    """Apply fixed inputs. Return one post-bid row for each advancing tick."""
    points = case.opening*UNIT
    ready = dict.fromkeys(DELAY, 0)
    spent = overflow = received = count = rains = 0
    for t, (people, pulse) in enumerate(rates(case), 1):
        delta = income(option, points, min(limit, people), pulse)
        if bonus:  # Challenge the optional old payment separately.
            delta += bonus.get(t, 0)
        received += delta
        overflow += max(0, points + delta - CAP)
        points = min(CAP, points + delta)
        power = case.bids.get(t)
        if power and t not in case.blocked and t >= ready[power]:
            cost = r1.COST[power]*UNIT
            if points >= cost:
                spent += cost
                points -= cost
                count += 1
                rains += power == "rain"
                ready[power] = t + DELAY[power]
        assert 0 <= points <= CAP
        assert case.opening*UNIT + received == points + spent + overflow
        yield points, count, rains, spent, overflow


def sample(case, option="Mixed", **kwargs):
    return {t: row for t, row in enumerate(ledger(case, option, **kwargs), 1) if t in MARKS}


def sweep():
    return {(case.label, opt): sample(case, opt) for case in histories() for opt in OPTIONS}
