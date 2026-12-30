# Session 4 · Resources and construction

**B4 · A cottage and a stockpile shed share six logs · Ready for Matthew’s review**

[Watch the comparison](B4/shared-timber.mp4) · [See the five outcomes](B4/README.md) · [Track a log](B4/materials.csv) · [Reproduce the checks](B4/reproduce.md) · [Draft PR 18](https://github.com/mplepera-ai/EOD/pull/18) · [B3 handoff](https://github.com/mplepera-ai/EOD/blob/42f10321bfab0f797fe86a74de6ec9eeebcd22f0/notes/parallel/building/HANDOFF.md)

One log changes which building goes up first. With six logs in the yard, household 101 gets one shelter place. With five ready and one still in the carrier’s hands, the crew commits three to the shed. The last arrival brings the total to six in both runs. The shed stores the other three and the household still lacks shelter.

Matthew dispatched B4 only. The existing launcher assertion fails on both game trees. No outstanding B4 implementation decision. Matthew’s acceptance and integration remain pending. Keep PR 18 unmerged.

## Run the comparison

From the B4 evidence revision, launch the worksite directly using Godot `4.7.2.stable.official.ed1daf0bf` with assertions.

```sh
home="$(mktemp -d)"
export XDG_DATA_HOME="$home/data" XDG_CONFIG_HOME="$home/config" XDG_CACHE_HOME="$home/cache"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
godot --path game --rendering-method mobile res://prototypes/eod_build/worksite.tscn -- --b4
```

Press **2** to replay the choice while 201 holds the last piece. **1** returns to six ready. **3**, **4** and **5** show a paused frame, cancellation and repair. **I** inspects individual timber IDs, **Space** pauses playback and **R** replays. The crew works without player commands. Launching the worksite without an option still runs B3.

## Source record

| Item | Revision |
| --- | --- |
| Instructions | `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21` · [Map](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/README.md) · [Agreement](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/contracts.md) · [Roadmap](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/04-building.md) · [Handoff requirements](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/handoff.md) |
| Worktree | `../building` on `prototype/resources-construction` tracking `origin/prototype/resources-construction`. Clean on entry. No uncommitted files needed to continue. |
| Base | `develop` at `7156d5c8ac0216bc169156a94a5b321b247c61db` · game tree `ece162075f7c2b0af82dd29674770b2ef3a06f54` |
| B3 verification | [Tested code](https://github.com/mplepera-ai/EOD/commit/466ecf999197423dbd54e8a7111ee2ef491be6a9) `466ecf999197423dbd54e8a7111ee2ef491be6a9` and [starting parent](https://github.com/mplepera-ai/EOD/commit/42f10321bfab0f797fe86a74de6ec9eeebcd22f0) `42f10321bfab0f797fe86a74de6ec9eeebcd22f0` both have game `13ce7648562a8d8e536520eb5af213e9b7e43150` and prototype `2d37a95019739cad8076c87dd0be845432557997`. |
| Timber checkpoint | [`f511f6a78e1aa09eceebcda57e685e866685598c`](https://github.com/mplepera-ai/EOD/commit/f511f6a78e1aa09eceebcda57e685e866685598c) · game `8b4a478b099b2c604f053f470668aed2270be20a` · [3,908 checks](B4/test-timber-only.txt) before the optional stone fixture |
| First rendered version | [`e23779598a0bb0a23fa0b3857359df048aab0024`](https://github.com/mplepera-ai/EOD/commit/e23779598a0bb0a23fa0b3857359df048aab0024) · followed by the presentation correction and stronger tests below |
| Tested B4 code | [`b040932f254cc71837b5727a2545d2b0f24652a3`](https://github.com/mplepera-ai/EOD/commit/b040932f254cc71837b5727a2545d2b0f24652a3) · game `41407df64422dfa91e1969985013f86997db2180` · [prototype](https://github.com/mplepera-ai/EOD/tree/b040932f254cc71837b5727a2545d2b0f24652a3/game/prototypes/eod_build) `7e74ee336460193df7dd84461250bb95e972b1e1` |
| Inputs | [First home](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/first-home.json) · identical Git blob `c6b5fac2f6244de9f786d2651a8c64f264b23a4f` · seed 104. [Optional stone pad](https://github.com/mplepera-ai/EOD/blob/b040932f254cc71837b5727a2545d2b0f24652a3/game/prototypes/eod_build/stone-pad.json) · separate blob `0c1e541179491cd89c39514efbc5165d2c853a9a` |
| Handoff | Notes-only child of the tested code. [Checksums](B4/checksums.sha256) cover the prototype, this handoff and all other B4 evidence. Resolve the evidence SHA with `git log -1 --format=%H -- notes/parallel/building/B4/checksums.sha256`. |

## What is shared

- **Plans.** `building_plans.gd` holds the recipes and service each project provides. B3 reads the same cottage rows and installment calculation. The cottage costs two logs each for the frame, walls and roof. The shed costs two for the posts and one for the canopy. Opening either building costs one final work unit and no logs.
- **Supply.** `building_supply.gd` runs the B2 supplier and checks its fingerprint. Tree 303 remains standing. B4 uses a local staging yard for plot 501, with the supplier just before or after the final unload at ticks 132 and 133. B4’s numbered events start separately. Each use of timber refers to [B2 delivery IDs](B2/receipts.jsonl).
- **Land.** `building_land.gd` reserves a 7 × 7 cottage and 5 × 5 shed on a half-meter grid with separate entrances. It protects the service lane, both work positions and the loading area. Releasing one plot leaves the other intact.
- **Choice.** `building_tasks.gd` considers only projects the yard can fully fund. It orders eligible work by repair, plan priority and site ID. Shelter outranks storage when both are affordable. A claim protects IDs still in stock. Worker 202 carries at most two at a time. Movement uses the B2 distance limits.
- **Transactions.** Both plans use `building_run.gd` for proposals, reservation, claims, deliveries, work, commissioning, suspension, repair, stock transfers and cancellation. A failed command leaves the prior state intact. Retrying a committed command returns its receipt. Capacity depends on completed, undamaged work. Inspection returns copies.
- **Scope.** `building_workers.gd` issues scripted fixture commands. `yard_playback.gd`, `yard_art.gd`, `stockpile.gd` and `yard_strip.gd` present the results. Storage request 102, plot 502, priorities, shed costs, salvage and damage are local test assumptions. The optional stone experiment starts with one pad at the site, outside the five timber examples. There is no stone supply chain.

## Evidence and limits

[Commands, fresh homes, inputs, tool settings and expected checks](B4/reproduce.md) · [Control driver and independent audit](B4/review.md)

The recorded environment was Debian 13 x86-64. Godot executable SHA-256 `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`. Clean game archives and disposable test homes were used. Functional runs and software rendering overlapped on a shared host. No comparison of timings, benchmark or device performance is claimed.

| Check | Expected and observed |
| --- | --- |
| [Verify B3](B4/verify-b3.txt) | Ancestry, tree hashes, shared input and all 40 checksums passed. Two clean passes before and after each passed B1’s 427, B2’s 1,992 and B3’s 1,213 checks. Exit 0 throughout. The complete runs, including packets, matched byte for byte. |
| [Earlier restarts](B4/verify-b3.txt) | Two-log haul matched all 39 rows from ticks 95–133. Each [B2 sweep](B2/boundaries.md) covered 100 restores, 4,950 later ticks and 140 interruptions. Roof and occupied probes each retried and inspected 32 times with one grant. Each [B3 sweep](B3/boundaries.md) covered 36 restores and 152 later ticks. |
| [B4 checks](B4/test-building.txt) | Two passes of 5,654 checks, exit 0 each. Reversed proposal order, conflicts, movement bounds, rejection, replay, copied views, damaged packets, shortage, service, maintenance and stone covered. All 308 footprint and access conflicts refused atomically. Both parcels, including the visible timber, were checked at 164 transitions and five settled endpoints. Different frame schedules ended identically. |
| [Restart](B4/reload.txt) | Two fresh writer/reader pairs, all exit 0. Each restored 169 checkpoints, matched 3,113 later ticks and ended at the expected stop. All packets, ordered histories, [fingerprints](B4/restart.json) and outputs matched between repetitions. Same-engine trusted test packets only. |
| [Cancellation sweep](B4/boundaries.md) | Two identical runs, exit 0. Across 40 active build boundaries per run, 13 accepted and restored, 20 refused while carrying and seven refused away from the site. Recovery ran for 92 more ticks across those cases. |
| [Independent audit](B4/audit.txt) | Exit 0. All 164 events reconciled to six IDs. The [material table](B4/materials.csv) covers the two alternatives, pause, salvage and repair. The published audit reproduced the table and [all 17 work steps](B4/labor.csv) byte for byte. It rejected [six altered inputs](B4/review.md#negative-controls). |
| [Startup](B4/startup.txt) | Default and Village Life startup exited 0 before and after. Both verbose comparisons matched exactly without loading the prototype. All 18 worksite launches exited 0. |
| [Village checks](B4/village.txt) | Eight processes exited 0. The 258 Village Life and 127 Village Book checks and write/read pairs at 12, 24 and 96 matched the previous transcript. |
| [B3 suite](B4/b3-suite.txt) and [B4 suite](B4/b4-suite.txt) | Both exited 1. Each passed 5,178 of 5,179 checks across 56 groups. The inherited launcher assertion was the only failure. All output except timing values matched. |
| [Rendered inspection](B4/inspection.txt) and [movie](B4/capture.txt) | Exit 0. Eleven 1280 × 720 stills on Vulkan Mobile, X11 with private Xvfb and Mesa llvmpipe. The driver checked pause, switch, replay and 32 ledger clicks without changing the inspected result. Two direct scene recordings joined into 512 frames, 16 fps, 1152 × 648, 32 seconds at 1.5× playback. Full decode passed. Xvfb reported interface enumeration warnings and used loopback. |

### First divergences

The original full suite already failed `production gameplay shell runnable from project`. `game/tests/phase1a3.gd` expects `res://app/gameplay/gameplay_shell.tscn`. The configured main scene is `res://performance/android_launcher.tscn`. Both files are unchanged and outside Session 4. The eight preserved suite logs from B1 through B4 normalize to SHA-256 `3d5af017dcb1e1498a81d61c7b7b03cc5d8ac7b7cfdf1b00676e8fd9f5eda7cf` when only microsecond fields are masked.

[Development traces](B4/development.txt) preserve the first type inference failure, a test asking for a fourth step after the worker arrived, and a missing pair of parentheses in the supplemental driver. The corrected test expects the redundant movement to fail. Review of the timber-only history identified an incorrect reason on the maintenance claim. Repair receipt 24 now says `maintenance` even while shelter is short. Its history fingerprint changed while the material and work totals stayed fixed.

An early view obscured the cottage roof and the stored logs. The camera and rack now show both. The first geometry test checked only the final structures. Extending it to waiting timber found ten instances on the shed edge. [The corrected stack](B4/staged.png) stays inside the parcel. [The cancellation card](B4/salvage.png) now distinguishes recovery from building. All five histories and the restart report matched the prior rendered checkpoint after these presentation fixes.

## Coordination

The [V5 handoff](https://github.com/mplepera-ai/EOD/blob/5c7e46ba949e79049acea17599ab001ff9c2f716/notes/parallel/villagers/HANDOFF.md) on `prototype/living-village-ai` at `5c7e46ba949e79049acea17599ab001ff9c2f716` describes local worker responses. The [graphics handoff](https://github.com/mplepera-ai/EOD/blob/a6b572268b086b66fc91b65cf66ed0f44bd17e63/notes/parallel/graphics/HANDOFF.md) on `prototype/visual-upgrade` at `a6b572268b086b66fc91b65cf66ed0f44bd17e63` supplies visual context. There is no agreed exchange for B4 movement or assets. The prototype uses local scripted arrivals and simple meshes. No sibling code or assets were imported.

- **V** can compare [the six-log claim](B4/six.jsonl) with [the shortage claim](B4/late.jsonl), both receipt 5, and the existing [B2 offers](B2/tasks.jsonl).
- **G** can use the [film and stage images](B4/README.md) alongside [damage and replacement](B4/repair.jsonl) and [salvage and reuse](B4/cancel.jsonl).
- **F** can compare [per-boundary fingerprints](B4/restart.json), [continuation counts](B4/reload.txt) and [teardown recovery](B4/boundaries.txt).

These B4 samples belong to this handoff revision. Their generating code is `b040932f254cc71837b5727a2545d2b0f24652a3`. The B1–B3 evidence is preserved at the starting parent.

## Review gates

| Gate | Disposition |
| --- | --- |
| Logic | Both plans use the same checked transaction path. All focused, rejection and restart cases passed. |
| Compatibility | Startup and village outputs matched. The inherited launcher failure stays open. |
| Endurance | Bounded replay, interruption and restart checks passed. Long-running settlements and device testing remain outside this prototype. |
| Meaning | Six harvested logs reconcile in each case. The cottage resolves one shelter need. The shed physically holds three spare logs. Damage suspends service and a replacement costs labor and timber. |
| Experience | The comparison, five scenarios, reason labels and ledger are ready for human review. Comprehension and owner acceptance remain untested. |
| Scope | Only `game/prototypes/eod_build/` and `notes/parallel/building/` changed. Production behavior, saves, shared inputs, old tests, other sessions and the temple are untouched. Independent review pending. |
| Explainability | Each history identifies the choice, actor where applicable, balances, cause, parent and source deliveries. The [audit](B4/review.md) checks all five without running the game. |

## Next operation

Compare [the choice with all six ready](B4/award.png) against [the same choice with one still carried](B4/shortage.png). Run the command at the top, press **2**, then **I** to check why only three logs are available for a future home. Only Matthew accepts the checkpoint. Keep PR 18 in draft.

**Next eligible milestone · B5 · Build a temple through the same work system**

When dispatched, use a public shrine proposal from R or a labeled fixture. Preserve visitor access. Check deferral for food, shelter, missing materials and too few supporters. Rain alone cannot start work. Leave power and devotion unchanged. Publish the history and restart requirements.

> Continue EOD Session 4 on `prototype/resources-construction` for B5 only. Follow the roadmap and latest handoff. Verify B4, then use the same building system for the temple. Preserve the cairn, require voluntary labor and real materials, and compare completion, skepticism and housing first. Run all required tests and update the handoff and draft PR #18 with evidence. Do not merge.
