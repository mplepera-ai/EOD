# Echoes of Divinity - Codex Implementation Prompt - Phase 0B.3 Human Meaning Primitives

**STATUS: NOT AUTHORIZED - REQUIRES ACCEPTED PHASE 0B.2 COMMIT

Governing starting code baseline for Phase 0B.1: `code-baseline-0.1` / `cf65261bf8f359dd2b70881f1074e1dc19f9c3b6`.
Godot: 4.7.2 stable, GDScript-only/non-.NET.
Treat the frozen Architecture Baseline 0.1, Master Game Design Document, Phase 0B design documents, and accepted prior code baseline as controlling.


## Baseline prerequisite
DO NOT RUN until `<ACCEPTED_0B2_COMMIT>` has been filled after independent acceptance of Phase 0B.2. Start from that exact commit.

## Objective
Implement only the Phase 0B.3 actual-event -> observation -> interpretation -> memory/belief primitive pipeline from Documents 26-27 plus the headless integration fixture/budgets. Do not implement miracles, religion, rumor, culture or presentation.

## Required implementation
- Production perception primitive receives explicit sorted observer candidates and validated PerceptionInputs; it does not search the world spatially.
- Compute fixed-point observation quality; copy only explicitly perceivable source-fact keys; emit human.observation parented by objective event.
- Implement generic InterpretationCandidate scoring using centered traits, supplied evidence and named `human.interpretation_tiebreak`; record all candidate scores in human.interpretation.
- Create persistent MemoryRecord only for actual observers, using perceived facts only; maintain owner reciprocity and emit human.memory_created.
- Apply bounded confidence-scaled belief_effects to a resolvable reserved subject EntityId that is not a Phase 0B typed human/settlement/household/memory identity; maintain independent six-dimension BeliefRecord and emit human.belief_updated with old/delta/new values.
- Provide structured WHY queries for belief and memory/interpretation chains without inventing natural-language facts.
- Add standard 40-villager anomaly integration fixture and deterministic digest; record save-size/timing evidence required by Document 30.

## Required tests
- Preserve every accepted prior test.
- Non-observer ignorance; hidden-fact non-leakage; quality and support math; candidate diversity; deterministic interpretation tie-break across save/load.
- Memory reference/reciprocity and deep-copy isolation.
- Belief subject resolution; zero-subject no-update; all six dimensions bounded; signed clamping; recognition/trust behavior; frozen fear/dependence numeric invariants.
- Exact causal chain actual -> observation -> interpretation -> memory/belief; WHY never attributes hidden fact to villager knowledge.
- Standard fixture repeated-run and save/load deterministic digest; data-growth budgets pass.

## Prohibited scope
- No player GodState, miracle, divine power, actual theology rules, rumor/transmission, collective belief, culture/religion, institutions, science/knowledge system, memory decay/compaction, economy/movement, presentation/First Miracle, Resume redesign, runtime LLM or new dependency.

## Deliverables and stop
Return candidate repository/bundle, exact lineage, full test logs, changed-files report, data-size/timing evidence, and `PHASE0B3_REPORT.md`. Stop. Do not begin First Miracle. Final Phase 0B acceptance and Code Baseline 0.2 freeze require chief-developer + Claude review.
