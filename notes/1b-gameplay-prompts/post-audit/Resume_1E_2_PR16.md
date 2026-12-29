# Echoes of Divinity · Resume interrupted 1E.2 verification on draft #16

Resume the interrupted implementation in its original Codex workspace. Keep the household-offer and historical-decision corrections. Complete verification, package the exact tested source, and update the existing draft only on success. Read the [corrected 1E.2 assignment](Codex_1E_2_Village_Why.md) and [#15 audit disposition](Review_1E_1b.md). They supersede the earlier pre-audit brief at ab82a9f.

## 1. Recover the right work

- Repository mplepera-ai/EOD. [Draft #16](https://github.com/mplepera-ai/EOD/pull/16), branch `gameplay/1e2-why-history`, base `gameplay/1e1b-village-life` at `76e07b073d5c47e57dbcc759085ce8253df879a3`.
- At handoff the published head was `99197c80654b37822d0bb04f12fd4a52d20a9a16`. Its [read model](https://github.com/mplepera-ai/EOD/blob/99197c80654b37822d0bb04f12fd4a52d20a9a16/game/presentation/read_models/village_book.gd#L265-L311) still claims that every seat was taken and that staying home won. Its evidence uses the earlier sampled refusal at 2160. Do not treat that head as the recovered correction.
- Before modifying anything, inspect applicable AGENTS.md files, current branch, local commits, status including untracked files, diffs, worktrees, stashes, relevant reflogs, running tests and previous output directories. Preserve the worktree, local-only commits, untracked probes and evidence. Do not discard, reset, clean, rebase or overwrite local work. Fetch remote references without pulling over it. If the PR has moved, compare the new commits before proceeding. Do not duplicate a completed delivery.
- Look for the original corrected source, test runners and `EOD-1E2-Audited-Why.zip`. Check the archive inventory and compare its game files with the worktree. Recover missing files only into a separate scratch directory and inspect differences first. A playable ZIP alone may omit verification scripts and logs. If the corrections are unavailable in this environment, report the exact missing inputs and preserve the published branch. Never substitute the older implementation or pass off a reconstruction as recovered work.
- Once the recovered correction is identified, record the parent, implementation commit, game tree and relevant probe hashes. Make a scoped local checkpoint commit of any uncommitted implementation and harness changes, excluding unrelated work. Run from that captured tree. The current runner uses `git archive HEAD` for the playable project, so working-tree-only code will be omitted.

## 2. Reconcile existing proof

Use official Godot `4.7.2.stable.official.ed1daf0bf`, assertions enabled and isolated HOME/XDG profiles. Reuse completed results only with the exact same relevant source, engine, probe, configuration and inputs, complete logs, successful exit and required terminal markers. Mark reused results explicitly. Rerun incomplete, interrupted, stale or unverifiable stages in new output directories. Check whether any process survived before launching another long run. Save a progress manifest outside the checkout after each stage.

The interrupted session reported the following. Verify each against retained evidence or repeat it.

- All 5,464 quiet-route decisions classify correctly with zero or one non-idle offer. Decision 46 is a single table-setting opportunity. Idle alone cannot establish that the villager preferred staying home over work.
- Reproduce Rain decision 751 at tick 96. Verify actor, offered alternatives and selection against the original decision record. No hardcoded values in the presentation.
- Inspect missing traces, hidden ranking isolation, tick-12 hungry idle cases, historical decisions after later windows and fresh reload, changed needs, no retroactive use of `daily.denied`, and unavailable causes. Compare the opening card and history. Explain public outcomes without inventing motives.
- Check the reported Rain endpoint result, revised walkthrough and extracted project against the recovered game tree. The 127-check summary on the old draft is insufficient evidence of the correction.

## 3. Finish boundary and regression runs

Use actual CheckpointJob writes on disposable data. Save at 1800, then the last good tick L, then attempt L+1. After the failed write verify byte-identical primary and backup, the 1800 backup, unchanged live snapshot and a clear refusal. Compare the live state at L+13 against a fresh process loading L and advancing 13 ticks.

| Route | L | Refusal | Compare at |
|---|---:|---:|---:|
| Village silence | 2123 | 2124 | 2136 |
| Village West Ridge Rain at 20 | 2063 | 2064 | 2076 |
| Legacy Focus Rain | 4223 | 4224 | 4236 |

Retain the inherited 2160 sample as historical coverage only. Add explicit checks for the adjacent pairs to the 1E.2 evidence runner. Do not change the limits, save format, allocator, simulation or inherited tests.

- Follow the corrected assignment and `notes/1e-2/run.sh`. Inspect `notes/1e-2/verify.py` for old fixed counts and missing proof. Require exact reviewed new counts and completion markers, and fail closed on missing or inconsistent results. Keep old and new evidence distinguishable. Confirm a missing boundary or corrupted continuation prevents final success.
- Complete the inspection tests, both routes at matched ticks and speeds, 26 writer/reader pairs plus continuations, 258 Village Life checks, 1,367 focused checks and 5,179 gameplay checks. Confirm only the documented benchmark assertion in its own run. Verify D1, V1, startup, foreign and forged saves, failures and rollback. Record the first divergence instead of replacing an oracle.
- Complete the required live 30-minute run and Fast test on the recovered game tree. Serialize timing-sensitive runs. Keep the offline walkthrough distinct from native frame traces. Check crowd navigation, Back, narrow text, speaker versus listener, same-tick replacement, replay and checkpoint locks. Use independent timeouts, complete stdout/stderr, exit checks, engine message checks and terminal summaries. Never count an interrupted run as passed.
- If output collection is split, preserve original stage commands, inputs and logs. Run the aggregate verifier on the assembled evidence and on the packaged evidence after extraction. Require WHY_VERIFIED with the new assertions active. A passing old archive cannot satisfy this requirement.

## 4. Publish once

Update the 1E.2 README, traceability map, player guide, evidence index, exact boundary table and independent audit prompt. Label fresh, reused and unexecuted work. Create the corrected playable ZIP and separate verification bundle. Exclude development saves, signing material and user profiles. Check integrity, source manifest and SHA-256 values. Extract into a new directory, compare the packaged game files against the tested commit, then launch `res://preview/village_life.tscn` and verify the corrected inspection screens. Keep the production game tree unchanged through final packaging.

On success, commit only scoped changes, fetch and compare the remote again and fast-forward push to `gameplay/1e2-why-history` only. Verify draft #16's remote head, base, tested game tree and updated verification links. Avoid claiming evidence for another revision. Return commit pins, exact results, artifact links, checksums, outstanding limits and the independent review assignment.

If a gate fails, preserve the corrected code and all completed stages locally, identify the failed command and provide an exact resume point. No force-push, new PR, merge, changes to main or develop, owner acceptance, hardware campaign, 1E.2b or 1E.3.
