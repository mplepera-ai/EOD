# R5 · Exploit review and scope for a first trial

[Rule comparison](README.md) · [Results](evidence/results.md) · [Budget calculations](budgets.py) · [Reproduction checks](check_economy.py)

**Disposition for Matthew.** The calculations support a small, separately approved comparison of Mixed and Flat. Keep gratitude social. Preserve the current game as a control. Production changes, a new save format and religious construction remain outside this checkpoint.

## Three ways a reward can go wrong

### 1. An unpaid prayer can still be closed

One shower helps Fern and Iris. Both speak. The village can thank the keeper twice for an event that should earn at most one credit. The [R2 calculator](../R2/check_prayers.py) consumes all three identities for the first payment. When any identity is already used, it skips that row. Consequently the second need can be absent from the price calculator's consumed set.

| Paper input | Physical record | R2 pricing in isolation | With first relief checked |
|---|---|---:|---:|
| C1 | Fern's row receives Rain 20. Thanks at 21. | 90 at 22 | 90 at 22 |
| X2 | Iris's neighboring row is helped by **the same cast**. | 0 | 0, episode closed |
| X3 | Malformed retry of X2 with a new cast, new relief ID and no independent onset. | 45 at 82 | 0 |

All six input orders reproduce the difference. X3 violates the original episode rule. This is an input validation gap in a standalone pricing example. No such live payment system exists.

**Defense.** Resolve each need on the first qualifying physical change, including independent resolution. Keep every close even when the cast has already been credited, the person is silent, evidence is missing or the reserve is full. Group witnesses by that canonical outcome. Never accept a new relief merely because a display label or receipt ID changed. A fresh request requires a verified clearance, independent new onset, personal evidence and R2's 180-tick spacing. A failed deadline is terminal for that request. Leave the physical shortage active until it actually clears.

### 2. Rotating powers defeats the intended taper

The old price schedule checks a 60-tick global gap and two prior outcomes of the same power in the last 299 ticks. Give it 60 otherwise qualifying outcomes at ticks 22, 82, …, 3562.

| Input to pricing alone | Arithmetic | Gross points |
|---|---|---:|
| One repeated kind | 90 + 45, then zero | 135 |
| Rain, Heal, Move in rotation | Three full credits. Each subsequent kind was last used 180 ticks ago. | 2,835 |
| Five kinds in rotation | Each returns at exactly 300 ticks, outside the window. | 5,400 |

This assumes ample room and already proven help. Five kinds is a ceiling on the formula. The stories establish no legitimate five-kind sequence. Even the top credit is only a quarter of a one-unit cast. The problem is the incentive to seek different incidents for payment. **Pay zero spendable points for thanks in the trial.** Keep voluntary words, mistaken beliefs and silence. If payment is reconsidered, test a shared rolling budget across all powers and require the first-relief check above before any pricing.

### 3. A reaction mislabeled as worship can pay for its own Sign

Begin with two units. At tick 1 the base adds one point. Casting Sign leaves 361 points. If the cast accidentally manufactures eligible devotional acts on that tick, the feedback can beat waiting.

| Balance after tick 181 | Points |
|---|---:|
| Wait without casting | 901 |
| Cast Sign, no worship | 810 |
| Cast Sign, inject one false worshipper | 1,081 |
| Cast Sign, inject three or six | 1,729 |

This deliberate fault is a reason to keep eligibility strict. A Sign can influence a person's later interpretation. It cannot directly enqueue a paid devotional act. Require a separately chosen task, a completion linked to its own decision and an eligible actor. A response animation, gratitude, command retry, repeated read or unresolved plea is insufficient. If the game cannot prove all of that, give only the base income. Track how often real worship clusters after interventions before increasing any rates.

## Additional safeguards

| Pressure | Required behavior and evidence |
|---|---|
| Cheap casts and cooldowns | Keep [current prices and delays](../../../../game/simulation/environment/dry_spell.gd). Sign, Growth and Move cost one, with delays 4, 3 and 2. Rain and Heal cost two, with delays 6 and 5. Recheck the [target](../../../../game/simulation/environment/power_targets.gd) and quote at commit. No spend or cooldown change on invalid targets, cancellation, stale quote or failed commit. The checks cover all five cooldown edges and denied targets as supplied inputs. |
| Spend to exploit the faster base | For the same prayer inputs one extra point never lowers the next balance. Across 43,200 adjacent comparisons, burning money cannot put the player ahead of saving. It can change the mix of affordable actions. |
| Duplicate or overlapping worship | Count unique people across venues. A new eligible completion refreshes only its actor. An old event replay retains its original tick. Even 100 copies of a single person every tick cannot supply a second contributor. A replacement villager cannot inherit a departed devotee's window. |
| Conflicting reports and overheard thanks | One witness must personally know the relevant change and relief to give direct thanks. A second person's memories cannot supply missing evidence. Public history can show a statement as spoken. It cannot show a private belief or certify the cause from a vote. |
| Lost site and withheld maintenance | End new invitations at the unavailable site. Keep the last real prayer until its normal expiry if the person remains eligible. Reopen only with actual clearance and service. No back payments, free wood, reset invitation or belief award. Keep individual alternatives available. |
| Shortage, house and dissent | Preserve B's custody of stock and V's right to decline. Meals and essential shelter come first. Reopening a card cannot issue a work receipt or cast a new vote. The R4 six-to-four discussion still fails. No income from a vote, a visit count or an unfinished roof. |
| Paused, fast or full | Count only committed advancing ticks. No wall-clock, offline or paused income. Fast changes elapsed wall time only. Clamp before spending, discard lost overflow and retain only unexpired ordinary prayer windows. Reopening the game cannot reapply a settled tick. |

## First implementation proposal, subject to review

1. **Isolate the comparison.** One opt-in scenario with the existing village and command validation. Run the unchanged control, Mixed and Flat from separately created identical inputs. Preserve the production launch, old lifetime counter and historical fixtures. Replace inflow only inside the experiment. Never add the earlier restoration awards to a trial balance.
2. **Limit the surface.** Show held power, earliest affordable Rain if saving, how the proposed cast changes that estimate and an independent target or cooldown message. Use a conservative estimate assuming no new worship. Keep individual accounts behind intentional inspection. No claim that a prayer was answered from the sight of a rising meter.
3. **Prove the sources.** First compare no support and known voluntary completions. Accept only evidence the simulation can validate. If that proof is unavailable, retain the base and label scripted examples. Exclude gratitude payments, new work selection, automatic prayer generation, new construction, range changes, forced intervention and migration of existing saves.
4. **Stop for independent review.** Require ordered trace agreement through restart, unchanged legacy outcomes, zero duplicate grants, the 180-tick bound and a player demonstration of saving versus spending. Compare the cost of three sustained worshippers with the skeptical case. Investigate repeated cheap casts that reliably cause an immediate worship chain. Do not integrate a temple before the [home and religion prerequisites](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/integration.md) pass.

### What a future restore would need

This is a list of information to preserve or reconstruct from existing authoritative events. It proposes no new fields in this branch.

| Boundary | Required facts | Failure to test |
|---|---|---|
| Reserve and time | Rule version, world and deity identity, committed tick, exact integer balance including partial progress, current cooldowns and the last applied event boundary. | Restore one point before a unit, at cap before spending, at the cooldown edge or during a failed transition. No lost fraction, repeated charge or extra tick. |
| Worship | Latest supported completion ID and tick per still relevant actor, current eligibility, original decision link and deduplication boundary. Pulse alone needs the last consumed global opportunity even when full. | Restore at ages 179, 180 and 181, after death or loss of devotion and after destruction. Never transfer credit between actors or replay an expired event. |
| Requests, if introduced later | World, need, affected subject, onset, earliest request, expiry, first physical relief, cause and last clearance. Keep witness-owned accounts separate. A future payable version would also need settlement and suppression history. | Restore between relief and thanks, between two witnesses, after an ignored deadline and during an alias retry. |
| Places and work, if introduced later | Site and building identity, versioned public plan, founding use, latest positions, custody and work receipts, service time and last scheduled invitation. | Village Life 65 / 511 / 104 belongs to 6, 11, 14. Legacy Focus 65 / 486 / 105 belongs to 6, 12, 13. Never merge the two histories or duplicate cargo, work or votes. |

## Review decisions and reproduction

**Owner choice.** I recommend a cap of three active contributors for the first test. Dropping to two cuts peak throughput from 50 to 40 Rains per hour, but makes a trio worth more apart than together. Keep both runs for comparison. If players can repeatedly force staggered worship, stop before adoption. With six people the [timing test](evidence/results.md) shows a 14-cast difference even at the proposed cap. Also check whether players understand why a useful intervention can receive sincere thanks without a refund.

From the lane root, use Python 3.10 or newer with assertions. Run `python -B notes/parallel/belief/R5/check_economy.py`. Append `--home PATH` to check the full [shared fixture](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/first-home.json) at the recorded documentation pin. Compare the printed hash and [reviewed evidence](evidence/results.md) before considering regeneration. The inputs are pinned source and archival excerpts plus explicit examples. No network, engine, writes to saves or randomness are required. These results cannot demonstrate balance in live play.
