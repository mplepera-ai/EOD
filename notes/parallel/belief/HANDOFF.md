# Session 5 · Religion and divine economy

**R3 · Ready for Matthew's review** · [From cairn to shrine](R3/README.md) · [Public packet for B and G](R3/B-G.md) · [Evidence](R3/evidence/results.md) · [Checker](R3/check_shrine.py)

**Finding.** One archived half hour contains 71 completed visits by just two people. In a second run, two showers produce no recorded cairn through tick 1800. Keep public demand separate from visit volume. The proposal needs two regulars asking for cover and a third person backing that plan. A dissenting voice remains visible. A gift or a roof adds no divine power.

**Owner direction.** Matthew requested a careful R3 only. Preserve the [R2 handoff](https://github.com/mplepera-ai/EOD/blob/2c0f40ade90d549eac345fa27e627c71555edd65/notes/parallel/belief/HANDOFF.md) and the selected Rain affordability target of **three minutes from zero at 1× while saving**, even without worship. This target is 180 advancing ticks. The other [R1 numbers](R1/README.md), [R2 attribution rules](R2/README.md) and R3 thresholds remain proposals. A shrine cannot resolve a household's shelter prayer.

**Review choice.** I recommend allowing a neighbor who has never prayed to serve as the third supporter. The two requests still require actual returns. This keeps practical support possible without giving anyone an inferred religion. No production decision is needed for the next paper exercise.

## Checkpoint

| Item | Record |
|---|---|
| Instructions | `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21` · [Map](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/README.md) · [Agreement](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/contracts.md) · [Brief](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/05-belief.md) · [Restart rules](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/handoff.md). Unchanged since R2. |
| Repository | `mplepera-ai/EOD` · `design/divine-economy`. GitHub branch with isolated local copies of exact inputs on Windows. No local Git worktree or upstream change. Verified the inherited seven files and the handoff-only change after R2 checkpoint `68bde68e17b14540916dbeac4d3ce0fc068a1f62`. |
| Start and base | Resumed at `2c0f40ade90d549eac345fa27e627c71555edd65`. No delta on develop from `7156d5c8ac0216bc169156a94a5b321b247c61db`. Game tree `ece162075f7c2b0af82dd29674770b2ef3a06f54` is unchanged. Design references on main at `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3`. No applicable AGENTS.md found on those pins. |
| Tested checkpoint | [8caaf912852c9b5805a86e5dcbcae4598e48ed94](https://github.com/mplepera-ai/EOD/commit/8caaf912852c9b5805a86e5dcbcae4598e48ed94). Verified its sole parent, all four changed blobs against local LF bytes and the entire remaining file tree against the parent. This handoff is the only follow-up change. No uncommitted R3 deliverables. |
| Environment | Python 3.14.8 with assertions, standard library, no network or randomness in the calculation. Archived Godot 4.7.2 evidence only. No engine, renderer, hardware or personal saves used for R3. No new simulation run or timing claims. |

### Dependencies and exchange

- [Village Life Rain](../../1e-2/audit-evidence/village/logs/village-rain.log.gz) and [repeat](../../1e-2/audit-evidence/village/logs/village-repeat.log.gz) are different archived inputs. The first has event **511**, object **104**, builders **6, 11, 14**. [Legacy Focus](../../1e-2/audit-evidence/candidate/d1-port/sacred_focus.log) has **486**, **105**, **6, 12, 13**. Both use clearing 65. Never combine them. Source and viewing boundaries are linked in the R3 design.
- The [shared home fixture](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/first-home.json) has Git blob `c6b5fac2f6244de9f786d2651a8c64f264b23a4f`. Its household budget is separate from the cairn histories. The two regulars' statements, flower, shelter dimensions, work and pause examples are hypothetical. No third-party prototype code is imported.
- Offer [R3/B-G.md at the tested revision](https://github.com/mplepera-ai/EOD/blob/8caaf912852c9b5805a86e5dcbcae4598e48ed94/notes/parallel/belief/R3/B-G.md) to B and G. Pair it with [R3/evidence/results.md](R3/evidence/results.md) at the same revision. The current [clearing check](../../../game/simulation/humans/sacred_focus.gd) rejects additional presences there. **Keep physical placement on hold.** B must validate footprint, access and receipts under a separately approved design. G may study the layout without claiming a playable site.
- Read-only context used for planning is pinned below. It establishes no integration or dependency on a future milestone.

| Lane | Reference | Relevant boundary |
|---|---|---|
| B · `prototype/resources-construction` | [building/HANDOFF.md](https://github.com/mplepera-ai/EOD/blob/cb8ef98247f4fae7c9b9b0da69986e96a2addb0f/notes/parallel/building/HANDOFF.md) · `cb8ef98247f4fae7c9b9b0da69986e96a2addb0f` | The first two-unit delivery belongs to its own fixture. Require real stock. |
| G · `prototype/visual-upgrade` | [graphics/HANDOFF.md](https://github.com/mplepera-ai/EOD/blob/d6c8b2f783c3c28e9cd2c8088137c0b4bac3bdf4/notes/parallel/graphics/HANDOFF.md) · `d6c8b2f783c3c28e9cd2c8088137c0b4bac3bdf4` | Check stage visibility at playing distance and do not infer quantities from decoration. |
| V · `prototype/living-village-ai` | [villagers/HANDOFF.md](https://github.com/mplepera-ai/EOD/blob/7b96eb8b3472c5b00e53ca0d7a4bf6a14c26632e/notes/parallel/villagers/HANDOFF.md) · `7b96eb8b3472c5b00e53ca0d7a4bf6a14c26632e` | A decision to travel cannot substitute for arrival. |

## Verification and restart

On a clean checkout of the lane, check the remote, local work and latest instructions before continuing. At this handoff the last diff below should contain only this file. Preserve any later work.

```sh
git status --short --branch
git merge-base --is-ancestor 8caaf912852c9b5805a86e5dcbcae4598e48ed94 HEAD
git rev-parse HEAD:game
git diff --name-status 8caaf912852c9b5805a86e5dcbcae4598e48ed94 HEAD
python -B notes/parallel/belief/R1/balance.py
python -B notes/parallel/belief/R2/check_prayers.py
python -B notes/parallel/belief/R3/check_shrine.py
```

Also run the R2 and R3 commands with `--home PATH` pointing to the exact shared fixture. The default uses an excerpt. Compare before regenerating. On a discrepancy, check the pins, [input digests](R3/evidence/results.md) and tested files first.

| Tested file relative to this directory | SHA-256 of LF bytes |
|---|---|
| [R3/README.md](R3/README.md) | `c13ff9020779e6bce02b30c78378a4e4492d5b75b8867cda784180ae95584a1f` |
| [R3/B-G.md](R3/B-G.md) | `d7754b3a6b37e18a0ad5573635512cdf102898fda60af0a1c7fa598aac657bc7` |
| [R3/check_shrine.py](R3/check_shrine.py) | `235da4385240bfcb57867cf1eab9c10102a5da8dc9e4e942dad089bb7ff39b37` |
| [R3/evidence/results.md](R3/evidence/results.md) | `06ac172601d9d3fea402929e01e6d3e397d4e0435aed53a3c4ad9cec70bef350` |

**Expected and observed.** All normal commands exited 0. R1 passed 56 archive readings and 60 curves. R2 passed nine stories and nine control groups with and without the full fixture. R3 generation with `--home PATH --write` and both comparisons under `PYTHONHASHSEED` 13 and 71 produced the same evidence hash. The social test passed only at 384–559, or 384–395 with withdrawal, over 1,801 checked ticks per case. Intentionally disabling assertions or passing the legacy log as the home fixture each exited 1 as expected.

**First divergence.** An early scratch check assumed 40 consecutive person IDs. The archived samples contain gaps. The final check uses the actual 40 IDs and verifies a stable roster across all samples in each run. No archive edits. The first 440 cm roof missed all three visit positions. The proposed 630 cm roof covers both sides and leaves the front open.

| Review gate | Evidence and limits |
|---|---|
| Logic | Public demand, distinct visits, withdrawals, age limits, stale evidence, duplicate inputs, offering conservation and home-first arithmetic. |
| Compatibility | Verified both historical identities and the original game tree. Additional site presences still fail the existing rule. Save and reload behavior untested. |
| Endurance | Two archived half hours and full tick sweeps of supplied cases. No new engine endurance test. |
| Meaning | A shower can leave no sacred place. Public attendance, a gift and dissent can coexist. |
| Experience | Example copy and geometry against 72,000 recorded segments. No pathfinding, render, readability or player comprehension pass. |
| Scope | Four R3 design and evidence files plus this separate handoff. No other lane edits, production changes, PR, merge, approval or R4 work. |
| Explainability | Named people, scoped event chains and public reasons to wait. Unknowns remain unknown. Private views stay out of the construction packet. |

## Next eligible milestone

**R4 · A temple worth building.** Await dispatch. Verify this handoff and reproduce the checks above before reading the R4 brief against the latest instructions.

```text
Continue EOD Session 5 with R4 only on design/divine-economy. Verify the R3 handoff and pinned roadmap. Keep the three-minute Rain target and the separate cairn histories. Compare thriving, hungry and divided villages, give B, G and V the temple brief, test the budget and update the handoff. Design only. Stop before R5. No merge.
```
