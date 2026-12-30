# Session 5 · Religion and divine economy

**R1 · Ready for Matthew's review** · [Recommendation](R1/README.md) · [Evidence](R1/evidence/results.md) · [Calculator](R1/balance.py)

The player can spend at most eight units under today's lifetime cap. I recommend a renewable base with bounded benefits from voluntary worship. **Open decision** — choose the maximum wait from empty for Rain while saving. I recommend 180 ticks at 1×, with a first unit within 90. The other tested settings are 120 and 240 ticks for Rain. No tuning is approved or active.

## Record

| Item | Verified state |
|---|---|
| Assignment | Matthew dispatched Session 5 for design and balancing. One milestone under the [session map](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/README.md), [agreement](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/contracts.md) and [brief](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/05-belief.md). |
| Roadmap | `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21`. Read the exact first-home fixture. It supplies no divine transactions. No changes to shared examples or other lanes. |
| Lane | `mplepera-ai/EOD` · `design/divine-economy`. No preceding lane, handoff or PR found. New isolated GitHub branch at the prescribed parent. Local Git transport was unavailable, so testing used a separate scratch directory with the exact input blobs from GitHub. No existing checkout was used or altered. |
| Parent | `develop` at `7156d5c8ac0216bc169156a94a5b321b247c61db`. No delta at verification. [Main design records](https://github.com/mplepera-ai/EOD/tree/c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3/docs) reviewed at `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3`. No applicable AGENTS.md found on these pins. |
| Tested checkpoint | [fd0df01972dfb3d9f09d8d9c43e871c22d936884](https://github.com/mplepera-ai/EOD/commit/fd0df01972dfb3d9f09d8d9c43e871c22d936884) · only the three R1 files below. Unchanged game tree `ece162075f7c2b0af82dd29674770b2ef3a06f54`. This handoff follows separately. No outstanding local R1 edits. |
| Environment | Windows, Python 3.14.8, standard library with assertions. No game launch, renderer, live profiles, timing benchmark, RNG, external runtime dependencies or new save data. The inherited logs identify Godot 4.7.2.stable.official.ed1daf0bf. |
| Dependencies and offers | Pinned game source, test expectations and archived 1E.2 readings. All new worship schedules, loss of a temple and qualifying outcomes are hypothetical. No integration, construction or worker inputs supplied. The R1 tables at the checkpoint are available for review only. |

## Verify or resume

Use a fresh checkout of the lane. Confirm its upstream, inspect `git status --short --branch` and preserve any newer work. From the repository root run the following with assertions enabled.

```sh
git merge-base --is-ancestor fd0df01972dfb3d9f09d8d9c43e871c22d936884 HEAD
git diff --name-status fd0df01972dfb3d9f09d8d9c43e871c22d936884 HEAD
git rev-parse HEAD:game
python -B notes/parallel/belief/R1/balance.py
```

At handoff the only later change should be this file. Expect the game tree above, exit 0 and the results hash below. The checker reads 12 pinned blobs and compares generated Markdown without rewriting. A replay starts from scratch. Stop on an unknown input or result mismatch and compare the pinned files before considering regeneration.

| Tested path relative to this directory | SHA-256 of LF bytes |
|---|---|
| [R1/README.md](R1/README.md) | `ea8dcfd2901d9c9e7c923ccaa7b27d87a805fac6dab11e78bc851aa160dd4684` |
| [R1/balance.py](R1/balance.py) | `8c1e507485426ea4f0afad381ab56ec8ea2c989bc8a509afdb37e7f3d678d146` |
| [R1/evidence/results.md](R1/evidence/results.md) | `483a801b7b05dcf9adb9a6688e72179c5f1c1da72529a55cc7378dad0a81ef27` |

**Observed.** Initial `python -B notes/parallel/belief/R1/balance.py --write` checks exited 1 on a basename collision between the two sacred_focus scripts, then on a missing tick-zero sample. Preserved both input identities and included the opening reading. The corrected generation exited 0. Default checks with Python hash seeds 1 and 71 and the post-publication check exited 0 with identical output. All three GitHub files matched the tested bytes. A separate local arithmetic check using native carry and explicit prayer times agreed on 180 endpoints, both loss categories, first waits and longest gaps. That scratch calculation is supplementary. The committed checker is the reproducible test.

| Gate | Evidence and limits |
|---|---|
| Logic | 56 archived reserve values, two possible explanations of the five-cast audit, conservation, cap and cooldown-spaced demand controls, all 360 empty-state remainders and repeated-use tests. The audit lacks the exact command history. |
| Compatibility | Source and game tree preserved. Historical save load, migration and future replay semantics remain outside R1. |
| Endurance | 60 deterministic hour-long arithmetic cases. Engine performance, real-time play and device testing remain untested. |
| Meaning | Worship can accelerate recovery. Silence, doubt and loss of a site remain playable in the proposal. No live inference about individual minds. |
| Experience | The wait and the cost of spending early are quantified. Unbriefed play and Matthew's judgment are pending. |
| Scope | Notes and standalone calculations only. No advancement of the phase plan, merge or acceptance. |
| Explainability | Source-linked formula, observed versus hypothetical inputs, bounds, exceptions and a player-facing example. Prayer attribution and duplicate prevention in actual play are untested. |

## Next eligible milestone

**R2 · Design a prayer that can be answered or ignored.** Await the next dispatch. The wait decision need not block paper stories. Keep all design provisional.

```text
Continue EOD Session 5 on design/divine-economy for R2 only. Read notes/parallel/belief/HANDOFF.md and the pinned roadmap at 4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21. Verify the R1 checkpoint fd0df01972dfb3d9f09d8d9c43e871c22d936884 and its handoff, then design the three prayer stories and their answered, ignored and independent outcomes. Keep the R1 recovery setting provisional. Work only under notes/parallel/belief/, preserve R1, test and update the handoff. No production, save or scene changes. Stop before R3. Do not merge.
```
