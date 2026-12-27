# Echoes of Divinity — Claude Phase 1A.2 LEAN Independent Code Audit

**This audit was performed in LEAN MODE.** Full Git-object provenance (commit graph, tag ancestry, embedded-bundle identity, all 207 tracked-file byte comparisons) was independently verified by the chief-developer thread, not re-derived by Claude from a full ZIP/bundle — none was uploaded for this checkpoint. Everything reported below as independently verified by Claude was actually re-derived from the supplied `current_source/` tree, the manifest, and (critically) a genuine tree-level diff against the accepted Phase 1A.1 candidate I independently cloned and verified in the prior Phase 1A.1.1 session — not merely re-stated from the receipt or chief review.

## Verdict

**READY TO ACCEPT CHECKPOINT**

No Critical, High, Medium, or blocking Low finding was identified. Phase 1A.2 may be accepted and Phase 1A.3 may then be authored by the chief-developer thread.

## Lean transport verification

- `MANIFEST_SHA256.txt`: all 201 listed files independently re-hashed and verified — 201/201 OK.
- `LEAN_PROVENANCE.md` read in full: the only intentional omissions are `.git/` history/objects and nested `docs/baselines/*/dispatch.zip` and historical `docs/baselines/*/source-diff.patch` copies. No production source, current tests, current Phase 1A.2 evidence, architecture documents, fixtures, scenes, or rendered evidence is omitted.
- **Stronger-than-required cross-check:** rather than relying on the manifest and receipt alone, I still hold the accepted Phase 1A.1 candidate tree from the prior Phase 1A.1.1 session (`/home/claude/phase1a1_1/candidate/repo`, verified `HEAD = 5cd85bdf57811fcfbc2e78ba9dbecd495ac8ae18` — exactly this checkpoint's declared accepted parent). I ran a full recursive `diff -rq` between that accepted parent tree and this lean candidate's `current_source/` tree. This is a genuine independent scope verification, not a re-statement of the receipt's claims.

## 1. Scope — independently VERIFIED via direct tree diff

The recursive diff (excluding `docs/`, which I diffed separately) found differences in **exactly**:

- a new `presentation/` directory (all of it new);
- `tests/fixtures/presentation_scenario.gd` (new);
- `tests/phase1a2.gd` (new);
- `tests/render.ps1` (new);
- `tests/render_capture.gd` (new);
- `tests/run.gd` (modified).

Nothing else in the entire tree differs. The `docs/` diff showed only the expected lean-package omissions (prior phases' `dispatch.zip`/`source-diff.patch`) plus the new `docs/baselines/phase1a2/` evidence folder — no other documentation file changed.

I read the full `tests/run.gd` diff directly: it adds one `print("PHASE1A1_FLOOR...")` line and three new `group(...)` calls, inserted after the existing Phase 1A.1 groups and before the final `SUMMARY` print — purely additive, with every pre-existing line preserved verbatim in its original position. This independently confirms "existing test assertions unchanged," rather than trusting that phrase from the evidence.

I additionally spot-hashed `domain/spatial/spatial_schema.gd` directly against both trees — byte-identical — confirming no schema/migration/domain-authority file changed, consistent with the diff.

`grep` scans across `presentation/` found **zero** occurrences of `_process`, `_physics_process`, `_input`, `_unhandled_input`, or `Input.` — no camera controls, no gameplay input, no renderer-decision work. Scene files (`world_root.tscn`, `first_miracle_island_shell.tscn`, both proxy `.tscn` files) were read directly: the only `Camera3D` is fixed/non-interactive (orthogonal projection, static `position`, no attached script), no UI nodes, no environment/crop/miracle content.

**Scope gate: PASS, independently confirmed.**

## 2. Read-model detachment — VERIFIED

Read `world_view_builder.gd` and `world_view_state.gd` in full (not excerpts).

- `WorldViewBuilder.build(snapshot: Dictionary)` takes a plain `Dictionary` (never a live `WorldSession`), reads only the fields it needs, and constructs an entirely new `data` Dictionary — it never writes back into `snapshot`/`world`/`spatial`.
- The whitelist matches Document 86 exactly: `world_id`, `tick`, island dimensions/origin, ordered sites (`site_id`/`site_type`/center/radius/tags), ordered entities (`entity_id`/`x_cm`/`z_cm`/`site_id`/`state`/`kind` + **only** `alive` for villagers or **only** `object_type` for world objects). No raw ledger, belief, memory, need, career, or household field is projected.
- `WorldViewState._init()` deep-copies its input; every public accessor (`snapshot()`, `entities()`, `sites()`) returns a fresh `duplicate(true)`. There is no code path that returns a live reference.

The adversarial `test_projection()` in `tests/phase1a2.gd` (read in full) goes well beyond checking the happy path: it mutates the returned view's nested dictionaries/arrays *and* the original source snapshot *and* the live session after projection, and confirms the view's material digest and the live session are unaffected in every case. It also injects `hidden_objective_fact`, `private_fact`, and a fake `beliefs` array containing a sentinel string into the source and confirms (a) the projected digest is unchanged and (b) the sentinel string never appears anywhere in the serialized view — a genuine leak test, not a shape check.

**Detached completed-state boundary: PASS, independently confirmed.**

## 3. Stable projection — VERIFIED

`data.sites.sort_custom(... a.site_id < b.site_id)` and `data.entities.sort_custom(... a.entity_id < b.entity_id)` in the builder guarantee ascending order regardless of input order. `test_projection()` independently re-derives the same ordered digest from a deliberately reversed/shuffled equivalent source (`shuffled.world.spatial[field].reverse()` for sites/presences/objects, `shuffled.world.villagers.reverse()`), and checks every projected `x_cm`/`z_cm`/`site_id`/`state` against the corresponding authoritative record read directly from the session (`s.read_spatial(...)`, `s.read_human(...)`) — not against a second copy of the same projection logic. The 40-villager/3-object/4-site fixture is built through real production registration APIs (`register_island`, `register_site`, `register_spatial_presence`, `register_world_object` on a real `WorldSession`, itself built from the real `Scenario.create(40, 12)` meaning-pipeline fixture used throughout prior phases) — not hand-authored dictionaries.

**PASS, independently confirmed.**

## 4. Presentation authority separation — VERIFIED

Read `world_root.gd` in full. Centimeter-to-meter conversion (`/ 100.0`) occurs only inside `apply_view()` and the pool's `apply_entities()` — nowhere upstream. `apply_view()` never writes into the `WorldViewState` or any authoritative structure; it only mutates its own scene children and a private `_applied` cache (itself stored via `duplicate(true)`).

`test_refresh_and_pool()` independently confirms this by moving a pooled proxy's `position` to `(999,999,999)` directly and then checking that `s.snapshot() == before` and `world.applied_view() == displayed` and `view.snapshot() == displayed` all still hold — cosmetic drift has no path back into authoritative or completed-DTO state, and re-applying the accepted view overwrites the drift. No RNG, event, or persistence call appears anywhere in `presentation/`.

**Data-authoritative / graphics-nonauthoritative boundary: PASS, independently confirmed.**

## 5. Pool correctness — VERIFIED

Read `entity_visual_pool.gd` in full. `apply_entities()`:

1. Fully validates every input record's shape (`entity_id` positive int and non-duplicate, `kind`, `x_cm`/`z_cm` ints, `display` shape matching `kind`) **before** touching any pool state.
2. Computes required villager/world-object counts and preflights them against fixed pool capacity (50 villager / 8 object) **before** releasing or reassigning any existing proxy — matching the claimed capacity-preflight-before-mutation pattern exactly, the same atomic-candidate discipline established in earlier checkpoints.
3. Only after both checks pass does it release stale mappings and (re)assign proxies by sorted EntityId, correctly handling a kind change (release old proxy, reassign a correct-kind one) and reuse of released slots.
4. On any validation or capacity failure, returns `{"ok": false, ...}` immediately with zero mutation — no state is touched before the point of failure.

Proxy scene files (`villager_proxy.tscn`, `world_object_proxy.tscn`) contain no attached scripts — mesh nodes only — confirming no per-proxy simulation callback exists, independently of the pool script's own absence of `_process`/`_physics_process`.

`test_refresh_and_pool()` independently exercises: stable reapplication (identical mapping after reapplying the same view), entity removal (proxy released), released-slot reuse without pool growth, cosmetic-hide-cannot-free-a-slot, villager exhaustion (51 requested > 50 capacity, atomic rejection with the prior mapping/display fully intact), object exhaustion (same pattern), and five distinct malformed-input modes (duplicate id, float coordinate, unknown kind, null display, non-int radius on a site) — every one rejected with the prior mapping and prior applied view provably unchanged. I did not find a within-capacity request that fails unexpectedly, a silent drop, or an aliasing path.

**Pooling gate: PASS, independently confirmed.**

## 6. Atomic presentation refresh — VERIFIED (P1A2-QA-02)

`WorldRoot.apply_view()` structurally validates the incoming `WorldViewState.snapshot()` (types of `world_id`/`tick`/`sites`/`entities`/`island`, island-vs-empty-content consistency, per-site field types) *before* calling into the pool, and the pool call itself is checked (`if not result.ok: return result`) *before* any shell/site-marker mutation begins. Only after the pool succeeds does the code touch `_shell.visible` or rebuild site markers, and every value consumed in that rebuild (`site_id`, `center_x_cm`, `center_z_cm`, `radius_cm`) was already type-validated earlier in the same call. I did not find a reachable path where a malformed-but-internally-constructible `WorldViewState` passes validation and pool application yet still causes a mid-rebuild failure that leaves a partially-updated display — the shell-rebuild loop consumes only pre-validated integers and issues no fallible operation of its own. `test_refresh_and_pool()`'s five malformed-input cases and two exhaustion cases all independently confirm the previous display and previous `applied_view()` survive unchanged after a rejected `apply_view()` call.

This is presentation consistency, correctly distinct from authoritative atomicity (which was established and re-verified across every prior Phase 1A checkpoint and is untouched here).

**Disposition: PASS, independently confirmed — no reachable partial-refresh path found.**

## 7. Read-model trust boundary — VERIFIED (P1A2-QA-01)

`WorldViewBuilder.build()` performs no schema validation of its own; it assumes a completed, already-valid authoritative snapshot, consistent with Document 86 ("`WorldViewBuilder`... converts only data required by presentation... No scene access, frame timing, hidden state inference or authoritative writes" — validation is explicitly not its responsibility) and with ADR-004/ADR-018's authority separation.

I checked whether any normal production path could hand the builder a partially-mutated or invalid snapshot. `grep` across the entire tree (excluding `tests/`) found **no production caller of `WorldViewBuilder.build()` at all** in this checkpoint — it is invoked only from `tests/phase1a2.gd` and the evidence-capture script `tests/render_capture.gd`, both of which build a snapshot via `session.snapshot()` on a live `WorldSession`. Every `WorldSession` in this codebase reaches its live state only via the detached-candidate/commit registration pattern (validated before commit — independently traced and confirmed in the Phase 1A.1 audit) or via `restore_candidate()` (which runs the full validator chain including `SpatialSchema.validate()`, independently re-verified in the Phase 1A.1.1 delta verification). There is therefore no code path today, production or otherwise, that can hand the builder an unvalidated snapshot — the trust-boundary assumption is safe by construction, and the question is currently moot rather than merely "likely correct."

**Disposition: PASS — trust boundary is architecturally sound and, in this checkpoint, unreachable by any invalid input; raising a defect here would be speculative.**

## 8. Production scene and rendered evidence — VERIFIED

`render_capture.gd` (read in full) drives the actual production path — `presentation_scenario.gd` fixture (built via real registration APIs) → `WorldViewBuilder.build()` → `WorldRoot.instantiate()`/`apply_view()` → captured viewport texture — not a duplicate rendering implementation. It explicitly checks `RenderingServer.get_current_rendering_method() != "mobile"` and refuses to proceed otherwise, and prints `authority_unchanged=<session.snapshot() == before>` alongside the capture.

Both `render-test-output.txt` and `clean-render-test-output.txt` independently confirm: Godot 4.7.2 stable, Vulkan/Forward Mobile, AMD Radeon adapter, 1920×1440, `villagers=40 objects=3`, `view_digest=52dc8ce540a07256d1949840b2feba3784362553c637d7fa6b35e6ce25bdf2f9` (identical in both runs), `authority_unchanged=true`, `save_error=0`.

I independently hashed `production-scene.png`: `cf74f6d62743a11c94d0dd12324e5b75bb3f1923ee395e973884c28ba451a65d` — matches the receipt, `LEAN_PROVENANCE.md`, and `verification-summary.md` exactly.

I viewed the image directly. It shows a low-poly polygonal island with four distinct grouped clusters of ~10 small colored humanoid proxies each (40 total, matching the fixture), three gray stone-object proxies near the island's center, and a surrounding water plane — visually coherent and legible as a single population spread across a shared island, not a debug dump.

**Production scene/render evidence: PASS, independently confirmed.**

## 9. Experience gate (P1A2-QA-03) — VERIFIED

Judged strictly against the Phase 1A.2 bar Document 86 §9 sets ("basic visual legibility... a coherent world rather than a debug dump," explicitly not final art or interactivity). The capture meets this: island shape, population grouping by site, and object placement are all immediately readable at a glance. No camera control, selection, or interactivity is present or expected at this checkpoint.

**Disposition: PASS for the 1A.2-specific bar only; this is not an art-quality or usability judgment and should not be read as one for later checkpoints.**

## 10. Regression evidence — VERIFIED

Both `normal-test-output.txt` and `clean-export-test-output.txt` (read and independently counted in full) report identical results:

- `SUMMARY groups=46 checks=3623 failures=0` in both.
- `PHASE1A1_FLOOR groups=43 checks=3290 failures=0` (the accepted Phase 1A.1 floor) intact and printed at the correct point, before the three new groups.
- `BASELINE_FLOOR groups=37 checks=2848 failures=0` (Code Baseline 0.2 floor) intact.
- Zero warning/error lines in either log.
- The three additive groups — `P1A2 Detached projection and fidelity` (143 checks), `P1A2 Production refresh and pool` (166), `P1A2 Boundaries and production scene smoke` (24) — sum to exactly 333, and 3290 + 333 = 3623, matching `SUMMARY` exactly. (As in the prior Phase 1A.1.1 verification, individually-printed per-group counts undercount the harness's own totals by 1 in earlier phases due to a single top-level engine-version pin check outside any named group — this is pre-existing, unrelated to this delta, and does not affect this reconciliation since it was already baked into the carried-forward `PHASE1A1_FLOOR`/`3290` figure.)
- Cross-checked `verification-summary.md`'s full 46-row table column-by-column against both logs — every row matches, and no prior group's count changed from the accepted Phase 1A.1 candidate.
- Standard/stress meaning digests (`cbcc880b…`, `f3a7aebb…`) and spatial digests (`e26cd9b1…`, `c9c4705e…`) match the values I independently verified in the Phase 1A.1.1 session exactly — confirming the simulation/spatial layers this checkpoint sits on top of are genuinely untouched, not merely re-printed.
- The new `P1A2_VIEW`/`P1A2_POOL`/`P1A2_SCENE` digest and status lines are identical between normal and clean-export runs.

The additive tests exercise the actual production `world_view_builder.gd`/`world_view_state.gd`/`world_root.gd`/`entity_visual_pool.gd` code (confirmed by direct `preload()` of those exact paths at the top of `tests/phase1a2.gd`), not a duplicate/mocked implementation.

**Regression evidence: PASS, independently confirmed.**

## 11. Forward governance — VERIFIED untouched

Confirmed by the tree diff and direct hash: `domain/spatial/spatial_schema.gd` (Low L.2 grid-density item) and `persistence/snapshots/schema2_snapshot.gd` (Low L.1 historical dependency item) are byte-identical to the accepted Phase 1A.1 candidate — neither was opportunistically touched. `docs/baselines/PHASE0A_DEFERRED_ITEMS.md` (P0A-DEFER-001) is likewise unchanged (confirmed by the same tree diff finding no difference outside the files explicitly listed in §1). No historical utility/meaning formula or cadence file appears anywhere in the diff. The zero-current-BeliefRecord divine-subject reservation case is not referenced or touched by any file in this delta.

**Forward governance: PASS.**

## Findings

**None.** No Critical, High, Medium, or blocking Low finding was identified.

### Polish (non-blocking, optional)

- **P.1** — `WorldRoot.apply_view()`'s island/site validation (lines 13–23) duplicates a small amount of structural checking that `EntityVisualPool.apply_entities()` already performs independently for entity records. This is defensible defense-in-depth given `WorldViewState` is `Dictionary`-backed and technically constructible by hand (as the tests themselves do, deliberately, to exercise rejection), but it is worth noting for a future checkpoint that this is where any additional read-model shape assumptions should also be validated if the DTO contract grows. Not a defect; no action required at 1A.2.

## Disposition of read-model trust boundary

**PASS.** `WorldViewBuilder` correctly relies on receiving an already-valid authoritative snapshot per Document 86's architecture, and no current production or test path can hand it an unvalidated one — every snapshot in this codebase reaches a `WorldSession` only through the validated detached-candidate/commit registration pattern or through `restore_candidate()`'s full validator chain, both independently confirmed in prior sessions. No defect.

## Disposition of atomic presentation refresh

**PASS.** `EntityVisualPool.apply_entities()` fully validates and capacity-preflights before any mutation; `WorldRoot.apply_view()` structurally validates the view and checks the pool result before any shell mutation begins. No reachable path leaves a partially-updated display on failure, independently confirmed by five malformed-input and two exhaustion test cases plus direct code tracing. This is presentation consistency, correctly distinguished from (and not a substitute for) authoritative atomicity, which remains untouched from prior checkpoints.

## Disposition of Experience gate

**PASS for the Phase 1A.2-specific bar** (basic visual legibility, a coherent presentation shell) only. The rendered capture is intentionally primitive but unambiguously legible: island shape, four population clusters, and three objects are all immediately readable. This disposition does not and should not extend to any later checkpoint's interactivity or art-quality bar.

## Missing tests/evidence

None identified. Coverage includes detachment/leak tests, stable-ordering under shuffled input, projection fidelity against live authoritative reads (not a second projection implementation), authority non-mutation across success/failure/malformed/exhaustion/cosmetic-tamper paths, pool reuse/removal/exhaustion, a dependency-boundary scan with a negative control, and a real production scene-instantiation smoke test plus rendered capture. Regression evidence (normal + clean-export, byte-verified export) is complete.

## Scope compliance

**PASS**, independently confirmed by direct recursive tree diff against the accepted Phase 1A.1 parent (not by trusting the receipt's file list) — the delta is confined to `presentation/` (entirely new), four new test/evidence files, one purely-additive modification to `tests/run.gd`, and the new `docs/baselines/phase1a2/` evidence folder. No authoritative, schema, migration, formula, cadence, UI/input/camera-control, renderer-decision, environment, or later-phase file changed.

## Seven-gate disposition

| Gate | Disposition |
|---|---|
| Logic | PASS |
| Compatibility | PASS — no authoritative/schema change; all prior digests and floors intact |
| Endurance | PASS for checkpoint scope — bounded bounded pools (50/8), prior simulation floors retained |
| Meaning | PASS/unaffected — whitelist projection confirmed not to expose hidden belief/ledger material (adversarial leak test) |
| Experience | PASS for the 1A.2-specific basic-legibility bar only |
| Scope | PASS — independently confirmed via direct tree diff, no unauthorized system entered |
| Explainability | N/A/unaffected — no WHY-relevant production behavior changed |

## Exact pre-acceptance action list

None. No corrective action is required before this checkpoint may be accepted.

## Conclusion

Phase 1A.2 may be accepted and Phase 1A.3 may then be authored by the chief-developer thread. This audit was performed in **lean mode**: full Git-object provenance (commit graph, tag ancestry, all 207 tracked-file byte identity, embedded-bundle identity) was independently verified by the chief-developer thread and not re-derived by Claude from a full bundle in this session. Everything else reported above — scope confinement, read-model detachment, stable projection, presentation authority separation, pool correctness, atomic refresh, the two chief-audit questions, rendered evidence, and regression counts — was independently re-derived by Claude from the supplied source, evidence files, and a genuine tree-level diff against the accepted Phase 1A.1 candidate this session independently cloned and verified in the prior Phase 1A.1.1 audit.
