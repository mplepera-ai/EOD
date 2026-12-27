# Echoes of Divinity — Claude Independent Code Audit Prompt, Phase 0B.1

Perform an **independent code audit** of `Echoes_of_Divinity_Phase0B1_Candidate.zip` / its included or separately supplied Git bundle.

This is a checkpoint audit, not a design brainstorm. Do not modify code. Do not implement Phase 0B.2 or later systems.

## Governing baseline

- Accepted Code Baseline 0.1: `cf65261bf8f359dd2b70881f1074e1dc19f9c3b6`
- Candidate: `32a79aca6ef52293c770f057f06fb8e7dc7407a0`
- Branch: `feature/phase0b1-human-domain`
- Governing Phase 0B Design Baseline 0.1 is preserved inside `docs/baselines/phase0b1/dispatch.zip` and the candidate evidence.
- Phase 0B.1 is Document 33 only. Phase 0B.2 remains unauthorized.

Use the candidate source, complete Git history, `PHASE0B1_REPORT.md`, normal/clean test logs, integrity evidence, golden fixture, frozen architecture/design references, and the Chief Developer review as evidence. Independently inspect source; do not merely restate the reports.

## Required audit areas

### 1. Provenance and scope

Verify:

- candidate commit and exact parent;
- accepted `code-baseline-0.1` tag still resolves to the parent;
- frozen architecture and Phase 0B dispatch material did not drift;
- no prohibited Phase 0B.2/0B.3/gameplay/presentation work entered the candidate;
- no unrelated refactor or dependency was added.

### 2. Fixed-point numeric implementation

Audit `core/numeric/fixed_point.gd` against Document 22 / ADR-022:

- BPS scale/ranges;
- signed half-up behavior;
- division semantics;
- INT64 overflow/INT64_MIN handling;
- float rejection;
- age arithmetic;
- whether supplied tests genuinely cover the dangerous boundaries.

### 3. Human-domain schema and validation

Audit `human_schema.gd`, `human_store.gd`, `world_state.gd` and session boundaries against Documents 23/24/27:

- exact shapes;
- sorted stores;
- global EntityId continuity;
- type exclusivity;
- household/settlement/villager reciprocity;
- atomic non-empty household creation;
- pre-epoch birth support and age overflow safety;
- deep-copy/read isolation;
- optional current-intent/belief/memory extension-point validation;
- whether any malformed current-schema state can pass and violate a frozen Phase 0B.1 invariant.

### 4. Atomic registration and event causality

Trace the actual transaction path in `WorldSession` and prove or disprove:

- failed registrations cannot partially mutate authoritative state or consume visible IDs/events;
- registration event order and causal parents are deterministic;
- memory-created event lineage is valid;
- registration records/events remain coherent after save/load.

**Adjudicate Chief QA-01 explicitly:** Document 27 says registration events occur once per entity. The controlled APIs emit them once, but generic `record_event()` can potentially fabricate/duplicate registration event types and current validation does not require exactly one registration event for each typed record. Decide whether that is a Phase 0B.1 baseline defect or a permissible service-contract convention/deferred event-type semantic validation. Explain why.

### 5. Persistence and real schema-1 -> schema-2 migration

Trace the complete load/migration/save path:

- source integrity before migration;
- dedicated old-schema semantic validation;
- frozen schema-1 validator fidelity;
- deep-copy transform;
- preservation of all schema-1 state/metadata;
- empty new human stores only;
- candidate schema bump;
- re-signing through the shared integrity helper;
- current candidate exact validation;
- no stale source checksum accepted;
- schema-2 no-op behavior;
- atomic write behavior remains intact.

Verify the golden fixture is a meaningful immutable migration input and its tests are not self-confirming.

### 6. Dependency architecture

Audit persistence preloads and the structural dependency test. Required direction is:

`SaveService / MigrationRegistry -> Integrity -> Canonical JSON codec`

with no reverse dependency to SaveService/MigrationRegistry and no production preload cycle.

### 7. Regression/test quality

Determine whether the claimed 2,055 assertions meaningfully support the implementation rather than merely matching expected outputs. Confirm no accepted regression was removed/weakened under the schema-2 adaptation.

Where possible, execute Godot 4.7.2 headlessly. If unavailable, say so and distinguish source/log verification from independent runtime execution.

### 8. Deferred-extension semantics

**Adjudicate Chief QA-02 explicitly:** Phase 0B.1 stores/validates optional current intent, belief and memory records before 0B.2/0B.3 behavior exists. Confirm whether the current semantic validation is appropriately limited for the storage checkpoint or whether a missing invariant is already baseline-blocking. Do not require later behavior merely to satisfy this checkpoint.

### 9. Report/evidence accuracy

Compare `PHASE0B1_REPORT.md`, the delivery receipt, test logs, changed-file report and integrity evidence to actual source/history. Flag any overclaim.

## Known low-polish note

`canonical_json.gd` still contains the error wording `Untagged JSON numbers are forbidden in schema 1`. Treat this as wording only unless it exposes a functional compatibility error.

## Output format

Return:

### A. Executive verdict
Choose exactly one:

- **READY TO ACCEPT CHECKPOINT**
- **READY WITH CHANGES**
- **NOT READY**

### B. Critical findings
### C. High findings
### D. Medium findings
### E. Low/polish findings
### F. Chief QA-01 disposition
### G. Chief QA-02 disposition
### H. Missing tests / verification gaps
### I. Scope compliance
### J. Report/provenance accuracy
### K. Exact pre-acceptance action list

If no corrective action is required, say so explicitly. Do not recommend Phase 0B.2 implementation as part of this audit; checkpoint acceptance and authorization are separate chief-developer actions.
