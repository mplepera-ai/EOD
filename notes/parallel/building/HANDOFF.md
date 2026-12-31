# Session 4 · Resources and construction

**B5a · Ready for independent verification · 30 December 2026**

[Corrected film](B5a/stone-clearing.mp4) · [Findings and reproduction](B5a/README.md) · [Source pins](B5a/pins.txt) · [Checksums](B5a/checksums.sha256) · [Draft PR 18](https://github.com/mplepera-ai/EOD/pull/18) · [Previous handoff](https://github.com/mplepera-ai/EOD/blob/207a43f6226d5f2e9fb63720731d258ec6379e28/notes/parallel/building/HANDOFF.md)

Matthew dispatched the three corrections from independent B5 verification, regression coverage, full reruns and an evidence update. In the temple playback one tap now holds the scene. The first cottage payment records every reason the temple must wait. The on-screen text explains what happens after the roof goes up and when support is withdrawn.

## What changed

1. [Touch at receipt 9](B5a/review-input.txt) now holds both logs. The scene handles native touch once, ignoring its emulated mouse copy. Engine-wide settings are unchanged. Separate tests exercise Pause, Inspect, the cairn and More, then Play or Close.
2. [Home first receipt 14](B5a/home.jsonl#L14) lists shelter, timber and labor. Seven work units remain and the temple needs eight. Both budgets are debited together before the receipt is assembled. All refusal, replay and validation checks remain in place.
3. [Cottage 34](B5a/home34.png) explains the final move-in shift. [Support lost 14](B5a/withdrawn14.png) reports ten stored logs. [Inspection due 80](B5a/inspection80.png) shows a pending inspection, while the [willing inspector](B5a/hall80.png) actually checks the exits.

## Revision and scope

| Reference | Value |
| --- | --- |
| Branch | `prototype/resources-construction` tracking `origin/prototype/resources-construction` in a separate clone. No intervening work at intake. All required files are in the code and evidence commits. No uncommitted changes required. |
| Starting parent | [B5 evidence](https://github.com/mplepera-ai/EOD/commit/207a43f6226d5f2e9fb63720731d258ec6379e28), above [B5 code](https://github.com/mplepera-ai/EOD/commit/70506c83c8c6b0232002a381bc871cddda9b4ad5) and [B4a](https://github.com/mplepera-ai/EOD/commit/2711ebe0c07b4e90a15041ac6c41fb99f15d7856). Verified 88 B5 and 58 B4a manifest entries on their own pins. |
| Tested B5a code | [d052bbf554dd19ab0c156d2d9ced28a2f634bcc3](https://github.com/mplepera-ai/EOD/commit/d052bbf554dd19ab0c156d2d9ced28a2f634bcc3), game tree `229c8b3d2526bfe704450617fa1a278fdd9d18b2`. The [development record](B5a/development.md) documents the identical local and GitHub trees. |
| Instructions | [Roadmap](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/04-building.md), [agreement](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/contracts.md), [handoff template](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/handoff.md) at `docs/1b-gameplay-prompts` `1527d5742a5d2b94761619826c233612c98bac5c`. Develop remains `7156d5c8ac0216bc169156a94a5b321b247c61db`. |
| Evidence revision | Notes-only child of the tested code. Resolve with `git log -1 --format=%H -- notes/parallel/building/B5a/checksums.sha256`. Check older manifests on their own pins. |
| Tools | Godot `4.7.2.stable.official.ed1daf0bf` with assertions, seed 104. Headless and Vulkan Mobile on Xvfb with Mesa llvmpipe. Clean game archives and disposable profiles. Full benchmarks ran sequentially. Rendering and functional checks overlapped. No performance inference. |
| Limits | Only `game/prototypes/eod_build/` and `notes/parallel/building/`. All B1–B5 evidence directories are unchanged. No launcher, production, shared data or save schema changes. No new proposal lifecycle, B4b, integration or merge. |

## Results and restart boundary

[Run instructions](B5a/README.md#reproduce) · [Exact commands](B5a/verify.sh) · [Negative and positive results](B5a/README.md#before-the-fix)

| Review gate | Observation |
| --- | --- |
| Logic | [Two passes](B5a/regression.txt) of B1–B5 with 427, 1,992, 1,213, 5,654, 26,981 and 14,719 checks apiece. Prior outputs match, including B2–B4 sweeps, 40 B4 cancellation boundaries, the five B4 histories, 169 restores and 3,113 later ticks. The 68 injected withdrawals and the diverted carrying control remain separate. |
| Explainability | [271 feedback assertions](B5a/feedback-after.txt) pass on each run. [640×360](B5a/input-after-640x360.txt) and [1280×720](B5a/input-after-1280x720.txt) each passed 16 input cases. [The original review probes](B5a/extra.txt) also passed. |
| Endurance | [Two writers](B5a/write.txt) matched byte for byte. Each [cold reader](B5a/read.txt) restored all 241 states and reproduced 7,443 later ticks. The [audit](B5a/audit.txt) accounts for 230 receipts and all 130 piece histories. Five damaged inputs were rejected. |
| Meaning | A willing inspector opens six places. A declined inspection leaves an identical roof with no capacity. A household can move in without fetching a seventh log. [The 11 outcomes](B5a/extra.txt) retain their prior costs. |
| Scope | Only the prototype and its notes changed. [The code diff](https://github.com/mplepera-ai/EOD/compare/207a43f6226d5f2e9fb63720731d258ec6379e28...d052bbf554dd19ab0c156d2d9ced28a2f634bcc3) contains three script edits and two new tests. |
| Experience | [32 viewport comparisons](B5a/capture.txt) across 11 cases, plus keyboard and direct viewport input. The silent 39-second comparison decodes to 546 frames at 14 fps. Human comprehension and physical devices remain untested. |
| Compatibility | [Both startup paths, 29 direct launches and village checks](B5a/startup.txt) passed. The [B5](B5a/b5-suite.txt) and [B5a](B5a/b5a-suite.txt) project benchmarks each exited 1 with exactly one inherited P1A3 failure in 5,179 checks. Output matches after removing timing values. The launcher assertion expects the gameplay shell and the project starts the Android launcher. |

**First failures on B5.** The new checks caught [two assertions at Home first 14 and four caption failures](B5a/feedback-before.txt). A single engine touch also [toggled each control twice](B5a/review-input.txt). These failures are absent on B5a. The [development record](B5a/development.md) separates the initial display setup error from gameplay.

**First intentional difference.** Only [one receipt field](B5a/delta.txt) changed. Home first 14 now records the labor shortfall for the temple. History is part of the fingerprint, so only Home first 14–35 differs in [restart.json](B5a/restart.json). The [cross-version check](B5a/packets.txt) loaded 219 unchanged B5 packets and rejected 22 superseded packets without mutating the current state. Use the new writer or continue from the verified tick 13 packet. All new packets restore. No migration of player saves is involved.

## Exchange and next operation

The [R4 public example](https://github.com/mplepera-ai/EOD/blob/d42823504fb9f0737d4942b4e7d57dc3818b40cd/notes/parallel/belief/R4/B-G-V.md) remains a script. The common store, volunteer, household, food report and route are fixture inputs. Rain alone creates no proposal. A home costs six logs and four work units. An inspected temple costs twelve and eight. Object 104, public access and the power and devotion balances are unchanged. Visitor attendance, maintenance and settlement-wide pathfinding are outside this correction.

At the B5a code pin G and V can inspect [playback](https://github.com/mplepera-ai/EOD/blob/d052bbf554dd19ab0c156d2d9ced28a2f634bcc3/game/prototypes/eod_build/temple_playback.gd) and [feedback](https://github.com/mplepera-ai/EOD/blob/d052bbf554dd19ab0c156d2d9ced28a2f634bcc3/game/prototypes/eod_build/temple_strip.gd). R and F can inspect [the work transaction](https://github.com/mplepera-ai/EOD/blob/d052bbf554dd19ab0c156d2d9ced28a2f634bcc3/game/prototypes/eod_build/building_run.gd), [corrected history](B5a/home.jsonl) and [restart comparison](B5a/compare_packets.gd). These are isolated examples.

**Stop for independent verification.** Matthew retains acceptance. The current roadmap lists no further numbered B milestone. Any optional B4b work or integration needs separate dispatch. An integrated religious trigger also requires an approved religion implementation.

> Independently verify EOD Session 4 B5a on `prototype/resources-construction`. Pin the handoff and its parent `d052bbf554dd19ab0c156d2d9ced28a2f634bcc3`. From a separate checkout with Godot 4.7.2 and X11 Vulkan, run `bash notes/parallel/building/B5a/verify.sh`. Check both taps at both sizes, the corrected cottage debit, the three caption boundaries, old-packet refusal and the inherited benchmark failure. Report any divergence. Keep PR #18 in draft. No edits, approval, merge or integration.
