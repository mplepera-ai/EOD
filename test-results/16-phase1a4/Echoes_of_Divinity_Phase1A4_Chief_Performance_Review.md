# Chief Performance Analysis — Phase 1A.4

## Current disposition

**PASS TO INDEPENDENT METHODOLOGY/PERFORMANCE AUDIT — PHASE 1A.4 NOT ACCEPTED**

- Benchmark/harness implementation is technically coherent on chief review.
- Renderer decision gate is not closed.
- Candidate's own performance disposition `STOP / OPTIMIZE` is supported by current evidence.
- Physical reference-device gate remains open.
- Phase 1B remains unauthorized.

## Provenance / lean integrity

- Candidate ZIP independently hashed and lean manifest verified.
- `evidence/source.patch` applies cleanly to the exact accepted-source snapshot supplied in the Phase 1A.4 dispatch.
- The patched result is byte-for-byte identical to all **131 candidate source files**.
- Delta bundle SHA-256: `814b4b07e1dfbb33491837a7642e9c131c08b5459e1ec935974e6b2a4a8d041e`.
- Bundle advertises candidate `70ed614880e2cf32f24b52ea105c08700a25acda` with prerequisite accepted parent `f64033c93aca265b516ffcb820a685308c130e47`.
- This review environment does not possess the prerequisite Git object, so it can verify the delta bundle header/hash but cannot independently import/peel the candidate object. Source-tree equivalence is independently verified through accepted-source + patch reconstruction.

## Scope

Candidate source changes are confined to:

- `performance/` benchmark/config/metrics/representative-load/mobile-helper files;
- `tests/phase1a4.gd`;
- additive Phase 1A.4 registration in `tests/run.gd`.

No pre-existing production gameplay/domain/simulation/persistence/presentation source was changed.

Both regression runs report **53 groups / 4,198 checks / 0 failures**, preserving the accepted Phase 1A.3 **51 / 3,872 / 0** floor.

## Benchmark methodology — chief findings

The benchmark drives the accepted production gameplay shell and times the real fixed-tick API.

`benchmark.gd::_timed_advance()` measures only:

`host.session.advance_time(1)`

so the recorded tick cost does not include the benchmark's camera tour, representative VFX or post-tick shadow refresh.

The representative load is bounded and presentation-only: 40 authoritative villagers / 3 objects retained; 12 huts; 48 fence sections; 8 storage props; 256 cosmetic crop instances; 512 rain particles; 48 sign particles; 64 live shadow casters; 2 lights / 1 shadowed light.

Sampling buffers are bounded and report zero dropped observations in the full runs.

## Desktop renderer evidence caveat

The desktop benchmark launches the Godot process with a **hidden window**. Baseline A and representative-load B both remain at about **32.7 FPS**, while measured viewport GPU render time is only roughly **1.5–1.7 ms** and viewport CPU render time roughly **0.4 ms**.

Therefore the ~32.7 desktop frame rate should **not** be interpreted as evidence that the representative graphics load saturates the renderer or proves a 30/60-FPS mobile result. The candidate report correctly states that desktop frame evidence cannot close the physical mobile renderer gate.

This is a methodology limitation, not currently a blocking defect, because the frozen design already requires a physical mobile run before acceptance.

## Fixed-tick performance failure

The fixed-tick result is materially different. Profile C records 600 direct calls to the real `WorldSession.advance_time(1)` path.

Independent trend analysis of the raw C tick CSVs:

```json
{
  "normal": {
    "count": 600,
    "mean_ms": 40.83222333333333,
    "first_50_mean_ms": 25.05546,
    "last_50_mean_ms": 55.0685,
    "slope_ms_per_tick": 0.05690349312081422,
    "tick_index_correlation": 0.9337153743845786
  },
  "clean": {
    "count": 600,
    "mean_ms": 39.504978333333334,
    "first_50_mean_ms": 24.46574,
    "last_50_mean_ms": 53.98528,
    "slope_ms_per_tick": 0.05478622382284395,
    "tick_index_correlation": 0.9633902564581863
  }
}
```

The cost increases strongly with simulation history.

Static tracing explains a plausible architectural cause in the **pre-existing accepted** `WorldSession.advance_time()` path:

1. every non-empty tick snapshots/deep-copies the full current world and event ledger;
2. restores those copies into detached candidates;
3. advances the fixed clock / hourly human maintenance as required;
4. `_commit_candidate()` runs full `Validation.valid_snapshot()`;
5. current validation invokes historical schema-2/human/meaning validation, including scans/reconstruction across persisted ledger/history;
6. commits another restored/deep-copied authoritative world/ledger.

That design is semantically rigorous but causes per-tick work to grow with accumulated history. The raw timing trend is consistent with this mechanism.

Frozen target: mean <=5 ms, p99 <=10 ms for the ~40-villager fixture.
Observed profile C:
- normal mean ~40.83 ms, p99 ~59.62 ms;
- clean mean ~39.50 ms, p99 ~57.16 ms.

This is a real Phase 1A.4 blocker even before physical mobile certification.

## Recommended sequencing if Claude confirms

Do **not** weaken validation, alter simulation outcomes, reduce population, change tick size, or raise the frozen budget.

Instead authorize a separate **Phase 1A.4.1 simulation-commit performance correction** with explicit invariants:

- external save/load/restore validation stays strict;
- historical migration validation stays strict;
- authoritative fixed-tick results/digests remain byte/materially identical;
- rollback/atomicity remains intact;
- named RNG and event order remain identical;
- optimization targets trusted internal tick execution / incremental validation / avoidable full deep-copy-history work only;
- preserve before/after benchmark evidence.

Then rerun desktop C/D. Only after the fixed-tick budget is brought within the frozen target should the project spend time on the physical reference-device C/D gate.

## Chief verdict

**PASS TO CLAUDE FOR INDEPENDENT AUDIT OF THE HARNESS AND STOP/OPTIMIZE DIAGNOSIS.**

This is **not** Phase 1A.4 acceptance.
