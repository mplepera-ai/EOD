# Codex · 1D.3.1 · Startup, session integrity and player-facing corrections

**Implement C1 and C2 only.** Start at [PR #9](https://github.com/mplepera-ai/EOD/pull/9), `gameplay/1d3-sacred-focus` at `71b7832bd48e8c072a1bbeeb8b7012a705fe6078`. Create `fix/1d3-1-gameplay` and target a new draft PR at `gameplay/1d3-sacred-focus`. Preserve all existing PR heads. Do not use the unreviewed Touch and Discovery commit as a parent.

## Controls for this assignment

Work in [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Fetch current refs, read applicable AGENTS.md and confirm the exact parent before editing. Use an isolated worktree and a single writer. Protect local changes. Retrieve this packet from branch `docs/1b-gameplay-prompts` under `notes/1b-gameplay-prompts/post-audit/`. Read [the report](evidence/INDEPENDENT_AUDIT.md), [commands](evidence/COMMANDS.md), [SHA inventory](evidence/SHA_INVENTORY.md) and [technical decision](ADR-1D.3.2.md). Inspect scripts before running them. Adapt machine-specific paths and engine location in disposable copies only. The archived probes use debug assertions. Run them in a debug-capable editor executable. Exclude scratch probes from the baseline dependency scans.

Pin Godot 4.7.2.stable.official.ed1daf0bf, Mobile renderer, GDScript, 40 villagers, fixed ticks, deterministic order, strict integer identities/centimetres, named RNG and atomic publication. Read Phase 1 Rev A 61–75 and applicable architecture and historical compatibility records. No numerical tuning, scope expansion, weakened tests, changed golden fixtures, feature work on 1E.1, phone runs, platform builds or general optimization.

Start with a failing reproduction on the parent. For every correction provide actual before and after outputs, a valid neighbor case, deterministic continuation and a clean retry. Use fresh user directories, timeouts, exit status, required terminal counts and clean logs. Explain every difference. Run normal and clean-source checks. If the pinned executable or a required test is unavailable, report exactly what is pending.

Keep evidence under a new notes directory. Commit only scoped changes, push the named branch without force and verify the remote head. Open or update the specified draft PR. Report exact parent/head, changed files, commands, logs, unresolved risks and a seven-gate assessment. Do not merge, retarget earlier PRs, close issues, claim owner acceptance or start another assignment.

## C1 · Make startup independent of debug assertions

1. In a disposable copy, reproduce F3 with the archived strip_asserts.py and h1_release_init.gd. Compare the untouched debug copy and the assertion-suppressed copy. The latter is a proxy for release behavior. Do not claim an exported release test.
2. In game/app/gameplay/starting_island.gd and the fallback in game/preview/fields.gd move every required registration and awakening outside assertions. Capture and check each result once. Preserve ID order and values. Handle any failure explicitly through the smallest necessary caller changes. Do not publish a partially initialized session or let an error path dereference a missing session. Test a forced initialization failure.
3. Check every scenario entry. For focus require an island, 40 villagers, 18 sites, 43 presences, 3 initial world objects and successful awakening. Verify these values with assertions suppressed and verify IDs against the control. Add a production-script regression that detects mutations in assertions, including multiline and inline cases, excluding test-only scripts. Commit C1 separately.

## C2 · Make three independent commits

### A. Refuse invalid identity allocation

Protect WorldSession.allocate_entity when the spell block is active. Prefer returning the existing failure sentinel 0 without consuming an ID. Preserve ordinary sessions and legitimate internal allocation for memories and the cairn. Use h3_allocator.gd plus tests across plain, rain, powers, witnesses, stories, settlement, drought and focus. Compare world, next identity, ledger, RNG, save, restore, the next valid command and continued play. Never weaken snapshot validation.

### B. Make the evidence behind a belief visible

In inspection_view_builder.gd trace the relevant belief update through its own interpretation and memory. Present a later report separately from a direct sighting. Never rewrite a villager’s interpretation to force agreement with the cairn. At seed 910003, West Ridge rain at tick 20, inspect 6, 7, 12 and 13 at tick 60 and after reload. Villager 12’s support came from direct sight. The later tentative report from 13 is distinct. Keep the reported uncertainty as a separate fact. Test a listener-only source, missing anchors, an unrelated later experience and a mixed account. Capture paired cards and the object explanation. No new meaning or belief data.

### C. Protect essential services during Move

Implement the proposed protected-space rule in the technical decision for both preview and commit, using existing authoritative site geometry. Run stone_table.gd. From the rightmost stone, try (1100,1300) at tick 0 and (820,2250) at tick 2. Reject the table destination with useful feedback and no cost, cooldown, RNG or event changes. Show that meals continue through 108 as in a matched control. Test inside, boundary and outside for each protected service, including overlaps, ordinary grass and stale commands.

**Compatibility is part of this fix.** Capture a real pre-fix save containing the formerly legal placement. Prove it still loads, preserves the original story and permits removing the stone. Do not replay its old commands under a retrospectively stricter rule. If safe versioning needs a schema or historical contract change beyond this slice, finish the independent commits and document the precise compatibility decision required. Never silently invalidate the save or reinterpret its history.

## Gameplay verification

Reproduce the eleven targeted suites (1,367 checks on #9), plus new regressions and the historical gameplay suite (5,177 checks in 56 groups on #9). Explain count drift. Run the unchanged benchmark configuration separately and verify the exact one known launcher failure. Use the disposable gameplay configuration from game/preview/README.md. Exercise notes/1d3/verify.py and restart.py, inherited 1C and 1D restarts, actual disk round trips, legacy migrations, all eight forged-save controls and the normal rendered scene where available. Preserve prior valid route digests. Include the worked West Ridge route (rain tick 20, cairn 105 at tick 56, cause 486, builders 6/12/13), the unassisted silence case, early and late responses and the five powers. Report simulated inputs separately from real play.

Stop with C1/C2 ready for independent review. The existing stall and oversized saves remain open for 1D.3.2. Do not start 1E.1.
