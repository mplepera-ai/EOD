# Session 5 · Religion and divine economy

**R4 · Ready for Matthew's review** · [Temple proposal](R4/README.md) · [B, G and V packet](R4/B-G-V.md) · [Balance results](R4/evidence/results.md)

**Recommendation.** Try a six-person timber hall outside Stone clearing. At 12 timber and eight units of site work it competes with two starter homes. The thriving example builds, the hungry village feeds people and houses a family first, and the divided village postpones the gathering. Access to the stones and outdoor prayer remain available. The hall gives no automatic income or devotion.

**Owner direction.** Matthew requested R4 and thorough checks of the mechanics and balance. The established Rain target remains **180 advancing ticks at 1× from zero while saving**. Keep [R1 recovery](R1/README.md), [R2 attribution](R2/README.md), [R3 shrine demand](R3/README.md) and the rest of R4 provisional. The [R3 handoff](https://github.com/mplepera-ai/EOD/blob/eb0709c24780aad8bd3ebbf235ee95413359deba/notes/parallel/belief/HANDOFF.md) records the previous decisions and tests.

**One review choice.** Is the opportunity to gather worth two homes of material and work? I recommend the middle quote for a first playtest. The lower quote leaves three spare timber. The middle one leaves none and gives the village a reason to weigh maintenance. No production approval is implied.

## Checkpoint

| Item | Verified state |
|---|---|
| Instructions | `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21` · [Map](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/README.md) · [Agreement](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/contracts.md) · [Brief](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/05-belief.md) · [Handoff form](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/handoff.md) · [Integration](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/integration.md). Unchanged since R3. |
| Repository | `mplepera-ai/EOD` · `design/divine-economy`. Started at `eb0709c24780aad8bd3ebbf235ee95413359deba`, a handoff-only child of tested R3 `8caaf912852c9b5805a86e5dcbcae4598e48ed94`. Matched all 11 inherited files, the R3 digests and ancestry before work. |
| Baseline | `develop` remains at `7156d5c8ac0216bc169156a94a5b321b247c61db`. Game tree unchanged at `ece162075f7c2b0af82dd29674770b2ef3a06f54`. Design references on main at `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3`. No applicable AGENTS.md found. |
| Tested R4 | [8ddbc62402cf01f0e6f322d950ffea6d9a0c711c](https://github.com/mplepera-ai/EOD/commit/8ddbc62402cf01f0e6f322d950ffea6d9a0c711c) adds the five files below. All five Git blob IDs and complete file contents matched the tested copies. The other 3,485 inherited file entries and modes were preserved. This handoff is the only follow-up edit. |
| Workspace | Existing GitHub lane with exact source copies in isolated Windows scratch, no local Git checkout or upstream change. No unpublished R4 work. Use GitHub for the latest handoff. The earlier scratch copy of this file is stale. |
| Environment | Python 3.14.8, standard library and assertions. Deterministic arithmetic, no RNG, simulator or renderer. Archived Godot 4.7.2 movement only. No new engine benchmark, hardware test or personal save. |

## Inputs and exchange

- [Original starter budget](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/first-home.json) at the docs pin, Git blob `c6b5fac2f6244de9f786d2651a8c64f264b23a4f`. Initial loose timber is zero. The three matched 12-timber examples are separate assumptions.
- [R1](R1/balance.py) supplies recovery and five baseline comparisons. [R3](R3/check_shrine.py) checks the home excerpt, optional full input and [two archived surveys](R3/evidence/results.md). [Layout](R4/layout.py) pins six source blobs. Preserve Village Life 65 / 511 / 104, builders 6, 11, 14 apart from Legacy Focus 65 / 486 / 105, builders 6, 12, 13.
- Offer [R4/B-G-V.md](https://github.com/mplepera-ai/EOD/blob/8ddbc62402cf01f0e6f322d950ffea6d9a0c711c/notes/parallel/belief/R4/B-G-V.md) and [R4/evidence/results.md](https://github.com/mplepera-ai/EOD/blob/8ddbc62402cf01f0e6f322d950ffea6d9a0c711c/notes/parallel/belief/R4/evidence/results.md) at the tested checkpoint. The named occasions, positions, workers, stock, timing, art examples and upkeep are synthetic. The site still needs route and occupancy checks. No sibling code was used in the calculations.

| Read-only reference | Relevant limit |
|---|---|
| B · `prototype/resources-construction` · [building/HANDOFF.md](https://github.com/mplepera-ai/EOD/blob/cb8ef98247f4fae7c9b9b0da69986e96a2addb0f/notes/parallel/building/HANDOFF.md) · `cb8ef98247f4fae7c9b9b0da69986e96a2addb0f` | B1 demonstrates a two-unit delivery. R4 supplies a budget only. |
| G · `prototype/visual-upgrade` · [graphics/HANDOFF.md](https://github.com/mplepera-ai/EOD/blob/d6c8b2f783c3c28e9cd2c8088137c0b4bac3bdf4/notes/parallel/graphics/HANDOFF.md) · `d6c8b2f783c3c28e9cd2c8088137c0b4bac3bdf4` | G2 informs legibility. No assets, collision or art direction adopted here. |
| V · `prototype/living-village-ai` · [villagers/HANDOFF.md](https://github.com/mplepera-ai/EOD/blob/78acea6970698661c3a3b020ad3d356456bd2454/notes/parallel/villagers/HANDOFF.md) · `78acea6970698661c3a3b020ad3d356456bd2454` | V2 distinguishes alternatives from actual decisions. Travel and consent remain prerequisites for work. |

## Verification and restart

Check local changes, active branch and remote first. Preserve later work. From the lane root, expect the game tree above and only this file in the final diff at handoff time.

```sh
git status --short --branch
git merge-base --is-ancestor 8ddbc62402cf01f0e6f322d950ffea6d9a0c711c HEAD
git rev-parse HEAD:game
git diff --name-status 8ddbc62402cf01f0e6f322d950ffea6d9a0c711c HEAD
python -B notes/parallel/belief/R1/balance.py
python -B notes/parallel/belief/R2/check_prayers.py
python -B notes/parallel/belief/R3/check_shrine.py
python -B notes/parallel/belief/R4/check_temple.py
```

Append `--home PATH` to the R2, R3 and R4 commands for a full comparison with the exact shared input. All comparisons should exit 0. On mismatch, check source and fixture hashes before generating new evidence.

| Tested file | SHA-256 of LF bytes |
|---|---|
| [R4/README.md](R4/README.md) | `3c4442fd4edbbbada4b436aacbebafd97486b4c1b22db8b38dd6f3528741fa54` |
| [R4/B-G-V.md](R4/B-G-V.md) | `4d90cb06958f1d40f1e0ec3ca8459f3c3e74fb4519d2791c5dd4fe967150ea30` |
| [R4/check_temple.py](R4/check_temple.py) | `66ff281e15afe2f63606635c044ec3a299b256647172178aee235c7c83fe62e2` |
| [R4/layout.py](R4/layout.py) | `9fe0c62f14ab85ed0c33eb117f4d6652fe66eeb531eabb63f5a71c5ac81316ba` |
| [R4/evidence/results.md](R4/evidence/results.md) | `6d3a41e4febf2026528ac214065840c3a75e9edce418d9b2a19f083e659061e8` |

**Observed.** R1 passed 56 archive readings and 60 curves. R2 passed nine variants and nine control groups. R3 reproduced its evidence with the excerpt and full input under hash seeds 13 and 71. R4 ran with `--home PATH --write`, then compared the default output with those bytes. All completed with exit 0. Expected and observed 32 feasible receipt orders out of 3,003, 3,952 resource comparisons, 256 service cases and 2,527 prayer timing cases. Two alternative sites intruded into the clearing or the wilderness. The proposed offset passed the paper screen.

**First design problem.** Allowing a worker one 24-tick meal break moved inspection from 1176 to 1200, when the oldest founding use ceased to qualify. Preserve the use evidence at acceptance. Keep checking current consent and actual needs. The first endorsement still lapses at 1500 without renewal.

**Verification limit.** The Windows session disconnected after the Python checks and file hashing. No calculation was in flight. A further local rerun was unavailable. I read back the five files from GitHub and independently checked the published tables in JavaScript, including the seven stage balances, 32 feasible orders, withdrawal at 864, maintenance and Rain bounds. This is a design checkpoint only.

| Review gate | Evidence and remaining work |
|---|---|
| Logic | The eligible period for an unstarted proposal is 840–1199. Six to four delays it. Repeated inputs, withdrawal, expiry and stock limits are covered. |
| Compatibility | Unchanged original files and game tree. No adapter, save migration or integrated restart tested. |
| Endurance | Two archived half hours, upkeep through 3,600 ticks and independent timing sweeps. No new engine endurance claims. |
| Meaning | People can support shelter and doubt the keeper. A story needs independent public evidence and consent before it changes decoration. |
| Experience | Spoken reasons, pause messages, six places, two exits and 144,000 movement segments. Still need actual arrival, accessibility, camera and player review. |
| Scope | R4 design files and this handoff only. No production change, other lane edit, PR, merge, acceptance or R5 dispatch. |
| Explainability | Public evidence stays separate from private judgments. The worked budget and ledger preserve all timber and identify the opportunity cost. |

## Next eligible milestone

**R5 · Challenge the design before implementation.** Await dispatch. Verify this checkpoint and reproduce its evidence first. Keep all proposed mechanics subject to review.

```text
Continue EOD Session 5 with R5 only on design/divine-economy. Verify the R4 handoff and latest roadmap. Preserve the three-minute Rain target and both historical cairns. Test the requested exploit, shortage, loss and recovery cases over 1, 5, 15, 30 and 60 minutes. Compare one recommendation with two alternatives, bound a future implementation, record open decisions and update the handoff. Design only. No production edits or merge.
```
