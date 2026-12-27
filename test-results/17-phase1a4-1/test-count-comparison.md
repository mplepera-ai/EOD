# Regression comparison

Original 53 groups / 4,198 checks preserved unchanged. Both final runs: 56 groups / 5,159 checks / 0 failures. Added 961 checks.

| Group | Normal | Clean |
|---|---:|---:|
| A EntityId | 1003 | 1003 |
| B EventId independence | 3 | 3 |
| C Named RNG | 103 | 103 |
| D Integer clock | 95 | 95 |
| E Append-only events and causality | 11 | 11 |
| F Save round trip | 19 | 19 |
| G Nonzero-tick deterministic continuation | 96 | 96 |
| H Persisted allocator counters | 10 | 10 |
| I Atomic save failure and backup recovery | 27 | 27 |
| Additional three-slot autosave recovery | 15 | 15 |
| J Explicit stable ordering after load | 35 | 35 |
| K Structural boundary scan | 10 | 10 |
| M Strict serialization validation | 45 | 45 |
| Correction migration pipeline | 32 | 32 |
| Correction build compatibility | 6 | 6 |
| Additional endurance and measurements | 141 | 141 |
| B1 Fixed point | 32 | 32 |
| B1 Atomic human registration | 24 | 24 |
| B1 Exact human validation | 159 | 159 |
| B1 Optional intent storage shape | 22 | 22 |
| B1 Memory record storage | 63 | 63 |
| B1 Sorted human persistence | 70 | 70 |
| B1 Golden schema1 migration | 21 | 21 |
| B1 Integrity dependencies | 8 | 8 |
| B2 Cadence maintenance and ordering | 68 | 68 |
| B2 Life stage and rollback | 33 | 33 |
| B2 Context and action semantics | 39 | 39 |
| B2 ADR033 formula and production WHY | 48 | 48 |
| B2 Ties hysteresis and continuation | 16 | 16 |
| B2 Standard determinism and growth | 281 | 281 |
| B3 Perception and non-observer ignorance | 42 | 42 |
| B3 Generic interpretation math and diversity | 26 | 26 |
| B3 Independent beliefs memory and WHY | 186 | 186 |
| B3 Interpretation ties and atomic rollback | 15 | 15 |
| B3 Persisted meaning validation | 24 | 24 |
| B3 Integrated determinism and budgets | 15 | 15 |
| L Headless isolation | 4 | 4 |
| P1A1 Spatial registration and isolation | 39 | 39 |
| P1A1 Deterministic spatial queries | 37 | 37 |
| P1A1 Adversarial spatial validation | 301 | 301 |
| P1A1 Real schema2 migration | 20 | 20 |
| P1A1 Spatial save and continuation | 32 | 32 |
| P1A1 Spatial dependency boundaries | 13 | 13 |
| P1A2 Detached projection and fidelity | 143 | 143 |
| P1A2 Production refresh and pool | 166 | 166 |
| P1A2 Boundaries and production scene smoke | 24 | 24 |
| P1A3 Camera and gesture conflicts | 54 | 54 |
| P1A3 Screen selection and identity | 15 | 15 |
| P1A3 Bounded detached inspection | 12 | 12 |
| P1A3 Fixed tick scheduler | 117 | 117 |
| P1A3 Gameplay shell and boundaries | 51 | 51 |
| P1A4 Bounded benchmark metrics | 8 | 8 |
| P1A4 Representative load isolation and caps | 318 | 318 |
| P1A41 Atomic failures and full-validation oracle | 162 | 162 |
| P1A41 Immutable ledger forks | 109 | 109 |
| P1A41 Golden semantic equivalence | 690 | 690 |
