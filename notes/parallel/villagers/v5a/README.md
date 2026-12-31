# V5a · What happened to Alder’s place at the table?

**Alder finished setting the extra place at tick 7.** At tick 12, the Walking study still shows Alder on the way. Its simulated walk reaches the table at 23 seconds, past the 12-second limit. The original simulation already recorded the extra place. Switching to Original shows Alder at home.

[Before](before.jpg) · [Walking after the fix](alder.jpg) · [Original](original.jpg) · [Small window](small.jpg) · [Actual receipts](receipts.jsonl) · [Handoff and reproduction](../HANDOFF.md)

![Paused at 12 seconds. Alder is outbound. A separate Walking estimate reads Late, limit 12 seconds.](alder.jpg)

## Three trips with the same limit

Run [people_demo.tscn](../../../../game/prototypes/eod_agents/people_demo.tscn) with **F6**. Stay on Quiet, pause at **012 s** with **Space** and use **Tab** to switch views. Alder starts selected. Use the arrows beside the name to inspect Moss and Dara. The [probe](../inspect_v5a.gd) stops on the exact tick.

| Villager and decision | Walking estimate at 12 s | Projected arrival | Original arrival | Actual completion |
|---|---|---:|---:|---|
| [Alder](alder.jpg) · 46 · Set another place | Late · limit 12 s | 23 s | Tick 4 | Receipt 86 at tick 7 added one place |
| [Moss](moss.jpg) · 58 · Rest | On time · 11 s | 11 s | Tick 5 | Receipt 93 at tick 8 changed `energy_bps` from 1900 to 900 |
| [Dara](dara.jpg) · 49 · Eat | At expiry · 12 s | 12 s | Tick 4 | Receipt 89 at tick 8 changed `hunger_bps` from 2100 to 900 |

The [pinned inspector](before.csv) appended “Lease expired” to all three movement descriptions. It only checked the clock. The [corrected inspector](after.csv) labels the estimate separately and compares the outward arrival with the borrowed limit. A return trip cannot turn an on-time arrival into a late one. Original, idle actors and the end of the sample show no estimate.

The [panel](../../../../game/prototypes/eod_agents/panel.gd) reads the selected actor’s displayed decision. Playback prepares one interval ahead, so the latest walker record can already belong to the next task. At tick 11 Dara still sees “Limit at 12 s”. At tick 22 Alder still sees “Late · limit 12 s”. The panel first shows “Late arrival · 23 s” at tick 23. It never reads future completion events to predict success.

## How the result was checked

- The test matches each dated `human.task_completed` event by actor, action, decision and parent event. It checks the arrival, state change and completion tick against a fresh, unprojected Village Life session stopped at tick 12. Pausing and toggling preserve the source snapshot, both samples and the trip records. [Headless comparison](full.txt) · [Before render](before-mobile.txt) · [After render](capture.txt)
- On Quiet and Rain the test compared both views for all 40 people at ticks 0–119. All **19,200** inspections passed, including 3,124 active estimates on Quiet and 3,194 on Rain. Expected results came from [V1 trips](../v1/trips.csv). Five inspections covered the interval before a job changed. [Earlier failures and negative control](attempts.txt)
- In the original [V1 summary](../v1/summary.csv), 69 of 117 Quiet arrivals and 71 of 120 Rain arrivals were late in the Walking study. Five and nine respectively arrived exactly at expiry. Those counts still describe the study. They do not count failed tasks in the simulation.
- The captured [Original frame](original.jpg) matches the V5 archive’s frame byte for byte on this renderer. The rendered and headless runs produced identical inspection rows for each revision. All four runs produced identical receipts. [Checks and SHA-256 digests](checks.txt)

## Replay on [8b9e45a](https://github.com/mplepera-ai/EOD/commit/8b9e45a1afb458a4ffd258de5107d405a62a8873)

| Run | Files matched against pinned evidence | Result |
|---|---:|---|
| [V1 movement](v1.txt) | 10 | Both routes, 1× and 4×, both frame rates, 1,108 trip records. Four raw job and motion hashes also matched. |
| [V2 decisions](v2.txt) | 12 | Replay, 40 choice cases, 30,003 sensitivity inputs and both legacy state digests matched. |
| [V3 cooperation](v3.txt) | 5 | Repeated crews and receipts matched. Meal and rest priority checks passed. |
| [V4 households](v4.txt) | 11 | Repeated both schedules. Audit covered 144,000 person-ticks with no double booking or visit across a need threshold. |
| [V5 stress](v5.txt) | 8 | Normal and reversed bids agreed on all 32 runs. Each audit covered 576,000 person-ticks, 24 crop calls, 72,000 public samples and six negative controls. |

[All 46 comparisons](matched.sha256) passed. The uncompressed V5 stress trace matched the pinned trace in both orders, SHA-256 `9768df7b0c3d877dc4ff514fbabe16858c3da947c1bcc910b0d96277b68ca42e`. Repeating the [timber reconciliation](../v5/balance.md) on the new traces matched the archived CSV over 57,632 boundaries.

[Village Life](1e-1b.txt) and [Village Book](1e-2.txt) passed 258 and 127 checks. [Separate write and read processes](offers.txt) passed at ticks 12, 24 and 96. The [project suite](suite.txt) returned its expected exit 1. P1A3 expects the gameplay shell as the project entry point. The project still launches the Android benchmark. One check failed out of 5,179, with the same PASS, FAIL, SUMMARY and EXIT lines as [V5](../v5/suite.txt).

These checks cover the prototype and its existing fixtures. Player comprehension, physical devices and integrated construction and resource behavior remain outside this test. [Evidence manifest](SHA256SUMS)
