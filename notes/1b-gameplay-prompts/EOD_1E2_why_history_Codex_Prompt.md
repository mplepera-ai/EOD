# Echoes of Divinity · 1E.2 · Why villagers act and believe

Trace a choice or a changing belief through the villager’s own evidence.

Implement this checkpoint end to end when assigned. Deliver working Godot code, a playable result, tests and evidence. Stop after this checkpoint.

## Starting point and authority

- Repository [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Read applicable AGENTS.md files. Fetch remote refs and inspect the worktree. Do not overwrite local work.
- Parent **1E.1** on `gameplay/1e1-touch-discovery`. Resolve the exact reviewed handoff SHA from its delivery record and compare with the remote head. Record the immutable SHA, test its smoke route and check ancestry. If the branch advanced, inspect the delta and use only a verified successor covering the prerequisite. If the prerequisite is missing, report the exact gap. Never substitute main silently.
- Use `gameplay/1e2-why-history` in a clean, isolated worktree. Base the draft PR on the verified parent branch or its proven integrated successor. Reuse an existing matching feature branch safely. One writer at a time. Do not merge PR #2, edit main, repoint earlier PRs, force-push or change Android benchmark defaults.
- Read the Phase 1 Rev A package in `docs/design/phase1-design-baseline-revA/`, including 61 and 73–75. Focus on **62, 65, 67, 68, 69, 72**. Use main for design records absent from the branch. Consult the governing Phase 0 and 0B contracts for changed systems. Record material conflicts. These numbered substeps are a delivery plan under Document 74.
- The owner prioritizes isolated gameplay progress. A branch handoff is not formal phase acceptance. Retain the existing gates and review history. Defer Android/iOS exports, phone runs, profiling and optimization. Do not treat them as passed. No phase freeze, merge, release or expansion into the next task.

## Playable outcome

Tap a villager carrying water and find out why this task won over another. Compare the memories of someone who saw rain and someone who heard about it. Select a sacred focus, if one exists, and find the people whose choices brought it about. All explanations must be supportable from retained records.

## Build

1. Trace the shipped inspection read models, decision alternatives, meaning anchors and event retention before adding UI. Build one detached evidence projection for the current selection, keyed by stable ID and completed state revision. Present name, household, visible health or need cues, activity, destination when justified and a short relevant belief summary. Keep a useful first screen at phone size. Put supporting detail one deliberate step away.
2. For “Why this action?” use the originating decision at decision time. Give the selected action, decisive need, trait or context contributions and meaningful feasible alternatives where recorded. Distinguish selected, traveling, completed, interrupted and blocked. A later hunger value cannot explain yesterday’s choice. Use historical traces without rescoring them. Do not invent a second choice when none was feasible.
3. For “Why this belief?” present recognition, trust, devotion, reverence, fear and dependence as separate dimensions toward a defined subject. Use accessible words backed by actual values and the last material meaning anchor. Keep no evidence distinct from disbelief. Show a visible distinction among direct sight, report, inference and uncertainty. Show who spoke when that is known. Do not upgrade a reported claim to direct sight.
4. Provide short, bounded history navigation through accessible occurrence or spoken report, perception, interpretation, retained memory and belief change. Show the observed part of the story first. If evidence branches, keep both sources. Distinguish deity-visible physical facts from what this villager knows. Never reconstruct a hidden source via a parent link. Missing, expired or partial evidence gets an honest gap message.
5. Let focus inspection show actual participants, public location and supporting causes without forecasting future thresholds or reading another villager’s private mind. Allow a safe return to the original card and camera. For other objects show concise supported history only. Avoid raw JSON, IDs, development numbers over heads and scrolling the full event ledger.
6. Build short authored text from structured, typed evidence with fallback for missing targets, duplicate names, no household, singular/plural and conflicting reports. Use event-time names or neutral labels where identity cannot be resolved. Bound live updates, paginate long chains and clear stale selection on reload. Developer trace tools remain separate and inaccessible in ordinary play.

## Prove it

- Supply a traceability table for at least a routine action, a blocked attempt, a witness, a secondhand listener, an uninformed person and a collective response. Pair each displayed statement with the exact supporting record in test evidence. Include one example where two people disagree.
- Test historical needs changing after a decision, missing alternatives, missing anchors, malformed or cyclic history, long chains, expired reports, direct plus reported evidence and irrelevant private data. Invalid persisted graphs should fail validation. Incomplete permitted views must degrade gracefully.
- Redact hidden fields or substitute equivalent private facts and compare visible text and navigation. Check labels, icons, tooltips and accessibility text for leaks. Repeated browsing, scrolling, pause and filtering must leave the digest, event stream and RNG untouched.
- Run real scene selection, back navigation, camera follow, proxy reuse, save/reload and narrow-screen large text. Capture one action explanation and matched “saw” versus “heard” cards. Include an owner test asking the player to explain how the listener knows.

**Stop at grounded inspection and history.** No invented dialogue, remote inference service, hidden truth oracle, new belief mechanics, wholesale rewrites of retained traces or general encyclopedia.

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

Commit scoped files, push the named branch and check the remote SHA. Open or update a draft PR against the verified parent. If remote access fails, retain the local patch and handoff. Include a handoff for independent review. The next planned assignment is 1E.3 · Save, Resume and integration. Do not start it.
