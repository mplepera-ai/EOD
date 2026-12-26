# Echoes of Divinity — Phase 1A.4.2a Pass A5 Pixel Stage Review

## Disposition

**CONTINUE PASS A — AUTHORIZE PASS A6. DO NOT START PASS B.**

A5 candidate source identity:
`649a2787e955c82f5eb80c05cef9902800b0aa2a4155dae172531d28a036ea37`

Phase 1A.4 remains open.
Phase 1B remains locked.

## Determinism

The A5 Pixel diagnostic completed normally:
- `control_without_spike_snapshot_equal = true`
- final tick = 156
- final snapshot digest = `381ff58f17606118b7854a46d991d9a32da1d43ba9d6742851ca1b48acdac621`

## Physical Pixel result

A5 short diagnostic:
- mean: 1.644596 ms
- p95: 12.600 ms
- p99: 16.409 ms
- max: 29.861 ms

A4 short diagnostic:
- mean: 1.763372 ms
- p95: 13.183 ms
- p99: 16.274 ms
- max: 32.638 ms

Therefore A5 improves mean/maximum but does not improve p99.

## Recomputed recurring cadence stages

### Ordinary/event-free cadence, 11 samples

A4 -> A5:
- candidate construction: 3.274 -> 2.726 ms (-16.7%)
- maintenance: 4.705 -> 4.352 ms (-7.5%)
- validation/commit: 3.926 -> 3.199 ms (-18.5%)
- need drift/threshold: 2.051 -> 1.643 ms (-19.9%)
- top-level serial sum: 11.940 -> 10.307 ms (-13.7%)

A5 ordinary top-level sums:
- tick 24: 12.358 ms
- 36: 13.373
- 48: 4.780
- 60: 9.520
- 72: 8.118
- 84: 11.890
- 96: 11.727
- 108: 8.710
- 120: 12.003
- 132: 9.245
- 156: 11.652

Six of eleven remain above 10 ms.

### Threshold-only cadence, tick 144

A4 -> A5:
- candidate construction: 2.994 -> 2.578 ms
- maintenance: 8.401 -> 9.299 ms
- validation/commit: 4.263 -> 3.865 ms
- event staging: 2.309 -> 1.800 ms
- need drift/threshold wrapper: 6.196 -> 6.460 ms
- top-level serial sum: 15.678 -> 15.761 ms

The recurring threshold path is effectively unchanged at the top level and remains a p99 blocker.

### Initial decision cadence, tick 12

Top-level measured work: approximately 29.312 ms.
This remains lower priority than recurring ordinary and threshold cadence.

## A5 diagnostic decomposition

A5 added useful fork substages.

Ordinary candidate construction averages approximately:
- HumanStore fork: 2.172 ms
- villager preparation: 2.092 ms
- world object/clock/RNG/identity/spatial remainder: much smaller
- shared freeze: 0 after the initial cadence

Thus **per-villager record/needs preparation is now the dominant candidate-fork cost**.

The EventLedger fork is included in the enclosing candidate timing but is not separately instrumented.
Its current `fork_tick()` performs `_latest.duplicate(true)` every cadence even when no events are emitted. This is a strong candidate for copy-on-write structural sharing.

## Required endurance correction

A5 still publishes a maintenance candidate with:

`world._maintenance_source -> before_world`

The next cadence points to that world, creating a RefCounted chain of prior authoritative worlds.

This must be fixed before Pass B.

The validation relationship is needed only during synchronous validation. After validation succeeds, clear the transient source reference before publication, and prove with an endurance/adversarial test that published worlds do not retain prior WorldState objects through `_maintenance_source`.

Do not clear it before specialized validation has completed.

## Pass A6 target

The remaining objective is to make recurring ordinary cadence comfortably sub-10ms on the Pixel and materially reduce threshold-only cadence, while fixing the world-retention chain.

Do not run Pass B until a subsequent physical smoke supports it.
