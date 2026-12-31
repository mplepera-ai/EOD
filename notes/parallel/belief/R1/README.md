# R1 · When the last miracle is spent

**Decision for Matthew** — How long should a player who saves from zero have to wait for Rain? I recommend **three minutes at 1×**, with a one-unit power available within **90 seconds**. Keep the opening five, prices and cooldowns. Replace the lifetime award limit in a future, separately reviewed scenario with slow recovery that speeds up when villagers voluntarily worship.

Take a player at zero after tick 450, with no partial credit or help. They could afford a Sign at 540. If they wait, Rain is affordable at 630. Spending the Sign at 570 pushes Rain to 720. A useful preview at 570 would say *“Sign now, or save 60 more seconds for Rain.”* These are proposed funds, subject to the usual target checks. A drought can still end and a damaged crop can still be lost.

[All curves and audit checks](evidence/results.md) · [Reproduce the numbers](balance.py) · [Session brief](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/05-belief.md) · [Handoff](../HANDOFF.md)

## What the game does today

Village Life [opens the village profile](../../../../game/preview/village_life.gd#L9-L11), spell version 8. Legacy Focus uses version 7. Both start at five with zero carry and zero earned. The early Rain-only profile has its own two charges and unit cost. [Initialization and prices](../../../../game/simulation/environment/dry_spell.gd#L16-L82) distinguish them.

| Village Life power | Units | Cooldown in ticks | Example of a failed target |
|---|---:|---:|---|
| Rain | 2 | 6 | Every bed already saturated |
| Growth | 1 | 3 | No watered bed still recovering |
| Heal | 2 | 5 | No eligible minor injury |
| Move | 1 | 2 | Stone destination blocks a route |
| Sign | 1 | 4 | Point off the island |

1. [WorldSession](../../../../game/app/bootstrap/world_session.gd#L383-L420) rechecks the quote. [The continuous transition](../../../../game/app/bootstrap/continuous_transition.gd#L30-L61) works on a fork and checks the result. Only a committed [application](../../../../game/simulation/environment/dry_spell.gd#L161-L175) spends the quoted cost and sets that power's ready tick. A preview, rejection or stale quote spends zero. See [field tests](../../../../game/simulation/environment/dry_spell.gd#L102-L123) and [other targets](../../../../game/simulation/environment/power_targets.gd#L60-L78).
2. Every [12 ticks](../../../../game/simulation/humans/human_config.gd#L3), [the routine](../../../../game/simulation/humans/settlement_routine.gd#L231-L260) samples before that round of conversations and weather. Count living people with positive recognition **R** and positive devotion **D** toward this god separately. A person can count in both. Missing and other-subject beliefs contribute zero. The [award rule](../../../../game/simulation/humans/sacred_focus.gd#L21-L62) adds `min(4, R + 2D)` carry. At 12 carry, spend 12 for one unit, increase earned by one and record `human.reserve_restored` with causal parents. Keep excess unless capped.
3. At **five held** or **three earned over the world's lifetime**, discard carry. Spending opens space but never resets earned. Even uninterrupted devotion can fund at most **eight units including the opening five**. No believers means no income. A single recognizer alone can supply a unit in 12 samples. At maximum support it takes three samples. Starting just after a sample, these take 144 and 36 ticks respectively.
4. A [visit or prayer](../../../../game/simulation/humans/sacred_focus.gd#L263-L281) records an event. It gives no direct refund. Construction thresholds are separate. A [Sign can prompt recognition](../../../../game/simulation/humans/local_readings.gd#L51-L71) without devotion. If it creates lasting recognition, even a one-unit Sign could indirectly unlock up to three units once. Repeating it cannot renew the cap.

### What the evidence establishes

**Archived measurements.** The [Village Life probe](../../../1e-2/routes.gd) records the reserve in the fifth field of each PROOF line. In [West Ridge Rain](../../../1e-2/audit-evidence/logs/rain-plain-1x.log) at tick 20 it falls from five to three, reaches four by 56 and five by 108. [Silence](../../../1e-2/audit-evidence/logs/silence-plain-1x.log) stays at five. Both match Fast at all 14 marks through tick 1,800. The calculator matches all 56 readings using zero support or maximum accrual from tick 24. Those assumed counts are not inferred from the balances. The separate [Focus tests](../../../../game/tests/sacred_focus.gd#L155-L179) expect grants at 48 and 84, plus 120 if room remains.

**Reported audit, qualified.** R1 records five successes at 20, 90, 210, 330 and 450, then a failure at 570. It omits the commands, targets and intervening awards. Five casts cost five plus the number of two-unit casts. To finish at zero, that number must equal the awards received, from zero to three. [Two conditional reconstructions](evidence/results.md#conditional-checks-of-the-audit-times) fit. Five unwitnessed Signs use just the opening reserve. Three Rains and two Signs with saturated samples from tick 24 use eight. Both reject a sixth Sign at 570. A different sixth power might fail even with one unit. These calculations check the timing and budget. An exact replay would need the original inputs.

## Three alternatives for review

Use fixed simulation ticks. [The runner](../../../../game/app/gameplay/simulation_runner.gd#L1-L48) schedules one per second at 1× and four at Fast when keeping up. [Pause and inactive time](../../../../game/app/gameplay/play_clock.gd#L22-L40) generate no new credit. Here 360 integer points buy one unit. Accrue before requests, clamp at 1,800, discard overflow and spend only whole units. All three proposals replace current inflow. None stacks with it.

| Model | Proposed inflow | Consequence with no support |
|---|---|---|
| Passive | 3 points per tick up to five units | First unit in 120 ticks, Rain in 240. Worship never changes the pace. |
| Prayer | 2 points per tick until two units. Add one unit for a distinct voluntary devotional prayer, globally at most once per 120 ticks, including at cap. | 180 and 360 ticks. Without prayers a spent reserve recovers only to two. |
| **Mixed** | 4 points per tick to two units, then 1 per tick. Add recent worship and a small, diminishing credit for distinct helpful responses. | **90 and 180 ticks**. Each of the last three units takes six minutes. |

**Mixed details.** The faster base stops exactly at two. Each distinct living devotee who voluntarily prayed in the previous 180 ticks adds two points per tick, starting the tick after prayer. Count at most three people. A repeat refreshes that person's time only. At three active devotees, six of the ten points per tick below two come from worship. With that full support sustained, the wait from empty falls to 36 ticks for Sign and 72 for Rain. With prayers starting from scratch in the supported example, the waits are 80 and 135. Mere recognition supplies no extra spendable units here. This trades away today's early recognition grant to avoid paying for repeated spectacle. Recognition can still matter to villagers. A sacred place is optional.

A possible gratitude credit needs a pre-existing need, a distinct helpful outcome and credible voluntary attribution by someone with evidence. Never infer it from casting, retelling, a private belief elsewhere or an unrelated natural recovery. Count one outcome once across witnesses and never credit the same episode again. Pay at most once per 60 ticks globally. Count prior qualifying outcomes of the same power in the preceding 299 ticks, across all targets. Zero, one and two or more prior outcomes pay **90, 45 and 0 points** respectively. Even a qualifying outcome inside the global lockout counts toward repetition. At 300 ticks of separation a prior outcome drops out. No carryover of missed rewards. A reply cannot generate its own new prayer. Eligibility is a stand-in for future review. All main curves assume **zero** such credits.

**Why zero cannot last.** With no intervening spend, even the last worshipper leaving cannot reduce the four-point base below two units, except to close the final smaller gap. With `p` residual points below one unit, at most `ceil((360 − p) / 4)` ticks buy one and `ceil((720 − p) / 4)` buy Rain. Rejections do not restart a timer. This covers every residue from 0 to 359. It guarantees an affordable choice in an active world. It cannot guarantee a legal, useful target or save a field before [drying ends at tick 66](../../../../game/simulation/environment/dry_spell.gd#L149-L159). The opening five still matter.

## What changes in play

**Synthetic estimates.** Fixed bids start at tick 20, alternate Rain then Sign and continue even after denials. Frequent means every 30 ticks, sparse every 180, quiet never. All bids assume a valid target and cleared cooldown. For an hour of demand, actual soil would often be saturated. The figures measure purchasing power only. No world events, believers or valid crops are generated here.

| Frequent attempts | Casts by 10 min | By 30 min | By 60 min | Of those, Rain by 60 min | Longest zero in ticks |
|---|---:|---:|---:|---:|---:|
| Current, no believers | 3 | 3 | 3 | 2 | 3,520 and counting |
| Passive, no believers | 7 | 17 | 32 | 2 | 90 |
| Prayer, no believers | 5 | 12 | 22 | 2 | 180 |
| **Mixed, no believers** | **8** | **22** | **42** | **2** | **75** |
| Current, supported | 5 | 5 | 5 | 3 | 3,460 and counting |
| Passive, supported | 7 | 17 | 32 | 2 | 90 |
| Prayer, supported | 9 | 23 | 43 | 11 | 100 |
| **Mixed, supported** | **13** | **36** | **71** | **25** | **43** |

The biggest risk is spending every new unit. Without believers, the mixed schedule above funds only the opening two Rains. **Saving exclusively for Rain funds 22** out of 120 attempts spaced 30 ticks apart. Showing the wait before confirming a cheap power would let the player choose. With sparse requests, mixed funds all 20 even in a skeptical village or after ruin. Waiting quietly leaves five in every model. In the supported quiet case mixed discards 68 potential units over the hour. Nothing is banked for a burst later.

| Synthetic history | R / D | Voluntary prayers, independent of player input |
|---|---:|---|
| Supported | 6 / 4 | One every 60 ticks starting at 60, rotating among three devotees |
| Zero believers | 0 / 0 | None |
| No sacred site | 2 / 1 | One person in the field every 240 ticks, first at 240 |
| Skeptical | 1 / 0 | None. One recognizes the deity without devotion. |
| Ruined temple | 6 / 4 | Same as supported until the site is lost at tick 300. No further prayers. The last bonus expires after tick 420. |

These histories hold individual counts fixed to isolate income. Off-site worship and ruin are hypothetical. Today's accounting ignores the site and the prayer schedule. The [full tables](evidence/results.md#synthetic-demand-from-five-units) show balances, recovery after first depletion, cap losses and every demand pattern.

**Exploit check.** Holding independent worship fixed, every proposed base rule preserves the ordering of balances. Spending on a Sign can never put the player ahead of saving. Of 900 Sign attempts, mixed pays for 44 without support and 102 with it, with zero direct refund. Even granting a distinct useful outcome one tick after every successful Growth in a deliberately generous stress case returns only 0.25 units against 103 spent. Changing targets does not clear the repeat count. A future test must verify the origin and uniqueness of each outcome. The calculator supplies distinct inputs and cannot prove that future villagers will resist manipulation. This comparison isolates the act of casting from any longer-term change in devotion.

**Tuning choice.** With zero believers, the 120 / 240 second option leaves a sparse player powerless for up to 120 seconds. At 60 / 120 the frequent player can afford 61 casts an hour without worship. The proposed 90 / 180 keeps the sparse gap to 66 seconds and frequent casts to 42. These are design judgments awaiting play review. [Compare the three settings](evidence/results.md#mixed-floor-sensitivity).

## Reproduction and boundary

From the repository root with Python 3.10+ and assertions enabled, run `python -B notes/parallel/belief/R1/balance.py`. It verifies pinned Git blobs, archived readings, balance invariants and byte-equivalent results after newline normalization. Use `--write` only to regenerate the local table after an intentional change. Runs start fresh with no RNG, saves, network or external packages.

The [master design](https://github.com/mplepera-ai/EOD/blob/c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3/docs/design/Echoes_of_Divinity_Master_Game_Design_Document.docx) §§3.5, 13.2–13.7 and [Phase 1 records 66, 68 and 75](https://github.com/mplepera-ai/EOD/tree/c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3/docs/design/phase1-design-baseline-revA) distinguish recognition, devotion and reach. The minimum applies to the active awakening scenario only. Campaign defeat, dormancy, geographic reach and rival gods remain outside R1. Existing [save replay](../../../../game/persistence/snapshots/settlement_validation.gd#L79-L99) checks exact events and state. Any future rule change needs separate compatibility review. This branch leaves gameplay, UI, saves and construction untouched.
