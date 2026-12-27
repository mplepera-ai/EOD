# Echoes of Divinity · 1F.2 · Device qualification and optimization

Measure the full game on physical devices, then fix measured bottlenecks and retest.

**Deferred assignment. Read the activation condition below before doing anything.**

## Starting point and authority

- Repository [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Read applicable AGENTS.md files. Fetch remote refs and inspect the worktree. Do not overwrite local work.
- Parent **1F.1** on `verify/1f1-software-hardening`. Resolve the exact reviewed handoff SHA from its delivery record and compare with the remote head. Record the immutable SHA, test its smoke route and check ancestry. If the branch advanced, inspect the delta and use only a verified successor covering the prerequisite. If the prerequisite is missing, report the exact gap. Never substitute main silently.
- After activation, use `verify/1f2-device-qualification` in a clean, isolated worktree. Base the draft PR on the verified parent branch or its proven integrated successor. Reuse an existing matching feature branch safely. One writer at a time. Do not merge PR #2, edit main, repoint earlier PRs, force-push or change Android benchmark defaults.
- Read the Phase 1 Rev A package in `docs/design/phase1-design-baseline-revA/`, including 61 and 73–75. Focus on **62, 65, 70, 71, 72, 73, 75**. Use main for design records absent from the branch. Consult the governing Phase 0 and 0B contracts for changed systems. Record material conflicts. These numbered substeps are a delivery plan under Document 74.
- The owner prioritizes isolated gameplay progress. A branch handoff is not formal phase acceptance. Retain the existing gates and review history. No work until explicit reactivation. No phase freeze, merge, release or expansion into the next task.

## Activation condition

**HOLD until the owner explicitly resumes hardware testing and performance work.** This prompt is for that later assignment. Its existence, a green desktop suite or an open PR does not grant permission to build or install an APK, run a physical test or optimize. If dispatched during the hold, return the existing readiness checklist and leave source and devices untouched.

## Qualify the game the player will actually use

1. Pin the exact 1F.1 software candidate and its independent review. Account for later corrections. Identify real devices, classes, OS versions, quality settings, power mode, build type, toolchain, renderer and workload. Use Godot 4.7.2 Mobile and matching templates. Check existing authorized debug/test signing through the platform tools. Keep credentials, keys, local paths and distributable builds out of source control. No store submission or production signing.
2. Use the integrated gameplay entry on the actual target platform. Preserve the original launcher and benchmark presets in the repository. Verify the binary corresponds to the approved source and settings. Record the build digest and install provenance. A disconnected benchmark or a desktop capture cannot establish game performance.
3. Reconcile the outstanding 1A.4 renderer investigation and deferred 1B–1E measurements using the original procedures at their own revisions. Where separately authorized and still applicable, run the preflighted Pixel C156 diagnostic first, then optional C288 only for a stated question. Keep that evidence distinct from the integrated scene and from the reference classes. Do not merge mobile experiments or infer acceptance from a newer phone.
4. Test the Galaxy A35 5G-class Android and iPhone 13-class iOS reference classes. Document any approved substitution and its limits. Run a minimum 30-minute continuous rendered session on each required class with 40 villagers, starting conditions and thermal state recorded. Keep warmup separate. Include ordinary work, camera travel, crisis, each power, witness clusters, social sharing, focus where reachable, WHY, fast-forward, save/load, background and cold-start Resume. Use multiple declared route segments if replay is necessary. Preserve pauses and interruptions in the timeline.
5. Capture frame-time distributions, sustained FPS and consecutive slow windows, CPU/GPU, memory, draw calls, active proxies, thermal changes, battery trend, input response, launch time, save/load time and bytes. Include simulation mean, p95, p99, max, first decision, ordinary and threshold maintenance, mixed events and long-tail stalls. State measurement method, sampling interval, run count and unavailable sensors. Distinguish observed measurements from inferred causes.

## Compare against the frozen budgets

| Measure | Required interpretation |
| --- | --- |
| Frame | Aim for 60 FPS / 16.67 ms. Sustained minimum 30 FPS / 33.3 ms. Record repeated visible hitches separately. |
| Simulation | At approximately 40 villagers mean ≤5 ms and p99 ≤10 ms. Count outliers as well as aggregates. |
| Input and launch | Perceived camera/selection response <100 ms. Initial load target ≤5 s. |
| Saving | Prefer <1 s with feedback when delayed. Flag 2 MB, enforce 5 MB hard. |
| Duration | Report early, middle and final windows, thermal throttling, battery trend and interruption behavior on each class. |

## Optimize only after measurement

If a lower reference device misses the sustained minimum, stop feature and art expansion. Reproduce the cost on the same route. Rank observed bottlenecks by player impact and measured contribution. Separate rendering, scheduling, social fan-out, memory pressure and save stalls. Test one narrow change at a time using repeatable, balanced before/after trials and the same device conditions. Preserve unfavorable findings and reverse regressions. No lowering population, changing time, removing validation, suppressing testimony, weakening history or changing renderer to meet targets.

Repeat affected gameplay and endurance tests on the final exact binary, including both full reference runs if the build changed. Recheck simulation digests, saved continuation, input and visual quality. If hardware or authorization is incomplete, mark the corresponding gates pending and deliver the usable evidence. Provide a per-device scorecard, raw measurement references, before/after commits, open issues and a rollback plan.

**Stop after qualification and bounded corrections.** No merge, tag, release or approval on the owner’s behalf.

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

Commit scoped files, push the named branch and check the remote SHA. Open or update a draft PR against the verified parent. If remote access fails, retain the local patch and handoff. Include a handoff for independent review. The next planned assignment is 1F.3 · Final review and baseline package. Do not start it.
