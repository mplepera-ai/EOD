# Session 4 · Resources and construction

**B4a · Ready for independent verification · 30 December 2026**

[Withdrawal fix](B4a/B-CANCEL-01.md) · [Script fix](B4a/B-SCRIPT-01.md) · [Reproduce](B4a/reproduce.md) · [Source pins](B4a/pins.txt) · [Manifest](B4a/checksums.sha256) · [Draft PR 18](https://github.com/mplepera-ai/EOD/pull/18) · [Previous handoff](https://github.com/mplepera-ai/EOD/blob/f4ff93549fee8f40b0959ac3173e25bae7d7870f/notes/parallel/building/HANDOFF.md)

Withdrawing the shed while the yard holds all six logs now lets the household build its home. If the worker moves away from the completed frame instead of taking the scripted cancellation, the worker returns and delivers the next load. Both fixes are confined to the scripted worker policy. Explicit attempts to reserve a withdrawn proposal or cancel during a carry are still refused.

## Source and scope

Matthew dispatched [B4a only](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/post-audit-actions.md). The [roadmap](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/04-building.md), [working agreement](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/contracts.md), [owner decisions](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/first-home-contract.md) and [original audit](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/review-G5-V5-B4-R5.md) were read at `docs/1b-gameplay-prompts` revision `1527d5742a5d2b94761619826c233612c98bac5c`.

| Checkpoint | Commit or tree |
| --- | --- |
| Worktree | Separate `b4a` checkout on `prototype/resources-construction` tracking `origin/prototype/resources-construction`. Clean on entry. No newer branch work at intake. No uncommitted files required. |
| Base | `develop` at `7156d5c8ac0216bc169156a94a5b321b247c61db` |
| Tested B4 code | [`b040932f254cc71837b5727a2545d2b0f24652a3`](https://github.com/mplepera-ai/EOD/commit/b040932f254cc71837b5727a2545d2b0f24652a3) |
| Starting handoff | [`f4ff93549fee8f40b0959ac3173e25bae7d7870f`](https://github.com/mplepera-ai/EOD/commit/f4ff93549fee8f40b0959ac3173e25bae7d7870f) · direct child of B4 code, identical game tree `41407df64422dfa91e1969985013f86997db2180` · [70 checksums verified](B4a/verify.txt) |
| Failing tests | [`f4b730263d62e100dc1d298f0262c30a7e55e337`](https://github.com/mplepera-ai/EOD/commit/f4b730263d62e100dc1d298f0262c30a7e55e337) · adds [test_withdrawal.gd](https://github.com/mplepera-ai/EOD/blob/f4b730263d62e100dc1d298f0262c30a7e55e337/game/prototypes/eod_build/test_withdrawal.gd) |
| B-CANCEL-01 only | [`9e00f343868e77358dc1ae060e354ff40bf7b474`](https://github.com/mplepera-ai/EOD/commit/9e00f343868e77358dc1ae060e354ff40bf7b474) · skip cancelled proposals before reservation |
| Tested B4a code | [`b25a82bcaa8c89303bd5f9fcc4f017ee325c9e66`](https://github.com/mplepera-ai/EOD/commit/b25a82bcaa8c89303bd5f9fcc4f017ee325c9e66) · B-SCRIPT-01 limits the scripted trigger to installation |
| Tested content | Game `5827b4e2a4788a9e40f610aeedd25cb4c8ad7d03` · [prototype](https://github.com/mplepera-ai/EOD/tree/b25a82bcaa8c89303bd5f9fcc4f017ee325c9e66/game/prototypes/eod_build) `dbb68e1acb93b6705616a386cd7355a75b2f11fd` |
| Handoff | Notes-only child of the tested code. Resolve its SHA with `git log -1 --format=%H -- notes/parallel/building/B4a/checksums.sha256`. Check the B4 manifest at its starting handoff and the B4a manifest at this revision. |

Debian 13 x86-64, headless Godot `4.7.2.stable.official.ed1daf0bf` with assertions, executable SHA-256 `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`. Used clean game archives and disposable profiles. The two benchmarks ran sequentially. Other functional work overlapped on the host. Timing, hardware and rendered presentation were outside this correction.

## First divergences

**B-CANCEL-01.** Before editing, the [minimal probe](B4a/minimal-before.txt) reproduced the repeated `reserve` order at revision 2 for 501 and revision 4 for 502 on live and restored copies. Each returned `existing_site` without changing the fingerprint. In the [stranded home trace](B4a/diverge-before.txt), six logs were free and the task selector chose 501, yet the worker kept trying to reserve withdrawn 502. At that same state the [corrected order](B4a/diverge-after.txt) claims the logs for 501. The cottage opens at tick 28.

**B-SCRIPT-01.** This is a separate move control. After a legal `move` on 501 at tick 11 of `cancel`, [the first fix alone](B4a/first-script.txt) still repeated `cancel` at tick 17 with two logs carried. The explicit `finish_carry` refusal stays in place. [The corrected trigger](B4a/after-script.txt) allows receipt 18 to deliver `301-3` and `302-1`. The cottage opens at tick 28 with the six-ready fingerprint. The normal scripted cancellation still occurs on the undiverted route.

An [early external test draft](B4a/harness-errors.txt) failed to infer two boolean types. The scratch directory is masked. Explicit types corrected that harness before collecting the failing behavior on B4. The tests-only commit reproduces both [withdrawal](B4a/before-withdrawal.txt) and [carry](B4a/before-script.txt) failures byte for byte.

## Verification record

[Commands, inputs and expected exits](B4a/reproduce.md) · [Combined test log](B4a/combined.txt) · [Original B4 evidence](B4/README.md)

| Check | Observation |
| --- | --- |
| [Withdrawal matrix](B4a/B-CANCEL-01.md) | 8/16 on B4, 16/16 after either correction stage. Other service delivered, no withdrawn use, empty next command and identical live/restored state and ledger. Both withdrawn, delayed delivery, invalid commands and idempotent retries passed. |
| [Boundary sweep](B4a/after-withdrawal.txt) | 338 requests over 169 states. 269 refusals unchanged, one original scripted cancellation, 68 injected alternatives. All 68 stopped within 45 further orders of the 300 allowed. 58 reached a terminal state and ten reached explicit pauses in `partial`. B4 stalled on ten. |
| [Separate script control](B4a/B-SCRIPT-01.md) | Six failing checks before and after the reservation fix, exit 1 both times. Final 234 checks passed, exit 0. The withdrawal group passed 26,749 checks. Combined run passed 26,981 checks, exit 0, with the two common startup checks performed once. |
| [B1–B4](B4a/regression.txt) | Baseline and two corrected runs each passed 427, 1,992, 1,213 and 5,654 checks, exit 0. Complete output directories including binary packets matched. The B2 and B3 sweeps matched 4,950 and 152 later ticks respectively. |
| [Restart and original sweep](B4a/regression.txt) | Each writer/reader pair reproduced [all five histories](B4/README.md) and [restart JSON](B4/restart.json) byte for byte. 169 restores and 3,113 later ticks matched. The original 40 build boundaries yielded 13 acceptances, 20 carrying refusals and seven away from the plot. Recovery covered 92 ticks. All exited 0. |
| [Material audit](B4/review.md) | The Python audit on regenerated B2 and B4 histories matched [all 164 events](B4/audit.txt), [six timber IDs](B4/materials.csv) and [17 work steps](B4/labor.csv), exit 0. |
| [Launches and village](B4a/startup.txt) | Default and Village Life verbose startup logs matched before and after without loading the prototype. All 18 direct worksite modes passed. Both trees reproduced [258 and 127 checks plus 12/24/96 write/read pairs](B4/village.txt). All exited 0. |
| [B4 benchmark](B4a/b4-suite.txt) and [B4a benchmark](B4a/b4a-suite.txt) | Both exited 1. Each passed 5,178 of 5,179 checks across 56 groups. Only `P1A3` failed. The assertion in `game/tests/phase1a3.gd` expects the gameplay shell, while `game/project.godot` selects the Android launcher. Both files are unchanged. [Normalized hashes](B4a/regression.txt) agree after masking only microsecond values. |

## Review gates

| Gate | Disposition |
| --- | --- |
| Logic | Worker policy progresses and direct command guards remain intact. Receipts stay unique. |
| Compatibility | Old histories, restarts, startup and village outputs match. The inherited launcher failure remains open. |
| Endurance | Bounded continuations and fresh-process restarts passed. Long-duration settlements and production saves are untested. |
| Meaning | [Six ready](B4/six.jsonl) funds the home first. With [five ready and one in transit](B4/late.jsonl), the shed immediately claims three available logs as Matthew permits. Claims confer rights to existing stock. The last arrival never counts twice. |
| Experience | Headless checks cover both corrections. [B4 playback](B4/README.md) is unchanged. No new visual review or human comprehension claim. |
| Scope | Only `game/prototypes/eod_build/` and `notes/parallel/building/` changed. Old evidence folders are intact. No production, UI, save, integration, B4b or B5 work. |
| Explainability | The two change summaries give the first divergent orders, exact fingerprints, rejected commands and comparison logs. |

## Dependencies and next operation

The [first-home input](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/first-home.json) is unchanged at Git blob `c6b5fac2f6244de9f786d2651a8c64f264b23a4f`, seed 104. The local B2 supplier, scripted workers, shed request and prototype prices remain fixtures. No imports from other lanes. Other sessions can inspect the [worker and test](https://github.com/mplepera-ai/EOD/tree/b25a82bcaa8c89303bd5f9fcc4f017ee325c9e66/game/prototypes/eod_build) at the tested B4a revision and the unchanged [B4 histories](https://github.com/mplepera-ai/EOD/tree/f4ff93549fee8f40b0959ac3173e25bae7d7870f/notes/parallel/building/B4) at the starting pin. No new shared contract.

The withdrawn proposal stays permanently closed. A later application with new evidence and consent needs separate work. No owner decision is needed to reproduce B4a. Only Matthew accepts a milestone. Keep PR 18 open in draft. **Stop for independent verification.** B4b is optional and separate. B5 requires verification and a distinct dispatch.

From this notes revision, start with `sha256sum -c notes/parallel/building/B4a/checksums.sha256` and follow [the reproduction guide](B4a/reproduce.md).

> Independently verify Session 4 B4a on `prototype/resources-construction`. Record the current head and compare tested code `b25a82bcaa8c89303bd5f9fcc4f017ee325c9e66` with the pinned B4 control. Use separate checkouts and disposable profiles on Godot 4.7.2 with assertions. Follow the [review brief](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/post-audit-actions.md) for the B4a cases. Report first divergences, evidence, blockers and B5 eligibility. No edits, public comments, approval, merge, integration or later implementation.
