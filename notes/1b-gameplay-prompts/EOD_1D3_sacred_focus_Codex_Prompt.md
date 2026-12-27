# Echoes of Divinity · 1D.3 · Recognition and sacred focus

See a small sacred place emerge when villagers’ individual histories support it.

Implement this checkpoint end to end when assigned. Deliver working Godot code, a playable result, tests and evidence. Stop after this checkpoint.

## Starting point and authority

- Repository [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Read applicable AGENTS.md files. Fetch remote refs and inspect the worktree. Do not overwrite local work.
- Parent **1D.2** on `gameplay/1d2-drought-silence`. Resolve the exact reviewed handoff SHA from its delivery record and compare with the remote head. Record the immutable SHA, test its smoke route and check ancestry. If the branch advanced, inspect the delta and use only a verified successor covering the prerequisite. If the prerequisite is missing, report the exact gap. Never substitute main silently.
- Use `gameplay/1d3-sacred-focus` in a clean, isolated worktree. Base the draft PR on the verified parent branch or its proven integrated successor. Reuse an existing matching feature branch safely. One writer at a time. Do not merge PR #2, edit main, repoint earlier PRs, force-push or change Android benchmark defaults.
- Read the Phase 1 Rev A package in `docs/design/phase1-design-baseline-revA/`, including 61 and 73–75. Focus on **66, 67, 68, 69, 70, 72, 75 §3**. Use main for design records absent from the branch. Consult the governing Phase 0 and 0B contracts for changed systems. Record material conflicts. These numbered substeps are a delivery plan under Document 74.
- The owner prioritizes isolated gameplay progress. A branch handoff is not formal phase acceptance. Retain the existing gates and review history. Defer Android/iOS exports, phone runs, profiling and optimization. Do not treat them as passed. No phase freeze, merge, release or expansion into the next task.

## Playable outcome

Follow how a local event became a story, how several people reached different judgments and, under suitable conditions, how they chose to gather stones at a particular place. A settlement without enough support must remain a valid outcome. The player can inspect the site and the people behind it.

## Build

1. Read each villager’s six-dimensional BeliefRecord toward the reserved player-god subject. Derive recognition and devotion separately in completed views. Count or weight them using a documented denominator and fixed rounding. Treat missing records correctly. Trust, fear, dependence and reverence retain their existing meanings. Never persist a second settlement belief truth.
2. Connect the existing DivineState reserve to a small, delayed, bounded presence benefit in the integrated scenario. Choose provisional integer tuning and show the exact formula, inputs, cadence, cap and carry behavior. Include no-belief and recognition-without-devotion examples. A cast grants no belief by itself. Avoid immediate refunds, runaway feedback, unlimited casts from pause, worship grinding or a starting deadlock. Preserve the original powers comparison profile.
3. Extend the executor narrowly for pray/attend_focus and construct_sacred_focus as supported by individual belief and evidence. Require several distinct eligible participants with real individual recognition and positive devotion or reverence under the configured rule, relevant transmission beyond the direct witnesses and a usable site. Attendance requires an existing valid destination. Recognition alone, a single enthusiast, elapsed time or a cast count must never suffice.
4. Model proposal, willingness, arrival, revalidation and one collective commit using the existing action and site machinery. Handle lost eligibility, departed actors, concurrent proposals and blocked space. Use a tiny abstract stone or wood contribution only where needed. Commit exactly one persistent, nonmovable, inspectable WorldObjectRecord with valid spatial presence, participant IDs, evidence anchors and actual construction cause. Use the existing allocator and object store. Keep a pending action from becoming a second focus on reload or retry.
5. Show the gathering, a modest original stone arrangement and later attendance through pooled, authored cues. On selection explain the supported chain from experience and reported story to participation. Show uncertainty when history is incomplete. Avoid a temple, a progress bar revealing a threshold, a build button or a universal conversion.

## Required worked fixture under Document 75 §3

Deliver a deterministic text record, executable fixture and replay instructions. Name the seed, tick sequence, participant count, identities, individual recognition, devotion and reverence values, exact configured thresholds, qualifying transmissions, witness/listener distinction, intent evidence, site and expected object. State which values are fixture inputs and which emerged. Demonstrate the actual object, location, cause and participants after a fresh reload. Supply one normal, unforced gameplay route separately. If only a fabricated belief fixture reaches construction, report the experience gap.

## Prove it

- Test one participant short, duplicate identity, one unit below each threshold, exact boundary, no secondary listener, unrelated rumor, defeated proposal, invalid site, conflicting proposals and post-commit retry. Document why every negative case fails. A no-focus settlement must keep working.
- Exercise zero and saturated reserve, distinct recognition and devotion totals, cooldowns, catch-up, pause, migration and a long repeated reward schedule. Compare the forecast from documented tuning with actual reserve deltas. Ensure inspection never changes the result.
- Save before quorum, during assembly, just before publication and after construction. Inject a partial failure and verify no ghost site, lost contribution or orphaned event. Restore and compare location, identity, collective evidence and continuation.
- Deliver a phase 1D walkthrough of ordinary life, silence, intervention, disagreement and possible focus. Include a product-owner play sheet and mark unperformed 30-minute device and experience checks pending.

**Stop here.** No institutional religion, alignment, priesthood, temple economy, construction framework, fear strategy or guarantees of worship.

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

Commit scoped files, push the named branch and check the remote SHA. Open or update a draft PR against the verified parent. If remote access fails, retain the local patch and handoff. Include a handoff for independent review. The next planned assignment is 1E.1 · Touch and discovery. Do not start it.
