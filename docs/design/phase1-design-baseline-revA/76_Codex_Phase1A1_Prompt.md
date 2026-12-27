# Echoes of Divinity — Codex Phase 1A.1 Implementation Prompt

**STATUS: DRAFT / LOCKED / DO NOT EXECUTE**

Do not execute until the chief-developer thread explicitly authorizes Phase 1A.1 and supplies the frozen Phase 1 Design Baseline identity.

## Starting point

- Exact source baseline: `5084386c9e1e5c02bc7295e2c8778926c26b8e78` (`code-baseline-0.2`).
- Preserve accepted tags, architecture, tests and Code Baseline 0.2 behavior.
- One branch/worktree; no concurrent AI edits.

## Goal

Implement **Phase 1A.1 only**: headless deterministic spatial/schema foundation. Deliver schema 3, authoritative island/site/spatial-presence/world-object records, deterministic queries, strict validation, and real schema-2 → schema-3 migration.

## Required

1. Implement `IslandSpatialState`, `SpatialPresence`, `SiteRecord`, `WorldObjectRecord` contracts/stores. `EnvironmentCell` is not authorized in 1A.1.
2. Persist spatial numbers as integers only; explicit `value is int` validation, rejecting bools/floats/coercions.
3. Stable EntityId/site ordering; deterministic distance/site queries only. No pathfinding/movement execution.
4. Real schema-2 → schema-3 migration preserving all Phase 0B state. Generic old saves receive no scenario-specific First Miracle content.
5. Keep the checkpoint headless: no scene/read-model/presentation code.
6. Extend schema validation, integrity, rollback and deterministic save/load continuation tests.
7. Expand dependency/boundary tests for new spatial modules.
8. Preserve the full Code Baseline 0.2 regression floor: **37 groups / 2,848 checks / 0 failures** in normal and clean-export runs before additive 1A.1 assertions.
9. Add adversarial bool/float, dangling/duplicate ID, bounds/order, malformed snapshot and rollback tests.
10. Provide deterministic digest and migration evidence.

## Prohibited

- No scenes, `WorldRoot`, `WorldViewState`, visual pools, terrain mesh, camera/touch/select/inspect UI, VFX or renderer spike. These belong to 1A.2–1A.4.
- No environment/crop simulation, DivineState, miracles, rumor/candidate changes, action execution, jobs/economy, pathfinding, Resume work, formula/cadence changes, Low-debt cleanup, engine/renderer changes, or parallel demo system.

## Deliver

Candidate repository ZIP, full-history Git bundle, delivery receipt, implementation report, complete normal/clean logs, changed-file list, schema/migration evidence, dependency evidence, deterministic digests and package hashes. **Stop before Phase 1A.2.**
