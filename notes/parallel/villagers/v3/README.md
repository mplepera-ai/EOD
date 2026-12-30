# V3 · Working together on the first home

[Watch the last log at 4×](crew.mp4) · [Follow both workers](workers.csv) · [Check the receipts](receipts.csv) · [Run it yourself](../HANDOFF.md) · [Checksums](SHA256SUMS)

The forester can leave a half-cut tree for a meal. If the forester returns, only the remaining strokes are needed. If someone else takes over, they wait for the release, obtain their own permission and walk to the cut. The carrier keeps custody of a load through a rest or a closed path.

**Try it in Godot 4.7.2.** Open `game/project.godot`, select [people_demo.tscn](../../../../game/prototypes/eod_agents/people_demo.tscn) and press **F6**. Choose **Crew** or press **K**. The village clock pauses. Select **Last log**, then drag near tick 64. Both people have arrived. Check the plot and the two claims as the replies come in. Use **← / →** for event times, **Space** for playback, **1× / 4×** for speed, **R** to restart and **K** or **Esc** to return. The [entry screen](entry.jpg) and a [smaller window](approach-small.jpg) show both sizes tested.

![Two workers at different sides of the stump with one loose log](last_log.jpg)

## What the crew does

In the shared [first-home example](../../../../game/prototypes/eod_agents/first-home.json), household 101 lacks a shelter place. Plot 501 needs six logs. Only trees 301 and 302 are marked for the crew. Each yields three. Worker 201 cuts, worker 202 carries up to two at a time. The carrier can start while the forester is still cutting the second tree.

| Case | What to look for | End tick | At plot |
|---|---|---:|---:|
| [Supply](supply.jpg) | At tick 13 the first cut is confirmed. At 21 the carrier has two logs. The second tree falls at 22. Four deliveries bring 2, 1, 2 and 1. | 72 | 6/6 |
| [Last log](last_log.jpg) | Both workers reach the last log. The forester stands down when refused. The carrier collects it once. | 74 | 6/6 |
| [Meal](meal.jpg) | At 11 the forester needs food. Release 803 saves two strokes at 12. The forester reaches the table at 21, eats at 24, returns under claim 702 at 33 and finishes at 35. | 94 | 6/6 |
| [Rest](rest.jpg) | At 21 the carrier needs a break with two logs. The carrier reaches the mat at 24, rests until 27 and delivers both at 31 under claim 708. | 75 | 6/6 |
| [Shortage](shortage.jpg) | Tree 302 is refused at 15. The carrier finishes the first tree’s loads and waits for supply. Nobody cuts control tree 303. | 42 | 3/6 |
| [Blocked path](blocked.jpg) | The carrier holds position and both logs at ticks 24–27. Travel resumes at 28 on the original claim. | 76 | 6/6 |
| [Relief](relief.jpg) | The forester leaves halfway. After release at 12, the carrier receives claim 703 at 14, arrives at 19 and finishes just the two remaining strokes at 21. The forester returns for tree 302. | 76 | 6/6 |

These are **supply** results. Cutting strokes measure time at a tree. The plot still requires installation and four units of construction work. No shelter or occupancy is awarded here.

### Follow the sixth log

| Tick | Evidence in the Last log case |
|---|---|
| 57 | Receipt 817 brings the total to five. Both workers ask to approach the last log. |
| 59 | Permissions 712 and 713 allow travel with zero pickup rights. |
| 61, 64 | The forester arrives at (1110, 300) cm and the carrier at (945, 385) cm. Both request the same unit at 64. |
| 66 | Decision 37 is refused with “The carrier holds the last log. Stand down.” Decision 38 receives claim 715 for one. |
| 67 | Receipt 820 moves log 302-3 from the stump into the carrier’s custody. |
| 73, 74 | The carrier reaches the plot’s unload point at (285, 365) cm. Receipt 821 transfers the log one tick later. |

The [full trace](traces.jsonl.gz) holds one JSON object per case. In `events`, find `op = propose` for the need, offered task, ranking, selection and reason. Follow the decision ID to the reply, arrival and receipt or refusal. In `frames`, check both positions, activity, pressure, cargo and supply at each tick. Sequence and claim IDs are local to a case. In [receipts.csv](receipts.csv), the before and after columns refer to the indicated source. Use `source_parent` for the prior receipt on that source and `arrival_event` for the worker’s arrival. The plot total across both trees is in each frame.

## Meals and rest take priority

Return to the village and press **C → Meals and rests**. In the first window find Corin. Rest and a visit with Dawn both scored 19. Even though the seeded preference favored a visit, Corin keeps the rest and Dawn keeps the meal.

![Corin keeps a rest and Dawn keeps a meal](priority-small.jpg)

A confirmed meal or rest always takes precedence over company. With no booking, an unmet need blocks an optional visit without creating a reservation. The threshold comes from the existing daily routine, 1,000 hunger points or 800 fatigue points. An immediate repeat restriction cannot make the need disappear. A visit requires both people to be available and willing. The [policy](../../../../game/prototypes/eod_agents/care_priority.gd) keeps the unmodified ranking available for comparison.

| Recorded opportunities through tick 1,800 | Meals | Rests | Also had a visit option | Preferred visiting | Displaced by visiting |
|---|---:|---:|---:|---:|---:|
| Quiet | 1,124 | 944 | 766 | 744 | 0 |
| Rain | 1,123 | 947 | 708 | 677 | 0 |
| Total | 2,247 | 1,891 | 1,474 | 1,421 | 0 |

In 366 Quiet pairs and 329 Rain pairs **both** preferred visiting. All 4,138 scheduled choices retained their service. [Individual decisions](priority.csv) include event, person, partner, raw preference and schedule. This compares the proposed schedule against the recorded village. It does not establish that every person reached a table or bed. The two-person cases separately check receipt timing. Hunger falls from 1,900 to 700 only at the meal receipt. Fatigue falls from 1,500 to 500 only after the rest.

## What the checks establish

- [Seven scenarios](summary.csv) produced 277 ordered events and 82 receipts over 509 elapsed ticks. The [independent audit](../audit_crew.py) checked 516 snapshots including the seven starts. It found **zero early work and zero stock changes without a matching receipt**. Each harvested log has one location at every tick. A claim adds no stock.
- [Crew checks](crew.txt) cover early, duplicate, wrong-place, stale, missing and expired responses, carrying capacity, approach-only permissions and release. If the mat is missing or the claim expires in transit, the run stops with cargo accounted for. No automatic renewal or rerouting is assumed. Break controls test 999/1,000 hunger and 799/800 fatigue. Social controls include a free pair, one-sided interest and a return to company after needs are met.
- Both people start at the fixture positions. The prototype uses distinct work points and routes. Per-second movement is capped at 137 cm for the forester, 154 cm for the carrier and 115 cm with a load. Closest separation was 100 cm, including linear movement between samples. That result covers these routes only.
- [Two fresh runs](replay.txt) reproduced the decisions, positions, receipts and [priority checks](priority.txt) byte for byte. [Control checks](controls.txt), [Mobile screenshots](capture.txt) and the [20.5-second clip](clip.txt) exercise the scene. [Development findings](attempts.txt) and the [handoff](../HANDOFF.md) include the remaining inherited failure.

### What was simulated

[The crew planner](../../../../game/prototypes/eod_agents/crew_run.gd) evaluates one role-specific invitation against idle, waits for a response and walks to an access point. The coverage and last-log invitations, mat, short interruptions, pressure changes and two-tick replies are controlled inputs. No reviewed resource adapter was available for this run. [Fixed replies](../../../../game/prototypes/eod_agents/crew-replies.json) specify the accepted and refused requests, including the winner. They do not establish a live tie-breaking rule. [The reader](../../../../game/prototypes/eod_agents/crew_records.gd) advances a fixed observation only for the matching valid receipt. Timber receipt indices point to per-tree snapshots. Meal counts refer to portions.

The building session retains ownership of actual claims, harvests, transfers and site state. The production allocator, original history, saves, benchmark and world are unchanged. Live arbitration, construction, reload in transit and longer-term welfare remain outside this test.
