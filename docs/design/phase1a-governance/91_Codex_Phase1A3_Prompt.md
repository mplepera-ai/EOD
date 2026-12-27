# Echoes of Divinity — Codex Phase 1A.3 Prompt

**Status:** AUTHORIZED — execute Phase 1A.3 only  
**Canonical accepted parent:** `cfe760f574e8c5b134a0f12bdf5c654d9c4f30e6` (`checkpoint-phase1a2-accepted`)  
**Transport mode:** LEAN v1.0  
**Engine:** Godot 4.7.2 stable  
**Language:** typed GDScript  
**Renderer:** Mobile. Do not perform the Phase 1A.4 renderer decision gate.

## Starting-source rule

This dispatch contains a lean `accepted_source/` snapshot of the canonical accepted Phase 1A.2 tree.

- If your existing workspace already contains the canonical repository and `HEAD == cfe760f574e8c5b134a0f12bdf5c654d9c4f30e6`, create one Phase 1A.3 feature branch from that commit.
- If you do **not** have the canonical Git repository, use `accepted_source/` as the exact starting tree. Do not fabricate or claim full-history Git provenance. Record the canonical accepted parent hash above in your delivery receipt and return a complete lean candidate source plus exact text diff/changed-file list. The chief-developer thread will reconcile the delta to the canonical archival repository.
- Do not embed `.git`, `*.bundle`, prior candidate ZIPs, frozen baseline ZIPs, or nested `dispatch.zip` files in your return package.

Read Documents 89 and 90 before coding.

## Goal

Implement only the Phase 1A.3 controls/UI checkpoint:

- mobile-first camera navigation;
- deterministic EntityId-based selection;
- bounded detached inspection UI;
- application-level pause/1x/Fast scheduling of existing fixed simulation ticks;
- production gameplay shell wiring over the accepted Phase 1A.2 WorldViewState/WorldRoot/pool.

Stop before Phase 1A.4.

## Required work

1. **Gameplay application shell**
   - Add a production application/orchestration scene/script that owns or receives a `WorldSession`, builds completed `WorldViewState`, applies it to `WorldRoot`, and refreshes after accepted simulation advancement.
   - UI and presentation must never mutate domain dictionaries directly.

2. **Camera controller**
   - One-finger drag/mobile pan plus desktop QA equivalent.
   - Two-finger pinch / mouse wheel zoom.
   - Two-finger rotate / desktop QA equivalent.
   - Island-relative pan and zoom bounds.
   - Stable focus/orbit and optional rotation-lock property.
   - Cosmetic smoothing is allowed; no authoritative frame-delta path.

3. **Selection controller**
   - Selection stores EntityId only.
   - Resolve tap/click by projecting active visible proxies to screen space and selecting the nearest eligible entity within an enlarged hit radius.
   - Exact-distance ties resolve by ascending EntityId.
   - Tap/drag disambiguation.
   - Empty-world tap clears selection.
   - Reapply/remap of pooled proxies must not change selected identity.
   - If latest completed view no longer contains selected EntityId, clear selection.

4. **Inspection read model + UI**
   - Add a separate detached inspection DTO/builder rather than bloating every global visual record with private detail.
   - Villager card minimum: EntityId/temporary deterministic display label, household, settlement, alive, spatial site/state, current intent/action key, bounded visible health/need cues.
   - World-object card minimum: EntityId, type, site/state.
   - No raw ledger, full memory/belief arrays, hidden objective facts or unrestricted WHY JSON.
   - Full WHY/belief-history UX is not required in this checkpoint.
   - Panel reads only detached inspection data.

5. **Time controls and SimulationRunner**
   - Pause / 1x / Fast.
   - Default provisional schedule: 1 fixed authoritative tick per wall-clock second at 1x; Fast = 4x.
   - Fixed tick size never changes.
   - Hard default maximum of 4 authoritative ticks processed per rendered frame.
   - Preserve backlog and expose `catching_up` when requested work remains.
   - Pause advances zero authoritative ticks while presentation/input remain responsive.
   - Speed/pause are not persisted in schema 3.

6. **Selection feedback / UI**
   - Cosmetic selection indicator using shape/outline/ring in addition to color.
   - Time-control buttons have practical >=48 px logical hit targets in the tested layout.
   - Visible catch-up state.
   - No miracle-target or object-manipulation mode exists.

7. **Tests**
   - Preserve **46 groups / 3,623 checks / 0 failures** before additive Phase 1A.3 assertions.
   - Normal and fresh clean-export runs.
   - Test actual production camera/selection/inspection/runner/UI code.
   - Camera bounds and gesture conflict tests.
   - Screen-space nearest-target and exact-tie EntityId tests.
   - Selection persistence/clear tests across pool refresh.
   - Inspection deep-copy + hidden/private sentinel leak tests.
   - Pause/1x/Fast fixed-tick tests.
   - Large elapsed-time/backlog/per-frame-budget/catch-up tests.
   - Authoritative digest unchanged by all camera/selection/UI operations.
   - Dependency boundary tests with negative controls.
   - Production gameplay-shell scene smoke.

8. **Rendered / interaction evidence**
   - Production overview capture.
   - Production selected-villager capture with inspection card visible.
   - Representative phone-size viewport capture.
   - Deterministic scripted interaction evidence covering pan, zoom, rotate, select, clear, pause, 1x, Fast and catch-up.
   - If practical, include a short low-size interaction recording/GIF; it is optional and must not become a large binary artifact.

## Hard prohibitions

Do not implement or modify:

- schema version, migrations or authoritative spatial record shapes;
- Phase 1A.4 renderer profiling/thermal decision gate;
- environment/crop simulation;
- DivineState or miracle commands;
- miracle targeting;
- object manipulation commands;
- witness/rumor/candidate-generation changes;
- movement/pathfinding/action execution;
- Resume/autosave UI;
- full production WHY/belief-history surface;
- historical utility/meaning formulas or cadence;
- accepted forward-governance Low items.

If a genuine blocker requires one of these, stop and report instead of expanding scope.

## Lean delivery requirements

Return **one small lean ZIP**, normally under 10 MB, containing:

- `candidate_source/` complete current source tree needed to build/test, excluding `.git` and historical archive blobs;
- delivery receipt naming canonical parent `cfe760f...`;
- exact changed-file list;
- exact text source diff/patch against the supplied `accepted_source/`;
- implementation report;
- complete normal and fresh clean-export logs;
- test-count comparison;
- dependency/boundary evidence;
- screenshots/optional low-size interaction evidence;
- SHA-256 manifest covering every delivered file.

Do **not** return a full-history Git bundle unless explicitly requested.

**STOP after Phase 1A.3. Do not begin Phase 1A.4.**
