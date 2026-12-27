# Echoes of Divinity — Claude Phase 1 Architecture Audit

## Executive Verdict

**READY WITH CHANGES**

The Phase 1 First Miracle design package (Documents 60–76) is architecturally sound, faithfully traces its authority to Architecture Baseline 0.1, Phase 0B Design Baseline 0.1, Code Baseline 0.2 and the MGDD, and closes both forward governance gates (observer-safe candidate generation, P0A-DEFER-001) with credible designs. No Critical or High finding was identified, and no document silently contradicts frozen higher authority. One Medium finding — a real internal inconsistency between the package's own stated checkpoint granularity and its actual locked implementation prompt — must be corrected before Document 76 is authorized. Several Low findings should be closed or explicitly tracked before subphase freezes but do not block freezing the *design* package itself.

This was a design/architecture-only review; no code exists to audit, and none was written.

## Package integrity

`sha256sum -c MANIFEST_SHA256.txt` against all 27 package files: **all OK**. `REFERENCE_Architecture_Baseline_0.1_FROZEN.zip` and `REFERENCE_Phase0B_Design_Baseline_0.1_FROZEN.zip` were extracted and their own internal manifests independently verified (all entries OK), confirming the reference material Documents 61–76 cite is the actual, unmodified frozen baseline content — not a summarized or drifted copy.

## Findings

### Medium

**M.1 — Document 76 collapses Document 74's four-way 1A checkpoint split into one bundled Codex dispatch.**
*References: Doc 74 §2 (checkpoint table: 1A.1/1A.2/1A.3/1A.4, each with its own deliverable and "Stop condition"), Doc 74 §1 ("chief developer issues* ***one narrow Codex prompt*** *with explicit blast radius and stop condition" — singular, per checkpoint), Doc 63 §8 ("1A Stop Condition" — treats 1A as one boundary), Doc 76 (single "Goal"/"Required work" list spanning all of schema+migration+read-model+WorldRoot+pooling+island+camera/UI+renderer spike, one "Stop before Phase 1B").*

Document 74 explicitly breaks 1A into four checkpoints with distinct deliverables and distinct stop conditions (1A.1 "No scenes/miracles"; 1A.2 "No environment simulation/miracles"; 1A.3 "No miracle command"; 1A.4 "Stop if Mobile renderer budget fails"). This mirrors — and the package elsewhere implicitly invokes — the proven Phase 0B discipline of narrow, independently-reviewed sub-checkpoints (ADR-032: "Phase 0B is implemented as sequential 0B.1/0B.2/0B.3 verified checkpoints... Limits AI blast radius and prevents horizontal partial-system sprawl"; Phase 0B risk R-26 mitigation: "Three scoped prompts, hard non-goals, independent audits, stop at checkpoints"). Document 76, however, is a single locked prompt that asks Codex to deliver schema/migration, the presentation read-model layer, the full camera/touch/selection/inspection/time UI shell, *and* the renderer capability spike — four architecturally distinct concerns — in one candidate, with one review cycle.

This matters specifically because the renderer spike (1A.4) is repeatedly described elsewhere in the package as a **decision gate**, not just a milestone: Doc 71 §2 says "The spike is a decision gate before art scope expands," and Doc 74's own table says "Stop if Mobile renderer budget fails." A decision gate that can invalidate downstream art/UI assumptions should not sit inside the same unreviewed candidate as the schema migration and UI work it is meant to gate. Bundling also produces a single large blast radius (new files across `domain/spatial/`, `simulation/spatial/`, `persistence/`, `presentation/*`, `ui/`, `app/gameplay/`) for one AI coding pass and one review pass, which is exactly the failure mode ADR-032/R-26 were written to prevent.

*Corrective action:* Split Document 76 into four narrower Codex prompts matching Document 74's own table (1A.1 spatial/schema/migration only → chief-developer + Claude review → 1A.2 presentation/read-model/WorldRoot/pooling only → review → 1A.3 controls/UI only → review → 1A.4 renderer spike only → review/decision gate), each with the specific stop condition already listed in Document 74 §2. Only 1A.1 needs to be finalized and authorized now; 1A.2–1A.4 prompts should be authored after their predecessor checkpoint is accepted, consistent with Document 60 §5's own stated policy ("Documents for later implementation checkpoints are intentionally not generated yet; each will be authored only after its predecessor checkpoint is accepted") — a policy Document 76 does not currently honor for its own internal sub-steps.

### Low

**L.1 — Document 63's proposed repository boundary diverges from Document 02's accepted layout without flagging or reconciling the variance.**
*References: Doc 02 §9 ("Initial Repository Layout":* *`app/{bootstrap,config}/`**,* *`presentation/{world,entities,ui,vfx}/`**), Doc 63 §6 ("Proposed Repository Boundary": top-level* *`ui/`**, new* *`app/gameplay/`**,* *`presentation/{read_models,world,entities,vfx}/`* *with* *`ui/`* *not under* *`presentation/`**).*

Document 02 (ACCEPTED/FROZEN) places `ui/` as a subdirectory of `presentation/`. Document 63 proposes `ui/` as a top-level sibling of `presentation/`, and introduces `app/gameplay/`, which Document 02's `app/` did not list. This is a plausible and probably reasonable evolution (the actual Code Baseline 0.2 tree, which is headless, has no presentation/UI code yet to contradict), but Document 63 does not acknowledge it is varying from Document 02's frozen illustrative layout, and Document 60's own governing rule is that the Phase 1 package "may add narrower contracts but may not silently contradict higher authority." A directory-boundary change is a low-stakes example of exactly the kind of silent variance that rule exists to catch.

*Corrective action:* Add one sentence to Document 63 §6 noting it revises Document 02 §9's illustrative layout (which predates any presentation code) and reconciling `ui/` placement, so the 1A.2/1A.3 implementer has a single authoritative layout rather than two overlapping proposals.

**L.2 — Spatial integer-centimeter fields are not explicitly bound to the project's established strict-int validation discipline.**
*References: Doc 63 §3 (Coordinate Contract), Doc 22 / ADR-022 (fixed-point BPS contract), and* *`core/numeric/fixed_point.gd`**'s existing* *`is int`**-strict (non-bool-coercible) validation pattern, which this same audit relationship has already had to rely on twice — once during the Phase 0B.3 audit's B3-L-01 finding, and generally as a known Godot Variant-equality hazard (a bare* *`bool`* *can silently satisfy loose numeric comparisons).*

Document 63 correctly specifies signed integer centimeters and forbids persisted floats, but does not state that spatial fields (`x_cm`, `z_cm`, `width_cm`, `radius_cm`, etc.) must be validated with the same strict `is int` discipline already established for BPS values, rather than Godot's default loose Variant equality/type coercion. Given this exact class of defect has already surfaced once in this project's own history, it is worth stating explicitly rather than leaving to implicit convention carried over by an implementer who may not have that history in view.

*Corrective action:* Add a line to Document 63 §3 (or the forthcoming ADR-035) requiring the same strict-int validation helper/pattern used for BPS fields to apply to all persisted spatial integer fields.

**L.3 — Sacred-focus emergence thresholds are fully provisional with no worked example.**
*References: Doc 68 §3–4 ("exact thresholds are provisional config"), Doc 75 Audit Question 4, Doc 73 §4 ("Crude sacred focus, if produced, arises through accepted autonomous rule").*

This is appropriate to leave untuned at the design-baseline stage (implementation-level tuning correctly belongs to 1D), but no fixture/example scenario is described even at a conceptual level, and Document 73's final acceptance criteria already assumes an "accepted autonomous rule" will exist to test against. Not a blocker to freezing this design package.

*Corrective action:* Track as a required 1D deliverable (not a pre-freeze blocker): a documented example condition set (participant count, recognition/devotion levels, transmission state) that deterministically produces the sacred focus in a test fixture, before 1D's own checkpoint acceptance.

**L.4 — Document 76 does not carry forward the exact regression-count floor established by prior checkpoints.**
*References: Doc 76 "Required work" item 9 ("regression preservation" — no number given), Code Baseline 0.2 freeze record / README ("37 groups / 2,848 checks / 0 failures").*

Every prior checkpoint in this project's history (0B.1 through 0B.3.2) has stated an exact numeric regression floor rather than a qualitative "preserve existing tests" instruction, and Document 52's own delta-verification prompt for 0B.3.2 used exactly this kind of explicit threshold ("greater than 2,794"). Document 76's corresponding instruction is qualitative only.

*Corrective action:* Add "the existing 2,848-check normal/clean-export baseline remains fully green" as an explicit numeric floor in the (now-to-be-split, per M.1) 1A.1 prompt, consistent with the project's established rigor.

## Disposition of Document 75's audit questions

1. **Is integer-centimeter continuous presence justified versus a discrete-only site model?** Yes. Witness-distance radii (Doc 67) and targeted miracle footprints (Doc 66) both need real distance/radius math; a discrete-site-only model would have to reinvent an ad hoc inter-site distance metric to support the same features, in a less general and less deterministic form than continuous integer coordinates already idiomatic to this codebase (ADR-020 stable ordering, ADR-022 integer-only precedent).
2. **Does 1A contain too much schema/spatial work for one checkpoint, or is the 1A.1/1A.2 split sufficient?** The split is necessary and should be *four*-way (1A.1–1A.4), not two-way — see **M.1**. Document 74 already defines the correct split; Document 76 must be revised to match it before authorization.
3. **Does the claim-event design preserve actual/observation/interpretation separation?** Yes. Doc 67 §4's `human.claim_shared` is itself an *actual* event whose payload is derived from the speaker's own encoded memory/interpretation (not the hidden original facts), and the listener forms an independent observation/interpretation of the *claim event*. This correctly applies the existing ADR-009 chain recursively to social transmission rather than adding a shortcut.
4. **Is the sacred-focus rule generic enough to avoid a one-off scripted system while remaining narrow?** Yes in structure (reuses `WorldObjectRecord`, explicit non-goals exclude doctrine/temple economy/conversion), but see **L.3** — thresholds and a worked example remain to be specified before 1D.
5. **Does the autosave-discovery design close P0A-DEFER-001 without creating a second metadata authority?** Yes. ADR-044/Doc 70 §4 explicitly require the catalog be reconstructible by scanning signed slots ("Catalog metadata may optimize discovery but cannot be the sole authority"), directly matching the deferred item's own suggested resolution path and avoiding a second, potentially-divergent source of truth.
6. **Are any proposed ADRs actually contradictions requiring a superseding ADR?** No. All fourteen proposed ADRs (034–047) are additive decisions in domains ADR-001–033 did not already decide (spatial authority, environment grid, candidate-generation contract, etc.), or explicit restatements of already-binding forward gates without falsely claiming to resolve them (ADR-047 correctly restates rather than closes the historical-save-compatibility gate). None supersedes or conflicts with an existing accepted ADR.

## Missing tests/evidence

None expected or required at this stage — this is a design-only package and Document 60 correctly states no code is authorized. The only gaps are the design-level omissions already captured as L.3 (sacred-focus example) and L.4 (explicit regression-count floor for the eventual 1A.1 prompt).

## Exact pre-freeze corrective action list

1. Split Document 76 into four checkpoint-scoped Codex prompts (1A.1–1A.4) matching Document 74 §2's table and stop conditions; author only the 1A.1 prompt now, per Document 60 §5's own stated sequencing policy. (Resolves M.1.)
2. Add one sentence to Document 63 §6 acknowledging and reconciling its repository-boundary variance from Document 02 §9. (Resolves L.1.)
3. Add an explicit strict-int validation requirement for spatial integer fields to Document 63 §3 or ADR-035. (Resolves L.2.)
4. Track (not block on) a documented sacred-focus trigger example as a required 1D deliverable. (Resolves L.3.)
5. Add the explicit "2,848 checks remain green" regression floor to the revised 1A.1 prompt. (Resolves L.4.)

No other document requires substantive revision.

## Areas reviewed and found acceptable — do not rewrite

- Charter, scope, non-goals and subphase dependencies (Doc 61) against the MGDD and the original frozen First Miracle Vertical Slice Specification (Architecture Baseline Doc 11) — population range, required powers, silence-branch requirement, and fear/dependence deferral (ADR-021) all match exactly, including Doc 11 §12's specific "numeric validity without production requirement" nuance.
- Spatial/coordinate contract, movement boundary and schema-evolution design (Doc 63) against ADR-004, ADR-018, ADR-020, ADR-022, ADR-023, and Document 03's pre-existing placeholder `location` field.
- Environment/crop contract (Doc 64) against the MGDD's "rain is not simply +10 food" principle and the non-goal boundary (no hydrology/economy/ecology).
- Camera/touch/selection/time-control contract (Doc 65) against ADR-005's fixed-tick determinism rule — explicitly guards against hidden frame-delta simulation.
- Divine interaction/miracle command contract (Doc 66) against ADR-004/007/009/018's command-boundary and actual/observation separation, and against ADR-030/R-30's GodState-binding guidance.
- Witnessing/candidate-generation/claim contract (Doc 67) against ADR-027, ADR-028 and Code Baseline 0.2's forward gate #3 — this document is the correct, faithful closure of that named gate.
- Recognition/devotion/sacred-focus individual-belief model (Doc 68) against ADR-030, R-30 and the MGDD §13.2/13.4/646 principle of no single alignment meter.
- Persistence/autosave-discovery design and P0A-DEFER-001 closure (Doc 70) against `REFERENCE_Phase0A_Deferred_Items.md` and both freeze records — description of the deferred item matches verbatim.
- Mobile performance/asset budgets (Doc 71) against Architecture Baseline Document 08 — every numeric target (frame budgets, tick mean/p99, save-size warning/hard limits, reference hardware) matches exactly, correctly carried forward rather than silently altered.
- UX/WHY/information-boundary contract (Doc 72) against ADR-009's non-omniscience principle.
- Seven-gate verification plan (Doc 73), change-control/ADR-trigger list (Doc 74 — aside from M.1), and the ADR/risk addendum (Doc 75) — internally coherent, no contradiction with prior accepted ADRs.
- Package provenance and manifest integrity — fully verified.