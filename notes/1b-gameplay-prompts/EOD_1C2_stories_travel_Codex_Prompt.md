# Echoes of Divinity · 1C.2 · Stories travel

Follow a report from one witness to a nearby listener while a third person remains unaware.

Implement this checkpoint end to end when assigned. Deliver working Godot code, a playable result, tests and evidence. Stop after this checkpoint.

## Starting point and authority

- Repository [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Read applicable AGENTS.md files. Fetch remote refs and inspect the worktree. Do not overwrite local work.
- Parent **1C.1** on `gameplay/1c1-local-witnesses`. Resolve the exact reviewed handoff SHA from its delivery record and compare with the remote head. Record the immutable SHA, test its smoke route and check ancestry. If the branch advanced, inspect the delta and use only a verified successor covering the prerequisite. If the prerequisite is missing, report the exact gap. Never substitute main silently.
- Use `gameplay/1c2-stories-travel` in a clean, isolated worktree. Base the draft PR on the verified parent branch or its proven integrated successor. Reuse an existing matching feature branch safely. One writer at a time. Do not merge PR #2, edit main, repoint earlier PRs, force-push or change Android benchmark defaults.
- Read the Phase 1 Rev A package in `docs/design/phase1-design-baseline-revA/`, including 61 and 73–75. Focus on **67, 68, 69, 70, 72**. Use main for design records absent from the branch. Consult the governing Phase 0 and 0B contracts for changed systems. Record material conflicts. These numbered substeps are a delivery plan under Document 74.
- The owner prioritizes isolated gameplay progress. A branch handoff is not formal phase acceptance. Retain the existing gates and review history. Defer Android/iOS exports, phone runs, profiling and optimization. Do not treat them as passed. No phase freeze, merge, release or expansion into the next task.

## Playable outcome

A villager who saw the rain tells a neighbor. Inspect both. The first describes something witnessed and the second remembers who told them. A third villager who neither saw nor heard it remains uninformed. A differing account must be possible without changing the original event.

## Build

1. Start with the witnessed occurrence and memory from 1C.1. Trace the existing social opportunity and intent APIs. Add a bounded production opportunity for co-present villagers, using existing social eligibility and a real occasion to speak. If the 1D executor is absent, use a narrow social service on the normal fixed schedule. Give it one owner and document how 1D will invoke it without double delivery. Keep the village moving toward self-directed choices. Never order actor IDs to talk in production.
2. Enumerate possible speakers and listeners using authoritative site, distance and availability. Use stable ordering with a documented fair tie rule. Configure a cooldown per speaker and repeated story, maximum recipients, per-tick and per-origin budgets, and a bounded retelling depth. One hop suffices for this slice. Prevent immediate echoes, self-sharing, repeated refresh and same-tick recursion. Persist scheduling and deduplication state only where necessary.
3. Build a public claim from what the speaker encoded and chose to express. Emit an explicit actual social event such as human.claim_shared with real participants and a validated provenance link. The listener perceives the claim. The original occurrence never becomes a new direct observation. Keep internal causal references separate from accessible facts. Do not read private interpretations through the link or pass objective authority into the report.
4. Apply one modest, bounded distortion option such as omission or confidence loss. Use an isolated named RNG stream for stochastic choices. Persist the selected alteration and its order. Ineligible, duplicate and rejected interactions consume no draws. The listener forms their own candidates, memory and possible belief change through the same observer-safe path. Support disagreement, uncertainty and direct plus reported evidence without overwriting either.
5. Expose a restrained conversation gesture and distinct “Saw” and “Heard from” lines in selection. A spoken report about a light must not respawn the light. Give the player enough information to follow the speaker to the listener without revealing a hidden belief or the entire ledger. Preserve the quiet case when nobody shares.

## Prove it

- Demonstrate a natural play route with seed, location, command timing, speaker, listener, uninformed control and resulting claim. Supply a direct chain and a secondhand chain including IDs for reviewers. If only forced fixtures work, report a playability gap and fix opportunity placement within the permitted scenario setup.
- Move the listener just outside range, remove the speaker’s memory, use the wrong owner, exhaust the budget, swap a claim parent, introduce a cycle and retry a consumed story. Expect rejection or ineligibility with no unintended effects. Verify a witness who later hears a different account keeps both sources.
- Compare equal spoken words backed by different hidden objective facts. The listener’s inputs and eligible candidates should match. Prove a legitimate change in spoken content can matter. Check ordering with competing speakers and reversed insertion order.
- Save immediately before and after sharing and near cooldown expiry. Restore in a fresh process and compare eligible pairs, distortion, resulting beliefs and event sequence. Run a dense gathering across repeated opportunities and report maximum fan-out against configured bounds.
- Include a paired visual example and a small table identifying each person's actual source of knowledge. Deliver a 1C review note covering both checkpoints and the observer-safe candidate requirement.

**Stop at the social handoff.** No general relationships, autonomous movement system, worship economy or scripted focus. Keep 1C acceptance pending independent review.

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

Commit scoped files, push the named branch and check the remote SHA. Open or update a draft PR against the verified parent. If remote access fails, retain the local patch and handoff. Include a handoff for independent review. The next planned assignment is 1D.1 · A working settlement. Do not start it.
