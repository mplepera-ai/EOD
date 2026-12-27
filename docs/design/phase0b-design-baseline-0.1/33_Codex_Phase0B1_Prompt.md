# Echoes of Divinity - Codex Implementation Prompt - Phase 0B.1 Human Domain Foundation

**STATUS: AUTHORIZED FOR EXECUTION - PHASE 0B.1 ONLY**

Authorization record: Document 40. Stop after Phase 0B.1; do not begin Phase 0B.2.

Governing starting code baseline for Phase 0B.1: `code-baseline-0.1` / `cf65261bf8f359dd2b70881f1074e1dc19f9c3b6`.
Godot: 4.7.2 stable, GDScript-only/non-.NET.
Treat the frozen Architecture Baseline 0.1, Master Game Design Document, Phase 0B design documents, and accepted prior code baseline as controlling.


## Starting baseline
Start from exact commit `cf65261bf8f359dd2b70881f1074e1dc19f9c3b6`. Verify `git rev-parse HEAD` and the `code-baseline-0.1` tag before editing. Preserve frozen architecture files byte-for-byte.

## Objective
Implement only Phase 0B.1: fixed-point authoritative numeric helper, schema-2 human-domain storage for settlement/household/villager/memory extension points, controlled creation/read APIs, and real schema-1 -> schema-2 migration. Produce no needs behavior, AI, perception, belief processing, gameplay, or presentation.

## Required implementation
- Add a shared fixed-point helper implementing the Document 22 BPS contract and tests. Do not add authoritative float serialization.
- Expand authoritative WorldState to own runtime stores/indexes for settlements, households, villagers and memories while preserving the existing global identity registry. Persist each store as a sorted Array of exact-shape records.
- Implement the exact Phase 0B records/invariants from Document 23. `current_intent` is null on creation; `memory_ids` and `beliefs` start empty. Health/needs/traits are exact fixed-point records. No behavior system changes them in 0B.1.
- Add WorldSession/service APIs needed to register a settlement and atomically create/register a non-empty household with its initial villager record(s), plus detached read APIs. The API must prevent externally visible empty households or partial reciprocal membership. Do not implement move/delete/reproduction APIs.
- Advance save schema to 2. Add sequential production migration 1 -> 2 exactly as Document 28 specifies. Preserve every existing schema-1 identity, event, allocator, clock and RNG value and add empty human stores.
- Introduce one shared persistence integrity helper so SaveService and migrations use one checksum/signing implementation; dependency direction must remain persistence save/migration -> integrity -> canonical codec with no cycle. Add a dedicated frozen schema-1 validator so checksum-valid malformed old snapshots are rejected before transform. Transformed migration candidates must be re-signed before current-schema validation. SaveService must still verify source before migration and validate the transformed current candidate after migration.
- Create a frozen schema-1 golden fixture sourced from Code Baseline 0.1 behavior and record its SHA-256 in the Phase 0B.1 report.
- Update validation for schema 2 exact shapes/reference reciprocity/sorted arrays. Invalid/unsorted/dangling/duplicate data must fail before session replacement.
- Update domain/persistence READMEs only as necessary to document the accepted new contract. Do not edit the frozen architecture documents.

## Required tests
- Structural dependency-direction check: `migration_registry.gd` must not preload `save_service.gd`; the shared integrity helper must not depend on SaveService/MigrationRegistry; required direction is save/migration -> integrity -> canonical codec.
- Preserve every Code Baseline 0.1 regression property; no original test may be weakened or silently removed.
- Fixed-point arithmetic/range/rounding/overflow guards; reject authoritative floats in new human state.
- Registration IDs, exact record shape, negative/pre-epoch birth_tick support, life-age arithmetic safety, deep-copy read isolation.
- Reciprocal settlement/household/villager membership and invalid-reference rejection.
- Intentionally scramble runtime insertion order and prove snapshot stores are sorted and save/load continuation is deterministic.
- Schema-2 current round trip and continuation.
- Golden schema-1 -> 2 migration preserving all prior material state; empty new stores; allocator/EventId/RNG continuation; tampered source rejected before migration; checksum-valid semantically malformed schema-1 rejected by old-schema validator; stale transformed integrity rejected; current schema-2 no-op unchanged.
- Structural scan covers every new authoritative directory/file and confirms zero Node/process callbacks.
- Headless isolation remains zero gameplay/renderable nodes.

## Prohibited scope
- Do NOT implement needs drift, life-stage behavior, utility AI, intents/DecisionTrace, perception, memories beyond record storage, interpretations, belief updates, miracles, gods, economy, resources, movement/pathfinding, presentation, First Miracle, resume/autosave redesign, or any later gameplay system.
- Do NOT add C#, GDExtension, third-party test framework, runtime network/LLM, threads, or paid dependencies.
- Do NOT refactor Phase 0A modules except the minimum persistence/world/session changes required for schema 2 and human storage.

## Deliverables
- Complete repository ZIP and Git bundle/history for the candidate commit.
- Exact candidate commit and parent commit.
- Full normal and clean-checkout headless test logs.
- Changed-files report and statement that frozen architecture files remain unchanged.
- Golden schema-1 fixture + hash and migration evidence.
- `PHASE0B1_REPORT.md` explaining implementation choices, tests, warnings/deviations, and explicit stop.

## Stop condition
Stop after Phase 0B.1 passes its own tests and evidence is packaged. Do not begin Phase 0B.2. Do not claim accepted checkpoint or Code Baseline 0.2; independent review is still required.
