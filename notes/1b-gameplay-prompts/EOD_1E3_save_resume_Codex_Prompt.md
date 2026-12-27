# Echoes of Divinity · 1E.3 · Save, Resume and integration

Close the game and return to the right world, even after an interrupted save.

Implement this checkpoint end to end when assigned. Deliver working Godot code, a playable result, tests and evidence. Stop after this checkpoint.

## Starting point and authority

- Repository [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Read applicable AGENTS.md files. Fetch remote refs and inspect the worktree. Do not overwrite local work.
- Parent **1E.2** on `gameplay/1e2-why-history`. Resolve the exact reviewed handoff SHA from its delivery record and compare with the remote head. Record the immutable SHA, test its smoke route and check ancestry. If the branch advanced, inspect the delta and use only a verified successor covering the prerequisite. If the prerequisite is missing, report the exact gap. Never substitute main silently.
- Use `gameplay/1e3-save-resume` in a clean, isolated worktree. Base the draft PR on the verified parent branch or its proven integrated successor. Reuse an existing matching feature branch safely. One writer at a time. Do not merge PR #2, edit main, repoint earlier PRs, force-push or change Android benchmark defaults.
- Read the Phase 1 Rev A package in `docs/design/phase1-design-baseline-revA/`, including 61 and 73–75. Focus on **62, 65, 70, 71, 72, 73**. Use main for design records absent from the branch. Consult the governing Phase 0 and 0B contracts for changed systems. Record material conflicts. These numbered substeps are a delivery plan under Document 74.
- The owner prioritizes isolated gameplay progress. A branch handoff is not formal phase acceptance. Retain the existing gates and review history. Defer Android/iOS exports, phone runs, profiling and optimization. Do not treat them as passed. No phase freeze, merge, release or expansion into the next task.

## Playable outcome

Start or continue First Miracle from a clear entry screen, play through drought, close the application and return to the newest valid autosave. When the newest write is damaged, resume the previous valid state with a clear explanation. Protect manual saves and keep the old development checkpoints available separately.

## Build

1. Trace SaveService, snapshot validators, migrations, integrity helper, existing rotation helper and launch paths. Address P0A-DEFER-001 using a reconstructible autosave discovery service. Preserve the existing signed envelope contract and version changes deliberately. The caller must never need the last generation from memory after a cold start.
2. Use at least three fixed rotating autosave slots. Store a strictly typed, bounded monotonic save_sequence or equivalent inside integrity-protected metadata. Establish the next sequence from valid durable information, handle ties by documented stable slot order and handle overflow safely. Do not use modification time. Keep user, manual, preview, test and development namespaces separate. Define compatibility for old unsequenced saves without silently making an arbitrary manual file an autosave.
3. Scan the known slots on a fresh launch. Verify integrity, schema support, migration feasibility, scenario identity, semantic invariants and continuation before offering a candidate. Skip corrupt, incompatible and incomplete entries with bounded diagnostics. A cached catalog may accelerate discovery. Reconstruct it from slots when stale, missing or damaged. Revalidate on actual load to handle replacement after the scan.
4. Use a safe staged write and the established platform-supported replacement path. Retain a good generation until a new complete write has been verified. Serialize overlapping requests, coalesce lifecycle triggers, and make cancellation, disk-full errors and interruption recoverable. Save only a completed authoritative boundary. Preserve pending legitimate work, cast order, witness and claim provenance, cooldowns, in-flight water, focus, clocks and RNG. No duplicated effect on restore.
5. Give the integrated scene a player-facing entry with New, manual Save/Load, conditional Resume and a return path. Protect existing progress from accidental overwrite. Describe fallback accurately and preserve the live session on failed load. Restore into a clear safe time state without letting the world run behind a loading panel. Reset cached targeting, stale panels and transient VFX. Keep F7/F8 and developer shortcuts separate.
6. Integrate the 1E controls and WHY surfaces. Document the launch command and scene for the actual playable slice while keeping Android benchmark settings untouched. Use gameplay lifecycle and bounded autosave triggers that do not repeatedly write identical states. Provide discreet busy, success and failure feedback. No cloud account dependency.

## Prove it

- Use separate writer and reader processes against real temporary files. Test empty slots, multiple valid generations, rotation beyond twice the slot count, corrupt newest, all invalid, future schema, semantic corruption with valid integrity, stale or missing catalog, equal sequences, clock reversal, fractional/boolean and overflow sequences, abandoned temp file and interruption at each write stage. Include manual and development files with higher sequence numbers.
- Test a file change between discovery and Resume, repeated button taps, save while paused, save during staged effects, low storage, app background and interrupted foreground. Demonstrate fallback to the exact expected generation. A rejected load leaves the live digest unchanged.
- Retain historical fixtures through Phase 0B, ordinary schema 3, rain profile v1, powers v2 and the new integrated scenarios. Compare uninterrupted continuation from travel, local rain, first report, collective action and after the drought. Check exact event order and RNG. Preserve independently generated old fixtures.
- Measure actual save bytes at normal and extended play. Flag 2 MB and enforce the 5 MB hard limit under the repository definitions. Investigate duplicated state without deleting protected history. Record load/save behavior, but leave device timing qualification deferred.
- Deliver cold-start evidence, one full production-scene playthrough, matched restored screenshots, a failure recovery matrix and a closure recommendation for P0A-DEFER-001. Hide Resume if safe discovery cannot be proven. Report the checkpoint incomplete in that case.

**Stop with the integrated 1E candidate.** No mobile export, optimization campaign, release signing, formal gate closure or baseline freeze.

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

Commit scoped files, push the named branch and check the remote SHA. Open or update a draft PR against the verified parent. If remote access fails, retain the local patch and handoff. Include a handoff for independent review. The next planned assignment is 1F.1 · Software hardening. Do not start it.
