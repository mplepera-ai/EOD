# Villager choices · Session 3 / V2

**Try Corin and Dawn.** Open [people_demo.tscn](../../../../game/prototypes/eod_agents/people_demo.tscn) with F6 in Godot 4.7.2. Press **C** before tick 12, choose **Meals and rests** and browse to Corin. The original decision was rest. Give Corin the chance to visit Dawn and the two options tie at 19. The seeded pick favors a visit. Dawn still prefers a meal. Nobody has agreed to meet.

![Corin compares rest with a visit while Dawn prefers a meal](neighbor.jpg)

**Choices** pauses the walking demo. **C**, **Esc** or **Back to village** resumes at the previous position and speed, including an already paused walk. The three named tabs are independent examples. **Meals and rests** inspects the most recent committed household window in the current route. When the selected villager has no meal or rest record there, the inspector starts with the first person who does. It shows the recorded name, tick and event number.

[Results](comparison.csv) · [Sensitivity](sensitivity.csv) · [All 40 cases](scenarios.jsonl) · [Run checks](../run-v2.sh) · [Handoff](../HANDOFF.md)

## Three decisions to try

Move one slider. Turn off an opportunity to see the reason it drops out. **Withdraw after scoring** simulates the household losing capacity after the preference is known. The preferred action, its score and any tie remain visible. Every outcome stays unawarded. **Reset inputs** restores the example.

| Person | First choice | Change just one input | New choice |
|---|---|---|---|
| [Forester 201](forester.jpg) | At 30% hunger, cut timber 43 over meal 30 | Raise hunger to 82% | [Meal 82 over timber 43](meal-held.jpg), even if the place is then withdrawn |
| [Carrier 202](carrier.jpg) | At 16% fatigue, haul 24 over rest 16 | Raise fatigue to 78% | Rest 78 over haul 24 |
| [Fern, using Rain 751](fern.jpg) | At 78.54% sociability, talk with Gale 20 over prayer 18 | Lower sociability to 20% | [Prayer 18 over talk 16](prayer.jpg) |

In every pair, changing curiosity alone from 50% to 99.99% leaves all scores, the choice and the tie record identical. Reversing task input order also preserves each result. A [full sweep](sensitivity.csv) in increments of 0.01 percentage point found one switch per scenario. The forester ties at 43.00–43.99% hunger, the carrier at 24.00–24.99% fatigue and Fern at 40.76–59.24% sociability. Integer rounding makes Fern’s [tie](tie.jpg) particularly broad. These are values in this experiment only.

### Which options exist

- **Forester.** The [unmodified shared example](../../../../game/prototypes/eod_agents/first-home.json) starts with a shelter shortfall of one. The example supplies a meal at 401 and one felling task for marked tree 301. Tree 302 is outside this task. Control tree 303 is never offered. The worker has to be willing to eat and a portion must exist.
- **Carrier.** Turn off **Timber ready** to return to tick zero. No loose timber exists. Rest is the only offer if the supplemental mat is available. Remove that too and the carrier [waits](idle.jpg). The two-offer comparison uses a separate **hypothetical** tick-12 observation with the three units from tree 301 already loose. The carry limit is two. The example assumes a resting place at the origin. It neither simulates the cut nor imports stock into the village.
- **Fern.** The [input extract](../../../../game/prototypes/eod_agents/fern-input.json) is checked against a fresh Rain session at tick 96. The offer at cairn 65 cites belief update 216. Gale’s reciprocal decision is 752. A missing partner, missing prayer offer, mismatched update or insufficient devotion removes just the affected option. The adjusted input never edits Fern’s history.
- **Wait.** Idle is always scored, never counted as a second task. In a separate 66 m approach test with no meal, the tree remains reachable before expiry. Waiting wins 5 to 1. Missing, incomplete or ambiguous task lists report an error separately from a known empty list.

![An unavailable meal remains the forester’s preference after the household withdraws the place](meal-held.jpg)

### Scoring and authority

[Model](../../../../game/prototypes/eod_agents/choice_model.gd) · [Inputs](../../../../game/prototypes/eod_agents/choice_cases.gd) · [Probe](../../../../game/prototypes/eod_agents/choice_probe.gd)

Production willingness gates meals at 1,000 basis points of hunger and rest at 800 of fatigue. Production utility supplies all familiar scores, including both the trait and context modifiers, continuation and idle. Socializing and prayer share social pressure. Fern’s original social base is 18. Sociability contributes 856 basis points, producing 20 after rounding. Prayer stays at 18.

Only felling and hauling have experimental scores. Start with the whole percentage of the six required units this task can address, capped by the outstanding need. Discount that base by two percentage points per estimated walking tick, floored at zero. Round the product using the game’s fixed-point math. These tunings make travel matter without using hunger as a stand-in for wood. They are proposals for review.

| Task | Route in the unobstructed fixture | Calculation |
|---|---|---|
| Fell | 900 cm at 137 cm/s, 7 ticks | 3 of 6 units, 50 × 0.86 → 43 |
| Haul | 800 cm at 154 cm/s, then 807 cm at 115 cm/s, 14 ticks | 2 of 6 units, 33 × 0.72 → 24 |

Distances and loaded pace use V1’s integer rules. Work uses an illustrative exclusive 60-tick offer deadline. A closed route, expired or outdated offer, covered need or estimated arrival at or beyond expiry fails before scoring. The straight legs estimate travel only. No path, duration of labor or service is promised by a preference.

The example accepts one offered task per action and one material task per decision. Task IDs are local to that case. Equal leaders are ordered by action key. A private named RNG seeded by the decision ID draws once from `human.utility_tiebreak` for a top tie only. The ordered leaders, draw and index are recorded. The game’s own streams are untouched. Each [case record](scenarios.jsonl) includes the situation, task inputs, eligible IDs, exclusions, score components, winning task or idle, reason and a separate household status. There is no reservation, receipt, motion command, service or stock change.

## How often can real villagers weigh alternatives?

The inherited household takes a person off the free list once it allocates a meal or mat. The preview asks what happens if those people can also consider an ordinary neighbor visit before accepting. It inspects **only** those actual service reservations. Each decision is replayed against its own original inputs. A hypothetical visit never updates the next window’s needs, prior partners or schedule.

| Through tick 1,800 | Quiet | Rain at tick 20 |
|---|---:|---:|
| Original decision events | 5,464 | 5,510 |
| No task beyond idle | 1,404 | 1,396 |
| One task beyond idle | 4,060 | 4,113 |
| Two or more original tasks | 0 | 1 |
| Meals and rests checked | 2,068 | 2,070 |
| No eligible match / household visit limit reached | 1,230 / 72 | 1,308 / 54 |
| New decisions with a possible visit | 766 | 708 |
| Total multi-offer decisions in the preview, including Fern | 766 | 709 |
| Villagers preferring the visit, counted per decision | 744 | 677 |
| Pairs where both prefer the visit | 366 | 329 |
| Pairs where only one wants to visit | 12 | 19 |

**Balance finding.** Of 1,474 new comparisons, 1,421 favor talking. The unmodified social base is already higher in 1,422 cases [before applying traits or breaking ties](drivers.csv). In particular, a visit wins 587 of 589 comparisons with rest. Changing sociability weights alone would leave the underlying pressure imbalance. Review how meals and rest should be protected before letting a preference replace a reservation. This isolated replay measures preferences, not missed meals, improved welfare or 695 completed visits.

[Visit logic](../../../../game/prototypes/eod_agents/visit_options.gd) reuses the household’s matching function on a detached copy. Both people must be stationary in the same commons, 5 m apart on the same row, willing and clear of the pair cooldown. The two meeting points must be clear. Existing ordinary visits count toward the three-pair limit. The service window provides the original traits and intent. The eligibility check subtracts the known social drift after tick zero and skips an ambiguous capped value. Scoring uses the actual recorded needs after drift. No decision is borrowed from a future tick, the walking projection, an unrelated household or a new resource.

### Historical controls and evidence

The [reference survey](../legacy.gd) validates every recorded decision with the production selector and the Village Book offer reader. A repeated intent may keep its earlier decision ID. Counts therefore refer to decision events, not all scheduled evaluations. An incomplete record fails validation. A missing offer gives no evidence of why it was absent.

| Control | Recorded observation |
|---|---|
| [Quiet 46](quiet-controls.json), Alder at tick 0 | Set another place 13, idle 5. Only one task. |
| [Quiet 110 and 219](quiet-controls.json), ticks 12 and 24 | Idle 5 alone. No cause for missing offers inferred. |
| [Rain 751](rain-controls.json), Fern at tick 96 | Idle 5, prayer 18, talk with Gale 20. Original selection and target recovered exactly. |

| File | Quiet | Rain |
|---|---|---|
| All original decisions in event order | [CSV](quiet-legacy.csv) | [CSV](rain-legacy.csv) |
| Every checked meal and rest, including unmatched workers | [CSV](quiet-visits.csv) | [CSV](rain-visits.csv) |
| Paired decisions, original and proposed inputs, scores and modifiers | [JSONL gzip](quiet-pairs.jsonl.gz) | [JSONL gzip](rain-pairs.jsonl.gz) |

Join the files by route and event. Within a tick, the partner ID identifies the other worker’s row. The [independent comparison](../compare.py) checks order, score arithmetic, tie indexing, reciprocal pairing and identical input apart from the proposed partner. The two complete replay state hashes equal the old [reference hashes](legacy.txt), including the ledger and RNG. [Verification and reproduction](../HANDOFF.md) · [Checksums](SHA256SUMS).
