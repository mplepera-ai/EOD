# Session 5 · Religion and divine economy

**R5 · Ready for Matthew's review** · [Recommended rules](R5/README.md) · [Stress results](R5/evidence/results.md) · [Exploit review and implementation limits](R5/review.md)

Matthew requested R5 and thorough stress testing before an implementation recommendation. **All five design milestones have been delivered for review.** Only the three-minute Rain target has been selected. No production rules were approved or changed.

**Recommendation.** Compare Mixed with Flat in a future isolated trial. From zero while saving, keep Rain affordable within 180 advancing ticks at 1× even with no believers, active site or temple. Limit voluntary worship to three distinct active contributors per god. Keep thanks in the story with no spendable reward. Test whether a player can deliberately time a group by repeating a cheap cast. If so, stop before adoption.

**Decision for Matthew.** Is the three-person cap worth testing at its current strength? It allows up to 50 funded Rains per hour from empty versus 20 without worship. Two contributors limit the peak to 40 but also reward spacing a trio apart. The recommendation assumes no player scheduling of worship and preserves the ability to choose a cheaper power first.

## Verification record

| Item | Record |
|---|---|
| Instructions | `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21` · [Map](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/README.md) · [Agreement](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/contracts.md) · [R5 brief](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/05-belief.md) · [Handoff](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/handoff.md) · [Integration limits](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/integration.md). No instruction delta. |
| Repository | `mplepera-ai/EOD` · `design/divine-economy`. The [R4 handoff](https://github.com/mplepera-ai/EOD/blob/b5b128b39b52c183177b0dcb2e4243f3eb29d61e/notes/parallel/belief/HANDOFF.md) at `b5b128b39b52c183177b0dcb2e4243f3eb29d61e` was the handoff-only child of `8ddbc62402cf01f0e6f322d950ffea6d9a0c711c`. Confirmed ancestry and all 16 inherited blobs. The disconnected workstation's older handoff matched the tested R4 parent exactly. Refreshed that copy from the verified branch before starting. |
| Baseline | `develop` remains `7156d5c8ac0216bc169156a94a5b321b247c61db`, game tree `ece162075f7c2b0af82dd29674770b2ef3a06f54`. Design references on main at `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3`. No applicable AGENTS.md found. |
| R5 checkpoint | [a096ef1ab613e94ee4a60a845a3d7e40ac93c35c](https://github.com/mplepera-ai/EOD/commit/a096ef1ab613e94ee4a60a845a3d7e40ac93c35c) adds five files under R5. Verified its parent, complete contents, modes and Git blob IDs against the tested copies. Preserved all 3,490 inherited file entries. This handoff is the only follow-up edit. No pending local R5 deliverables. |
| Environment | Existing GitHub branch with isolated copies of exact inputs on Windows. No local Git checkout or upstream change. Python 3.14.8, standard library and assertions. No new engine, renderer, save, device or benchmark session. Fixed event schedules and no RNG. |
| Dependencies | Inherited [R1](R1/balance.py), [R2](R2/check_prayers.py), [R3](R3/check_shrine.py) and [R4](R4/check_temple.py) at the starting parent. Original source and archive checks in those calculators. [Shared home](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/first-home.json) Git blob `c6b5fac2f6244de9f786d2651a8c64f264b23a4f`. No sibling prototype dependency. Participation, supply, target availability, timing and the malformed claims are supplied examples. |
| Exchange | [R5/review.md](https://github.com/mplepera-ai/EOD/blob/a096ef1ab613e94ee4a60a845a3d7e40ac93c35c/notes/parallel/belief/R5/review.md) and [R5/evidence/results.md](https://github.com/mplepera-ai/EOD/blob/a096ef1ab613e94ee4a60a845a3d7e40ac93c35c/notes/parallel/belief/R5/evidence/results.md) at the tested revision are available to foundation, construction, villagers and graphics for review. [R3](R3/B-G.md) and [R4](R4/B-G-V.md) retain their original examples. No new integration contract or external approvals. |

### Reproduce

Verify the branch, upstream and any later changes first. Do not overwrite another contributor's work. At this handoff the diff from the tested checkpoint should contain this file only.

```sh
git status --short --branch
git merge-base --is-ancestor a096ef1ab613e94ee4a60a845a3d7e40ac93c35c HEAD
git rev-parse HEAD:game
git diff --name-status a096ef1ab613e94ee4a60a845a3d7e40ac93c35c HEAD
python -B notes/parallel/belief/R1/balance.py
python -B notes/parallel/belief/R2/check_prayers.py
python -B notes/parallel/belief/R3/check_shrine.py
python -B notes/parallel/belief/R4/check_temple.py
python -B notes/parallel/belief/R5/check_economy.py
```

Also run R2 through R5 with `--home PATH` using the exact original shared fixture. Check pins and LF digests on any discrepancy before regenerating evidence.

| Tested path | SHA-256 of LF bytes |
|---|---|
| [R5/README.md](R5/README.md) | `2dfc203eef407d1d306f2b4a59a03319067ae786b04a16095910f8a0f855fadf` |
| [R5/review.md](R5/review.md) | `a6552d2a0d1133a254750a3b4ce776b4342495b6c3f020dffed9f958215fa4ff` |
| [R5/budgets.py](R5/budgets.py) | `67b511f247b9009190d941356cdafdf6b49ca0bc04cb5a16ed0589f6a07d5f6e` |
| [R5/check_economy.py](R5/check_economy.py) | `f2979ee185b5ad50ae129a639a3f9683cef3d7dbd9aea78ca5282e758176d077` |
| [R5/evidence/results.md](R5/evidence/results.md) | `38f3f158d71bfab4c2dd41b359fd2727cee98add91de84a193e88f63fdd0c619` |

**Expected and observed.** All normal commands exited 0. R1 reproduced 56 readings and 60 curves. R2 passed nine branches and nine control groups. The full R4 rerun that the earlier workstation disconnect prevented now passes. R3 through R5 reproduced identical per-milestone evidence under Python hash seeds 13 and 71 with the excerpt and full fixture. R5 generation used `--home PATH --write`. Rechecked R5 after publication. Intentionally disabling assertions or supplying the legacy log as the home fixture each exited 1 as expected.

**First discrepancy.** The initial hand estimate for the three-kind reward rotation was 945 points. The actual 180-tick recurrence leaves one earlier result in the 300-tick window, so three full and 57 half payments give 2,835. A second draft estimate for the Sign test missed the base-rate transition. After the 359-point gap closes, the 181st tick gives 810 points with no prayers and 1,729 with three false ones. The final assertions derive both values. The substantive duplicate-credit example and the six-person timing risk remain visible in the review.

| Review gate | Evidence and limits |
|---|---|
| Logic | 39 core histories and options, 195 observations, 140,400 tick comparisons, 46,800 additional two-contributor comparisons. A separate JavaScript check of the published tables matched all 195 cells, 78 hourly totals and 25 summary cells. |
| Compatibility | R1 mixed schedules match across all five marks. Original game and historical identities preserved. Village Life 511 / 104 belongs to 6, 11 and 14. Legacy Focus 486 / 105 belongs to 6, 12 and 13. |
| Endurance | Hour-long calculations, 17 cooldown reconstruction cuts per run and 52 Mixed prayer-window cuts. No integrated restart, performance or live endurance test. |
| Meaning | An unresolved need can expire, a family can get a home first and a village can disagree. A story alone earns nothing. |
| Experience | Proposed spending preview and outcomes. Player comprehension, agency and whether the ceiling trivializes hard choices require playtesting. |
| Scope | Design and standalone evidence only. No production edits, other lane changes, new PR, merge or sign-off. |
| Explainability | Receipt examples distinguish first relief, personal knowledge and public attribution. The timing advantage is conditional on the supplied choices. No claim of a live exploit. |

## Next eligible step

**Owner design review.** The pinned roadmap ends at R5. There is no dispatched R6 or implementation authority. Before any prototype, review the proposed cap, evidence for independent worship, exclusions, persistence requirements and acceptance tests with Matthew.

```text
Review EOD Session 5's R5 checkpoint on design/divine-economy against the latest handoff. Reproduce the stress tables, review Mixed versus Flat and Pulse, and assess the three-person cap, gratitude exclusion and timing risks. Identify any changes needed before a separately authorized trial. Review only. No implementation or merge.
```
