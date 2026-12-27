# Echoes of Divinity — Claude Independent Code Audit Prompt — Phase 0A

You are the independent code/architecture reviewer for **Echoes of Divinity Phase 0A**.

## Materials

Review the complete repository candidate supplied as:

`Echoes_of_Divinity_Phase0A_Review_Candidate.zip`

The repository includes the frozen Architecture Baseline 0.1 under `docs/architecture`, including Documents 00–19, the accepted ADR log, risk register, governing Master Game Design Document, prior Claude architecture audits, and Document 14 (the controlling Phase 0A implementation authorization).

Also review:

- `docs/baselines/PHASE0A_REPORT.md`
- `docs/baselines/test-output.txt`
- `docs/baselines/clean-checkout-test-output.txt`
- `docs/baselines/architecture-integrity.txt`
- `docs/baselines/repository-tree.txt`

Reported candidate commit: `103289a`.

If `.git` history is not included in the review package, state that the commit hash cannot be independently verified from the ZIP rather than treating that as a failure.

## Review constraints

- **Do not modify code.**
- **Do not implement First Miracle or any gameplay.**
- Do not redesign the game into a conventional RTS/city-builder/tech-tree model.
- Do not recommend paid tools.
- This is a code-baseline audit, not a new game-design review.
- Treat the frozen architecture documents as authoritative unless you identify an actual contradiction or implementation defect.
- Do not accept a behavior merely because tests pass; inspect whether the tests genuinely prove the claimed property.
- If the pinned Godot 4.7.2 stable executable is available, independently run the required headless suite. If it is unavailable, inspect the supplied unabridged logs and test source and clearly state that runtime execution was not independently reproduced.

## Required audit areas

### 1. Scope and architecture boundary

Verify that Phase 0A stayed inside Document 14:

- no villagers, households, settlements, belief, interpretation, rumor, economy, technology, religion, AI gods, creature systems, miracles, weather gameplay, combat, diplomacy, campaign, or presentation gameplay;
- no C#/.NET, GDExtension, third-party runtime/test framework, plugin, runtime network/LLM dependency, or paid dependency;
- authoritative state remains scene-tree independent;
- no authoritative `_process()` / `_physics_process()` rules;
- application mutation/query boundaries do not allow an accidental second authoritative implementation.

### 2. Determinism

Audit the implementation and tests for:

- EntityId/EventId monotonicity, exhaustion, non-reuse, persistence;
- integer clock overflow and frame-rate independence;
- named RNG stream independence, seed derivation, persistence, and restoration;
- deterministic fresh-vs-loaded collection ordering;
- mid-sequence save/reload continuation;
- hidden wall-clock/render dependence in authoritative state;
- any self-confirming tests where control and candidate share the same bug.

### 3. Event ledger and causal integrity

Verify:

- append immutability;
- detached read/snapshot behavior;
- parent-before-child validation;
- cycle/dangling-reference rejection;
- EventId behavior on rejected appends;
- bounded WHY/causal traversal;
- whether the skeleton is sufficient without prematurely implementing interpretation/belief.

### 4. Serialization and save integrity

Audit:

- canonical JSON behavior;
- signed-int64 lossless representation above 2^53 and at int64 extremes;
- malformed/unknown tag handling;
- exact-schema validation and partial-mutation resistance;
- checksum calculation/validation;
- size limits;
- namespace/slot traversal protections;
- deep-copy/reference aliasing risks.

### 5. Atomic save/backup behavior

Verify the actual code path and tests for:

- temp write/flush/close;
- candidate re-read and validation;
- backup creation/validation/replacement;
- primary atomic replacement;
- failure at each stage leaving the prior valid primary usable;
- recovery-source reporting;
- whether Windows-only verification is appropriately limited and not overclaimed.

### 6. Migration pipeline — specifically adjudicate Chief Finding CD-01

The chief-developer review identified a likely baseline-blocking issue in `persistence/save_service.gd`:

- the frozen Document 05 pipeline says **validate header/checksum before migration**, then migrate sequentially, then validate the migrated current-schema candidate;
- current `SaveService.validate()` appears to call `Migrations.migrate(envelope)` before checksum validation;
- it then appears to ignore `migration.candidate` and continue validating the original `envelope`;
- the initial `Validation.exact(...)` also appears to require the current envelope field set before a future older schema could be migrated.

Determine whether this is a real defect in the authorized **migration interface skeleton** despite schema 1 being the only current schema.

If confirmed, classify severity and specify the minimum correction/test required **without implementing a fictitious shipped schema**. Pay particular attention to whether the architecture should be split into:

1. decode + minimum header/integrity validation of the source envelope;
2. sequential migration of a copied candidate;
3. current-schema exact validation of the migrated candidate;
4. temporary WorldState reconstruction/invariant validation;
5. atomic write of the upgraded current envelope with backup retained.

### 7. Save compatibility keys — adjudicate Chief Finding CD-02

Current validation rejects if any of these do not exactly match current constants:

- `engine_version`
- `game_build`
- `content_manifest_version`

The frozen design clearly defines `schema_version` as the migration/format compatibility key but does not clearly state that every `game_build` change invalidates saves.

Determine whether exact `game_build == "0.0.1-dev"` rejection is an architectural mistake, harmless temporary policy, or something that needs an ADR before Code Baseline 0.1. Also comment on the appropriate role of engine/content versions in compatibility checks.

Do not invent a release policy; identify what must be decided/documented to avoid same-schema save breakage during ordinary development.

### 8. Autosave cold-start discovery — adjudicate Chief Finding CD-03

Current `save_autosave(generation, ...)` and `load_autosave(generation)` use `generation % 3`, but the generation is caller-supplied and is not stored in the envelope or a profile index.

The existing test proves rotation/recovery **when the caller already knows the generation**.

Determine whether this creates a real cold-start/resume gap: after process restart, how does the application discover which slot is newest without already knowing the generation?

If this is a real seam, state whether it must be corrected before Phase 0A baseline freeze or may be explicitly deferred until the first real resume/autosave slice. Do not recommend wall-clock timestamps as authoritative ordering.

### 9. Numeric representation extension point

Schema 1 intentionally rejects floats, while the frozen future data model contains normalized continuous values for needs, traits, belief, etc.

This is not necessarily a Phase 0A defect. Verify that current code does not silently contradict the frozen documents, and state what explicit decision must occur before First Miracle persists those values (e.g. deterministic fixed-point representation vs codec/schema extension + migration).

### 10. Test adequacy and honesty

Review all tests A–M plus additional autosave/endurance tests.

Look for:

- tests that share implementation assumptions with the code and therefore cannot detect a class of defect;
- missing negative controls;
- mutation/aliasing holes;
- false claims in `PHASE0A_REPORT.md`;
- warning/error filtering weaknesses;
- clean-checkout evidence quality;
- any way prohibited source could bypass the structural scanner.

## Required output

Use this structure:

### A. Executive verdict

Choose one:

- **READY FOR CODE BASELINE FREEZE**
- **READY WITH CHANGES**
- **NOT READY**

State whether Phase 0A may be accepted as the first code baseline.

### B. Critical findings

For each: file/line or section, defect, why it matters, exact minimum correction.

### C. High findings

Same format.

### D. Medium findings

Same format.

### E. Low/polish findings

Same format.

### F. Chief findings disposition

Explicitly mark each as:

- CD-01 Migration pipeline: Confirmed / Not confirmed / Modified finding
- CD-02 Build/version compatibility: Confirmed / Not confirmed / Modified finding
- CD-03 Autosave cold-start discovery: Confirmed / Not confirmed / Modified finding

Explain each disposition.

### G. Tests / verification gaps

List exact new or changed tests required before baseline acceptance.

### H. Scope compliance

State whether prohibited gameplay/systems or architectural boundary violations were found.

### I. Report accuracy

State whether the claims in `PHASE0A_REPORT.md` are supported by the repository and evidence.

### J. Exact pre-freeze action list

Give a numbered list of the minimum actions required before Code Baseline 0.1 may be frozen. If none, say so explicitly.

## Important

Do not write or patch code during this audit. The output will return to the chief-development thread, which will disposition findings and write a narrowly-scoped Codex correction prompt if needed.
