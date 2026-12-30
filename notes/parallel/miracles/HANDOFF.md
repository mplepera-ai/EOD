# Session 6 · M2 Forest Growth and Spring

**Ready for Matthew's review** · [Watch the 30-second trial](M2/grove.webm) · [Play, compare and inspect the captures](M2/README.md) · [Checksums](M2/checksums.sha256) · [M1 handoff at submission](https://github.com/mplepera-ai/EOD/blob/c3de05446263a7f8f5bd3bdf43801b63c562a424/notes/parallel/miracles/HANDOFF.md)

![The wet willow has matured. The dry sapling and household stock remain unchanged.](M2/mature.png)

The spring feeds a living willow across a three-reach channel. Growth can accelerate the willow once it has water. Neither miracle grants timber. A separate, simulated harvest creates three distinct loose pieces once. No physical stock enters a production inventory.

## Launch

From the repository root on Windows use the official Godot 4.7.2 console executable. The PowerShell runner isolates the player profile. Set `$Godot` to the full executable path if necessary.

```powershell
$Godot = (Get-Command Godot_v4.7.2-stable_win64_console.exe).Source
& ./notes/parallel/miracles/M2/verify.ps1 -Godot $Godot -Play
```

The shared F6 entry stays [miracle_lab.tscn](../../../game/prototypes/eod_miracles/miracle_lab.tscn). Choose **Forest & Spring** in the top bar. [grove.tscn](../../../game/prototypes/eod_miracles/grove/grove.tscn) opens M2 directly. Switching either way starts a clean run. Try a dry season, restart and open Spring, then try adding Forest Growth at tick 3. Use **Step**, **1×**, **4×** or **Pause**. Aiming pauses the clock. Confirm explicitly or cancel. **Field notes** records stage timing and watering shortfalls. See the [annotated film and exact assumptions](M2/README.md).

| Same starting fixture | Maturity | Reserve remaining | Loose timber | Household timber |
| --- | ---: | ---: | ---: | ---: |
| Dry, no intervention | Never in 36 ticks | 5 | 0 | 2 |
| Spring at tick 0 | 13 | 3 | 0 | 2 |
| Spring plus Growth at 3 | 10 | 2 | 0 | 2 |
| Same, harvest at 10 | 10 | 2 | 3 | 2 |
| Spring plus Growth at 3 and 6, harvest at 8 | 8 | 1 | 3 | 2 |

**First expected differences.** Opening the source at tick 0 spends two trial reserve. The first 4 L move at tick 1. At tick 2 the willow uses its first litre. The boosted and spring-only paths first differ in reserve and pending acceleration at tick 3. The first point difference occurs at tick 4, the first visibly distinct stage at tick 6. The moisture histories remain identical. Site 501 cannot receive Growth. Control 305 stays dry. A boost at 11 of 12 points is refused because it cannot save a tick.

**Water accounting.** Eleven releases of 4 L and one of 3 L exhaust the 47 L source at tick 12. Six litres are still traveling then. The outlet finishes by tick 14. By tick 36 there are 38 L used or evaporated, 9 L out and 0 L left. [Measurements](M2/water.csv) include each store, transfer rates and root/control comparisons. In the six-inspection dry-season example, potential 2 L watering trips fall from six to one. [Field notes](M2/notes.png) show the demand returning at tick 24. No trips or automatic watering are granted.

## Identity and scope

- Matthew directly dispatched M2. The [Session 6 brief](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/06-miracles.md) is unchanged. Docs `1527d5742a5d2b94761619826c233612c98bac5c` added the first-home decisions and [a separate M1 review request](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/post-audit-actions.md). No independent M1 result was found on the fetched branches. This dispatch does not accept M1 or supersede its audit.
- Continued the private `EOD-M1` worktree on `prototype/divine-powers`, tracking `origin/prototype/divine-powers`. Ancestor develop `7156d5c8ac0216bc169156a94a5b321b247c61db`, main design `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3`. Parent M1 `c3de05446263a7f8f5bd3bdf43801b63c562a424`, tested M1 code `f4c2b671b6eca96874d6c3d7e78fa455e61b753e`, game tree `aa8c5393437e72f2396a5d585f63e7aaee4116fc`. All 30 original hashes matched before work. Verify the historical manifest at the original M1 commit, where its handoff and tab header are intact.
- **Tested code** `1182728729dd8cb2053d6251c0296117017d91d1`, game `2b246b96d7a57024050baedd7a12a82b8652fb77`, M2 subtree `0d42c31ad5f383297492a961f6e86b4092ec454f`. The handoff is a separate notes-only child. Resolve it with `git log -1 --format=%H -- notes/parallel/miracles/M2/checksums.sha256`. No outstanding game edits.
- [grove/](../../../game/prototypes/eod_miracles/grove/) holds the detached owner in `grove_fixture.gd`, the F6 scene and controls in `grove.tscn` and `grove.gd`, static landscape in `valley.gd`, dynamic plant and water art in `grove_art.gd`, and model, replay and viewport drivers in `test_grove.gd`, `test_replay.gd` and `test_season.gd`. The only M1 code change replaces the subtitle with navigation. All M1 test sources and evidence in M1/ are intact.
- Shared fixture blob `c6b5fac2f6244de9f786d2651a8c64f264b23a4f` stays unchanged. New IDs and all overlay stock are M2-only. See [the direct request, receipt and visible effect example](M2/exchange.json) and [proposed F/G/V/B/R boundaries](M2/README.md#interfaces-offered-for-review). No sibling scripts were imported. Real material custody, timing, pricing, perception and persistence remain unresolved for integration.

## Reproduce and review

Windows, `4.7.2.stable.official.ed1daf0bf` with assertions. Separate empty APPDATA and LOCALAPPDATA per process except the intentional production writer/reader pairs. Rendered on Vulkan 1.3.260 Forward Mobile, AMD Radeon graphics. No device test, network runtime, new dependency or gameplay export.

```powershell
& ./notes/parallel/miracles/M2/verify.ps1 -Godot $Godot -Film
& ./notes/parallel/miracles/M1/verify.ps1 -Godot $Godot -Regression -Film
```

For the legacy floor, run the [parent comparison procedure](M1/reproduce.md#parent-comparison-and-the-known-failure) in fresh game archives of the M1 submission and M2 tested code above. Both startup commands use five headless frames at fixed 30 fps. Run the full suite separately with `godot --headless --path game --script res://tests/run.gd --quit-after 600`. The suite pair ran in sequence. Some other functional checks and rendering overlapped. No isolated performance measurement is claimed.

| Gate | Fresh evidence |
| --- | --- |
| Logic | [712 checks](M2/model.txt), exit 0. Costs, denials, controlled occupancy, wet and dry paths, partial last release, per-reach and whole-patch accounting, unavailable owner, late retries and one harvest per generation. [Independent cross-checks](M2/cross-checks.txt) verify the exported budget and event links. |
| Compatibility | [M1, powers and village runs](M2/regression.txt) exited 0, including historical save controls and three Village Book writer/reader pairs. [Startup loads](M2/startup.txt) matched. Both [M1](M2/parent-suite.txt) and [M2](M2/candidate-suite.txt) passed 5,178 of 5,179 checks across 56 groups and exited 1 on the same P1A3 assertion that expects the gameplay shell. F5 still selects the benchmark. Only timing fields differed. |
| Endurance | [Writer A](M2/write-a.txt) and [writer B](M2/write-b.txt) passed 251 checks each. [Reader A](M2/read-a.txt) and [reader B](M2/read-b.txt) passed 5,410 each, all exit 0. Each pair rebuilt six histories at 235 boundaries and compared 4,501 later steps, including interrupted preview, partial releases and both sides of harvest. Same tape SHA-256 `32a23c3d153231796f74960450bca442b7b29fc52c4dca19d2cf743fcbd63b56`. Trusted replay only, no live save, long-duration or migration claim. |
| Meaning | Wet growth leaves wood at zero until a separate simulated felling. IDs 304-1 through 304-3 stay on the ground. Household 101 retains both stored logs. The demand projection grants no work, devotion, housing or income. |
| Experience | [Viewport A](M2/scene-a.txt) and [B](M2/scene-b.txt) passed 190 checks each, equal across 1×, 4× and split frame schedules. [Small](M2/small.txt) and [film](M2/film.txt) passed 20 and 383 checks at 960×540 and 1440×810. All exit 0. Reviewed [small notes](M2/notes-small.png), growth, refusal, harvest and final accounting. [Full VP9 decode](M2/decode.txt) verified 363 frames at 12 fps. Human interpretation is for Matthew. |
| Scope | Nine game files in the assigned prototype path. Notes and evidence only under this lane. Production weather, saves, startup, five controls, tests, RNG and sibling branches unchanged. |
| Explainability | The time series, annotated stills, field notes, sample commands, effect geometry and one-to-one spend records can be inspected without consulting any private saves. Candidate source and all M2 evidence except the checksum file itself are covered by the manifest. |

The viewport driver produces numbered JPEGs and PNG keyframes. The silent WebM was encoded locally using FFmpeg with 12 fps, MJPEG image pipe, libvpx-vp9, realtime deadline, cpu-used 3, CRF 18, zero target bitrate and yuv420p. No encoder is required to play or run the checks. Earlier M1 logs are archived evidence only. M1 checks in the table were run afresh.

**Development findings.** The initial model test miscounted bank evaporation as root use at tick 4 and expected time beyond tick 36. Per-reach checks now independently reconcile those losses and the season stop. A first render reported invalid triangulation at a channel bend even with exit 0. The channel now uses stroked paths. Review also caught a second press landing on an unrelated action and a Growth charge too close to maturity. Confirm now has its own hit area. The late cast is refused. All final scripts check engine diagnostics as well as exits.

## Stop

M2 is submitted for independent review and owner judgment. Review the film and reproduce the dry, spring-only and boosted runs first. No merge, integrated building, approval, permanent water model, or M3 work has been performed.

```text
Continue EOD Session 6 on prototype/divine-powers in the isolated miracles worktree. Read notes/parallel/miracles/HANDOFF.md. Verify the M2 tested ancestry, checksums, paired interruption replay and any new review findings. Compare the current docs/1b-gameplay-prompts with 1527d5742a5d2b94761619826c233612c98bac5c. Resolve any outstanding assigned correction first. If M2 is cleared, implement M3 only, Spark, Extinguish, Gust and Lightning, under the Session 6 brief. Keep production weather unchanged. Compare wet, dry, crosswind, no-fuel, rain-after-ignition and failed casts. Check event order and RNG across speeds. Supply before/after captures and G/V exposure examples, update the handoff and stop for independent review. No production or sibling edits and no merge.
```
