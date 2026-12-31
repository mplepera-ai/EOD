# Why Villagers Act and Believe · Phase 1E.2

**For a first playtest, start with the [Windows F6 guide](PLAY.md).** The rest of this page contains spoilers. Independent review and owner play are pending.

[Evidence index](audit-evidence/README.md) · [Verification](audit-evidence/verified.txt) · [Negative controls](audit-evidence/controls.txt) · [Claim map](trace.md) · [Claude assignment](Claude_Audit.md) · [Uncut walkthrough](audit-evidence/walkthrough.mp4)

![Fern's two recorded options in the extracted project](audit-evidence/pics/extracted/options.png)

## What the player can learn

Alder sets another place. The decision records low hunger. The household offered that job without offering a meal. At seven seconds the place is available. At twenty seconds the consumption record lets the player follow the place to Holly. On the Rain route Fern actually has two possible jobs. Prayer and conversation start at 18 each. Her recorded sociability adjustment raises conversation to 20. The player can learn why she talks with Gale without being told a story about who got priority for a seat.

Open **Why?** to examine the action. **Beliefs** starts with what the selected person knows. **View** switches people. **Back** returns to the earlier page and viewpoint. The notebook can stay open as time advances. “Earlier” distinguishes the held decision from the latest activity. The guide also covers the pond, interrupted work, accounts of rain, six attitudes and the public cairn.

For the 1E.2a correction and updated test counts, see [villager explanations](../1e-2a/README.md). Reproduce the historical results below using the original verifier at `7156d5c`.

## Which source was tested

| Pin | Value |
|---|---|
| Base [#15](https://github.com/mplepera-ai/EOD/pull/15) | `gameplay/1e1b-village-life` at `76e07b073d5c47e57dbcc759085ce8253df879a3` |
| Base game tree | `7ebca052deb3835f34657608954c08f0b967d248` |
| Recovery instructions, corrected assignment and disposition | `docs/1b-gameplay-prompts` at `3df1bddfae36419f259671f25462baea812fef37` |
| Superseded [#16](https://github.com/mplepera-ai/EOD/pull/16) publication | `99197c80654b37822d0bb04f12fd4a52d20a9a16` |
| Recovered implementation | `6fe1910356dbd7819167453ca2510cf0a211eaae` |
| Recovered probes and playable ZIP source | `f1e749d1db840bba8be408f955d2335b8c7e15e6` |
| Tested game tree through delivery | `ece162075f7c2b0af82dd29674770b2ef3a06f54` |
| Playable ZIP SHA-256 | `678c002e95be8c7b793667365f4303adb71cfb9a554b8f6ade8097f7ba64506c` |

Resolve the final review revision with `git rev-parse HEAD HEAD:game`. Only the evidence, verification tooling and review documents follow the recovered checkpoint. The ZIP is the original tested Godot project and Windows guide. Its bytes match the recovered audited ZIP. F6 opens `res://preview/village_life.tscn` in Godot 4.7.2. F5 still runs the benchmark.

## Findings

### Logic

[127 focused checks](audit-evidence/logs/proof.log) cover the decision, delivery, visit, memory, attribution, malformed ID, hidden fact and stale record cases. [Additional offer probes](offers.gd) test absent or truncated traces, altered household usage and needs, opening cards, retained decisions and historical denials across three process restarts. Fifteen decision pages and their two missing-data variants agree before and after reload. [Rain 751](audit-evidence/logs/revised-rain-write.log) records actor 11, prayer at 65 and conversation with 12. The selected row and modifier match the displayed reason.

### Compatibility

Both Rain at West Ridge at tick 20 and quiet use parent controls and four candidate variants each. Tick marks are 0, 7, 20, 24, 28, 34, 56, 108–111, 300, 600 and 1800. [The probe](routes.gd) varies 1×/Fast, reading/no reading, pause, page order, camera, text and motion. The 112 candidate comparisons include full authority, event order and count, RNG, spell and daily work, IDs, reserve, memories, villagers and beliefs, jobs, decoded sizes and restored 12-tick continuations. Intentional UI changes have separate tests.

The [Village Life disk matrix](audit-evidence/village/logs/) covers 13 independent saves per route, each read in a different process from the writer. All 26 pairs, continuations and decoded states agree with #15. Compressed lengths can vary with UTC in the envelope. The older 2160 refusal and continuation to 2172 remain coarse historical samples.

| Real development slot | Saved at 1800, bytes | Last saved tick / decoded bytes | First refused tick / decoded bytes | Continued at |
|---|---:|---:|---:|---:|
| [Village quiet](audit-evidence/logs/revised-silence-write.log) | 14,314,431 | 2123 / 16,722,827 | 2124 / 16,804,223 | [2136](audit-evidence/logs/revised-silence-read.log) |
| [Village Rain](audit-evidence/logs/revised-rain-write.log) | 14,736,911 | 2063 / 16,757,927 | 2064 / 16,841,730 | [2076](audit-evidence/logs/revised-rain-read.log) |
| [Legacy Focus Rain](audit-evidence/logs/revised-focus-write.log) | 7,678,250 | 4223 / 16,774,119 | 4224 / 16,827,571 | [4236](audit-evidence/logs/revised-focus-read.log) |

[CheckpointJob](adjacent.gd) checked the primary and tick-1800 backup byte for byte and compared live snapshots across each refusal. Each restored last good primary plus 13 ticks matches uninterrupted advancement. Parent and candidate agree. These boundaries depend on the command history. The unchanged 16 MiB decoded limit still constrains long sessions, especially at Fast.

### Endurance

Real elapsed time after warmup, captured on Linux via Xvfb and Vulkan Mobile with llvmpipe. Each clock run had its own time slot. The 1× run cast at tick 20, then made 30 inspection inputs across five cycles. Both Fast silence runs made 18 inputs across three cycles. The interrupted attempt stopped at 1395 and contributes no samples. The successful replacement began at tick zero.

| Run | Draws | Deadline draw time / tick | Last commit / tick | Last draw | Admitted at last draw | At pause / pending |
|---|---:|---:|---:|---:|---:|---:|
| [1×](audit-evidence/logs/desktop.log) | 11,719 | 1800.054127 / 1799 | 1800.135945 / 1800 | 1800.287144 | 1800.068734 | 1800.302576 / 0.302576 |
| [Fast](audit-evidence/logs/fast.log) | 160 | 27.111989 / 107 | 27.182238 / 108 | 27.332561 | 108.496442 | 109.386810 / 1.386810 |
| [Fast from ZIP](audit-evidence/logs/package.log) | 151 | 27.230996 / 108 | 27.056603 / 108 | 27.230996 | 108.017432 | 108.980536 / 0.980536 |

Times are seconds. Admitted and pending values are simulation seconds. A draw can cross the deadline before the corresponding tick is committed. Pause admits the remaining interval. Every draw reconciled committed time plus pending time with requested credit. Endpoints matched Rain 1800 or silence 108 exactly.

| Run | Closed gaps | Open gaps | Input including checks | Input to next draw |
|---|---:|---:|---:|---:|
| 1× | 139 / 230 / 618 | 143 / 232 / 457 | 8 / 92 / 101 | 146 / 226 / 259 |
| Fast | 167 / 221 / 240 | 174 / 213 / 302 | 5 / 12 / 12 | 176 / 204 / 204 |
| Fast from ZIP | 172 / 241 / 289 | 183 / 229 / 289 | 4 / 9 / 9 | 194 / 285 / 285 |

Values are median / p95 / maximum in milliseconds, rounded from [raw summaries](audit-evidence/verified.txt). Six closed-panel 1× gaps reached 500 ms. No open-panel gap or Fast gap reached 500 ms. None reached one second. Software rendering and probe work affect these timings. Actual device latency and uninstrumented play remain unknown.

### Meaning

The [quiet survey](audit-evidence/logs/revised-silence-write.log) counts 5,464 decisions. 1,404 have no job offer, 4,060 have one and zero have more. Rain gives 1,396 / 4,113 / 1 respectively. Idle is a fallback. Neither route records the household ranking rationale. All six idle cases with positive hunger at tick 12 show an unavailable meal and an unknown cause. At tick 24 even Pip's retained intent cannot inherit a later denial. The original offer and current outcome stay separate.

The listener can see a report and the speaker's name. Following that name changes viewpoint. An ordinary visit carries no testimony. Dara's direct doubt and later report coexist. Holly's cloud reading of rain differs from her uncertainty about crop recovery. The [two-cast case](audit-evidence/logs/revised-double.log) goes to 1800 with no construction. An uninformed villager retains an empty account. The public cairn describes agreement, arrival and construction without assigning faith.

### Experience

[Layout](audit-evidence/logs/fit.log) covers 447,077 checks across 2,522 pages. [Navigation](audit-evidence/logs/navigation.log) covers 9,153 checks. Rendered tours cover 640×360, 832×468, 1280×720, a 960×432 inset and a 1024×768 tablet layout. They exercise crowds, queued touch, mouse, text sizes, reduced motion, selection visibility, Back, held previews, focus loss, replay, locks and same-tick F8. The panel can change sides on returning from Holly while the selection, explanation and actions agree. The [narrow Back capture](audit-evidence/pics/small/back.png) shows a paginated account.

The 89-second film is an uncut sequence of 356 rendered frames at 4 fps using an injected clock. It illustrates the meal, evidence, viewpoint switch, return, no knowledge, cairn and water route. It does not measure real-time pacing. The owner and an unbriefed player still need to assess legibility, timing and whether the reason and beneficiary were understandable.

### Scope

Relative to #15, [village_book.gd](../../game/presentation/read_models/village_book.gd) reads detached evidence, [village_hud.gd](../../game/presentation/ui/village_hud.gd) lays out pages, and [village_life.gd](../../game/preview/village_life.gd) owns navigation and invalidation. Only the first changed in the recovered correction relative to 99197c8. Other changes are confined to this notes directory. No change to allocation, movement, social timing, personality, simulation, powers, storage, validation, clock or prior tests. Known moved-stone and table-corner observations remain for a separate review. No device or hardware campaign, owner acceptance, merge or later phase.

### Explainability

[Traceability](trace.md) maps player claims to events and gaps. The [independent review](Claude_Audit.md) asks for raw counterexamples, fresh controls and unbriefed answers. Personal interpretations describe evidence and attitudes, without estimating the probability of divinity. Developer checks establish provenance and reproducibility. They cannot establish player comprehension.

## Regression and reproduction

See [evidence, provenance and command index](audit-evidence/README.md) for split stages, fresh and reused sources, raw logs and negative controls. The older [archive](evidence/) stays separate. Use the repository root, Python 3.10 or newer with assertions, FFmpeg and ffprobe.

```bash
python3 notes/1e-2/verify.py
python3 notes/1e-2/negative_controls.py
```

For a new full run, use a clean complete clone, the pinned official Godot 4.7.2 standard binary with assertions enabled, Vulkan display and a new absolute directory outside the checkout. The serialized run can take hours.

```bash
bash notes/1e-2/run.sh /absolute/new/run
```
