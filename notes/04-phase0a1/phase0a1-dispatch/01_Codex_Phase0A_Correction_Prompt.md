# Echoes of Divinity — Codex Correction Prompt: Phase 0A.1

## Authority

You are correcting the existing **Echoes of Divinity Phase 0A review candidate** only.

Starting candidate: commit reported as `103289a` (`feat(phase0a): bootstrap deterministic architecture skeleton`).

Governing architecture: **Architecture Baseline 0.1 — FROZEN**. Do not modify any file under `docs/architecture/` and do not modify the frozen architecture manifest.

This prompt is a narrow corrective delta based on the Chief Developer review and the independent Claude code audit. It does **not** authorize gameplay or a broader refactor.

## Objective

Correct the four accepted pre-freeze items below, add targeted regression coverage, rerun the complete Phase 0A verification suite, and stop.

## Required changes

### 1. Fix the save migration validation pipeline — BLOCKING / HIGH

Current problem in `persistence/save_service.gd`:

- current-schema exact-field validation runs before migration;
- migration runs before source checksum verification; and
- `migration.candidate` is computed but downstream validation continues to use the original source envelope.

Refactor the validation path so its effective order is:

1. Confirm the decoded source is a dictionary and minimally validate only what is necessary to safely identify and integrity-check it:
   - `format == "EOD_WORLD_SAVE"`;
   - `schema_version` exists and is an integer;
   - `integrity` has the required integrity-header shape and uses `sha256`.
2. Verify the checksum/hash against the **source envelope exactly as received**, excluding only the `integrity` field from the canonical hash body.
   - A checksum failure must stop processing before migration is invoked.
3. Invoke migration on a **deep copy** of the verified source envelope.
4. Require a successful result containing `migration.candidate`.
5. Perform the current exact-envelope-field check against `migration.candidate`.
6. Perform current compatibility, timestamp, retention, snapshot, and envelope/snapshot consistency checks against `migration.candidate`.
7. Return the migrated/current candidate and its snapshot as the validated effective load result.

Do not validate the source against the current exact field list before migration.

Do not add a fabricated production schema-0 or pretend any historical save schema shipped.

#### Migration regression requirement

Add a test-only seam/fixture that can supply a synthetic transform without registering a fictitious production migration. The regression must prove at minimum:

- a checksum-valid source envelope with a deliberately different prior-source shape reaches the migration seam;
- the transform returns a fully valid current candidate;
- downstream validation uses the transformed candidate;
- the returned snapshot/envelope are from the transformed candidate, not the source;
- a checksum-corrupted source is rejected before the migration seam is invoked;
- the current schema-1 no-op migration still behaves exactly as before.

Prefer the smallest production seam needed for testability. Do not introduce a second save implementation or test-only logic into the production migration registry.

### 2. Make `game_build` descriptive metadata, not a hard compatibility key

Policy for this baseline:

- `schema_version`: structural compatibility key;
- `content_manifest_version`: hard compatibility key;
- `engine_version`: retain the existing exact-match requirement for this baseline;
- `game_build`: descriptive metadata only.

Change validation so a different `game_build` string, by itself, does not reject an otherwise valid same-schema/current-content/current-engine save.

Add a regression test that takes a valid envelope, changes only `game_build`, recomputes source integrity as required, and confirms it validates/loads successfully.

Add a concise code comment near the compatibility check explaining that build labels are descriptive; engine-version compatibility remains intentionally strict pending the formal engine-upgrade ADR/regression process.

### 3. Record autosave cold-start discovery as an explicit deferred blocker

Do not redesign autosaves in this pass.

The current `load_autosave(generation)` requires a correct caller-supplied generation and can return a valid but stale slot when the guess is wrong. Preserve the current low-level Phase 0A rotation/recovery behavior, but make its limitation impossible to mistake for a future resume contract.

Required documentation changes outside `docs/architecture/`:

- Update the persistence README and/or Phase 0A baseline/deferred-items documentation to state explicitly:
  - `load_autosave(generation)` is not a cold-start discovery API;
  - it must not be used for a playable Resume flow;
  - wrong-generation input can silently select a stale valid slot;
  - a future autosave/resume slice must implement self-discovering ordering and test cold restart/out-of-order/corrupt-slot cases;
  - this deferred item blocks acceptance of any future playable resume feature.

If no deferred-items file exists, create a small `docs/baselines/PHASE0A_DEFERRED_ITEMS.md` and reference it from the Phase 0A report or relevant README.

Do not add a test that codifies the stale-slot behavior as desired behavior.

### 4. Extend the structural boundary scan

In the existing test boundary scan, add:

- `app`
- `persistence`

to the directories covered by the same structural rules already applied to `domain`, `simulation`, `events`, `ai`, and `core`.

The test must continue to fail if authoritative/non-presentation scripts under these paths define `_process()` / `_physics_process()` or cease to extend `RefCounted` under the current Phase 0A rules.

Do not weaken any existing scan or negative control.

## Required tests

All original Phase 0A tests A–M and all additional autosave/endurance checks must remain present and must pass unchanged in intent.

Add targeted regression assertions for:

1. source checksum is verified before migration is invoked;
2. a synthetic differently-shaped source reaches a test migration seam and the migrated candidate is the object validated/returned;
3. current-schema no-op migration remains valid;
4. different `game_build` does not block a compatible save;
5. structural boundary scanning now covers both `app/` and `persistence/`.

The total passing assertion count must be **greater than 1,615**. Do not chase a specific number by adding meaningless assertions.

## Required verification

Run, at minimum:

```text
godot --headless --path . --script res://tests/run.gd --quit-after 600
```

Also run the repository's pinned/convenience verification wrapper as appropriate and repeat from a clean Git checkout/export with fresh user data and no editor cache, as Phase 0A did.

Verification requirements:

- zero failed assertions;
- zero final engine/script warnings or errors;
- no display dependency;
- no renderable/gameplay nodes;
- no gameplay code added;
- original architecture manifest still verifies **26/26**;
- frozen `docs/architecture/` files remain byte-identical.

## Prohibited changes

Do **not**:

- implement villagers, households, settlements, beliefs, interpretations, rumors, miracles, weather gameplay, economy, technology, religion, AI gods, creature systems, combat, diplomacy, campaign, presentation, UI, or First Miracle;
- redesign autosave/resume beyond documenting the known cold-start limitation;
- create a real historical migration schema merely to satisfy the test;
- change the frozen architecture documents or their manifest;
- weaken, delete, bypass, or rewrite existing assertions to obtain a pass;
- introduce C#, .NET, GDExtension, third-party test frameworks, plugins, paid services, or runtime network dependencies;
- refactor unrelated working code;
- create an accepted-baseline tag.

## Allowed files / blast radius

Modify only what is necessary within:

- `persistence/save_service.gd`
- `persistence/README.md` (if used for the deferred warning)
- a minimal migration-test seam location if genuinely necessary
- `tests/run.gd`
- `tests/fixtures/` for a new focused migration fixture if needed
- `docs/baselines/` for the updated report/evidence and deferred-items record

Do not edit unrelated modules simply for cleanup.

## Delivery

Return:

1. the complete corrected repository ZIP;
2. exact candidate commit hash;
3. concise diff/file list;
4. updated Phase 0A implementation/verification report identifying this as the corrective delta;
5. complete test output from the normal full run;
6. complete test output from the clean-checkout run;
7. architecture-integrity result showing 26/26;
8. total group/assertion count;
9. explicit statement that no tests were weakened/removed and no gameplay was added;
10. explicit disposition of each of the four items in this prompt.

Suggested commit message:

`fix(phase0a): close save validation and boundary audit findings`

## Stop condition

Stop immediately after the corrective delta and verification artifacts are complete.

Do **not** start Phase 0B, First Miracle, presentation, villagers, or any gameplay work. Code Baseline 0.1 remains unaccepted until Chief Developer review and Claude delta verification are complete.
