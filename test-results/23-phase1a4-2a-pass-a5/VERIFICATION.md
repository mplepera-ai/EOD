# Verification

Targeted deterministic tests:

- Pass A3 retained suite: 1601 checks, 0 failures; includes 1536 score-matrix comparisons and immutable-field attacks.
- Pass A4 retained suite: 47 checks, 0 failures.
- Pass A5 suite: 57 checks, 0 failures.

Pass A5 specifically covers numeric-band equivalence across the full 0..10000 range for each drift used here, exact final snapshot/event hashes, validator schema/ownership attacks, post-fork memory creation with history and memory-ID validation, and failed-candidate atomicity.

Semantic capture:

- Capture schema equal: yes (`phase1a42a-pass-a5-v1`).
- Capture implementation SHA-256 equal: yes (`46ebd59f4b984bcd24fe86520c1283445bf0767a9e505135900054d73a1d185d`).
- Samples: 157 for each variant (ticks 0 through 156).
- Basis semantic SHA-256: `18123edd91cb0cf171408f2196ba0968bf5ac5322485eb329089f27c19895304`.
- Candidate semantic SHA-256: `18123edd91cb0cf171408f2196ba0968bf5ac5322485eb329089f27c19895304`.

The root-certificate-store warning in raw Godot logs is unrelated to these offline tests; every invoked suite exited successfully.
