# Echoes of Divinity · 1D.2 · Drought and silence

Let the village attempt its own rescue, then compare silence with early and late intervention.

Implement this checkpoint end to end when assigned. Deliver working Godot code, a playable result, tests and evidence. Stop after this checkpoint.

## Starting point and authority

- Repository [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Read applicable AGENTS.md files. Fetch remote refs and inspect the worktree. Do not overwrite local work.
- Parent **1D.1** on `gameplay/1d1-working-settlement`. Resolve the exact reviewed handoff SHA from its delivery record and compare with the remote head. Record the immutable SHA, test its smoke route and check ancestry. If the branch advanced, inspect the delta and use only a verified successor covering the prerequisite. If the prerequisite is missing, report the exact gap. Never substitute main silently.
- Use `gameplay/1d2-drought-silence` in a clean, isolated worktree. Base the draft PR on the verified parent branch or its proven integrated successor. Reuse an existing matching feature branch safely. One writer at a time. Do not merge PR #2, edit main, repoint earlier PRs, force-push or change Android benchmark defaults.
- Read the Phase 1 Rev A package in `docs/design/phase1-design-baseline-revA/`, including 61 and 73–75. Focus on **62, 64, 66, 67, 69, 70**. Use main for design records absent from the branch. Consult the governing Phase 0 and 0B contracts for changed systems. Record material conflicts. These numbered substeps are a delivery plan under Document 74.
- The owner prioritizes isolated gameplay progress. A branch handoff is not formal phase acceptance. Retain the existing gates and review history. Defer Android/iOS exports, phone runs, profiling and optimization. Do not treat them as passed. No phase freeze, merge, release or expansion into the next task.

## Playable outcome

Let the island face drought without help. Some people should try to protect fields while others continue daily tasks. Replay the same world with timely rain and then late rain. Each route must have a readable consequence and remain playable after the first harvest comparison.

## Build

1. Use one scenario built from the 1B fields, 1C knowledge and 1D.1 execution. Preserve the original 72-tick benchmark for gameplay comparison in its own existing scenarios. For the integrated scene, define a bounded initial dry spell and a stable post-spell simulation. Keep the settlement alive and inspectable after the first outcome. Do not freeze autonomous activity or end the game at the old preview timer.
2. Establish a normal opening, falling moisture, material crop stress, crisis and aftermath. Use measured physical conditions and observed evidence to drive decisions. Derive descriptive stage labels from the world when helpful. Never switch belief, awareness or shrine state by scenario time. Keep one island, 40 villagers, authored homes, field sites, water point, commons and wilderness edge. Use the existing moisture, damage, recovery and irreversible-loss rules.
3. Add only tend_crops and fetch_water / water_crops through the executor. Use legitimate local information and feasible contexts, then preserve the current selection formula. Model a small finite water allowance, travel, reservation or pickup, delivery and lawful cancellation. Account for every unit. Define integer caps, when a unit is spent, and what happens on interruption, a simultaneous request for the last unit, rain arriving during travel or a plot already lost. Keep quantities provisional and configuration-backed.
4. Tending helps only where moisture permits. Water changes the same cell model used by rain. Author the smallest safe extension to the existing physical validation and reconstruction so it recognizes labor, divine casts and weather as distinct causes. A person watering a plot cannot spend divine reserve or automatically be interpreted as a miracle. Preserve effective changes and compact material event groups.
5. Show the problem through soil, silhouettes, drooping crops, movement to the water point and local conversation cues. Let people keep eating, resting and discussing stress. Maintain visible effects for all five powers and late choices wherever physically valid. Give clear feedback when an intervention can no longer reverse damage. Keep player agency open through silence and avoid a mission checklist.
6. Offer a nonblocking aftermath view comparing actual outcomes with the player's previous completed attempt if available. Display observable consequences such as surviving beds, water deliveries and people helped. Keep private reactions in inspection. Restart through the real initialization path and isolate past-run summaries from current authority.

## Prove it

- Run a matching-seed matrix covering silence, early local rain, late rain after irreversible damage, repeat targeting, rain plus growth and a tradeoff involving healing. Include Move and Sign smoke controls. Record timing, plot states, reserve, water accounting, actions, claim reach and a post-drought observation. Do not assume self-help produces the old preview harvest count.
- Show a natural silence run with at least one completed practical response, continued needs and an understandable limitation. Show that a meaningful physical difference persists after timely help. No automatic rescue, guaranteed loss or forced belief.
- Verify conservation for depleted and partially used supply, failure between pickup and delivery, duplicate delivery, same-tick rain and two contenders. Validate the boundary between recoverable and lost crops. Save in transit, at a material transition and after the dry spell. Compare canonical continuation and absence of double spending.
- Supply a replay script, timing table and three matched camera captures from normal play. If the opening or drought is unreadable, adjust authored conditions or visual cues with recorded evidence while preserving protected simulation rules.

**Stop after the playable drought loop.** No focus construction, generic jobs, trade, economy, full hydrology, scripted rescue, game-over or mandatory rains.

## Shared engineering and delivery requirements

Change only the systems named above, their narrow session, persistence and presentation connections, focused tests and checkpoint documentation. Keep unrelated changes out of the diff.

- Godot 4.7.2 stable, GDScript and Mobile renderer. Keep the handcrafted island, 40 persistent villagers, pooled visual proxies and detached completed views. No per-villager simulation callbacks, physics authority, direct player orders or separate simulation in a test or UI.
- Keep WorldSession as the command boundary. Use strict integer IDs and centimetres, stable iteration, named RNG, fixed ticks and ordered causal records. Reject invalid numeric types including booleans and decimal IDs. Failed commands leave world, reserve, events, RNG, timers and indexes unchanged. Preserve the original utility, scoring and belief formulas. Document any required ADR instead of bypassing it.
- Extend snapshots only where needed. Verify the old envelope and semantics, migrate a detached copy, validate, re-sign with the shared helper and publish atomically. Retain historical fixtures, rain-only and five-power profiles. Keep scene nodes, mutable aliases, cosmetic events and future knowledge out of saved authority.
- Run the parent’s actual tests plus new cases. Starting 1B.2 evidence reported 26 preview, 115 rain, 32 decision, 372 powers and 9 input checks. These are a reference minimum, not a substitute for the immediate parent’s floor. Reproduce and explain any count drift. From the repository root run the following and all subsequent parent suites.

```sh
godot --version
for suite in preview/test_miracle tests/dry_spell tests/decision_commit tests/powers tests/power_input tests/run; do
  godot --headless --path game --script "res://$suite.gd" --quit-after 600
  printf '%s exit=%s\n' "$suite" "$?"
done
```

The loop collects statuses only. Use isolated user data, an independent timeout, complete logs, required terminal summaries and explicit failure detection. Treat assertions, missing completion, timeouts and script or engine errors as failures even after exit zero. Reproduce game/preview/README.md’s disposable gameplay configuration for tests/run.gd. At 1B.2 it reported 5,163 checks across 56 groups. The committed benchmark configuration had one expected gameplay-launcher assertion. Verify the exact condition on the parent, allow no new failure and never commit the temporary settings.

Run equivalent seeded inputs twice and across a real disk restart. Compare ordered event identities, relevant state, RNG, continuation and authoritative digests. Verify applicable user flows in the rendered production scene, including simulated touch. Label desktop, software rendering and real hardware distinctly. Report unavailable evidence as pending. Do not weaken tests, change golden data to mask drift or claim an unrun check.

Record a short handoff with the exact parent and candidate, changed paths and reasons, commands, expected and observed results, failures, screenshots where relevant, reproduction seed, scene path, how to play, assumptions and remaining risks. Assess Logic, Compatibility, Endurance, Meaning, Experience, Scope and Explainability separately. Keep the exact tested SHA in the PR or external receipt to avoid a self-referencing commit.

Commit scoped files, push the named branch and check the remote SHA. Open or update a draft PR against the verified parent. If remote access fails, retain the local patch and handoff. Include a handoff for independent review. The next planned assignment is 1D.3 · Recognition and sacred focus. Do not start it.
