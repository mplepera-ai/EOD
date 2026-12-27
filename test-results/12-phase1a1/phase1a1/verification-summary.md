# Phase 1A.1 verification evidence

Godot 4.7.2 headless: normal and clean-export runs both pass **43 groups / 3,267 checks / zero failures**, with no warnings or errors. The original **37 groups / 2,848 checks** run first unchanged in count; 419 additive checks follow. Untouched baseline normal and clean runs also pass the original floor.

| Group | Baseline | Normal | Clean |
|---|---:|---:|---:|
| A EntityId | 1003 | 1003 | 1003 |
| B EventId independence | 3 | 3 | 3 |
| C Named RNG | 103 | 103 | 103 |
| D Integer clock | 95 | 95 | 95 |
| E Append-only events and causality | 11 | 11 | 11 |
| F Save round trip | 19 | 19 | 19 |
| G Nonzero-tick deterministic continuation | 96 | 96 | 96 |
| H Persisted allocator counters | 10 | 10 | 10 |
| I Atomic save failure and backup recovery | 27 | 27 | 27 |
| Additional three-slot autosave recovery | 15 | 15 | 15 |
| J Explicit stable ordering after load | 35 | 35 | 35 |
| K Structural boundary scan | 10 | 10 | 10 |
| M Strict serialization validation | 45 | 45 | 45 |
| Correction migration pipeline | 32 | 32 | 32 |
| Correction build compatibility | 6 | 6 | 6 |
| Additional endurance and measurements | 141 | 141 | 141 |
| B1 Fixed point | 32 | 32 | 32 |
| B1 Atomic human registration | 24 | 24 | 24 |
| B1 Exact human validation | 159 | 159 | 159 |
| B1 Optional intent storage shape | 22 | 22 | 22 |
| B1 Memory record storage | 63 | 63 | 63 |
| B1 Sorted human persistence | 70 | 70 | 70 |
| B1 Golden schema1 migration | 21 | 21 | 21 |
| B1 Integrity dependencies | 8 | 8 | 8 |
| B2 Cadence maintenance and ordering | 68 | 68 | 68 |
| B2 Life stage and rollback | 33 | 33 | 33 |
| B2 Context and action semantics | 39 | 39 | 39 |
| B2 ADR033 formula and production WHY | 48 | 48 | 48 |
| B2 Ties hysteresis and continuation | 16 | 16 | 16 |
| B2 Standard determinism and growth | 281 | 281 | 281 |
| B3 Perception and non-observer ignorance | 42 | 42 | 42 |
| B3 Generic interpretation math and diversity | 26 | 26 | 26 |
| B3 Independent beliefs memory and WHY | 186 | 186 | 186 |
| B3 Interpretation ties and atomic rollback | 15 | 15 | 15 |
| B3 Persisted meaning validation | 24 | 24 | 24 |
| B3 Integrated determinism and budgets | 15 | 15 | 15 |
| L Headless isolation | 4 | 4 | 4 |
| P1A1 Spatial registration and isolation | new | 39 | 39 |
| P1A1 Deterministic spatial queries | new | 37 | 37 |
| P1A1 Adversarial spatial validation | new | 278 | 278 |
| P1A1 Real schema2 migration | new | 20 | 20 |
| P1A1 Spatial save and continuation | new | 32 | 32 |
| P1A1 Spatial dependency boundaries | new | 13 | 13 |

## Deterministic spatial fixtures

| Population | Presences | Events | Snapshot bytes | SHA-256 digest (both runs) |
|---:|---:|---:|---:|---|
| 40 | 41 | 453 | 325550 | `e26cd9b198de5b5fcc121983434aed809c065b45ff4dc8f2485fbc2ce0e1116d` |
| 100 | 101 | 1126 | 808899 | `c9c4705e460dd4f2921abb60f0a14ba201b7975f7b3d5dbf46928c22583b662b` |

Both fixtures run 30 days, save/load, then further deterministic site registrations, RNG draws and human maintenance. The tests preserve the standard 2 MB warning / 5 MB hard and stress 5 MB warning / 10 MB hard limits.

## Prior meaning fixtures with schema 3

`B3_STANDARD villagers=40 households=12 days=30 observers=9 create_us=104735 advance_us=1710902 meaning_us=101391 save_us=571216 load_us=305341 bytes=368845 events=485 digest=cbcc880b3003be0de9583b614f937f6b032a75cbea959a1073102b8fea409120`

`B3_STRESS villagers=100 days=30 observers=24 advance_us=4430226 meaning_us=292333 bytes=928361 events=1211 digest=f3a7aebbc2543098c5a86752b7019b37e6acf4854b70e4553ef0df777e46132a`

`P1_MIGRATION schema2_sha256=fc417cd5d1737cc0ebd313684a01a5d54a759443fd04e9d3d13f6c0e6797770c old_events=485 preservation=PASS empty_spatial=PASS re-sign=PASS`

`P1_DEPENDENCIES domain/spatial pure; simulation/spatial -> domain/spatial; migration -> frozen schema2 + spatial schema + integrity; negative controls PASS`

Normal and clean whole-state digests match. Empty spatial state adds 65 bytes to the old meaning snapshots. Every prior snapshot field is exactly preserved, verified against untouched baseline output in phase0b-state-preservation.txt. Full timing/size output is retained in both logs; timings are diagnostic.

All 66 non-document files in the tested clean export match final source/fixture bytes. Only evidence was finalized afterward. Source tree and export hash are in clean-export-integrity.txt. Original assertion preservation is separately verified by exact source reconstruction in prior-assertion-preservation.txt. Protected raw-byte hashes, frozen manifests and preserved tags are in integrity-and-lineage.txt.
