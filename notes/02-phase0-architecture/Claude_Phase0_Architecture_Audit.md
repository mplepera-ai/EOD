# Echoes of Divinity — Claude Architecture Audit (Document 15)

*Independent pre-code review of the Phase 0 Review Package (Documents 00–17) against the Master Game Design Document and the Claude development/verification audit dated 2026-09-19. Conducted per the exact prompt in Document 15. No code was written or modified; no game systems beyond the package's own scope were evaluated.*

## A. Executive verdict

**READY WITH CHANGES.**

The package is unusually disciplined for a Phase 0 architecture set — it already implements nearly every recommendation a first-pass review of the Master Game Design Document would make: hard separation of simulation from presentation, deterministic ticks and named RNG streams, an append-only event ledger with real causal edges, explainability treated as architecture (not UI), a harness that's contractually required to call production code, and a seven-gate acceptance process that specifically targets AI-assisted-development failure modes (scope drift, test weakening, duplicate implementations).

**Phase 0A specifically (Document 14) can proceed as scoped** — none of the findings below block the narrow ID/clock/event-ledger/save skeleton it defines. The "with changes" qualifier is about **Architecture Baseline 0.1 as a whole**: one High finding (the LOD/identity-promotion contract, §B.1) and a cluster of Medium findings should get an explicit decision or a documented "deferred to Phase 0B/First Miracle" note before the *First Miracle* implementation prompt is written, since several of them sit squarely inside First Miracle's own scope (villager identity, utility-score bounds, presentation-adapter mechanism).

## B. Critical findings

None. No document contains a data-loss, nondeterminism, or architecture-integrity issue severe enough to block baseline freeze outright.

## C. High findings

### C.1 — No LOD aggregation/promotion contract in the data model (Doc 03, Doc 08)

**Document/section:** `03_Simulation_Data_Model_v0.1` §§1–2, 8–9; `08_Performance_and_Target_Device_Budget` §3 (LOD0–LOD3).

**Why it's blocking (for Baseline 0.1, not for Phase 0A):** Document 08 commits the project to a four-tier LOD roadmap reaching "100k+ abstract population," and the Master Game Design Document's §18 ("Instantiation and Aggregation," "Preservation of Causality") treats this as central, not incidental. But the Simulation Data Model's invariants (§9) say nothing about what happens to a `Villager`'s `EntityId`, `MemoryRecord`s, or `BeliefProfile` when that villager is aggregated into a statistical cohort and later re-instantiated. The audit's own attention point #8 ("identity stability, and ability to later support LOD aggregation/promotion") names this exact gap.

Concretely, unresolved questions that the *current* schema can't answer: Does an aggregated villager keep its `EntityId` (so memories/events referencing it stay valid), or does aggregation destroy and later regenerate the record (breaking `MemoryRecord.owner_id` and any `InterpretationRecord` that names that villager)? Does `Household`/`Settlement` membership survive a promotion/demotion round trip? Is there a "cohort" record type at all, or is aggregation assumed to be pure math with no addressable entity?

This doesn't block Phase 0A (no villagers exist yet) or even First Miracle (30–50 villagers, no aggregation required per Doc 11 §10). It *does* block writing the First-Miracle-to-population-scaling transition safely, and retrofitting identity stability after villager/memory code exists is a much bigger rewrite than deciding it now.

**Recommended correction:** Add a short §10 to Document 03 ("LOD Lifecycle Contract") that states, even in outline form: (a) whether `EntityId` survives aggregation, (b) what a cohort/aggregate record type looks like and how it relates to `Settlement`, (c) the minimum guarantee for memory/event references when their subject is aggregated (e.g., "memories referencing an aggregated villager remain valid but the villager's live state fields become unavailable until re-instantiation"). This can be a policy decision with a stub schema — it does not need to be implemented in Phase 0A, just decided and recorded (ADR-017 candidate) so First Miracle code doesn't have to be rewritten when population scaling begins.

## D. Medium findings

### D.1 — Utility-score bounding is asserted as a test, not specified as a mechanism (Doc 07)

`07_AI_Architecture` §2 gives the scoring formula as a chain of multiplicative modifiers plus "bounded context adjustments," and §10 lists "Utility scores are bounded, no NaN/Infinity" as an acceptance test. But no document specifies *how* boundedness is guaranteed — each modifier's valid range, clamping order, or what happens when several modifiers near their extremes multiply together. This is exactly the kind of gap an AI coding agent fills with a plausible-looking but fragile implementation (e.g., an unclamped `trait_modifier` that can zero out a legitimately urgent action, or compounding multipliers that occasionally overflow only in rare fixture combinations tests don't happen to hit). The doc also doesn't state a tie-break policy for equal-utility actions (Document 04 §6 mentions "RNG/tie-break state" exists in `DecisionTrace`, but Document 07 never defines the rule it's recording).

**Recommended correction:** Add to Document 07 an explicit normalization policy (e.g., "each modifier ∈ [0.0, 2.0]; final score clamped to [0, MAX_SCORE]; ties broken by the action's own deterministic RNG stream, recorded in DecisionTrace") before First Miracle AI work begins. This is a one-paragraph addition, not a redesign.

### D.2 — Presentation-adapter mechanism is undefined (Doc 02)

`02_Technical_Architecture_Specification` §2 draws "Presentation Adapter" as a box that "maps state -> animation / VFX / UI" but no document specifies the actual mechanism — polling of read models each frame, signals emitted from the event ledger, or a diff between snapshots. Document 12 §5 explicitly lists "LOD/presentation code accidentally owning authoritative simulation state" as an independent-audit focus area, which implies the authors already sense this seam is risky — but the architecture package doesn't yet close it. Given the determinism requirement ("simulation results must not depend on render frame rate," Doc 02 §5), the adapter mechanism has real implications: a naive signal-per-state-change design could implicitly couple simulation throughput to presentation/UI thread cost on a loaded mobile device, exactly the kind of thing Document 08's frame budget exists to prevent.

**Recommended correction:** Not blocking for Phase 0A (no presentation exists yet). Should be specified — even briefly — before First Miracle implementation begins, since First Miracle is the first slice that actually needs this adapter.

### D.3 — First Miracle slice validates benevolent/silent branches but not the fear/dependence axis (Doc 11)

`11_First_Miracle_Vertical_Slice_Specification` §3 lists only benevolent player abilities (move object, rain, plant growth, heal, benign sign) plus the required silence branch (§7). The Master Game Design Document treats fear as a co-equal divine strategy with its own belief dynamics (MGDD 13.4, "Fear as a Strategy") and `BeliefProfile` (Doc 03) carries a `fear` field alongside `recognition/devotion/trust/reverence/dependence`. As scoped, the slice may never exercise the `fear` dimension of the belief model at all — silence tests *withholding* aid (stressing trust/dependence) but nothing in-scope tests a miracle read as threatening.

This is a legitimate scope choice, not an error — Document 11 §10's non-goals are appropriately conservative — but it should be an explicit, recorded decision rather than an implicit gap. If `fear` genuinely isn't exercised by any Phase 0 acceptance fixture, a later bug in that field's logic (unbounded, NaN, or simply dead code) would not be caught by the seven-gate evidence package for this baseline.

**Recommended correction:** Add one line to Document 11 or the ADR log explicitly stating that fear/dependence-axis validation is deferred to a named later slice, so it's a documented deferral (per Document 09 §9's "known deferred issues are recorded" rule) rather than a silent one.

### D.4 — GDScript container-ordering determinism trap not explicitly called out (Doc 03, Doc 09)

Document 03 §1 states the right general principle ("Lists whose order affects results must be stored or iterated in deterministic order"), and GDScript Dictionaries do preserve insertion order, so this is lower-risk than in languages with hash-randomized iteration. But insertion order itself can silently diverge between a freshly-constructed world and one rebuilt from a save (e.g., a Dictionary keyed by `EntityId` populated by iterating a `Settlement.population` list during load vs. during normal play) — a very plausible mistake for an AI coding agent to make without noticing, since it won't fail on the *first* determinism test if construction order happens to match in the simple fixture.

**Recommended correction:** Add one explicit repository rule to Document 09 (or a note in Document 03 §1): any collection whose construction path differs between "fresh world" and "loaded world" must be explicitly sorted by a stable key before any order-sensitive iteration, and at least one determinism fixture should specifically exercise a save/load round trip *before* running the order-sensitive system, not just immediately after world creation.

### D.5 — Prohibited-scope rules (Doc 14) are prose, not structurally verified

Document 14's Do-Not list ("Do NOT implement simulation rules inside Node `_process` callbacks," "Do NOT serialize live Node trees as authoritative saves") is exactly right, but nothing in the Minimum Tests (A–I) structurally verifies it — the tests check behavior (determinism, round-trip correctness), not the architectural boundary itself. An implementation could pass every listed test while still leaking a stray `_process()` override into `res://domain` or `res://simulation`, and nothing would catch it until a human or Claude reads the diff.

**Recommended correction:** Add one minimum test/CI check to Document 14: a structural scan (even a simple grep-based check) confirming no `_process`/`_physics_process` overrides exist under `res://domain`, `res://simulation`, `res://events`, or `res://ai`, and that Phase 0A's headless test run instantiates zero renderable scene nodes. This directly answers Document 14's own "Expected Review Questions" #1, which the document poses but doesn't yet test for.

## E. Low / polish findings

- **Doc 14 baseline section** doesn't specify whether the Godot "standard build" excludes the .NET/C# module. Given ADR-002 deprioritizes C#, state explicitly "GDScript-only editor build" to prevent an implementer from installing the .NET-enabled build and defaulting to a C# project template.
- **Doc 05** defines save-content policy and a compaction test ("Large ledger... remains within budget") but no document states a concrete on-disk save-size budget the way Document 08 states frame/tick/memory budgets. A numeric target (e.g., "≤ N MB for M in-game years at Phase 0 population") would give the compaction policy something concrete to be measured against.
- **Doc 14 minimum tests** cover ID-allocator monotonicity (test A) and general save/load round trip (test F) but don't separately test that the entity/event ID *allocators'* internal counters survive a save/load cycle without reset or collision — worth a standalone assertion rather than relying on it being implied by tests A and F together.
- **Doc 08 §1** recommends profiling on "one lower-mid Android device and one modern iOS device" but doesn't name specific reference devices/OS versions to pin the budget against — worth naming two concrete SKUs once hardware is chosen, so "meets budget" has an unambiguous reference point rather than "a device roughly this class."
- **Renderer feature-sufficiency for the art direction is untested.** Godot's Mobile renderer has historically had a narrower dynamic-lighting/shadow feature set than Forward+; since the chosen art direction (stylized low-poly 3D with weather/day-night) leans on lighting for a lot of its visual identity, a short renderer capability spike — confirming Mobile renderer can produce the intended look before art production scales up — would be cheap insurance against a late renderer swap.

## F. Cross-document contradictions

None found that rise to an actual contradiction. Two items are worth naming so they aren't mistaken for contradictions on a later read:

- Document 08 projects LOD3 populations of "100k+" while Document 01's Phase 0 non-goals state "No attempt to simulate thousands of fully active individual villagers in the first slice" — these are consistent (one is a long-term architecture goal explicitly marked "not verified capacity," the other is Phase 0 scope), not contradictory, but a reader skimming both in isolation could read them as inconsistent. Consider a one-line cross-reference between them.
- Document 06's 360-day abstract calendar is flagged by the document itself as "a technical simplification, not a lore commitment" — correctly self-aware, not a contradiction, and appropriately deferred.

## G. Missing tests / verification

In addition to the tests named in D.4 and D.5 above:

1. A determinism fixture that saves/loads *mid-sequence* (not just at start or end) and confirms continuation matches an uninterrupted control — Document 06 §7 states this requirement in principle ("Save/load at tick N then continue to N+K matches uninterrupted simulation") but Document 14's Phase 0A minimum tests only list a general round trip (F) and continuation (G) without pinning save point N to something other than t=0.
2. A structural test confirming zero scene-tree/Node instantiation during headless Phase 0A test runs (per D.5).
3. A standalone ID-allocator-persistence test, separated from general round-trip (per E, bullet 3).
4. Once First Miracle begins: a test that exercises order-sensitive iteration specifically *after* a load (per D.4), not only after fresh world creation.

## H. Phase 0A Codex prompt critique

Document 14 is close to exemplary as an AI-coding prompt against Document 13's own contract requirements (§7): it states baseline, objective, permitted/prohibited scope, required architecture, minimum tests, deliverable report, and stop condition, all concretely. Two changes recommended before it's run:

1. Add the structural `_process`/scene-node checks from D.5/G.2 to the Minimum Tests list — this is the single highest-value addition, since it converts a currently prose-only prohibition into something the seven-gate Scope/Logic gates can mechanically verify.
2. Resolve the `<INSERT_ACCEPTED_COMMIT_OR_EMPTY_REPO_ID>` placeholder and the GDScript-only build clarification (E, bullet 1) before dispatch — both are already correctly flagged as unresolved by the document's own "Do not run yet" notice, so this is confirming the document's own gate, not a new finding.

No other changes are needed to Document 14 for Phase 0A specifically — the prohibited-scope list is genuinely strict enough to prevent the feature creep this project is most exposed to (a densely cross-referenced 20-chapter design under heavy AI-assisted coding).

## I. Recommended exact edits before baseline freeze

1. **Document 03:** add §10 "LOD Lifecycle Contract" — decide and record whether `EntityId` survives aggregation/promotion, and sketch the minimum cohort/aggregate record shape (C.1). Candidate ADR-017.
2. **Document 07:** add explicit modifier bounds and a tie-break rule for the utility formula (D.1).
3. **Document 02:** add a short "Presentation Adapter Mechanism" subsection under §2 or §7 stating how state changes reach presentation (signals vs. polling vs. diffed read models) and confirming it cannot feed back into simulation timing (D.2).
4. **Document 11 or the ADR log:** one line explicitly deferring fear/dependence-axis validation to a named later slice (D.3).
5. **Document 09:** add the stable-ordering-after-load rule (D.4).
6. **Document 14:** add the structural Node/`_process` scan to Minimum Tests, resolve the baseline-commit placeholder, and state "GDScript-only, non-.NET build" (D.5, E).
7. **Document 08:** add a concrete on-disk save-size budget number and name two reference test devices (E).
8. Optional, low-priority: add a one-line cross-reference between Document 08's LOD3 target and Document 01's Phase 0 non-goal so they're not misread as contradictory on a skim (F).

None of these require redesigning any accepted decision in the Architecture Decision Log — all are additions or clarifications within documents already in the package.

## J. Areas reviewed and found acceptable (do not rewrite)

- **Simulation/presentation separation** (Doc 02 §§2, 7–8; ADR-004) — correctly enforced in principle and in Document 14's explicit prohibitions. No changes needed.
- **Determinism model** (Doc 02 §5, Doc 06, ADR-005/006) — integer ticks, named RNG streams, presentation-randomness isolation, and the determinism test list are all sound. (D.4 adds one specific trap to guard against; it doesn't require changing the model.)
- **Event ledger and causal-edge design** (Doc 04) — the four-layer actual/observation/interpretation/narrative model, causal-edge rules, retention/compaction classes, and WHY query contract are well-designed and map directly onto the Master Game Design Document's explainability requirement. Strong work.
- **Save/migration architecture** (Doc 05) — atomic write pattern, one-migration-function-per-step rule, backup-on-migrate, and the save test matrix are professional-grade and need no redesign.
- **Command boundary** (Doc 02 §4, ADR-007) — clean, prevents the exact bypass risks (UI, dev tools, AI) the audit rubric asks about.
- **AI architecture's difficulty model** (Doc 07 §§7–8, ADR-012, Risk R-08) — "difficulty changes competence, not resources" is correctly enforced across the charter, AI doc, ADR log, and risk register consistently. This is one of the hardest things to get right in this genre and it's handled well.
- **Development harness spec** (Doc 10) — explicit production-code-reuse rule, save isolation, and acceptance criteria directly answer the governing development audit's harness lessons. No changes needed.
- **Repository/AI coding standards and the seven-gate process** (Doc 09, 12, 13) — proportionate to the project's actual risk (AI-assisted development of a densely cross-referenced system). Not overengineered for a solo/AI-assisted team; this is the correct weight of process given Risk R-05 and R-13.
- **First Miracle slice's core scenario and silence branch** (Doc 11 §§6–7) — a genuinely faithful, appropriately narrow test of the game's actual thesis (interpretation diversity, autonomous villager behavior, abstention as a real choice). Non-goals list (§10) is disciplined and correctly conservative.
- **Risk register** (Doc 17) — comprehensive and specific; several risks named here (R-04, R-05, R-13, R-14) are the same failure modes this audit independently flagged, which is a good sign the team already has visibility into its own risk surface.

---

*Per Document 15's instructions: this review did not modify or write code, did not expand the project into later game systems, did not recommend paid tools, and did not propose replacing the design with a conventional RTS/city-builder/tech-tree model. All findings above are factual/technical (architecture completeness, testability, determinism) rather than genre or design preference.*
