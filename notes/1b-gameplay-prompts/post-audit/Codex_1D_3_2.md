# Codex · 1D.3.2 · Restore continuous gameplay and meet the save budget

Use the [reviewed C1/C2 handoff](Review_1D_3_1.md) at [PR #11](https://github.com/mplepera-ai/EOD/pull/11), `ef043c4837d6691943a49830da3863d1de4d2e33` on `fix/1d3-1-gameplay`. Keep the sibling PR #10 and all existing PRs unchanged. If the parent advanced, identify and review the delta before use. Create `fix/1d3-2-continuous-play` and target a draft PR at that reviewed parent branch. Record its SHA. If no reviewed parent exists, stop with the missing prerequisite. The technical decision governs this assignment. Limit measurement to reproducing and correcting F1/F2 on desktop.

## Controls for this assignment

Work in [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Fetch current refs, read applicable AGENTS.md and confirm the exact parent before editing. Use an isolated worktree and a single writer. Protect local changes. Retrieve this packet from branch `docs/1b-gameplay-prompts` under `notes/1b-gameplay-prompts/post-audit/`. Read [the report](evidence/INDEPENDENT_AUDIT.md), [commands](evidence/COMMANDS.md), [SHA inventory](evidence/SHA_INVENTORY.md) and [technical decision](ADR-1D.3.2.md). Inspect scripts before running them. Adapt machine-specific paths and engine location in disposable copies only. The archived probes use debug assertions. Run them in a debug-capable editor executable. Exclude scratch probes from the baseline dependency scans.

Pin Godot 4.7.2.stable.official.ed1daf0bf, Mobile renderer, GDScript, 40 villagers, fixed ticks, deterministic order, strict integer identities/centimetres, named RNG and atomic publication. Read Phase 1 Rev A 61–75 and applicable architecture and historical compatibility records. No numerical tuning, scope expansion, weakened tests, changed golden fixtures, feature work on 1E.1, phone runs, platform builds or general optimization.

Start with a failing reproduction on the parent. For every correction provide actual before and after outputs, a valid neighbor case, deterministic continuation and a clean retry. Use fresh user directories, timeouts, exit status, required terminal counts and clean logs. Explain every difference. Run normal and clean-source checks. If the pinned executable or a required test is unavailable, report exactly what is pending.

Keep evidence under a new notes directory. Commit only scoped changes, push the named branch without force and verify the remote head. Open or update the specified draft PR. Report exact parent/head, changed files, commands, logs, unresolved risks and a seven-gate assessment. Do not merge, retarget earlier PRs, close issues, claim owner acceptance or start another assignment.

## 1. Preserve a reference before editing

Keep a clean parent worktree. Reproduce the archived tick_cost.gd, h2_save_growth.gd and h2_reload.gd routes and establish repeatable command logs and canonical digests. Use drought and focus, both silence and West Ridge rain at tick 20. Include blocked actions, an invalid cast and repeatable travel, social events, watering and focus assembly. Verify the baseline probe times actual advances. Run isolated from competing jobs. Sample the cost of casts and display refresh as well as individual advances.

## 2. Correct live validation

Implement Decision 1 in its own commits. Trace _advance_spell, _cast_power, _commit_candidate, validation, ledger forking, read-model refresh, event queries and all recurring full-history work. Preserve the external full-validation path. Separate ordinary transitions from external state replacement at the API boundary. A caller cannot select the fast path for an arbitrary snapshot. Keep immutable revision ownership, narrow incremental proofs and deterministic staged commits. Preserve deferred checkpoint semantics.

Prove the live path never invokes the historical reconstruction loop, scans the complete log, or copies the whole event prefix on every advance, cast or rendered refresh. Provide structural counters demonstrating which records are visited or copied at early and late boundaries. Reject a broken prior anchor, invalid cost, stale or null intent, fabricated actor, alias mutation, wrong step order, invalid witness, double delivery, ghost object and failing final tick of a batch. Check that failures preserve both the world and derived indexes. Compare live results to independent slow validation in a test harness, including after a real restart.

## 3. Correct storage without altering the story

Implement Decision 2 independently. First measure representative compressed sizes from genuine inputs. Preserve the canonical inner envelope and all source integrity and semantic checks. Use unambiguous storage detection, bounded decompression and an atomic last-good recovery path. Test old plain saves, mixed-generation recovery, malformed compressed input, unsupported version, invalid advertised size, truncation, extra bytes, mismatch after decompression, failed temporary writes and eight semantically forged controls. Test in a new process. No bulk history deletion, silent pruning, weakened validation or changes to gameplay tuning.

## 4. Required results

- Record real single-step timings at 56, 108, 300, 600, 1080 and 1800 plus adjacent ordinary and maintenance ticks. Repeat comparable trials and preserve raw samples. Report medians, p95, max and worst visible stalls. Aim for the provisional desktop screen defined in the decision. Include structural evidence that age alone no longer causes growth. Do not hide cost in display updates or asynchronous queues.
- Run the actual desktop scene continuously for 30 minutes at 1×, recording elapsed time, ticks, pending work, user-visible pauses and errors. Include a short fast-forward route separately. A batched headless advance cannot replace this test. Keep unavailable owner play or device qualification pending.
- For both profiles and routes at the same marks, report true on-disk bytes from SaveService, raw bytes, write/verify/load times, recovery and continued operation. Require under 5 MB at 1800, target under 2 MB, and report later growth. A 50-second load is still an open responsiveness issue even if storage now passes. Verify input and progress feedback on any lengthy operation.
- Compare canonical state, RNG, causal order, exact event IDs and grounded explanations through at least tick 600. Compare the 1800 endpoint and continuation after disk restore. Keep the eight prior corruption controls and earlier save fixtures intact.

## Gameplay verification

Reproduce the eleven targeted suites (1,367 checks on #11), the full notes/1d3-1 correction checks and the historical gameplay suite (5,177 checks in 56 groups on #11). Include assertion-suppressed startup, injected refusal, allocator, paired cards, five protected services, untagged legacy history, mixed Move history and downgrade rejection. Use #11 as the exact reference for newly issued versioned Move commands. Explain count drift. Run the unchanged benchmark configuration separately and verify the exact one known launcher failure. Use the disposable gameplay configuration from game/preview/README.md. Exercise notes/1d3/verify.py and restart.py, inherited 1C and 1D restarts, actual disk round trips, legacy migrations, all eight forged-save controls and the normal rendered scene where available. Preserve prior valid route digests. Include the worked West Ridge route (rain tick 20, cairn 105 at tick 56, cause 486, builders 6/12/13), the unassisted silence case, early and late responses and the five powers. Report simulated inputs separately from real play.

Deliver the corrected-versus-parent matrix, first failure if any, raw evidence, safe rollback notes and an independent re-audit assignment. No automatic 1D acceptance or 1E.1 work.
