# Echoes of Divinity — Claude Independent Code Audit, Phase 0B.2

**Candidate:** `16e3a38e8c6fc0ae968e0434229c09a1627b08a9` on `feature/phase0b2-needs-intent`
**Accepted parent / Phase 0B.1 checkpoint:** `32a79aca6ef52293c770f057f06fb8e7dc7407a0`
**Code Baseline 0.1 ancestor:** `cf65261bf8f359dd2b70881f1074e1dc19f9c3b6`
**Scope:** Independent code audit of Phase 0B.2 (Document 34, Needs & Intent) only. No code modified. Phase 0B.3 not evaluated for implementation.

All source was independently read and traced against Documents 24, 25, 27, 28 and 30 (RevA-accepted text) — this is not a restatement of the chief-developer review or `PHASE0B2_REPORT.md`.

---

## Provenance verification (independent)

- Candidate ZIP SHA-256 (`9fc1b790...`) and Git bundle SHA-256 (`f8f31adb...`) both independently recomputed — match the delivery receipt exactly.
- `git clone -b feature/phase0b2-needs-intent` → HEAD `16e3a38e...`, `HEAD^` `32a79aca...` — confirmed by direct `git rev-parse`. `git merge-base --is-ancestor` confirms both `32a79aca...` and `cf65261...` are ancestors of HEAD.
- Annotated tags `checkpoint-phase0b1-accepted` and `code-baseline-0.1` independently peeled with `git cat-file -p` — resolve to the correct commits exactly.
- ZIP extraction and the cloned Git working tree independently diffed — byte-identical (`diff -rq`, zero output).
- `git diff <Code Baseline 0.1> <candidate> -- docs/architecture` — zero lines; frozen architecture untouched.
- `docs/architecture/MANIFEST_SHA256.txt` re-run with `sha256sum -c` — **26/26 pass**.
- `docs/baselines/phase0b2/dispatch.zip` extracted and its own manifest re-run — **28/28 pass**, hash matches declared. `34_Codex_Phase0B2_Prompt.md` inside it diffed against the RevA draft: the `<ACCEPTED_0B1_COMMIT>` placeholder correctly resolved to the independently-verified accepted Phase 0B.1 commit, and the dispatched prompt adds an explicit instruction not to opportunistically touch the two accepted Low-polish files — confirmed neither `canonical_json.gd` nor `fixed_point.gd` appears in the actual changed-file diff. The dispatch's `REFERENCE_Claude_Phase0B1_Code_Audit.md` is a faithful, accurate condensation of my actual Phase 0B.1 audit (verdict, both Low findings, both QA dispositions, and the acceptance recommendation all check out against the source document).
- `tests/fixtures/schema1_golden.json` re-hashed — matches declared exactly.
- `git diff <parent> <candidate> --stat` — **25 files changed**, matching `phase0b2-changed-files.txt` exactly, name-for-name. All within the declared blast radius (needs/health/life-stage config+maintenance, ActionContext, utility selector, WorldSession session-boundary extensions, human schema/store additions, persistence validation extensions, tests/evidence/docs). The only change to an already-accepted test file is `tests/phase0b1.gd`'s single line `advance_time(12)` → `advance_time(11)`, correctly relabeled "pre-cadence time advance" — a legitimate boundary adjustment now that tick 12 has authorized behavior, not a weakening (the removed assertion's substance — no needs drift, no intent — is preserved at tick 11 and separately re-asserted at tick 12 by new Phase 0B.2 tests).
- Both `phase0b2-test-output.txt` and `phase0b2-clean-checkout-test-output.txt` read in full; independently grep-counted `^PASS`/`^FAIL` — **31/31 groups pass, 0 fail, in both files** — matching each file's own `SUMMARY` line (`groups=31 checks=2540 failures=0`) and matching each other. Standard/stress event counts (493 / 1,226) and save sizes (570,891 / 1,423,054 bytes) independently read from both logs and match the delivery receipt and report exactly.
- Full production dependency graph (`core`, `domain`, `events`, `app`, `persistence`, `simulation`, `ai`) independently reconstructed from `preload()` statements in every new/changed file: `ai/humans/action_context.gd` (leaf), `ai/humans/utility_selector.gd → core/numeric/fixed_point.gd`, `simulation/humans/human_config.gd` (leaf), `simulation/humans/human_maintenance.gd → simulation config, ai selector, ai context, core fixed_point`, `domain/humans/human_schema.gd → core fixed_point`, `domain/humans/human_store.gd → domain human_schema`, `persistence/snapshots/validation.gd → persistence schema1_snapshot, ai selector, domain human_schema`, `app/bootstrap/world_session.gd → domain world_state, events event_ledger, core fixed_point, persistence validation, simulation maintenance, ai context, simulation config, domain human_schema`. No edge points from `ai/` or `simulation/` back into `app/` or `persistence/` — **confirmed acyclic**, independent of the in-suite `test_dependencies()` result.

All provenance and scope claims in the chief-developer review and `PHASE0B2_REPORT.md` are independently confirmed accurate.

---

## A. Executive verdict

**READY TO ACCEPT CHECKPOINT**

No Critical or High finding. One Medium finding (M.1, confirming and sharpening chief's QA-01) — real, but not blocking *this* checkpoint's acceptance; it is a forward-looking save-compatibility hazard that must be closed before any future scoring/weight-tuning dispatch is authorized, not before 0B.2 itself is accepted. Chief's QA-02 is adjudicated as an intentional, correctly-implemented design choice with a documentation gap only (folded into Low findings). Several other Low/polish items noted.

---

## B. Critical findings

None.

## C. High findings

None.

## D. Medium findings

### M.1 — Historical DecisionTrace validation is coupled to live, mutable tuning constants (QA-01, confirmed and scoped)

**Independently adjudicated — real gap, not blocking 0B.2 acceptance.**

Traced directly: `ai/humans/utility_selector.gd::valid_trace()` (lines 80–123) reconstructs the expected historical candidate list by calling `score_candidate()` — the same static function used for live selection — against the module-level `ACTIONS` and `WEIGHTS` constants as they exist *right now* in the source tree. `persistence/snapshots/validation.gd::valid_decision()` invokes `Selector.valid_trace()` on every persisted `human.decision` event during both `valid_draft()` (new events) and `valid_snapshot()` (every event on load). There is no persisted rule-version identifier and no self-consistency-only validation path.

Document 25 §4 explicitly states: "These development weights are deterministic scaffolding, not final balance, and may only be retuned through an explicit later tuning change with regression evidence" — i.e., retuning is treated as an expected, anticipated future event, not a hypothetical. I read Document 28 (Persistence, Migration & Compatibility) in full looking for an existing policy that would cover this: it defines "save-shape changes require schema increment" (§ heading text) but its entire content addresses *structural* schema changes (Document 23's stores, field shapes) — it contains no statement that a scoring-constant or action-catalog retune is itself a save-compatibility/migration event. So the audit prompt's third option — "whether the existing architecture already supplies a sufficient explicit compatibility policy" — is **not satisfied**: no such policy currently exists.

The concrete failure mode: once `WEIGHTS`, `ACTIONS`, or the continuation/`+5` formula are retuned under an authorized future change, every schema-2 save containing a `human.decision` event chosen under the *old* weights will fail `valid_trace()` re-scoring on load, because `valid_snapshot()` unconditionally re-derives "expected" candidates from the current code. This would silently convert an ordinary balance-tuning change into a save-breaking migration event, despite the trace already storing the actual historical inputs/weights/contributions/scores needed to validate it by self-consistency instead.

The narrower coupling the prompt asks to consider — `HumanSchema.valid_intent()`'s hard-coded `intent.planned_end_tick != intent.start_tick + 12` (domain/humans/human_schema.gd line 171) — is confirmed as the same class of problem: a future cadence-length tuning change would similarly invalidate historical intents.

**Why this does not block 0B.2 acceptance:** every save produced and validated within this checkpoint is self-consistent — no weight has actually changed yet, so `valid_trace()`'s current-code re-derivation and the historical trace agree by construction, and all 2,540 assertions across both logs pass genuinely. The defect is entirely prospective: it activates only the first time a subsequent phase legitimately retunes `WEIGHTS`/`ACTIONS`/`CADENCE`. Requiring the fix now would mean either implementing a rule-versioning scheme with nothing yet to version, or freezing weights that Document 25 explicitly designates as provisional — both premature for this storage/selection checkpoint.

**Required before any future dispatch is authorized to change `WEIGHTS`, `ACTIONS`, the continuation formula, or the 12-tick planned-end interval:** adopt one of the three remedies the chief-developer review already lists (self-consistency-based trace validation; a persisted/versioned scoring-rule identifier; or an explicit ADR declaring any such tuning change a save-compatibility/migration event) via a proper ADR before that dispatch, not as a silent code edit. I have no basis to prefer one of the three — that is a design decision for the chief-developer/design process, not an audit finding — but the checkpoint should not proceed into a phase that touches these constants without one of them in place.

---

## E. Low/polish findings

### E.1 — Stale error-message wording in `canonical_json.gd` (chief's/prior audit's finding, confirmed unchanged)

Unchanged since the Phase 0B.1 audit — `_unpack()`'s float-rejection branch still reads "forbidden in schema 1." Confirmed via direct diff that this file is untouched in the 0B.2 changed-file set (correctly excluded, per Document 34's explicit instruction not to opportunistically clean it). No action needed beyond the prior audit's disposition.

### E.2 — Unreachable overflow guard in `fixed_point.gd` (prior audit's finding, confirmed unchanged)

Unchanged since the Phase 0B.1 audit for the same reason as E.1 — file untouched in this delta. No action needed beyond the prior audit's disposition.

### E.3 — Decision events parent every known latest threshold, not only the selected pressure's (chief's L-01, confirmed)

Traced `human_maintenance.gd::decide()` (lines 37–52): the `parents` list for a new `human.decision` event is built from `evidence.duplicate()` plus **every** value in `_latest.get(villager.id, {})` — i.e., the most recent threshold-crossing event for *each* of the five need keys known for that villager, not only the threshold(s) behind the actually-selected action's pressure. This is deterministic and bounded (at most 5 threshold parents plus explicit evidence — `_latest` holds one entry per need key per villager, so growth is flat, not unbounded), so it does not threaten Document 30's growth budget. But Document 27's ledger relation is literally named `causes`, and attaching an unrelated need's threshold event (e.g., a `safety_bps` band crossing) as a `causes`-parent of a `human.decision` that selected `eat` for hunger is broader evidence than the decision's own reasoning actually used. `PHASE0B2_REPORT.md` itself blurs this by calling the full 5-need set "relevant latest threshold IDs." This is presentation/explainability breadth, not a correctness defect — the DecisionTrace facts themselves (candidates, scores, modifiers) are exact and already carry the real reasoning; the causal-parent edges are supplementary context. No correction required for this checkpoint; a future WHY-presentation layer should treat attached threshold parents as contextual evidence, not as claims that each one directly caused the selected action.

### E.4 — Decision `state_deltas` fields are not independently cross-validated (chief's L-02, confirmed)

Traced `persistence/snapshots/validation.gd::valid_decision()`: it validates `event.facts` (via `Selector.valid_trace()`) and validates `event.targets == [facts.selected_target]`, but never reads `event.state_deltas` at all. Production code (`human_maintenance.gd::emit()`/`decide()`) writes `state_deltas = {"previous_intent": old, "action_key": trace.selected_action, "target_id": trace.selected_target}` correctly, and this is exercised by genuine production code paths in every test — but nothing in strict validation would catch a corrupted or hand-crafted `state_deltas` block that disagreed with `facts`/`current_intent`. This is a defense-in-depth validation gap, not a demonstrated production defect (no test or code path produces disagreement). No correction required; worth closing alongside any future strict-validation hardening pass.

---

## F. Chief QA-01 / QA-02 disposition

**QA-01** is confirmed and elevated to a formal Medium finding — see **M.1** above. Independently traced, not merely agreed with: the coupling is real, Document 28 does not already cover it, and the concrete failure mode (a future retune silently invalidating historical saves) is genuine. It is adjudicated **non-blocking for 0B.2 acceptance** because the checkpoint's own evidence is entirely self-consistent under current weights; it becomes a hard requirement only for whichever future dispatch is authorized to change `WEIGHTS`, `ACTIONS`, the continuation formula, or `CADENCE`.

**QA-02 — Current-intent WHY reflects the intent's acquisition, not the latest same-winner reevaluation.**

**Adjudication: This is the governing contract's intentional design, correctly implemented — not a defect. Document 27's WHY Contract text has a documentation gap that should be closed with a clarifying sentence, not a code change.**

Traced `human_maintenance.gd::decide()` (line 41–42): when a fresh `Selector.select()` run picks the same `action_key`/`target_id` as the villager's existing `current_intent`, the function returns `true` immediately without emitting a new `human.decision` event or updating `current_intent.decision_event_id` — "Keep original decision and scheduling metadata; global cadence still reevaluates" (inline comment). `WorldSession.why_current_intent()` (lines 195–200) always resolves `current_intent.decision_event_id`, so it necessarily returns the *original* acquisition trace, including its (now possibly stale) candidate scores and feasibility snapshot, even when `reevaluate_intent()` was just called explicitly and produced materially different scores or alternative-feasibility facts that still lost to the same winner. `test_context_and_semantics()` (`tests/phase0b2.gd` line 139: `check(s.reevaluate_intent(4) and s.snapshot() == unchanged, ...)`) confirms this is deliberate, tested behavior, not an oversight — an explicit reevaluation with an unchanged winner touches nothing, not even RNG.

Weighing the two source documents the chief review cites as being in tension:
- Document 25 §8 states the rule as a single unified condition: "Re-evaluating to the same action/target **without material change** does not spam the event ledger" — treating "same action/target" and "no material change" as the same test, not two independently-gated conditions.
- Document 30 §"Event/Data Growth Controls" states: "No decision event when reevaluation retains the same action/target **with no material score-context change that must be preserved**" — but this line sits under the *growth-budget* document, not the WHY-contract document (Document 27), and its purpose there is plainly to bound ledger growth, not to define WHY's evidentiary freshness guarantee.

Document 27's own WHY Contract (§4) never states that current-intent WHY must reflect the *most recent* reevaluation's scores; it only requires the query to trace `current_intent.decision_event_id` back through its actual candidate scores and parents — which the implementation does correctly for whichever decision event is referenced. Given the system has no concept of a "reaffirmation" event distinct from an "acquisition" event, and Document 25 (the actually-governing document for this checkpoint, versus Document 30's growth-budget framing) treats the suppression condition as unified, I read the current behavior as the intended contract: **WHY explains why an intent was acquired or last materially changed, not a live re-justification of a standing intent.** That is architecturally consistent and does not silently misrepresent anything to a caller — it never claims to be "live," and the stored trace is genuinely what the selector computed at acquisition time.

The one real gap is that Document 27's WHY Contract doesn't say this explicitly, which is what let the chief-developer review read genuine ambiguity into it. **Recommended minimal correction (non-blocking, documentation-only):** add one sentence to Document 27 §4 stating that current-intent WHY reflects the intent's most recent *material* acquisition/change, and that a same-winner reevaluation does not refresh it — closing the ambiguity without any code change. No broader telemetry or "retained-evaluation record" system should be built for this.

---

## G. Missing tests / verification

None found beyond what is correctly out of scope for this checkpoint:

- No test exercises the QA-01 failure mode (a weight retune breaking a historical trace) because doing so would require actually changing `WEIGHTS`/`ACTIONS` mid-checkpoint, which is exactly what Document 34 prohibits scope-wise. This is appropriately deferred to whichever future change touches those constants, gated by the M.1 recommendation above.
- The formula-shape regression (`test_formula_and_why`, lines 182–190) is genuinely exercised, not self-confirming: it computes `score_candidate("eat", v, 0)` once (`original`), then mutates `beliefs`, `memory_ids`, `body_profile` and four unrelated trait fields on the same villager dict and re-calls `score_candidate`, asserting byte-equality — this is a real proof that the deferred memory/belief/culture/skill/opportunity terms are structurally absent from scoring, not merely a claim.
- The six corrupted-DecisionTrace modes in the same test (`score`, `modifier`, `choice`, `target`, `float`, `extra`, lines 191–203) each mutate one persisted field and assert both rejection and full atomic rollback (`s.snapshot() == before`) — independently confirms area 6's "no partial restore" requirement rather than trusting the report's claim.
- `test_cadence()`'s `288 == 24×12` and the separate `7 + 281` offset-partition check (lines 74–80) are genuine equivalence tests against independently-produced parallel sessions, not a single run compared to itself.
- The dependency-graph check in `test_standard_and_growth()` (lines 309–314) reuses the same `dependency_graph()`/`cyclic()` machinery from the Phase 0B.1 suite, now walking `ai`/`simulation` too; I independently reconstructed the same graph by hand from source (see Provenance) rather than trusting this test's own result, and it agrees.

## H. Scope compliance

Confirmed by direct diff inspection, not restated from either review: all 8 new/changed production `.gd` files begin with the literal `extends RefCounted` (independently checked); no `_process`/`_physics_process` found by direct grep across every changed directory; no `Node`/`CanvasItem`/`Node3D`/`Control` inheritance introduced anywhere in `ai/`, `simulation/`, `domain/`, `persistence/`, `app/`, or `core/`. Direct keyword search of the full parent-to-candidate diff for movement/pathfinding/inventory/economy/jobs/skills/miracle/god/LLM/network/thread/Resume terms returns only README prose explicitly *disclaiming* those systems (e.g., "No inventory model, spatial search or persisted second source of world authority," "No schema-2 float codec, autosave discovery or playable Resume work is authorized"). `P0A-DEFER-001` untouched. The unchanged boundary scanner (byte-identical diff against the Phase 0B.1 version) now correctly covers the new `ai/` and `simulation/` directories. The single change to an already-accepted test (`tests/phase0b1.gd`, `advance_time(12)`→`advance_time(11)`) is the legitimate tick-12 supersession described above and in Provenance, not a weakening — no other accepted assertion in the 25/25 accepted-groups regression set was altered or removed.

## I. Report/evidence accuracy

`PHASE0B2_REPORT.md`'s claims were checked against source/history rather than accepted at face value:
- "31 groups / 2,540 assertions" and the per-group breakdown → independently grep-counted from both raw logs, matches exactly, including the individual B2 group counts (68+33+39+48+16+281=485 new checks, plus the unchanged 2,055 from Phase 0B.1 = 2,540).
- "Standard events=493... Stress events=1,226" and byte sizes → matches both logs' inline diagnostic print lines exactly.
- "Architecture manifest 26/26... dispatch manifest 28/28" → both independently re-run with `sha256sum -c`, confirmed.
- "An expanded dependency check includes the new AI/simulation modules and detects no cycles" → independently reconstructed from source (not re-executed in Godot, unavailable here) and confirmed acyclic.
- "The accepted Low stale codec wording and unreachable fixed-point guard remain unchanged" → confirmed via diff: neither file appears in the 25-file changed-file list.
- No overclaim found. The report is appropriately explicit about what it does not claim (no mobile/rendering performance claim, no long-campaign ledger-scalability claim, diagnostic-only timing).

Godot 4.7.2 was not available in this review environment; verification here is independent source/log inspection, not independent runtime re-execution — consistent with the chief review's identical limitation and the audit prompt's own fallback instruction.

## J. Exact pre-acceptance action list

**No corrective action is required before Phase 0B.2 checkpoint acceptance.**

- E.1–E.4 are optional cleanup/documentation items with no functional effect and do not block acceptance.
- M.1 (QA-01) does not block accepting this checkpoint at commit `16e3a38e8c6fc0ae968e0434229c09a1627b08a9`, but **must** be resolved — via an explicit ADR adopting one of the three remedies already identified — before any future dispatch is authorized to change `WEIGHTS`, `ACTIONS`, the continuation/`+5` formula, or the 12-tick `CADENCE`/planned-end interval. This should be treated as a condition on the *next* tuning-touching dispatch, not on Phase 0B.3 generally (which need not touch these constants).
- QA-02's recommended one-sentence clarification to Document 27 §4 is optional documentation hygiene, not a blocker.

Checkpoint acceptance and Phase 0B.3 authorization remain separate chief-developer actions, as instructed.

## K. Areas reviewed and found acceptable — do not rewrite

- **Cadence/transactional determinism** (`WorldSession.advance_time()`): detached-candidate/validate/commit pattern with no live-state mutation on failure; correct multi-boundary chronological processing; `288 == 24×12` and non-boundary-offset partition equivalence independently verified via parallel-session tests; sorted ascending-EntityId villager processing; zero-villager and zero-tick fast paths preserve Phase 0A behavior with no ledger/RNG side effects; late-transaction and near-clock-maximum rollback both independently traced and tested.
- **Needs/health/life-stage** (`human_config.gd`, `human_maintenance.gd`): exact match to Document 24 — urgency-direction semantics, provisional drift constants (hunger +220, energy +160, social +25, safety un-drifted), 2,500/5,000/7,500 band thresholds, health-urgency mirror, derived (never persisted) life stage with the exact 4/13/18/60-year boundaries and open-ended elder band, no mortality/injury/healing/action-effect code anywhere in the delta.
- **ActionContext boundary** (`action_context.gd`): exact 5-field shape validation, self/dangling-target rejection, detached input/output (duplicated on both `supply()` and `context_for()`), correctly reset to `empty()` only on external `restore_candidate()` and correctly preserved across internal transactional commits — matching Document 25 §2's external-input, non-authoritative framing precisely.
- **Utility selector / ADR-033** (`utility_selector.gd`): stable lexical action order; feasibility-first exclusion before scoring; base desire clamped correctly; centered-trait contribution arithmetic independently spot-checked against the fixed-point helper (e.g., 1,500+1,250 centered-trait BPS producing the exact `12750`/`77` values the test asserts); context modifier pinned at exactly 10,000; ordered two-term `apply_bps_modifier` chain structurally matches ADR-033's authorized subset; +5 continuation applied only when the retained action/target remains feasible and never breaches the 0–10,000 clamp; exact-tie handling draws only from the named `human.utility_tiebreak` stream after sorting; deferred memory/belief/cultural/social/skill/confidence/environmental/opportunity terms confirmed structurally absent by a genuine mutation-based regression, not by inspection alone; no action execution anywhere in the selector.
- **Event causality / growth** (Document 27/30 compliance): threshold events strictly material (band-change-only, confirmed by direct comparison in `thresholds()`); decision events strictly material (same-action/target suppression, confirmed); no per-tick or per-villager unbounded history scan (`seed_causes()` runs once per transaction); standard/stress growth figures independently confirmed within Document 30's hard budgets with no MAX_BYTES change and no pruning.
- **Snapshot cross-consistency** (`persistence/snapshots/validation.gd`, `human_schema.gd::valid_intent()`): `current_intent.action_key`/`target_id` now independently cross-checked against the backing `human.decision` event's own `facts.selected_action`/`selected_target` whenever that event's `source_system` is `human.utility`; `valid_decision()` re-derives and exactly matches the full historical DecisionTrace via `Selector.valid_trace()`; prior-intent chaining requires strictly increasing `decision_event_id`; `event.targets` cross-checked against `facts.selected_target`. (The one confirmed gap — `state_deltas` not independently cross-validated — is E.4 above, non-blocking.)
- **Provenance and package integrity**: see the Provenance section in full; every hash, lineage check, manifest, and log count was independently reproduced rather than accepted from either review.
