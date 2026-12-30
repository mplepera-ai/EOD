"""Recheck R3 against archived public events and fixed paper examples. No game runtime."""
import argparse
from collections import Counter
import gzip
from hashlib import sha256
import json
from math import hypot
from pathlib import Path

HERE = Path(__file__).resolve().parent
AUDIT = HERE.parents[2] / "1e-2/audit-evidence"
OUT = HERE / "evidence/results.md"
CENTER = (-3400, -600)
SLOTS = ((-260, 0), (0, -260), (260, 0))
POSTS = ((-205, 165), (205, 165))
WINDOW, GAP = 360, 96
DIGEST = {
    "rain": "eaff31cc81644596927564e2fb3c62cdf725bbb1078caf111af50d5a02f30cce",
    "repeat": "f2d2c4486cb183433eb2302682f873459de38026948b94e595b8f429e2d7d585",
    "legacy": "697b5ed32a1f0bb05d02304a7304d64dd52b1d8141cf35fc298fc6583096ed3b",
    "home": "f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff",
}


def checked(path, label):
    data = path.read_bytes()
    if path.suffix != ".gz":
        data = data.replace(b"\r\n", b"\n")
    assert sha256(data).hexdigest() == DIGEST[label], f"Check pinned input {path}"
    return data


def survey(label, count):
    data = checked(AUDIT / f"village/logs/village-{label}.log.gz", label)
    lines = gzip.decompress(data).decode().splitlines()
    assert f'PLAY ["village_life", "{label}", "1800"]' in lines
    assert f"SURVEY_OK {count}" in lines and lines[-1] == "EXIT 0"
    events, positions = {}, []
    for line in lines:
        if line.startswith("EVENT "):
            row = json.loads(line[6:])
            assert row[0] not in events
            events[row[0]] = row
        elif line.startswith("SAMPLE "):
            tick, people = line[7:].split(" ", 1)
            assert int(tick) == len(positions)
            frame = {p[0]: (p[5][0] - CENTER[0], p[5][1] - CENTER[1]) for p in json.loads(people)}
            assert len(frame) == 40 and (not positions or frame.keys() == positions[0].keys())
            positions.append(frame)
    assert len(positions) == 1801
    return events, positions


def histories():
    v, positions = survey("rain", 100335)
    other, _ = survey("repeat", 101046)

    def rains(rows):
        return [(e[0], e[1]) for e in rows.values() if e[2] == "island.rain"]

    assert rains(v) == [(191, 20)] and rains(other) == [(265, 29), (430, 42)]
    assert not any(e[2].startswith("human.focus_") for e in other.values())
    center = dict(x_cm=CENTER[0], z_cm=CENTER[1])
    for key, t, kind, target in [(448, 48, "proposed", 65), (491, 48, "willing", 65),
                                  (504, 54, "arrived", 65), (511, 56, "built", 104)]:
        assert v[key][1:5] == [t, "human.focus_" + kind, [6, 11, 14], [target]]
        assert v[key][8] == center
    assert v[491][5] == [448, 449, 453, 455] and v[504][5] == [491]
    assert v[511][5] == [504] and v[511][7] == {"stones": 3}
    assert v[788][1:6] == [96, "human.focus_declined", [11], [65], [745]]
    assert tuple(positions[54][i] for i in (6, 11, 14)) == SLOTS
    log = checked(AUDIT / "candidate/d1-port/sacred_focus.log", "legacy").decode()
    old = json.loads(log.split("FIXTURE ")[1].split(" authority=")[0].replace('&"', '"'))
    assert "SACRED_FOCUS checks=122 failures=0" in log and "EXIT 0" in log
    assert (old["event_type"], old["tick"], old["parent_event_ids"]) == ("human.focus_built", 56, [476])
    assert (old["event_id"], old["targets"], old["actors"]) == (486, [105], [6, 12, 13])
    assert (old["facts"]["origin"], old["facts"]["site"], old["facts"]["object"]) == (176, 65, 105)
    assert old["location"] == center and old["state_deltas"] == {"stones": 3}

    # Project only the single verified Village Life run. No VIEW, claims or private reasons.
    visits = []
    for key, e in v.items():
        if e[2] == "human.focus_visited":
            assert e[4] == [104] and e[5][0] == 511 and e[8] == center
            arrival = v[e[5][1]]
            assert arrival[1:5] == [e[1] - 2, "human.focus_arrived", e[3], [65]]
            person, = e[3]
            visits.append((key, e[1], person))
    assert Counter(i for _, _, i in visits) == {6: 36, 11: 35}
    assert v[9303][1:5] == [1800, "human.focus_willing", [6], [65]]
    return visits, positions


# One illustrative plan anchored to Village Life / 65 / 511 / 104, branched after tick 320.
# These hypothetical public statements are neither game events nor a transcription.
VOICES = [(90001, 336, 11, "request"), (90002, 360, 6, "request"),
          (90003, 372, 7, "oppose"), (90004, 384, 14, "support")]
WITHDRAW = (90005, 396, 14, "withdraw")


def pair(visits, person, t, gap=GAP, through=None):
    """Prefer the most recent second visit, then the latest qualifying first visit."""
    prior = sorted({(at, key) for key, at, who in visits
                    if who == person and t - WINDOW < at <= t and (through is None or at < through)})
    for end, b in reversed(prior):
        for start, a in reversed(prior):
            if end - start >= gap:
                return a, b


def count_support(visits, voices, t):
    latest = {}
    for key, when, who, kind in sorted(voices, key=lambda row: (row[1], row[0])):
        if t - WINDOW < when <= t:
            latest[who] = (kind, when)
    backers = {i for i, (kind, _) in latest.items() if kind in ("request", "support")}
    pairs = {i: pair(visits, i, t, through=when) for i, (kind, when) in latest.items()
             if kind == "request"}
    qualified = {i: p for i, p in pairs.items() if p}
    return qualified, sorted(backers), len(qualified) >= 2 and len(backers) >= 3


def segment_distance(post, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    x, z = post[0] - a[0], post[1] - a[1]
    u = max(0, min(1, (x * dx + z * dz) / max(1, dx * dx + dz * dz)))
    return hypot(x - u * dx, z - u * dz)


def layout(frames):
    assert hypot(315, 195) < 400
    assert min(hypot(*p) - 15 for p in POSTS) >= 200

    def covered(half_width):
        return [abs(x) + 45 <= half_width and -145 + 45 <= z <= 195 - 45 for x, z in SLOTS]

    assert not any(covered(220))
    assert covered(315) == [True, False, True]
    # Straight chords between recorded positions. No pathfinding or occupancy claim.
    distances = [min(segment_distance(p, a[i], b[i]) for a, b in zip(frames, frames[1:]) for i in a)
                 for p in POSTS]
    assert min(distances) > 15 + 45
    assert min(segment_distance(SLOTS[0], a[6], b[6]) for a, b in zip(frames, frames[1:])) == 0
    return [round(x - 15) for x in distances]


def budget(home):
    # Only the starter household shares this accounting. Extra loose stock is a separate case.
    initial, yields, house, work, limit = 0, {301: 3, 302: 3}, 6, 4, 2
    if home:
        h = json.loads(checked(home, "home"))
        assert (h["loose_timber"], h["carry_limit"]) == (initial, limit)
        assert (h["home"]["required_timber"], h["home"]["required_work"]) == (house, work)
        assert {t["id"]: t["yield_timber"] for t in h["trees"] if not t.get("control")} == yields
        assert [t["id"] for t in h["trees"] if t.get("control")] == [303]
    remaining = initial + sum(yields.values()) - house
    timber, effort = 3, 2
    assert remaining == 0 and timber * 2 == house and effort * 2 == work
    loads = [min(limit, timber - i) for i in range(0, timber, limit)]
    assert loads == [2, 1] and sum(loads) == timber
    return remaining, loads


def flower(receipts, t):
    # One surplus flower 801 in Alder's hand, optional placement at visit 1899.
    # A duplicate copy of the same receipt is still only one transfer.
    placed = len({key for key, gift, visit, when in receipts if (gift, visit, when) == (801, 1899, 320)
                  and when <= t})
    wilted = int(placed == 1 and t >= 320 + 180)
    counts = (1 - placed, placed - wilted, wilted)
    assert min(counts) >= 0 and sum(counts) == 1
    return counts


def report(home):
    visits, frames = histories()
    rows = []
    for gap in (48, 96, 144, 192):
        first = [min(t for _, t, i in visits if i == who and pair(visits, who, t, gap)) for who in (6, 11)]
        rows.append([gap, *first, max(first)])
    assert rows == [[48, 128, 200, 200], [96, 176, 248, 248], [144, 224, 296, 296], [192, 272, 344, 344]]
    assert all(not count_support(visits, [], t)[2] for t in range(1801))
    prefix = [v for v in visits if v[1] <= 320]
    assert len(prefix) == 10 and prefix[-1] == (1899, 320, 6)
    yes = ({6: (1435, 1899), 11: (1316, 1781)}, [6, 11, 14], True)
    assert count_support(prefix, VOICES, 384) == yes
    assert count_support(prefix * 2, VOICES * 2, 384) == yes
    for statements, end in [(VOICES, 560), (VOICES + [WITHDRAW], 396)]:
        passing = [t for t in range(1801) if count_support(prefix, statements, t)[2]]
        assert passing == list(range(384, end))
        assert count_support(prefix, statements[::-1], end) == count_support(prefix, statements, end)
    one_each = [(655, 80, 6), (1067, 152, 11)]
    assert set(one_each) <= set(prefix)
    assert not count_support(one_each * 1000, VOICES, 384)[2]
    assert not count_support(prefix, [(90007, 140, 11, "request")] + VOICES[1:], 384)[2]
    assert not count_support(prefix, VOICES[:2] + [(90006, 384, 6, "request")], 384)[2]
    cases = [
        ("Visits alone", [], 384, (0, 0, False)),
        ("Two requests and an objection", VOICES, 372, (2, 2, False)),
        ("Open sides endorsed", VOICES, 384, (2, 3, True)),
        ("Iris withdraws", VOICES + [WITHDRAW], 396, (2, 2, False)),
        ("No withdrawal, last valid tick", VOICES, 559, (2, 3, True)),
        ("Fern loses the older visit", VOICES, 560, (1, 3, False)),
        ("All statements stale", VOICES, 744, (0, 0, False)),
    ]
    decisions = []
    for label, voices, t, expected in cases:
        requests, supporters, ok = count_support(prefix, voices, t)
        assert (len(requests), len(supporters), ok) == expected, label
        names = ", ".join(map(str, supporters)) or "none"
        decisions.append(f"| {label} | {t} | {len(requests)} | {names} | {'yes' if ok else 'no'} |")

    edges = layout(frames)
    extra, loads = budget(home)
    gift = [(90101, 801, 1899, 320)]
    assert flower([], 320) == flower(gift, 319) == (1, 0, 0)
    assert flower(gift, 320) == flower(gift * 2, 499) == (0, 1, 0)
    assert flower(gift * 2, 500) == (0, 0, 1)
    totals = Counter(i for _, _, i in visits)
    lines = [
        "# R3 · Evidence for a roof at Stone clearing", "",
        "## Recorded histories", "",
        "| Run | Rain event(s) | Built event → object | Builders | Completed returns |",
        "|---|---|---|---|---|",
        f"| Village Life through tick 1800 | 191 | 511 → 104 | 6, 11, 14 | {len(visits)} total, "
        f"{totals[6]} by 6 and {totals[11]} by 11 |",
        "| Village Life, repeat through tick 1800 | 265 and 430 | none | none | 0 |",
        "| Legacy Focus, build record only | origin 176 | 486 → 105 | 6, 12, 13 | outside this record |", "",
        "These tables omit private decision details. Decline 788 and willingness 9303 add zero visits. "
        "No public roof requests are supplied by these archives.", "",
        "## Proposed spacing on the recorded single-Rain route", "",
        "Earliest tick with a qualifying pair of visits per person in a 360-tick window. "
        "No gap produces a third returning visitor here. These are opportunities to ask.", "",
        "| Minimum gap | Alder 6 | Fern 11 | Both |", "|---:|---:|---:|---:|",
        *["| " + " | ".join(map(str, r)) + " |" for r in rows], "",
        "## Synthetic public decisions", "",
        "Use only the first ten visits through tick 320. The request pairs in event order are "
        "1316 and 1781 for Fern, 1435 and 1899 for Alder. No later visits are assumed. "
        "Eligibility says nothing about resources, safety or willingness to work.", "",
        "| Case | Tick | Qualified requesters | All supporters | Social test passes |", "|---|---:|---:|---|---|",
        *decisions, "",
        "Checked at every tick through 1800. The plan qualifies for 176 ticks (384–559) without "
        "withdrawal, or 12 ticks (384–395) if Iris withdraws. Neither interval promises a build.", "",
        "Duplicating the evidence leaves the result unchanged. A thousand copies of one visit per person, "
        "a request before the second visit and a third statement by the same speaker each fail. "
        "With no statements the social test fails at every tick from 0 through 1800.", "",
        "## Separate paper checks", "",
        "| Question | Result |", "|---|---|",
        f"| Wood after home 501 | 0 + 3 + 3 − 6 = {extra}. Control tree 303 stands. "
        f"Three genuinely spare units would travel as {loads[0]} + {loads[1]} at capacity two. |",
        "| Flower 801, held / placed / wilted | Without placement 1 / 0 / 0. With receipt 90101 "
        "at 320 and its duplicate by 499, 0 / 1 / 0. At 500, 0 / 0 / 1. |",
        f"| Post edges to sampled paths | Nearest distance {edges[0]} cm left and {edges[1]} cm right, "
        "rounded. A post at the west visit position would intersect a path. |",
        "| Under the roof | At 440 cm wide, no visit position fits. At 630 cm the west and east "
        "positions fit with a 45 cm test radius. "
        "The front position stays open to the sky. |", "",
        "Geometry uses straight segments between 1,801 consecutive samples of 40 people "
        "on the single-Rain route. This is a screen for obvious conflicts. "
        "The current clearing rule would still reject extra presences. "
        "No new routing, play session, stock transaction, save or render was tested.", "",
        "## Input SHA-256", "",
        "Raw archive bytes, LF for text. The home digest applies to the optional full comparison.", "",
        *[f"- {name} · `{digest}`" for name, digest in DIGEST.items()],
    ]
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--home", type=Path, help="also verify the pinned first-home.json")
    parser.add_argument("--write", action="store_true", help="regenerate R3 evidence after review")
    args = parser.parse_args()
    result = report(args.home)
    if args.write:
        OUT.parent.mkdir(exist_ok=True)
        OUT.write_bytes(result.encode())
    elif OUT.read_text(encoding="utf-8") != result:
        raise SystemExit("Unexpected R3 evidence difference")
    print("PASS R3", "pinned home" if args.home else "home excerpt", sha256(result.encode()).hexdigest())
