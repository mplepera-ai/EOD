# Echoes of Divinity — Phase 1A.4.2a Pass A2 development report

This is a narrow Pass A development candidate. It is not an acceptance result. Phase 1A.4 remains open and Phase 1B remains locked.

## Source lineage

- Accepted ancestor: `85797512ffd7219bbfdb0e5f8c8567a102c3a542`
- Pass A parent: `cf1d6730503391b15d3d6560a4fe024a84354929`
- Pass A2 candidate: `a8b776a3b5dfa5971764fc7aca575f058a7a34e4`

The candidate is a direct child of the requested Pass A parent.

## Instrumentation finding

Expanded bounded diagnostics were applied to the unchanged Pass A parent before optimization. On its five no-decision cadence samples, the largest measured work was `TickValidation.valid()` at 1.7328 ms. Constructing the complete `after` snapshot solely for validation cost another 0.4136 ms. Maintenance spent 0.3502 ms retrieving one detached villager and 0.2188 ms constructing a second full copy.

Instrumentation is disabled by default, retained for at most 256 rows, and never enters snapshots or authoritative state. Stage measurements overlap where a parent stage contains child stages and must not be summed.

## Implementation

- The cadence transaction now constructs an ephemeral read-only validation view. External snapshots, `restore_candidate()`, and save/load validation continue to use defensive deep copies and the existing strict validators.
- Incremental validation uses typed identity-aware comparison only inside the cadence validator. Changed data still takes the complete strict comparison path.
- An intent exactly equal to the accepted immutable `before` intent reuses that prior validity proof. Any changed intent still runs `data_only()` and `Human.valid_intent()`; a targeted corruption test proves this path rejects an invalid change.
- Maintenance retains one full detached villager copy so no nested mutable alias can reach the immutable `before` image. It removes the second full villager copy and retains only the five prior need scalars required for threshold comparison.
- Validation/commit and maintenance now expose all requested substages.

No cadence, evaluation-order, formula, threshold, context, RNG, event, ID, decision, tick, population, schema, or validation rule was changed.

## 72-tick smoke timing

The expanded-probe comparison uses the same 72-tick smoke implementation and stage schema on the unchanged Pass A parent and Pass A2 candidate.

| Cadence result | Pass A parent | Pass A2 candidate | Change |
|---|---:|---:|---:|
| Cadence mean | 6.5143 ms | 5.4643 ms | -16.1% |
| First decision-heavy cadence | 14.0510 ms | 13.5150 ms | -3.8% |
| No-decision cadence mean | 5.0070 ms | 3.8542 ms | -23.0% |
| Non-cadence mean | 0.0567 ms | 0.0562 ms | -0.9% |

For continuity with the prior Pass A report, the older, lighter instrumentation measured the accepted basis at 5.7848 ms cadence mean / 11.5230 ms first cadence / 4.6372 ms no-decision cadence, and Pass A at 5.2497 / 11.7580 / 3.9480 ms. Expanded probes add many timer calls, so the expanded parent/candidate pair above is the valid Pass A2 comparison.

### No-decision validation substages

| Stage | Pass A parent | Pass A2 candidate |
|---|---:|---:|
| Candidate `after` construction/materialization | 0.4136 ms | 0.0328 ms |
| `TickValidation.valid()` | 1.7328 ms | 1.3654 ms |
| Ledger `finish_tick()` | 0.0022 ms | 0.0020 ms |
| Authoritative publication/swap | 0.1158 ms | 0.1222 ms |
| Whole validation/commit parent stage | 2.2708 ms | 1.5286 ms |

### No-decision maintenance substages

| Stage | Pass A parent | Pass A2 candidate |
|---|---:|---:|
| Villager retrieval/copy | 0.3502 ms | 0.2626 ms |
| Mutable-after setup | 0.2188 ms | 0.0730 ms |
| Need drift and threshold work | 0.2902 ms | 0.2572 ms |
| Context-provider lookup | 0.1576 ms | 0.1266 ms |
| Context validation | 0.1116 ms | 0.0996 ms |
| Utility `choose()` | 0.5854 ms | 0.5550 ms |
| `materialize()` | 0.0000 ms | 0.0000 ms |
| Villager replacement | 0.0576 ms | 0.0568 ms |
| Whole maintenance parent stage | 2.2056 ms | 1.8212 ms |

On the candidate's first decision-heavy cadence, `materialize()` measured 0.7920 ms, `TickValidation.valid()` 7.7330 ms, candidate-after construction 0.0510 ms, whole maintenance 5.0890 ms, and whole validation/commit 7.9310 ms. The tick total was 13.5150 ms.

These short smoke measurements are diagnostic and noisy. They do not establish Phase 1A.4.2a acceptance or predict physical-device timing.

## Semantic and deterministic evidence

- Pass A2 targeted checks: 1,581 checks, 0 failures.
- `score_value()` versus `score_candidate().final_score`: 1,536 deterministic matrix comparisons covering all six actions, four need profiles, four trait profiles, four contexts, four continuation states, and tie-producing inputs.
- Adversarial ownership tests mutate nested candidate needs, health, traits, memories, beliefs, and intent and prove the immutable transaction `before` image remains unchanged. Actual cadence maintenance is checked separately against that image.
- A changed invalid intent is rejected by the strict incremental validator.
- Existing correction-focused deterministic foundation: 961 checks, 0 failures.
- Failure atomicity, RNG state, event order/count/IDs, decisions, and DecisionTrace material remain covered by the targeted suite.
- The 72-tick authoritative smoke digest is unchanged at `88c1a02fac67bd1348ce178a103188bba8efd3d99d900a850846b0c79bb45702`.

The basis, Pass A parent, and Pass A2 candidate semantic captures were generated by the exact same capture implementation (`66e3d98dd08535b3bc98976ad60964ba9316e19a9844e965453f755daec8d463`) with schema `phase1a42a-pass-a2-v1`. All three semantic payloads hash to `352ead08097231204bec67d42d92bb5091005b9072f30ed9cea4e2121d7fb149`.

The complete capture files are deliberately not claimed byte-identical because each records a different `capture_source_commit`. Their file SHA-256 values are:

- Accepted basis: `36886ac0ed997feab67c985012276db0c3b8509a90971556f8ebfe1853419d24`
- Pass A parent: `abe95edbd06242f358f4c3a6f4596ef16d2de74e6e41a9df31fc34eaeac59762`
- Pass A2 candidate: `6cab33b01cc77340e68ffa54a19ddaef4006f532769295029a8f7071a7db3581`

## Deferred work

No Pass B, full regression, clean export, Android export, physical-device testing, 5,000-tick testing, Phase 1A.4.2b, or Phase 1B work was performed.
