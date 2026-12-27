# Phase 1A.2 verification

Normal and fresh clean-export runs: **46 groups / 3,623 checks / 0 failures**, no engine warnings/errors. Original 43 groups / 3,290 checks preserved, including the 37 / 2,848 floor. All prior group counts and material digests match the accepted parent. All non-document exported source bytes match final source.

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

## Material evidence

```text
B3_STANDARD villagers=40 households=12 days=30 observers=9 create_us=73533 advance_us=1182546 meaning_us=64404 save_us=389048 load_us=219530 bytes=368845 events=485 digest=cbcc880b3003be0de9583b614f937f6b032a75cbea959a1073102b8fea409120
B3_STRESS villagers=100 days=30 observers=24 advance_us=2947714 meaning_us=206555 bytes=928361 events=1211 digest=f3a7aebbc2543098c5a86752b7019b37e6acf4854b70e4553ef0df777e46132a
P1_MIGRATION schema2_sha256=fc417cd5d1737cc0ebd313684a01a5d54a759443fd04e9d3d13f6c0e6797770c old_events=485 preservation=PASS empty_spatial=PASS re-sign=PASS
P1_SPATIAL population=40 presences=41 bytes=325550 events=453 digest=e26cd9b198de5b5fcc121983434aed809c065b45ff4dc8f2485fbc2ce0e1116d
P1_SPATIAL population=100 presences=101 bytes=808899 events=1126 digest=c9c4705e460dd4f2921abb60f0a14ba201b7975f7b3d5dbf46928c22583b662b
P1A2_VIEW villagers=40 objects=3 sites=4 digest=52dc8ce540a07256d1949840b2feba3784362553c637d7fa6b35e6ce25bdf2f9
P1A2_POOL villager_capacity=50 object_capacity=8 reuse=PASS removal=PASS exhaustion=EXPLICIT_ATOMIC authority=UNCHANGED
P1A2_SCENE production=WorldRoot shell=FirstMiracleIslandShell smoke=PASS; boundary_files=10 reverse_dependency_negative_control=PASS
```

Actual production WorldRoot rendered using Godot 4.7.2 Mobile/Vulkan on AMD Radeon graphics, 1920 x 1440, 40 villagers and three objects. Normal and clean-render images are byte-identical; both confirm authoritative non-mutation.

Capture SHA-256: `cf74f6d62743a11c94d0dd12324e5b75bb3f1923ee395e973884c28ba451a65d`.

See integrity-and-lineage.txt for preserved source and frozen manifest hashes, clean-export-integrity.txt for the tested source tree, and the external delivery receipt for final commit/export hashes. No Phase 1A.3 work or acceptance tag.
