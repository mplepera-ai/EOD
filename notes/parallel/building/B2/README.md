# B2 · Six logs for plot 501

[Watch the 34-second Mobile capture](site-supply.mp4) · [Run the prototype](../HANDOFF.md) · [Review the tested source](https://github.com/mplepera-ai/EOD/tree/a8b792d4c672ca25414fa512692a0a36cacdbbb3/game/prototypes/eod_build)

The plot starts this chapter with two logs. One more is lying at stump 301. Worker 201 cuts tree 302 to cover the three-log shortage. Both workers then request the last log from 301. Watch the task owner in the upper left when 201 misses the shift, then watch the carried count when the route closes.

![Worker 202 stays with the two logs while the route is blocked. One loose log and three delivered logs account for the rest.](blocked-haul.png)

The plot finishes with **six distinct logs**, zero loose, zero carried and zero reserved. Tree 303 remains standing. The stock is available for a future build. No timber has been installed and no shelter has been awarded.

## Follow a log

Numbers in the middle columns are receipt IDs. The [per-log table](timber.csv) gives the actors and transfer ticks. The [ordered receipts](receipts.jsonl) include all ten events from the [first delivery](../B1/README.md).

| Logs | Harvest | Claim | Pickup | Carrier | Delivery | Tick | At plot |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 301-1 and 301-2 | 5 | 6 | 8 | 202 | 10 | 33 | 2 |
| 301-3 | 5 | 17 expired, then 22 | 24 | 202 | 26 | 80 | 3 |
| 302-1 and 302-2 | 16 | 27 | 29 | 202 | 33 | 113 | 5 |
| 302-3 | 16 | 34 | 37 | 201 | 39 | 133 | 6 |

At each event, harvested timber equals loose stock plus cargo plus site stock. Both installation and loss stay zero. Reserved logs are counted inside loose stock. A denial, timeout, handoff or blocked route cannot increase the total.

## V · Task offers, selection and arrival

[Task samples](tasks.jsonl) contain five awards and two refusals. Match each row to the ledger by receipt ID. Every award includes the offer, timing estimates and ordered fixture decisions. On a refusal, `worker` is the unsuccessful bidder and `claim` identifies the existing winner. The refusal points to the award. The next operational event also points to the award.

- Task 603 opens when receipt 11 reports a shortfall of three. Worker 201 fells tree 302 after three strokes. The offer counts one tree. The harvest transfers three timber into loose stock.
- Task 604 offers one log, 301-3. At tick 45, estimated arrivals are 49 for 201 and 55 for 202. Receipt 17 awards the claim to 201. Receipt 18 denies 202. A missed shift at 46 leaves the log reserved until tick 53. Receipts 20, 21 and 22 expire, hand off and reclaim that same log on separate ticks. Worker 202 arrives at 65 and collects it at 66.
- Task 605 sends 202 to stump 302. After pickup at 93 the collection right is closed. The old deadline at 96 has no power over the cargo. Receipt 30 stops travel at tick 98. The two logs stay with 202. Receipt 31 grants a new travel permit at tick 102. The worker reaches the plot at 112 and unloads at 113.
- Task 606 lets both workers compete again. Worker 201 wins the remaining log and delivers it at 133. The task closes.

The adapter is scripted. Each straight leg uses integer centimetres and a whole-tick distance ceiling at 60 cm empty or 45 cm carrying. The arrival report takes at least one tick. A claim allows the approach, service and two grace ticks. Expiry is the first invalid tick. The offer itself is valid for the next command revision. Ties go to the lower worker ID. Read the actual travel leg from the arrival receipt, including its start, end and progress. No V selection or pathfinding code runs here.

## F · Restart proof

The [checkpoint description](restart.json) records tick 95, step 2 of 14, worker 202 at (871, 397) cm, claim 27 closed, pickup and permit 29, logs 302-1 and 302-2 in hand, 302-3 loose and three logs delivered.

The writer continues from the original run. A new process restores a detached packet into a fresh run. It never executes the earlier commands. The [uninterrupted trace](continuous.jsonl) and [restored trace](restarted.jsonl) have 39 identical rows spanning ticks 95–133. Each row includes a SHA-256 of the clock, full state, receipt graph, command retry records, fixture hash, packet format and current causal parent. The restored process compares every row byte for byte before exiting.

[Writer and reader output](restart.txt) · [Boundary checks](boundaries.md) · [Focused tests](test-supply.txt) · [File checksums](checksums.sha256)

The binary is temporary and reproducible with the [handoff commands](../HANDOFF.md). This same-engine test uses a trusted control digest and the existing storage envelope. It provides no game save format, migration, untrusted import path or cross-version guarantee. All samples come from the tested code linked above and are published together in the B2 notes commit.
