# Phase 1D.3.3 · Continuous play and checkpoint verification

**Draft for independent review. Hold 1D acceptance.** The scene reached tick 1800 on the first completed frame past 30 minutes with the same world as PR #11. Checkpoint delays, visible stalls and a finite save horizon remain. No change to gameplay formulas, history retention, benchmark launcher, #10 or hardware scope.

[Dispatch](https://github.com/mplepera-ai/EOD/blob/0b0744d3f6f1def817fc08e20186bbc9565b7139/notes/1b-gameplay-prompts/post-audit/Codex_1D_3_3.md) · [Decision](https://github.com/mplepera-ai/EOD/blob/0b0744d3f6f1def817fc08e20186bbc9565b7139/notes/1b-gameplay-prompts/post-audit/ADR-1D.3.2.md) · [Implementation and rollback](implementation.md) · [Tables](measurements.md) · [Commands](reproduce.md) · [Raw evidence](evidence/) · [Archive proposal](archive-proposal.md) · [Claude re-audit](reaudit.md)

| Reference | Pin |
|---|---|
| Draft base, PR #12 | `fix/1d3-2-continuous-play` at `f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87` |
| Gameplay oracle, PR #11 | `ef043c4837d6691943a49830da3863d1de4d2e33` |
| Candidate | `fix/1d3-3-clock-checkpoints` at implementation commit `30f8f77bcc447f44eaf752431eec3d2bad365ada` |
| Final game tree | `e95c007fcac89256fb30cf746d2636debdf3372a` |
| Changed paths and original heads | [13 game files](changes.txt) · [base inventory](evidence/refs) |

The PR description records the delivery SHA including these notes. Review the code at the candidate head. Test scripts and evidence are separate from the game. The frozen [host and executable](evidence/machine.txt) record covers all local runs. Software Vulkan on Linux, Mobile renderer, a four-core CPU quota and a 15 fps cap are conditions of observation. These measurements cannot qualify a phone.

## Clock results

| Test | PR #12 | Candidate |
|---|---|---|
| Reviewer's sixteen delayed frames at 1× | 2.021853 credited in 4.078981 s | 4.429627 credited in 4.429916 s |
| Short rendered 1× at first frame past 40 s | 36 ticks, 0.960471 pending | 40 ticks, 0.044308 pending |
| Fast at first frame past 27 s | 88 ticks, 0.089047 pending | 107 ticks, 0.205812 pending |
| Fast tick 108 committed | 32.830908 s | 27.140889 s |
| Long 1× at 1800 s | Last recorded tick 1651 before the threshold, 1652 at 1800.078973 s | 1800 at the first completed frame, 1800.184920 s |
| Long 1× endpoint | Tick 1800 observed at 1970.645054 s | Tick 1800 committed at 1800.040245 s |

The long parent column uses the [pinned #12 trace](../1d3-2/evidence/desktop.log), which sampled completed ticks. The short parent runs were repeated on this host. All new rendered tests record every frame. No fixed FPS time override, artificial steps, speed change during the measured interval or checkpoint pause was used. Inputs were scripted. The separate [UI test](evidence/final-workers.log) covers ordinary mouse and key delivery. Owner play remains outstanding.

[Long trace](evidence/desktop.log) · [Endpoint](evidence/desktop/endpoint.png) · [Fast retry](evidence/after-Fast-0.log) · [Failed Fast trial](evidence/fast-crossed-input.log)

* Across 13,656 frames the 1× run committed 1800 steps, at most one per frame, with zero failures and no whole backlog at a sample. Godot supplied 1646.810816 seconds. The initial pre-pause balance was 0.025314 ticks. At the deadline sample the runner held 0.015341 ticks. The remaining 0.194893 seconds between sample and observation, including button dispatch, fit in the 0.199318-second frame. Pause settled the balance to 0.214569. The elapsed-time invariant held throughout.
* The 1× gaps were 118.514 ms median, 202.826 ms p95 and 1675.292 ms maximum. Six exceeded 500 ms. The two longest were at tick 1 and just after rain, with 1595.580 ms and 1324.154 ms respectively between the later node sample and post-draw. Tick 36 had the slowest simulation call, 185.987 ms. The wall clock recovered, but these stalls fail a freeze-free experience.
* In the first Fast attempt a 2.868084-second frame gap left several whole ticks due. A later frame crossed 17 → 21 in four ordered steps. The post-draw test could no longer cast at 20. It asserted and was terminated, exit 143. No late cast was substituted. A fresh run using the same engine and frame settings delivered the correct input, reached tick 108 just after the nominal deadline and matched the oracle. It used at most four steps per frame, peaking at five whole ticks pending after a frame and clearing the backlog. The temporal resolution of player input during stalls remains an experience risk. The test exit condition now also requires the deadline frame if the goal is reached early.
* The 1× run cast at 20, checked the West Ridge cairn at 56, inspected villager 12 at 60, and inspected object 105 at 600 and 1080. Those two object cards were identical. The [832×468 image](evidence/desktop/endpoint.png) shows the Rain button covering part of the top reserve line. Track this independently for the later touch work. No UI redesign is included.

## Checkpoints

F7 and F8 now perform one complete history replay per distinct authoritative input. Verified readback remains mandatory. The timed path exercises an actual save, restore, replacement with byte-checked backup and fallback from a deliberately truncated primary. See [all cold and warmed samples](measurements.md#f7-and-f8-until-usable) and the [inclusive stage breakdown](measurements.md#inclusive-stage-times-summed-per-action).

| Tick 1800 operation | #12 until usable | Candidate until usable | Replay calls | Candidate feedback / worst gap |
|---|---:|---:|---:|---:|
| Isolated warm F7, new | 47.398 s | 26.986 s | 2 → 1 | 551 / 551 ms |
| Isolated warm F8, primary | 38.146 s | 20.907 s | 2 → 1 | 265 / 404 ms |
| Isolated warm F7, replace | 90.016 s | 51.091 s | 4 → 2 | 380 / 422 ms |
| Isolated warm F8, backup | 33.706 s | 22.335 s | 2 → 1 | 180 / 516 ms |
| Fresh process F8 | 53.376 s | 38.611 s | 2 → 1 | 15,706 / 15,706 ms |

In the isolated replacement, snapshot creation took 184 ms, validation 21.769 s including 12.347 s of settlement replay, canonical encoding 13.309 s and decoding 4.984 s. Packing and unpacking totaled 248 ms. The measured write and flush together took under 5 ms. The two renames took 12 ms. Full verification and representation costs dominate the raw write. Readback and backup checks stay mandatory.

The primary 56/600/1800 cold and warm runs shared CPU with other regressions. Host contention varied. For example the warm 600 fresh save took 16.702 s on the parent and 28.136 s on the candidate. The candidate's cold 56 first feedback took 34.001 s. These timings include renderer startup costs and cannot support a speedup ratio. The additional cold readers and isolated 1800 pair ran sequentially without other tests. One observation per condition establishes the existence of long waits. Further repetitions would be necessary for latency guarantees.

**Proposed desktop usability screen for review.** Use the existing [input and initial load goals](../../game/performance/DEVICE_PROCEDURE.md) to propose first drawn acknowledgment and wheel response under 100 ms, no blocked interaction gap over 100 ms, and ≤5 s from checkpoint input to usable controls or from quit to exit at all three ages. This proposal extends the load target to checkpoints and shutdown. It does not relax any governing performance requirement. Wheel movement and status updates worked during busy periods, but camera response time was not independently timed. The measured waits and frame gaps already fail this proposal.

The [original quit failure](evidence/before-quit-1800.log) is present at all three ages despite successful reads and zero exits. The [final tick-1800 quit](evidence/after-quit-1800.log) recovered the exact world without diagnostics, but blocked for 28.234 s. The 56 and 600 joins took 2.897 and 13.586 s. Treat safe exit and timely exit separately.

## Maintenance and storage

| Route | Tick 600, #12 → candidate | Tick 1800, #12 → candidate | Candidate display at 600 / 1800 |
|---|---:|---:|---:|
| Focus, rain | 59.218 → 57.155 ms | 115.907 → 50.473 ms | 18.542 / 32.270 ms |
| Focus, silence | 75.303 → 47.865 ms | 99.348 → 56.810 ms | 11.939 / 20.980 ms |
| Drought, rain | 49.812 → 47.649 ms | 53.506 → 55.916 ms | 14.967 / 21.054 ms |
| Drought, silence | 58.233 → 40.910 ms | 52.304 → 46.408 ms | 11.944 / 11.513 ms |

**Four of eight exact medians missed the under-50 ms screen.** Focus rain missed twice. Focus silence and Drought rain missed at 1800. Drought rain at 1800 was 2.410 ms slower in this sample. Host variation and three repetitions limit inference. The worst candidate advance in the late windows was 153.105 ms near Drought silence 600. The worst display was 122.715 ms near Focus silence 600. See the [serial windows](measurements.md#serial-25-tick-windows) for all 3,600 samples summarized by route. The exact median uses three samples, so nearest-rank p95 equals maximum. Each surrounding window includes 75 samples and is shown separately. The original TC probes also ran on each build. They report three-tick medians ending two ticks after each requested center.

At tick 1800 the matrix recorded **247,039 / 218,242 / 221,526 / 218,200 bytes** for Focus rain, Focus silence, Drought rain and Drought silence. Every sample was below 2 MB and 5 MB. Repeated writes can differ in compressed size with envelope timestamps. The complete Focus rain envelope needed 7,678,250 decoded bytes. The independent 16 MiB ceiling still applies.

[Boundary writer](evidence/limit-write.log) · [Reader in a fresh process](evidence/limit-read.log). We measured each tick from 4200 through 4224. Sizes both fell and rose. At 4223 the game saved 16,774,119 decoded bytes in 530,171 stored bytes with 3,097 bytes of decoded headroom. The next envelope required 16,827,571 bytes. The refusal named the decoded limit, left the live snapshot and prior bytes unchanged and permitted continued play. The restored 4223 world advanced 13 steps to the same 4236 digest as the live world advancing 12 from refusal. No universal maximum tick or successful future save is implied. [The lossless archive design](archive-proposal.md) is a proposal only.

## Verification record

* [Final gameplay and benchmark](evidence/full.log) passed all 1,367 targeted and 5,177 historical gameplay checks across 56 historical groups. The separate [benchmark run](evidence/full/android/output.txt) had exactly the known production gameplay shell launcher failure. The launcher remains unchanged. Earlier working and clean export runs agree.
* [Correction checks](evidence/final-startup.log) cover eight profiles, assertion suppression, refusal and retry, allocator, cards and five protected services. [Faults](evidence/faults.log) include 16 atomic mutations, two broken anchors, stale and invalid commands and an external allocator gap. [Storage](evidence/bad.log) covers 20 malformed cases, four publication failures and retry. [Recovery](evidence/recovery.log) covers plain and compressed generations. [Readback](evidence/readback.log) adds caller aliasing, substituted signed data, forged fallback and swapped backup. The [worker run](evidence/final-workers.log) covers duplicate controls, pending targets, missing save, startup refusal, stale completion, debt and restart.
* All eight adverse inputs failed for [plain](evidence/forgeries.log) and [compressed](evidence/containers.log) Focus files, while the unchanged control loaded. The float cannot be encoded as a signed canonical float. It exercises refusal before signing. Seven other cases re-sign altered data. [Earlier fixtures](evidence/cross.log) include #4, #7 and #8 and a #8 forgery set. [#9 Move history](evidence/after-move.log) loaded and continued identically on #11 and the candidate, including mixed history and downgrade rejection.
* The [four route comparisons](measurements.md#slots-and-continuations) matched all 28 canonical records at 56, 108, 300, 600, 1080, 1800 and 1812. Each record covers state, RNG, ledger order, edges, next ID, memories, WHY and cards. All 24 new-process +12 continuations matched. The five inherited restart suites produced 25 matching transcripts. No first divergent tick or canonical byte was identified in the comparisons. Digests compare sampled records, without claiming unsampled states or timestamped container bytes are identical.
* [West Ridge](evidence/focus_capture/05-cairn.png) retained object 105, event 486 and builders 6/12/13. The [silence control](evidence/focus_capture/08-silence.png) produced no cairn. [Dual evidence](evidence/paired/12.png), [blocked table](evidence/table_capture/table.png), [early](evidence/drought_capture/harvest-early.png), [late](evidence/drought_capture/harvest-late.png) and [unassisted](evidence/drought_capture/harvest-silence.png) scenes use scripted captures. Five-power regressions are in the gameplay suite.

The first candidate `e992f568e4aa783de00a6b3a9d5b01aaa7e57261` supplied the initial suites, matrix writers/readers, faults, count probes, legacy and horizon checks, and primary cold/warm recordings. The only subsequent game delta was the shutdown wakeup correction. The final tree was used for the repeated full suites, startup and clock, end-to-end UI and quit tests, rendered captures, H2 growth/reload, isolated reads and warm pair, desktop timing and serial maintenance. The earlier diagnostic is kept in [quit-probe.log](evidence/quit-probe.log). Failed trials are excluded from passing counts.

## Seven gates

| Gate | Recommendation |
|---|---|
| Logic | Author regressions pass. Independent review of both live forks and operation-local proofs remains due. |
| Compatibility | Sampled #11 states, independent restarts and legacy fixtures agree. Keep downgrade rejection. |
| Endurance | Hold. The real-time deadline is met within one frame. Long waits and decoded capacity still constrain play. |
| Meaning | No observed change to costs, witnesses, outcomes or sacred construction. Retain the independent causal challenge. |
| Experience | Hold for visible stalls, late maintenance, Fast input windows, checkpoint waits, small-screen overlap and owner play. |
| Scope | Software correction only. Preserve #10, keep 1E.2 queued and leave hardware qualification deferred. |
| Explainability | Cards, linked memories and WHY agree at all sampled marks. Require independent verification of incomplete chains and prior evidence. |

Stop at the draft. No merge or automatic 1D approval.
