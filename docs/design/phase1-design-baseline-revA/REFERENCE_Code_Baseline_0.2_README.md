# Echoes of Divinity — Code Baseline 0.2

**Status:** ACCEPTED / FROZEN  
**Phase closed:** Phase 0B — Human Simulation Foundation  
**Accepted commit:** `5084386c9e1e5c02bc7295e2c8778926c26b8e78`  
**Accepted tags:** `checkpoint-phase0b3-accepted`, `code-baseline-0.2`

## What this baseline contains

Code Baseline 0.2 extends Code Baseline 0.1 with the accepted Phase 0B human simulation foundation:

- Phase 0B.1: fixed-point human domain, schema 2, settlements, households, villagers, memories, migration.
- Phase 0B.2: deterministic needs/life-stage maintenance, ActionContext, bounded utility intent selection, DecisionTrace/WHY.
- Phase 0B.3: observer-safe perception, generic interpretation, memories, independent belief dimensions, causal WHY chains.
- Phase 0B.3.1/0B.3.2: corrected three-state belief-anchor semantics for existing no-op belief updates.

No First Miracle, miracles, religion, rumor propagation, culture, presentation, action execution, economy, movement, AI gods, or playable Resume implementation is accepted in this baseline.

## Restore the frozen source

The source archive is `Echoes_of_Divinity_Code_Baseline_0.2_Source.zip`.

For full Git history and accepted tags:

```powershell
git clone -b fix/phase0b3-2-unanchored-belief-noop .\Echoes_of_Divinity_Code_Baseline_0.2_FROZEN.bundle EchoesOfDivinity
cd EchoesOfDivinity
git rev-parse HEAD
git rev-parse code-baseline-0.2^{}
git rev-parse checkpoint-phase0b3-accepted^{}
```

All three commands resolving the baseline/checkpoint should identify:

`5084386c9e1e5c02bc7295e2c8778926c26b8e78`

## Accepted verification state

Both supplied Godot 4.7.2 headless runs pass:

- **37 groups**
- **2,848 checks**
- **0 failures**
- no warnings/errors

Standard and stress material digests match between normal and clean-export runs.

## Forward gates that remain binding

1. `P0A-DEFER-001` remains open and blocks acceptance of a playable Resume/autosave flow until cold-start autosave discovery is solved.
2. An explicit historical-save-compatibility ADR is required before changing accepted utility/meaning scoring formulas, action catalog, tie-break semantics, confidence scaling, cadence or planned-end semantics.
3. Before First Miracle introduces real interpretation candidate generation, candidate presence and fields must be derived only from observer-safe perceived/public context, never hidden objective facts.

Phase 1 planning is unblocked by this freeze, but Phase 1 code is **not** authorized by this package.
