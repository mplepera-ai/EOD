# Session 6 · M1 Divine Hand

**Ready for Matthew's review** · [Watch the 16-second comparison](M1/hand.webm) · [Play and verify](M1/reproduce.md) · [B exchange proposal](M1/exchange.md) · [Checksums](M1/checksums.sha256)

![A preview still leaves the original log loose and the reserve at five](M1/preview.png)

One log reaches cottage 501 either way. With the Hand it arrives eleven fixture ticks earlier and costs one reserve. The carrier can do it alone. The rack is simulated. Installation, a completed home and a shelter payment are all outside M1.

## Play

Open [miracle_lab.tscn](../../../game/prototypes/eod_miracles/miracle_lab.tscn) in the isolated Godot 4.7.2 project and press F6. From the repository root with a fresh profile run `godot --path game --rendering-method mobile --resolution 1440x810 res://prototypes/eod_miracles/miracle_lab.tscn`. See [the PowerShell commands](M1/reproduce.md) for disposable profiles and verification.

Tap log 300-1, then the green rack, or drag between them. Read the destination, reach and price. Only **Confirm delivery** spends. Try the stream, Pause, Escape, Cancel aim or changing window focus. **Restart** resets this fixture. Try **1×** or **4×** without intervention. Switch the receiving point off to test a separately confirmed ground drop.

## Comparison and film guide

| Route | Initial state | First change | End of the route |
| --- | --- | --- | --- |
| [Quiet](M1/quiet.png) | 300-1 loose at (800,200), reserve 5 | [Carrier 202 picks up at tick 8](M1/carrier.png) | Tick 11, 300-1 at (500,400), site stock 1, reserve 5 |
| [Assisted](M1/delivered.png) | Same | Tick 0 confirmation, command 1 and receipt 2 in the direct test | Tick 0, 300-1 at (500,400), site stock 1, reserve 4, ready tick 2 |
| [Water](M1/refused.png) | Same | Target (700,500) refused before confirmation | Piece stays loose, no receipt, reserve 5 |
| No receiver | Same, rack disabled | Delivery refused, dry ground suggested at (600,400) | Only explicit placement spends 1. The piece remains loose until collected. |
| Contested | Same, outstanding quote | Worker has cargo by tick 8 | Stale confirmation spends zero, worker delivers once |

**First expected divergence** occurs at tick 0 when the assisted route confirms. All routes start from the same carrier drop. [Opening](M1/opening.png) shows the empty rack. At 2.1 s the film shows a refused wet tile. At 6.7 s the [eligible preview](M1/preview.png) leaves the piece on the path. At 8.7 s command 7 commits after earlier drag previews, then the visible log follows the committed path. Only one transfer and charge exist. At 12 s the film restarts at 4× and follows quiet pickup and delivery. Seven identifies the final request. [Capture log](M1/film.txt) and [full video decode](M1/decode.txt) cover 188 frames at 12 fps, 1440 × 810.

**Accounting.** The [shared JSON](../../../game/prototypes/eod_miracles/first-home.json) starts with zero loose units. The explicitly detached M1 overlay adds exactly one previously harvested unit from outside the three trees. No harvest occurs in this test. Tree 301 and 302 each represent three potential units. Both stand untouched. Control 303 remains at (3300,0) outside the camera. Thus 0 + 1 + 0 = 1 at every boundary. Loose, carried and site stock are mutually exclusive. Reservations stay in loose stock. Installed timber and losses are zero. The plot still needs five more timber and all four work units. There is no new shelter.

## Provenance

| Item | Pin or disposition |
| --- | --- |
| Dispatch | Matthew assigned Session 6 during the independent audit. [M1 only](https://github.com/mplepera-ai/EOD/blob/ec23a95f0b17be8db65d78839eb54bf12495a81b/notes/1b-gameplay-prompts/parallel/06-miracles.md) under docs `ec23a95f0b17be8db65d78839eb54bf12495a81b`. Read the schedule, contracts, catalog, handoff, shared fixture, integration notes and R brief at this revision. |
| Design | [God/Player System, Divine Power and Miracles](https://github.com/mplepera-ai/EOD/blob/c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3/docs/design/Echoes_of_Divinity_Master_Game_Design_Document.docx) and architecture decision logs on main `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3`. Existing [controls](../../../game/preview/POWERS.md) on the pinned parent. |
| Worktree | Dedicated `EOD-M1` on `prototype/divine-powers`, upstream `origin/prototype/divine-powers`. No prior local or remote M handoff on inspection. |
| Parent | `7156d5c8ac0216bc169156a94a5b321b247c61db` on develop, game `ece162075f7c2b0af82dd29674770b2ef3a06f54` |
| Tested code | `f4c2b671b6eca96874d6c3d7e78fa455e61b753e`, game `aa8c5393437e72f2396a5d585f63e7aaee4116fc`, M subtree `19632f9eb3d1ea07097452b1e488c5cbc390ae77` |
| Test input | Exact `first-home.json` blob `c6b5fac2f6244de9f786d2651a8c64f264b23a4f` from the docs pin. Integer cm and ticks. No RNG draws. |
| Evidence | Notes-only child. Resolve with `git log -1 --format=%H -- notes/parallel/miracles/M1/checksums.sha256`. No outstanding game edits. |
| Environment | Windows, official Godot `4.7.2.stable.official.ed1daf0bf` with assertions, empty temporary profiles. Headless plus Vulkan 1.3.260 Forward Mobile on AMD Radeon graphics. No phone tests, exports or production saves. |

[Source files](../../../game/prototypes/eod_miracles/) separate the detached owner and proposals in `hand_fixture.gd`, map art and coordinates in `clearing.gd`, and F6 interaction in `miracle_lab.gd` and `miracle_lab.tscn`. Three drivers cover custody, viewport replay and the production stone control. The only other game file is the unchanged JSON input. No production files, settings, sibling prototypes, golden evidence or saved data changed.

## Fresh checks

Run [verify.ps1](M1/verify.ps1) with `-Godot $Godot -Regression -Film`. It checks the engine version, starts separate processes and rejects diagnostics as well as nonzero exits. [Reproduction](M1/reproduce.md) includes the separate parent comparison. The historical check totals quoted in prior work were reference only. All results below were run afresh.

| Gate | Result and evidence |
| --- | --- |
| Logic | [353 model checks](M1/hand.txt), exit 0. All 120 tile centres sampled, 88 legal and recoverable, 32 refused. Included duplicate and late retries, typed quote changes, revision, reach, owner absence, blocked site, zero power, custody, missing receiver, cooldown and worker race. |
| Compatibility | [18 real stone checks](M1/stone.txt), exit 0. Stone 54, event 46 and actual witnesses 42 and 43. [First Miracle 26, Dry Spell 115, decision 32, powers 372, input 9 and witnesses 149](M1/powers.txt), all exit 0. [Village Life 258, Village Book 127 and three checkpoint writer/reader pairs](M1/village.txt), all exit 0. [Startup loads](M1/startup.txt) matched on both default and Village Life. |
| Inherited failure | [Parent](M1/parent-suite.txt) and [candidate](M1/candidate-suite.txt) each exited 1 with 5,178 of 5,179 checks passing in 56 groups. Only `production gameplay shell runnable from project` failed. F5 selects the Android benchmark. Raw comparison matched after ignoring only microsecond measurements. No test was weakened. |
| Endurance | [First run](M1/lab.txt) and [fresh process](M1/lab-repeat.txt) each passed 88 checks, exit 0. Whole-tick 1× and 4× traces matched through tick 16. SHA-256 `dd8758bbbf99042b4396e55c56c223c7d13ad79cff77c2338d587180ae1e141e`. Bounded input replay only. No durable M checkpoint or long-session claim. Some functional work overlapped suite runs. No isolated timing claims. |
| Meaning | Both routes deliver one identified log. Current Move values are trial settings for timber. Sight checks identify possible observers 201 and 202 without assigning interpretation, belief, devotion or a job. |
| Experience | [Film](M1/hand.webm) passed 198 capture checks, exit 0. Reviewed the rendered refusal, preview, arc, delivered and carrier states. Human comprehension remains for Matthew. |
| Scope | Isolated M branch and two permitted directories only. B4, V, R, G and F remain unmodified. No merge or sign-off. |
| Explainability | [Requested B exchange and sample chain](M1/exchange.md). M uses a fixed carrier response, a temporary point at the rack, a trial reserve and a displacement sight query. B still owns any future installation. |

**First development issue.** An early scene smoke returned exit 0 with a GDScript inference error on the button color property. Typing the loop variable fixed the parse. Subsequent checks inspect diagnostics. Review also caught an out-of-bounds test masquerading as a range check. The replacement probes the inclusive 14 m edge and a farther in-bounds tile. The fallback now excludes the current log and worker, a release over a button cancels, and pickup interrupts the cosmetic arc. No unexplained divergence remained in the final runs.

## Stop and continuation

Session 4 has no integrated transfer method at [B4](https://github.com/mplepera-ai/EOD/blob/f4ff93549fee8f40b0959ac3173e25bae7d7870f/notes/parallel/building/HANDOFF.md). The [proposal](M1/exchange.md) is offered for discussion only. Its sample command and effect are available to F, B, V, G and R with this handoff. Keep B-CANCEL-01 with B and the independent audit. Actual placement rules, durable command identity, timber pricing and permission to integrate remain open.

**Next operation** is owner review of the refusal and both delivery routes. M2 is eligible only on a new dispatch. No approval is implied.

```text
Continue EOD Session 6 in mplepera-ai/EOD on prototype/divine-powers. Read notes/parallel/miracles/HANDOFF.md, verify its code ancestry, checksums and M1 replay, and compare the latest docs/1b-gameplay-prompts with ec23a95f0b17be8db65d78839eb54bf12495a81b. Resume any unfinished M1 correction first. If M1 is cleared, execute M2 only, Forest Growth and Spring, in the isolated miracles worktree. Keep a dry control, track finite water and harvest identity, test interruption and replay, record evidence, update this handoff and stop for review. No production or sibling edits and no merge.
```
