# Worked emergence record · Rev A 75 §3

## Inputs and reproduction

Run `godot --headless --path game --script res://tests/sacred_focus.gd --quit-after 600` for the executable fixture. Run `python3 notes/1d3/restart.py /path/to/new-output` for independent processes and actual signed saves. See the [play sheet](README.md) for the separate manual route.

Only the starting island (seed **910003**, 40 villagers, profile **focus**, god 69), the provisional rules below and one player command are inputs. Advance to tick **20**, preview and confirm **Rain on plot 0** once, then let the simulation advance. The restart test also draws on the independent checkpoint probe stream. Nobody receives a preset belief, witness list, task or destination order. The following identities, scores, events, choices and timing emerge. Fixture assertions pin them for review.

| Tick | Evidence |
| --- | --- |
| 20 | Shower 176 over West Ridge. Villager 7 sees it, interprets at 187 and forms memory 78 at event 188. Their judgment is uncertain. Reserve drops from 5 to 3. Save before the first report. |
| 24 | Decisions 218 and 219 let 7 tell 6. Plain claim 241 refers to 176. Listener 6 has no direct observation of 176. Claim 246 from 8 to 9 does not qualify as spread beyond the witnesses because 9 also saw the event. Six recognize the keeper, four have devotion. |
| 36 | Claim 384 from 13 to 12 is a tentative account of the same shower. 12 already witnessed it. |
| 48 | Reserve event 414. Proposal 415 for site 65. Three distinct villagers choose construction. Willingness 441 records all three decisions. |
| 52–55 | Save in transit at 52. Arrival 476 at 54. Save at 55 with no focus yet. |
| 56 | Collective construction 486 consumes three abstract stones and creates fixed object **105**, type `sacred_focus`, at **(−3400, −600) cm** on clearing **65**. Save again before the walk home. |
| 60–108 | Return home at 60. Villager 6 attends at 72–80. Reserve rises to 5 at 84. Villager 12 prays at 96–104. Compare continuation at 108. |

| Builder | Relation to 176 | Recognition | Devotion | Reverence | Trust | Update → decision |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| 6 | Heard 241 | 210 | 0 | 105 | 0 | 245 → 416 |
| 12 | Direct | 212 | 130 | 0 | 100 | 204 → 420 |
| 13 | Direct | 231 | 141 | 0 | 109 | 208 → 421 |

All values are bps. Fear and dependence remain zero here. For each decision, follow its parent update through the selected interpretation, memory and observation. The listener's observation leads to the spoken claim, the speaker's memory and the actual shower. The site card follows the construction record. Missing construction evidence yields an incomplete-story message.

## Provisional rules

* In this scenario the public keeper hypothesis uses the reserved player-god subject. The candidate builder sees perceived facts, quality, prior familiarity and the public subject. It never reads spell provenance. Other profiles keep their historical subject. Existing candidate support, fixed-point rounding, interpretation, trait, continuation and belief-change arithmetic are unchanged. Only choosing the possible keeper for a helpful cue adds a new effect. A direct helpful experience has devotion weight 220. A helpful report has reverence weight 180. Recognition weight stays 360, direct helpful trust stays 170. A sign can suggest recognition without either new effect. Watering, hearing about wilting and choosing an ordinary explanation convey no divine credit.
* Count each living villager once. R counts positive recognition, D counts positive devotion toward this subject. Missing or different-subject records add zero to both numerators. Display exact counts over the living population, including those with missing records. No fractional rounding, persistent global score or combined devotion/trust. Each refresh derives the values from completed records.
* Every 12 ticks before this cadence's conversations and weather, add **min(4, R + 2D)** to integer carry. At 12 or more, spend 12 carry and credit one reserve. Start with five reserve and zero carry. At five reserve or three lifetime grants, clear carry and stop banking. Example with room, R=D=0 earns nothing. R=1 and D=0 needs 12 samples or 144 ticks. With R=1 and D=1 it takes four samples. Carry 10 plus 3 leaves 1 after a grant unless capped. In the fixture, four direct supporters already saturate the sample at tick 24. Samples at 24, 36, 48 yield the first grant. Samples at 60, 72, 84 yield the second. With continuous spending, even 10,000 saturated samples starting empty can grant only at ticks 36, 72 and 108. Casting, pausing, inspecting, building and visits award nothing themselves.
* Every 24 ticks consider stories in causal order. Take the first supported proposal with two eligible direct witnesses in ID order and a distinct eligible listener outside the original witness set. Each needs **recognition ≥ 200** and either **devotion ≥ 120** or **reverence ≥ 100**, plus a positive devotion or reverence update tied to the particular memory. Require a free authored clearing, a stationary start and a real utility decision for each. Field opportunities have first use of the optional work slot. Other choices including conversation and meals can still win. New site actions use existing social pressure with neutral trait weights.
* One pending proposal owns the clearing. Recheck membership, belief, evidence, decision, position and clearance on the walk. Arrive six ticks after selection, publish at eight and return by twelve. Any participant leaving, losing eligibility or changing intent interrupts the attempt. A blocked site also interrupts. Release matching walkers to their starts and leave departed actors alone. Contributions exist only at publication. The world allocator issues one ID, the object store and spatial store receive matching records, and the saved cause points to the collective event with all participants and evidence. There is no independent inventory.
* After publication only a visit to the existing object is available. Alternating opportunities offer attendance or prayer to one eligible individual linked to the original story. Prayer additionally requires the devotion floor. The stored action and the visible approach remain separate from any reward. First eligible ID is a deterministic tie policy and can favor the same visitors over time.
