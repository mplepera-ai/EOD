# Echoes of Divinity · Independent audit · Draft PRs #1–9 and the integrated gameplay candidate through 1D.3

Auditor: Claude (independent of the PR authors). Date: 27 Dec 2026. Read-only review: no game source edits, PR changes, merges, retargeting, tags, comments or Phase 1E work. All probes ran in disposable scratch copies with isolated user data.

## Verdict in one paragraph

All nine pinned heads are intact, every reported test count reproduces exactly on Godot 4.7.2 stable, and the 1D.3 worked fixture is real: rain on West Ridge at tick 20 leads, through individual perception, one spoken claim and three individual decisions, to object 105 at tick 56 (event 486, builders 6, 12 and 13). The logic, determinism, save integrity and cross-build compatibility of the gameplay stack are strong. **But the continuous island introduced in #8 and extended in #9 cannot sustain a play session.** Each simulated tick re-validates the whole history from tick 0, so a tick costs 0.7 s at tick 110 and 5.9 s at tick 602 on an idle desktop, and an 1,800-tick session (30 minutes at 1×) produces a 7.7 MB save, above Document 70's 5 MB hard limit. Every playable scene also loses its island in a release export because registration happens inside `assert()`. **Recommendation: hold all nine PRs. Do not start 1E.1 on the current head, do not accept 1D, do not integrate gameplay into main and do not close 1A.4.** Two bounded corrections (1D.3.1 for release-safe startup, allocator contract, the misleading judgment card and stone placement; 1D.3.2 for endurance and save size after a chief decision) should land first. On the mobile line, #2 still lets a stale or null intent commit beside a new decision and needs one bounded correction.

## 1. Blockers and defects, in player-impact order

Severity scale: **High** blocks acceptance or makes the slice unplayable in an expected use. **Medium** is a real defect with a workaround or limited reach. **Low** is internal or latent. "First bad" is the earliest pinned revision that shows the defect.

### F1 · High · New · The continuous island slows to a stall within minutes

| | |
|---|---|
| Affected | #8 `52c4d6c` (first bad: removes the 72-tick cap for `drought`), #9 `71b7832` (`focus`). #3–#7 are bounded at tick 72 and only show frame hitches (0.36 s per tick at tick 72 in #7). |
| Where | `game/app/bootstrap/world_session.gd:406-430` (`_advance_spell` publishes through `_commit_candidate`, line 109-110, which calls `Validation.valid_snapshot`) → `persistence/snapshots/settlement_validation.gd:70-89` rebuilds the island at registration and replays **every tick from 0** (`for tick in range(saved.tick+1)`) on every advance and cast. `app/gameplay/simulation_runner.gd:33-34` calls `advance(1)` up to four times per frame inside `_process` (`preview/first_miracle.gd:187`). |
| Reproduce | `probes/tick_cost.gd`: `godot --headless --path game --script res://audit/tick_cost.gd -- focus 24,56,108,200,300,450,600 rain20` |
| Expected | A 1× session advances one tick per second of real time without multi-second frame stalls for the full-scenario 30-minute rendered playthrough required by Rev A 71 and 73 (Endurance). |
| Observed (idle 2-core VM, median of 3 ticks) | 0.20 s at tick 26 · 0.41 s at 58 · 0.73 s at 110 · 1.27 s at 202 · 2.08 s at 302 · 3.61 s at 452 · **5.88 s at 602**. The 1× scene falls behind real time around tick 150 (about 2.5 minutes); Fast (four ticks per second) falls behind around tick 35. Each advance blocks the frame, so the island freezes for seconds at a time and the runner's pending backlog only grows. Under concurrent load a single tick took 27 s at tick 1080 and 99 s at 1800. Loading the 1800-tick save took 45–50 s. |
| Confidence | High. Deterministic, measured at six checkpoints, root cause read in source. |
| Narrow correction | Requires a chief decision (see C3). Keep full replay at the external boundaries (load, restore, save) and validate each live tick and cast against the published prefix in time proportional to the transaction, as the plain session already does with `incremental_tick_validation.gd`. Do not weaken what a save proves. |
| Retest | `tick_cost.gd` on the corrected head: one tick at 600 and at 1800 within an agreed desktop budget (suggest under 50 ms), identical canonical digests against the current head through tick 600, `focus_restart.gd` and inherited restarts byte-identical. |

Performance tuning is deferred, but this is not tuning: cost grows with elapsed time without bound, so the slice cannot be played for the length its own acceptance plan requires on any hardware.

### F2 · High · New · A continuous session exceeds the Document 70 save budget

| | |
|---|---|
| Affected | #8 (first bad), #9. |
| Where | Every routine lifecycle record and decision is kept with `"retention_policy":"full"`: `simulation/humans/settlement_routine.gd:93`, `field_response.gd:52`, `sacred_focus.gd:58,123`. Generic ceiling `persistence/save_service.gd:7` (`MAX_BYTES 10000000`) predates the continuous profile. |
| Reproduce | `probes/h2_save_growth.gd -- focus rain20 56,108,300,600,1080,1800`, then `probes/h2_reload.gd -- focus_rain20` in a fresh process with the same user-data folder. |
| Expected | "Normal First Miracle save remains under 2 MB warning / 5 MB hard limit" (Rev A 70; also 71). Rev A 73 acceptance: "Normal save below frozen hard limit". |
| Observed (real files written by `SaveService`) | #9 rain at 20: 750,035 B at tick 56 · 1,103,783 at 108 · 1,930,351 at 300 · 3,106,340 at 600 · 4,937,171 at 1080 · **7,678,250 at 1800**. #9 silence: 682,015 · 989,375 · 1,707,706 · 2,792,467 · 4,436,318 · **6,923,812**. #8 drought, rain at 20: 739,280 · 1,077,905 · 1,823,885 · **2,895,712 at 600**. The 2 MB warning is crossed near tick 318 (rain) or 381 (silence); 5 MB near tick 1097 (rain) or 1243 (silence). By linear extrapolation (about 3.8 KB per tick) the 10 MB service ceiling would refuse saves near tick 2400, about 40 minutes in. |
| What drives it | Ledger 97.6% of the 1800-tick file. Decision events 61.7% (1,837 records, about 2.2 KB each with full utility traces); meal and rest task lifecycles about 28%; threshold crossings 2.6%. Memory frames stop growing after tick 108 (23 frames, 103 KB). Time and routine events drive the excess, not retained frames. |
| Reload | In-process reload at 1800 continues identically. A fresh process loads the 1800-tick file in 50 s, continues 12 ticks and re-saves 7,724,322 B. The last-good slot and backup path work. |
| Confidence | High. Byte counts are deterministic and match the preliminary probe to the byte at 56, 108 and 1800. |
| Narrow correction | Chief decision plus ADR (C3). Retention or compaction of routine and decision records must keep every WHY chain the game exposes. Do not raise limits or refuse valid saves. |
| Retest | Same probe: 1800-tick save under 5 MB (ideally under 2 MB) with identical continuation and explanations before and after reload. |

### F3 · High (any release export) · Existing, compounded · Release builds start with an empty island

| | |
|---|---|
| Affected | Main `c2b8cde` already registers the island, presences and stones inside `assert()` (existing since the Initial Upload). #3 adds `assert(session.awaken())` to the rain preview's standalone path. #7, #8 and #9 add their new sites inside `assert()`. |
| Where (#9) | `game/app/gameplay/starting_island.gd:9, 26, 30-31, 34, 36, 37, 38`; `game/preview/fields.gd:23`. GDScript release exports skip assert statements entirely, including their side effects. |
| Reproduce | `tools/strip_asserts.py <copy>/game` (removes production `assert(...)` statements exactly as a release export would), then `probes/h1_release_init.gd` on both copies. |
| Expected | Same world in debug and release. |
| Observed | Debug: island present, 4 sites (18 in focus), 43 presences, 3 objects, `awaken` succeeds. Assert-stripped: no island, 0 sites (the four commons fail because no island exists), 0 presences, 0 objects, `awaken` fails, and the rain preview path raises `Invalid access to property or key 'spell'`. Main shows the same empty island in the plain session. |
| Confidence | High for the mechanism (Godot reference plus proxy). A real release export was not built: no matching export templates were available and phone builds are out of scope. |
| Narrow correction | C1. |
| Retest | `strip_asserts.py` copy gives the same `H1` lines as debug; a lint test fails on any production `assert()` whose argument calls a mutating method. |

### F4 · Medium · New in #9 · The villager card contradicts the cairn's explanation

| | |
|---|---|
| Where | `game/presentation/read_models/inspection_view_builder.gd:173-187` (`judgment`) reports the **latest** memory with a known meaning, not the memory that supports the belief. |
| Reproduce | `probes/card_reload.gd` (focus, rain on West Ridge at 20, inspect at 60). |
| Observed | The cairn card says `12 · saw · devotion`. Villager 12's own card says `Heard of rain · I'm unsure.` with Devotion 130. 12 actually built from direct sight read as "possible keeper"; the "unsure" line belongs to the later tentative report from 13 (claim 384). The cards agree before and after a disk reload, so this is a presentation rule, not a persistence fault. |
| Expected | Rev A 72: production UI "may summarize evidence; it may not invent motives". The basis shown for a belief must be the evidence that changed it. |
| Narrow correction | C2 (part of 1D.3.1). |
| Retest | Card for 12 names direct sight and the keeper reading; a card for a villager with both sources shows both; reload equality kept. |

### F5 · Medium · New in #7 · One Move can stop a household from eating

| | |
|---|---|
| Where | `game/simulation/environment/power_targets.gd:23-44` (`blocked`, from #4) excludes crops, houses, mill, pond and current occupants, but not the meal and rest sites added in #7 (or the water point, field sites and clearing added in #8–#9). `settlement_routine.gd:105` and `:166` then treat the stone's presence as an occupant. |
| Reproduce | `probes/stone_table.gd`: move the rightmost stone to (1100, 1300) at tick 0 and to (820, 2250) at tick 2 (two legal moves, 2 reserve). |
| Observed | The stone's presence joins eat site 40. By tick 108 the completed meals of the household served by that table fall from 5 to 0, blocked or cancelled meals rise from 5 to 9 and two lane villagers' hunger reaches 4080 bps (control 480 and 1680). Villagers never adapt; their card shows only "Blocked · place taken". |
| Confidence | High for the behavior. Whether a stone on a table should be allowed is an owner decision. |
| Narrow correction | C2: either reject destinations inside authored service sites with clear feedback, or treat objects as obstacles the routine reports and routes around. |
| Retest | Same probe: second move rejected with feedback (or meals continue), all other move cases unchanged. |

### F6 · Medium · Existing on main and the A6.1 bridge, not fully fixed in #2 · A stale or null intent can publish beside a new decision

| | |
|---|---|
| Where | Mobile line `game/app/bootstrap/incremental_tick_validation.gd` (A6.2 `valid()`, lines 298-372) validates decision records and changed intents but never proves that each actor's final intent equals its last staged decision. The gameplay line fixed this in #4 (`incremental_tick_validation.gd:68-73` at #9). |
| Reproduce | `probes/h4_decision_mismatch.gd`: tick 132, food-only context for actor 6, stage the tick-144 transaction, then replace actor 6's new intent. |
| Observed | Main, A6 and the A6.1 bridge accept all five substitutions; by tick 156 the ledger has 127 events instead of 126. #2 rejects copied substitutions, but only because its ownership rule (`_valid_owned_villager`, line 70) notices fresh copies of other fields. A surgical in-place edit of `current_intent` alone (prior idle intent or null) still commits on #2 and adds the extra decision at 156. #4 and #9 reject all variants and leave world, ledger, digest and next ID untouched; a clean retry then matches the control. |
| Confidence | High. This is fault injection into a staged transaction, not a player action. It shows the validator is not a complete proof. |
| Narrow correction | C4 (on #2). |
| Retest | All six probe variants rejected on #2 with unchanged identity, digest and next ID; clean retry continues to the same tick-156 state. |

### F7 · Low · New in #3 · One accepted `allocate_entity()` call permanently breaks an awakened session

| | |
|---|---|
| Where | `game/app/bootstrap/world_session.gd:75-76` mutates the live allocator without validation; spell validation requires an exact allocator position (`spell_validation.gd:26`, `witness_validation.gd:45`). |
| Reproduce | `probes/h3_allocator.gd -- plain rain powers witnesses stories settlement drought focus` |
| Observed | Plain sessions stay valid. In all seven awakened profiles, after one call the snapshot is invalid, `advance_time(1)` and `advance_time(12)` fail, save is refused ("Invalid slot or snapshot") and casts fail. First seen at #3 (rain profile). |
| Reach | No production caller; only historical tests call it on plain sessions. Not a player action. |
| Narrow correction | C2: reject allocation on awakened sessions (or stage, validate and publish it) with no mutation on rejection. |
| Retest | Probe shows allocation refused (or valid) and the session still saves, advances and casts. |

### Observations (not blockers)

* **Unreviewed 1E.1 work exists.** `gameplay/1e1-touch-discovery` at `e2d20e8` (one commit, 5 files, preview and tests only) was pushed before this audit, although the 1D.3 prompt says "Do not start it" and the queue requires review before advancing. Not audited here.
* **Stale queue index.** `notes/1b-gameplay-prompts/README.md` still names 1C.1 as the next assignment.
* **#2 changed two accepted historical test files** (`tests/phase1a41.gd`, `tests/fixtures/phase1a41_fault_session.gd`) because its validator is identity-based: a clean candidate rebuilt by snapshot round trip is now rejected. The change is explained and no fault mode was removed, but Rev A 73 §5 requires an explicit disposition: "No existing accepted assertion may be removed/weakened without explicit disposition."
* **Lifetime reserve cap.** Presence grants stop after three (`sacred_focus.gd:10`). In a continuous world the god eventually has no powers at all. Tuning is provisional; owner play should judge it.
* **Narrow emergence.** The focus appeared for rain on West Ridge at every tested tick from 14 to 22 (14, 16, 18, 20, 22), and not for rain there at 24, 30 or 42, for rain on Mill Field or East Meadow at 20, or for a sign. The only qualifying listener (6) clears the thresholds by 10 bps of recognition and 5 bps of reverence. Raising reverence to 106 or recognition to 211 prevents construction; raising devotion to 131 swaps builder 12 for 14; 142 prevents it. The rules are load-bearing as claimed. Whether this feels discoverable is an owner question.
* **Player-facing IDs.** Cards show raw IDs ("7 saw rain… told 6", "SELECTED / ID 105", "Site 65"). Fine for review, not for players.

## 2. The four preliminary findings

I designed my own probes first, then read the preliminary document.

| Finding | Status | Reason |
|---|---|---|
| A · Release initialization | **Confirmed and extended** | Same empty island in the assert-stripped proxy. Extended: main already has it (existing defect), the rain preview's standalone path also asserts `awaken()`, and the four commons fail as a consequence because no island exists. Proxy only: no release template was available. |
| B · Continuous saves | **Confirmed and extended** | On 4.7.2 the saved file sizes match the preliminary run to the byte (750,035 · 1,103,783 · 7,678,250). Added: silence control (6.92 MB at 1800), #8 (2.90 MB at 600), the breakdown by record type, the fresh-process reload, and the per-tick cost growth (F1), which is the larger player problem. |
| C · Allocation boundary | **Confirmed** | All seven awakened profiles become unsaveable and unable to advance after one call; plain sessions are unaffected. No production caller; first bad #3. |
| D · Mobile decision mismatch | **Qualified** | Confirmed on main, A6 and the A6.1 bridge for every variant. On #2 copied substitutions are rejected, but only incidentally; the surgical in-place substitution the preliminary probe used still commits, exactly as reported (next ID 128 instead of 127 at tick 156). Disproved on #4 and #9, which reject all variants with full rollback. |

## 3. Reproduction record

**Engine:** `Godot_v4.7.2-stable_linux.x86_64`, `4.7.2.stable.official.ed1daf0bf`, SHA-256 `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`. Ubuntu 24.04, 2 vCPU, 7 GB. Mobile renderer. Rendering under Xvfb with Mesa llvmpipe (software Vulkan 1.4.318). Each run used a clean detached worktree per revision, fresh `XDG_DATA_HOME`, `XDG_CONFIG_HOME`, `XDG_CACHE_HOME` and `HOME`, a hard timeout, separate stdout and stderr, and strict parsing of the final summary line. Scripts were read before running. The gameplay launcher configuration was a disposable copy with the two documented `project.godot` substitutions; the committed Android configuration was run unchanged.

**Independent runner** (`tools/run_suites.py`). Every targeted run: exit 0, exactly one terminal marker, zero `FAIL` lines, no script or engine errors, empty stderr.

| Revision | Targeted suites (checks/failures) | Historical gameplay | Committed Android |
|---|---|---|---|
| main `c2b8cde` | — | 5,159 / 0, exit 0 | 5,159 / 1, exit 1 |
| preview `a0451fe` | preview 26/0 | 5,159 / 0 | 5,159 / 1 |
| #3 `6ea7be0` | preview 26, dry spell 115 | — | — |
| #4 `d44d862` | preview 26, dry spell 115, decision 32, powers 372, input 9 | — | — |
| #5 `cd8483b` | witnesses 149, powers 372 | — | — |
| #6 `ff23bfe` | stories 91, witnesses 149 | — | — |
| #7 `4123de1` | settlement 157, stories 91 | — | — |
| #8 `52c4d6c` | drought 160, boundaries 134, settlement 157 | 5,175 / 0 | 5,175 / 1 |
| #9 `71b7832` | all eleven: **1,367 / 0** | **5,177 / 0** | 5,177 / 1 |
| #1 `f255459` | A3 1,601, A4 47, A5 57, A6 49 = 1,754 / 0 | — | — |
| bridge `eab0d9f` | + A6.1 387 = 2,141 / 0 | — | — |
| #2 `77c52aa` | + A6.2 973, ownership 57 = 3,171 / 0 | 5,161 / 0 | 5,161 / 1 |

The only Android failures, everywhere: `FAIL: production gameplay shell runnable from project` and its group line `FAIL P1A3 Gameplay shell and boundaries (n checks)`, exit 1. Not counted as passing. The authors' `notes/1d3/verify.py` also printed `VERIFIED` with the same counts.

**Count reconciliation.** Historical totals rise by exactly two per new simulation file (two recursive boundary scans): 5,159 → 5,161 (`dry_spell.gd`) → 5,163 (`power_targets.gd`) → 5,169 (three witness files) → 5,171 → 5,173 → 5,175 → 5,177 (`sacred_focus.gd`). #2's +2 come from its edited `phase1a41.gd`. No unexplained drift.

**Determinism and disk.** `notes/1d3/restart.py`: all six modes match the uninterrupted suffix (authority at 56 `54d569af…`, at 108 `cf8db8eb…`, ledger `6a6f410e…`, RNG `6055fbe9…`, next draw 2439769024, 765 events). Inherited `1c1`, `1c2`, `1d1`, `1d2` restarts are byte-identical between #8 and #9. `aftermath.gd`: `AFTERMATH_OK`, 13 meals and rests after tick 144. Saves written by #4 (powers), #7 (settlement) and #8 (drought, two ticks) load in #9 in a fresh process and continue to the writer's own digest. Eight re-signed forgeries (reserve +1, one cell +1 moisture, extra water unit, dropped event, villager moved 1 cm, devotion +1, RNG state +1, float tick) are all rejected; the unchanged control loads. This is the in-memory versus disk distinction the brief asked for: every disk claim above used real files through `SaveService`.

**Rendered.** `godot --path game --rendering-method mobile --resolution 1280x720 res://preview/sacred_focus.tscn` launched cleanly (exit 0, no errors). `preview/focus_capture.gd` ran its injected-touch route to `FOCUS_CAPTURE_OK` and wrote eight frames (`rendered/`), including selection of 6 and 7, the assembly at 52, a checkpoint restore, the cairn card at 60, the visit, the prayer and the silence replay. These are desktop software-Vulkan frames with simulated touch, not owner or phone evidence.

**Unavailable evidence.** The GitHub Actions run 52160439269 could not be read (API 403 for this session; the page is outside the fetch allowlist), so I relied on local reproduction instead. No release export, phone, Android or iOS build, profiler or owner play. Timings come from a 2-core VM; F1's 1080 and 1800 figures were measured under concurrent load and are labeled as such.

## 4. Per-PR challenges

**#1 · A6 recovery.** 89/89 manifest entries match committed bytes. The restored regression inventory (`de80962`) is already on main, so main needs no recovery file from #1. The A6 numeric probe still fails 2 of 10 at tick 192 (latest cause and atomic rejection), as documented; A6.1 and A6.2 pass 10/10. Merging into live main conflicts only in the root `README.md`. Unique content: the A6 benchmark changes and `docs/pass-a6/` records, all carried forward by the bridge and #2.

**Bridge · `review/pass-a6.1`.** 93/93 manifest entries, 2,141 / 0, numeric 10/10. It accepts every stale or null intent variant (F6). Disclosure: I built A6.1 earlier in this project, so my observations on the bridge are limited to reproduction; its independent review is on `audit/pass-a6.1-independent`.

**#2 · A6.2.** 96/96 manifest entries, 3,171 / 0, history 5,161 / 0 and 5,161 / 1. Exact numeric types, read-only ownership and ordered crossings are well covered by its 61 rejected cases. The decision-to-intent proof is still missing (F6). The 155 + 2.1 runner change and preflight controls are scheduling diagnostics; they reproduced as described in its records, but they measure nothing physical.

**#3 · 1B.1 rain.** Field state, reserve, cooldown and crop causes live in `world.spell` and are proven by replay. Silence 0, two timely showers 18, the same field twice 9, West Ridge at tick 48 wets but saves 0, Mill Field at 38 saves 9. Identical at #9, so the 72-tick comparison survives. Introduces F7 and the asserted `awaken()` part of F3.

**#4 · 1B.2 powers.** All five powers covered by 372 checks. My edge probe (duplicate quote, stale quote, cooldown, float/bool/string targets, forged cost or serial, Object values, spend to zero) found 14/14 rejections with unchanged digests. The decision fix works on this line independently of #2 (F6). The 1B.1 save migration fixture loads.

**#5 · 1C.1 witnesses.** Catalogs are built only from the perceived fact allowlist, quality, prior familiarity and the public subject; hidden command data never reaches `Readings.build`. Spatial checks use squared centimetres from the nearest changed bed, include walking witnesses at their event-tick position, and zero attention yields no observation. Duplicate delivery is sealed by `spell.through`.

**#6 · 1C.2 stories.** A claim needs reciprocal socialize decisions, a speaker-owned memory, a listener in reach and the configured budgets. The listener perceives only the spoken words. Witness 12 later hears 13's tentative claim and keeps both memories (83 direct, 102 heard). Witness 9 keeps a direct "unsure" memory and a heard "possible keeper" one.

**#7 · 1D.1 settlement.** Execution is bound to the live decision, occupied places are respected, interrupted trips cancel, and relief happens once. Introduces F5.

**#8 · 1D.2 drought.** The water allowance is conserved (the session refuses any tick where free, held, carried and delivered stop summing to two), including through 1800 ticks. At the 66-tick harvest, silence leaves **6** beds, rain at 20 leaves **12** and rain at 42 leaves **8**, on both #8 and #9, matching the claims. Activity continues after the old 72-tick end. First bad revision for F1 and F2.

**#9 · 1D.3 focus.** The fixture reproduces exactly: 7 sees shower 176 and tells 6 (claim 241); 6 has no direct memory of 176; 12 and 13 witnessed it; builders 6 (recognition 210, reverence 105), 12 (212, devotion 130) and 13 (231, devotion 141); object 105 at (−3400, −600) on clearing 65 at tick 56 through event 486. The individual conditions are load-bearing (threshold experiments above). The one-object rule, slow capped grants and the no-focus route (silence: 6 beds, no stones, routines continue) hold. The site card degrades to "The story of these stones is incomplete." when the claim link is broken. The temporary wrong-root commit `37f61c7` placed the #8 game tree at the repository root; `0f16a75` restored the full root. No #8 path is missing or renamed, settings are unchanged, and the final game tree `5cc7450…` equals the tested commit `f3441fb`. The only later change is removal of the branch-only workflow `.github/workflows/1d3-checkpoint.yml`, whose four legs I reran locally. Introduces F4; compounds F1, F2 and F3.

## 5. PR dispositions

| PR | Current SHA | Actual target | Observed tests | Unresolved risk | Recommendation |
|---|---|---|---|---|---|
| #1 | `f255459` | `main` (live `c2b8cde`; PR metadata base `aa576ab`) | 1,754 / 0; numeric 8/10; manifest 89/89 | Tick-192 publication defect; README conflict | **SUPERSEDED CANDIDATE** |
| #2 | `77c52aa` | `review/pass-a6.1` | 3,171 / 0; history 5,161 / 0 and 5,161 / 1; manifest 96/96 | F6 intent proof gap; edited historical tests; no physical evidence | **CORRECT** (C4) |
| #3 | `6ea7be0` | `preview/first-miracle` | 141 / 0; rain outcomes reproduced | Introduces F7 and part of F3 | **HOLD** for stack correction |
| #4 | `d44d862` | `gameplay/1b1-drought-rain` | 554 / 0; edge probe 14/14; intent fix verified | Inherits F3, F7 | **HOLD** |
| #5 | `cd8483b` | `gameplay/1b2-divine-powers` | 149 + 372 / 0 | Inherits F3, F7 | **HOLD** |
| #6 | `ff23bfe` | `gameplay/1c1-local-witnesses` | 91 + 149 / 0 | Inherits F3, F7 | **HOLD** |
| #7 | `4123de1` | `gameplay/1c2-stories-travel` | 157 + 91 / 0; save loads in #8, #9 | Introduces F5; extends F3 | **HOLD** |
| #8 | `52c4d6c` | `gameplay/1d1-working-settlement` | 451 / 0; history 5,175 / 0 and 5,175 / 1; 6/12/8 reproduced | First bad for F1, F2 | **CORRECT** (C3, on top of the stack) |
| #9 | `71b7832` | `gameplay/1d2-drought-silence` | 1,367 / 0; history 5,177 / 0 and 5,177 / 1; restarts 6/6; fixture and render reproduced | F1, F2, F3, F4 | **CORRECT** (C1, C2, C3) |

None is READY FOR REVIEW. A clean diff and passing suites are not approval: the blockers above are outside what the suites measure.

## 6. Integration strategy (advice only, nothing executed)

**Gameplay family.** Main has not moved since `c2b8cde`, and the stack is strictly linear: main → preview `a0451fe` (one commit, six new preview files, no shared-file edits) → #3 … #9. It can fast-forward main without a rebase. Land C1, C2 and C3 as new commits on top of `gameplay/1d3-sacred-focus` (or a `1d3.1` branch targeting it), then review #3–#9 plus corrections as one integration candidate. After acceptance, merge into main with a fast-forward or merge commit. **Do not squash:** every verification record pins tested SHAs (for example `f3441fb`) and parent comparisons, and a squash would orphan that evidence. #3–#8 can then be closed as integrated through #9, or merged bottom-up in order, each a fast-forward.

**Mobile family.** main → #1 → bridge → #2. #1 adds nothing main still needs. Keep #2 on its review branch; after C4 and review, the owner decides whether to authorize the short Pixel run. Do not merge #2 into the gameplay line: a local trial merge of #2 into #9 conflicts in six files (`world_session.gd`, `incremental_tick_validation.gd`, `world_state.gd`, `human_maintenance.gd`, `utility_selector.gd`, `README.md`), and the gameplay spell profiles do not use the incremental validator at all. Re-derive mobile optimization on the integrated gameplay base in 1F.2, reusing #2's proofs and #4's intent rule. Preserve the unique records: `docs/pass-a6/`, `docs/pass-a6.1/`, `audit/mobile/`, `audit/pass-a6.1-independent`.

**Order for later review.** (1) C1 + C2 on #9. (2) Chief ADR, then C3. (3) Integrated review of the corrected stack with the owner play sheet and a real 30-minute run. (4) Then authorize 1E.1 on the corrected head and rebase the existing 1E.1 branch onto it. In parallel on the mobile line: C4, review of #2, owner decision on the Pixel run, then close #1.

## 7. Gates and decisions

| Gate (Rev A 73) | Score | Evidence |
|---|---|---|
| Logic | **FAIL** | Debug-build rules verified in depth (suites, outcomes, threshold experiments, forged saves), but release startup (F3) and the allocator contract (F7) fail, and F5 is an unhandled rule interaction. |
| Compatibility | **PASS** (software) | History 5,177 / 0; saves from #4, #7 and #8 load in #9 and continue identically; legacy fixtures; inherited restarts byte-identical. Engine and platform compatibility pending. |
| Endurance | **FAIL** | F1 per-tick cost grows without bound; F2 exceeds the 5 MB hard limit by tick ~1100. |
| Meaning | **PASS** | Independent perception, listener-only knowledge, distinct judgments, no attribution on cast; each focus condition shown to matter. |
| Experience | **PENDING** | Desktop software-rendered frames only; no owner play; F1 prevents the 30-minute check; F4, F5 and raw IDs need fixing first. |
| Scope | **PASS** (the nine PRs) | Each PR stays within its assignment. Governance note: unreviewed 1E.1 branch, stale queue index, #2's historical test edits. |
| Explainability | **FAIL** | F4: a builder's own card contradicts the cairn's explanation. Causal chains and the incomplete-story fallback otherwise work and survive reload. |

**Still needed from the owner:** the Phase 1D play sheet and an unaided 30-minute session on the corrected head, and decisions on stone placement (F5), the lifetime reserve cap and the narrow emergence window. **From hardware:** everything under 1F.2 and the open 1A.4 gate.

| Decision | Recommendation |
|---|---|
| Start 1E.1 | **Not yet.** Authorize after C1 and C2 land and the chief records a decision on C3; touch and discovery cannot be judged on an island that stalls after about three minutes. The existing 1E.1 branch should be treated as an unreviewed prototype and rebased later. |
| Accept 1D | **No.** Endurance and Explainability fail; Experience pending. |
| Integrate gameplay into main | **No.** Only after the corrected stack passes review and owner play; then fast-forward or merge, no squash. |
| Close 1A.4 | **No.** The Pixel gate result stands (STOP / OPTIMIZE MOBILE CADENCE); #2 needs C4 and there is no new device evidence. |

## 8. Bounded correction prompts

Each prompt starts from the named parent, ends at a draft PR and does not merge. Hardware, Android export and optimization beyond what is stated stay deferred. Never weaken tests or change golden data.

### C1 · 1D.3.1a · Release-safe startup

```text
Work in mplepera-ai/EOD from gameplay/1d3-sacred-focus at 71b7832bd48e8c072a1bbeeb8b7012a705fe6078 on a new branch gameplay/1d3-1-corrections. Draft PR against gameplay/1d3-sacred-focus.

Defect: GDScript release exports skip assert() entirely. game/app/gameplay/starting_island.gd lines 9, 26, 30-31, 34, 36, 37 and 38 and game/preview/fields.gd line 23 perform registration and awaken() inside assert(), so a release build starts with no island, sites, presences, stones or divine state.

Change only these call sites: perform each call unconditionally, check its result explicitly and fail loudly through an existing error path (return null or a failed result the caller handles) instead of asserting. Keep every ID, order and value identical.

Tests: (1) a failing-before test that copies the project, removes production assert statements and checks island, 18 focus sites, 43 presences, 3 objects and awaken("focus") against the debug result; (2) a lint test that fails if any non-test script contains assert( with a call to register_, awaken, cast_power, advance_time, save_ or another mutating method. Re-run all eleven targeted suites, both historical configurations, notes/1d3/restart.py and inherited restarts; digests must be byte-identical to the parent. Stop.
```

### C2 · 1D.3.1b · Allocator contract, faithful judgment card and stone placement

```text
Same branch as C1, separate commits.

(a) game/app/bootstrap/world_session.gd allocate_entity() mutates the live allocator without validation; one call on any awakened profile makes the session unsaveable and unable to advance. Make it refuse (return 0, no mutation) when world.spell exists, or stage, validate and publish it like other registrations. Failing-before test across plain, rain, powers, witnesses, stories, settlement, drought and focus: after the call the session still saves, advances and casts; plain sessions keep their current behavior.

(b) game/presentation/read_models/inspection_view_builder.gd judgment() shows the latest memory with a known meaning. At seed 910003, rain on West Ridge at tick 20, villager 12 shows "Heard of rain · I'm unsure" while the cairn card correctly says "12 · saw · devotion". Show the memory linked to the belief's supporting update, and when a villager holds both direct and heard evidence for the same origin, show both. Test 6, 7, 12 and 13 at tick 60, before and after a disk reload.

(c) Owner decision recorded in the PR: PowerTargets.blocked() must reject move destinations inside authored service sites (meal, rest, water point, field and clearing sites) with short feedback such as "Keep the table clear", unless the owner prefers that villagers report and route around obstacles. Test: moving the rightmost stone to (1100,1300) at tick 0 and to (820,2250) at tick 2 no longer stops that household's meals; all existing move tests unchanged.

Re-run everything listed in C1. No formula, retention, threshold or save-format change. Stop.
```

### C3 · 1D.3.2 · Continuous-session endurance and save budget (chief decision first)

```text
Do not implement until the chief developer records an ADR. Parent: the reviewed C1/C2 head.

Evidence: in the drought and focus profiles every advance_time(1) and cast publishes through WorldSession._commit_candidate → Validation.valid_snapshot → SettlementValidation.valid, which rebuilds the island and replays every tick from 0. One tick costs 0.73 s at tick 110 and 5.9 s at tick 602 on an idle desktop, and the scene runs up to four of these per frame inside _process. A 1800-tick session saves 7,678,250 bytes (Rev A 70 limit 5 MB hard, 2 MB warning); decision records are 62% and routine task records about 28% of the file.

Proposal for the ADR: (1) validate each live tick and cast in time proportional to the transaction against the published prefix, keeping full replay at save, load and restore; (2) bound normal-session save growth by compacting or summarizing routine lifecycle and decision traces older than an agreed window while keeping every WHY chain the game can show (cards, cairn history, belief basis).

Acceptance: one tick under 50 ms on desktop at ticks 600 and 1800; 1800-tick save under 5 MB (target under 2 MB); canonical state, ordered events, RNG and explanations identical to the uncorrected head through tick 600 where history is unchanged; restarts and inherited restarts byte-identical; forged-save rejection unchanged. No threshold, formula, population or event-order change. Stop.
```

### C4 · A6.2.1 · Prove final intents on the mobile line

```text
Work from verify/pass-a6.1-mobile at 77c52aabf42df69ce5c3ab7b88910ecd8d42c697. Draft PR against review/pass-a6.1. Mobile line only; do not import gameplay code wholesale.

Defect: incremental_tick_validation.gd valid() (lines 298-372) never proves that an actor's final current_intent equals its last staged decision. At tick 132 with a food-only context for actor 6, staging the tick-144 transaction and editing only current_intent in place (to the exact prior idle intent object, or to null) commits; by tick 156 the ledger has 127 events instead of 126. Copied substitutions are rejected only incidentally by the ownership rule.

Change: for each actor, walk its staged human.utility decisions in order, require each decision's previous_intent to equal the running intent, set the running intent to the record implied by the decision (action, target, decision ID, start, start + CADENCE, active), and require the final villager intent to equal it; actors without a decision keep their exact prior intent. The gameplay line implements the same rule in incremental_tick_validation.gd lines 63-73 at 71b7832.

Tests: failing-before cases for prior copy, prior by reference, null, prior in place, null in place, wrong owner, start, end, target and action, plus two interleaved actors and two boundaries; each must leave world identity, ledger identity, snapshot digest, latest map and next ID unchanged and allow a clean retry that matches the control through tick 156. Re-run every retained suite (A3 through A6.2 and ownership), numeric_types.gd, both historical configurations and the C156/C288 schedulers. No timing claims, no Pixel run. Stop.
```

## Package contents

`SHA_INVENTORY.md` · `COMMANDS.md` · `probes/` (every probe used, runnable from `res://audit/` in a scratch copy) · `tools/` (`run_suites.py`, `strip_asserts.py`, `g.sh`) · `logs/suites/` (per-revision JSON results and the authors' verifier log) · `logs/probes/` (every probe transcript referenced above) · `rendered/` (eight 1280×720 software-Vulkan frames from `focus_capture.gd`).
