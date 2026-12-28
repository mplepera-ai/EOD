# 1D.3.2 · Continuous play and save architecture

Draft for independent review against [PR #11](https://github.com/mplepera-ai/EOD/pull/11) at `ef043c4837d6691943a49830da3863d1de4d2e33`. Review the immutable head recorded on the PR. The tested game is commit `50143c1654cdad808f355b3e04db65b36512d70f`, tree `20ebbd7611f61d04d9a7c180cfb1121ce5ca9dc1`. Subsequent commits contain only review material. The [24 game paths](changes.txt) cover the live and storage corrections in separate commits. All other changes are in this directory.

[Architecture and rollback](architecture.md) · [Commands](reproduce.md) · [Measurements](measurements.md) · [Evidence](evidence/) · [Independent re-audit](reaudit.md)

## What the correction changes

The parent revalidated the entire played history on every advance and cast. Two forks now independently execute just the requested transition from the same sealed revision. The session publishes only after exact comparison and ordered event and intent checks. The ledger shares its immutable tree and maintains sparse indexes. Cards use those indexes. External input still undergoes full historical replay.

Checkpoints retain the complete signed JSON envelope inside a lossless Zstandard wrapper. A detached worker checks and saves or restores while the scene is paused. It provides elapsed progress. Persistence latency and the finite decoded limit remain open. Treat all input in this record as scripted. No human owner session, phone, platform export or hardware qualification took place.

## Live evidence

The isolated three-step TC window ending at tick 110 fell from 1,020 to 10 ms median. At 602 it fell from 6,208 to 23 ms. The table labels each three-tick window by its final tick. Under shared-host load the parent took 12,834.884 ms at 600 and 70,996.735 ms at 1800, plus 799.948 and 2,507.275 ms for refresh. The corrected single observations were 94.001 and 99.755 ms plus 16.347 and 44.518 ms for refresh. Rain at 20 took 487.283 vs 53.441 ms and a refused cost 0.122 vs 0.171 ms. The first runs had overlapping CPU and storage work. Use the isolated trials below to assess the provisional desktop screen.

Three serial repetitions on a pinned CPU covered each route and six 25-tick windows, for 1,800 individual steps with refresh. Exact medians have three samples each. Each surrounding window has 75. Maintenance is every twelfth tick.

| Route | Exact 600 ms | Exact 1800 ms | Window median at 1800 | Window p95 | Window max |
|---|---:|---:|---:|---:|---:|
| Focus, rain | 55.435 | 52.873 | 15.068 | 61.964 | 83.781 |
| Focus, silence | 65.604 | 67.456 | 13.174 | 74.853 | 111.021 |
| Drought, rain | 37.236 | 39.801 | 13.981 | 52.090 | 88.966 |
| Drought, silence | 40.584 | 45.161 | 13.138 | 47.372 | 160.018 |

**Both focus routes miss the provisional 50 ms screen at the exact late maintenance ticks.** All late window medians clear it. Across the full set the worst advance took 262.300 ms and worst display refresh took 119.286 ms. Ordinary medians span 11.548–13.438 ms and maintenance medians 43.147–59.314 ms. Keep the timing gate open. The repeated checks and underlying rules are unchanged.

The [instrumented run](evidence/trace.log) counted historical replay, ledger snapshots, session snapshots and canonical encodes. The counts stayed at **1 / 76 / 68 / 0** from initialization through the cast and six displayed boundaries. A full snapshot and external restore raised them to **2 / 80 / 69 / 0**. One more live step and refresh left those values unchanged. A scan after restore independently checked the rebuilt social, claim, display and latest-cause indexes.

At 600 and 1800 the focus rain ledger held 2,354 and 5,741 events respectively. At both marks each fork copied 355 index references, visited 70 social entries and 18 claims and collected zero prefix events. The display used 267 cues plus three supporting decision lookups. The new tails held 25 and 23 events. [Fault injection](evidence/faults.log) rejected 16 proposed changes, two broken anchors, invalid and stale commands and an external allocation gap. It checked atomic failure, deferred writers, indexes and a successful retry. The same rules execute on both forks, so a shared rule error remains a risk. Historical replay and comparison with #11 provide separate checks.

## Actual desktop scene

[The live walkthrough](evidence/desktop.log) ran the normal Sacred Focus scene at 1× on Xvfb, Vulkan Mobile and llvmpipe (LLVM 19.1.7), at 832×468 with a 15 fps cap. The speed was selected after six paused frames. The timer uses the monotonic wall clock. No forced delta, headless substitution or scheduler change was used. The host is a software renderer. The [endpoint](evidence/desktop/endpoint.png) shows the top power bar crowding the reserve text at this width. This is a timing run, with layout qualification pending.

**At 30 minutes the scene had reported 1,651 ticks.** Tick 1651 appeared at 1,799.050 s and 1652 at 1,800.079 s. Continuing without interruption, it reached tick 1800 after **1,970.645 s** (32 min 50.645 s), with 14,886 frames and no errors. No frame ended with a whole tick pending. Peak pending was 0.999925 ticks and final pending was 0.012812. The 170.645 s deficit against wall time means this host did not sustain real-time pace even with an empty whole-tick queue. The runner measures supplied engine time. These observations do not isolate the share of rendering, scheduling and gameplay in that deficit.

Frame gaps were 119.404 ms median, 203.386 ms p95 and 1,472.973 ms maximum at tick 1. There were 3,095 gaps of at least 150 ms, including 921.879 ms at the rain cast and 681.122 ms at tick 986. The injected rain, villager 12 tap and two inspections of 105 succeeded. The two cairn cards at 600 and 1080 matched byte for byte. The final state matched #11 at `197c6705a27f8e9186e0fc9d40f20f7544ff77a60b597a227405cc6af1d5bcf6`.

The separate [Fast run](evidence/fast.log) used 960×540 and the same renderer and cap. It reached 108 in 35.896 s across 204 frames with zero backlog frames, a 1.654 s worst gap and the exact parent digest. This was slower than the nominal 27 s.

## Storage and recovery

The [trial on parent files](evidence/before/trial/finaltrial.log) measured 246,971 bytes with Zstandard and 324,389 with gzip for the focus rain envelope at 1800, excluding the wrapper. The values below use physical file lengths including the wrapper, with a fresh slot per mark. H2 also exercised replacement in the same slot. Timestamps in separately created envelopes account for small variation in compressed size. The authoritative snapshot hashes match.

| Route at 1800 | Parent plain / candidate decoded | Fresh slot | H2 replacement |
|---|---:|---:|---:|
| Focus, rain at 20 | 7,678,250 | 247,039 | 247,045 |
| Focus, silence | 6,923,812 | 218,245 | 218,248 |
| Drought, rain at 20 | 7,092,975 | 221,529 | 221,538 |
| Drought, silence | 6,923,573 | 218,192 | 218,201 |

The parent first exceeded the 2 MB warning at sampled tick 600 and the 5 MB hard threshold at sampled tick 1800 on all four routes. Every corrected mark is under both. The [first extended run](evidence/window/horizon.log) and [repeat](evidence/after/m-focus_rain20/horizon.log) agreed through 4200. The repeat measured 316,206 / 9,910,376 bytes stored / decoded at 2400, 457,027 / 14,453,157 at 3600 and 528,979 / 16,732,479 at 4200. **4400 was the first sampled refusal**, with 17,491,735 decoded bytes exceeding the independent 16 MiB limit. The session still advanced twelve ticks. The exact crossing within that interval and other routes' later limits are unknown. See the separate archive proposal in the architecture note. No history was pruned.

At 1800 the fresh-slot focus rain service call took 101.74 s under shared load. The physical write and flush took 10.8 ms, temporary verification 64.70 s. Load took 64.51 s and session reconstruction another 36.83 s. No time is subtracted for validation. The fresh H2 process on the same route measured 18.10 s for load alone. The environment and overlapping jobs affect these numbers considerably.

The isolated rendered [first F7/F8 run](evidence/feedback.log) saved in 74.50 s and restored in 32.55 s. The worst gaps were 18.84 s and 367 ms. The first timer included initial scene rendering. [Repeating after twelve drawn frames](evidence/warm.log) yielded **44.90 s for save and 36.90 s for restore**, with worst gaps of 1.21 s and 449 ms. Both runs drew progress, accepted camera input, refused an overlapping job and a speed change, and restored the exact old boundary from twelve ticks ahead. [Save progress](evidence/warm/feedback-4194338.png) and [load progress](evidence/warm/feedback-4194339.png) were captured during operation. These gaps include screenshot readback. The test does not attribute the entire difference to one cause.

Keep persistence responsiveness open. Next, measure main-thread snapshot and handoff separately, then test whether completed proof work can be reused for exactly the same sealed revision without skipping any external or post-decode validation. Shutdown still joins a running job. See the architecture note for the replay count and later storage design.

[Malformed and interrupted writes](evidence/storage/bad.log) cover 20 refusals plus a short write, a substituted temporary file and both rename failures. [Fresh-process recovery](evidence/storage/recovery.log) covers plain and compressed generations and continuation. [Plain](evidence/xsave/forgeries.log) and [wrapped](evidence/xsave/containers.log) cases rejected all eight original corruptions and accepted the unchanged control. The float case fails encoding before signing. The seven representable lies fail semantic checks. A typed live fault separately covers the float. Rollback requires a protected plain slot or a fully verified compatible copy of its inner envelope.

## Determinism and retained gameplay

The comparator checked 28 parent checkpoints across focus and drought, silence and West Ridge rain. Each route covers 56, 108, 300, 600, 1080, 1800 and 1812. Exact canonical state, RNG, event ledger including IDs, next ID, ordered causal edges, memories, all spatial cards and current intent, memory and belief explanations match across parent, writer and separate reader. All 24 twelve-tick restart suffixes matched uninterrupted play. No divergent checkpoint was found. See the [parent](evidence/before/m-focus_rain20/oracle.log), [writer](evidence/after/m-focus_rain20/write.log) and [reader](evidence/after/m-focus_rain20/read.log) for an example.

* [West Ridge](evidence/shots.log) used rain at tick 20. Villager 7 told 6. [Villager 12](evidence/paired/12.png) kept a direct sighting and a distinct later report from 13. At 56, builders 6, 12 and 13 created [cairn 105](evidence/shots/05-cairn.png) with cause 486. [Silence](evidence/shots/08-silence.png) produced no cairn.
* [Drought](evidence/drought_capture.log) retained 6 beds in silence, 12 after rain at 20 and 8 after rain at 42. The carrier, checkpoint, delivery, replay, rain, growth, healing, Move and sign routes ran. [Unassisted continuation](evidence/after180/after180.log) still recorded 13 meals or rests after tick 144.
* [#11 checks](evidence/startup.log) cover eight startup profiles including assertion suppression, refusal and retry, allocator, cards, five services and 20 placement cases. The lint covers 151 scripts, up three for the new transition, storage and worker files. The suppressed build is a proxy. [Legacy Move](evidence/legacy.log) preserved untagged removal, mixed history, downgrade refusal and versioned Move digests. The table remained available for five meals and [adjacent placement](evidence/table_capture.log) succeeded.
* [Earlier saves](evidence/cross.log) from #4, #7 and two #8 checkpoints matched after twelve ticks. The [five restart sets](evidence/regress.log) matched prior transcripts. [Working](evidence/current.log) and [clean](evidence/clean.log) both passed 1,367 checks in 11 targeted suites and 5,177 gameplay checks in 56 groups. The [unchanged benchmark](evidence/clean/android/output.txt) exited 1 with the sole known failure, “production gameplay shell runnable from project” in P1A3. No assertion counts changed.

## Seven gates

| Gate | Evidence and disposition |
|---|---|
| Logic | Scripted checks pass. Independent challenge of revision ownership and transition proof requested. |
| Compatibility | Old plain and mixed histories and fresh restarts pass. EODZ files require this reader. |
| Endurance | Open. Review late cadence, checkpoint latency and the measured decoded ceiling. |
| Meaning | Four parent matrices match. No tuning or change to recognition, reserve or memory outcomes. |
| Experience | Open. Scripted desktop input only. Owner play, blind review and hardware remain pending. |
| Scope | Corrections and evidence only. No prior PR, prototype, launcher, scheduler or main changes. |
| Explainability | Parent WHY and card digests match. Direct and reported evidence, missing links and the original cairn chain remain distinct. |

Stop for independent review. No formal acceptance, integration or authorization for another phase.
