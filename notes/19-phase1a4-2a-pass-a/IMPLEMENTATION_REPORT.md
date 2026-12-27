# Phase 1A.4.2a Development Pass A

Starting basis: `85797512ffd7219bbfdb0e5f8c8567a102c3a542`.

Development candidate: `cf1d6730503391b15d3d6560a4fe024a84354929`.

This is a narrow development candidate, not an accepted checkpoint. Phase 1A.4 remains open and Phase 1B remains locked. No full regression, clean export, Android work, physical-device work, endurance run, or Phase 1A.4.2b work was performed.

## Implementation

Cadence diagnostics are bounded to at most 256 rows, disabled by default, and excluded from snapshots. They time candidate copy/restore, maintenance iteration, context and utility evaluation, decision-record construction, ledger staging, validation/commit, and an explicit other bucket.

Utility selection now has two phases. `choose()` computes only scalar scores and performs the same tie-break RNG draw in the same action order. If the selected action and target match the existing intent, maintenance returns without constructing candidate arrays, modifier/contribution dictionaries, copied inputs, or a DecisionTrace record. If a decision is required, `materialize()` constructs the complete legacy trace from the same inputs and selected choice. The original `select()` API composes these two functions, preserving callers and trace format.

The candidate world still begins from one complete detached snapshot. Its restore now adopts that already-detached snapshot rather than deep-copying every nested human and spatial record a second time. Cadence maintenance similarly adopts each newly constructed villager record rather than immediately duplicating it again. External restore paths retain their original defensive deep copies. Atomic publication and incremental validation are unchanged.

No cadence, population, formulas, thresholds, context inputs, RNG stream names, draw order/count, event order/IDs, EntityId allocation, schemas, save formats, or authoritative timing behavior changed.

## Semantic evidence

An exact basis build and this candidate were captured at ticks 0, 11, 12, 23 and 24. The complete capture files are byte-identical (SHA-256 `77de9a81e00e88f7b8e8a3c80d139f8b9bcc572dfbad89294bf758ac60974656`). The capture includes canonical complete snapshots, RNG state, all events/edges, all decision records, next IDs and entity allocation.

The targeted suite verifies exact basis snapshot digests at representative pre/post cadence points, event counts/order/IDs, complete DecisionTrace material, no-event cadence behavior, tie-case RNG state, atomic failure, and bounded non-authoritative timing storage. Result: 38 checks, zero failures.

The existing Phase 1A.4.1 correction-focused groups were also run: 961 checks, zero failures. These cover golden semantic equivalence, immutable ledger forks, and injected atomic failures. This is not the full project regression suite.

## Performance smoke

The smoke advances 72 one-tick calls, covering six cadence boundaries. Timings are desktop diagnostics and are not acceptance evidence.

| Metric | Before | After | Change |
|---|---:|---:|---:|
| No-decision cadence tick mean | 4.6372 ms | 3.9480 ms | -14.9% |
| Candidate copy/restore, no-decision mean | 0.4918 ms | 0.3218 ms | -34.6% |
| Context/utility evaluation, no-decision mean | 0.8600 ms | 0.5948 ms | -30.8% |
| Maintenance iteration, no-decision mean | 1.9898 ms | 1.4442 ms | -27.4% |
| Validation/commit, no-decision mean | 2.0320 ms | 2.0518 ms | within run noise |
| Non-cadence tick mean | 0.05383 ms | 0.05382 ms | unchanged |

The first cadence creates 40 decision events and remains a materially different workload. Its single-run tick changed from 11.523 ms to 11.758 ms, which is within diagnostic noise and is not presented as an improvement. Both 72-tick runs end at the same authoritative digest: `88c1a02fac67bd1348ce178a103188bba8efd3d99d900a850846b0c79bb45702`.

Stage timings overlap by design: maintenance includes its nested utility, record, and ledger stages. They must not be summed. Raw per-boundary values are included in `before-stage-timing.json` and `after-stage-timing.json`.

## Deferred work

Pixel 11 confirmation, full acceptance verification, clean-export regression, Android export, physical-device testing, and any Phase 1A.4.2b optimization are intentionally deferred. Pass A stops here.
