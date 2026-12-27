# Echoes of Divinity · 1F.1 · Software hardening

Reproduce the complete slice from a clean checkout and repair demonstrated software defects.

Implement this checkpoint end to end when assigned. Deliver working Godot code, a playable result, tests and evidence. Stop after this checkpoint.

## Starting point and authority

- Repository [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Read applicable AGENTS.md files. Fetch remote refs and inspect the worktree. Do not overwrite local work.
- Parent **1E.3** on `gameplay/1e3-save-resume`. Resolve the exact reviewed handoff SHA from its delivery record and compare with the remote head. Record the immutable SHA, test its smoke route and check ancestry. If the branch advanced, inspect the delta and use only a verified successor covering the prerequisite. If the prerequisite is missing, report the exact gap. Never substitute main silently.
- Use `verify/1f1-software-hardening` in a clean, isolated worktree. Base the draft PR on the verified parent branch or its proven integrated successor. Reuse an existing matching feature branch safely. One writer at a time. Do not merge PR #2, edit main, repoint earlier PRs, force-push or change Android benchmark defaults.
- Read the Phase 1 Rev A package in `docs/design/phase1-design-baseline-revA/`, including 61 and 73–75. Focus on **62, 65, 67–75**. Use main for design records absent from the branch. Consult the governing Phase 0 and 0B contracts for changed systems. Record material conflicts. These numbered substeps are a delivery plan under Document 74.
- The owner prioritizes isolated gameplay progress. A branch handoff is not formal phase acceptance. Retain the existing gates and review history. Defer Android/iOS exports, phone runs, profiling and optimization. Do not treat them as passed. No phase freeze, merge, release or expansion into the next task.

## Playable outcome

A reviewer can take a clean copy, launch the integrated game and experience a living settlement from awakening through a lasting consequence. Replaying in silence, returning after closing and inspecting different people all work without developer shortcuts.

## Establish the candidate

1. Pin the integrated parent, engine and reproducible launch configuration. Review known issues in 1B–1E and report which still reproduce. Keep PR #2’s mobile experiment separate. Confirm the gameplay decision consistency correction through its existing regression rather than importing unrelated branch changes.
2. Run a normal checkout and a fresh source-only extraction of the exact candidate. Use separate clean data locations. Verify the inclusion of scenes, scripts, import inputs, resources, fixtures, test drivers and attribution records. Run without local editor metadata, cached imports or inherited user saves. Record the production entry scene and the exact configuration used by each check. This is software qualification only.
3. Build a small reproducible route runner around real application commands and input, with a fixed seed, ordered action log and expected checkpoints from reviewed play. Record tick, selected evidence anchors, reserve, resource totals, participants, relevant world changes and digest. Compare repeated runs, frame schedules, pause, accelerated time, presentation disabled, save interruption and process restart. Avoid a duplicate simulator.

## Exercise the full game

| Route | What must be visible and provable |
| --- | --- |
| Remain silent | Routine activity, visible drought, limited self-help, no forced failure, readable aftermath |
| Intervene early and late | Different recoveries under equivalent starting conditions, no revival of lost crops |
| Spend differently | Rain, Grow, Heal, Move and Sign each work and can also be refused legally |
| Follow a story | Direct, secondhand and uninformed perspectives stay distinct through reload |
| Collective response | Qualifying and nonqualifying histories, single persistent focus when earned |
| Resume under stress | Good generation, corrupt newest fallback, no accidental replacement or repeated command |

Run repeated complete sessions and a software-only extended simulation beyond the prior 72-tick cutoff. Exercise stable pooling, queue bounds, selection replacement, long histories, memory of indirect evidence and save growth. Check retained counts and file sizes for correctness. Do not begin optimization, hardware runs or a benchmark campaign. Label desktop observations as such.

## Correct only substantiated defects

- For each defect record severity, player impact, parent reproduction, first wrong tick or UI action, expected behavior, root cause, minimal patch and failing-before/passing-after regression. Group commits by defect. Preserve failed evidence. Changes to player experience require a documented defect against the experience contract.
- Prioritize corrupt saves, divergence, false knowledge, stale intents, unauthorized writes, duplicate execution, broken input, misleading WHY and unplayable paths. Include rejected-transaction probes with unchanged before-worlds. Record unresolved risks honestly. If an architectural decision is needed, isolate the issue and continue independent checks.
- Rerun the entire relevant matrix on the last candidate including the fresh extraction. Do not move fixtures or rewrite expected digests to conceal drift. For a clean candidate supply the evidence without manufacturing code churn.

## Deliver and stop

Provide the defect register, clean-source reproduction procedure, gameplay replay descriptions, short captured walkthrough or labeled stills, seven-gate worksheet and independent audit handoff. Identify exactly which reference-device, thermal, performance and product-owner findings remain missing. Produce a versioned software candidate and a short route card for later device testing. This is the stopping point while hardware and optimization remain deferred. Do not claim a release or automatically start 1F.2.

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

Commit scoped files, push the named branch and check the remote SHA. Open or update a draft PR against the verified parent. If remote access fails, retain the local patch and handoff. Include a handoff for independent review. The next planned assignment is 1F.2 · Device qualification and optimization. Do not start it.
