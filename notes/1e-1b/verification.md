# Echoes of Divinity · 1E.1b verification report

**Draft for independent review and owner play.** [Blind play](PLAY.md) · [Comparison](evidence/comparison.mp4) · [All measurements](activity.md) · [Reproduce](reproduce.md) · [Claude assignment](Claude_Audit.md)

## Provenance

| Item | Pin |
|---|---|
| Repository and branch | mplepera-ai/EOD · gameplay/1e1b-village-life |
| Assignment | docs/1b-gameplay-prompts at `cb1dc39e74610a6f5efc97d32a660b9b801f2e47` |
| Parent | draft #14 at `e9fa6552f42b059f3483ce630908e9f852abb69b` |
| Parent game tree | `32b0137d23c7d52090cba3532c9d4fb5e7e5d43c` |
| Implementation | `4ff91897aa5c150ea0da5195301d062a86ca6bc1`, `f786eb55afe73c3ae574d47f7029cee62ab55240`, then `72c6be44dc4f40efee85e5e14d7a0c9444e7a2f8` |
| Verified and delivered game tree | `7ebca052deb3835f34657608954c08f0b967d248` |
| Final revision | The draft PR records the complete delivery SHA. Use `git rev-parse HEAD HEAD:game` in the delivery checkout. Subsequent evidence and report commits leave the game tree unchanged. |
| Runtime | Godot 4.7.2.stable.official.ed1daf0bf, Linux, assertions enabled. Xvfb, Vulkan 1.4.305, Forward Mobile, llvmpipe LLVM 19.1.7. Dummy audio. |

Fetched all heads and checked the #14 head, tree and ancestry from develop at 78be78b in a separate clean worktree. Neither the #10 prototype nor #2 is an ancestor. No merge, integration change or import of the assignment branch. Main was c2b8cde. The [decision](rules.md) and [file rationale](changes.md) cover the design references, tradeoffs and isolation.

## Logic

**Verified for the exercised fixtures.** [258 focused checks](evidence/logs/logic2.log) cover competing claims, rotated ties, unavailable work, duplicate reservation, departed actors, stale intent, paired withdrawal, an invalid site, no repeated relief, released opportunities, transaction rollback, retry and disk faults. The first 32 bookings span all four commons and departure offsets 0, 1 and 2. The [single-household experiment](evidence/first/one.log) and [image](evidence/first/one.png) are intermediate. [The final replay](evidence/logs/first-final.log) independently matched a reload and 20 further ticks (122 checks). The final return is at 11, one tick later than in that experiment.

In the opening, Villager 6 has hunger pressure 1300 and no seat. Decision 46 sends them to table 52. They arrive at 4 and finish preparation at 7. Event 86 enables one additional diner. At 20, Villager 13 consumes that place in event 184 with parents 117 and 86, reducing hunger pressure 1520 → 320. No food or personal relief was created by setting the table.

[Geometry checks](paths.py) intersected 25,012 quiet, 25,566 Rain and 24,964 repeated-intervention movement segments with the authored cottage, fence, mill, pond and initial stone exclusion shapes. No tested intersection or doubled arrival point. Seven invalid Move destinations during work left state intact. A valid placement at (−1300, 0) cm at tick 2 preserved service and replay. Removing the placement revision then failed restoration. These checks cover the authored fixture and selected commands. They do not prove collision-free motion under every sequence or prevent every passing visual overlap.

## Participation

The [original probe](evidence/initial.txt) reproduced the owner finding before edits. In silence and Rain respectively, 25 and 23 people never moved, 14 and 12 of them showed only home labels, and an average 27.62 and 26.71 cards explicitly said idle. All 40 were labelled idle at 20. Only 12 were on eligible household lanes. The matched proxy measurements now show zero people stationary throughout, and two seconds per route with no movement, down from 54 and 39. That is a movement check only.

| Route and sample | Parent engaged | Village engaged | Village excluding rest | Mean engaged | Idle person-seconds, parent → village |
|---|---:|---:|---:|---:|---:|
| Silence 1–120 | 9.23% | 62.00% | 58.73% | 24.80 | 3,905 → 901 |
| West Rain 1–120 | 10.96% | 62.48% | 59.25% | 24.99 | 3,705 → 880 |
| Silence 1–1800 | 8.30% | 59.64% | 54.70% | 23.86 | 62,002 → 13,655 |
| West Rain 1–1800 | 9.57% | 60.41% | 55.45% | 24.16 | 60,816 → 14,223 |
| Two casts 1–1800 | — | 59.40% | 54.40% | 23.76 | — → 13,976 |

The 60–75% tuning goal is met in both matched openings. Full silence and repeated intervention fall short by 0.36 and 0.60 percentage points. All three routes are below it without rest. Travel and conversation account for much of the change. In the quiet opening 1,407 of 2,976 engaged seconds are travel and 1,016 are conversation. Excluding travel alone gives 32.69% engagement. Frequent reuse of the same destinations and a visible decision rhythm are real limitations. No waking-hour filter or occupancy controller.

The [tables](activity.md) include 121–600, 601–1800, startup 0–119, peak/mean idle counts, longest spells, participation, all-idle periods, retries and completions by household. [Underlying counters](evidence/stats.json) and [access checks](evidence/access.txt) include every one of the original 28 excluded people. All 40 ate or rested by 56 in silence, 68 with Rain, and 44 with two casts. The matching no-participation-at-home counts fell from 15 and 13 to zero. Every village route has 40 participants in each primary window. The longest continuous stretch with no engagement of any kind was 51 seconds quiet, 48 Rain and 51 repeated. The longest gap between actual meals or rests including endpoints was 96, 84 and 72 seconds respectively. There were 179, 181 and 183 consumed extra settings.

**How to count.** [The observer](survey.gd) uses the same 40 actors, starting camera, 1× injected scene clock and one sample per tick at 0 through 1800. West Ridge Rain at 20 uses the held preview and a single Confirm. The repeated fixture uses West 29 and East 42. The observer reads detached state after commands. Each SAMPLE entry is ID, primary state, intent, job phase, displayed activity, position in cm and decision ID. EVENT rows are relevant outcomes with IDs, tick, kind, actors, targets, parents, action, deltas and location.

Apply the job first. A motionless failed lease is blocked, a reservation waiting, actual arrival or effect classified by work type. Pickup counts on pickup only. A motionless hold afterward waits. Otherwise displacement along the actual route counts as travel, including the final return. Next consider the clearing, current report participants, final displacement, recorded denials, then idle. A new action and a last return can coincide. Check the prior route at a boundary. No unknown states occurred. Active includes work, directed travel, current social exchange, eating, rest and sacred participation. No credit for an invitation alone, old speech, blocked time, idle poses or a new label. Check unique completion decisions and actual effects against positions and causal records. The stricter idle measure differs from the owner's string match because it excludes past speech from engagement and resolves simultaneous return motion. Blocked retry counts in the table track subsequent engagement. The access audit separately includes carry-in blocks and requires a later meal or rest. In silence 41 of 47 such opening blocks preceded service before 120, in Rain 43 of 50. The window can end before the next chance.

## Meaning

In silence, Villager 15's decision 211 leads to pickup 263 at 28, then watering 291 at 34. Villager 14 tends the row in event 368 at 38. Villager 24 supplies the other plot at 46. Both available loads are real. Rain at 25 or 29 cancels before or after pickup with two free and zero delivered. Without Rain one has been delivered by 34. In the two-cast run events 335 and 487 end trips without delivery. Other work continues. No claim of fully rescuing the harvest.

After missing a seat, 7 meets 8 at the next opportunity. Event 234 at 22 cites decisions 111 and 112, and both social pressures fall 1825 → 1765. In the Rain run a separate real report from 7 to 6 at 24 cites 203, 242 and 243 (event 281). Villager 7 eats at 44 in event 425. At 56, 7 is unsure and has no belief recorded. Villager 6 heard the report and considers a valley keeper possible. Direct witnesses 11 and 14 also entertain this interpretation. Villager 39 has no story. On the two-cast route 7 instead considers a passing cloud. The 56 cards and 108 follow-ups are in the VIEW rows of the [Rain log](evidence/logs/village-rain.log.gz) and [two-cast log](evidence/logs/village-repeat.log.gz).

The legacy route reproduces [event 486, cairn 105 and actors 6, 12, 13](evidence/regression/candidate/logs/meaning.log) at 56. In the new Rain fixture proposal 448 cites 216, 226, 281 and 285. Willingness 491 cites that proposal and decisions 449, 453, 455. Arrival 504 precedes event 511, cairn 104, actors 6, 11, 14. No new gameplay rule requires those identities or any cairn.

## Compatibility

The original Focus and Drought routes retain their historical behavior. [Inherited checker](evidence/regression/candidate/check.txt) and [original parent checker](evidence/regression/legacy/check.txt) use distinct logs. Both keep 1,367 focused checks. Historical gameplay passes 5,177 on the parent and 5,179 here across 56 groups. The extra two are the existing dependency checks applied to daily_life.gd. An early run stopped on the old count. The exact new requirement includes both inventories and all dependency markers. The unaltered benchmark launcher still has exactly the one known failure, “production gameplay shell runnable from project”. No gameplay launcher change was shipped.

The scene inventory went from eight to nine, including strict Village Life slot and EODZ registration. Original archive output still matches byte for byte. The old references were never regenerated in place. Fresh parent Fast controls matched across both inherited runs. [V1 controls](evidence/controls/v1-final.log) accepted 8 and refused 48 including valid and altered 109–111 rows from three retained live overshoots. The parent reached 108 and candidate Touch and Discovery reached 111. Both matched the corresponding fresh silence reference. Their live 1× runs each committed 1800 ticks, in 1801.057429 and 1800.875726 seconds respectively (4,254 and 2,949 draws). The inherited probe includes clock holds, focus changes, worker shutdown, backup faults and 25 identical historical restart outputs across five checkpoints. Production startup with assertions and with assertions removed in a disposable tree produced the same Village Life authority at 56, `85e59fd6a4c29cc3b51270595f15b0360f06697fb4dcc80b329bf1867749f619`. This checks for side effects inside assertions. Export qualification remains open.

Legacy Focus Rain still saved 16,774,119 decoded bytes at 4223, refused at 4224 and continued identically at 4236. The village retains both existing caps and refuses earlier because it records more real outcomes. [Silence](evidence/logs/silence-write.log) and [Rain](evidence/logs/rain-write.log) sizes below are decoded / stored bytes.

| Tick | Silence | West Rain |
|---|---:|---:|
| 20 | 354,371 / 15,173 | 412,317 / 17,649 |
| 56 | 851,451 / 34,272 | 888,787 / 36,834 |
| 108 | 1,383,476 / 51,544 | 1,467,466 / 56,772 |
| 300 | 2,846,827 / 99,836 | 2,972,292 / 107,249 |
| 600 | 5,077,523 / 171,970 | 5,263,792 / 183,512 |
| 1800 | 14,314,431 / 486,036 | 14,736,911 / 508,830 |
| 2040 | 16,176,833 / size probe | 16,633,821 / size probe |
| 2160 | 17,083,923 / refused | 17,601,149 / refused |

2160 was the **first sampled refusal** on both. The exact boundary lies between the last under-limit size and the refusal. Both continued to 2172 and recovered the identical 1800 generation. No evidence of destructive migration. The disk tests also cover pre-I/O mismatch, a foreign generation, a failed rename with a good backup, truncation and neither generation usable. Twelve mutations were rejected in both re-signed JSON and EODZ as well as direct restore. These include intention, partner, target type, time, seat, origin, duplication, omission, false benefit, evidence and profile.

## Endurance

[Raw result summary](evidence/verified.txt). For each matched route compare plain 1× against inspection 1×, plain Fast and inspection Fast. Camera, reduced motion, cycling and repeated pose updates preserve authority. Compare zero, 20, 56, 108, 120, 300, 600 and 1800, with extra controls at 109–111. New write/read processes match all 13 snapshots per route (0, 2, 5, 7, 20, 24, 28, 33, 56, 108, 300, 600, 1800), including contention, trips, service and reciprocal meetings. Each matches its own extra 12 ticks after restore. Full authority, IDs, ledger and edges, jobs and reservation state, RNG, memories, cards and explanations matched. At 1800 there were 8,921 events in silence and 9,303 with Rain.

| Live village run | Elapsed at first deadline / tick | Last commit time / tick | Last observed draw | Admitted at that draw | Draws | Pending on Pause |
|---|---|---|---|---|---:|---:|
| [1× Rain](evidence/logs/life-desktop.log) | 1800.052840 / 1799 | 1800.335220 / 1800 | 1800.640522 | 1800.063317 | 3,646 | 0.480717 |
| [Fast silence](evidence/logs/life-fast.log) | 27.322388 / 96 | 29.427575 / 108 | 29.958683 | 116.170432 | 29 | 12.056724 |

Times are seconds from the live start. Draws count actual post-draw callbacks. Admission is simulation time, with the additional credit between final draw and Pause retained. These runs use real PlayClock time. The 1× test included West Rain at 20 and inspections at 60, 600, 1080. At most four steps committed per draw. All visible catch-up indicators agreed with runner status. 1× had 1,513 gaps of at least 500 ms, worst 4.661209 s. Fast had 28, worst 2.208170 s, with a peak observed debt of 13.165212 s. Fast did not sustain 4× throughput on this shared software renderer. The endpoint still matches exact tick 108. Smoothness and device performance remain unqualified.

## Experience

[Two uncut minutes](evidence/comparison.mp4), silence, cards closed, identical home view at 832×468 on each side. Captured after drawing every 100 ms of injected 1× scene time, then encoded offline. 1,200 frames at 10 fps, no audio. Native timing is reported separately above. Frame 1200 was also sampled to check the final route. The six rendered input fixtures completed 40,787 checks including inherited per-frame assertions. They exercised real viewport input at 1280×720, 832×468, 640×360 and 1024×768 with simulated safe insets, crowded selection, both text sizes, reduced motion, preview holds, invalid/cancel/confirm, five powers, Replay and keyboard worker save/load. Additional close views passed 2,281 checks.

- [Opening](evidence/pics/render-normal/opening.png) · [work](evidence/pics/render-normal/chores.png) · [company](evidence/pics/render-normal/life-16.png) · [later quiet interval](evidence/pics/render-normal/life-116.png)
- [Pond](evidence/pics/close/pond.png) · [carry](evidence/pics/close/carrying.png) · [pour](evidence/pics/close/pouring.png) · [crop](evidence/pics/close/crop.png)
- [Before interruption](evidence/pics/render-interrupt/before.png) · [Rain](evidence/pics/render-interrupt/rain.png) · [return](evidence/pics/render-interrupt/reason.png)
- [Small large text](evidence/pics/render-small/large.png) · [tablet](evidence/pics/render-tablet/large.png) · [reduced](evidence/pics/render-normal/reduced.png) · [save progress](evidence/pics/render-normal/progress.png)

The home view shows separated gathering points and returns, and bucket visibility matches pickup and removal. Hands, feet and head turns are much easier to distinguish up close. Some distant actors partly disappear behind wheat, roofs, hints or the bottom bar. The short legs of a trip can look brisk, especially across a household. The geometry probe checks points and segments. It does not model animated silhouettes. Readability, personality, rhythm and enjoyment need an owner playtest.

## Scope

No new economy, harvest job, planting, wood, maintenance inventory, offerings, day cycle, player roster, unrestricted navigation, combat or explanation browser. Unsupported chores await genuine conditions and resources. A clean ZIP extraction at the delivered game tree [launched the scene directly](evidence/controls/zip-view.log) and [matched the tick-56 startup digest](evidence/controls/zip-check.log). The project default is still the benchmark. No release export, device run, hardware tuning, merge or 1E.2 work.

## Explainability

[Changes and tradeoffs](changes.md) document the original exclusion, new pressure gates, ordering, cooldowns, work leases, historical checks and two corrective findings. The initial tick differs intentionally between scenarios. At tick 36 the corrected stale-partner guard first changes the earlier trial. That trial exposed the silence starvation of 42 and 43 missed by the opening. All village acceptance figures here use the corrected game tree. No unresolved hash difference appeared within a matched route. Human interpretation remains pending. Stop for the [independent audit](Claude_Audit.md) and [owner play](PLAY.md).
