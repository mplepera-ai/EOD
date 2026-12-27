# Echoes of Divinity — Claude Phase 0B Architecture Audit

**Scope:** Independent PRE-CODE architecture/design audit of the Phase 0B Design Review Package (Documents 00, 21–32, 37) against the Master Game Design Document, frozen Architecture Baseline 0.1, and accepted Code Baseline 0.1 (`cf65261bf8f359dd2b70881f1074e1dc19f9c3b6`). No code written or modified. No First Miracle or later-system design performed.

**Verified package identity:** All 27 entries in `MANIFEST_SHA256.txt` independently re-verified (`sha256sum -c`) — 27/27 pass. `REFERENCE_Architecture_Baseline_0.1_FROZEN.zip`, `REFERENCE_Code_Baseline_0.1_FROZEN.zip`, and the MGDD reference each independently hash-match the values Document 00 itself declares. `REFERENCE_Phase0A_Deferred_Items.md` is byte-identical to `PHASE0A_DEFERRED_ITEMS.md` inside the accepted Code Baseline 0.1 candidate. The referenced starting commit `cf65261bf8f3...` matches `accepted-commit.txt`/`BASELINE_ID.txt` in the Code Baseline 0.1 freeze record exactly (same commit independently verified as HEAD in the prior Phase 0A.1 delta audit).

---

## A. Executive verdict

**READY WITH CHANGES**

This is an unusually disciplined design package: every document cross-references the same governing baseline identity, every new ADR number (022–032) is free of collision with the frozen ADR-001–021 log, every non-goal list is repeated consistently across documents, and the persistence/migration design directly and correctly builds on the exact mechanism verified in the Phase 0A.1 delta audit rather than re-deriving it. No Critical or 0B.1-blocking High finding was identified. One Medium finding — a utility-scoring formula that has silently narrowed from the frozen multiplicative pipeline without a bridging ADR — should be resolved before Phase 0B.2 (not 0B.1) implementation begins. A small number of Low/polish items are recommended for consistency but do not block any checkpoint.

---

## B. Critical findings

None.

---

## C. High findings

None.

---

## D. Medium findings

### D.1 — Utility scoring formula narrows the frozen ADR-019/Document 07 multiplicative pipeline without a bridging ADR

**Document/section:** `25_Utility_AI_Intent_and_DecisionTrace.md` §3/§5, versus frozen `07_AI_Architecture.docx` §2/§11.
**Blocks:** Phase 0B.2 (where utility scoring is implemented). Does not block 0B.1, which implements no scoring.

**Failure mode:** The frozen Document 07 defines the individual utility pipeline as:

```
score(action) = base_desire * need_modifier * trait_modifier * memory/belief_modifier
              * cultural/social_modifier * skill/confidence_modifier
              * environmental/opportunity_modifier * feasibility
              + bounded context adjustments

```

seven independently clamped multiplicative terms plus feasibility. Phase 0B's Document 25 implements:

```
score = base_desire
score = apply_bps_modifier(score, trait_modifier_bps)
score = apply_bps_modifier(score, context_modifier_bps)   # fixed at 10,000 = no-op in 0B
score += bounded_adjustment
score = clamp(score, 0, 10000)

```

Two changes are silent rather than declared: (1) need pressure is folded directly into `base_desire` (`base_desire = hunger_bps / 100`, etc.) rather than being represented as a separate `need_modifier` term; (2) `memory/belief_modifier`, `cultural/social_modifier`, `skill/confidence_modifier`, and `environmental/opportunity_modifier` are omitted entirely rather than pinned at a neutral placeholder value the way `context_modifier_bps` is explicitly pinned at 10,000. Both choices are defensible — Phase 0B has no belief-driven, cultural, skill, or environmental subsystems yet — but the design package presents Document 25's formula as compliant with the frozen pipeline (it inherits the BPS bound `[2,500, 20,000]` exactly from Document 07's `[0.25, 2.0]`) without ever stating that it is a *scoped subset* of that pipeline, or confirming that the `apply_bps_modifier` chain is meant to remain open for later phases to append the omitted terms without a pipeline redesign. Without that explicit statement, a future implementer or auditor has no documented basis for distinguishing "Phase 0B correctly implements a narrower slice of ADR-019" from "Phase 0B quietly drifted from ADR-019," which is exactly the kind of AI-architecture-drift risk R-05 in Document 37 is meant to catch.

**Minimum correction:** Add a short ADR (new ADR-033, or an explicit amendment note under ADR-019 in Document 37) stating: which frozen terms Phase 0B.2 implements (`trait_modifier`), which it folds into `base_desire` (`need_modifier`), which it pins at a neutral no-op placeholder (`context_modifier_bps = 10,000`), and which it defers entirely (`memory/belief_modifier`, `cultural/social_modifier`, `skill/confidence_modifier`, `environmental/opportunity_modifier`) pending the subsystems those terms depend on. State explicitly that the `apply_bps_modifier` chain must remain structurally extensible so later phases add modifiers by appending calls, not by redesigning the scorer.

---

## E. Low/polish findings

### E.1 — RNG stream name diverges from the frozen document without acknowledgment

Document 22 §4 reserves `human.utility_tiebreak` for the deterministic tie-break draw. Frozen Document 07 §11 names the equivalent mechanism's stream `ai.utility_tiebreak`. Functionally harmless — any uniquely named, documented, tested stream is equally deterministic, and Document 22 does satisfy its own "new stream names require documentation and test coverage" rule — but the package never states that this is an intentional rename/specialization (e.g., reserving `ai.*` for a future AI-god tier and `human.*` for the individual-villager tier) rather than an oversight. Recommend a one-line note in Document 22 or the ADR addendum making the intentional split explicit.

### E.2 — Shared persistence-integrity dependency direction stated only in the executable prompt, not the governing design document

Document 28 §3 ("Integrity Ownership") and ADR-031 both describe a shared checksum/signing helper used by `SaveService` and the migration path, but neither states the module's dependency direction. The concern is real: `SaveService` already `preload()`s `MigrationRegistry`, so if the shared helper were implemented as a method inside `save_service.gd` (the obvious naive move, since that is where `_valid_integrity` lives today) and `MigrationRegistry` called it directly, that would create a circular preload (`save_service.gd → migration_registry.gd → save_service.gd`), which Godot cannot resolve. Document 33 (the Codex 0B.1 prompt) does correctly resolve this — "dependency direction must remain persistence save/migration → integrity → canonical codec with no cycle" — but that constraint lives only in the implementation prompt, not in the design document (28) or ADR (031) that is supposed to be the controlling source. Recommend mirroring Document 33's dependency-direction sentence into Document 28 §3 and ADR-031 so the design documents are self-sufficient without relying on the prompt to carry a load-bearing architectural constraint.

### E.3 — Life-stage band upper bound is open-ended by design, worth stating explicitly

Document 24 §5 defines `elder 60+` with no upper bound and derives life stage from `birth_tick`, which may be arbitrarily negative ("birth before simulation epoch"). This is not a defect — age is a derived label, not a validated/clamped field, and Phase 0B implements no age-specific rules — but a one-line note confirming there is intentionally no upper age clamp would preempt a future implementer from "fixing" what looks like a missing bound.

---

## F. Cross-document contradictions

**F.1** — See D.1: Document 25's utility formula is a narrower shape than frozen Document 07 §2/§11's seven-term pipeline. This is judged a **legitimate refinement, not a violation** — Phase 0B has none of the four omitted subsystems yet, and the two terms it does implement (trait, context/feasibility) preserve the frozen BPS bounds exactly. A superseding/bridging ADR (per D.1's minimum correction) is sufficient; no redesign is required.

**F.2** — See E.1: `human.utility_tiebreak` vs. frozen `ai.utility_tiebreak`. Judged a **naming specialization**, not a conflict, pending the one-line acknowledgment recommended in E.1.

No other contradiction between the Phase 0B package and the frozen Architecture Baseline 0.1, the Code Baseline 0.1 freeze record, or the Master Game Design Document was found. In particular: the seven-trait profile (Document 23) is a documented, deliberate subset of the nine-term MGDD personality list (curious/cautious/aggressive/compassionate/ambitious/skeptical/social/traditional/bold), not a contradiction of it; the six belief dimensions (recognition/devotion/trust/fear/reverence/dependence) match the MGDD's explicit "no Good/Evil scalar" framing (MGDD §13.2) exactly; ADR-021's fear/dependence deferral policy is honored precisely (Document 26 §7); and ADR-017's LOD-continuity requirement is explicitly protected rather than assumed away (Document 23 §10).

---

## G. Missing tests/verification

Document 31 already specifies a strong test matrix. The following are not present and should be added:

1. **Formula-shape regression test for D.1** — once the bridging ADR is written, a test that the omitted modifier terms (memory/belief, cultural/social, skill/confidence, environmental/opportunity) are absent/no-op in 0B.2's actual scorer, so a future accidental addition of one of them is caught as an intentional-scope-change event rather than silently passing.
2. **Cross-checkpoint commit-lineage test** — Document 32 requires 0B.2 to start from the accepted 0B.1 checkpoint commit and 0B.3 from the accepted 0B.2 checkpoint, but Document 31's test matrix does not list a mechanical check (equivalent to the `git rev-parse HEAD` verification used for Phase 0A.1) confirming each checkpoint's starting commit actually matches the immediately preceding accepted checkpoint before that checkpoint's own tests are trusted.
3. **Negative test for the integrity-helper dependency direction (E.2)** — once Document 28/ADR-031 state the required direction explicitly, a structural test (or documented manual check) confirming `migration_registry.gd` does not preload `save_service.gd` would close the loop opened by E.2 mechanically rather than by convention alone.

---

## H. Phase 0B.1 Codex prompt critique

Document 33 is well-scoped and directly resolves the E.2 ambiguity in-line ("dependency direction must remain persistence save/migration → integrity → canonical codec with no cycle"), which the governing design documents (28, 37) do not state as clearly — see E.2's recommendation to backport that sentence. The prompt's required-tests list matches Document 31's Phase 0B.1 test-group list field for field. Prohibited-scope list is exhaustive and consistent with Document 32's global prohibitions. Stop condition is unambiguous ("Do not begin Phase 0B.2. Do not claim accepted checkpoint or Code Baseline 0.2"). No changes required before this prompt may be dispatched, once the package as a whole is reconciled per this audit (D.1/E.1–E.3 do not touch 0B.1's actual scope).

---

## I. Phase 0B.2/0B.3 future-prompt critique

Both Document 34 (0B.2) and Document 35 (0B.3) correctly carry an unfilled `<ACCEPTED_0B1_COMMIT>` / `<ACCEPTED_0B2_COMMIT>` placeholder and an explicit "DO NOT RUN" guard tied to independent acceptance of the preceding checkpoint, satisfying Document 32 §3's branching rule. Document 34's required-implementation list is the first place the D.1 formula-narrowing finding becomes executable — recommend resolving D.1's bridging ADR before Document 34 is authorized, so the prompt can cite the ADR directly rather than silently implementing Document 25's formula as currently written. Document 35's scope (perception/memory/interpretation/belief) correctly excludes wiring belief into utility scoring, consistent with Document 25 not yet including a `memory/belief_modifier` term — the two documents are mutually consistent about what is deferred, which reinforces that D.1 is a documentation gap rather than a functional one. Both prompts' prohibited-scope lists correctly re-state the no-Resume-redesign, no-First-Miracle, no-new-dependency constraints.

---

## J. Proposed ADR/risk-addendum disposition

| ID Disposition                                     |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     |
| -------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ADR-022 (fixed-point BPS)                          | **Sound as written.** Bounds and rounding rules verified consistent with Document 22 and non-overflowing at stated ranges.                                                                                                                                                                                                                                                                                                                                                                                          |
| ADR-023 (schema 2 / human stores)                  | **Sound as written.** Matches Document 23 exactly; identity-registry model independently confirmed against the actual `world_state.gd` code (untyped `issue_identity()`/`_identities` registry), so the "typed subset of identities" design is buildable without new allocator mechanics.                                                                                                                                                                                                                           |
| ADR-024 (sorted persisted arrays)                  | **Sound as written.**                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| ADR-025 (household as sole social unit)            | **Sound as written.**                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| ADR-026 (intent selection without execution)       | **Sound as written**, but see D.1 — recommend the bridging note be attached here or at a new ADR-033 rather than silently assumed.                                                                                                                                                                                                                                                                                                                                                                                  |
| ADR-027 (explicit observer candidates)             | **Sound as written.**                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| ADR-028 (generic interpretation candidates)        | **Sound as written.**                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| ADR-029 (event ledger vs. MemoryRecord separation) | **Sound as written.**                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| ADR-030 (reserved belief-subject identity)         | **Sound as written and independently verified buildable** against the actual identity-allocation code.                                                                                                                                                                                                                                                                                                                                                                                                              |
| ADR-031 (shared persistence integrity helper)      | **Accept, with E.2's correction** — the dependency-direction constraint currently stated only in Document 33 should be copied into this ADR's own text.                                                                                                                                                                                                                                                                                                                                                             |
| ADR-032 (sequential 0B.1/0B.2/0B.3 checkpoints)    | **Sound as written**, matches Document 32 exactly.                                                                                                                                                                                                                                                                                                                                                                                                                                                                  |
| R-19–R-30 (new/carried risks)                      | All are concretely mitigated by specific, checkable design commitments elsewhere in the package (see body of this report for individual cross-checks); none require a different mitigation than proposed. R-25 (ActionContext becoming a fake economy) and R-24 (premature theology hard-coding) are two of the package's stronger risk write-ups — both are backed by explicit structural constraints (read-only ActionContext; generic externally-supplied interpretation candidates) rather than just a promise. |

---

## K. Exact pre-code edit list

1. Add a bridging ADR (new ADR-033, or an explicit amendment to ADR-019 in Document 37) documenting which frozen Document 07 multiplicative terms Phase 0B.2's utility formula implements, folds, pins as a no-op, or defers (D.1). **Must be resolved before Document 34 (0B.2 prompt) is authorized; does not block Document 33 (0B.1 prompt).**
2. Add a one-line note in Document 22 (or the ADR addendum) acknowledging that `human.utility_tiebreak` intentionally specializes/renames the frozen `ai.utility_tiebreak` stream (E.1). **Non-blocking; cosmetic.**
3. Copy Document 33's "dependency direction must remain persistence save/migration → integrity → canonical codec with no cycle" sentence into Document 28 §3 and ADR-031 so the design documents, not just the implementation prompt, carry this constraint (E.2). **Non-blocking; recommended before Document 33 is dispatched for traceability, but the prompt as currently written is already correct and safe to execute without it.**
4. Add the three verification items in Section G to the Document 31 test matrix at the appropriate checkpoints.

If items 1–4 are not completed, Phase 0B.1 (Document 33) may still be dispatched as-is — none of the findings above touch its scope. Item 1 must close before Phase 0B.2 (Document 34) is authorized.

---

## L. Areas reviewed and found acceptable — do not rewrite

- **Phase 0B.1 migration design** (Document 28, cross-checked line-by-line against the actual, previously-audited `persistence/save_service.gd` in the accepted Code Baseline 0.1): correctly reuses the exact verify-before-migrate / migrate-a-copy / validate-the-candidate pattern fixed in Phase 0A.1; explicitly prohibits reclassifying or dropping schema-1 identities; requires a dedicated old-shape validator rather than reusing the current-schema exact-field validator on a schema-1 source (avoiding the precise bug class Phase 0A.1 fixed); requires tamper-before-migration and stale-candidate-after-migration regression tests matching the pattern already proven to work in the Phase 0A.1 delta verification.
- **Non-omniscience boundary** (Document 26): the perceivable-fact-key allowlist, the explicit statement that interpretation evidence may only come from `observation_quality_bps` and already-perceived facts, and the requirement that hidden facts never appear in observation/memory/interpretation/belief chain — all concretely specified, not aspirational.
- **ActionContext design** (Document 25 §2, R-25): explicitly read-only, feasibility/target-only, no world mutation; a real structural safeguard against becoming a duplicate fake economy, not just a stated intention.
- **Event-ledger growth discipline** (Documents 27, 30, R-22): threshold-only need events, material-change-only decision events, explicit save-size hard limits (independently confirmed the 10 MB stress-fixture limit matches the actual `MAX_BYTES = 10000000` constant in the accepted code), and an explicit stop-for-review rule rather than silent budget-raising or pruning.
- **P0A-DEFER-001 handling**: consistently and repeatedly stated as open/unmodified across Documents 21, 28, 32, and 37; no document anywhere claims or implies a playable Resume capability.
- **Checkpoint sequencing and blast-radius control** (Document 32; Documents 34/35's unfilled commit placeholders): correctly prevents any AI agent from self-authorizing progression between sub-slices.
- **ADR numbering and cross-document identity consistency**: no collision with frozen ADR-001–021; every document's baseline-identity footer references the same verified commit/hashes; the package's own internal manifest is fully self-consistent (27/27 confirmed).
- **Seven-gate disposition table** (Document 31 §5): correctly marks Experience as N/A rather than waived-and-ignored, and requires Meaning/Explainability evidence from real production data/events rather than authored narrative.