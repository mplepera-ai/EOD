# Why Villagers Act and Believe · 1E.2 review record

Open **[Windows F6 and blind play guide](PLAY.md)** first. The rest of this record contains spoilers.

[Uncut 95-second walkthrough](evidence/walkthrough.mp4) · [Claim and source map](trace.md) · [Independent Claude assignment](Claude_Audit.md) · [Verification output](evidence/verified.txt) · [Reproduction](#reproduce)

![Alder's earlier choice and the meal it made possible](evidence/pics/normal/used.png)

## Source and scope

The draft targets [Village Life #15](https://github.com/mplepera-ai/EOD/pull/15), branch `gameplay/1e1b-village-life`, commit `76e07b073d5c47e57dbcc759085ce8253df879a3`, game tree `7ebca052deb3835f34657608954c08f0b967d248`. This exact head includes #14 at `e9fa6552f42b059f3483ce630908e9f852abb69b`. It matches the dispatch record. The chief reviewed evidence, with independent review and play still open. I found no later #15 blocker at dispatch. No simulation repair was needed. The production source commit is `1d0c72705813d0acccac0780d72631ae3e096eaf`, game tree `3f943c4735630647fbd75425ba00c8c4536dde0b`. Subsequent commits carry only tests, instructions and evidence. Resolve the delivered documentation revision with `git rev-parse HEAD HEAD:game` on the draft.

Assignment, review and owner observations were read from `ab82a9fe40f1e751c80b0807e3790dc98d54c6a8` in `notes/1b-gameplay-prompts/post-audit`. Reviewed Village Life rules and evidence, V1 and D1 controls, Phase 0/0B contracts and Phase 1 Rev A, particularly 61–63, 65, 67–70 and 72–75. The current decision, locality, observation, checkpoint and continuous-play contracts remain in force.

| Changed path | Purpose |
|---|---|
| [village_book.gd](../../game/presentation/read_models/village_book.gd) | A scene-local projection joins detached decisions, outcomes and retained personal evidence up to the published boundary. |
| [village_hud.gd](../../game/presentation/ui/village_hud.gd) | Measured, paginated notebook, matching portrait, labeled controls and touch rectangles in the existing palette. |
| [village_life.gd](../../game/preview/village_life.gd) | Install the notebook in the existing scene. Hold the original choice or basis across time. Switch viewpoint, preserve the return path and clear it on invalidation. |
| [logic.gd](logic.gd), [routes.gd](routes.gd) | Exercise actual production records, disposable mutations, matched routes and continuations. |
| [inspect.gd](inspect.gd), [navigation.gd](navigation.gd), [fit.gd](fit.gd), [live.gd](live.gd) | Exercise input, layout, captures, state transitions and real clock behavior outside the game. |
| [run.sh](run.sh), [verify.py](verify.py), [evidence](evidence/) and this directory's Markdown | Run, cross-check and hand off the evidence and playtest. |

## Findings by review area

### Logic

The notebook reads the completed selection and updates status as the clock advances. It distinguishes an open place from an actual meal, a reservation from pickup, and a delivered load from returns. A meal can link back to its setter. The builder's public sequence ends at construction. Entering an individual viewpoint opens their own decision and optional memory. [127 checks](evidence/logs/proof.log) include malformed IDs, missing records and owners, duplicate labels, cycles, hidden inputs, altered present needs, unavailable alternatives, closed work, later visits and replacement at the same tick. Damaged records were introduced only in test views. The persisted validators have no edits.

### Compatibility

Both full parent routes and four candidate variants per route use 0, 7, 20, 24, 28, 34, 56, 108, 109, 110, 111, 300, 600 and 1800. Matched controls use no inspection or read the notebook at every mark, swapping order, changing text size and motion, moving the camera, pausing at selected marks and running at both speeds. Compare every ROUTE and PROOF line. They include full canonical authority, ordered ledger and count, RNG, spell including daily work, next entity ID, reserve, memories, villagers including beliefs, jobs, decoded bytes and a freshly restored 12-tick continuation. IDs and the event high-water mark are also in the canonical hash. No assertion of identical UI is made. New pages and their actions are intentional. The underlying inspection-builder card digests in the disk tests remain independently comparable.

The inherited matrix uses 0, 2, 5, 7, 20, 24, 28, 33, 56, 108, 300, 600 and 1800 on each route. Compare writer to separate reader and to #15. Save envelopes use a UTC timestamp and an integrity field. Equal decoded sizes and matching canonical states can yield different compressed lengths. For example the quiet endpoint stored 486,033 bytes here and 486,036 in #15.

| Route | Saved at 1800 | Sample at 1920 | Sample at 2040 | Refused at 2160 |
|---|---:|---:|---:|---:|
| West rain at 20 | 14,736,911 | 15,681,783 | 16,633,821 | 17,601,149 |
| Silence | 14,314,431 | 15,271,071 | 16,176,833 | 17,083,923 |

All cells use decoded bytes. The last two in-budget measurements after 1800 are samples only. The exact first over-limit tick is unknown. Both refusals preserve the original file byte for byte and leave the running snapshot unchanged. Continuation reaches 2172 and readback returns the saved 1800 world. See [rain refusal](evidence/village/logs/rain-limit.log) and [silence refusal](evidence/village/logs/silence-limit.log). History, player Resume and the 16 MiB budget have no changes.

### Endurance

Official Godot 4.7.2.stable.official.ed1daf0bf with assertions, Linux, Xvfb, Forward Mobile Vulkan, llvmpipe software rendering. Real PlayClock, post-draw input and frame sampling. No forced step timing in these two runs. Other isolated probes shared CPU. Paused warmup is outside the elapsed window. Each frame checks admitted credit against committed and pending time. No lost credit or focus outage was observed.

| Live route | First draw after wall goal | Final committed tick and time | Elapsed at final draw | Admitted by that draw | Requested at Pause / pending |
|---|---|---|---:|---:|---:|
| [1× rain](evidence/logs/desktop.log) | 1800.249 s, tick 1799 | 1800 at 1800.527 s | 1801.106 s | 1800.441 s | 1801.305 / 1.305 s |
| [Fast quiet](evidence/logs/fast.log) | 28.203 s, tick 73 | 109 at 41.823 s | 42.889 s | 163.385 s | 171.856 / 62.856 s |

Pause samples the clock again. Work can remain pending. Fast reached tick **109**, which matches the separate parent silence reference at **109**. It could not sustain 4× wall speed. The 1× run drew 2,011 frames and Fast drew 29. Both end states match. The following measurements are milliseconds, with nearest-rank percentiles. A gap belongs to the frame that finished it. Requests cover opening, Why, Back, Beliefs, Memory when available, and closing. Synchronous handling includes test assertions. Input-to-draw includes rendering.

| Route and sample | n | Median | p95 | Maximum | ≥500 ms | ≥1 s |
|---|---:|---:|---:|---:|---:|---:|
| 1× closed | 1770 | 790 | 1673 | 5629 | 1538 | 480 |
| 1× open | 241 | 936 | 1900 | 4298 | 227 | 96 |
| 1× input handling | 30 | 62 | 641 | 692 | 2 | 0 |
| 1× input to draw | 30 | 1063 | 3011 | 4126 | 27 | 19 |
| Fast closed | 11 | 1512 | 2147 | 2147 | 11 | 8 |
| Fast open | 18 | 1474 | 1845 | 1845 | 18 | 18 |
| Fast input handling | 18 | 29 | 55 | 55 | 0 | 0 |
| Fast input to draw | 18 | 1453 | 1907 | 1907 | 18 | 18 |

These stalls are material. The samples include contention and very few Fast draws. They cannot isolate the cost of the notebook. This confirms clock accounting and continuity. It leaves responsiveness on an owner's machine open. No hardware testing or performance campaign was conducted.

#### Packaged build check

I repeated the identical Fast route in the [extracted ZIP](evidence/logs/package.log) after the other Godot processes finished. The first draw after 27 s was at 27.157 s, tick 107. The last commit at 27.258 s reached tick **108**, matching its own parent reference. At the final draw (94 frames, 27.470 s elapsed), admitted time was 108.694 s. At Pause the clock had requested 109.974 s and retained 1.974 s. No input or time credit was discarded. This additional observation uses the same software renderer and options. It does not establish device performance.

| Packaged Fast | n | Median ms | p95 ms | Max ms | ≥500 ms | ≥1 s |
|---|---:|---:|---:|---:|---:|---:|
| Closed | 31 | 267 | 416 | 436 | 0 | 0 |
| Open | 63 | 282 | 413 | 570 | 1 | 0 |
| Input handling | 18 | 6 | 61 | 61 | 0 | 0 |
| Input to draw | 18 | 273 | 421 | 421 | 0 | 0 |

### Meaning

Alder prepared the extra place. [Before use](evidence/pics/normal/available.png) it has no named recipient. [Holly's meal](evidence/pics/normal/diner.png) supplies the later link and relieves Holly’s hunger. Juniper's pond trip shows [pickup](evidence/pics/water/pickup.png) and [watering](evidence/pics/water/result.png) in silence. Rain instead causes either [release before pickup](evidence/pics/early/released.png) or [return after pickup](evidence/pics/late/result.png).

[Briar saw the rain and remained unsure](evidence/pics/normal/direct.png). [Alder heard Briar and considered a keeper possible](evidence/pics/normal/memory.png). Dara's direct uncertainty at 20 and later interpretation of Clover's report at 24 are separately reachable. [Elm has no story](evidence/pics/normal/none.png). The [two-cast route](evidence/pics/double/cloud.png) gives Briar a natural reading. The [cairn](evidence/pics/normal/clearing.png) records agreement, arrival and work, without assigning private meaning to the site.

### Experience

The player can follow the table and rain stories without leaving the island. [640×360 large text](evidence/pics/small/listener.png) · [832×468](evidence/pics/water/fetch.png) · [1280×720](evidence/pics/normal/table.png) · [960×432 inset](evidence/pics/wide/memory.png) · [1024×768 inset](evidence/pics/tablet/clearing.png). The [inspection tour](inspect.gd) uses viewport input with an injected clock and physical render frames. The 640×360 video records every post-draw after setup across one session and a confirmed Replay, encoded offline at 4 fps without cuts. It steps time and lingers on pages. It does not measure frame rate or response time. The endpoint screenshots come from live sessions.

The [fit sweep](evidence/logs/fit.log) exercised 2,661 pages at the narrow size with large text, measuring overflow, safe bounds, control overlap, hit access and minimum 48×48 targets. [Checkpoint and input probes](evidence/logs/locks.log) also cover queued touch, shielding, saving, same-tick restore, blur and Replay. The returned page and camera are checked after a viewpoint change. The [navigation probe](evidence/logs/navigation.log) also checks both of Dara’s accounts, 20 repeated inputs, a deep return path, rotation, zoom and an active held preview. Human comprehension, controller comfort and Windows play are pending. The action captions are testable in the custom HUD. No screen reader or assistive hardware was tested.

### Scope

Only the three production paths listed above change. No new authoritative fields, events, clocks, scorers, storage, launcher or background process. No prior evidence changes. The original Focus case remains separately checked in the [inherited meaning test](evidence/candidate/logs/meaning.log). No speculative 1E.3 work.

### Explainability

[Traceability](trace.md) maps each claim to its records. Projection tests alter unspoken facts while holding perceived facts fixed. The [rendered test](evidence/logs/normal.log) repeats the comparison for text, controls, hit map, captions, links and hints. The original evidence never answers whether the keeper exists. A missing receipt, an expired memory or an excluded option cannot supply an explanation. The projection shows available alternatives, current levels and recorded changes. Presentation names are generated from existing seeds. No names or explanations are persisted.

## Reproduce

Use a clean Linux checkout with full Git history, Bash, coreutils, Python 3.11+, official Godot on PATH, Vulkan display, FFmpeg and ffprobe, plus unzip. Xvfb can provide an isolated 1600×1000×24 display. Allow multiple hours and several GB of disposable storage. Use a new directory outside the checkout. Keep private user data out of all probes.

```bash
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1
git rev-parse HEAD HEAD:game
git diff --stat 76e07b073d5c47e57dbcc759085ce8253df879a3 HEAD -- game
python3 notes/1e-2/verify.py | cmp - notes/1e-2/evidence/verified.txt
bash notes/1e-2/run.sh "$(mktemp -d)/why"
```

## Regression evidence and collection

| Check | Outcome and raw source |
|---|---|
| Village Life | [258 checks](evidence/village/logs/logic2.log), regular and stripped-assert startup. [Parent and candidate surveys](evidence/village/logs/) and paired reads retain the original classification, checkpoints and commands. |
| Targeted | [1,367 successful checks](evidence/candidate/logs/port.log) across eleven existing suites. |
| Gameplay | [5,179 checks across 56 groups](evidence/candidate/d1-port/history.log) with zero failures in the inherited disposable gameplay configuration. The [unmodified benchmark](evidence/candidate/d1-port/benchmark.log) exited 1 with only the expected production gameplay shell launcher check. The older 78be78b control uses its own historical 5,177-check configuration. |
| D1 | [Focus and Drought](evidence/candidate/d1-port/scenario-write.log) exercised foreign primary, backup, refusal and final write failure. [Restart](evidence/candidate/d1-port/scenario-read.log) continued each at 12 → 24. [Readback](evidence/candidate/d1-port/readback.log), [16 atomic faults and two missing anchors](evidence/candidate/d1-port/faults.log), [forgeries in both encodings](evidence/candidate/d1-port/forgeries.log), [malformed storage and retry](evidence/candidate/d1-port/storage-write.log) and [recovery](evidence/candidate/d1-port/storage-read.log) passed. |
| Older history | All four Focus/Drought × rain/silence routes match the historical seven hashes and six continuation pairs apiece. [Saved 4223](evidence/candidate/d1-port/limit-write.log) at 16,774,119 decoded bytes. Refused 4224. The live and [restored](evidence/candidate/d1-port/limit-read.log) routes matched at 4236. |
| V1 and prior evidence | [Original archived results and negative controls](evidence/logs/v1.log) include 8 accepted and 48 refused cases with the three prior host stalls. The old live traces are explicitly reused controls. The control summary appears twice, once with the archived reference and once with a fresh one. The fresh twelve-row reference is independently regenerated, including silence 108–111. [Candidate controls](evidence/logs/candidate-v1.log) use that reference. |

### How these results were collected

The serialized recipe above is a clean rerun. Collection used the same scripts in separate processes, XDG profiles, timeouts and Xvfb displays. All new scripts live outside the game. Logs require a clean terminal marker and zero exit except for the explicitly checked benchmark. The archive retains the relevant raw logs, selected screenshots, uncut movie, checker inputs and verification transcripts. Large survey logs use lossless gzip. Disposable profiles, duplicate captures, intermediate frame files and saves are omitted.

- `notes/1e-1/run.sh` ran at the pinned #15 parent. The candidate ran the same launcher through restart and startup. Its inherited checker used the same fresh 78be78b historical D1 run and the separately executed `python3 -u notes/1d3-3a/verify.py NEW_DIR` from the candidate. The two checkers read the resulting logs in their original directory layout. No parent gameplay result substitutes for the new Village Life probes.
- The Village Life runner was split to run its original write/read/limit sequence in parallel with unrelated probes. Those exact logs went into the original verification directory. The original before and after scene probes remain separate from the new uncut video. The old comparison video was checked as archived media. A new side-by-side encoding is unnecessary for investigation.
- The parent controls and inherited tests overlapped development. The active inspection tests, screenshots and clock runs use the production game tree identified above. Fresh profiles and strict exit and error checks distinguish successful runs from development attempts. Earlier development attempts included a script member name collision, a covered selection during a test tap, and over-specific test assertions for the cancellation wording, style object identities and unused place. The driver now zooms out when needed and checks the separate recorded stop reasons, actual drawn text and hit areas. No old test or golden evidence was edited.
- The exported project ZIP was checked with `unzip -qt`, compared against the game directory after extraction and launched with the normal [headless inspection tour](evidence/logs/project.log). For another run set GAME to the extracted absolute game directory in the run helper. The original F5 launcher remains the benchmark. The distributed ZIP was archived at d82135f536927416dc95b48ec2d955a3a6ac201e. Its SHA-256 is f351a65b8708546f00a717b63b5e4bea7998f66c993d2f9b1976a6a4ec2f6f58.

Independent audit and owner play are the next gates. No merge or phase acceptance is implied.
