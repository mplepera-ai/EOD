# Echoes of Divinity — Claude Independent Code Audit Prompt, Phase 1A.2

Perform an independent, adversarial audit of the Phase 1A.2 candidate.

Do not treat the delivery receipt, implementation report, evidence files, or chief-developer review as established facts. Recompute provenance, inspect the actual source, compare the candidate to its accepted parent, and reason from the governing architecture.

## Candidate

- Candidate commit: `cfe760f574e8c5b134a0f12bdf5c654d9c4f30e6`
- Accepted parent: `5cd85bdf57811fcfbc2e78ba9dbecd495ac8ae18`
- Expected branch: `feature/phase1a2-presentation`
- ZIP SHA-256 expected: `74cadd08111d7d51d0b8844bdfd96b4861a8319c79af9a7da95fb53ac05505bc`
- Bundle SHA-256 expected: `743afdd5166723c6bd4f272b5d95023c7a8276dd35965db90f7b069bdaefb6a9`

## Governing authority

Use, in order:

1. Echoes of Divinity Master Game Design Document.
2. Architecture Baseline 0.1.
3. Phase 0B Design Baseline 0.1.
4. Code Baseline 0.2 and accepted Phase 1A.1 checkpoint.
5. Phase 1 Design Baseline 0.1 FROZEN.
6. Phase 1A.1 Acceptance / Phase 1A.2 Authorization Record (Document 85).
7. Phase 1A.2 Presentation / Read-Model Implementation Specification (Document 86).
8. Codex Phase 1A.2 Prompt (Document 87).

No later checkpoint is authorized.

## Required independent checks

### 1. Provenance and integrity

Independently verify:

- ZIP and bundle hashes;
- exact HEAD and parent;
- accepted ancestry/tags;
- clean working tree;
- ZIP tracked files against Git objects;
- embedded bundle identity;
- candidate changed-file scope.

### 2. Scope confinement

Confirm the delta contains no unauthorized:

- schema/migration/domain authority change;
- camera control/input;
- selection/inspection/WHY UI;
- time control;
- renderer capability/thermal decision work;
- environment/crop simulation;
- miracle/DivineState work;
- witness/rumor/candidate-generation work;
- movement/pathfinding/action execution;
- Resume/autosave UI;
- formula/cadence tuning.

A fixed non-interactive camera/light is authorized only for rendering.

### 3. Read-model detachment

Trace `WorldViewBuilder` and `WorldViewState`.

Determine whether:

- input is one completed authoritative snapshot rather than live mutable stores;
- no authoritative/store/session/ledger references are retained;
- nested data is detached;
- consumer mutation cannot affect source/live state;
- the read model whitelists only required presentation data;
- hidden objective event facts, unrestricted ledger contents, belief internals or unrelated private villager data cannot leak into presentation.

### 4. Stable ordering and deterministic projection

Verify stable ordering of sites/entities independent of source ordering.

Confirm that the 40-villager fixture produces exactly one visible villager record per authoritative villager presence and that x/z/site/state faithfully derive from schema-3 spatial authority.

### 5. Presentation authority

Trace `WorldRoot` and proxy application.

Confirm:

- scene transforms cannot write authoritative state back;
- centimeter-to-meter conversion occurs only at presentation boundary;
- reapplying a view is authority-idempotent;
- cosmetic drift is overwritten by authoritative refresh;
- presentation does not create events, RNG draws, simulation decisions or persistence changes.

### 6. Pool correctness

Independently evaluate:

- preallocation;
- stable EntityId mapping;
- release and reuse;
- kind changes;
- capacity handling;
- malformed input;
- pool exhaustion;
- whether failed refreshes preserve prior display;
- absence of per-villager `_process`/`_physics_process` simulation.

Look for a path where a request within declared capacity still fails to obtain a proxy or aliases two EntityIds to one proxy.

### 7. Atomic presentation refresh

Adjudicate **P1A2-QA-02** from the chief review.

`WorldViewState` is internal/trusted presentation data, but determine whether any malformed or edge-case view accepted far enough into `WorldRoot.apply_view()` can partially change the display and then return failure.

Distinguish:
- authoritative atomicity (must always hold);
- presentation-refresh consistency (checkpoint quality concern).

Raise only an actual reachable issue, not a hypothetical API-hardening preference.

### 8. Read-model trust boundary

Adjudicate **P1A2-QA-01**.

`WorldViewBuilder.build()` assumes a completed validated snapshot and is not a duplicate persistence/schema validator.

Determine whether that is correct under the frozen architecture. Treat it as a defect only if a normal authorized production path can supply a partially-mutated or invalid authoritative state, or if the contract explicitly requires presentation to independently validate the full schema.

### 9. Scene/render evidence

Inspect:

- production `WorldRoot`;
- island shell;
- villager/object scenes;
- fixed camera/light;
- render-capture script;
- the supplied PNG;
- normal and clean render logs.

Verify that the screenshot is generated from actual production code, not a duplicate renderer.

Confirm Mobile renderer use and that the capture demonstrates 40 villagers, three objects, and unchanged authority.

### 10. Experience gate

Adjudicate **P1A2-QA-03**.

The required bar is **basic visual legibility / coherent production presentation shell**, not final art quality and not interactive usability.

State whether the capture passes that checkpoint-specific bar and why.

### 11. Regression evidence

Independently read both full test logs.

Expected minimum:
- prior floor: **43 groups / 3,290 checks / 0 failures**;
- candidate: **46 groups / 3,623 checks / 0 failures**.

Verify that prior tests/assertions were preserved and additive Phase 1A.2 tests use actual production read-model/WorldRoot/pool code.

If Godot is unavailable in your environment, disclose that and assess the logs/source rather than implying independent runtime execution.

### 12. Forward governance

Confirm the candidate does not opportunistically alter:

- historical schema-2 validator dependency governance;
- future EnvironmentCell density limits;
- zero-current-BeliefRecord divine subject reservation;
- P0A-DEFER-001;
- historical formula compatibility gates.

## Areas the chief review currently considers acceptable unless your independent trace finds contrary evidence

- parent/lineage/package integrity;
- detached WorldViewState;
- hidden-fact whitelist;
- stable sort by IDs;
- pool capacity/reuse/exhaustion behavior;
- no reverse domain/simulation -> presentation dependency;
- no input/frame-driven presentation simulation;
- authority non-mutation;
- fixed camera/light scope;
- placeholder visual shell meeting the narrow 1A.2 visual-legibility bar.

Do not rewrite accepted areas merely for preference.

## Required report format

1. Executive verdict.
2. Provenance/integrity.
3. Critical findings.
4. High findings.
5. Medium findings.
6. Low/polish findings.
7. Disposition of P1A2-QA-01 / QA-02 / QA-03.
8. Missing tests/evidence.
9. Scope compliance.
10. Seven-gate disposition.
11. Exact pre-acceptance action list.
12. Areas reviewed and found acceptable — do not rewrite.

Use one final verdict:

- **READY TO ACCEPT CHECKPOINT**
- **READY WITH CHANGES**
- **NOT READY**

If no blocking finding exists, explicitly state that Phase 1A.2 may be accepted and Phase 1A.3 may then be authored by the chief-developer thread.
