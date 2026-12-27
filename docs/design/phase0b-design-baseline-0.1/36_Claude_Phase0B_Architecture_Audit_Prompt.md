# Echoes of Divinity - Claude Phase 0B Architecture Audit Prompt

You are performing an independent PRE-CODE architecture/design audit. Do not write or modify code. Do not expand the game into First Miracle or later systems.

## Materials
Review the complete Phase 0B Design Review Package (Documents 00 and 21-37) against the included Master Game Design Document, frozen Architecture Baseline 0.1, and accepted Code Baseline 0.1 reference package.

## Required verdict
Return exactly one executive verdict: `READY`, `READY WITH CHANGES`, or `NOT READY`.

## Audit priorities
- Confirm Phase 0B remains the minimum human-simulation foundation and does not silently become a city builder, economy, religion, miracle, or presentation slice.
- Check the proposed fixed-point BPS contract for determinism, overflow, rounding ambiguity and compatibility with the existing canonical JSON codec.
- Check schema-2 world shape, typed identity/reference rules, sorted persistence, reciprocal membership, and later LOD compatibility.
- Trace the real schema-1 -> schema-2 migration design against the accepted Phase 0A.1 migration pipeline. Pay special attention to transformed-candidate integrity re-signing and whether the proposed shared helper creates circular dependencies or weakens source verification.
- Check that schema-1 generic identities/events survive migration without false reclassification or ID reuse.
- Check the need cadence and semantics for contradictions, event spam, large-time-jump divergence or hidden wall-clock/frame dependence.
- Check utility scoring against frozen ADR-019: feasibility before scoring, modifier bounds, deterministic tie-break, hysteresis, real DecisionTrace, no action execution leakage.
- Check that ActionContext does not accidentally become a duplicate fake economy/world model that later production systems cannot replace.
- Check non-omniscience: observation candidate boundary, visible-fact filtering, memory encoding, interpretation inputs and WHY must never expose hidden objective facts.
- Check generic interpretation candidate scoring for deterministic behavior without prematurely hard-coding theology/culture.
- Check belief subject EntityId policy, independent belief dimensions, signed update formula, and whether allowing a subject identity without GodState is safe and migratable.
- Check event ledger volume: routine needs/decisions must not produce pathological append-only growth before compaction exists.
- Check that persistent MemoryRecord plus event-ledger observation/interpretation division is coherent and avoids duplicate authoritative history.
- Check all B1/B2/B3 prompts for exact baseline control, permitted/prohibited scope, tests, deliverables and stop conditions. Prompts 34/35 must remain non-executable until accepted checkpoint commits are inserted.
- Check P0A-DEFER-001 remains visible and is not accidentally solved/used as a playable Resume feature.
- Check structural/performance risks: no O(N^2) human loops, no Node/process simulation, no runtime LLM, no new paid dependency, no premature threads/native optimization.
- Identify conflicts with frozen architecture documents rather than silently resolving them. If a Phase 0B proposal legitimately refines a frozen statement, state whether a new/superseding ADR is sufficient.

## Required report structure
A. Executive verdict
B. Critical findings
C. High findings
D. Medium findings
E. Low/polish findings
F. Cross-document contradictions
G. Missing tests/verification
H. Phase 0B.1 Codex prompt critique
I. Phase 0B.2/0B.3 future-prompt critique
J. Proposed ADR/risk-addendum disposition
K. Exact pre-code edit list
L. Areas reviewed and found acceptable - do not rewrite

For every Critical/High/Medium finding: name the document/section, explain the failure mode concretely, state whether it blocks Phase 0B.1 or only a later B2/B3 checkpoint, and recommend the minimum correction. Do not recommend paid tools or broader game features.
