# V5 · Handoff to graphics, construction and foundation

The [scheduler](https://github.com/mplepera-ai/EOD/blob/19d94fece295d2b8470a777f132fb940a70c0191/game/prototypes/eod_agents/crisis_run.gd) and [test yard](https://github.com/mplepera-ai/EOD/blob/19d94fece295d2b8470a777f132fb940a70c0191/game/prototypes/eod_agents/crisis_yard.gd) use the V5 code revision. Evidence belongs to the separate notes commit containing this file. These are proposed requirements for review. No new production types, claims, saves or integration were introduced.

## G · Public playback

Use [motion.csv.gz](motion.csv.gz) for the **Combined** trial. It contains 72,000 samples, one per actor and integer tick from 0 through 1,799. The cutoff at 1,800 is a boundary only. Rows are grouped by ward and actor, then tick. For a frame, group on ward and tick. Order numbers are local to a case and ward. The public file excludes needs, traits, opinions, remembered contacts and private motivations.

| Columns | Interpretation |
|---|---|
| `tick ward id name x_cm z_cm` | Actor and position at the start of the interval, rounded to whole centimetres. Absolute X and Z include the ward’s commons origin. Positive Z points down in the inspector. Y and facing are absent. |
| `action phase order partner` | Scheduled activity and current leg. Zero means no order or no partner. A conversation walks, waits for the other arrival if needed, then visits. Waits and supplier replies are stationary. |
| `cargo units` | A completed pickup stays with the carrier through unloading service. The following tick boundary releases it. Empty cargo has zero units. Water and linen use one unit. Timber has one or two. |
| `home_delivered home_fitted home_work` | Cumulative delivery, installation and confirmed labor. Stage order is plot, frame, walls, roof, fitted. The last labor unit adds no logs. |
| `shrine_delivered shrine_fitted shrine_work` | Separate cumulative values. After 2 + 1 logs, two posts use two units, then the roof uses one. No housing benefit. |
| `crop_risk bridge_closed site_closed tree_hold` | Public flags for unresolved rows, the closed haul edge, the unsafe frame and tree 302’s temporary hold. |

The ten people in a ward share the same stage values. Read those values once per frame. Interpolate only adjacent positions for the same actor. Take action, partner, load and stage from the current tick. Do not invent events at the sample end. For a replay revision, key each new stage by the receipt order in the [incident log](decisions.csv). Multiple events can share a tick. Use `seq` to preserve their order. The [balance check](balance.md) independently compares every timber load and stage in the public trace.

| Ward | Origin in cm | First two-log detour | Home ready | Shrine roof |
|---|---|---|---:|---:|
| 0 · West Ridge | −2500, −2200 | Fern at 111 | 423 | 612 |
| 1 · East Orchard | 2500, −2200 | Kit at 439 | 742 | 894 |
| 2 · South Meadow | −2500, 2200 | Zinnia at 789 | 1,069 | 1,229 |
| 3 · River Bend | 2500, 2200 | Olive at 1,143 | 1,439 | 1,619 |

The path closure affects the designated 301-to-501 haul edge only. In local centimetres, Fern takes two units at (900, 0), passes the ford at (650, 370) at 117 and reaches (200, 400) at 124. Both stay in her custody until 127. The gate at (550, 200) reopens at 147. Straight walking legs elsewhere are schematic. Overlapping tokens are possible. The [G5 access proposal](https://github.com/mplepera-ai/EOD/blob/e0d7508311bc78bd5355b531b4031f0163cf8ea6/notes/parallel/graphics/G5/README.md#for-construction-and-movement-review) and its [anchors](https://github.com/mplepera-ai/EOD/blob/e0d7508311bc78bd5355b531b4031f0163cf8ea6/game/prototypes/eod_visual/sanctuary/anchors.json) use a different site. Do not overlay V5’s local shrine point there or infer clearance for cargo.

## B · Capacity, custody and cancellation

The [B3 handoff](https://github.com/mplepera-ai/EOD/blob/42f10321bfab0f797fe86a74de6ec9eeebcd22f0/notes/parallel/building/HANDOFF.md) demonstrates a separate scripted crew, construction and move-in. A future supplier must own all material reservations, remaining work, stage revisions, occupancy and shelter credit. V5 simulates replies in two ticks for construction requests. Its completion time has no common time origin with B3.

| Resource | Limit in this test | Requirement for a future supplier |
|---|---|---|
| Labor | One action per villager. One active reservation per kind of work per household, including approach. | Return an offer revision, remaining units, work point, capacity, explicit expiry and scope. Resolve competing workers atomically. A lost bid leaves the worker free. |
| Care | Two tables and two mats per household. Each matching preparation opens a single extra service. Three meeting points hold one pair each. | Use nonoverlapping service intervals. Release both sides on recall. A booked service, occupied mat, queue or approaching essential threshold vetoes a visit. |
| Emergency rows | One water station and one tending point. Each row has its own linked orders. | Keep urgency, age, row ID and water receipt through dispatch. Do not credit a watered row as tended. Prevent a duplicate follow-up after retries. |
| Timber | Three units per marked tree. Carry at most two. Six delivered to 501. Three optional units only in a separate positive control. | Bind pickup and delivery to the same worker, source, count and destination. Reserve and prove safe staging separately. A hold or a request gives no inventory. |
| Site | One active builder. Four confirmed units for home, two for the open shrine. | Validate footprint, access, exclusions and remaining work before any grant. Preserve the historical clearing. Never infer occupancy from the final animation. |

**Before pickup**, invalidate the old offer on resource loss, release unspent capacity and record the denial. At West Ridge, order 53 is held from 221 to 281. Require new authority before retry. A local order may keep its identity while a supplier replaces its grant. Leave tree 303 standing.

**After pickup**, extend or revalidate a travel grant when the path changes. A lease can expire in motion, as the [V1 timing examples](../v1/expiry.csv) show. If renewal fails, keep custody while stopped and require a recorded return, transfer or safe drop. Never reoffer the same units at the source. Order 31 must not pay twice when the original arrival time passes.

**During work**, freeze the site before inviting a replacement. Elio’s order 34 does five ticks of work from 134 to 139, then cancels without a stage or installation. It cannot later complete. The site reopens at 145. Gale accepts child order 36 at 149, arrives at 158 and finishes at 165. The single confirmed frame uses two logs. The five saved ticks are a hypothesis for partial progress. If the supplier supports whole units only, agree on a restart policy before joining clocks. An explicit demolition or salvage receipt would be required to recover installed materials.

**At completion**, verify the current claim, actor, site, arrival, work interval, version and causal parent. Reject early, late, duplicate, wrong-worker and superseded callbacks. Publish each accepted delta once. The [R3 example](https://github.com/mplepera-ai/EOD/blob/d42823504fb9f0737d4942b4e7d57dc3818b40cd/notes/parallel/belief/R3/B-G.md) has unresolved site access at clearing 65. Even with surplus, the unsafe-site control holds the proposal. No live clearing is modified.

## F · Recovery boundaries for review

No save authority belongs to this replay. [stress.jsonl.gz](stress.jsonl.gz) is test evidence only. It contains 32 JSON lines in scenario and ward order. Events and legs are half-open. A planned end beyond 1,800 has no completion credit. The order’s `received` flag marks confirmed work. `cancelled` stops a job or meeting without the associated reward. Delays contain consecutive start, exclusive end and reason triples. `contests` stores tick and ranked bids for each urgent or aged award. Ordinary bids keep their score, posting tick, last work, order, worker, trade credit, duty credit and walk cost.

For a future approved save boundary, preserve or deterministically rebuild the roster mapping, tick and event order, due times, bookings, occupancy, cooldowns, job age, previous responders, route leg and progress, unresolved alarms, authority revisions, holds, residual work and consumed receipt IDs. Map fixture IDs through the production allocator. Keep private relationship history out of graphics. Save no duplicated stock, free-standing rendering flags or UI cursor as authority.

Suggested recovery comparisons for West Ridge Combined follow. Restore each boundary in a fresh process and compare ordered events, authoritative counts and the next choices against an uninterrupted run. Retry previously answered requests. No restore was tested for these V5 records.

| Boundary | Required recovery behavior |
|---|---|
| 43 → 44 | End the pair once. No social relief or meeting credit. Only one worker takes the first water task. |
| 110 → 111 → 117 → 127 | Carry two through the closure, keep position, transfer once after unloading. |
| 138 → 139 → 145 → 165 | Cancel 34, retain five ticks, block the site for six, credit only the replacement. |
| 221 → 281 | Keep the timber request on hold until the supplier clears it. A permanent withdrawal never self-clears. |
| 423 → 452 | Apply the last home receipt, emit the new crop need and keep the shrine on hold until both services finish. |
| 510 → 525 → 565 → 612 | Separate shrine cargo and deliveries. Never spend the home’s six logs again or grant another shelter place. |
