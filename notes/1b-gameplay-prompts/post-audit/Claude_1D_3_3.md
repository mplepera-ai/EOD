# Claude · Independent review of PR #13 and the combined 1D corrections

Run the audit now. Return findings and an acceptance recommendation. No implementation, branch changes, PR comments, merges, phone testing or owner-play sign-off. Use a fresh disposable checkout and separate, empty user-data directories. Never use the owner's real development save. Keep logs and probes outside the game.

## Pin the work

Repository [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Verify the actual heads, bases and game tree before running anything.

| Reference | Immutable commit |
|---|---|
| #13, proposed candidate | `1474a1c7579f8d23de8eee382693fc6587644369` |
| #12, corrective parent | `f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87` |
| #11, gameplay reference | `ef043c4837d6691943a49830da3863d1de4d2e33` |

Check the reported game tree `e95c007fcac89256fb30cf746d2636debdf3372a` against the final candidate. Some receipts predate the shutdown fix. Identify which evidence must be rerun. A moved branch must be reported separately from the pinned review.

Read and execute **all nine sections** of the [combined re-audit at the pinned head](https://github.com/mplepera-ai/EOD/blob/1474a1c7579f8d23de8eee382693fc6587644369/notes/1d3-3/reaudit.md), including its linked decisions and regression requirements. Use Godot 4.7.2.stable.official.ed1daf0bf, assertions enabled, Mobile renderer, fresh profiles and independent probes. Keep supplemental results separate. Do not count unexecuted gates as passing. In addition, address the items below.

## First challenge · scenario-specific backups

Independently test the following on #13 and #12 before consulting [the supplemental probes](review-1d3-3/). Determine whether the problem is inherited and whether ordinary UI actions can cause it. One review reproduced it on 4.8 through direct calls and deliberate file substitution. Do not assume that players can cause it in normal play.

1. Produce two valid Focus generations with distinct ticks and one valid Drought file. Retain reference bytes and expected world, RNG, ledger and continuation digests. Confirm ordinary backup recovery after truncating the Focus primary.
2. Change only the primary to a self-consistent, valid Drought file. Issue F8 for Focus. Ensure that a wrong scenario cannot publish, that the correct backup is tried and that the reported source and warning match the file actually used. Reverse the scenarios. Test a valid unrelated legacy save with no continuous profile. Also test two unacceptable copies.
3. Try the continuous checkpoint writer with a valid snapshot for the wrong scenario. Require rejection before any disk mutation. Distinguish scenario-specific development slots from generic arbitrary slot names and valid legacy uses. Do not introduce a global name-equals-profile rule.
4. Starting from a mismatched primary and valid backup, attempt a correct save. Inject failure just before the final primary rename. Inspect both paths and any temporary files. Verify a fresh process can restore the prior correct backup and continue. Repeat with a successful save and inspect the new backup. A valid but unrelated file must never displace the last recoverable save for this scenario.
5. Separate this from the existing readback test that changes envelope world_id. Here both the envelope and world are valid and mutually consistent. Identify the earliest selection or rotation decision that went wrong. Report the minimum fix boundary and regression cases without editing the game.

## Gameplay and pacing

- Independently reconcile all active time, initial credit, sample versus draw timestamps and scored tick counts. Include the Fast trial in which the draw crossed tick 20. Distinguish a scripted input that missed a specific tick from an engine that drops a player command. Test an actual tap during catch-up. Check that pausing before a power cast is reliable.
- Report player-visible waits for new, replacement, primary restore, recovery and quit. Separate cold renderer startup from steady-state work. Verify the UI remains usable during waits. Keep the proposed five-second budget distinct from binding requirements.
- Assess whether the owner can conduct a meaningful 30-minute desktop play session. Record the visible 832×468 overlap and any loss of control or explanation. Respect the decision to defer physical hardware testing.
- Keep long-session archive work at design review only. Verify the measured Focus rain boundary and actual recovery, including saved and live state at 4236. Do not call 4224 the universal cutoff.

## Return

Lead with the most serious reproducible findings, file and line references, setup, observed and expected results, and whether each defect is inherited. Include commands, versions, traces, exact pins and a seven-gate table. Give independent yes/no recommendations for a narrow corrective patch, owner play, resuming #10 on a fresh branch, 1D acceptance and any eventual integration. Separate data-loss risks from deferred optimization. Do not approve on the owner's behalf.
