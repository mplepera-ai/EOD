# Pass A6.1 Verification

All runs used Godot 4.7.2 stable, headless. Raw logs are in `evidence/tests/`.

## Defect reproduction (brief steps 1-11)

| Step | Unmodified A6 | A6.1 |
|---|---|---|
| Tick 144 candidate, actor 6 `hunger_bps` = `float(86)` | rejected | rejected |
| Tick 192 candidate, actor 6 `energy_bps` = `float(126)`, event record unchanged | validation **true**, commit **true**, published type **float** | validation false, commit false, nothing published |

The tick-192 actor already holds `hunger_bps` in the prefix, so the update reaches the existing-actor path that A6 got wrong.

## Retained regression floor

| Suite | A6 (before) | A6.1 (after) |
|---|---:|---:|
| Pass A3 `phase1a42a.gd` | 1,601 / 0 failures | 1,601 / 0 failures |
| Pass A4 `phase1a42a_passa4.gd` | 47 / 0 | 47 / 0 |
| Pass A5 `phase1a42a_passa5.gd` | 57 / 0 | 57 / 0 |
| Pass A6 `phase1a42a_passa6.gd` | 49 / 0 | 49 / 0 |
| **Retained total** | **1,754 / 0** | **1,754 / 0** |

## New adversarial suite `tests/phase1a42a_passa61.gd`

- Against A6.1: **387 checks, 0 failures, 0 script errors**, across 39 rejected mutation cases plus 3 accepted transactions.
- Against unmodified A6: 12 failures and 18 script errors. Every failure is an integer-equivalent float on an existing actor, at tick 192 (new key and carried key) and tick 276 (updated key). The script errors come from boolean and numeric-string cases that A6 rejected only by aborting. A6 shows 372 checks because a wrongly published case short-circuits its remaining atomicity checks.

Coverage:

- **Transactions:** tick 144 is the first threshold transaction, with every actor new. Tick 192 is an existing actor with a newly introduced need key and a carried key. Tick 276 is an existing actor with an existing key updated.
- **Substitutions:** at every position above: integer-equivalent float, `true`, `false`, numeric string, `null`, and incorrect integers (neighbouring event IDs, the stale prefix ID, another key's ID, 0).
- **Structural mutations:** unauthorized key addition, key deletion (carried and new), actor-entry deletion, unauthorized actor addition, and a float actor key.
- **After every rejection:**
  - validation and `_commit_tick()` both refuse;
  - the authoritative world and ledger objects are unchanged, and the canonical snapshot digest is unchanged;
  - the prefix latest map keeps its identity, read-only state and type-preserving fingerprint;
  - the prefix index and allocator are unchanged;
  - the candidate is never cleared for publication.
- **Valid transactions at 144, 192 and 276:** each validates and commits. The published world holds no predecessor, the published latest map is frozen with integer IDs only, the previous map is untouched, and full validation passes.
- **Determinism:** after all 39 rejections, the session matches a clean control at tick 276 on both snapshot digest and typed latest-map fingerprint.

## Semantic equivalence (`evidence/semantic/COMPARISON.json`)

| Capture | A5 | A6 | A6.1 |
|---|---|---|---|
| Pass A6 capture, ticks 0-156 (157 samples) | `18123edd…9304` | `18123edd…9304` | `18123edd…9304` |
| Pass A6.1 capture, ticks 0-192 (193 samples) | `74c3951d…c85e` | `74c3951d…c85e` | `74c3951d…c85e` |

- The 156-tick result equals the brief's expected `18123edd91cb0cf171408f2196ba0968bf5ac5322485eb329089f27c19895304`, every sample matches, and the capture implementation hashes are equal.
- The 192-tick capture adds a type-preserving digest of the in-memory latest map, because canonical JSON alone cannot tell `126` from `126.0`.
- All 193 samples match across A5, A6 and A6.1 through the tick-192 threshold boundary (165 events at tick 192).
