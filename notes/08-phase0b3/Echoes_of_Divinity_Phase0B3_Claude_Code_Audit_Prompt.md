# Echoes of Divinity — Claude Independent Code Audit Prompt, Phase 0B.3

## Role and authority

Perform an independent adversarial **code audit** of the Phase 0B.3 candidate. Do not modify code. Do not design or implement First Miracle. Do not merely repeat the chief-developer review or supplied report.

Governing authority, in order:
1. Frozen Architecture Baseline 0.1.
2. Master Game Design Document.
3. Frozen Phase 0B Design Baseline 0.1, especially Documents 23, 26, 27, 28, 30 and 31.
4. Phase 0B.2 acceptance/governance record and protected M.1 tuning condition.
5. Authorized Document 35 Phase 0B.3 prompt.
6. Accepted Phase 0B.2 source commit `16e3a38e8c6fc0ae968e0434229c09a1627b08a9`.

Candidate expected HEAD: `a0e1df4afa851f163303dc6a465a48a3a43558ec`.

## Required provenance verification

Independently verify, rather than trusting the report:

- Candidate ZIP and bundle SHA-256 against the delivery receipt.
- Bundle HEAD and exact parent.
- Accepted Phase 0B.2, 0B.1, and Code Baseline 0.1 ancestry/tags.
- Extracted ZIP tracked source versus Git tree byte-for-byte.
- `docs/architecture/` unchanged and architecture manifest 26/26.
- Embedded Phase 0B.3 dispatch integrity 29/29 and correct starting commit.
- Prior accepted test files and M.1-protected utility/cadence files unchanged.
- Supplied normal/clean logs and group/assertion totals.

If Godot 4.7.2 is unavailable, state that and use direct source/log inspection. Do not imply independent execution if none occurred.

## Primary audit areas

### A. Actual → observation non-omniscience

Trace production and persistence code end to end. Verify:

- observer IDs are explicit, sorted, unique, typed villagers;
- perception inputs are validated before mutation/RNG;
- zero/rounded-zero quality has no authoritative side effects;
- only allowed source fact keys enter `perceived_facts`;
- hidden source facts cannot enter observations, interpretation evidence, memories, belief effects, or WHY as villager knowledge;
- nested data is deep-copied/detached;
- source objective facts remain separate from observer knowledge.

### B. Interpretation scoring and deterministic RNG

Verify generic/non-theological candidate scoring, fixed-point math, stable candidate ordering, tie behavior, named RNG isolation, save/load continuation, and no accidental hidden/global RNG coupling.

Check whether persisted historical interpretation validation is safe if meaning formulas change later.

### C. Memory and belief semantics

Verify persistent memory identity/owner reciprocity, perceived-fact-only memory encoding, exact defaults, subject-resolution rules, six independent belief dimensions, confidence scaling/clamping, repeated updates, multiple subjects, and legacy storage compatibility.

**Explicitly adjudicate chief QA B3-QA-01:** production currently emits `human.belief_updated` for every nonzero subject even when `new_values == old_values` (e.g. zero confidence/effects or saturated clamps), and replaces `last_update_event_id`. Compare this to Document 27's “Subject belief vector changes” event condition and “WHY belief changed” contract. Decide whether this is:
- correct by design,
- a documentation ambiguity, or
- a current defect that must be fixed before Phase 0B acceptance.

If it is a defect, specify the minimum correct behavior and tests, including the distinction (if any) between first creation of an all-zero BeliefRecord and a no-op update to an existing record.

### D. Structured WHY and causal integrity

Verify exact parent/owner/reference semantics for:

`actual → observation → interpretation → memory_created → belief_updated`.

Confirm WHY cannot expose objective hidden facts as villager knowledge, cannot cross owner boundaries, uses bounded traversal, and accurately identifies material causal evidence.

Check whether no-op belief updates, if accepted, affect the truthfulness of current belief WHY.

### E. Strict persistence validation

Audit `meaning_validation.gd`, `human_schema.gd`, and integration through `validation.gd` for:

- partial-chain acceptance;
- duplicate/missing controlled stages;
- dangling/mismatched actors/subjects/parents;
- candidate/tie reconstruction weaknesses;
- memory/event cross-consistency;
- belief old/delta/new chain consistency;
- current-record-to-latest-event consistency;
- type-coercion holes;
- malformed checksum-valid saves that could install successfully;
- legacy records accidentally rejected.

**Explicitly adjudicate B3-L-01:** `same_data()` exists for type-strict comparisons, yet some nested semantic comparisons still use ordinary Variant `==`/`!=`. Verify actual Godot equality behavior and determine whether this is exploitable. Do not guess; if runtime behavior cannot be tested, reason from Godot semantics/source where available and state confidence.

### F. Candidate-catalog knowledge boundary

**Explicitly adjudicate B3-QA-03.** Although evidence weights can only use observation-safe values, the caller supplies candidate presence, base support, attribution subject, belief effects and valence. Determine whether a caller could indirectly encode hidden source knowledge by varying the candidate catalog from objective hidden facts.

Decide whether the frozen design intentionally trusts the candidate supplier as an observer-safe boundary, or whether a formal contract/interface must be added before First Miracle candidate generation. Do not implement First Miracle; identify only the minimum governance/architecture requirement if needed.

### G. Historical save compatibility

**Explicitly adjudicate B3-QA-02.** Historical interpretation events are re-scored with current `Rules.score()`, and belief updates are re-derived with current `Rules.belief_change()`. Determine whether this repeats Phase 0B.2 M.1's live-rule compatibility hazard.

If non-blocking today, state the exact forward condition that must exist before any future change to interpretation scoring, confidence semantics, belief-update math, tie semantics, or meaning dimensions is authorized. If a current fix is required before Code Baseline 0.2, explain why.

### H. Atomicity, determinism, growth and scope

Verify detached transaction publication, allocator/EventId/RNG rollback on late failure, deterministic observer/event ordering, O(observer*candidate) behavior, save/event budgets, no unauthorized pruning, and no regression of prior tests.

Confirm no action execution, movement, economy, miracles, GodState, theology rules, rumor/transmission, collective belief, culture/religion, science/knowledge system, memory decay/compaction, presentation, Resume redesign, runtime LLM/network dependency, or unrelated refactor.

## Evidence/test quality review

Read the actual new tests, not only logs. Determine whether they genuinely exercise claims or merely mirror implementation. Identify any important missing regression tests, especially for semantic persistence corruption and the QA issues above.

## Required output

Return sections:

1. **Executive verdict** — exactly one of:
   - `READY TO ACCEPT PHASE 0B / FREEZE CODE BASELINE 0.2`
   - `READY WITH CHANGES`
   - `NOT READY`
2. Critical findings.
3. High findings.
4. Medium findings.
5. Low/polish findings.
6. Chief QA disposition for B3-QA-01, B3-QA-02, B3-QA-03 and B3-L-01.
7. Missing tests/verification.
8. Scope compliance.
9. Report/evidence accuracy.
10. Exact pre-acceptance action list.
11. Areas reviewed and found acceptable — do not rewrite.

A finding must identify the exact source path/function/behavior, concrete failure mode, severity, whether it blocks Phase 0B acceptance, and minimum correction. Distinguish current defects from future-governance conditions.

Do not recommend broad redesigns or later systems. Phase 0B is intentionally headless and narrow.
