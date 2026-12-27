# Echoes of Divinity — Claude Phase 1A.2 LEAN Independent Code Audit

Use this prompt when the full 485 MB candidate ZIP / 184 MB Git bundle cannot be uploaded.

## Review mode

This is a **lean content/architecture audit** of the exact source snapshot previously verified by the chief-developer against the canonical Git candidate.

Canonical candidate metadata:

- candidate commit: `cfe760f574e8c5b134a0f12bdf5c654d9c4f30e6`
- accepted parent: `5cd85bdf57811fcfbc2e78ba9dbecd495ac8ae18`
- canonical full candidate ZIP SHA-256: `74cadd08111d7d51d0b8844bdfd96b4861a8319c79af9a7da95fb53ac05505bc`
- canonical full-history bundle SHA-256: `743afdd5166723c6bd4f272b5d95023c7a8276dd35965db90f7b069bdaefb6a9`

The chief-developer independently verified the full archival ZIP/bundle lineage, tracked-file identity, accepted tags and embedded-bundle identity before constructing this lean transport.

**Do not claim you independently re-derived full Git-object provenance in lean mode.** Instead, independently verify the lean package manifest and audit the actual source/evidence supplied here.

## First verify the lean transport

1. Run/check `MANIFEST_SHA256.txt` against every included file.
2. Read `LEAN_PROVENANCE.md` and identify exactly what was omitted.
3. Confirm the current Phase 1A.2 source/evidence needed for the audit is present.
4. Inspect `current_source/docs/baselines/phase1a2/changed-files.txt` and `source-diff.patch` where present, and compare changed production/test files directly.

If the lean transport is internally inconsistent or missing source necessary to audit a claimed behavior, state that explicitly and stop that portion of the audit rather than guessing.

## Governing sources

Use the supplied governing documents and current source. Authority order remains:

1. Master Game Design Document / frozen Architecture Baseline material present in the source snapshot.
2. Frozen Phase 1 Design Baseline 0.1.
3. Accepted Phase 1A.1 contract.
4. Phase 1A.2 Documents 85–87.

## Required independent checks

### 1. Scope

Confirm Phase 1A.2 contains no unauthorized schema/migration/domain authority changes, camera controls/input, selection/inspection/WHY UI, time controls, renderer capability decision work, environment/crop simulation, miracles/DivineState, movement/pathfinding/action execution, Resume/autosave UI or formula/cadence changes.

### 2. Read-model detachment

Trace `WorldViewBuilder` and `WorldViewState` and determine whether:

- one completed authoritative snapshot is projected;
- no live authoritative/store/session/ledger references are retained;
- nested data is detached;
- consumer mutation cannot alter source/live state;
- only required presentation data is whitelisted;
- hidden objective event facts, unrestricted ledger contents and belief internals do not leak.

### 3. Stable projection

Verify stable ordering of sites/entities and faithful projection of EntityId, x/z, site and display state from schema-3 authority. Check the 40-villager fixture.

### 4. Presentation authority separation

Trace `WorldRoot` and presentation proxies. Confirm transforms cannot write authoritative state back, centimeter-to-meter conversion occurs only at the presentation boundary, and presentation creates no authoritative event/RNG/decision/persistence side effect.

### 5. Pool correctness

Independently inspect preallocation, EntityId mapping, release/reuse, capacity handling, kind changes, malformed input and exhaustion. Look for aliasing, silent drops, or a within-capacity request that can still fail unexpectedly. Confirm no per-villager simulation callbacks.

### 6. Atomic presentation refresh

Determine whether a reachable failed `WorldRoot.apply_view()` can leave a misleading partially-updated display. Distinguish presentation consistency from authoritative atomicity.

### 7. Read-model trust boundary

Adjudicate whether `WorldViewBuilder` correctly trusts a completed validated authoritative snapshot rather than duplicating the persistence/schema validator. Raise a defect only if a normal production path can provide an invalid/partially-mutated state or the governing contract requires duplicate validation.

### 8. Production scene and render evidence

Inspect production `WorldRoot`, island shell, proxy scenes, fixed camera/light, render-capture script, PNG and render logs. Confirm the capture comes through actual production code and demonstrates 40 villagers / 3 objects with authority unchanged.

### 9. Experience gate

Judge only the Phase 1A.2 bar: basic visual legibility and a coherent production presentation shell. Do not require final art quality or interactivity.

### 10. Regression evidence

Read the complete supplied normal and clean-export logs.

Expected:

- accepted floor: **43 groups / 3,290 checks / 0 failures**;
- Phase 1A.2: **46 groups / 3,623 checks / 0 failures**.

Confirm prior assertions were not weakened in the supplied source and additive tests exercise production read-model/WorldRoot/pool code.

### 11. Forward governance

Confirm no opportunistic changes to the historical schema-2 dependency item, future EnvironmentCell density bound, zero-current-BeliefRecord divine subject reservation, P0A-DEFER-001 or historical formula compatibility gates.

## Report requirements

Separate:

- Critical
- High
- Medium
- Low/polish

Then provide:

- disposition of read-model trust boundary;
- disposition of atomic presentation refresh;
- disposition of Experience gate;
- missing tests/evidence;
- scope compliance;
- seven-gate disposition;
- exact pre-acceptance action list.

Use one verdict:

- **READY TO ACCEPT CHECKPOINT**
- **READY WITH CHANGES**
- **NOT READY**

If no blocking finding exists, explicitly state that Phase 1A.2 may be accepted and Phase 1A.3 may then be authored by the chief-developer thread.

Also explicitly state this audit was performed in **lean mode** and that full Git-object provenance was verified by the chief-developer rather than independently re-derived by Claude from a full bundle.
