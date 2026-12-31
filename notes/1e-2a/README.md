# 1E.2a · Accurate and consistent villager explanations

## IV-01 through IV-04 • correction for review

Reviewed head `36ddb053698e93b224ce7e014f23e75e3357449f`. Corrected code `f7600d3dd3d25ce100b10fa9632949a0543f7e28`, game tree `fd10bb8486f052cfbd3868e63f1f4c4b68dea23f`. The integrated parent and 1E.2a assignment below are unchanged.

* IV-01 checks the creation receipt, update and shared claim before displaying a belief or linking a memory. A missing basis leaves the recorded task outcome visible.
* IV-02 checks the action, target and decision window against the current intent. Genuine repeats retain their Earlier link. Incomplete candidate rows and incorrect need keys leave a gap.
* IV-03 checks the source, observation, interpretation, creation and field site. A contradictory or late sight cannot explain a decision. Testimony remains limited to the words received.
* IV-04 checks card identities, history links, both directions of the meal link and complete terminal records. All 16 [supplemental controls](challenge.py) rejected their altered copies and accepted intact copies.

The [detached regression probe](defensive.gd) failed 58 of 109 checks on the reviewed head. All 109 passed on the correction with no script errors. The two new decision censuses through 1800 matched the reviewed logs byte for byte across 10,974 decisions. Record checks at 0/24/36 and offer checks at 12/24/96 matched after fresh-process loads.

Additional checks passed on the corrected code with Godot 4.7.2 and isolated profiles. These covered 380 need combinations, 127 inspection, 9,153 navigation and 439,531 layout checks. Both text settings at 640×360, 832×468 and 1280×720 reproduced all six prior card transcripts. Same-tick F8 replacement passed 4,308 checks. The original 30-minute session and long historical suite were not rerun for this correction.

## Original 1E.2a review record

The evidence, timings, source manifest and full-suite results below belong to the original candidate. They remain archived unchanged. The IV corrections received targeted verification only.

**Ready for independent review.** [Owner playtest](PLAY.md) · [Independent assignment](Claude_Audit.md) · [Persistence proposal](save-options.md) · [Fresh verification](evidence/verified.txt) · [Comparison transcripts](extra/review.txt) · [Walkthrough](evidence/walkthrough.mp4)

Sage was offered no task. The household did not record a cause. Alder was offered a place to set and no meal. Juniper's own record supports the West Ridge observation as soon as the card opens. All three examples now tell the same story before and after following a link.

| Source | Pin |
|---|---|
| [Dispatch](https://github.com/mplepera-ai/EOD/blob/7fd5270ca0522b171d336963d43b7cf6dcf838ee/notes/1b-gameplay-prompts/post-audit/Codex_1E_2a_Villager_Explanations.md) | `7fd5270ca0522b171d336963d43b7cf6dcf838ee` |
| main at fetch | `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3` |
| develop parent | `7156d5c8ac0216bc169156a94a5b321b247c61db` |
| Parent game | `ece162075f7c2b0af82dd29674770b2ef3a06f54` |
| Village Life reference | `76e07b073d5c47e57dbcc759085ce8253df879a3` |
| Red probes, X-01, X-02 | `ef088ec`, `3b775ed`, `bf0ac90` |
| Clean full-suite checkout | `e8a92fdc577f0d87137751801585f1d25d404ec9` |
| Tested and delivered game | `a92515ece62e7451c3b6548be024228f8380c998` |

Full-history origin fetch matched the requested parent. Village Life and the integrated 1E.2 work are ancestors. Evidence and review materials follow the suite commit on `fix/1e2a-villager-explanations`. For the exact review head use the draft head SHA or SOURCE.txt in the offline archive. The only production change is [village_book.gd](../../game/presentation/read_models/village_book.gd). No allocation, willingness, simulation, formula, clock, layout, input, save, schema or historical evidence changes. No merge or follow-on work.

## Reproduction and repair

The [original verifier](extra/historical.log) passed in a detached checkout of the pin. [Red controls](extra/red.txt) reproduced both bugs against that checkout before the production edits. Godot 4.7.2.stable.official.ed1daf0bf, assertions enabled, isolated profiles, Linux desktop, Vulkan Forward Mobile on llvmpipe for rendering. All captures use the Village Life scene. F5 is the benchmark.

| Route through tick 1800 | Decision IDs | Hungry below 1000, before → after | Hungry beside low, before → after | Two real tasks, before → after |
|---|---:|---:|---:|---:|
| Quiet | 5,464 | 811 → 0 | 1,306 → 0 | 0 → 0 |
| West Ridge Rain at 20 | 5,510 | 834 → 0 | 1,307 → 0 | 1 → 1 |

The two hunger columns overlap. [Census](census.gd) follows each newly emitted ID including tick zero, calls Why at its original snapshot and then opens the person. It reconciles the exact ordered ID list to the final ledger. [Review](review.py) compares all 10,974 rows field by field, allowing only the three specified text substitutions on this warm path. No misleading adjective remained on either surface. Historical revisits and cold openings were tested separately. No authority divergence. The first intended copy change occurs at tick 0, decision 46.

**X-01.** A positive hunger value was treated as a reason. A 1,000 willingness threshold cannot explain allocation. The low band lasts through 3,499, raised through 7,499, then urgent. The notebook now separates empty offers from an unaccepted offer (Rain 675, crop tending), leaves absent causes unknown, refuses malformed traces and keeps meal travel factual. A live activity cue supplied a second source of the adjective. The notebook neutralizes that cue locally while retaining its travel phase. The independent need band remains live. Where supported, historical hunger comes from the decision. Empty or missing traces cannot stand in for one another.

* Quiet tick 24, Sage 26, decision 219, hunger 540, no offer. The probe key `una` and a fixture comment are internal misnomers. The actual title is Sage, asserted by the checker. The prior eat action also prevents a repeat. The threshold is tested separately with no previous action.
* Alder 6, decision 46, hunger 1300, setting only. The place is ready at 7 (86) and consumed by Holly 13 at 20 (184, parents 117 and 86). The linked diner gets the relief. [Anchors](extra/logs/anchors.log) also distinguish Village event 511, object 104, builders 6/11/14 from legacy Focus 486, object 105, builders 6/12/13.
* At 12, actors 6/23/39/42/43/51 map to 110/124/137/138/139/147. At 24 those decisions retain the original explanation without carrying over a current missed-place cue or inferring priority. Rain 751 at 96 keeps Fern's two real choices. Sociability lifts conversation with Gale from 18 to 20 against prayer at 18. Idle is excluded.
* [Detached records](records.gd) check 0, 1, 540, 999, 1000, 1300, 3499, 3500, 7499 and 7500 with coherent rescoring. Sage covers all values and Alder the six at or above threshold. Later live need is varied independently. Seven missing, malformed or stale decision cases retain evidence gaps. Fresh-process reads of real ticks 0, 24 and 36 match corresponding writer transcripts. Only real snapshots enter persistence.

**X-02.** On the cold person card the creation index was empty. Why had populated it by the time Back ran. For Juniper 15 at quiet tick 24, decision 211 references interpretation 171 and creation 172 records memory 76. A matching field parent now triggers the existing incremental link index before verifying the receipt, owner, sight, place and chronology. The book keeps derived IDs, resets on replacement and extends at its cursor. No new mutable authority or per-frame whole-history traversal.

All six cold captures lacked the supported observation on the parent. All six corrected captures include it and equal both Back paths. The [rendered replacement test](replacement.gd) opens another person first, repeats both paths, replaces Quiet with Rain by F8 at 24 and restores Quiet by F8. The read model also checks time advance, restart, nine broken or unrelated memory links, legitimate water availability, and the distinction between the old reason and current activity. The aggregate covers private beliefs, direct vs reported experience, attribution, site participation, navigation, recovery and same-revision links.

| Juniper · median µs | Parent cold | Parent repeat | Corrected cold | Corrected repeat |
|---|---:|---:|---:|---:|
| 24 | 180 | 176 | 10,686 | 511 |
| 600 | 181 | 169 | 317 | 309 |
| 1800 | 300 | 279 | 403 | 297 |

[Open probe](open.gd) measured 31 new books per tick, each immediately repeated after binding, excluding bind and rendering. Shared CPU load differed. The tick-24 first lookup pays to resolve the support previously omitted. The later activities do not trigger the same receipt lookup. Those rows cannot establish an upper bound on cold history cost.

## Rendered evidence

[All 132 before/after images](extra/pics) · [First view before](extra/pics/before-640x360-normal/juniper-0.png) · [First view after](extra/pics/after-640x360-normal/juniper-0.png) · [Sage](extra/pics/after-640x360-normal/idle-0.png) · [Alder](extra/pics/after-832x468-normal/setting-0.png)

![Juniper on first opening](extra/pics/after-640x360-normal/juniper-0.png)

Both text sizes at 640×360, 832×468 and 1280×720. Real scene input for Why, Beliefs, Back, More and restart. Targeted selection pins the actor. Full tours also tap projected positions. Compare card dictionaries, chapters, links, control captions and rendered text commands. Walk every page, require no overflow, safe bounds, no overlaps, reachable hit centers, at least 48×48 targets and uncovered selection. Visual spot checks confirmed the new lines are reachable, sometimes via More. This does not establish screen-reader or device usability.

## Active expectations and counts

* `notes/1e-2/logic.gd` requires the original low band, absent meal and no Hungry or premature Holly. `offers.gd` checks both person and Why, exact no-offer wording and the single-task band. `inspect.gd` requires the absent meal on the rendered reason. `verify.py` requires the new text and forbids the old label in logic, offer and tour records. The PLAY and README examples follow the change. Reproduce the historical directories with their pinned verifier.
* `verify.py` and `negative_controls.py` default to this checkpoint's evidence. Explicit paths work for new runs. The layout count and corresponding bad-count mutation both moved. The unmodified sweep still tests the same 1,119 addresses in identical order. **447,077 checks over 2,522 pages → 439,531 over 2,481**. Exactly 24 person cards went from 3 pages to 2, 14 Why cards from 2 to 1, and 3 Why cards from 4 to 3. All 41 carried the old adjective. Variable hit and overlap counts explain why checks per page differ. See [before](extra/logs/before-breaks.log) and [after](extra/logs/after-breaks.log).
* The film stays at 356 frames. Checks rise from 34,090 to 34,108. Instrumented [parent](extra/logs/delta-before.log) and [candidate](extra/logs/delta-after.log) traces show exactly one changed layout call out of 219. At zero-based index 163, Juniper at tick 24 needs a second page on first opening. Adding More takes 15 hits to 16 and 180 checks to 198 (bounds, 15 pair comparisons, button lookup and reachable center). All other tour counts remain pinned.
* The new 12 comparison tours add 9,497 and 13,472 checks for normal and large at 640 width, 4,924 and 5,166 at each larger width per build. The replacement tour adds 4,308. No layout or hit-test rule relaxed.

## Verification record

| Gate | Result on the corrected game |
|---|---|
| Inspection and access | 127 logic, 439,531 layout, 9,153 navigation. 15 offer pages plus missing and incomplete traces at 12/24/96 before and after reload. Two casts without construction through 1800 match. |
| Determinism | 112/112 candidate comparisons plus 28/28 Village Life comparisons against integrated develop. Two routes × plain or reading × 1× or Fast × 14 marks at 0, 7, 20, 24, 28, 34, 56, 108–111, 300, 600, 1800. No first divergence in authority, ledger order, RNG, spell, IDs, reserve, memories, villagers including needs, jobs, decoded size or restored +12 continuation. Quiet and Rain end with 8,921 and 9,303 events respectively. |
| Village Life | 258 checks, 26 save/load pairs and continuations. Recomputed stats, activity and access agree. Both 2160 refusals continue to 2172. |
| Touch and Discovery | Both inherited and corrected trees pass PORT_VERIFIED. 1,367 focused checks. Historical gameplay 5,179/5,179. The older 1D.3.3a parent used by that suite has 5,177/5,177. Each separate benchmark invocation has exactly one known failure, “production gameplay shell runnable from project”. Restart matches for 1C.1 through 1D.3 are 4/5/5/5/6. |
| D1 and V1 | Scenario and wrong-slot recovery, rollback, forgeries, readback, clock, 16 atomic faults, 2 broken anchors, invalid and stale commands, allocator gap, 20 malformed storage cases, 4 failures and retry. V1 accepted 8 and rejected 48 including 3 live cases in each extended run. The candidate-only variant accepted 5 and rejected 45 without live files. |
| 1× desktop | Rain at 20. 11,687 draws and 30 checked interactions. First frame crossing 1800 seconds had tick 1799 and 0.954568 seconds pending. Tick 1800 committed at 1800.186852 s, drawn at 1800.340555 s with matching authority. Peak pending 0.999978 s. Input including checks p50/p95/max 8.652/101.682/131.378 ms, next draw 148.340/253.031/277.915 ms. Six closed-panel gaps ≥500 ms, maximum 686.296 ms. None ≥1 s. No open-panel gap ≥500 ms. The Fast run reached 108 in 142 draws. These are software desktop observations. |
| Project and rendering | 11 rendered profiles. [Full counts](evidence/progress.txt). 356 frames at 4 fps, 89 seconds. Project ZIP checked, game files compared, direct Vulkan startup, extracted normal (10,416), rendered offers (6,383) and Fast continuation. Godot source only. |
| Negative controls | [Aggregate](evidence/controls.txt) accepted intact and restored copies and rejected 7 corruptions. [Targeted](extra/challenge.txt) accepted all 11 originals and rejected both hunger errors, priority, lost table outcome, lost observation, foreign memory, order dependence, missing row, duplicate ID, skipped route and missing completion at their own gates. |

### Adjacent save checks

Each last save restored in another process. The next tick refused on the decoded bound with both generations unchanged. Live +12 from refusal and restored +13 from the last save agree in both builds. These are fixture boundaries. [Raw and stored sizes, stage timings and design alternatives](save-options.md).

| Fixture | Last / refused | Continuation tick and canonical SHA-256 |
|---|---|---|
| Quiet | 2123 / 2124 | 2136 `7d664a87566a80ab541cc6ac8ee8aed7f506e27e94823751cb9267b6e8787215` |
| Rain | 2063 / 2064 | 2076 `e7056bac4736ff505c9117568c0568fd77e3ad78f981c1404605bc0596a89646` |
| Focus | 4223 / 4224 | 4236 `cccd78b4431431a1bdd4898cd230500979250dd448aa79bc9d6b77813d67db8b` |

### Evidence and interruptions

[Source hashes](extra/source.sha256), [engine starts, commands, exits and pre-trailer hashes](extra/engines.txt), [probe journal](extra/progress.txt), [suite transcript](extra/run.log), [driver](extra/commands/full.txt), [fresh logs](evidence/logs), [additional probes](extra/logs), [packaged checksums](SHA256SUMS). The full runner worked from a clean detached worktree and new external directory. No long test was resumed from retained evidence. The wrapper forwards arguments to the official executable. Its stdout hash precedes any EXIT trailer added by the harness. Final retained files have their own hashes. The local journal identifies the tested source and output paths. Match source, accepted terminal, clean log and hash before reusing a successful stage. Preserve earlier output separately on failure and resume only the missing suffix. Never combine different game trees.

The [first detached fixture](extra/attempt1/records-24-write.log) assumed willingness depended only on the threshold. The prior meal also blocks a repeat. Godot logged assertions despite exit zero. That attempt was excluded, the fixture corrected and all three writer/reader pairs passed cleanly. Two exploratory calls to the adjacent checker before its route and D1 inputs existed ended with missing-file errors recorded in the journal. The complete fresh verifier ran after all dependencies were produced. Raw evidence excludes writable profiles, local saves, generated worktrees and intermediate movie frames. Historic artifacts are reproducible at their original pins.

### Engineering assessment

Scores reflect observed coverage for this correction only. On this scale 5 means the specified technical checks passed, 4 means a material review or measurement remains and 3 means a known user-facing limitation remains. No score confers acceptance.

| Dimension | Score | Basis |
|---|---:|---|
| Logic | 5/5 | Full decision census, coherent thresholds, missing-data cases and linked outcomes |
| Compatibility | 5/5 | Pinned desktop comparisons, history, saves, continuation and restart checks |
| Endurance | 4/5 | Clean 30-minute run, finite save horizons and occasional long frames |
| Meaning | 4/5 | Grounded distinctions and uncertainty. Unbriefed interpretation still pending |
| Experience | 3/5 | Stable Back and reachable pages. Cold lookup cost, extra pagination and owner comprehension need review |
| Scope | 5/5 | One production read model. Persistence work limited to observation and proposal |
| Explainability | 5/5 | Actor, source, decision, offer, observation, receipts and explicit evidence gaps traceable |

Independent verification, owner comprehension, Windows-specific testing and device qualification remain pending. No export, optimization campaign, autosave, reserve renewal, walking or household change was undertaken.

## Reproduce

Use a new clean full-history checkout with the specified Godot on PATH, an available Vulkan display, ffmpeg, ffprobe, Python 3.10+ and standard Linux archive tools. Run from the root. These are long, serialized desktop and headless tests. Each run needs fresh external directories.

```bash
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1
out="$(mktemp -d)"
bash notes/1e-2/run.sh "$out/fresh"
python3 notes/1e-2/verify.py "$out/fresh"
python3 notes/1e-2/negative_controls.py "$out/fresh"
bash notes/1e-2a/probes.sh "$out/extra" "$out/fresh"
```

Offline from the repository or review ZIP, use the following. The ZIP includes the required reference inputs and its own MANIFEST.sha256. Engine reruns require the full Git history.

```bash
sha256sum -c notes/1e-2a/SHA256SUMS
python3 notes/1e-2/verify.py
python3 notes/1e-2/negative_controls.py
python3 notes/1e-2a/review.py notes/1e-2a/extra/logs notes/1e-2a/evidence
python3 notes/1e-2a/challenge.py notes/1e-2a/extra/logs
```
