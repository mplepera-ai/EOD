# Echoes of Divinity · 1F.3 · Final review and baseline package

Assemble reproducible evidence and a freeze recommendation for one exact candidate.

**Documentation and review only.**

## Starting point and authority

- Repository [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Read applicable AGENTS.md files. Fetch remote refs and inspect the worktree. Do not overwrite local work.
- Parent **1F.2** on `verify/1f2-device-qualification`. Resolve the exact reviewed handoff SHA from its delivery record and compare with the remote head. For a preliminary HOLD report only, use the verified 1F.1 candidate if 1F.2 is deferred. Record the immutable SHA, test its smoke route and check ancestry. If the branch advanced, inspect the delta and use only a verified successor covering the prerequisite. If the prerequisite is missing, report the exact gap. Never substitute main silently.
- Use `docs/1f3-baseline-package` in a clean, isolated worktree. For a preliminary report base the draft PR on the verified 1F.1 branch. Otherwise use the reviewed qualification branch. Keep runtime source unchanged. Reuse an existing matching feature branch safely. One writer at a time. Do not merge PR #2, edit main, repoint earlier PRs, force-push or change Android benchmark defaults.
- Read the Phase 1 Rev A package in `docs/design/phase1-design-baseline-revA/`, including 61 and 73–75. Focus on **61–75, 78**. Use main for design records absent from the branch. Consult the governing Phase 0 and 0B contracts for changed systems. Record material conflicts. These numbered substeps are a delivery plan under Document 74.
- The owner prioritizes isolated gameplay progress. A branch handoff is not formal phase acceptance. Retain the existing gates and review history. Use existing evidence only for devices. No phase freeze, merge, release or expansion into the next task.

## Role and decision

Prepare a read-only assessment of the game and a documentation-only candidate package. Authorize no gameplay edits, device runs, optimization, tags, merges, publishing or freeze. The chief developer and owner retain acceptance authority. If hardware is still deferred, this prompt can produce a clearly labeled preliminary gap report from 1F.1 only. A preliminary review cannot qualify the slice.

## Establish exactly what would be frozen

1. Identify the immutable gameplay SHA and tree, engine version and executable hash, launch scene, settings and build provenance. Trace the accepted baseline and the actual gameplay ancestry through 1B–1F. Record unmerged work, independent dispositions and outstanding 1A.4 issues separately. Do not imply PR numbers or branch names prove inclusion. Resolve every material delta since the tested build.
2. Collect candidate source from tracked files at that SHA. Include required project inputs, licensed assets and attribution, migrations, fixtures, tests, replay scripts and reproduction instructions. Exclude .godot caches, temporary saves, personal data, credentials, device logs containing identifiers, keystores and signing secrets. Generate a sorted SHA-256 file manifest from committed bytes and a separate package digest. Do not include a manifest’s own future digest inside itself.
3. Rebuild a fresh tree from the package. Compare every manifest entry and detect unexpected extra files as well as omissions. Re-run the normal and clean-source suites. Separately reconcile actual clean-export evidence for the same runtime. Never claim that extracting a source ZIP constitutes a platform export. Confirm the tested scene can be launched directly and no dependency comes from the developer’s home directory.
4. Index evidence by candidate SHA, gate, test, command, observed result and file. If a commit after hardware testing changes runtime behavior, invalidate affected evidence and identify the required retest. Documentation-only deltas must be proven irrelevant to packaged runtime. Distinguish candidate SHA from the later report commit.

## Seven-gate review

| Gate | Evidence to inspect |
| --- | --- |
| Logic | Real five-power commits and rejection paths, timing, spatial consistency, conserved resources, intent and execution integrity |
| Compatibility | Retained historical traces, migrations, signed rotating saves, fresh-start fallback, supported builds and reproducible normal versus clean-export results |
| Endurance | Sustained gameplay, event and memory growth, save size, thermal and battery reports from both reference classes, performance budgets and open 1A.4 obligations |
| Meaning | No leakage to non-witnesses, observer-safe candidate generation, independent views, traceable secondhand evidence and grounded sacred response |
| Experience | Real owner play of silence and intervention, legible gestures, interesting consequences, rendered evidence and device usability |
| Scope | One settlement, bounded actions and assets, no unauthorized features, outstanding ADRs and dependencies reconciled |
| Explainability | Action alternatives, information source, uncertainty, historical anchor, collective cause and honest missing-evidence handling |

For every gate use PASS, FAIL or PENDING with linked evidence and the responsible reviewer. Record product-owner findings and separate independent review of the exact candidate. Do not infer consent from silence or use the implementation report as an independent audit. Experience cannot be waived. Verify P0A-DEFER-001, the observer-safe candidate requirement and the sacred-focus worked fixture explicitly.

## Deliver and stop

Produce an indexed review packet, manifest verification log, change summary, reproduction guide, migration/rollback notes, known limitations and a small script or procedure for rebuilding the artifact. Store large artifacts in an approved location, with digests and retrieval instructions in the repo. Preserve the last accepted baseline and protect existing player saves during rollback instructions.

Return one recommendation. Use **HOLD** if any required gate is missing, pending or failed, with the smallest next action for each blocker. Use **READY FOR OWNER FREEZE DECISION** only if all seven pass, evidence is current and all required reviews are present. Stop before any freeze decision, tag, merge, release or Phase 2 work.

## Shared engineering and delivery requirements

Audit these invariants without editing runtime code.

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

Commit scoped files, push the named branch and check the remote SHA. Open or update a draft PR against the verified parent. If remote access fails, retain the local patch and handoff. Include a handoff for independent review. End with the evidence-backed recommendation only.
