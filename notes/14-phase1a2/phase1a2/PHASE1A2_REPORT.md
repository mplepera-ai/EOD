# Phase 1A.2 presentation implementation report

Document 87 only, governed by Documents 85/86 and frozen Phase 1 Design Baseline 0.1. The repository was restored by cloning the supplied accepted full-history bundle, verifying HEAD and `checkpoint-phase1a1-accepted` at `5cd85bdf57811fcfbc2e78ba9dbecd495ac8ae18`, then creating `feature/phase1a2-presentation`. The external receipt supplies the final commit and package hashes.

## Completed presentation boundary

`presentation/read_models/world_view_builder.gd` projects one completed authoritative snapshot into `WorldViewState`. It copies only world/tick provenance, island display dimensions/origin, ordered site display fields, and spatially present entity records. Villager display adds only alive status; object display adds only object type. Their positions, site membership and state come exclusively from accepted schema-3 presences. Unlocated villagers remain unrendered. The builder has no scene/session/ledger access and does not mutate its input.

`world_view_state.gd` is RefCounted, owns a deep copy and exposes further deep copies from snapshot/entity/site reads. Collections sort by stable IDs before the completed view is published. Its material digest uses sorted-key JSON over display data only. It retains no live authoritative references, raw events, beliefs, memories, needs, traits or hidden facts.

`presentation/world/world_root.tscn` is the production scene, with `world_root.gd`, the handcrafted island shell, an EntityVisualPool, one fixed orthographic Camera3D, a directional light and a world environment. WorldRoot takes a complete detached view at each refresh. Only presentation adapters convert centimeters to meters at 100 cm per scene unit. The shell scales to the island X/Z dimensions. Integer site positions/radii become non-interactive display markers. No transforms write back to authoritative state.

`presentation/entities/entity_visual_pool.gd` preallocates 50 villager and 8 world-object proxies from the actual production PackedScenes. A deterministic EntityId-to-proxy ownership map preserves existing assignments; released slots are reused in fixed slot order. Ownership is independent of cosmetic visibility, so hiding a proxy cannot cause double allocation. Successful refresh restores positions/visibility/display material. Proxy scenes are inert primitive geometry with no scripts or per-entity process callbacks.

All incoming entity identities/types and both pool capacities are checked before any proxy changes. Exhaustion returns an explicit `pool_exhausted` result with required/capacity counts; the previously applied WorldRoot view and mapping remain intact. The bounded capacity is intentional checkpoint behavior, not a silent truncation or an accepted future scaling policy.

## Production scene and authored evidence fixture

The shell uses repository-owned built-in low-poly geometry: a faceted grassy island, sand shoreline and flat water plane. Four simple ground markers make the site's population groups legible. The fixture supplies 40 villagers and three stone objects through existing accepted registration APIs. The island spans approximately the configured 160 by 160 meters. Alive villagers use muted ID-stable cloth colors; inactive bodies use a muted material, and object type selects a generic stone/other display material.

The fixture is in `tests/fixtures/presentation_scenario.gd`: deterministic input setup only, with no parallel simulation implementation. Tests and the rendered capture instantiate the same production WorldRoot, builder, DTO and pool. Presentation source has no dependency on test fixtures. WorldRoot is intentionally an injected-view scene; it does not invent an authoritative session when opened on its own. The reproducible capture launcher supplies the accepted authoritative fixture.

`production-scene.png` is a real 1920 by 1440 capture from the production WorldRoot under Godot 4.7.2 **Mobile**, Vulkan, on the available AMD Radeon graphics adapter. Visual inspection confirms the island silhouette, shoreline, four groups of ten distinct villager proxies and three central objects are visible. The image contains no debug dump or UI. Capture metadata confirms the view digest equals headless projection evidence and that the full authoritative snapshot is unchanged.

This is basic visual-legibility evidence for review, not a product-owner acceptance claim or the Phase 1A.4 renderer capability/performance decision. No reference-device/FPS/thermal claim is made.

## Verification

The original 43 groups / 3,290 checks run unchanged before additive Phase 1A.2 assertions; the original 37-group / 2,848-check floor remains. Only additive wiring is added to `tests/run.gd`; all other accepted tests and every accepted authoritative production/configuration file remain byte-identical. Normal and fresh clean-export totals, group counts and material digests are recorded in `verification-summary.md`, with full engine logs.

New tests use production code to prove nested DTO/source/session copy isolation; hidden-field exclusion; shuffled equivalent source ordering; exact 40-villager/three-object projection fidelity; centimeter-to-meter fidelity; idempotent application and stable mappings; no mutation of the full authoritative snapshot; removal/reuse of bounded proxy slots; atomic, explicit exhaustion for both pools; malformed display rejection; visibility drift without slot aliasing; inert proxies; generic empty-world refresh; production-scene smoke; and forbidden reverse presentation dependencies with a negative control. The capture additionally checks the actual rendering method, visible entity counts, view digest, output image and authoritative non-mutation.

`tests/render.ps1` validates the pinned engine, isolates user data, runs the production-scene capture through `tests/render_capture.gd`, and rejects warnings/errors or a failed capture. Run it with Godot, Capture, Log, RuntimeRoot and CertificateBundle parameters, as with the existing headless runner. The output PNG path should be in an existing directory. The capture intentionally quits after a few rendered frames; no player input or controls are implemented.

## Integrity and stop boundary

`source-diff.patch`, `changed-files.txt`, `repository-tree.txt`, `integrity-and-lineage.txt` and `clean-export-integrity.txt` record the exact delta, frozen manifests, accepted tag objects, prior source hashes and clean-source provenance. Original dispatch is retained as `dispatch.zip`. Render and final package hashes are recorded in verification/receipt evidence.

No accepted schema, migration, spatial semantics, allocation, save behavior, utility/meaning formula, cadence or engine/renderer configuration changes. No camera controller, input actions, touch/selection/inspection/WHY UI, time controls, environment simulation, miracle, DivineState, witness/rumor/candidate change, movement, pathfinding, action execution, Resume or renderer capability gate is implemented. Historical schema-2 dependencies, future grid density, zero-current-belief divine-subject binding, P0A-DEFER-001 and formula compatibility remain untouched.

Stop for chief-developer review before Phase 1A.3. No new acceptance tag is created and Document 88 is not executed.
