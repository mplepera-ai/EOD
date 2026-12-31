# Session 6 · M3 Fire & Weather

**Ready for independent review** · [Watch the 28-second trial](M3/storm.webm) · [Annotated film, controls and arithmetic](M3/README.md) · [Checksums](M3/checksums.sha256) · [M2 handoff](https://github.com/mplepera-ai/EOD/blob/ab5edc06fe2a5ba929ed15da918c9e3518f2e431/notes/parallel/miracles/HANDOFF.md)

![Eight tiles burning at tick 5 on the dry Spark route. Two cottage exposure bars are filled.](M3/after.png)

**The north gust bought two ticks.** On seed 63, dry Spark at D3 reaches E3 at tick 1. A north gust sends the first spread to D2. The wind returns east after three spreads and the cottage still reaches three bars. Extinguish or Rain at tick 1 keeps the cottage at zero. The proxy records heat only. There are no repair jobs, building changes or belief effects.

| Control | First exposure | Fuel used out of 123 | Reserve left |
| --- | ---: | ---: | ---: |
| Dry Spark | 4 | 54 | 4 |
| Wet D3, no fuel, altered quote or idle | Never | 0 | 5 |
| Spark and north gust at 0 | 6 | 51 | 3 |
| Spark then Rain at 1 | Never | 1 | 2 |
| Spark then Extinguish at 1 | Never | 1 | 3 |
| Dry Lightning | 4 | 54 | 3 |

Compare [before](M3/before.png), [east](M3/east.png), [north](M3/north.png), [partial suppression](M3/mist.png) and [complete containment](M3/contained.png). The [full measurements](M3/routes.csv) include the damp, edge and quiet controls. The film also pairs Lightning with Rain and demonstrates the limit of a late cross-shaped intervention. See [exact frame references](M3/README.md#film-guide).

## Launch and reproduce

From the repository root on Windows, use the official Godot 4.7.2 console build with assertions. Set `$Godot` to the executable path if it is outside PATH. Each runner uses disposable profiles. Film runs write numbered frames in the temporary directory. Check free space before recording.

```powershell
$Godot = (Get-Command Godot_v4.7.2-stable_win64_console.exe).Source
& ./notes/parallel/miracles/M3/verify.ps1 -Godot $Godot -Play
```

For F6 open [miracle_lab.tscn](../../../game/prototypes/eod_miracles/miracle_lab.tscn) and select **Fire & Weather** in the [header](M3/entry.png). The direct scene is [storm.tscn](../../../game/prototypes/eod_miracles/storm/storm.tscn). Tap D3, cast Spark, then Step. Restart, cast Spark and Gust toward North, then Step. Restart on Wet and try Spark again. Aiming holds time. The highlighted area, cost, conditional odds and risk appear before confirmation. Each route starts with a fresh trial reserve. [More controls](M3/README.md#play).

```powershell
& ./notes/parallel/miracles/M3/verify.ps1 -Godot $Godot -Film
& ./notes/parallel/miracles/M3/check-exports.ps1
& ./notes/parallel/miracles/M1/verify.ps1 -Godot $Godot -Regression -Film
& ./notes/parallel/miracles/M2/verify.ps1 -Godot $Godot -Film
```

Omit `-Film` for headless checks only. For fresh startup and suite comparisons, unpack separate `git archive <revision> game` archives for the parent and tested code below. Give each command empty APPDATA and LOCALAPPDATA directories. In each archive run the following commands. Compare the loaded resource list and diagnostics for startup and normalize only microsecond fields in the suite output.

```powershell
& $Godot --headless --path game --verbose --fixed-fps 30 --quit-after 5
& $Godot --headless --path game --verbose --fixed-fps 30 --quit-after 5 res://preview/village_life.tscn
& $Godot --headless --path game --script res://tests/run.gd --quit-after 600
```

## Source identity

- Matthew dispatched M3 on the existing `prototype/divine-powers` branch in the isolated `EOD-M1` worktree tracking origin. The [brief](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/06-miracles.md) and [catalog](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/miracle-catalog.md) remain at docs `1527d5742a5d2b94761619826c233612c98bac5c`. Develop ancestor `7156d5c8ac0216bc169156a94a5b321b247c61db` and main design `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3` remain unchanged. No independent M1 or M2 verdict was found on fetched branches. This delivery leaves earlier reviews open.
- Parent `ab5edc06fe2a5ba929ed15da918c9e3518f2e431` contains M2 code `1182728729dd8cb2053d6251c0296117017d91d1`, game tree `2b246b96d7a57024050baedd7a12a82b8652fb77`. At the parent all 49 M2 hashes matched. The fresh M2 paired replay reproduced its archived tape before M3 work. Verify old manifests at their historical submissions because the launcher and handoff change between milestones.
- **Tested M3 code** `bada627b9533d1f4f20b3b61cf4ee6c88fbffaa8`, game tree `54226ac28d74bec5c977d65a7b571aa241058633`, [storm subtree](../../../game/prototypes/eod_miracles/storm/) `935e339acc1a10bfda716284e12b0c46f6e0b66f`. The handoff is a separate notes-only commit. Resolve its SHA with `git log -1 --format=%H -- notes/parallel/miracles/M3/checksums.sha256`. No game edits remain uncommitted.
- The launcher adds navigation and makes room for it. All new game files are under `storm/`. The M2 grove tree `0d42c31ad5f383297492a961f6e86b4092ec454f`, original fixture blob `c6b5fac2f6244de9f786d2651a8c64f264b23a4f`, old tests and prior evidence directories are unchanged. No sibling, production, project settings, save schema, dependency or export changes.

## Fresh review evidence

Windows, `4.7.2.stable.official.ed1daf0bf`, Vulkan 1.3.260 Forward Mobile on AMD Radeon graphics. Each profile was empty at start except intentional save writer/reader pairs. The two production suites ran in sequence. Other functional checks and rendering overlapped some runs. Timings are incidental. No hardware, performance or mobile-device claim.

| Gate | Result |
| --- | --- |
| Logic | [5,000 model checks](M3/model.txt), exit 0. Includes 72 boundary trials, 32 paired damp seeds, conservation, eligibility, cooldown, no-op, cancellation, retry and changed-price controls. A damp miss costs the disclosed amount. Refusals draw nothing. |
| Compatibility | [Fresh M1, M2 and production controls](M3/regression.txt) exited 0, including the five powers, historical saves and Village Book pairs. [Startup](M3/startup.txt) matched. [Parent](M3/parent-suite.txt) and [M3](M3/candidate-suite.txt) each passed 5,178 of 5,179 checks in 56 groups, exit 1. Both hit the existing P1A3 assertion expecting the gameplay shell. The default still loads the benchmark. Only microsecond fields differed. |
| Endurance | [A](M3/routes-a.txt) and [B](M3/routes-b.txt) passed 4,044 checks each, exit 0. Twelve scenarios × four seeds × 17 boundaries compared across one- and four-tick batches. [Event order and random streams](M3/trace.json), CSV, exposure export and both pairs of logs matched byte for byte between processes. No divergence across speeds. This is bounded deterministic replay, with no long-duration or persistence claim. |
| Meaning | [Independent cross-check](M3/cross-checks.txt) reconciled 204 default-seed boundaries and 79 [G/V samples](M3/exposure.json). The synthetic outdoor probe had 73 visible samples. Both controls had zero. No perception grants work, belief or rewards. |
| Experience | [Viewport A](M3/scene-a.txt) and [B](M3/scene-b.txt) passed 696 checks each, including the F6 route, touch, mouse, focus loss, pause, 1×, 4× and split frames. [Small](M3/small.txt) and [film](M3/film.txt) passed 24 and 355 checks. All exit 0. [Full decode](M3/decode.txt) confirmed 331 frames. Human comprehension remains for review. |
| Scope | Detached 45-cell experiment, synthetic wind, fuel and moisture, one cottage proxy and capped heat. Reused isolated NamedRng, typed data equality, perception and the production Rain cost and delay. No production weather, stock, power, villager or RNG writes. |
| Explainability | [Guide](M3/README.md) maps inputs to states, first differences and captures. [Proposed interfaces](M3/README.md#interfaces-offered-for-review) cover G, V, F, B and R at the tested code SHA. Only observable fields leave the debug trace for the witness example. |

**Failures and recovery.** Early review found that unchanged wind and repeated saturation could spend reserve, and that old flame art could remain cached when the last fire ended. The final build refuses those casts and refreshes the effect layer. The temporary drive filled during the first capture and archive comparison. [Interrupted attempts](M3/interrupted.txt) include save and image-write failures. After clearing temporary numbered frame intermediates, all affected runs were repeated from fresh profiles. No interrupted output supplies a passing result. The inherited launcher assertion is the sole remaining suite failure.

## Stop and next operation

Review the film, then repeat the dry, crosswind and suppression controls using the commands above. Trial costs, ignition thresholds, duration, witness geometry and authority over future damage all remain open. Nothing here approves integration or permanent balance. M4 is outside this dispatch.

```text
Continue EOD Session 6 on prototype/divine-powers in the isolated miracles worktree. Read notes/parallel/miracles/HANDOFF.md and compare current docs/1b-gameplay-prompts with 1527d5742a5d2b94761619826c233612c98bac5c. Verify M3 ancestry, manifest, ordered replay and any new review findings. Address assigned corrections first. When dispatched for M4, implement Raise and Lower Earth only under the Session 6 brief. Redistribute a bounded soil volume by drag, redirect a spring toward crops and show an unintended pool. Preserve protected footprints, outdoor cairn, doors, paths and stock. Exclude the temple hall only with a verified map. Show profiles, soil and water conservation, walkable approaches, refusal controls, restoration and frozen aim time. Keep production and sibling files unchanged. Return evidence and a separate handoff, then stop for independent review. No merge.
```
