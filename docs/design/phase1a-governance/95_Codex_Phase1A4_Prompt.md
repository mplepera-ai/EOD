# Echoes of Divinity — Codex Phase 1A.4 Prompt

**Status:** AUTHORIZED — execute Phase 1A.4 only  
**Canonical accepted parent identity:** declared Phase 1A.3 commit `f64033c93aca265b516ffcb820a685308c130e47`  
**Accepted source-tree manifest digest:** `9737121848dcc996066d506ab3b28bc2c67dfc15c0ac7184c7d4712f0ff395d1`  
**Transport:** LEAN v1.1  
**Engine:** Godot 4.7.2 stable  
**Renderer:** Mobile only; do not switch renderer without an ADR.

## Starting-source and provenance rule

This dispatch includes `accepted_source/`, the independently reconstructed and accepted Phase 1A.3 source tree.

- If you have the canonical Git repository and the accepted `f64033c...` object, branch from that exact commit.
- If you do not have that object, use `accepted_source/` exactly and state that the candidate was produced from the accepted source snapshot.
- If canonical Git is available, return a **small delta-only Git bundle** containing the Phase 1A.4 candidate/new objects and declaring the accepted parent prerequisite. Do not return a full-history bundle.
- Always return `source.patch` plus the complete lean `candidate_source/` so source review does not depend on Git transport.
- Never embed `.git`, prior candidate ZIPs, frozen baseline ZIPs or nested dispatch archives.

Read Documents 93 and 94 before coding.

## Goal

Implement the final Phase 1A renderer capability/performance **decision gate**, not new gameplay.

Use the accepted production gameplay shell as the base, add a separate representative visual benchmark load, collect reproducible performance evidence, and determine whether the Godot Mobile renderer architecture can proceed to Phase 1B.

## Required implementation

1. **Separate renderer-spike layer/scene**
   - Add a bounded presentation/performance scene or overlay that uses the accepted WorldRoot/gameplay shell.
   - It must be removable/isolated and must not create authoritative state.
   - It may instantiate representative low-poly settlement props, crop visual placeholders, bounded rain particles, one bounded sign VFX placeholder, intended daylight and limited dynamic shadows.

2. **Representative load**
   - Keep the accepted 40-villager/3-object shell visible.
   - Add enough low-poly settlement/field props to exercise realistic First Miracle draw/geometry load.
   - Healthy/stressed crop visuals are cosmetic material variants only.
   - Rain/sign VFX are benchmark-only and cannot be invoked as miracles or create events/beliefs.
   - Explicitly cap particles, dynamic lights and shadow casters.

3. **Profiling harness**
   - Implement bounded metric sampling for FPS/frame time, available CPU/GPU timing, memory, draw calls/visible object/primitives counts, load time and existing fixed-tick timing.
   - Record unsupported/unavailable metrics explicitly instead of synthesizing values.
   - Export compact CSV/JSON or text samples plus aggregate summary.
   - Sampling/logging must be bounded and must not allocate unbounded history.

4. **Reproducible benchmark profiles**
   - A: 60 s accepted-shell baseline after warm-up.
   - B: 180 s representative visual load.
   - C: 10 min sustained representative load + scripted camera tour + 1x fixed-tick simulation.
   - D: 60 s interaction-response script under representative load.
   - Provide a deterministic config/seed and repeatable commands.

5. **Performance-only optimization is allowed when measured**
   - You may change presentation-only settings/code when profiling identifies an issue: shadow caps, particle caps, material complexity, prop density, cosmetic LOD/culling, pooling/multimesh/static batching if appropriate.
   - Do not change authoritative population, schema, tick semantics or simulation work to make the benchmark pass.
   - Document before/after measurements for any optimization.

6. **Desktop/CI evidence**
   - Produce normal and fresh-clean benchmark evidence on the available development machine.
   - This evidence validates the harness and catches obvious architecture problems but does **not** by itself close the mobile device gate.

7. **Mobile-ready evidence path**
   - Produce an Android-debug/exportable benchmark build or equivalent runnable project configuration if the environment supports export.
   - Include a concise physical-device procedure and metric-capture helper(s) appropriate to available tooling.
   - Do not fabricate a physical-device result if no device is connected.

8. **Regression**
   - Preserve **51 groups / 3,872 checks / 0 failures** before additive Phase 1A.4 tests.
   - Normal and fresh clean-export test runs must remain green.
   - Add tests proving benchmark controls/VFX do not mutate authoritative state, metric buffers are bounded, representative-load caps are enforced, and the spike scene uses production presentation components rather than a duplicate game shell.

## Frozen decision thresholds

- 60 FPS / 16.67 ms remains the target.
- Sustained 30 FPS / 33.3 ms is the hard proceed floor on available reference-class mobile hardware.
- Simulation tick mean <=5 ms and p99 <=10 ms for the ~40-villager slice.
- Input response target <100 ms.
- Initial load target <=5 s.
- Reference classes: Galaxy A35 5G-class Android; iPhone 13-class iOS.
- 10-minute physical-device thermal trend required where an available reference-class device can be tested.

## Decision output

Return one recommendation supported by evidence:

- **PROCEED**
- **PROCEED WITH CONSTRAINTS** — list exact visual/performance constraints
- **STOP / OPTIMIZE** — Phase 1B must not begin

If no physical reference-class device was available, return **DEVICE GATE OPEN** in addition to the technical recommendation; do not claim Phase 1A.4 acceptance.

## Hard prohibitions

Do not implement:

- EnvironmentCell or authoritative soil/crop state;
- DivineState;
- rain/growth/heal/sign/object miracle commands;
- miracle targeting;
- witness/rumor/candidate-generation changes;
- movement/pathfinding/action execution;
- Resume/autosave UI;
- scenario outcomes or sacred focus;
- renderer change;
- population reduction below the 40-villager benchmark to make performance pass;
- raised performance budgets.

## Lean delivery requirements

Return one small lean ZIP, normally under 15 MB, containing:

- `candidate_source/` complete current source excluding historical archive blobs;
- delivery receipt;
- exact changed-file list and `source.patch`;
- implementation/performance report;
- normal + clean-export regression logs;
- benchmark logs and raw bounded metric samples;
- captures of baseline and representative-load scenes;
- device procedure and any physical-device logs if actually run;
- SHA-256 manifest;
- **delta-only Git bundle** when canonical Git access exists (small checkpoint-local bundle only, never full history).

**STOP after Phase 1A.4. Do not begin Phase 1B.**
