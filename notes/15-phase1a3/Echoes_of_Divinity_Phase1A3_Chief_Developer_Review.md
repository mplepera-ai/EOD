# Echoes of Divinity — Phase 1A.3 Chief-Developer Review

## Verdict

**PASS TO INDEPENDENT LEAN AUDIT — NOT YET ACCEPTED**

Canonical accepted parent: `cfe760f574e8c5b134a0f12bdf5c654d9c4f30e6` (`checkpoint-phase1a2-accepted`)  
Codex-declared candidate commit: `f64033c93aca265b516ffcb820a685308c130e47`  
Branch: `feature/phase1a3-controls`

No confirmed Critical, High, or Medium defect was identified in the chief-developer review. Phase 1A.4 remains unauthorized pending independent audit and formal Phase 1A.3 acceptance.

## 1. Lean transport and provenance

Independently verified:

- Every entry in the candidate's SHA-256 manifest passes.
- The package contains no `.git`, `.bundle`, nested ZIP, dispatch archive or unrelated large binary.
- The candidate is ~1.3 MB and the complete candidate source is ~2.1 MB unpacked.
- The supplied `accepted_source/` from the Phase 1A.3 dispatch was used as the canonical source-tree parent.
- `evidence/source.patch` applies cleanly to a fresh copy of that accepted source.
- The patched result is byte-for-byte identical to all 121 files in `candidate_source/`.
- The actual tree diff exactly matches `evidence/changed-files.txt`.

LEAN provenance limitation: the package does not contain the candidate Git object, so the exact declared commit hash `f64033c...` cannot be independently recomputed from this transport alone. That is not a source-integrity failure: the complete delta and resulting source tree are independently reproducible against the canonical accepted parent. On acceptance, the chief-developer archival repository will reconcile the byte-verified delta into canonical Git history.

Future lean dispatches should add a tiny single-checkpoint/delta Git bundle so exact candidate commit objects can travel without full-history bundles.

## 2. Exact source scope

The source delta is confined to:

- new `app/gameplay/` orchestration, scheduler and starting-island bootstrap;
- new `presentation/gameplay/`, `presentation/interaction/`, bounded inspection read model and UI;
- `project.godot` main-scene setting;
- new Phase 1A.3 tests/render harness;
- additive Phase 1A.3 wiring in `tests/run.gd`.

No accepted authoritative domain, simulation, persistence, schema, migration, spatial, meaning, utility, cadence or Phase 1A.2 presentation-pool file changed.

No Phase 1A.4 profiling/thermal decision logic, environment/crop simulation, DivineState/miracle targeting, object manipulation, movement/pathfinding/action execution, Resume UI or full WHY/history interface entered the candidate.

**Scope: PASS provisionally.**

## 3. Camera / gesture layer

`camera_controller.gd` is presentation-only and stores no authoritative state.

Verified behavior:

- single-finger / left-drag pan;
- pinch / wheel zoom;
- two-finger / right-drag rotation;
- rotation lock leaves pan/zoom available;
- pan/zoom limits derive from island dimensions;
- focus is constrained to the island ellipse;
- tap slop is distinct from drag;
- two-finger gestures cannot resolve as selection taps;
- focus-loss/cancel clears gesture state;
- emulated mouse events are ignored during real touch handling;
- invalid non-finite cosmetic inputs do not corrupt camera state.

The production host routes selection only from the camera controller's resolved tap result; input over the inspection/time HUD is blocked from world controls.

**Camera/gesture gate: PASS provisionally.**

## 4. Selection under pooled presentation

`selection_controller.gd` persists only EntityId.

Verified:

- eligible IDs are rebuilt from the latest completed WorldViewState;
- removed entities clear selection;
- projected candidates are derived from currently visible pool proxies;
- behind-camera/offscreen proxies are excluded;
- selection uses a 28-logical-pixel screen-space radius;
- nearest candidate wins;
- exact-distance ties resolve to lower EntityId independently of traversal order;
- proxy release/reallocation does not change selected identity;
- empty tap clears selection;
- cosmetic selection ring follows the current EntityId mapping rather than becoming authoritative.

The tests deliberately force a selected EntityId onto a genuinely different pooled node and verify the identity remains stable.

**Selection gate: PASS provisionally.**

## 5. Inspection information boundary

`inspection_view_builder.gd` reads one completed authoritative snapshot and builds a separate, deep-copied bounded card.

Villager card fields are limited to:

- EntityId / deterministic temporary label;
- household / settlement identity;
- alive state;
- site/state;
- current action key;
- physical health label;
- five labeled current need/urgency bands.

Object card fields are limited to EntityId/type/site/state.

No ledger, raw memory arrays, belief vectors/history, hidden event facts, private trait arrays or unrestricted WHY structures are exposed.

The inspection DTO deep-copies on construction/read. Adversarial tests inject hidden/private sentinel material and verify zero leakage.

**Information-boundary gate: PASS provisionally.**

## 6. Fixed-tick SimulationRunner

`simulation_runner.gd` is an application scheduler around the existing authoritative fixed tick.

Verified:

- default Pause requests zero ticks;
- 1x accumulates 1 fixed tick / wall-clock second;
- Fast accumulates 4 fixed ticks / wall-clock second;
- every authoritative request is exactly `advance_time(1)`;
- maximum synchronous work is four fixed ticks per rendered frame;
- excess requested work remains backlog;
- `catching_up` is true while at least one whole tick remains pending;
- Pause neither adds wall-time work nor drains backlog;
- rejected authoritative advance retains pending work and reports an error;
- invalid/non-finite elapsed values do not mutate backlog;
- speed/pause/backlog are application state, not schema state.

A control test compares scheduled advancement to explicit `WorldSession.advance_time(N)` and obtains identical authoritative snapshots.

Chief preliminary determination: wall-clock accumulation affects only *when* an integer tick is requested. It does not alter tick duration or any authoritative calculation inside a tick.

**Scheduling boundary: PASS provisionally.**

## 7. Production shell and UX evidence

The Godot project's main scene is now the production gameplay shell.

The production host:

- owns/injects a `WorldSession`;
- builds completed WorldViewState via the accepted Phase 1A.2 builder;
- applies it to the accepted WorldRoot/pool;
- refreshes inspection/time UI;
- runs camera/input only in presentation;
- uses SimulationRunner as the only new scheduling path to `WorldSession.advance_time()`.

Visual review:

- 1280×900 overview is coherent and navigable;
- selected-villager desktop capture clearly shows the shape-based selection ring and bounded card;
- 390×844 phone capture keeps the card and all time controls inside the viewport without overlap;
- each Pause/1x/Fast button has >=48 px logical minimum;
- paused catch-up state is visibly labeled.

The card occupies a large fraction of the phone viewport, but that is acceptable for this functional 1A.3 usability gate; it can be closed and does not overlap controls.

**Experience gate: PASS provisionally for Phase 1A.3.**

## 8. Regression and evidence

Both supplied complete runs report:

- prior accepted Phase 1A.2 floor: **46 groups / 3,623 checks / 0 failures**;
- candidate total: **51 groups / 3,872 checks / 0 failures**;
- 249 additive Phase 1A.3 checks;
- all earlier accepted material digests unchanged.

Five new groups exercise actual production camera, selection, inspection, runner, gameplay shell and UI wiring.

Normal and clean-export evidence match, and the clean interaction run reproduces the scripted production interaction/capture outcomes.

Godot was not independently re-executed in the chief-review environment; complete logs, source, patch, captures and test construction were inspected.

## 9. Chief QA points for Claude

### P1A3-QA-01 — SimulationRunner determinism boundary
Confirm wall-clock floating accumulation/backlog changes only application scheduling and never introduces frame-dependent authoritative calculation, tick sizing, or unbounded per-frame work.

Chief preliminary disposition: **PASS**.

### P1A3-QA-02 — Selection stability under pooling
Confirm there is no path where pooled proxy release/reassignment changes the selected identity or causes selection to follow a Node rather than EntityId.

Chief preliminary disposition: **PASS**.

### P1A3-QA-03 — Inspection privacy / information boundary
Confirm current action and coarse need/health cues are acceptable current-state inspection data under Document 72, and that no hidden belief/ledger/private material leaks.

Chief preliminary disposition: **PASS**.

### P1A3-QA-04 — Starting-island production bootstrap
`app/gameplay/starting_island.gd` creates the temporary 40-villager shell through existing validated registration APIs when no session is injected.

Chief preliminary disposition: **acceptable checkpoint bootstrap**, because it introduces no new simulation rules and production host accepts an injected session. Claude should confirm this does not create a second authoritative scenario system that conflicts with later First Miracle scenario ownership.

## 10. Non-blocking polish / transport notes

- **P.1 — Stale Godot project title:** `project.godot` still has `config/name="Echoes of Divinity Phase 0A"`. This is visible product metadata debt, not a 1A.3 architecture defect. Recommend correcting it no later than the First Miracle integrated slice.
- **P.2 — Lean Git provenance:** exact Codex commit object is absent by design. Future lean deliveries should include a tiny delta-only Git bundle in addition to the text patch, preserving exact commit identity without full history.

## 11. Seven-gate preliminary disposition

| Gate | Chief disposition |
|---|---|
| Logic | PASS provisionally |
| Compatibility | PASS — no authoritative/schema change |
| Endurance | PASS for scope — bounded tick work and prior simulation floors retained |
| Meaning | PASS provisionally — bounded current-state inspection only |
| Experience | PASS provisionally — interaction shell usable at desktop and 390×844 evidence viewport |
| Scope | PASS |
| Explainability | PASS / bounded — current intent/cues displayed without inventing causal WHY; full WHY remains deferred |

## 12. Chief recommendation

**Send the unchanged lean candidate to independent Claude audit.**

Do not accept Phase 1A.3 and do not author/authorize Phase 1A.4 until the independent audit returns without a blocking finding.
