# Echoes of Divinity — Claude Phase 1A.3 LEAN Independent Code Audit

## 1. Executive verdict

**READY TO ACCEPT CHECKPOINT**

No Critical, High, Medium, or blocking Low finding was identified. Phase 1A.3 may be accepted and Phase 1A.4 may then be authored by the chief-developer thread.

## 2. Lean transport verification and provenance limitation

- `MANIFEST_SHA256.txt`: all 152 listed files independently re-hashed — 152/152 OK.
- `evidence/tested-source-manifest.txt` (121 entries) independently re-checked directly against the delivered `candidate_source/` files — 121/121 OK.
- **Provenance limitation, stated accurately:** this package supplies no Git object, bundle, or `.git` history. The declared candidate commit `f64033c93aca265b516ffcb820a685308c130e47` cannot be independently recomputed from this transport, and I am not claiming to have done so. What follows was independently re-derived, not re-stated from the receipt or chief review.
- **Independent reconstruction (stronger than the required check):** rather than rely on a supplied `accepted_source/` copy (none was included in this package — only `candidate_source/` and `evidence/source.patch` were), I used the actual accepted Phase 1A.2 tree I independently cloned, patch-applied, and verified byte-for-byte in the prior Phase 1A.2 lean audit (`HEAD` there was independently confirmed as `cfe760f574e8c5b134a0f12bdf5c654d9c4f30e6` — exactly this checkpoint's declared canonical accepted parent). I:
  1. Copied that tree and ran `patch -p1 --check` with `evidence/source.patch` — applies cleanly.
  2. Applied it for real.
  3. Ran a full recursive `diff -rq` between the patched result and the delivered `candidate_source/` (excluding `docs/`, addressed separately below) — **zero differences**.

  This means I independently reconstructed the exact delivered candidate source from my own previously-verified parent tree plus the supplied patch, with no dependency on the chief review's or receipt's own diff claims. This is as strong a scope/integrity check as is possible without the actual Git object, and materially exceeds "compare the patch to changed-files.txt."
- `evidence/changed-files.txt` matches my independently-derived diff exactly (see §3).
- `docs/baselines/` in `candidate_source/` intentionally contains only `PHASE0A_DEFERRED_ITEMS.md` (confirmed byte-identical to the accepted parent) plus the frozen `docs/architecture/` reference set (confirmed byte-identical to the accepted parent) — this checkpoint's "lean source" baseline is narrower than the 1A.2 package's (which retained full historical `docs/baselines/*` evidence folders). This is a transport-convention difference, not a scope violation: no file that IS present differs from the accepted parent, and the omitted historical evidence folders are declared (dispatch-manifest.md, `LEAN_PROVENANCE`-equivalent language) to remain untouched in the canonical repository.

## 3. Scope — independently VERIFIED

My independent reconstruction (§2) shows the delta confined to exactly:

- `app/gameplay/gameplay_shell.gd` + `.tscn`, `app/gameplay/simulation_runner.gd`, `app/gameplay/starting_island.gd` (all new)
- `presentation/gameplay/gameplay_host.gd` (new)
- `presentation/interaction/camera_controller.gd`, `selection_controller.gd` (new)
- `presentation/read_models/inspection_view_builder.gd`, `inspection_view_state.gd` (new)
- `presentation/ui/inspection_panel.gd`, `time_controls.gd` (new)
- `project.godot` — exactly one added line: `run/main_scene="res://app/gameplay/gameplay_shell.tscn"`
- `tests/phase1a3.gd`, `tests/phase1a3_capture.gd`, `tests/render_phase1a3.ps1` (new)
- `tests/run.gd` — purely additive: one `print("PHASE1A2_FLOOR...")` line plus five new `group(...)` registrations, inserted after the existing Phase 1A.2 groups and before the final `SUMMARY`; every pre-existing line is preserved verbatim.

This matches `evidence/changed-files.txt` exactly. No accepted domain, simulation, persistence, schema, migration, spatial, meaning, utility, cadence, or Phase 1A.2 presentation/pool file changed (independently confirmed — these paths do not appear anywhere in the reconstructed delta). I additionally spot-hashed `domain/spatial/spatial_schema.gd` and `persistence/snapshots/schema2_snapshot.gd` directly against both trees — byte-identical.

`grep` scans across the full candidate tree found no 1A.4 profiling/thermal logic, no environment/crop simulation, no miracle/DivineState code, no object-manipulation commands, no witness/rumor changes, no movement/pathfinding/action-execution code, no Resume/autosave UI, and no full WHY/history UI (the inspection card is confirmed bounded — see §7). No formula/cadence file changed.

**Scope: PASS, independently confirmed via full source reconstruction, not just a claimed diff.**

## 4. Application/time authority

Read `gameplay_shell.gd` and `simulation_runner.gd` in full.

- `SimulationRunner` is the **only** thing holding the `_session.advance_time` callable; `GameplayShell`, `CameraController`, `SelectionController`, and the UI panels never reference the session's authoritative API at all — they only ever call `_session.snapshot()` (read-only) or route through the runner.
- `SimulationRunner.step(elapsed)`: rejects non-finite/negative `elapsed` without mutating backlog; Pause returns 0 immediately without touching `_pending`; otherwise accumulates `elapsed * base_rate * speed_multiplier` into a bounded float accumulator (capped at 2^40, rejecting further growth with an explicit error rather than overflowing), then drains whole ticks one at a time via `_advance.call(1)` — **always exactly integer `1`**, up to a hard cap of 4 per call. A rejected `advance` call breaks the loop immediately, leaving the un-drained backlog and reporting an error rather than silently continuing.
- `GameplayShell.step()` only ever calls `runner.step(elapsed)`; if ticks advanced but the subsequent presentation refresh fails, it pauses the runner as a fail-safe — it never touches `_session` directly.

**PASS: only `SimulationRunner`→`WorldSession.advance_time(1)` can change authoritative state; camera, selection, and UI orchestration are read-only against the session.**

## 5. Camera/gesture behavior

Read `camera_controller.gd` in full — pure presentation state (`_focus`, `_yaw`, `_zoom`, gesture tracking), no reference to `WorldSession`/domain/simulation anywhere.

- `configure(island)` derives pan/zoom bounds from island dimensions (cm→m conversion only here); `sync_camera()` clamps focus inside the island **ellipse** (not just a bounding box) and clamps zoom to `[min, max]`.
- `pan`/`zoom_by`/`rotate_by` reject non-finite/invalid inputs before mutating state.
- `rotation_lock` disables only `rotate_by`; pan/zoom remain unaffected.
- Gesture state machine (`_press`/`_release`/`_move`) distinguishes a tap (single point, no multi-touch ever occurred, no drag threshold exceeded, release near press origin) from a drag/pinch/rotate; a two-finger sequence can never resolve as a tap since `_multi` latches true at the moment a second point appears and a tap requires `not _multi`.
- `handle()` explicitly rejects emulated mouse events (`event.device == -1` is the real-touch reservation) while a real touch is active, and vice versa; `event.canceled` and app focus-loss both call `cancel_gesture()`.

The genuinely adversarial `test_camera()` drives this with real `InputEventScreenTouch`/`Drag`/`MouseButton`/`MouseMotion` objects: confirms tap-slop, drag-cannot-select, two-finger pinch+rotate simultaneously, two-to-one release never selects, rotation lock retaining pan/zoom, 20 iterations of extreme pan/zoom/rotate values staying bounded (including the diagonal-corner ellipse constraint), `INF`/`NaN`/negative inputs leaving state completely unchanged, bounds correctly re-derived from a reconfigured island size (checked against exact expected numbers), desktop wheel/right-drag/left-drag equivalents, cancel/focus-loss, and synthetic-mouse-ignored-during-real-touch — and closes with `host.session.snapshot() == before`, confirming **every** gesture path leaves authoritative state untouched.

**Camera/gesture gate: PASS, independently confirmed by direct code trace and a genuinely adversarial, real-input-driven test.**

## 6. Selection behavior

Read `selection_controller.gd` in full.

- Storage is `_selected: int` — an EntityId, never a Node reference.
- `apply_view(view)` rebuilds the eligible-ID set from the latest completed `WorldViewState` and clears selection only if the selected id is no longer present.
- `projected_candidates()` resolves the **current** pool mapping fresh on every call via `instance_from_id()` (never a cached Node reference), excludes null/invisible/behind-camera/off-viewport proxies.
- `resolve()` enforces a 28-logical-pixel radius (inclusive at the boundary), picks the nearest eligible+visible candidate, and breaks exact-distance ties by **lower EntityId**, explicitly independent of dictionary/array traversal order (compared via `id < best`, not "first seen wins").

`test_selection()` independently confirms: tie-break is order-independent (checked once, then again after reversing the candidate list); nearest wins; invisible excluded; the 28px radius is inclusive; an ineligible id present in candidates cannot win; selection survives a full pool release/reallocation cycle (reversed re-application); selection survives a case where the same EntityId is **deliberately forced onto a genuinely different pooled proxy Node** (`pool.mapping()[ids[0]] != old_mapping[ids[0]]`) — the strongest possible test of QA-02; selection clears when the entity is removed from the latest completed view; a hidden production proxy (via `.hide()` on the real node) is excluded from projection; and an empty tap clears selection. Closes with `host.session.snapshot() == before`.

**Selection gate: PASS. QA-02 (can a selected EntityId ever drift because its proxy Node is released or reused?) — independently confirmed NO: selection storage never holds a Node reference, proxy identity is re-resolved fresh per query, and a test explicitly forces the underlying Node to change while confirming the EntityId-based selection is unaffected.**

## 7. Inspection/information boundary

Read `inspection_view_builder.gd` and `inspection_view_state.gd` in full.

Villager card fields, confirmed exactly matching Document 90 §5's whitelist and nothing more: `entity_id`, `selected`, `site_id`, `state` (truncated), `kind`, `label` (a deterministic "Villager `<id>`" string — no real/authored name is exposed even if one exists elsewhere in the model), `household_id`, `settlement_id`, `alive`, `action` (current intent's `action_key` only, truncated — no WHY/causal chain, no belief data), `health` (bucketed Good/Reduced/Poor from `condition_bps` thresholds — never the raw bps number), and five `cues` entries (hunger/energy/safety/social/health-urgency, each bucketed Low/Raised/Urgent from `_bps` thresholds — never raw values). World-object cards: `entity_id`, `selected`, `site_id`, `state`, `kind`, `object_type`, `label` — exactly 7 fields, confirmed by direct test assertion (`object_card.size() == 7`). `InspectionViewState` deep-copies on construction and on every `snapshot()` read, matching the `WorldViewState` detachment pattern exactly.

`test_inspection()` independently confirms this with a genuinely adversarial sentinel-injection test: it appends `"PRIVATE_SENTINEL"` into `villager.traits.hidden`, `beliefs`, `memory_ids`, `health.extra`, `needs.extra`, `ledger.events[*].facts`, and `world.hidden`, then confirms (a) the rebuilt card is byte-identical to the pre-injection card and (b) the sentinel string never appears anywhere in the serialized output. It also confirms cue thresholds respond correctly to genuine bps changes (0→"Poor", 10000 acute urgency→"Urgent", etc.), that the current-action field reflects a real `current_intent.action_key` while excluding a `"private"` sentinel on that same dict, and that mutating a returned card (panel-side or test-side) cannot affect the DTO's own internal state or a subsequent rebuild.

**Information-boundary gate: PASS. QA-03 — confirmed no hidden ledger/belief/memory/private material leaks under adversarial injection; current action and coarse bucketed need/health cues are exactly what Document 72/90 authorize, and nothing more.**

## 8. Production shell/bootstrap

Read `gameplay_host.gd` and `starting_island.gd` in full.

- `gameplay_host.gd` (`GameplayHost`, the scene-attached `Node3D`) is a thin adapter: it builds the HUD (title/hint/inspection panel/time controls), owns a cosmetic `SelectionRing`, wires UI signals to `coordinator`/`selection`/`runner`, and drives `_process()`→`step()` when `automatic` is true. `blocks_world(point)` checks whether a point falls in the time-controls or (visible) inspection-panel rect; both `_input()` (early, cancels any in-flight gesture the instant input enters the HUD region) and `_unhandled_input()`→`handle_world_input()` (the same method the deterministic test harness calls) re-check this before ever routing input to `camera_controller`/`selection`. `test_shell_and_boundaries()` independently confirms a wheel event fired directly over the time-controls rect leaves camera state completely unchanged.
- `starting_island.gd` (QA-04): builds a 40-villager/4-site/3-object scenario using **only** the pre-existing, unchanged `WorldSession` registration API (`register_settlement`, `register_island`, `register_site`, `register_household`, `register_spatial_presence`, `register_world_object`) — the identical public surface already independently audited in the Phase 1A.1 code audit and confirmed byte-unchanged in this checkpoint's diff. It introduces no new validation logic, no new schema, no new registration method, and no bypass of the existing detached-candidate/commit or `restore_candidate()` validation paths.
- Critically, `gameplay_host._ready()` invokes it only as a fallback: `if session == null: session = StartingIsland.create()`. `session` is a plain public var assignable before `_ready()` runs, and the test suite exercises exactly this injection path throughout (`host.session = Fixture.create()`), and again in production-scale form (`rejected.session = overloaded`) — confirming the host genuinely accepts an externally supplied `WorldSession` and does not hard-wire this bootstrap as the only path to a live game.

**Disposition (QA-04): a legitimate temporary production bootstrap.** It creates no new authoritative rules, uses only already-validated registration APIs, and is structurally overridable/injectable — it does not establish a second, conflicting authoritative scenario system. The residual risk is a **process** one, not a code defect: whichever checkpoint introduces the actual First Miracle scenario source must be the one that stops relying on this fallback, and this file should not silently become the de facto permanent bootstrap by inertia. I record this below as a non-blocking forward note, not a finding.

## 9. Render/interaction experience evidence

`tests/phase1a3_capture.gd` (read in full) drives the actual production `gameplay_shell.tscn` scene via `handle_world_input()` — the identical method real `_unhandled_input` calls — with genuine `InputEventScreenTouch`/`Drag`/`MouseButton` sequences, and captures the real rendered viewport.

Both `interaction-output.txt` and `clean-interaction-output.txt` (read in full) report identical results: `P1A3_INTERACTION failures=0 final_tick=13 selected=6`, Mobile renderer, 40 authoritative villagers/3 objects, and every named `INTERACTION ..._=PASS` check (pan-without-select, pinch/rotate-conflict-free, villager selection, empty-tap-clear, clear-button, phone-size selection, card/control fit and non-overlap, all three buttons ≥48px and within phone bounds, authority-unchanged after all cosmetic interaction, Pause=0 ticks, 1x=1 tick, Fast-budget catch-up, pause-preserves-backlog, backlog-drained-without-loss).

I independently viewed all four captures:

- **overview.png** (1280×900): a legible, navigable island overview with title/hint text and time controls all clearly rendered.
- **selected-villager.png** (1280×900): shows a clear ring around the selected proxy and a fully legible bounded card containing exactly the whitelisted fields traced in §7 — nothing more.
- **phone-selected.png** (390×844): card and time controls both fit entirely within the viewport with no overlap, confirmed visually as well as by the log's own `phone_card_controls_fit`/`_do_not_overlap` checks.
- **phone-catch-up.png** (390×844): status text "Paused · Tick 5 · Catching up" is clearly visible, confirming the catch-up state is legibly surfaced.

PNG hashes are reported identical between normal and clean-export captures in the evidence (byte-identical reproduction).

**Render/interaction evidence: PASS, independently confirmed against the actual images and the real production input path — not a duplicate/mocked implementation.**

## 10. Regression evidence

Both `evidence/normal-test-output.txt` and `evidence/clean-export-test-output.txt` (read and independently counted in full):

- `SUMMARY groups=51 checks=3872 failures=0` in both.
- `PHASE1A2_FLOOR groups=46 checks=3623 failures=0` (accepted Phase 1A.2 floor) intact, printed at the correct point before the new groups.
- `PHASE1A1_FLOOR groups=43 checks=3290` and `BASELINE_FLOOR groups=37 checks=2848` both intact further upstream.
- Zero warning/error lines in either log.
- Five new groups — `P1A3 Camera and gesture conflicts` (54), `Screen selection and identity` (15), `Bounded detached inspection` (12), `Fixed tick scheduler` (117), `Gameplay shell and boundaries` (51) — sum to exactly 249, and 3623 + 249 = 3872, matching `SUMMARY` exactly.
- Standard/stress meaning digests (`cbcc880b…`, `f3a7aebb…`) and spatial/view digests (`e26cd9b1…`, `c9c4705e…`, `52dc8ce5…`) match the values independently verified in every prior checkpoint session exactly — confirming the layers this checkpoint sits on top of are genuinely untouched.
- The additive tests exercise the actual production `simulation_runner.gd`/`camera_controller.gd`/`selection_controller.gd`/`inspection_view_builder.gd`/`gameplay_shell.gd`/`gameplay_host.gd` (confirmed by direct `preload()` of those exact paths, and by `test_shell_and_boundaries()`'s explicit dependency-boundary scan with negative controls proving `domain`/`simulation` do not reference `presentation`/`app/gameplay`).

**Regression evidence: PASS, independently confirmed.**

## 11. Findings by severity

**None.** No Critical, High, Medium, or blocking Low finding was identified.

### Polish / forward notes (non-blocking)

- **P.1 — Stale project title** (carried over from chief review, independently confirmed): `project.godot`'s `config/name` still reads `"Echoes of Divinity Phase 0A"`. Cosmetic metadata debt only; recommend correcting no later than the First Miracle integrated slice.
- **P.2 — Lean Git provenance** (carried over, independently confirmed as a real limitation, not a source-integrity gap): no delta bundle was supplied for this checkpoint; the addendum document already commits to including one from the next checkpoint onward. My own independent patch-reconstruction against a previously-verified parent tree (§2) substantially mitigates this gap for this specific audit.
- **P.3 — Starting-island bootstrap is a process risk to track, not a code defect (QA-04 residual):** `starting_island.gd` is architecturally sound and correctly overridable today, but nothing currently prevents it from becoming the de facto permanent scenario source by inertia if a later checkpoint doesn't deliberately replace it. Recommend the First Miracle scenario-ownership checkpoint explicitly retires or formally re-scopes this fallback rather than leaving it as an implicit default indefinitely.

## 12. QA-01/02/03/04 disposition

- **QA-01 (SimulationRunner determinism boundary): PASS.** Wall-clock floating accumulation affects only *when*/*how many* discrete `advance_time(1)` calls are requested, under a hard 4-tick/frame budget; every authoritative call is exactly integer `1`. Independently confirmed not just architecturally but empirically: `test_runner()` shows a scheduled sequence produces an authoritative snapshot **byte-identical** to explicit direct `advance_time(N)` calls, including with the real production human/meaning pipeline (not just entity counters).
- **QA-02 (Selection stability under pooling): PASS.** Selection storage is `int` EntityId only; proxy identity is re-resolved fresh per query via `instance_from_id()`, never cached; a test explicitly forces the same EntityId onto a different underlying proxy Node and confirms the selection is unaffected.
- **QA-03 (Inspection privacy/information boundary): PASS.** The bounded card contains exactly Document 90 §5's authorized fields (identity, household/settlement, alive, site/state, current action key, bucketed health/need cues) and nothing more; adversarial sentinel injection into ledger/beliefs/memory/traits/extra fields confirmed zero leakage.
- **QA-04 (Starting-island bootstrap): acceptable checkpoint bootstrap, not a second authoritative source.** Confirmed it uses only pre-existing validated registration APIs, introduces no new rules, and is genuinely overridable by session injection (exercised throughout the test suite). Flagged as a forward process note (P.3), not a blocker.

## 13. Seven-gate disposition

| Gate | Disposition |
|---|---|
| Logic | PASS |
| Compatibility | PASS — no authoritative/schema change; all prior digests and floors intact |
| Endurance | PASS for checkpoint scope — bounded per-frame tick budget, bounded pools, prior simulation floors retained |
| Meaning | PASS — bounded current-state inspection only, adversarially confirmed against hidden-data leakage |
| Experience | PASS for the Phase 1A.3-specific bar (navigation, reliable selection, readable inspection, clear pause/speed/catch-up, practical phone layout) only — not final art, not 1A.4 performance/thermal evidence |
| Scope | PASS — independently confirmed via full source reconstruction (patch applied to my own previously-verified parent tree, byte-identical result) |
| Explainability | PASS/bounded — current action and coarse cues shown without inventing causal WHY; full WHY/history UX correctly deferred |

## 14. Exact pre-acceptance action list

None. No corrective action is required before this checkpoint may be accepted.

## 15. Areas acceptable — do not rewrite

- `simulation_runner.gd`'s scheduling arithmetic (accumulator, hard per-frame cap, backlog retention, bounds checking) — correct and thoroughly tested; do not alter tick semantics without a demonstrated blocker.
- `camera_controller.gd`'s gesture-disambiguation state machine and ellipse-constrained bounds — correct and covers real touch/mouse conflict cases; do not redesign without a demonstrated blocker.
- `selection_controller.gd`'s EntityId-only persistence and fresh-per-query proxy resolution — this is exactly the right pattern for pooled-proxy safety; preserve it.
- `inspection_view_builder.gd`'s whitelist and detachment pattern — matches Document 90 §5 exactly; extend the whitelist only through a reviewed governance change, not incrementally in code.
- `gameplay_shell.gd`'s authority separation (only `runner` may call `advance_time`) — preserve this boundary in any future gameplay-shell extension.
- Package/lineage/manifest integrity and patch-based scope verification — independently reconstructed and confirmed exact; no rework needed.

## Conclusion

Phase 1A.3 may be accepted and Phase 1A.4 may then be authored by the chief-developer thread. This audit was performed in **lean mode**: the package supplied no Git object/bundle, so the exact declared candidate commit hash could not be independently recomputed from this transport, and that limitation is stated here rather than implied away. Everything else — scope confinement, application/time authority, camera/gesture behavior, selection stability, the inspection information boundary, the starting-island bootstrap question, rendered/interaction evidence, and regression counts — was independently re-derived by Claude, including a full patch-based reconstruction of the delivered candidate source from a parent tree this session had already independently cloned, patched, and verified byte-for-byte in the prior Phase 1A.2 audit.
