# Echoes of Divinity · Codex build 1B.1 · The First Miracle

Deliver the first persistent, playable drought-and-rain experience. The player should be able to see the land drying, choose where and when to help, observe the consequences and try a different choice under identical conditions.

## Starting point

Start from preview/first-miracle, last verified at a0451fe34285a5d84412b768321250e283d5be8e, based on main at c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3. Use gameplay/1b1-drought-rain as the working branch and preview/first-miracle as the draft PR base if those refs remain current. Preserve the preview as a reproducible comparison.

Read game/preview/README.md, first_miracle.tscn, first_miracle.gd, fields.gd, valley.gd and test_miracle.gd. Run the preview and its tests first. The preview already supplies a working camera, field selection, three fields, rain effects, visual crop states and replay. Its field data and event history live outside the authoritative session. Closing that gap is the main engineering task.

## Project instructions for this assignment

Implement the build in https://github.com/mplepera-ai/EOD. Deliver working Godot code, a playable scene, tests and a reviewable branch. Take the work through verification and delivery. A design report alone does not complete the assignment.

The owner has prioritized gameplay and deferred hardware testing and optimization. Treat 1B.1 and 1B.2 as sequential gameplay development checkpoints on an isolated branch. Record the sequencing change in the branch notes. The existing Phase 1A.4 mobile gate and formal acceptance requirements remain open. Skip Pixel tests, Android exports, performance passes, and unrelated work on PR #2. Keep benchmark settings, main, and the audit and review branches intact. No release, merge, or phase sign-off is requested.

Fetch remote refs and read applicable AGENTS.md instructions. Check branch ancestry, recent gameplay work and local changes before editing. Use an isolated worktree if helpful. Read the current implementation and governing design records on main, especially docs/design/phase1-design-baseline-revA documents 62–66, 69, 70, 72–75. Use the existing architecture and project conventions. Preserve local edits. If a branch has advanced, inspect its changes and continue from the appropriate verified commit without overwriting concurrent work.

Use Godot 4.7.2 stable and the Mobile renderer. If the exact engine is unavailable, continue with compatible tooling and identify the version and outstanding verification. Keep simulation data independent of nodes, physics transforms and frame rate. Use signed integer-centimetre X/Z positions, exact integer IDs and fixed-point values. Reject floats, booleans and strings at integer boundaries. Use stable ordering, existing allocators, named RNG and the existing fixed tick. Do not change historical formulas, event order, retention, existing save semantics or the 40-villager population.

Preserve the existing gameplay shell, camera, inspection, time controls and touch support. Make the playable scene easy to open with F6 and a documented command from a clean checkout. Keep gameplay accessible without an APK. Verify the rendered scene if a display is available. Report visual checks as pending where only headless execution is possible.

Keep all valid playthrough choices meaningful. Do not force a miracle, grant belief on cast, issue direct villager orders, or script a shrine or universal response. Leave witness selection, rumor and individual interpretation to 1C. Leave general action execution and sacred focus to 1D. Preserve objective event data so those phases have a real history to consume.

## 1. Make the opening understandable without a tutorial

Open on the existing island with the settlement, windmill, three recognizable fields, water access and useful landmarks in view. Give West Ridge, Mill Field and East Meadow distinct silhouettes and initial moisture. Keep the warm low-poly palette, readable furrows and clear field boundaries. Make the dry spell legible through soil tone, crop height, leaf posture and ambient changes. Include non-colour cues. Keep developer counters out of the primary view.

A player can pause, speed up, pan, zoom, rotate, inspect a villager, select a plot and see the proposed rain footprint before spending anything. Keep the camera position and selected target stable after a tick. Avoid accidental casts when dragging, pinching, cancelling or touching a UI control. Confirm on a deliberate action and allow cancellation. Expose reserve, cooldown and a short reason when a command is unavailable.

## 2. Move the field model into the actual game

Implement a bounded deterministic environment model under the existing domain/simulation boundaries. Integrate it with WorldSession and a detached completed read model. Reuse working preview components. Remove duplicate mutable field authority from the playable scene. Camera, HUD, crop meshes, particles and replays must read the same committed state.

Use the existing island coordinate frame. Define stable cell and plot identities, soil moisture, crop state, stress exposure, severe-dryness duration and recovery progress. Specify boundary rounding and test negative coordinates and shared edges. Avoid introducing a second world-coordinate authority.

Use the preview as the initial tuning reference. Keep values configurable and document justified changes.

- Three plots of nine five-metre beds each, 27 beds total.
- A 72-tick dry spell, two initial showers and six ticks of cooldown.
- Rain adds up to 5,200 moisture units per affected cell with a 10,000 cap.
- Stress follows sustained dryness, severe exposure can permanently damage the crop, and recovery takes time. Preserve the preview's three, seven and five tick thresholds as the initial tuning.
- Preserve the existing dry-weather ordering, thresholds and starting moisture unless a documented playability change is justified.

Define when commands take effect relative to dry-weather updates. Processing a multi-tick advance must give the same result as single ticks with the same command schedule. Pausing freezes simulation time and cooldowns. Explicitly define casting while paused so one input produces at most one committed command.

## 3. Establish the shared miracle command path

Implement the smallest reusable DivineState and typed command/result boundary needed for rain. Reserve the player-god identity through the existing ID policy. Validate the command source, target, footprint, eligibility, available reserve and tick-based cooldown. Calculate the target once using stable integer cell geometry. The visible preview and committed footprint must agree.

Commit reserve cost, cooldown, moisture changes and objective events together. Rejected, duplicate or ineffective commands cannot consume reserve, IDs or RNG, modify state, append events or start VFX. Protect against repeated UI dispatch and a target becoming invalid before confirmation. Return actionable rejection information.

Record compact rainfall and material crop-transition events in the authoritative ledger. Carry tick, stable target references, changed values and relevant cause IDs. Do not emit a ledger event for every cell every tick. Avoid implying that anyone saw the miracle. A damaged bed may get wet but cannot return to life. Communicate the difference before spending rain.

## 4. Make the choice visible and persistent

Show localized falling rain, darkening soil, gradual crop recovery and permanent damage. The effect must stay inside the affected area. Make the result legible at normal play zoom. On inspection, explain a field's condition using actual recent changes and elapsed exposure. A farmer's knowledge must stay distinct from objective field information.

At the end of the dry spell, show what survived, what was damaged and how many showers the player used. Support replay from identical initial conditions and compare the last completed attempt. Silence is a valid outcome with no forced failure screen. Preserve the result until the player chooses to restart.

Inspect the actual schema before extending persistence. Use the established versioned migration and integrity path for incompatible changes. Preserve existing saves, event references, allocators and historical traces. Do not populate unrelated legacy worlds with scenario content. Save and restore the current spell, crop timers, field state, reserve, cooldown, command bookkeeping and causal references. Exercise real disk saves through the existing service. Provide a development save/load test path without exposing a general Resume feature.

## 5. Prove gameplay and compatibility

- Run silence, early rescue, late rescue, repeated targeting, delayed intervention and two different fields from the same seed. Explain outcome differences from the resulting state. The preview references are 0, 9 and 18 surviving beds for silence, one timely shower and two timely showers on different plots. Verify these through simulation, never by setting result totals.
- Test empty reserve, cooldown boundaries, wrong types, invalid targets, out-of-bounds positions, saturated cells, unaffected neighbours, rejected publication, cancellation and retry. Preserve world, ledger, IDs, RNG and resource state on rejection.
- Test saves before rain, immediately after rain, during recovery and after damage. Compare restored and uninterrupted worlds through the end, including event ordering, resource use and RNG state.
- Replay identical commands with pause, normal speed, fast speed and different frame schedules. Disable visual effects and prove that results stay identical.
- Use production input and scene paths to test selection, footprint, camera gestures, one cast per confirmation, inspection, result display and replay. Where possible, provide normal-play images of the opening, drought, rain and recovery.

A successful handoff lets a new player discover the drought, spend a limited shower deliberately and see a different harvest after replay. Stop this build at the rain loop. Record the exact tested parent for 1B.2, along with command, state and migration interfaces it should reuse.

## Delivery

Run the existing regression and migration suites relevant to this parent, the previous playable checks, and the new tests. Use the real scene and application commands for integration tests. Compare against the starting branch under the same settings. Distinguish the known Android launcher assertion from gameplay results. Require expected completion markers, clean logs and accurate exit statuses. Preserve negative controls, report unexpected errors and correct regressions within scope. Never weaken existing assertions or replace expected digests to hide a divergence.

Record exact parent and final commit identities, engine version, launch command, a short playthrough, test commands, actual counts, results, visual evidence where available, design decisions, and limitations. Include compact reproducible evidence. Keep caches, runtime directories, credentials and build products out of Git.

Commit the changes, push the feature branch and verify its remote head. Open or update its draft PR against the specified parent. Do not merge. End with the branch, commit, PR link, how to play, what the player can do, outstanding issues and the next bounded assignment. If remote access fails, preserve a usable local patch and clear reproduction steps.
