"""R4 paper layout. Compare rectangles with pinned site circles and archived movement."""
from hashlib import sha1
from math import cos, hypot, sin
from pathlib import Path

ROOT = Path(__file__).resolve().parents[4]
# Dimensions below are transcribed from these revisions, in integer centimetres.
SOURCES = {
    "game/app/gameplay/starting_island.gd": "5731df5b2968a58d9deb5d2b6828356034050f7e",
    "game/simulation/humans/settlement_routine.gd": "4277c33e9a59968daefc5daba2cc070959d7715b",
    "game/simulation/humans/field_response.gd": "9551f519c7ebaa842798607058779ffb67415527",
    "game/simulation/environment/dry_spell.gd": "1988861cdeb1f41fa5107eaa1d584bd4d800f7c0",
    "game/simulation/humans/sacred_focus.gd": "c437fb3868e9fcf123fe4971a31527aca6a2368a",
    "game/preview/valley.gd": "61aa8e8e4649e31532fb07ed8c29f99afbf72ad6",
}
ROOF = (-3780, -80, -3020, 400)  # left, near, right, far
AISLE = (-3840, 80, -2760, 240)
STOCK = (-2950, -130, -2830, -10)
AREA = (ROOF, AISLE, STOCK)
SITES = [(-3400, -600, 400), (-4500, 0, 600), (-1260, 480, 200),
         (-2000, -1000, 1100), (0, 1000, 1100), (2000, -1000, 1100)]
SITES += [(sx*x, sz*z, r) for sx in (-1, 1) for sz in (-1, 1)
          for x, z, r in [(2500, 2200, 1800), (820, 2250, 230), (1500, 2140, 230)]]


def margin(rect, circle):
    l, n, r, f = rect
    x, z, radius = circle
    return hypot(max(l-x, x-r, 0), max(n-z, z-f, 0)) - radius


def crowns():
    # Only the large trees in preview/valley.gd. Their widest tier bounds each crown.
    for i in range(52):
        angle, radius = i * 2.39996, 3900 + i % 6 * 300
        x, z = sin(angle)*radius, cos(angle)*radius
        if not (1800 < abs(x) < 3900 and abs(z) < 3400):
            yield x, z, (230 + i % 5 * 42) * 0.8


def overlaps(a, b, rect):
    # Conservative box around the full straight segment plus 45 cm on each side.
    l, n, r, f = rect
    return (min(a[0], b[0]) <= r+45 and max(a[0], b[0]) >= l-45 and
            min(a[1], b[1]) <= f+45 and max(a[1], b[1]) >= n-45)


def check(r3):
    for path, expected in SOURCES.items():
        data = (ROOT / path).read_bytes().replace(b"\r\n", b"\n")
        assert sha1(b"blob %d\0" % len(data) + data).hexdigest() == expected, path
    assert SITES[0][:2] == r3.CENTER and len(SITES) == 18
    assert margin(ROOF, SITES[0]) == 120
    assert margin((-3780, -240, -3020, 240), SITES[0]) == -40
    assert margin((-4100, -80, -3340, 400), SITES[1]) == -200
    gaps = [min(margin(box, site) for site in SITES) for box in AREA]
    assert min(gaps) >= 45 and min(margin(box, c) for box in AREA for c in crowns()) >= 45
    posts = [(x, z, 15) for x in (-3740, -3515, -3285, -3060) for z in (-40, 360)]
    people = [(x, z, 45) for x in (-3630, -3400, -3170) for z in (25, 295)]
    circles = posts + people
    for i, (x, z, radius) in enumerate(circles):
        assert ROOF[0]+radius <= x <= ROOF[2]-radius and ROOF[1]+radius <= z <= ROOF[3]-radius
        assert margin(AISLE, (x, z, radius)) > 0
        assert all(hypot(x-u, z-v) > radius+w for u, v, w in circles[:i])
    assert STOCK[3] < AISLE[1] and STOCK[0] > ROOF[2]
    assert AISLE[3] - AISLE[1] == 160
    assert overlaps((-3900, 160), (-2700, 160), ROOF)  # deliberate crossing
    for label, count in [("rain", 100335), ("repeat", 101046)]:
        _, frames = r3.survey(label, count)
        # R3 positions are offsets from the clearing. Convert back before comparison.
        frames = [{i: (x+r3.CENTER[0], z+r3.CENTER[1]) for i, (x, z) in frame.items()} for frame in frames]
        for a, b in zip(frames, frames[1:]):
            for i in a:
                assert not any(overlaps(a[i], b[i], rect) for rect in AREA), (label, i, a[i], b[i])
        assert (len(frames)-1)*len(frames[0]) == 72000
    return tuple(round(gap) for gap in gaps)
