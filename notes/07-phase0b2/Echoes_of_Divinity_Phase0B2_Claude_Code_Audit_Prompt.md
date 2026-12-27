# Echoes of Divinity — Claude Independent Code Audit Prompt, Phase 0B.2

Perform an **independent code audit** of the supplied `Echoes_of_Divinity_Phase0B2_Candidate.zip` and `Echoes_of_Divinity_Phase0B2_Candidate.bundle`.

This is a checkpoint audit, not an implementation task. **Do not modify code. Do not begin Phase 0B.3.**

## Governing identity

- Candidate commit expected: `16e3a38e8c6fc0ae968e0434229c09a1627b08a9`
- Accepted Phase 0B.1 parent expected: `32a79aca6ef52293c770f057f06fb8e7dc7407a0`
- Code Baseline 0.1 ancestor: `cf65261bf8f359dd2b70881f1074e1dc19f9c3b6`
- Governing implementation prompt: frozen Phase 0B Design Baseline 0.1, Document 34, Phase 0B.2 Needs & Intent only.

Independently verify Git ancestry, tags, candidate ZIP/bundle identity, architecture/dispatch integrity, changed-file scope and report/test-evidence accuracy. If Godot 4.7.2 is unavailable, state that and perform source/log inspection rather than pretending to execute it.

## Required audit areas

### 1. Scope compliance

Confirm no unauthorized implementation of:

- action execution or need satisfaction from selected intents;
- inventory/resources/economy;
- movement/pathfinding;
- jobs/skills;
- social relationship effects;
- perception/memory interpretation/belief processing;
- gods/miracles;
- presentation/First Miracle;
- Resume redesign;
- threads/native extensions/runtime LLM/network services.

Confirm the Phase 0B.1 accepted behavior/tests were not weakened except where the authorized tick-12 behavior legitimately superseded the former pre-AI condition.

### 2. Cadence / transactional determinism

Audit:

- exact 12-tick scheduling from arbitrary starting tick;
- multi-boundary jumps;
- sorted villager processing;
- rollback on failures/overflow;
- RNG/event/order equality across equivalent advance partitions;
- save/load continuation with external ActionContext re-supply;
- zero-villager behavior.

### 3. Needs / health / life stage

Confirm Document 24 semantics exactly:

- urgency direction;
- provisional drift constants;
- saturation;
- safety non-drift;
- health urgency mirror;
- derived/non-persisted life stage;
- no mortality/injury/healing/action effects.

### 4. ActionContext boundary

Confirm it is exact-shape, detached, non-authoritative, feasibility/target-only, does not hide economy/spatial/social models, and is cleared/re-supplied under the documented restore contract.

### 5. Utility selector / ADR-033

Audit the full actual score path rather than only tests:

- stable action ordering;
- feasibility-first exclusion;
- base desire;
- centered trait contribution arithmetic and bounds;
- neutral context modifier;
- ordered extensible modifier chain;
- continuation/hysteresis;
- score clamping;
- exact tie handling and `human.utility_tiebreak`;
- absence of deferred memory/belief, culture/social, skill/confidence and environment/opportunity scoring terms;
- no action execution.

### 6. DecisionTrace and persistence

Confirm persisted production traces are real selector output and strict validation rejects corrupted candidate score/modifier/selection/tie/input data without partial restore.

**Independently adjudicate this chief-developer concern (QA-01):**

`Selector.valid_trace()` reconstructs historical traces using the **current** `score_candidate()` code, including current `WEIGHTS`, `ACTIONS` and continuation formula. Document 25 explicitly calls these weights provisional and permits later reviewed retuning. Determine whether this creates a checkpoint-blocking save-compatibility defect: future ordinary tuning could make valid historical schema-2 decision events fail validation. Decide whether the current checkpoint needs a historical-rule/version contract or self-consistency-based trace validation, or whether the existing architecture already supplies a sufficient explicit compatibility policy. Do not assume the chief finding is correct; trace the code and governing docs yourself.

Also consider the hard-coded 12-tick planned-end validation as a narrower instance of the same historical/current-rule coupling.

### 7. WHY and material reevaluation

Audit `why_current_intent()` and event suppression against Documents 25, 27 and 30.

**Independently adjudicate chief concern QA-02:**

When a fresh reevaluation under materially changed needs/context/scores chooses the same action/target, `Maintenance.decide()` preserves the old decision event. Determine whether this makes current-intent WHY materially stale (for example, old trace says alternatives infeasible when a later reevaluation found them feasible but still did not change the winner), or whether the governing contract intentionally defines WHY as the origin decision only. Pay attention to Document 30's wording that same-intent event suppression applies when there is no material score-context change that must be preserved.

If this is a defect, state the minimum correction without designing a broad telemetry system.

### 8. Event causality / growth

Confirm threshold/decision emission is material-only and growth remains bounded. Review causal-parent semantics, including whether attaching all latest need-threshold events to a decision creates materially misleading `causes` edges. Classify proportionately.

### 9. Snapshot validation consistency

Audit cross-consistency among:

- current_intent;
- backing human.decision event;
- DecisionTrace facts;
- event actors/targets/tick;
- state_deltas;
- prior intent references;
- current typed-entity references.

Call out any corruption shape that is accepted despite contradicting authoritative state/history.

### 10. Test quality and report accuracy

Verify that tests genuinely exercise the claimed properties and do not merely duplicate implementation logic. Confirm:

- original regression preservation;
- formula-shape regression;
- concrete arithmetic cases;
- tie/hysteresis/save-load continuation;
- material-event suppression;
- 40-villager deterministic fixture;
- 100-villager growth tripwire;
- structural/dependency scans;
- report/log counts and changed-file claims.

## Desired output

Use this structure:

A. Executive verdict — one of:
- **READY TO ACCEPT CHECKPOINT**
- **READY WITH CHANGES**
- **NOT READY**

B. Critical findings  
C. High findings  
D. Medium findings  
E. Low/polish findings  
F. Chief QA-01 / QA-02 disposition  
G. Missing tests / verification  
H. Scope compliance  
I. Report/evidence accuracy  
J. Exact pre-acceptance action list  
K. Areas reviewed and found acceptable — do not rewrite

Do not recommend Phase 0B.3 implementation unless the candidate is truly ready for checkpoint acceptance. Do not expand into First Miracle design.
