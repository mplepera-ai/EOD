# Echoes of Divinity · 1E.1 · Touch and Discovery

## Assignment for Codex

When dispatched, deliver a playable desktop Godot build of Touch and Discovery on the verified 1D.3.3a island. Port the five-file prototype from PR #10 into a fresh branch, correct its integration problems, test the combined experience, open a separate draft PR and stop for independent review. Owner play of 1D may run in parallel. No acceptance or merge is implied.

**Player outcome.** Within the opening minute, a new player should be able to notice a struggling field, inspect someone nearby and decide whether to help. Make it equally easy to put the power away and see how the villagers respond. Keep the story discoverable. The game should never tell the player which religious response an action will produce.

## 1. Pin the three revisions

| Purpose | Remote branch | Exact SHA |
|---|---|---|
| Sole parent and draft PR base | `fix/1d3-3a-scenario-checkpoints` | `78be78bef9000a1a8fa5826aa676a671aeaab4b8` |
| Read-only donor, [#10](https://github.com/mplepera-ai/EOD/pull/10) | `gameplay/1e1-touch-discovery` | `e2d20e8817d31e60788e9af316e5213f9694d02d` |
| Donor's original parent, #9 | `gameplay/1d3-sacred-focus` | `71b7832bd48e8c072a1bbeeb8b7012a705fe6078` |

Work in [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Inspect applicable AGENTS.md files, existing worktrees and uncommitted files. Fetch origin. Verify the pins and the ancestry of #9 through #11, #12, #13 and 1D.3.3a. Record the D1 runner result and a parent scene smoke test. If a reference has changed, identify the exact delta before choosing a successor. Do not silently switch to main or the old #9 base.

Use a fresh isolated worktree and branch `gameplay/1e1-touch-discovery-port` from the corrected parent. If a previous attempt exists, inspect it and protect its work. Keep #10 at its pinned SHA. No merges, force pushes, changes to existing drafts or edits to main. Read the [chief review and diagnostic](Review_1D_3_3a.md) and [original player brief](../EOD_1E1_touch_discovery_Codex_Prompt.md) on the docs branch. This assignment supersedes its starting point, branch reuse instructions and historical test counts. Retain the player outcomes, original game rules and design authority. Consult the Phase 1 Rev A design baseline on main, especially 61–63, 65–66 and 70–75.

Inspect the complete donor delta before bringing files across.

```sh
git diff --name-status 71b7832bd48e8c072a1bbeeb8b7012a705fe6078 e2d20e8817d31e60788e9af316e5213f9694d02d -- game
```

- `game/presentation/interaction/discovery_pointer.gd`
- `game/presentation/ui/discovery_hud.gd`
- `game/preview/discovery_capture.gd`
- `game/preview/touch_discovery.gd`
- `game/preview/touch_discovery.tscn`

These five files are the starting point. Adapt them deliberately. Add focused tests, reproducible capture tooling and delivery evidence under notes/1e-1. Limit any further production edits to necessary presentation connections and document each one. Preserve the existing scenes, comparison routes, Android benchmark default and project settings. Keep the 40-villager simulation, seed 910003, powers, causal records, reserve rules and costs, views, persistence formats and slot names unchanged. Use the existing Focus world and its protected development slot. No new scenario, save slot, tutorial campaign, gameplay system, player Resume, deep WHY interface, device optimization or 1E.2 implementation.

## 2. Resolve the transfer risks first

1. **Changing speed.** Reproduce the two failed credit cases from the [probe](review-1e1/port_check.gd) on the unchanged donor overlay. Replace direct runner speed writes in user controls, preview hold, Cancel, invalid targets, confirmation and error paths. Settle the elapsed interval at the old rate exactly once. Inspect inherited power cancellation before routing through the parent speed API. An automatic hold must preserve the selected power, preview and pending quote. Cancel restores only a rate the preview itself suspended. An explicit player pause must stay paused. Retain the four-step cap, debt, rejection retry, focus and suspension behavior. Never create a second clock.
2. **Keyboard and worker.** The prototype consumes all key presses and hides the inherited HUD. Route F7 and F8 exactly once to the inherited continuous checkpoint path. Keep Escape and touch cancellation predictable. Surface actual in-flight progress, failure, backup recovery, successful completion and the paused state in the visible HUD. Block commands, replay and speed changes while a worker owns a checkpoint. Camera movement remains available. Clear stale targets, inspection details, hold state and transient effects on successful replacement. Verify failed loads preserve the current world, selection policy and time debt. Preserve safe shutdown and stale-worker rejection. Never call generic SaveService directly for Focus or Drought.
3. **Clock-aware capture.** Replace the old test loop that calls `_process(delta)` expecting progress. Use the existing injectable PlayClock source in deterministic tests. Advance its timestamp explicitly, bound every wait and fail if progress stalls. Include a separate real-time rendered run. Keep render-only stepping separate from authoritative time. Any generic test save is supplementary. Prove real F7/F8 recovery in the interactive scene.
4. **Continuous profiles.** Add a compatibility test that covers the existing Focus and Drought slot rules, compression and scene routing. A future scenario addition should expose any missing registration. Preserve Rain's generic slot. Leave full replay of a foreign file and temporary-file handling unchanged.

## 3. Make the island easy to read and control

- Compose an opening view with an active village, readable wheat, paths and water. Show drying, tending, carrying, rain and recovery through the existing world and legible movement. Keep unrelated HUD elements out of the focal area. Do not add fictitious tasks or reactions to explain the simulation.
- Keep time, Pause, Fast, reserve, catch-up and the selected action legible. Distinguish recognition and devotion. Give each of Rain, Grow, Heal, Move and Sign a distinct silhouette, short label, cost, availability and cooldown. Give a concise reason for an invalid action and, when appropriate, an affordable alternative. Avoid hidden predictions. Feedback must remain understandable without color or animation.
- Inspection should maintain identity while villagers move. Allow the player to switch among crowded targets, return to the world and dismiss any panel. Preserve pan, pinch, orbit, rotation lock, sensitivity, home view, mouse alternatives and practical one-handed controls.
- Separate navigation, inspection, aiming, destination selection, dragging, confirmation, cancellation and modal input. Support Move through both two taps and a drag. Release stages the destination. **Only Confirm spends reserve or commits a command.** Prevent duplicate mouse emulation, click-through, accidental commands on pinch release and stale targets. The same deliberate input must issue at most one validated command.
- Keep hints contextual, dismissible and optional. Make help revisitable. Preserve large text, reduced motion and preferences across Replay without putting presentation state into world authority. No forced cast or scripted revelation. Preserve corrected witness attribution and protected meal, rest, water, field and clearing sites.
- Solve the short-screen header collision in the new view. At 832×468, test the long post-drought time label and reserve at tick 1800 while Rain is available, in both text sizes. Verify all controls by hit test as well as screenshots. Keep the comparison scene untouched unless a shared presentation fix is essential.

## 4. Prove the result

Use Godot `4.7.2.stable.official.ed1daf0bf` with assertions and the Mobile renderer. Record executable hash, OS, renderer and display. Use throwaway worlds and separate empty user-data directories. Never run corruption or interrupted-write probes against a player's profile.

| Area | Required evidence |
|---|---|
| Clock | On both views, 250 ms at 1× followed by 250 ms at Fast credits 1.25 ticks. The same transition to Pause credits 0.25. Test fractional debt, preview/cancel, explicit pause, focus loss, suspension, restart, rejected advance, queued taps and four-tick catch-up. |
| Checkpoint | Real viewport F7/F8 events start exactly one worker. Verify progress and final notices, save and reload, fresh-process continuation, repeated keys, stale completion, cancellation and no lost debt on failure. With a valid Drought primary and Focus backup, restore Focus, continue, save, corrupt the new primary and recover the correct backup again. Use a disposable fixture. |
| Powers | For each power record invalid, declined and successful cases. Check world state, RNG, reserve, events, serial, cooldown and visible feedback. Interleave competing gestures, screen resize, panel presses and synthetic mouse events. Exercise a genuinely stale quote separately from a cooldown rejection. |
| Layout | Test 640×360 usable as the prototype floor, 832×468, 960×432 with an inset 864×408 area, 1024×768 tablet and 1280×720. Include large text, motion reduction, hints off, modal panels, crowds and edges. Check the prototype's 48×48 minimum action target, safe insets, clipping and dismissal. |
| Meaning | Compare silence through 68 with no player commands and no cairn against a paused West Ridge rain cast at tick 20. Verify object 105, cause 486 and builders 6/12/13 at tick 56. Check the direct basis and later report for villager 12, and the 7-to-6 story. |
| Determinism | Compare the same legal inputs on parent and port with camera, hints and accessibility variations. Repeat a real disk restart and compare authoritative snapshots, RNG, IDs, event order, linked evidence and continuation. Record any first divergent tick. |
| Experience | Exercise the actual scene at 1× and Fast. Run a 30-minute 1× scripted session and distinguish committed ticks from drawn frames. Record visible stalls, catch-up, input timing, waits and final state. Separate human owner play from automation. |

Use a fresh Linux output directory for the inherited [D1 runner](https://github.com/mplepera-ai/EOD/blob/78be78bef9000a1a8fa5826aa676a671aeaab4b8/notes/1d3-3a/verify.py).

```sh
godot --version
python3 notes/1d3-3a/verify.py "$(mktemp -d)/verification"
godot --path game --rendering-method mobile --resolution 1280x720 res://preview/touch_discovery.tscn
```

Require D1_VERIFIED, 1,367 focused checks and 5,177 historical gameplay checks with zero failures, and only the known launcher failure in the unchanged benchmark. Preserve all four reference matrices, continued worlds, the 4223/4224 Focus rain bracket, readback and fault cases. Repeat the five inherited restart sets, startup checks, protected placement, paired cards and rendered worker probes. Rebuild #10's capture coverage against the corrected clock. Report actual counts and explain drift. Do not copy prior counts into evidence. Check exit status, terminal markers, timeouts, assertions and engine errors. Keep missing evidence open.

## 5. Deliver and stop

Provide a playable source checkout, a short play guide, the exact parent and implementation SHA, file rationale, commands, raw results, representative screenshots and a summary of what remains unverified. Include opening, inspected villager, invalid aim, Move preview, rain, silence, post-drought reserve, worker progress and backup recovery. Report Logic, Compatibility, Endurance, Meaning, Experience, Scope and Explainability separately. Give a first-time player a short blind task if available and keep honest human observations distinct from scripted evidence.

Push the new branch and open a separate draft PR against `fix/1d3-3a-scenario-checkpoints`. If that base is unavailable, preserve the tested branch and report the exact issue. Do not target #10, change its history, or integrate into main. Include an independent audit assignment and stop. Owner acceptance of 1D remains required before integration. Hardware work, Windows replacement qualification and the archive design remain deferred.
