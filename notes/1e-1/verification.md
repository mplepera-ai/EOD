# 1E.1 · Engineering and verification record

[Guide and screenshots](README.md) · [Audit assignment](review.md) · [Setup and refs](evidence/setup.txt) · [Cross-check](evidence/check.txt)

## Baseline and scope

- Sole parent and draft base `fix/1d3-3a-scenario-checkpoints` at `78be78bef9000a1a8fa5826aa676a671aeaab4b8`. Implementation `56fc6b7a1598a069bbc9b7e32a8ebd97f26d7a58` on `gameplay/1e1-touch-discovery-port`. Later commits contain tests and delivery records only. The game tree hash is `32b0137d23c7d52090cba3532c9d4fb5e7e5d43c`.
- Fetched origin. Checked worktrees and outstanding edits, left the existing checkouts alone and created a separate worktree. No applicable AGENTS.md was found. Verified the #9 → #11 → #12 → #13 → corrected parent ancestry. Inspected the full five-file delta from #9 `71b7832bd48e8c072a1bbeeb8b7012a705fe6078` to #10 `e2d20e8817d31e60788e9af316e5213f9694d02d`. Reproduced the failure on a byte-checked donor overlay in scratch. No merge or edits to either source branch.
- Assignment, review, probe and original brief at docs commit `e8c0adc18ade80317fa280f67f163a7e0607fc6d`. Consulted Phase 1 Rev A 61–63, 65–66 and 70–75 alongside the Phase 0 and 0B boundaries. The port assignment supersedes the older branch plan and release-to-cast interaction. Drag release previews. Only Confirm issues a command. Owner approval of 1D remains a separate integration gate.
- The unchanged seed 910003 Focus world has 40 villagers. Detached inspection and the existing WorldSession quote and cast path retain strict integer IDs, centimetres, costs, cooldowns, RNG and causal history. No simulation, persistence, comparison scene, Android launcher, project setting, new slot, service, asset import or gameplay formula changes.

| Added file under game | Responsibility |
| --- | --- |
| [preview/touch_discovery.tscn](../../game/preview/touch_discovery.tscn) | Unchanged donor scene wiring with the existing world root. |
| [preview/touch_discovery.gd](../../game/preview/touch_discovery.gd) | Inherits Sacred Focus. Composes the opening camera, low-poly paths, pond reeds, sunlight and movement cues. Owns player modes, inspection, overlay preferences, checkpoint notices and the aiming hold. |
| [presentation/interaction/discovery_pointer.gd](../../game/presentation/interaction/discovery_pointer.gd) | Tracks contacts through release, blocks synthetic duplicates and competing inputs, clears pressed feedback and avoids redrawing a detached scene after Replay. |
| [presentation/ui/discovery_hud.gd](../../game/presentation/ui/discovery_hud.gd) | One shared layout for paint and hits, measured labels, distinct action shapes, dedicated time and reserve rectangles, modal and worker input restrictions. |
| [preview/discovery_capture.gd](../../game/preview/discovery_capture.gd) | Rebuilds the prototype routes with an injected monotonic timestamp, bounded waits, live input and real disk restart. Cosmetic time is stepped separately. |

## Reproduction

Use a clean Linux git checkout containing the pinned refs and a working Vulkan display. The review run used Debian 13 x86_64, Xvfb at 1600×900×24, Godot 4.7.2.stable.official.ed1daf0bf with assertions, Vulkan Forward Mobile on Mesa llvmpipe. The executable SHA-256 is `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`. This is software desktop rendering. User profiles are isolated by HOME and XDG paths. Only the matching writer and reader for a route share data. Do not use a player's development directory for the fixtures.

```sh
git fetch origin
godot --version
python3 notes/1e-1/check.py
# New run including both complete D1 invocations and 30 minutes of real play
bash notes/1e-1/run.sh "$(mktemp -d)/verification"
# To run only the inherited candidate suite
python3 notes/1d3-3a/verify.py "$(mktemp -d)/verification"
```

[run.sh](run.sh) consolidates the commands for a serial rerun. During development the two D1 runs and restart checks were separate processes pinned to CPUs 1, 2 and 3. The display jobs shared the host with other checks. The display cap was 15 FPS with VSync off and dummy audio. The render harness used a shared Mesa shader cache after the initial smoke. Cold-start time and load vary. No frame-rate qualification is inferred. Each probe has a process timeout. [check.py](check.py) checks captured logs and comparisons, including terminal markers and engine errors even at exit zero. A missing endpoint, truncated trace or incomplete D1 run fails the check. Source archives can be played and checked offline. Full regeneration needs the git objects.

## Transfer checks

| Transition after 250 ms at 1×, then another 250 ms | Parent | Unchanged donor on parent | Port |
| --- | --- | --- | --- |
| Fast, F8 | [1.25, starts](evidence/logs/final-sacred_focus-Fast.log) | [2.0, swallowed](evidence/logs/before-touch_discovery-Fast.log) | [1.25, starts](evidence/logs/final-touch_discovery-Fast.log) |
| Pause, F7 | [0.25, starts](evidence/logs/final-sacred_focus-Pause.log) | [0.0, swallowed](evidence/logs/before-touch_discovery-Pause.log) | [0.25, starts](evidence/logs/final-touch_discovery-Pause.log) |

The old direct speed writes charged the interval at the new rate. The port goes through the inherited speed method. While a preview itself changes rate, a narrowly scoped guard prevents the inherited power handler from cancelling the quote. Only a held rate is resumed. Explicit player changes discard the hold. [Clock tests](evidence/logs/clock.log) cover both views, focus and suspension gates, queued speed taps, pause, fractional debt, rejected advance and retry, cap, held confirmation, invalid targets and resize during a pending release. The actual scene uses its one inherited PlayClock.

F7/F8 dispatch the inherited key handler once on non-echo key-down. The visible HUD mirrors progress while world commands, speed and replay are locked. The camera is available. Inspection, aim and hold are dismissed at checkpoint entry, even if a load fails. Success publishes the verified replacement paused and clears old visual effects. Failure preserves the current world and balance.

- [Interactive worker test](evidence/logs/checkpoints.log) counted seven dispatch attempts including a deliberate thread refusal. It exercised repeats and echo, progress alongside the camera pad, missing save and refusal with 0.25 tick retained, save, backup restore, continuation and save, second restore, and stale completion. A valid Drought primary beside a Focus backup restored exactly tick 12. After playing to 24 and saving, the backup bytes were identical. Truncating the new primary to 40 bytes restored that same Focus digest again. A late worker could not replace the newer tick-13 revision.
- [Rendered parent worker](evidence/logs/inherited-worker.log) and [shutdown](evidence/logs/shutdown.log) exercised the inherited gates and joined an active writer before verifying its file. [Profile enumeration](evidence/logs/profiles.log) checks all eight scene routes and fails on an unregistered preview scene. Focus and Drought require matching slots and EODZ storage. Rain uses plain JSON in dry_spell. The interactive scene uses the inherited CheckpointJob. Foreign-file replay, temporary-file treatment and generic test paths remain unchanged.

## Actions, layout and meaning

| Power | Example refused target | Successful cast in its route | Cost |
| --- | --- | --- | --- |
| Rain | Outside a plot | West Ridge, 9 beds | 2 |
| Grow | Outside a plot or fully grown | 9 recovering beds | 1 |
| Heal | Empty ground | Villager 9 | 2 |
| Move | Stone out of reach | Stone 66, both input paths | 1 |
| Sign | Outside island | Light lasting 4 ticks | 1 |

[Actions](evidence/logs/actions.log), [Grow](evidence/logs/grow.log), [Rain](evidence/logs/normal.log) and [edge input](evidence/logs/edges.log) compare complete snapshots before and after invalid and declined aims. Each accepted action checks cost, serial, single command, cooldown and receipt. STATE rows include both RNG hashes and event counts. A second Rain was rejected on cooldown. Separately, a valid tick-12 Sign quote was submitted after a revision advanced to 13. The stale request changed nothing and the panel reported the rejection. Tests include a low-reserve alternative, camera interruption, modal and panel ownership, contested confirmation, emulated clicks, interrupted dragging, movement with a selected villager, camera bounds, replay confirmation and retained preferences.

Tested 640×360, 832×468, 960×432 with a simulated 864×408 safe area, 1024×768 and 1280×720. Hit checks cover 48×48 minimums, intersections, safe bounds, measured text, centers and near-corners. The [late route](evidence/logs/late.log) checks tick 1800 at 832×468. Both text sizes show the full +1734 s label, separate 5 / 5 reserve, recognition 6 and devotion 4, and a ready Rain card.

[Silence](evidence/logs/silence.log) reached tick 68 with no commands, no cairn and 479 events. [Rain](evidence/logs/meaning.log) at paused tick 20 led to object 105 at tick 56, event 486, builders 6, 12 and 13. At 60 the cards preserve 7 telling 6, 6 hearing from 7, 12 seeing rain and later hearing a tentative report from 13. Inspecting them and the cairn left the snapshot unchanged. The rendered [comparison cards](evidence/logs/paired.log) agree. The world retains the protected service sites.

[Parent](evidence/logs/reference.log) and port agree at rain ticks 20, 24, 32, 56, 60, 68 and 108, and silence through 68. The [fresh process](evidence/logs/normal-restart.log), normal, orbit, inset, small, tablet, hints-off and reduced-motion routes agree at 20, 24 and 32. ROUTE rows compare the full canonical snapshot including IDs, ledger, RNG and spell. No divergence at any compared point. The checks are at sampled boundaries, with no claim of a per-tick hash for every frame.

## Real-time rendering

The [live driver](live.gd) uses viewport events, the original monotonic source and post-draw callbacks. The tick callback times the same single WorldSession advance. No fixed FPS clock or injected delay. Opening setup and six paused warm-up frames precede the measurement. The final screenshot and serialization follow it. Each F row gives frame number, elapsed microseconds, draw gap in microseconds, committed tick, pending ticks, steps, simulation microseconds, last commit time in microseconds, credited microseconds, catch-up flag and visible catch-up flag. Every frame checks the four-step cap and accounted credit. The first deadline draw and final commit are separate observations.

| Run | First draw at or beyond nominal deadline | Final committed tick and draw | Visible delays |
| --- | --- | --- | --- |
| [1×, 832×468](evidence/logs/desktop.log) | 1800.192151 s, tick 1799 plus 0.946541 pending | Tick 1800 committed at 1800.415033 s, drawn at 1800.971774 s on frame 9086 | 167 draw gaps ≥500 ms, longest 1.252076 s. Zero running catch-up frames. |
| [Fast, 960×540](evidence/logs/fast.log) | 27.084888 s, tick 104 plus 0.771503 pending | Tick 108 committed at 27.617401 s, drawn at 28.201684 s on frame 39 | 35 gaps ≥500 ms, longest 1.289010 s. Three running catch-up frames, all visibly indicated. |

These are scripted software renders on a busy host. The Fast trace in particular was visibly uneven. A draw gap is the measured interval between post-draw callbacks, not a human latency assessment. The 1× clock credited 0.074379 s during scene setup. The automatic hold used 0.052108 s of paused time beyond warm-up. No application-inactive time occurred. Sampling again on Pause retained 1.006278 ticks at 1× and 5.029167 at Fast, including the last draw interval. [The 1× endpoint](evidence/pics/desktop/endpoint.png) shows the queued second. [Fast](evidence/pics/fast/endpoint.png) finished with the same tick-108 state as the parent's silence route.

At 1×, Rain was selected, aimed and confirmed at 20.188545 s (78.851 ms spent dispatching the sequence). The driver inspected villager 12 at 60.301084 s (5.278 ms), then 105 at 600.316099 s (7.486 ms) and 1080.862725 s (25.671 ms). It dismissed each card six ticks later. These are synchronous input calls. The driver never waits for a human. The final state contained 5,741 events, 12 of 27 surviving beds, reserve 5/5, recognition 6 and devotion 4. The full canonical SHA-256 `197c6705a27f8e9186e0fc9d40f20f7544ff77a60b597a227405cc6af1d5bcf6` matches the injected run and preserved Focus rain oracle.

## Regression record

[Parent transcript](evidence/logs/parent.log) · [Port transcript](evidence/logs/port.log) · [Parent raw logs](evidence/d1-parent/) · [Port raw logs](evidence/d1-port/) · [Startup](evidence/logs/startup.log)

- Each fresh Linux D1 run executed the 11 focused suites, 1,367 checks with zero failures. Historical gameplay had 5,177 checks in 56 groups with zero failures in the disposable gameplay configuration. The committed benchmark had the expected single launcher failure and exit 1 in both runs. The extra 14 checks since 1B.2 were already present in the verified parent. No drift from that parent. Clean rendered smoke tests used [Sacred Focus](evidence/logs/smoke.log) and [Touch and Discovery](evidence/logs/smoke-port.log).
- Focus and Drought, each with silence and rain, matched all seven reference rows at 56, 108, 300, 600, 1080, 1800 and 1812 on write and in a separate reader. All six 12-tick continuation pairs per route matched, including between parent and port. Comparisons cover state, event order, next ID, edges, memory, RNG, cards and explanations. Scenario forgery, readback, failed publication, storage and recovery cases passed.
- In the Focus rain bracket the last accepted save at 4223 was 16,774,119 decoded bytes. Stored length was 530,176 bytes on the parent and 530,173 on the port. The encoded envelope includes save-time metadata. Canonical state and continuation are the comparison keys. Tick 4224 exceeded the unchanged 16 MiB decoded ceiling. The refusal preserved the last good primary and the live world. At tick 4236 live and restored continuations agreed. See [write](evidence/d1-port/limit-write.log) and [read](evidence/d1-port/limit-read.log).
- All 25 restart records matched the archived reference files byte for byte in [1C.1](evidence/restart-1c1/), [1C.2](evidence/restart-1c2/), [1D.1](evidence/restart-1d1/), [1D.2](evidence/restart-1d2/) and [1D.3](evidence/restart-1d3/). The assertion scan covered 155 scripts. [Startup](evidence/startup/) checked all eight profiles, fallback, explicit failure and retry in working, clean and assertion-suppressed copies. Placement covered five services, 20 probes and four forgeries. Paired cards and allocation checks passed.
- Twelve capture processes performed 44,575 checks, including repeated layout and hit tests. This count depends on the controls present on each screen. It is separate from the gameplay suite. [Clock](clock.gd) recorded 3,174 checks, [edges](edges.gd) 17,691, [worker](worker.gd) 3,261 and [meaning](meaning.gd) 3,996. The separate [registration probe](profiles.gd) covered eight preview scenes. There is no unchanged prototype count target because the old timing loop bypassed the live clock.
- During development a detached redraw after Replay raised an engine error at exit zero. The final pointer check prevents it. Two harness corrections set the headless root dimensions explicitly and checked wrapped worker messages across painted lines. The final logs are clean outside the documented benchmark exception. The before-probe failures are preserved as diagnostic values.

## Seven gates

| Gate | Evidence and status |
| --- | --- |
| Logic | Automated pass. Atomic previews, validations, cooldowns, single dispatch, held time and failed advances covered. |
| Compatibility | Linux checks passed. Protected development slots, generic Rain, restart and recovery retained. Windows replacement remains unqualified. |
| Endurance | Desktop script and storage bracket passed. The decoded ceiling remains. Archive design and performance work are deferred. |
| Meaning | Automated pass. Silence, intervention, histories, attribution and linked explanations matched. |
| Experience | Scripted input, layout and render checks passed with the documented stalls. Blind play and owner acceptance remain open. |
| Scope | Five additive game files and notes only. No hardware testing, 1E.2, player Resume, merge or unrelated edits. |
| Explainability | Cards, visible reasons, logs, reproduction and audit tasks provided. Independent review pending. |

Stop for independent review. Integration requires the owner's separate acceptance of 1D.
