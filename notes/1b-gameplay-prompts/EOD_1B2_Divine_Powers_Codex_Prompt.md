# Echoes of Divinity · Codex build 1B.2 · Five divine powers

Expand the tested First Miracle rain loop into a playable set of five powers. The player should be able to choose between saving crops, helping a villager, moving a stone or making a sign. Make the cost of each choice clear and let the player see what actually changed.

## Starting point

Use the tested 1B.1 handoff commit from gameplay/1b1-drought-rain or its verified successor. Fetch the remote, inspect its handoff, run its smoke test and confirm that the authoritative rain command, field model, persistence and playable scene are present. Record the exact parent SHA. If 1B.1 is still only a preview or its required interfaces are missing, identify and finish the missing prerequisite in the 1B.1 workstream before building on it. Do not fork a second environment model.

Use gameplay/1b2-divine-powers as the working branch. Target its draft PR at the 1B.1 branch so the review shows the new changes. If 1B.1 has already been merged, use the verified integrated parent instead. Keep each build independently reviewable.

## Project instructions for this assignment

Implement the build in https://github.com/mplepera-ai/EOD. Deliver working Godot code, a playable scene, tests and a reviewable branch. Take the work through verification and delivery. A design report alone does not complete the assignment.

The owner has prioritized gameplay and deferred hardware testing and optimization. Treat 1B.1 and 1B.2 as sequential gameplay development checkpoints on an isolated branch. Record the sequencing change in the branch notes. The existing Phase 1A.4 mobile gate and formal acceptance requirements remain open. Skip Pixel tests, Android exports, performance passes, and unrelated work on PR #2. Keep benchmark settings, main, and the audit and review branches intact. No release, merge, or phase sign-off is requested.

Fetch remote refs and read applicable AGENTS.md instructions. Check branch ancestry, recent gameplay work and local changes before editing. Use an isolated worktree if helpful. Read the current implementation and governing design records on main, especially docs/design/phase1-design-baseline-revA documents 62–66, 69, 70, 72–75. Use the existing architecture and project conventions. Preserve local edits. If a branch has advanced, inspect its changes and continue from the appropriate verified commit without overwriting concurrent work.

Use Godot 4.7.2 stable and the Mobile renderer. If the exact engine is unavailable, continue with compatible tooling and identify the version and outstanding verification. Keep simulation data independent of nodes, physics transforms and frame rate. Use signed integer-centimetre X/Z positions, exact integer IDs and fixed-point values. Reject floats, booleans and strings at integer boundaries. Use stable ordering, existing allocators, named RNG and the existing fixed tick. Do not change historical formulas, event order, retention, existing save semantics or the 40-villager population.

Preserve the existing gameplay shell, camera, inspection, time controls and touch support. Make the playable scene easy to open with F6 and a documented command from a clean checkout. Keep gameplay accessible without an APK. Verify the rendered scene if a display is available. Report visual checks as pending where only headless execution is possible.

Keep all valid playthrough choices meaningful. Do not force a miracle, grant belief on cast, issue direct villager orders, or script a shrine or universal response. Leave witness selection, rumor and individual interpretation to 1C. Leave general action execution and sacred focus to 1D. Preserve objective event data so those phases have a real history to consume.

## 1. Resolve the decision consistency risk where relevant

PR #2 was reviewed separately on verify/pass-a6.1-mobile at 77c52aabf42df69ce5c3ab7b88910ecd8d42c697. Do not merge it as a shortcut. Test the actual gameplay parent for the following fault before introducing heal-driven state changes.

From the unchanged starting island, advance to tick 132. Give actor 6 a valid context with food available and all other options unavailable. Stage the normal mixed threshold and decision transaction at tick 144. Independently substitute the actor's prior idle intent and null for the new intent, keeping the eating decision in the ledger. On the reviewed branch, decision 87 was present while the old intent referenced decision 46. Both corruptions committed and produced an extra event by tick 156. Derive actual IDs from the fixture.

If reproduced, correct this in a focused commit with a failing-before test. For each actor, verify the final intent matches its last applicable staged decision, including owner, ID, selected action, target, start tick and scheduling metadata. Preserve valid unchanged intents when no decision is emitted. Cover multiple boundaries, interleaved actors, clean retry and continuation. A failed publication must leave the before-world untouched. If the gameplay parent already rejects these corruptions, retain evidence and avoid importing unrelated changes. Keep this correctness check separate from mobile optimization.

## 2. Make all five powers usable in the same scene

Extend the 1B.1 command boundary, DivineState, targeting, persistence and read models. Keep one source of truth for reserve, eligible targets, costs, cooldowns and effects. Use configurable integer balancing. Give the opening scenario enough reserve for several meaningful choices without requiring worship. Preserve the original rain-only fixture for comparison. Make all five powers testable across replays, including a valid healing target and an eligible movable object.

### Rain

Retain the existing physical effect, cooldown, footprint and crop recovery. Ensure the new power palette calls the same rain command. Prove existing rain and silence outcomes still work with the original settings.

### Encourage growth

Select a viable, sufficiently watered crop area. Advance a bounded amount of recovery or development. Show new shoots, lifted stalks or richer foliage tied to changed state. Reject unsuitable dry soil, permanently damaged crops and fully developed targets when no improvement is possible. Rain followed by growth should produce a visibly different recovery timeline from rain alone. Growth cannot create water or erase permanent damage.

### Minor healing

Select a living villager with a small, legitimate treatable condition. Use the actual health model and keep health urgency, needs and intent references consistent. Apply a bounded improvement, preserve unrelated needs and let ordinary simulation determine subsequent decisions. Make the change visible on inspection and with a brief local effect. Do not resurrect, create a complete medical system or silently fabricate injuries in existing saves.

### Move a small object

Select an eligible movable stone. Display the source, legal range and a destination preview. Validate the destination against the same spatial authority used for movement. Reject invalid land, forbidden overlap, out-of-range positions, immovable objects and no-op moves. Preserve the entity ID. Atomically update the object and spatial presence, including site membership where required. Ensure selection, inspection, subsequent queries and restoration all agree. Animate the committed movement without allowing physics or animation to choose the final position.

### Non-destructive sign

Place a brief, distinctive supernatural light at a valid island location. Record an objective, spatially located event with bounded duration and provenance. Give it a recognizable silhouette and fade. An expired sign must not replay as a fresh miracle after loading. A sign must have no direct crop, health, belief or devotion effect. Leave a usable event for the later witness system.

## 3. Design the interaction around the world

Build a compact power palette with distinct silhouettes and readable labels. Show current reserve, costs, readiness and cooldowns. Make the active power, valid targets, predicted physical footprint and cancel action clear. Inspecting an entity must remain possible without casting.

Use one predictable flow across mouse and touch. Choose a power, preview the target, then confirm or cancel. Movement has a source and destination step. Do not charge for preview. Switching powers, opening UI, pinching, dragging, cancelling, losing focus or reloading must clear stale targeting safely. Give short, precise rejection feedback such as “Soil too dry” or “Stone out of reach.”

Provide visible world feedback immediately after successful publication. Use distinct, bounded original effects that fit the low-poly island. Avoid obscuring the target with panels or full-screen flashes. Explain recent physical outcomes through inspection or a short history entry derived from real events. Never forecast hidden beliefs or label a sign as witnessed without evidence.

## 4. Protect simulation and saves

Validate every command at commit time, including exact data types, player authority, target existence, spatial eligibility, cooldown, balance and expected state. Use integer simulation ticks and one consistent rule for paused commands. Keep accepted commands ordered deterministically, including multiple commands at the same tick.

Apply costs, cooldowns, state changes and ledger events atomically. Reject stale or repeated requests without double spending. Preserve prior world and ledger identity, both allocators, random streams, event index and resource state on failure. Keep published nested records immutable. Presentation failure must not repeat a successfully committed command.

Persist all new authoritative fields under the established snapshot protocol. Test migration of 1B.1 and retained historical fixtures. Verify source integrity before conversion and validate the detached candidate before publication. Save/load cannot expose a partially applied miracle. Keep transient highlights, particles and camera animation outside authoritative history. Do not expose a Resume button without the project's required cold-start discovery mechanism.

## 5. Deliver a playable comparison

Provide a short repeatable playthrough on the same island with these possible choices.

1. Watch the dry spell without intervening and inspect the result.
2. Water a stressed plot, then encourage recovery. Compare it with rain alone.
3. Spend reserve on a villager instead of a second crop intervention. Show the competing consequence.
4. Move a stone, inspect its new position, save and reload.
5. Make a sign, inspect its history and verify no global belief change.

Use separate replays where reserve is insufficient. Keep the main experience open-ended. This is a tester route, not a compulsory mission sequence.

## 6. Required tests

- Exercise every power through the playable scene and the real command handler. Cover valid, invalid, wrong-type, edge, unavailable, stale, cancelled, duplicate, insufficient-reserve and cooldown cases.
- Verify exact costs, affected IDs and cells, unchanged neighbours, event facts, cause references, subsequent decisions and one effect per accepted command.
- Test two powers targeting the same area or actor in sequence. Confirm deterministic ordering and no partial commit after injected failure.
- Test save/load before and after each power, during cooldown, during recovery, after movement and after sign expiry. Compare canonical state, ordered events, typed latest causes, RNG draws and allocators against uninterrupted play.
- Check that changes in camera, visual effects, frame schedule and playback speed leave the authoritative replay unchanged. Exercise pan, pinch, rotate, select, confirm and cancel with the actual UI.
- Provide a concise matrix of the five powers showing the player action, committed effect, rejection case, feedback, persistence check and test result. Capture screenshots or a short gameplay recording if a rendered session is available.

Stop after five functional powers and the integrated player experience. The next handoff should identify precisely which committed facts Phase 1C may expose to a direct witness, which facts remain private, and where the later perception code should integrate. Leave social implementation to that checkpoint.

## Delivery

Run the existing regression and migration suites relevant to this parent, the previous playable checks, and the new tests. Use the real scene and application commands for integration tests. Compare against the starting branch under the same settings. Distinguish the known Android launcher assertion from gameplay results. Require expected completion markers, clean logs and accurate exit statuses. Preserve negative controls, report unexpected errors and correct regressions within scope. Never weaken existing assertions or replace expected digests to hide a divergence.

Record exact parent and final commit identities, engine version, launch command, a short playthrough, test commands, actual counts, results, visual evidence where available, design decisions, and limitations. Include compact reproducible evidence. Keep caches, runtime directories, credentials and build products out of Git.

Commit the changes, push the feature branch and verify its remote head. Open or update its draft PR against the specified parent. Do not merge. End with the branch, commit, PR link, how to play, what the player can do, outstanding issues and the next bounded assignment. If remote access fails, preserve a usable local patch and clear reproduction steps.
