# Echoes of Divinity · 1E.1 · Touch and discovery

Find trouble, inspect a villager and try or decline a miracle without a mandatory tutorial.

Implement this checkpoint end to end when assigned. Deliver working Godot code, a playable result, tests and evidence. Stop after this checkpoint.

## Starting point and authority

- Repository [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Read applicable AGENTS.md files. Fetch remote refs and inspect the worktree. Do not overwrite local work.
- Parent **1D.3** on `gameplay/1d3-sacred-focus`. Resolve the exact reviewed handoff SHA from its delivery record and compare with the remote head. Record the immutable SHA, test its smoke route and check ancestry. If the branch advanced, inspect the delta and use only a verified successor covering the prerequisite. If the prerequisite is missing, report the exact gap. Never substitute main silently.
- Use `gameplay/1e1-touch-discovery` in a clean, isolated worktree. Base the draft PR on the verified parent branch or its proven integrated successor. Reuse an existing matching feature branch safely. One writer at a time. Do not merge PR #2, edit main, repoint earlier PRs, force-push or change Android benchmark defaults.
- Read the Phase 1 Rev A package in `docs/design/phase1-design-baseline-revA/`, including 61 and 73–75. Focus on **62, 63, 65, 66, 71, 72**. Use main for design records absent from the branch. Consult the governing Phase 0 and 0B contracts for changed systems. Record material conflicts. These numbered substeps are a delivery plan under Document 74.
- The owner prioritizes isolated gameplay progress. A branch handoff is not formal phase acceptance. Retain the existing gates and review history. Defer Android/iOS exports, phone runs, profiling and optimization. Do not treat them as passed. No phase freeze, merge, release or expansion into the next task.

## Playable outcome

A new player can open the integrated island, find the struggling crops, inspect a person, aim and cancel a miracle, then choose whether to intervene. Another player can watch without touching anything. Neither should need debug controls or a tutorial that gives away the outcome.

## Build

1. Start from the continuous 1D island. Establish a coherent, restrained visual language using existing stylized terrain, settlement silhouettes and materials. Give the opening one clear focal area with visible routine movement and a route from the houses to the fields. Keep the island readable during normal work, drying, rain and recovery. Use the existing asset budget. Preserve the benchmark launcher and both preview scenes.
2. Build a compact touch-first HUD over the world. Give priority to pause, speed, reserve and selected action. Let five distinct power symbols expand to concise names, cost, availability and cooldown. Surface recognition and devotion separately without turning the scene into a statistics screen. Keep secondary detail behind selection. Make time and catch-up unmistakable when a panel is open.
3. Preserve bounded pan, pinch, orbit, rotation lock, sensitivity, stable entity selection and practical touch targets. Enlarge ambiguous hits using deterministic nearest eligible resolution and provide an escape from a crowded selection. Prevent touch-to-mouse emulation from submitting twice. Respect safe areas, text growth and varying aspect ratios. Keep one-handed alternatives to gestures where needed.
4. Define explicit input states for navigation, inspection, aiming, object destination, confirmation, cancellation and modal UI. Retain validated preview and confirm for casts. For Move support the existing two-step placement and a touch-friendly drag preview with an unambiguous release/confirmation policy. One deliberate gesture produces at most one command. Cancel on mode switch, stale target, lost focus or competing gesture. Never cast through a panel, on pinch release or on a synthetic follow-up click.
5. Let valid footprints, movement paths and local effects teach the powers. Communicate invalidity using shape, label and contrast. Use a short explanation grounded in the command result. Never forecast hidden recognition, gossip or a shrine. Show an affordable alternative without choosing it. Keep calm and reduced-motion feedback legible without relying on color alone.
6. Offer contextual hints only at points of confusion, such as discovering inspection, canceling an aim or understanding a dry field. Make them dismissible and optional, with a way to revisit controls. Keep preferences out of simulation authority. No compelled cast, quest arrow, forced pause sequence or mandatory tutorial dialogue.

## Prove it

- Exercise real viewport input for touch, mouse fallback, panel occlusion, competing gestures, interrupted drag, pause and stale preview. Show correct results for cancel, valid commit and invalid attempt for all five powers. Check reserve, command serial and event count as well as feedback.
- Exercise the smallest supported landscape viewport, a wide phone safe area and a tablet-sized view with large text. Include a 1280×720 comparison. Check hit boxes, no clipped text, reachable dismiss controls, no overlapping ribbons and a visible selected object. Record actual dimensions.
- Capture opening, drought, selected villager, invalid aim, successful rain, recovery and unobstructed silence. Compare the same authoritative route with hints disabled, reduced motion and alternate camera paths. Require identical simulation outcomes.
- Give a first-time reviewer a short blind route. Ask what is happening, what the controls do, how to decline and what changed. Record real observations or mark the test pending. Do not invent participant answers.

**Stop with usable world controls and onboarding.** Leave deep WHY to 1E.2 and player-facing Resume to 1E.3. No new power, content pack, marketing art, platform service or device campaign.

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

Commit scoped files, push the named branch and check the remote SHA. Open or update a draft PR against the verified parent. If remote access fails, retain the local patch and handoff. Include a handoff for independent review. The next planned assignment is 1E.2 · Why villagers act and believe. Do not start it.
