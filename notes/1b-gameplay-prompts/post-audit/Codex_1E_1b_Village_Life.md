# Echoes of Divinity · 1E.1b · Village Life and Daily Routines

## Assignment

Implement one playable Godot checkpoint in [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Make the 40-person village worth watching before the player performs a miracle. Give more people useful things to do and make those activities understandable from the island view. Deliver the playable scene, tests, evidence, a Windows play guide and one draft PR. Stop for review.

The owner noticed that villagers considered a valley caretaker yet remained unsure whether one miracle was coincidence. Preserve that ambiguity. The other observation was particularly clear.

> There were a lot of villagers not doing anything

Read the [owner observations and reproducible activity probe](Owner_Observations_1E_1.md). This is the next proposed development pass before 1E.2. Sending this assignment authorizes isolated implementation only. No prior phase acceptance is implied.

## 1. Start from the right island

| Item | Required starting point |
|---|---|
| Parent | [Draft #14](https://github.com/mplepera-ai/EOD/pull/14) · `gameplay/1e1-touch-discovery-port` at `e9fa6552f42b059f3483ce630908e9f852abb69b` |
| Parent game tree | `32b0137d23c7d52090cba3532c9d4fb5e7e5d43c` |
| Integration branch seen at dispatch preparation | `develop` at `78be78bef9000a1a8fa5826aa676a671aeaab4b8` is the base of #14. It lacks Touch and Discovery at that pin. |
| New branch | `gameplay/1e1b-village-life` from the pinned #14 head |
| Engine | Godot `4.7.2.stable.official.ed1daf0bf` with assertions enabled for acceptance runs |
| Existing playable scene | `res://preview/touch_discovery.tscn` |
| Evidence | `notes/1e-1b/` in the new branch |

Fetch origin, read applicable AGENTS.md files, verify refs, the game tree and ancestry. Use a clean worktree and isolated game data. Preserve local changes. If #14 has landed, verify its exact ancestry and inspect the intervening diff before using the integrated successor. If a matching branch exists, inspect it and resume safely. Exclude the superseded #10 prototype and the separate mobile PR #2 from the starting point. Never silently substitute main, an older develop build or an unreviewed revision.

Read the Phase 1 Rev A baseline under `docs/design/phase1-design-baseline-revA/`, especially 61–65, 67–70 and 73–75, and applicable Phase 0/0B contracts and ADRs. Use main for design files absent from the candidate. Read the settlement, drought, sacred focus and touch briefs, the 1D.3.2 architecture decision, D1 checkpoint rules and `notes/1e-1/{README,verification,V1}.md`. The [queue](../README.md) and [activity probe](play-1e1/activity.gd) live on `origin/docs/1b-gameplay-prompts`. Resolve references there without merging documentation into the feature branch. Record material conflicts and stay within the approved design.

## 2. Establish the starting behavior

Before edits, run the original scene with 40 villagers for the first 120 simulation seconds at 1×. Compare silence with exactly one West Ridge Rain cast at paused tick 20, then resume. Use the same initial conditions, camera and inputs for parent and candidate. Repeat on the pinned engine. Earlier headless 4.8 results are comparison hints only.

| Prior observation | Silence | One Rain |
|---|---:|---:|
| No sampled horizontal displacement during 120 seconds | 25 | 23 |
| Of those, only home or idle activity labels | 14 | 12 |
| Mean number explicitly labelled idle per sample | 27.62 | 26.71 |
| Eligible for the household meal/rest routine | 12 | 12 |
| Samples with no measured horizontal movement | 54 | 39 |

Both traces had all 40 cards reporting idle at tick 20. Some stationary villagers had real conversations. Separate lack of opportunity, blocked work, idle selection, legitimate still activity, missing animation and misleading labels. Do not infer inactivity from position alone.

Inspect `settlement_routine.gd` including on_lane, prepare, offers, open, reserve and step, `field_response.gd`, `story_exchange.gd`, `sacred_focus.gd`, `human_maintenance.gd`, `utility_selector.gd`, the inspection view builder and the inherited preview animation chain. Trace how the opening lanes, pressure initialization, 12-tick decision cadence, service windows, site capacity and competing offers affect who gets work. Explain why anyone repeatedly loses access. Avoid blindly removing the lane check, which also protects routes past cottages.

## 3. Build the smallest complete living village

First demonstrate one new opportunity from need through choice, travel, visible work, completion and a verified reload. Then extend it across households in this same delivery. Use one shared production path.

### Daily routines and fair access

- Give every living villager a feasible opportunity to participate over time, subject to their needs, capacity, location and existing rules. Remove permanent exclusion caused solely by spawn row or ID in the new behavior. A person may choose to stay home.
- Stagger departures and returns across households. Preserve the authoritative decision cadence and need formulas. Use deterministic service availability, safe approach points, fair rotation or bounded reservations to avoid synchronized bursts. Explain tie breaking and show how a previously blocked actor gets a future chance.
- Protect meal tables, mats, doors, crop access, the pond, stones and the clearing. Use authored walkable waypoints and existing spatial rules. Avoid walking through buildings, overlapping work positions, teleporting, indefinite queues and effects applied from home. Release reservations on interruption, cancellation, invalidation and departure.
- Keep rest purposeful. Show why someone is resting, waiting for a place or genuinely free. Do not create artificial hunger, fatigue, emergencies, or endless errands to hit a quota.

### Work, company and local response

Deliver visible examples in all four groups below. Use retained evidence and existing mechanics first.

| Group | Player should see | Simulation must support |
|---|---|---|
| Household life | A person leaves home, eats or rests, then returns. Another household starts later. | Actual need, eligible destination, available space, arrival and one bounded benefit. |
| Fields and water | A person notices trouble, heads to the pond, carries a bucket or tends a bed. Others can continue their own work. | Local evidence, legal route, finite water, viable crop, distinct reservation and actual outcome. |
| Social life | Neighbors meet, face one another, exchange a gesture and continue their day. Two people can react differently to the same event. | Valid partner, proximity, availability and an actual exchange. A casual meeting must never manufacture a miracle report. |
| Belief and response | Someone may look toward a witnessed change, later tell someone, or join an existing sacred activity when justified. | Real observation, memory, report or earned decision. No universal knowledge, scripted worship or forced cairn. |

Add at least one useful, repeatable ordinary chore for people otherwise stuck at home, including when there is no miracle. Prefer a bounded task such as checking a gate or field access, tending an eligible plot, or preparing an existing shared work area. Bind it to a real local condition and a completion consequence such as a recorded inspection result or the next justified service opportunity. Give it an end and a reason not to repeat immediately. No fictitious inventory or invisible production rewards.

If further variety fits the same tested mechanism, consider collecting existing supplies, maintaining a cottage, gathering at the pond, quiet recreation or looking after an existing sacred place. Treat planting, harvesting, wood gathering, repairs and offerings as possible extensions only where the world contains genuine resources, conditions and consequences. Leave unsupported systems documented for later. No new economy, crafting tree, player-issued jobs, full day/night simulation, forced work roster, combat or unrestricted navigation system.

### Make the result readable without opening cards

At the opening camera distance, a player should be able to follow several independent small stories. Use distinct destinations, purposeful posture, direction, carried objects, pauses at arrival and visible completion. Show a bucket leaving the water source, a worker bending toward a crop and a listener turning toward a speaker where supported. Keep props aligned with hands and remove them at the right moment. Avoid synchronized loops, permanent overhead icons, repetitive speech bubbles and wandering solely for movement.

Use existing pooled proxies, stable IDs and current art direction. Check correct feet, paths, silhouettes, scale and occlusion at normal zoom. A still person can be visibly eating, praying or listening. Use a readable static pose or prop in reduced motion. Never allow animation, selected cards or camera movement to change the authoritative simulation.

Keep inspection concise. Show the truthful current phase, destination, immediate reason or missing opportunity when known. Distinguish a past conversation from one happening now. Preserve accurate claims about who saw something and who heard about it. Do not implement the full 1E.2 explanation browser here.

## 4. Protect existing gameplay, saves and evidence

This pass can change where people are and therefore who witnesses an event. Treat this as a simulation change. Document the compatibility choice before modifying authority.

- Keep the original Touch and Discovery route and prior worlds reproducible. Prefer a separately launchable `res://preview/village_life.tscn` inheriting the reviewed interface and backed by an explicit, persisted, validated rules revision or scenario for new worlds. Use existing session, runner, transaction, checkpoint and rendering services. Keep legacy semantics for prior saves. No duplicate simulation loop or shadow world.
- If the new scenario needs a dedicated development slot, isolate it from Focus, Drought and Rain. Carry D1 through profile registration, storage, compression, validation, restoration, UI routing and tests. Reject a mismatched write before I/O. Never select or rotate a foreign generation. Preserve a good backup through failed replacement. Keep generic slots unchanged. No silent reinterpretation, weakening of validation, destructive migration or raising save limits.
- Permit only the smallest new typed action, state, validation and save changes necessary for real work. Document each addition. Use the existing utility and maintenance path with explicit decision, actor, target, timing, resource, reservation and cause. Bind execution to the latest valid intent and apply each effect once. Reject invalid proposals atomically. Ensure deterministic ordering, existing RNG ownership, historical validation and fresh-process continuation. Avoid per-frame history scans and per-tick idle or decorative events.
- Preserve touch and mouse input, Pause, 1×, 4×, preview holds, single Confirm, cancellation, all five powers, queued time, focus handling, Replay, F7/F8, accessibility and protected placement. Move cannot strand a worker or permanently block a household. Rain during a water trip must trigger a coherent completion, cancellation or reassessment without duplicate benefit.
- Keep existing golden files, probes and archives immutable. Preserve the legacy 1,367 targeted and 5,177 historical gameplay regression floors and the single known benchmark launcher assertion. If an inventory test intentionally notices new registration, add explicit coverage and document the delta. Never relax its protection. Verify the old revision against its existing oracle and the new one against independent runs. Report the first expected divergence with a cause and investigate every unexplained difference.

## 5. Measure meaningful participation

Use a read-only observer outside gameplay. Sample each villager once per simulation second on both routes. Retain the whole first 120 seconds including startup. Also report 121–600 and a longer continuous run to identify repetition or starvation.

Classify one primary state per person per sample with clear precedence. Separate productive work, purposeful travel, active social exchange, eating, genuine rest, sacred activity, waiting, blocked, idle and unknown. Cross-check displayed states against decisions and completed events. A reservation alone, a past report, aimless walking, a generic idle animation and a waiting label do not count as engagement.

**Design target:** 60–75% of the 40 villagers visibly engaged on average during active village life, approximately 24–30 people. This is a tuning goal, not a fixed occupancy rule or an automatic acceptance threshold. Report the measured full-window figure even if it misses. Do not invent waking hours or omit quiet periods. Report sleep/rest separately and show the engagement rate with and without rest. Require improvement in both routes over the measured parent.

| Acceptance question | Evidence |
|---|---|
| Has widespread inactivity improved? | Compare baseline and candidate per route. Report average and peak idle counts, longest uninterrupted idle spells, unique participants, completed tasks by household, blocked retries and all-idle intervals. Require fewer villagers spending the full opening at home with no meaningful activity, and fewer idle person-seconds on both routes. |
| Is opportunity fair? | Show access for all four households and formerly excluded spawn rows. Identify anyone still inactive for 120 seconds and trace why. Demonstrate contention followed by service or a justified alternate choice. |
| Can a viewer tell what is happening? | Record uninterrupted normal-speed footage with cards closed and the same camera before and after. Include a representative still sequence if capture is unavailable. Trace visible examples to their actual records. Keep human readability pending until someone plays. |
| Does the village remain believable? | Compare silence, rain and repeated intervention. Show local variation, a person with no knowledge, and uncertainty where justified. No command may guarantee belief or an identical response from everyone. |

## 6. Verification and delivery

1. Run new unit and production integration tests for competing claims, fair tie resolution, no feasible task, stale or interrupted jobs, route safety, blocked destinations, repeated selection, cleanup, access changes after Move or Rain, and failed transactions. Check that animation cannot generate actions or memories.
2. Run the inherited [1E.1a verification](https://github.com/mplepera-ai/EOD/blob/e9fa6552f42b059f3483ce630908e9f852abb69b/notes/1e-1/V1.md) on its supported baseline and verify legacy behavior on the candidate. Include clock, worker, backup, forged saves, exact Fast endpoints, startup without assertion side effects and restart checks. Keep archived Fast references separate from fresh parent-generated controls. Preserve the original Focus rain checkpoint boundary 4223/4224 and continuation at 4236 on the legacy rules. Measure the new route's save growth and refusal behavior separately.
3. On the candidate compare matched runs with and without inspection and camera activity and across speeds at identical committed ticks. Include silence and West Ridge rain at tick 20. Capture 20, 56, 108, 300, 600 and 1800 plus fresh-process saves during travel, service, conversation and contention. Compare authoritative state, reservations, event order, RNG, IDs, memories and continuation. Test malformed jobs, foreign slots, a failed rename, safe refusal and backup recovery. Show no duplicated effect after reload.
4. Reproduce the original legacy example where rain leads to cairn 105 at tick 56 via event 486 and villagers 6, 12 and 13. For the new behavior follow actual witnesses and resulting decisions. Do not hardcode those identities, events or outcomes into the new village.
5. Run a 30-minute desktop session at 1× and a Fast sample. Distinguish elapsed, admitted, committed and drawn time. Exercise real viewport input. Check 640×360, 832×468, 1280×720 and tablet, both text sizes, safe insets, crowded selection, reduced motion and checkpoint progress. Include genuine rendered evidence of the opening, chores, social interaction, drought response, quiet time and a natural interruption. Label engine, renderer and limitations. No invented passes.
6. Deliver a short Windows play guide with exact scene and F6 instructions, isolated saves and a blind task. Ask what the player saw people doing before touching the island, which person they followed and what changed after intervention. Do not seed the answer.
7. Commit code, tests, a changed-file rationale, a short rules and compatibility decision, exact reproduction commands, before/after metrics, representative evidence, known issues and an independent audit assignment. Report Logic, Compatibility, Endurance, Meaning, Experience, Scope and Explainability separately. Record parent, implementation, final SHA, game tree and test totals. Identify missing evidence and any target missed.
8. Push the new branch and open one draft PR against `gameplay/1e1-touch-discovery-port` while #14 remains open, or its verified integrated successor if it has landed. Keep main, develop, #14, #2 and all other branches untouched. No force-push, merge, release, phone export, hardware qualification or optimization campaign. Stop for independent review and owner play. Do not start 1E.2.
