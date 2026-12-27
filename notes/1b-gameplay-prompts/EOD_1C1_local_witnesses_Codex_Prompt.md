# Echoes of Divinity · 1C.1 · Local witnesses

See who actually noticed a miracle and why two witnesses can disagree.

Implement this checkpoint end to end when assigned. Deliver working Godot code, a playable result, tests and evidence. Stop after this checkpoint.

## Starting point and authority

- Repository [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Read applicable AGENTS.md files. Fetch remote refs and inspect the worktree. Do not overwrite local work.
- Parent **1B.2** on `gameplay/1b2-divine-powers` at `d44d8624b1fe76add592626ef09b6f63d56211e0` ([PR #4](https://github.com/mplepera-ai/EOD/pull/4)). Review game/preview/POWERS.md and launch with `godot --path game res://preview/divine_powers.tscn` before editing. Record the immutable SHA, test its smoke route and check ancestry. If the branch advanced, inspect the delta and use only a verified successor covering the prerequisite. If the prerequisite is missing, report the exact gap. Never substitute main silently.
- Use `gameplay/1c1-local-witnesses` in a clean, isolated worktree. Base the draft PR on the verified parent branch or its proven integrated successor. Reuse an existing matching feature branch safely. One writer at a time. Do not merge PR #2, edit main, repoint earlier PRs, force-push or change Android benchmark defaults.
- Read the Phase 1 Rev A package in `docs/design/phase1-design-baseline-revA/`, including 61 and 73–75. Focus on **63, 66, 67, 70, 72**. Use main for design records absent from the branch. Consult the governing Phase 0 and 0B contracts for changed systems. Record material conflicts. These numbered substeps are a delivery plan under Document 74.
- The owner prioritizes isolated gameplay progress. A branch handoff is not formal phase acceptance. Retain the existing gates and review history. Defer Android/iOS exports, phone runs, profiling and optimization. Do not treat them as passed. No phase freeze, merge, release or expansion into the next task.

## Playable outcome

Pause over West Ridge, cast rain and watch the nearest eligible people react after the soil changes. Inspect one witness and a villager elsewhere. The first can remember a local shower. The second has no direct knowledge. Keep the rain-only and five-power scenes available as controls. Extend the integrated scene or introduce one thin scenario entry using the same WorldSession, island, powers, presentation and save services. Document the exact F6 path.

## Build

1. Trace one accepted cast from WorldSession.preview_power and cast_power to DrySpell, the island.spell records, presences, Phase 0B meaning services and detached views. Read game/preview/POWERS.md, especially its 1C boundary. Document the event, spatial and human update order. Use the authoritative location at the objective event tick, including when several events occur at the same paused tick. Capture the facts before a later move can change eligibility.
2. Consume only committed occurrences. Join each event to a sorted, deduplicated set of eligible observers using integer centimetres, an explicit radius boundary, event-specific salience, awareness and the permitted outdoor/site visibility rule. Configure and justify provisional values. Define which parts of a moving path or multi-cell footprint are actually perceptible. No camera visibility, physics query or visual transform may determine a witness. Zero quality leaves no observation, memory, belief or random draw.
3. Project a small, typed perception for each observer. Rain exposes local wetting and posture, growth a visible recovery, healing the apparent change to a person, movement the visible stone displacement, a sign the local light during its lifetime. Treat later crop changes separately from seeing the original intervention. Hide source-system tags, divine identity, serial, costs, private health, numeric soil values, causes, internal IDs that reveal provenance, RNG and unwitnessed parts of the event.
4. Implement the production candidate generator behind a narrow input boundary. Every candidate’s presence, subject, support, weights, valence and possible belief effects must derive from perceived facts, quality, that person's own traits and prior knowledge, explicitly public context and deterministic content. A villager may infer a possible divine explanation from accessible evidence. Do not import the hidden source as the answer. Include plausible mundane, uncertain and extraordinary readings where supported. Reuse the existing scorer and belief update rules.
5. Persist the ordered observation, interpretation, memory and resulting changes with valid references. Preserve direct evidence even when no belief dimension changes. Deduplicate repeated delivery and group one shower sensibly across nine beds. Make post-cast processing exactly once across save boundaries. A failed social step must leave either the complete prior state or a valid durable pending step with its original perception context. No half-written chain or double charge.
6. Give selected villagers a compact evidence line and local, short-lived attention cue driven by committed evidence. Keep disbelief and uncertainty legible. Do not label every head or announce settlement-wide knowledge. Save full WHY navigation for 1E.2.

## Prove it

- Supply one reproducible seed, cast tick, target and actual observer IDs for a high-quality witness, marginal witness and out-of-range control. Include boundary ±1 cm, occlusion or incompatible site, inside/outside, zero quality, moving observer, paused recast and expired sign. Cover all five powers and a rejected command.
- Hold permitted input constant and alter hidden source, private state and designer flags. Compare the complete normalized candidate catalog, scores and outcome. Show that changing legitimate perception or prior experience can affect interpretation. Reject a malformed catalog, unsupported attribution and cross-person private-memory reference.
- Save just before a cast, after the physical effect and at an available completed meaning boundary. If atomic, inject a save request inside the operation and prove it waits. Compare event order, per-person anchors, RNG and continuation with uninterrupted play. Rebuild a view repeatedly with no extra reactions.
- Deliver a short illustrated comparison, one causal trace and an eligibility table with exclusion reasons for reviewers. Keep these diagnostics out of ordinary play.

**Stop after direct perception.** No conversations, broad belief HUD, new action executor, automatic shrine or social reward on cast.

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

Commit scoped files, push the named branch and check the remote SHA. Open or update a draft PR against the verified parent. If remote access fails, retain the local patch and handoff. Include a handoff for independent review. The next planned assignment is 1C.2 · Stories travel. Do not start it.
