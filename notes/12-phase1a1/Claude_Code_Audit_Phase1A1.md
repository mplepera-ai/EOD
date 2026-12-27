# Echoes of Divinity — Claude Independent Code Audit, Phase 1A.1

## Executive Verdict

**READY WITH CHANGES**

The Phase 1A.1 candidate (`a45eba9434c894a0a1cba152de89b326fc3d4d43`) correctly implements the authorized headless spatial/schema foundation, stays within Document 76's scope, preserves the full Code Baseline 0.2 regression floor, and is backed by genuinely adversarial (not self-confirming) test coverage. One Medium finding — an incomplete cross-domain identity-collision check that leaves a previously-accepted risk mitigation (R-30) unfulfilled — must be corrected before checkpoint acceptance. No Critical or High defect was found.

## Provenance and package integrity — independently verified

- ZIP SHA-256 recomputed: `3ca9e642088aa2562195ce1ad7d20a9bd124dee03ff66e714a5f0f789a6d5aeb` — matches receipt and chief review.
- Bundle SHA-256 recomputed: `0972f0f7f30bff563438a87c7c2a47645813b4c3c0890a3325ad5d4ce8c2409d` — matches.
- Cloned bundle, checked out `feature/phase1a1-spatial-schema`: `HEAD` = `a45eba9434c894a0a1cba152de89b326fc3d4d43`, `HEAD^` = `5084386c9e1e5c02bc7295e2c8778926c26b8e78` (Code Baseline 0.2) exactly. `git log` shows a clean linear history back through every prior accepted checkpoint. Working tree clean.
- All five prior tags (`code-baseline-0.1`, `checkpoint-phase0b1/2/3-accepted`, `code-baseline-0.2`) resolve to their correct historical commits — independently re-verified, not just re-printed from the receipt.
- Recomputed SHA-256 for every file the candidate's own `integrity-and-lineage.txt` labels "PROTECTED BYTE-IDENTICAL" (`utility_selector.gd`, `action_context.gd`, `human_config.gd`, `human_maintenance.gd`, `human_meaning.gd`, `meaning_rules.gd`, `meaning_validation.gd`, `fixed_point.gd`, `canonical_json.gd`, `PHASE0A_DEFERRED_ITEMS.md`) — every hash matches exactly. All M.1-protected utility/meaning/cadence code and P0A-DEFER-001 are genuinely untouched.
- `git diff HEAD^ HEAD --stat`: exactly 28 changed paths — 15 are new evidence files under `docs/baselines/phase1a1/`, and production/test changes are confined to `domain/spatial/` (2 new files), `simulation/spatial/` (1 new file), `domain/world/world_state.gd` (+5 lines, store wiring), `app/bootstrap/world_session.gd` (+57 lines, registration/query API), `persistence/migrations/migration_registry.gd`, `persistence/snapshots/schema2_envelope.gd` (new) and `validation.gd`, plus `tests/`. No presentation, UI, environment, AI, or formula file appears anywhere in the diff.

## Scope compliance — VERIFIED, no violation

No scenes, `WorldRoot`, read models, visual proxies, camera/touch/UI, renderer work, environment/crop simulation, miracles, action execution, pathfinding, Resume work, or formula/cadence tuning appears in the diff — confirmed by direct `git diff` inspection, not by trusting the receipt's own claim. `tests/dependency_violation()` (in the candidate's own new test file) additionally enforces this at the module level with negative controls, and I independently confirmed `domain/spatial/` and `simulation/spatial/` contain no `preload()` of any `presentation/`, `app/`, `persistence/`, or `events/` path.

## Findings

### Medium

**M.1 — `SpatialSchema.validate()`'s identity-collision check omits belief-subject EntityIds, leaving the accepted R-30 risk mitigation unfulfilled.**

This independently confirms chief review's **P1A1-QA-01**. I traced the code directly: `domain/spatial/spatial_schema.gd::validate()` builds its `typed` incompatibility set only from `settlements`, `households`, `villagers`, and `memories` (lines 53–58 of the file) before checking that a persisted island/site/object ID is not already "typed." It never inspects `world.villagers[*].beliefs[*].subject_id`. Phase 0B's own governing contract (ADR-030, Document 23) defines a belief `subject_id` as a **reserved** global EntityId that is deliberately *not* one of those typed record kinds — precisely so it can later be bound to a player/rival GodState — and the Phase 0B ADR addendum's own risk **R-30** already named this exact hazard ("Subject ID later collides semantically or cannot be upgraded") with an explicit accepted mitigation: "Require global identity resolution." The current implementation does not perform that resolution against belief subjects, so a restored/loaded schema-3 snapshot could validly assign an island, site, or world-object ID to an EntityId a villager's `BeliefRecord` currently uses as its subject — something the accepted risk mitigation already committed to preventing.

*Is this reachable in practice?* Not through normal production registration: I read `app/bootstrap/world_session.gd::_register_spatial()` and confirmed every island/site/object registration always allocates a **fresh** ID from the monotonic `entity_next` counter and appends it to `identities` before validating — normal gameplay flow cannot reissue an ID already claimed by a belief subject. The gap is specifically in strict **snapshot validation** (`restore_candidate()` / save-load), whose entire purpose — established consistently since Code Baseline 0.1 — is to reject any malformed or inconsistent persisted state regardless of how it arose (hand-edited file, future migration bug, or a bug elsewhere). I also checked the candidate's own 34-mode adversarial `test_validation()` sweep (`tests/phase1a1.gd`) — it correctly tests a spatial ID aliasing an existing *villager* ID (`"human_alias"` mode) but has no equivalent case for aliasing an existing *belief-subject* ID, consistent with the gap being real rather than merely theoretical.

*Corrective action:* In `SpatialSchema.validate()`, add every EntityId currently appearing as some villager's `beliefs[*].subject_id` to the `typed`/incompatibility set before checking island/site/object IDs against it. This closes the discoverable case. The narrower residual limitation chief review also raised — a reserved subject EntityId with *zero* current BeliefRecords is not yet identifiable as "reserved" until a DivineState registry exists — cannot be fully closed at 1A.1 without inventing scope Document 76 doesn't authorize (a reserved-ID registry belongs to Document 66/68's future DivineState work). That residual should be explicitly tracked forward to whichever 1B/1D checkpoint introduces the player-god EntityId binding, consistent with R-30's own mitigation text ("First Miracle must explicitly bind player GodState to stable subject ID via reviewed extension").

### Low

**L.1 — `schema2_snapshot.gd` is a byte-identical *file* copy of the historical validator but not a structurally independent one (P1A1-QA-02, confirmed as described — forward risk only, not a current defect).**

I confirmed via direct diff that `persistence/snapshots/schema2_snapshot.gd` is byte-for-byte identical to Code Baseline 0.2's `persistence/snapshots/validation.gd`. However it `preload()`s the **live** `ai/humans/utility_selector.gd`, `persistence/snapshots/meaning_validation.gd`, and `domain/humans/human_schema.gd` rather than frozen/independent copies of their logic. Today this is not a defect — none of those three files changed in this delta (independently confirmed by hash above), so `schema2_snapshot.gd`'s behavior is currently exactly what it needs to be. But ADR-047's existing compatibility gate is scoped specifically to *formula* changes (WEIGHTS, ACTIONS, `Rules.score()`, `Rules.belief_change()`, tie-break, confidence scaling, cadence) — it does not block an unrelated non-formula change to those same files (e.g., a schema-shape or ID-ordering fix) from silently altering what "historical schema-2" data this validator accepts, since nothing currently pins those three dependencies for `schema2_snapshot.gd`'s purposes specifically.

*Recommended action (non-blocking for this checkpoint):* before Phase 1B, either (a) extend the governance rule so any behavior change — not only a formula change — to `human_schema.gd`, `utility_selector.gd`, or `meaning_validation.gd` requires an explicit check that `schema2_snapshot.gd`'s golden-fixture migration test still passes unchanged, or (b) make `schema2_snapshot.gd` fully self-contained (inlined copies of only the logic it needs) so it cannot be affected by unrelated future edits to the live modules at all. I did not treat this as blocking because it is not a present failure and the retained hash-locked golden fixture (`tests/fixtures/schema2_golden.json`, independently confirmed present and hash-matching) already provides a regression tripwire that would catch most accidental breakage.

**L.2 — Persisted grid-density bounds (P1A1-QA-03) are generous but not currently exploitable; no action needed at 1A.1.**

Confirmed: `MAX_CM = 1,000,000` (10 km) bounds `width_cm`/`depth_cm`/`cell_size_cm` independently, so a schema-3 island could validly declare a 10 km × 10 km footprint with 1 cm cells. However, I confirmed `cell_size_cm` is not consumed by any grid/environment logic anywhere in this candidate — `EnvironmentCell` is correctly absent, exactly as Document 76 requires ("`EnvironmentCell` is not authorized in 1A.1"). This field is inert data today; it becomes a real constraint only once Phase 1B chooses an actual cell representation (dense array vs. sparse), and that checkpoint is the right place to impose a tighter, representation-informed bound — imposing one now would be speculative. I recommend Document 76's Phase 1B prompt (when authored) explicitly requires a cell-count/dimension sanity bound as part of introducing `EnvironmentCell`, but nothing needs to change in this checkpoint.

## Disposition of P1A1-QA-01/02/03

- **QA-01 — CONFIRMED, Medium, blocking.** See M.1. The minimum correction is exactly as specified above.
- **QA-02 — CONFIRMED as described, Low, non-blocking.** A real forward-compatibility gap, not a current defect; tracked as L.1.
- **QA-03 — Low/forward-design note, non-blocking, no action required at 1A.1.** See L.2.

## Tests and evidence

- Both candidate logs (normal, clean-export) independently counted: the untouched **37 groups / 2,848 checks / 0 failures** baseline floor is emitted first (labeled `BASELINE_FLOOR`), followed by six additive groups totaling 419 more checks, for **43 groups / 3,267 checks / 0 failures** — matching the receipt exactly. The two separately-supplied *untouched*-baseline logs (`baseline-normal-test-output.txt`, `baseline-clean-test-output.txt`) independently confirm 37/2,848/0 on their own, and their `B3_STRESS` digest (`505f282ab18e0...`) matches the digest I independently verified in Code Baseline 0.2's own freeze record during the prior Phase 0B.3.2 audit — a solid cross-session integrity tie rather than a fabricated figure.
- The six new groups (`P1A1 Spatial registration and isolation`, `Deterministic spatial queries`, `Adversarial spatial validation`, `Real schema2 migration`, `Spatial save and continuation`, `Spatial dependency boundaries`) were read in full (`tests/phase1a1.gd`, 270 lines). They are genuinely adversarial: 34 distinct malformed-snapshot modes (duplicate/dangling/aliased IDs, reversed order, out-of-bounds coordinates, negative radius, odd/indivisible grid extents, malformed tag arrays, wrong store types), strict `is int` coercion testing across every numeric field (bool/float/string/null/oversized-int), an extreme-coordinate overflow test confirming `distance_squared` stays within int64 bounds at the maximum allowed extent, and a real hash-locked schema-2 golden fixture (`tests/fixtures/schema2_golden.json`, hash independently verified to match both the test's `GOLDEN_HASH` constant and the printed log value) driving nine adversarial migration-rejection modes. This is not self-confirming test construction. The one gap is the M.1-related missing belief-subject-alias test case, consistent with that finding being real.
- Standard/stress spatial fixtures (40/100 villagers) produce matching digests between normal and clean-export runs and stay within the retained 2 MB/5 MB (standard) and 5 MB/10 MB (stress) save-size budgets — independently confirmed from the logs.
- `tests/phase0b1.gd` and `tests/run.gd` were modified only to update hard-coded schema-version literals (2→3, "unsupported"=3→4) required by the real version bump, and the golden-migration expectation gained an additional explicit assertion (`expected.snapshot.world.spatial = {...}`) rather than losing one. No existing assertion was weakened or removed.

## Dependency boundaries

Independently re-checked: `domain/spatial/` has zero `preload()` references to `presentation/`, `app/`, `persistence/`, or `events/`; `simulation/spatial/` depends only on `domain/spatial/`, consistent with the established module-boundary rule (Document 02 §3). `migration_registry.gd` depends on `schema2_envelope.gd`, `spatial_schema.gd`, and `Integrity` only — no dependency on `world_session.gd` or `save_service.gd`, avoiding the app/persistence circularity the original architecture spec prohibits. All spatial code is `RefCounted`-only with no Node/`_process`/`_physics_process` — confirmed by the candidate's own boundary scan and independently spot-checked by reading the three new files in full.

## Seven-gate disposition

| Gate | Disposition |
|---|---|
| Logic | PASS, pending M.1 correction |
| Compatibility | PASS — real schema-2→3 migration verified against a hash-locked golden fixture; schema-1 sources still chain 1→2→3 |
| Endurance | PASS for authorized scope — 40/100-villager fixtures deterministic through 30-day continuation, within retained save-size budgets |
| Meaning/semantic validity | PASS pending M.1 — the identity-resolution gap is exactly a semantic-validity gap in the accepted reserved-subject contract |
| Experience | N/A — this checkpoint is intentionally headless |
| Scope | PASS — independently confirmed, no unauthorized system entered |
| Explainability | N/A/unaffected — no WHY-relevant code touched |

## Areas independently reviewed and found acceptable — do not rewrite

- Schema-3 record contracts (`ISLAND`/`SITE`/`PRESENCE`/`OBJECT` field sets), strict-int validation, key/tag ordering rules, and bounds checking in `spatial_schema.gd`.
- Atomic registration and rollback behavior in `_register_spatial()` — traced the detached-candidate/commit pattern and confirmed a failed registration cannot leak allocator state or partially-applied records.
- Deterministic, RNG-free, clock-free spatial queries (`spatial_queries.gd`) with correct stable sort ordering.
- Real schema-2→3 migration path, source-integrity-before-transform ordering, re-signing through the shared `Integrity` helper, and non-mutation of the source candidate.
- `WorldState`/`SpatialStore` snapshot/restore wiring and detached-copy isolation (`read()` and `snapshot()` both confirmed to return duplicated, not aliased, data).
- Test evidence construction, regression-floor preservation, and dependency-boundary enforcement.
- Package/lineage/tag/protected-file integrity — fully independently re-verified, not merely re-printed from the receipt.

## Exact pre-acceptance corrective action list

1. Extend `SpatialSchema.validate()`'s identity-collision check to include every EntityId currently used as a `beliefs[*].subject_id` across `world.villagers`, rejecting any island/site/object record that reuses one. (Resolves M.1 / closes QA-01.)

No other change is required before this checkpoint may be accepted.
