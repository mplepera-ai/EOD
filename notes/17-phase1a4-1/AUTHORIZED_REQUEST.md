# Echoes of Divinity — Phase 1A.4.1 Simulation-Commit Performance Correction

**Status:** AUTHORIZED — Phase 1A.4.1 only  
**Correction basis:** Phase 1A.4 candidate `70ed614880e2cf32f24b52ea105c08700a25acda`  
**Checkpoint state:** Phase 1A.4 is NOT accepted. Current disposition is `STOP / OPTIMIZE — DEVICE GATE OPEN`.  
**Phase 1B remains locked.**

## Objective

Optimize the real authoritative `WorldSession.advance_time(1)` path so the unchanged 40-villager Phase 1A.4 Profile C benchmark meets:

- mean fixed-tick time ≤ 5.0 ms;
- p99 fixed-tick time ≤ 10.0 ms;

while producing exactly the same authoritative results as the current accepted implementation.

The benchmark harness is considered valid. Extend it; do not replace or weaken it.

## Before modifying production code

Using the supplied Phase 1A.4 correction-basis source, capture a deterministic pre-optimization reference at ticks:

`0, 1, 10, 50, 100, 300, 600`

At every checkpoint record at minimum:

- complete authoritative snapshot material digest;
- world tick;
- RNG state/material digest;
- next EntityId;
- ledger event count;
- ledger edge count;
- final event ID;
- existing meaning/spatial digests where available.

These values become the semantic golden reference for the optimized implementation.

## Authorized production scope

Production changes are limited to:

- `app/bootstrap/world_session.gd`;
- the existing EventLedger implementation, only if required for immutable-prefix / staged-tail mechanics;
- one narrowly scoped internal incremental-tick validation helper if genuinely required.

Tests, performance evidence, and benchmark-harness extensions are also authorized.

If another production subsystem must change, STOP and report the blocker rather than expanding scope.

## Required architectural correction

The trusted internal fixed-tick path must no longer perform work proportional to the complete accumulated event history.

The preferred architecture is:

1. Treat the already-committed event ledger as an immutable, already-validated prefix.
2. Stage only newly generated events and edges for the current tick.
3. Do not deep-copy the complete nested historical ledger every tick.
4. Build sufficient detached mutable world state to preserve rollback and atomicity.
5. Validate all newly mutated authoritative state and the newly produced ledger tail against the already-valid prefix.
6. Do not revalidate historical events merely because another tick occurred.
7. Commit/merge only after validation succeeds.
8. On any failure, discard the staged world/tail and leave the live session byte-identical to its pre-tick state.

Copy-on-write, immutable-prefix plus staged-tail, or another implementation is acceptable if it satisfies every invariant below.

## Non-negotiable invariants

- Fixed tick size is unchanged.
- `advance_time(1)` remains exactly one authoritative tick.
- Authoritative outcomes are byte/materially identical for identical initial state and tick/input sequence.
- Event append order is unchanged.
- Causal-edge ordering is unchanged.
- EntityId allocation is unchanged.
- RNG streams, draw order and resulting state are unchanged.
- DecisionTrace/meaning semantics are unchanged.
- Event retention remains full; do not prune or compact historical causal information.
- Schema and persistence formats remain unchanged.
- Population remains 40 villagers in the benchmark.
- Frozen performance targets may not be relaxed.
- Utility/meaning formulas and cadence may not change.

## External trust boundary must remain strict

`restore_candidate()` and all external save/load/import validation must continue to perform full historical validation.

Do not weaken `Validation.valid_snapshot()` for externally supplied state.

The optimization applies only to the same-process internal transition from one already-validated live state to the next authoritative fixed tick.

## Immutability requirement

If historical ledger records are shared between the committed prefix and a staged candidate, the staged tick must have no mutable alias capable of modifying an existing historical Dictionary, Array, event, edge, fact, or nested value.

Add adversarial tests that attempt mutation through any shared candidate-facing reference.

A historical event successfully committed on tick N must be effectively immutable to all later ticks.

## Atomicity requirements

Add injected-failure tests proving that a failed internal tick cannot leak:

- world mutations;
- newly staged events;
- newly staged edges;
- RNG draws/state;
- tick advancement;
- EntityId allocation;
- ledger counters or event IDs.

A failed tick must leave the entire live authoritative snapshot byte/materially identical to its pre-tick state.

## Incremental validation requirements

The internal fast path may rely on the historical committed prefix having already passed validation, but it must still detect any invalid relationship introduced by the current tick.

Specifically test that malformed newly generated world/event relationships rejected by full validation are also rejected by the internal incremental path.

The internal validator must never become a way to introduce state that a subsequent full `Validation.valid_snapshot()` would reject.

After every successful test sequence, run full validation as an oracle and require it to pass.

## Semantic equivalence gate

After optimization, repeat the exact reference sequence and require equality with the pre-optimization golden evidence at ticks:

`0, 1, 10, 50, 100, 300, 600`

Require exact equality of:

- snapshot/material digest;
- world tick;
- RNG state;
- next EntityId;
- event/edge counts;
- final event ID;
- meaning/spatial digests.

Also verify a mixed sequence involving registration, tick advancement, save, restore and deterministic continuation.

## Regression floor

Preserve all existing Phase 1A.4 tests:

**53 groups / 4,198 checks / 0 failures**

before additive Phase 1A.4.1 checks.

Run both normal and fresh clean-export suites.

No existing assertion may be weakened or removed merely to obtain a pass.

## Performance acceptance

Run the existing Phase 1A.4 Profile C benchmark unchanged.

Both normal and fresh clean-export runs must satisfy:

- mean tick ≤ 5.0 ms;
- p99 tick ≤ 10.0 ms;
- zero dropped tick observations;
- first-50 mean ≤ 5.0 ms;
- last-50 mean ≤ 5.0 ms;
- last-50 mean ≤ 1.25 × first-50 mean.

Use the existing real `WorldSession.advance_time(1)` timing boundary.

Do not hide work outside the measured function.

## Extended scaling diagnostic

After the 600-tick gate passes, run a non-gating **5,000-tick diagnostic** with the same 40-villager/full-retention setup.

Report:

- first-100 mean;
- last-100 mean;
- overall mean/p99;
- tick-index slope;
- Pearson correlation;
- final ledger event/edge count.

The purpose is to detect an O(total history) algorithm that merely moved beyond the 600-tick acceptance window.

If obvious history-linear growth remains, STOP and report rather than declaring the optimization complete.

## Prohibited shortcuts

Do not:

- prune ledger history;
- weaken event retention;
- reduce population;
- change tick duration;
- change SimulationRunner cadence to disguise the cost;
- batch authoritative tick semantics differently;
- increase the frozen performance budgets;
- disable validation;
- cache validation results without complete invalidation rules;
- mutate live authority and attempt best-effort rollback;
- modify formulas/RNG/order to reduce workload;
- begin physical-device certification;
- begin Phase 1B.

## Delivery

Return one lean Phase 1A.4.1 ZIP containing:

- complete `candidate_source/`;
- delivery receipt;
- exact changed-file list;
- exact source patch against the supplied correction basis;
- implementation report;
- pre-optimization golden checkpoint evidence;
- post-optimization equivalence evidence;
- atomicity/failure tests;
- normal and clean regression logs;
- Profile C raw CSV/JSON;
- Profile C before/after analysis;
- 5,000-tick scaling diagnostic;
- SHA-256 manifest.

If canonical Git is available, also return a **small delta-only Git bundle** containing the correction commit with prerequisite `70ed614880e2cf32f24b52ea105c08700a25acda`.

Do not return a full-history bundle.

**STOP after Phase 1A.4.1. Do not perform physical mobile certification and do not begin Phase 1B.**