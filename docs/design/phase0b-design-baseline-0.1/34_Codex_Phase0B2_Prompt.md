# Echoes of Divinity - Codex Implementation Prompt - Phase 0B.2 Needs & Intent

**STATUS: NOT AUTHORIZED - REQUIRES ACCEPTED PHASE 0B.1 COMMIT

Governing starting code baseline for Phase 0B.1: `code-baseline-0.1` / `cf65261bf8f359dd2b70881f1074e1dc19f9c3b6`.
Godot: 4.7.2 stable, GDScript-only/non-.NET.
Treat the frozen Architecture Baseline 0.1, Master Game Design Document, Phase 0B design documents, and accepted prior code baseline as controlling.


## Baseline prerequisite
DO NOT RUN with Code Baseline 0.1 directly. Replace `<ACCEPTED_0B1_COMMIT>` below only after chief-developer + independent audit acceptance of Phase 0B.1. Start from that exact commit and preserve its tests.

## Objective
Implement only the Phase 0B.2 needs/health/life-stage maintenance and bounded utility-intent selection described in Documents 24-25, including real DecisionTrace evidence. Do not execute actions or add later world systems.

## Required implementation
- Add deterministic 12-tick human maintenance cadence driven by simulation time, with provisional config constants from Document 24.
- Maintain bounded need urgency, health mirror invariant and derived life-stage query.
- Add ActionContext validation/provider boundary and the six Phase 0B action keys.
- Implement the ADR-033 scoped Phase 0B.2 utility pipeline: need pressure folded into base_desire; trait modifier active; context modifier pinned at 10,000; feasibility-first exclusion; bounded adjustments/hysteresis; named `human.utility_tiebreak`; preserve an extensible ordered modifier chain for later authorized terms.
- Persist/restore current_intent exactly as Document 25 defines.
- Emit threshold events only on band changes and human.decision only on material intent change/target change; do not create evaluation telemetry every cadence.
- Provide production read/WHY query access to the actual selected DecisionTrace data.

## Required tests
- Formula-shape regression proves the ADR-033 subset exactly and confirms deferred modifier families remain absent in 0B.2.
- All accepted 0B.1 + Code Baseline regressions remain passing.
- Cadence/bounds/large-jump equivalence/ordering/health mirror/life-stage queries.
- Feasibility exclusion; critical need scenarios; deterministic tie-break across save/load; hysteresis; score bounds/components.
- DecisionTrace contains real components and selected action; current-intent WHY resolves.
- Unchanged reevaluation does not create event spam.
- Standard 40-villager fixture deterministic across repeated run and save/load continuation.

## Prohibited scope
- No action execution, inventory/resource consumption, movement/pathfinding, economy, jobs/skills, social relationship effects, perception/memory/interpretation/belief, gods/miracles, presentation, First Miracle, Resume redesign, threads/native extensions/LLM.

## Deliverables and stop
Return full candidate repository, exact commit lineage, complete normal/clean test logs, changed-files report, implementation report, and stop before Phase 0B.3. Independent acceptance is required.
