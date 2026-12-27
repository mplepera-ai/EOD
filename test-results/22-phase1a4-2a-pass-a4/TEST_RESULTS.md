# Pass A4 targeted verification

Godot `4.7.2-stable` ran the bounded checks with a workspace-local user-data directory.

| Group | Result | Scope |
|---|---:|---|
| Existing Pass A3 targeted suite | 1,601 checks, 0 failures | cadence semantics, RNG, DecisionTrace, score matrix, delta validation and atomicity |
| New Pass A4 adversarial suite | 47 checks, 0 failures | maintenance fork ownership, threshold-only validation, event corruption, fallback, ledger history and abort |
| Phase 1A.4.1 deterministic foundation | 961 checks, 0 failures | atomicity, immutable ledger, golden 600-tick material and save/restore continuation |

The Windows sandbox could not read the system root-certificate store. Godot reported that unrelated environment warning in the raw output; all invoked test processes exited successfully and printed the results above.

Semantic comparison used `performance/pass_a4_semantic_capture.gd` on both sources. The schema and capture implementation hash match. All 157 per-tick samples from tick 0 through tick 156 match for the complete snapshot digest, RNG digest, ordered event digest, and latest-threshold-cause digest. See `evidence/SEMANTIC_COMPARISON.json` and the two raw captures.
