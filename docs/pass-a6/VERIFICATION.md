# Pass A6 Verification

Targeted suites:

- Retained Pass A3: 1601 checks, 0 failures; includes 1536 utility-score matrix comparisons.
- Retained Pass A4: 47 checks, 0 failures.
- Retained Pass A5: 57 checks, 0 failures.
- Pass A6: 49 checks, 0 failures.

A6 coverage includes exact before-world visibility during specialized validation, failed-commit atomicity, 24 consecutive chain-cleared cadence commits, save/load round-trip equivalence, event-free latest identity sharing, root and touched-actor COW isolation, repeated same-key updates, multiple actors, same-tick threshold-to-decision causality, fixed-schema HumanStore ownership, all retained A5 corruption cases, ten threshold-record corruption classes, immutable shared event containers, exact final snapshot/event digests, and fault-injected abort behavior.

Semantic capture:

- Schema: `phase1a42a-pass-a6-v1` on both variants.
- Capture implementation SHA-256: `5fd0fb2d116de2e0be866649b5ecf560af0985a33b25c126116b6a708885351b` on both variants.
- Samples: 157 per variant, ticks 0 through 156.
- A5 basis semantic SHA-256: `18123edd91cb0cf171408f2196ba0968bf5ac5322485eb329089f27c19895304`.
- A6 candidate semantic SHA-256: `18123edd91cb0cf171408f2196ba0968bf5ac5322485eb329089f27c19895304`.
- Final snapshot, RNG, event list, latest-cause map, event IDs, and event order digests match.

The root-certificate warning in the raw Godot logs is unrelated to these offline tests; all invoked suites exited successfully.
