# V5 · What happens when the village has to choose?

At West Ridge, Alder and Juniper have just met when the first row starts wilting. They leave together. Alder gets water. Clover tends the watered row, while Dara and Holly take the second call. Later a support slips. Elio leaves the frame to carry water and Gale takes over the remaining work. **No player orders were issued.**

[Watch 37 seconds](trials.mp4) · [Try the controls](../HANDOFF.md) · [Every decision in the incident log](decisions.csv) · [40 villagers in eight trials](people.csv) · [Evidence hashes](SHA256SUMS)

![Fern takes both logs around the closed crossing](ford.jpg)

## Eight runs with the same 40 people

Four households of ten each use an independent copy of the first-home exercise. Each case covers 1,800 ticks, or six complete days plus 72 ticks per person. The clock, starting positions, names, preferences, watch rotation and normal duties are fixed across comparisons. All trials use dry weather. A case changes public events and test supplier replies. The scheduler chooses the workers, routes, substitutions and visits. The simulated crop calls have a water and a tending step. Their completion does not measure harvest yield.

| Trial | What happened without a player | Home finish ticks in household order |
|---|---|---|
| Quiet | All four crews completed six delivered and installed logs and four work units. | 319 · 695 · 1,008 · 1,338 |
| Shortage | Tree 302 was removed before its cut. Three logs arrived, two went into the frame, and the remaining log stayed on site. Nobody cut tree 303. | All four held at frame |
| Bridge | The crossing closed as the first two logs came into the carrier’s custody. The carrier used the ford. Another load from that tree waited for reopening. | 321 · 682 · 1,017 · 1,342 |
| Relief | A support slipped five ticks into twelve ticks of work. After six ticks of repair, a different worker approached and finished the last seven. Each frame advanced once. | 320 · 671 · 1,018 · 1,398 |
| Crops | Two calls arrived three ticks apart in each household. All eight rows received both services. | 363 · 647 · 992 · 1,334 |
| Shrine | The shrine and home were requested together. Six logs sufficed only for the home. The unfunded proposal changed no schedules, work orders, stages or relationships compared with Quiet. | 319 · 695 · 1,008 · 1,338 |
| Surplus | A separate three-log cache and an assumed safe work point allowed four roofs after the homes. | 319 · 695 · 1,008 · 1,338 |
| Combined | Two early crop calls, a detour, interrupted work, another call, a 60-tick timber hold and a fourth call at home completion. Separate spare logs stayed available until crops and housing were secure. | 423 · 742 · 1,069 · 1,439 |

[Full results](results.csv) use West Ridge, East Orchard, South Meadow and River Bend in that order. A diversion can change later bids, travel and shift availability in either direction. The earlier East Orchard finish in Bridge is one example. The times are individual replays, not average effects.

### When supply never returns

The four permanent holds began at ticks 148, 549, 863 and 1,197. The original requests stayed open with a recorded reason for 1,652, 1,251, 937 and 603 ticks. Nobody held a station or a job slot waiting for a tree. The households completed 289, 227, 174 and 110 other jobs after the respective losses. In Combined, the test supplier cleared the original request after 60 ticks. The worker still had to get there and cut the tree. No new timber arrived with the notice.

[Permanent shortage at West Ridge](shortage.jpg) · [Supply changes](balances.csv) · [How the balance was checked](balance.md)

### Four routes through the combined trial

| Household | Loaded detour begins | Frame interrupted → relief assigned | Responders to 4 alerts | Longest alert | Home ready | Last row safe | Shrine roof |
|---|---:|---:|---:|---:|---:|---:|---:|
| West Ridge | 111 | 139 → 149 | 6 | 50 | 423 | 452 | 612 |
| East Orchard | 439 | 472 → 485 | 6 | 54 | 742 | 771 | 894 |
| South Meadow | 789 | 815 → 837 | 7 | 52 | 1,069 | 1,098 | 1,229 |
| River Bend | 1,143 | 1,171 → 1,177 | 7 | 70 | 1,439 | 1,472 | 1,619 |

[Every crop call](crops.csv) includes the alarm, first assignment, delivery, second assignment and finish. Of 24 calls across the two crop trials, 22 had different people carry and tend. Reed at 472 and Elm at 1,069 could continue immediately. No alternative neighbor won the tending job at those ticks. All 24 finished in 28–70 ticks.

**Watch the handoff.** Run the direct scene, press **S**, and use the event buttons. The map and ledger show the current tick. Decisions show the most recent four entries. At East Orchard tick 742 five events coincide. The ledger shows the completed home, and [the ordered log](decisions.csv) preserves all five. Switching tabs keeps the same cursor. Use the map or the arrows beside the name to inspect someone else.

[Visit recalled at 44](recall.jpg) · [Gale takes over at 149](relief.jpg) · [Crops take priority at 423](hold.jpg) · [Roof at 612](roof.jpg) · [South Meadow at 832×468](repair-small.jpg)

## Who goes first?

1. Apply due care and previously confirmed service. Meals and mat rests get seats first. Anyone still waiting stays out of job and visit selection. The rotating watch preserves a sleep window for each person. An accepted trip or job can finish before care. It cannot be replaced with a visit while a need is due.
2. For free, eligible workers, tend an already watered emergency row, then take the oldest urgent delivery. Prefer a different neighbor for the follow-up, then someone with fewer previous emergency assignments. Keep the ordinary score and deterministic tie-breaks visible. A worker can continue if help is unavailable.
3. After 48 ticks a waiting ordinary request can pass a fresh routine water job. Emergency work remains ahead. Normal work weighs travel, trade, duty, time since work and repetition. People who lose one bid can still take another job that tick.
4. If help is needed and an eligible pair is already talking, both can end the conversation where they stand. Five visits ended this way. No social relief or completed visit was recorded for either participant. Walkers still approaching a meeting keep their position and route. New invitations wait until the last emergency row is tended.
5. Before either neighbor accepts a visit, forecast both walks, any wait and the entire conversation, including the last pressure pulse. Reject the pair if either needs food, rest or sleep. An unfunded shrine request has no claim on the home’s timber.

### Care and fair access

The [independent reconstruction](audit.txt) checked **576,000 person-ticks**. Across eight trials, villagers completed 9,342 meals, 5,641 rests on mats, 3,079 sleep segments and 1,302 mutual visits. **Zero visits crossed either participant’s meal or rest threshold.** Everyone slept on each of the six complete days in each case. Every villager finished 21–46 jobs per case, covering 11–38 jobs for someone else. Nobody took more than three individual emergency assignments in one case.

Care takes time. The longest completed meal took 35 ticks from need to relief. The longest completed rest took 39. In Bridge, Reed needed rest at 564, finished cutting at 575, ate by 592 and finished resting at 603. In Combined, Una needed rest at 1,764, finished a repair, ate and waited one tick for a mat. She was still resting at 1,800. Her scheduled finish at 1,802 earns no credit in this sample. [Individual records](people.csv) include every pending need. At cutoff, 120 of 320 person-runs had at least one need due, including 13 of 40 in Combined.

The [queue report](queue.csv) includes every emergency, cancellation, unfinished job and wait of at least 24 ticks, measured from posting to assignment or cutoff. All 298 waits reaching that threshold have recorded causes. The longest assigned wait was for linen in West Ridge. The crew was occupied or protecting time for care from 153 to 241. Clover delivered the linen at 271. River Bend’s second urgent water request waited from 47 to 73 for the station and until 81 for a worker. Willow delivered at 98. Ivy finished tending at 117.

All trials together produced 10,611 completed work requests. Another 130 were active and 23 were unassigned at cutoff, including the four permanent timber holds. The other 19 had waited at most four ticks. Eight cancelled frame jobs were replaced. The audit uses 96 ticks for assigned wait and alarm completion and 48 for care as regression limits for this fixture. They are not promises under arbitrary future loads.

## Failures and replay evidence

No unexpected scenario failure or divergence was observed in the final runs. Every fresh replay reversed the incoming bids before sorting. The raw traces, including all 86 priority contests, and every generated report matched byte for byte. The assignment control also pits emergency water, an aged mill job and routine water against one another for one available worker.

The following deliberate errors were injected separately into copies of the West Ridge combined trace. Each control had to fail for the expected reason at the expected tick. [Control results](controls.csv) · [Development issues](attempts.txt)

| Injected error | First bad tick |
|---|---:|
| Credit one side of an interrupted visit | 44 |
| Reverse the first emergency ranking | 44 |
| Send both logs across the closed crossing | 111 |
| Credit the cancelled frame | 139 |
| Erase the reason for the timber wait | 221 |
| Start the shrine during the final crop alarm | 423 |

The inherited project suite still fails one launcher expectation, P1A3. It checks the configured main scene before simulation, so it has no failing simulation tick. [Suite log](suite.txt) · [Reproduction and review gates](../HANDOFF.md)

[Full schedules and receipts](stress.jsonl.gz) · [Public animation trace](motion.csv.gz) · [Capacity, cancellation and recovery requirements](EXCHANGE.md) · [Engine probes](probe.txt) · [Fresh process comparison](replay.txt)

These are bounded detached household simulations. The exercise uses a fixture route, test supplier replies and a hypothetical shrine location. It neither installs a production building nor changes live claims, household allocation, belief, storage or saves. No cross-household labor market, free-form pathfinding, damage model, yield simulation or indefinite shortage recovery was tested.
