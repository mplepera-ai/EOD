# Echoes of Divinity — Claude Delta Verification Prompt, Phase 0A.1

Perform a **narrow independent delta verification** of the corrected Phase 0A candidate against:

- the original Phase 0A review candidate;
- the prior Claude Independent Code Audit;
- the Phase 0A.1 Codex correction prompt; and
- Architecture Baseline 0.1 (frozen).

Do not perform a broad gameplay/design review. Do not write or modify code.

## Verify exactly these items

### 1. Migration pipeline

Confirm that:

- source envelope integrity is checked before migration is invoked;
- a source is not required to match the current exact envelope field set before migration;
- migration operates on a copy;
- downstream current-schema validation operates on `migration.candidate`;
- the migrated candidate is the effective envelope/snapshot returned to the caller;
- current schema-1 no-op behavior still works;
- the new regression test genuinely proves use of the transformed candidate and rejects a corrupted source before the migration seam runs;
- no fictitious production historical schema was added just to satisfy the test.

### 2. Build compatibility policy

Confirm that:

- changing only `game_build` no longer rejects an otherwise compatible save;
- `schema_version` / `content_manifest_version` remain compatibility controls;
- exact `engine_version` matching remains intentional for this baseline;
- the regression test specifically proves the `game_build` policy rather than accidentally bypassing all compatibility checks.

### 3. Autosave cold-start deferral

Confirm that documentation explicitly states:

- `load_autosave(generation)` is not a cold-start Resume discovery contract;
- a wrong generation can select a stale valid slot;
- the issue blocks a future playable Resume feature until a self-discovering ordering mechanism is implemented and tested;
- the corrective delta did not prematurely redesign autosave/resume or add a test that blesses stale selection as correct.

### 4. Structural boundary scan

Confirm that `app/` and `persistence/` are now scanned using the same relevant Phase 0A structural restrictions, without weakening the existing directories or negative controls.

### 5. Regression/scope integrity

Confirm from source and evidence that:

- every original test remains present in intent;
- total assertions are greater than 1,615 and all pass in the supplied logs;
- clean-checkout verification also passes;
- frozen architecture manifest remains 26/26;
- `docs/architecture/` was not modified;
- no gameplay/presentation system was added;
- no unrelated refactor or dependency was introduced.

If Godot 4.7.2 is available, independently execute the full suite. If it is not available, state that limitation explicitly and inspect source plus supplied complete logs without overstating independent execution.

## Output format

Return:

1. **Verdict:** `READY TO FREEZE`, `READY WITH CHANGES`, or `NOT READY`.
2. A table for the four correction items with `Resolved / Partially Resolved / Not Resolved`.
3. Any new Critical/High findings introduced by the delta.
4. Any Medium finding that should block Code Baseline 0.1 specifically.
5. Test/evidence verification, including whether the suite was independently executed.
6. Final exact pre-freeze action list. If none, state: **No further corrective action required before Code Baseline 0.1 freeze.**

Do not recommend Phase 0B/First Miracle features in this audit.
