# Echoes of Divinity — Claude Phase 1A.4 LEAN Performance-Gate Audit

Perform an independent, adversarial audit of this Phase 1A.4 lean candidate and its performance decision.

## Required outcome distinction

This checkpoint is a **decision gate**, not a normal feature checkpoint.

Do not conflate:
1. whether the benchmark/harness implementation is correct;
2. whether the renderer/device gate is closed;
3. whether the frozen simulation-tick performance target passes.

The candidate currently reports:

- `STOP / OPTIMIZE`
- `DEVICE GATE OPEN`
- Phase 1B not begun

A valid audit may confirm that disposition without treating the benchmark's discovery of poor performance as a defect in the benchmark implementation.

## Provenance

- Accepted parent identity: `f64033c93aca265b516ffcb820a685308c130e47`
- Candidate declared: `70ed614880e2cf32f24b52ea105c08700a25acda`
- Delta bundle is supplied and declares the accepted parent as a prerequisite.
- If your environment still has the accepted parent Git object, import/verify the delta bundle fully.
- If not, state the limitation and independently reconstruct candidate source from the supplied patch / known accepted parent as in prior lean audits.
- Do not request a full-history bundle.

## Governing documents

Documents 93–97 and frozen Phase 1 Documents 71, 73 and 74.

Frozen key targets include:

- Mobile renderer, Godot 4.7.2.
- 60 FPS target.
- Sustained >=30 FPS physical mobile proceed floor.
- Simulation tick mean <=5 ms; p99 <=10 ms at ~40 villagers.
- Input response <100 ms target.
- Initial load <=5 s target.
- Physical 10-minute mobile run required before Phase 1A.4 acceptance.

## Independent checks

1. Verify lean manifest, source patch/scope, tests, logs and delta-bundle provenance as far as your available parent objects allow.
2. Confirm no accepted production gameplay/domain/simulation/persistence/presentation source changed; benchmark code must remain isolated.
3. Verify representative load is material, bounded and presentation-only.
4. Verify profiles A/B/C/D match the governing specification and durations.
5. Audit timing instrumentation:
   - frame interval collection;
   - direct fixed-tick timing;
   - input-to-post-draw proxy;
   - load timing;
   - render CPU/GPU monitors;
   - process/static memory;
   - bounded buffers / no dropped observations.
6. Independently recompute key aggregate metrics from raw CSV/JSON where practical.
7. Determine whether the hidden-window Windows launch makes the ~32.7 desktop FPS unsuitable for drawing a renderer-capability conclusion. Distinguish that from physical mobile evidence.
8. **Audit the fixed-tick failure closely.**
   - Confirm `_timed_advance()` measures only the real `WorldSession.advance_time(1)`.
   - Inspect raw C tick samples for growth over the 600-tick run.
   - Trace `WorldSession.advance_time()` / commit / validation to determine whether full world/ledger copy + whole-history validation plausibly causes history-sized per-tick work.
   - Decide whether mean ~40 ms / p99 ~57–60 ms is a genuine failure of the frozen <=5/<=10 ms target.
9. Determine whether the next action should be:
   - physical mobile testing immediately,
   - a narrowly authorized performance optimization first,
   - or benchmark correction first.
10. If optimization is required, specify the **minimal allowed optimization boundary**. It must preserve:
    - fixed tick size;
    - exact authoritative outcomes/digests;
    - event/RNG order;
    - strict external save/load/restore validation;
    - rollback/atomicity;
    - population and frozen budgets.
11. Verify regressions: 53 groups / 4,198 checks / 0 failures with 51 / 3,872 floor intact.
12. Confirm no Phase 1B work entered the candidate.

## Chief questions

### P1A4-QA-01 — Hidden desktop FPS
Is the hidden-window desktop FPS useful only as relative/supporting evidence, rather than a renderer pass/fail measurement?

### P1A4-QA-02 — Tick-history scaling
Does the raw tick trend show a real history-size scaling problem in accepted `WorldSession.advance_time()`? Identify the specific existing work likely responsible.

### P1A4-QA-03 — Optimization sequencing
Given the tick target miss, should the project optimize/rebenchmark the authoritative tick path before spending time on physical mobile thermal certification?

### P1A4-QA-04 — Benchmark isolation
Can the candidate's benchmark/load be accepted as a valid measurement tool even though the Phase 1A.4 gate itself remains failed/open?

## Report format

1. Executive verdict.
2. Lean/delta provenance.
3. Scope.
4. Benchmark representativeness.
5. Instrumentation correctness.
6. Independent metric reconciliation.
7. Desktop renderer evidence limitations.
8. Fixed-tick performance diagnosis.
9. Physical-device gate disposition.
10. Findings by severity.
11. QA-01/02/03/04 disposition.
12. Seven-gate disposition.
13. Exact next action / optimization boundary.
14. Renderer decision: PROCEED / PROCEED WITH CONSTRAINTS / STOP / DEVICE GATE OPEN.
15. Areas acceptable — do not rewrite.

For the checkpoint verdict, use:
- **READY TO ACCEPT CHECKPOINT** only if every required device/performance gate is actually satisfied;
- **DEVICE GATE OPEN** if harness/code is sound and only qualifying device evidence is missing;
- **STOP / OPTIMIZE** if measured frozen performance targets already require optimization before acceptance;
- **READY WITH CHANGES** if the benchmark/evidence itself has a correctable defect;
- **NOT READY** for a fundamental architecture/measurement failure.

If the benchmark implementation is valid but fixed-tick performance fails, explicitly say so. Do not recommend weakening frozen budgets.
