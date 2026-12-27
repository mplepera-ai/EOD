# 1D.3.1 · Startup, session integrity and player-facing corrections

Independent review candidate from [PR #9](https://github.com/mplepera-ai/EOD/pull/9) at `71b7832bd48e8c072a1bbeeb8b7012a705fe6078`. The tested production and regression tree is **05b7bcf7b65d0029e19996041c309cb42e1dfdb2**. The PR records the delivery head. Later changes are confined to this review directory. Compare with `git diff 05b7bcf HEAD -- game`. The expected result is empty.

The assignment, [independent report](https://github.com/mplepera-ai/EOD/blob/9aa763ee5c68b4bf20ad5b4518a08ebff08e8e33/notes/1b-gameplay-prompts/post-audit/evidence/INDEPENDENT_AUDIT.md), inventory, commands and [decision](https://github.com/mplepera-ai/EOD/blob/9aa763ee5c68b4bf20ad5b4518a08ebff08e8e33/notes/1b-gameplay-prompts/post-audit/ADR-1D.3.2.md) came from docs/1b-gameplay-prompts at 9aa763ee5c68b4bf20ad5b4518a08ebff08e8e33. The assignment specifies fix/1d3-1-gameplay, superseding the audit's proposed branch name. Work used a clean, separate worktree and one writer after fetching remote refs. No applicable AGENTS file. Neither the touch prototype nor main is a source for the changes.

## Play and compare

Use Godot 4.7.2.stable.official.ed1daf0bf from the root. The default launcher still runs the Android benchmark.

```sh
godot --path game --rendering-method mobile --resolution 1280x720 res://preview/sacred_focus.tscn
```

Seed 910003 starts the same 40 villagers. Pause near 20 s, select Rain, tap West Ridge and confirm. At 60 s inspect the builders and the stones. For exact timing use [the scripted route](verification.md). Compare the two lines on 12's card. Separately, on replay try to move the rightmost stone toward the southeast meal table. Expect a reason and disabled confirmation on the table. Select an open patch instead.

| Subject at tick 60 | Parent | Candidate | What to check |
|---|---|---|---|
| 6 | [Before](evidence/before/6.png) | [After](evidence/after/6.png) | Heard 7. No direct sighting. |
| 7 | [Before](evidence/before/7.png) | [After](evidence/after/7.png) | Saw rain, unsure, no belief recorded. |
| 12 | [Before](evidence/before/12.png) | [After](evidence/after/12.png) | Direct basis and later tentative report from 13 remain distinct. |
| 13 | [Before](evidence/before/13.png) | [After](evidence/after/13.png) | Direct sight supports devotion. |
| 105 | [Before](evidence/before/105.png) | [After](evidence/after/105.png) | Same explanation, participants and construction time. |

## Corrections

**C1 · dd4c8ad.** `game/app/gameplay/starting_island.gd` builds a private session in the original ID order and checks each returned identity, household and presence. `game/preview/fields.gd` checks standalone awakening. `game/presentation/gameplay/gameplay_host.gd` disables the failed host and clears the session. In `game/preview`, first_miracle, divine_powers, local_witnesses, stories_travel, working_settlement, drought_silence and sacred_focus guard their scene entries and inherited setup.

[Parent with assertions removed](evidence/before/h1proxy.log) retained 40 villagers but no island, sites, presences or objects. It exited 0 despite a missing spell error. [Corrected proxy](evidence/after/h1proxy.log) matches the debug control. Focus has 18 sites, 43 presences, three objects and a successful awakening. All eight entries have identical identity, initial and next-tick hashes across [parent](evidence/before/startup.log), [candidate](evidence/after/startup.log) and [suppressed candidate](evidence/after/suppressed.log). Refusing the second stone returns no session and a fresh retry matches its neighbor. The production scan catches inline and multiline assertion calls. The proxy does not establish release-export behavior.

**C2A · 54957f9.** `game/app/bootstrap/world_session.gd` returns sentinel 0 for external allocation while a spell is active. [Before](evidence/before/h3.log), allocation broke all seven awakened profiles. [After](evidence/after/h3.log), the plain session still issues ID 55. In rain, powers, witnesses, stories, settlement, drought and focus, the rejected call leaves authority, next ID, ordered ledger and RNG unchanged. [Disk continuations](evidence/after/allocator.log) agree with a control without the bad request. Internal memory and cairn allocation still work.

**C2B · f7262e9.** `game/presentation/read_models/inspection_view_builder.gd` follows the subject's last material update and its own interpretation, memory creation and observation. It pairs accounts by origin, using the observer's own encoded facts and reading. Missing anchors yield incomplete evidence. For 12 the path runs through event 204, interpretation 202 and memory 83. The tentative report is claim 384 and memory 102. No belief formula or data changed. See [before](evidence/before/cards.log), [after](evidence/after/cards.log) and [missing links and reload](evidence/after/missing-links.log).

**C2C · 05b7bcf.** `game/simulation/environment/power_targets.gd` checks every containing site in ID order, including the inclusive boundary. At (820,2250) commons 40 overlaps meal site 58. Testing only the first result would miss the table. Meal, rest, water, field and clearing services are protected. Other placement, distance, occupancy and cost rules remain intact. WorldSession re-quotes at commit, so a stale, unversioned or edited request cannot authorize a live placement. [Boundary and retry cases](evidence/after/placement.log) include the center, 1 cm inside, the edge and 1 cm outside for all five types.

The [old probe](evidence/before/table.log) admitted both moves. The affected household completed zero meals instead of five by 108. The [corrected probe](evidence/after/table.log) accepts (1100,1300) at 0 and rejects the table at 2. All household meal counts and the affected hunger vector match the control. Two affected readings return to 480 and 1,680 bps from 4,080 each.

## Historical contract

Rev A 61–75, especially 64, 66–70 and 72–75, and the frozen Phase 0 and 0B rules govern typed identity, fixed ticks, atomic validation, observer-safe evidence and signed history. The specific policy comes from decision 3 of ADR 1D.3.2. It remains provisional for owner play. Decisions 1 and 2 are outside this build.

* `game/simulation/environment/dry_spell.gd` adds integer `placement_version=2` only to new Move commands in settlement, drought and focus. This is a command fact inside the existing open facts dictionary. The schema-3 envelope, signer, checksums, subject binding, world shape and formulas are unchanged.
* `game/persistence/snapshots/settlement_validation.gd` reconstructs untagged historical Moves with the exact original checks. It recomputes the entire quote, effects, ledger and world. After a tagged Move, any untagged Move fails validation. Unknown or mistyped versions also fail. A wholly untagged legal history is indistinguishable from an old writer by design. The live path takes no version preference from the player. Old builds are not expected to read a new tagged history.
* Two **new** gzip test fixtures in `game/tests/fixtures` preserve the actual unmodified #9 save bytes. The game still writes plain files. The table fixture loads exactly, allows moving away at 4 and preserves every prior event across a second disk cycle. A second fixture preserves the old occupied clearing. The two live Move assertions in `game/tests/sacred_focus.gd` conflicted with the new policy because the first stop is also inside West Ridge. Their replacements check the refusal and restore both original moves from tick 50. The original interruption and no-construction assertions remain and now require the exact parent tick-84 digest. No prior golden fixture or expected suite count changed.
* All inherited restart transcripts match. The drought matrix has one explained live digest difference. The new Move + Sign run includes the version tag. [Old output](evidence/before/legal_move.log) and [new output](evidence/after/legal_move.log) prove that the original save still reaches the exact #9 tick-96 digest. At ticks 66 and 96, comparing detached copies without that one extra field gives equality across the entire snapshot. No stored event is rewritten.

See [commands, logs and gates](verification.md). No merge, formal acceptance, platform builds, hardware, performance changes or work on the next correction.
