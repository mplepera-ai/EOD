# Echoes of Divinity · P1 consolidation review

**HOLD — CORRECTIONS OR VERIFICATION INCOMPLETE**

All 116 findings in 18 scripts are corrected. The focused candidate checks passed. The full inherited I3 run was interrupted when the execution host went offline. Keep this draft unmerged. A clean I3 run on the exact candidate, Claude’s independent review, Matthew’s playtest and explicit approval are still required. Keep the six development sessions paused.

[Candidate at 17cc7ebff3da](https://github.com/mplepera-ai/EOD/tree/17cc7ebff3da7a36b0c3be278fc1bc1d2fb16060) · [Read-only reference checker](EOD-check-pins.py) · [Reproduction](reproduce.md) · [Selected results](verification.txt) · [Previous audit](../audit-2026-12-30-iv-g5a/EOD-merge-review.md)

## Review pins · 31 December 2026

| Reference | Commit or tree |
|---|---|
| `main` unchanged | `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3` |
| `develop` base unchanged | `7156d5c8ac0216bc169156a94a5b321b247c61db` |
| Planning unchanged | `1527d5742a5d2b94761619826c233612c98bac5c` |
| Prior audit unchanged | `461f592050804447f663355b6a37eaa788d889d8` |
| `integration/1b-parallel-consolidation-p1` | `17cc7ebff3da7a36b0c3be278fc1bc1d2fb16060` |
| Previous combined game | `30280eb2e8e5a1b90e79a47b48f539a3fba61aa7` |
| Candidate game | `ad707e8e5f97c2621aeb526efb5f31f46ff09e05` |
| Previous combined repository | `955ffecf65e90bfac3361eb253880168be1ffb25` |
| Candidate repository | `913bdb1f46094b12cb475998aa0dbe18a6d7aded` |

| Track and evidence | Original | P1 source | Published head | Fixed |
|---|---|---|---|---:|
| [Foundation 1E.2a](https://github.com/mplepera-ai/EOD/tree/340fc72723a1998ed83f7101782ff086976d102b/notes/1e-2a) | [340fc72723a1](https://github.com/mplepera-ai/EOD/commit/340fc72723a1998ed83f7101782ff086976d102b) | Unchanged | [340fc72723a1](https://github.com/mplepera-ai/EOD/commit/340fc72723a1998ed83f7101782ff086976d102b) | 0 |
| [Graphics G5a](https://github.com/mplepera-ai/EOD/tree/90c515011fea1503a53c7693b05ef0111ef53eb1/notes/parallel/graphics/P1) | [b1e9c5fb647a](https://github.com/mplepera-ai/EOD/commit/b1e9c5fb647ae9b36b3e533a51a72889b45c1a01) | [d9e0ebe84339](https://github.com/mplepera-ai/EOD/commit/d9e0ebe84339fb21f51d79ec25e14f1854536dfe) | [90c515011fea](https://github.com/mplepera-ai/EOD/commit/90c515011fea1503a53c7693b05ef0111ef53eb1) | 2 |
| [Living Village V5a](https://github.com/mplepera-ai/EOD/tree/4c9de831d83469695514447629cf122ad11e29b5/notes/parallel/villagers/P1) | [6aac170f87b7](https://github.com/mplepera-ai/EOD/commit/6aac170f87b72d141ebd61ed99a39e4f45848502) | [89278aa549df](https://github.com/mplepera-ai/EOD/commit/89278aa549dfec27b8ba89a89d0ba88dd37f68a5) | [4c9de831d834](https://github.com/mplepera-ai/EOD/commit/4c9de831d83469695514447629cf122ad11e29b5) | 109 |
| [Construction B5a](https://github.com/mplepera-ai/EOD/tree/1a0142e0b76cc1a98d83f210ba73bce51a2b350f/notes/parallel/building/P1) | [adecbcff1a30](https://github.com/mplepera-ai/EOD/commit/adecbcff1a30cb2ae6173cb767bed275b6385053) | [bfc2e9d04dec](https://github.com/mplepera-ai/EOD/commit/bfc2e9d04decb4da3e66e51a9b603bfcedd473b8) | [1a0142e0b76c](https://github.com/mplepera-ai/EOD/commit/1a0142e0b76cc1a98d83f210ba73bce51a2b350f) | 3 |
| [Economy R5 design](https://github.com/mplepera-ai/EOD/tree/d42823504fb9f0737d4942b4e7d57dc3818b40cd/notes/parallel/belief/R5) | [d42823504fb9](https://github.com/mplepera-ai/EOD/commit/d42823504fb9f0737d4942b4e7d57dc3818b40cd) | Unchanged | [d42823504fb9](https://github.com/mplepera-ai/EOD/commit/d42823504fb9f0737d4942b4e7d57dc3818b40cd) | 0 |
| [Divine Powers M3](https://github.com/mplepera-ai/EOD/tree/35e61a1020ec716546d989ac956531ed4ab04d9b/notes/parallel/miracles/P1) | [e1e153f24907](https://github.com/mplepera-ai/EOD/commit/e1e153f2490752aff02026a1befeeaa60ff80b59) | [e7cf20db95c5](https://github.com/mplepera-ai/EOD/commit/e7cf20db95c552d785e83121683d4843fcc7a989) | [35e61a1020ec](https://github.com/mplepera-ai/EOD/commit/35e61a1020ec716546d989ac956531ed4ab04d9b) | 2 |

| Branch | Original tip | Published tip |
|---|---|---|
| `fix/1e2a-villager-explanations` | `340fc72723a1998ed83f7101782ff086976d102b` | `340fc72723a1998ed83f7101782ff086976d102b` |
| `prototype/visual-upgrade` | `b1e9c5fb647ae9b36b3e533a51a72889b45c1a01` | `90c515011fea1503a53c7693b05ef0111ef53eb1` |
| `prototype/living-village-ai` | `6aac170f87b72d141ebd61ed99a39e4f45848502` | `4c9de831d83469695514447629cf122ad11e29b5` |
| `prototype/resources-construction` | `adecbcff1a30cb2ae6173cb767bed275b6385053` | `1a0142e0b76cc1a98d83f210ba73bce51a2b350f` |
| `design/divine-economy` | `d42823504fb9f0737d4942b4e7d57dc3818b40cd` | `d42823504fb9f0737d4942b4e7d57dc3818b40cd` |
| `prototype/divine-powers` | `e1e153f2490752aff02026a1befeeaa60ff80b59` | `35e61a1020ec716546d989ac956531ed4ab04d9b` |

| Track | Original game | Published game |
|---|---|---|
| Foundation 1E.2a | `fd10bb8486f052cfbd3868e63f1f4c4b68dea23f` | Unchanged |
| Graphics G5a | `2bdcc71a94c0833950ee19162123c64d1aa068ba` | `3c03c6925042874fb73eb3c1f64282bf93b318e9` |
| Living Village V5a | `0fcd8b6d21414ca137561323063c0f2b67d8f52f` | `7605adf8ace027cdcc62612d6aedd3543675c489` |
| Construction B5a | `229c8b3d2526bfe704450617fa1a278fdd9d18b2` | `5aaee06cf1aa3b20a40242cd257c9aed3b04583e` |
| Economy R5 design | `ece162075f7c2b0af82dd29674770b2ef3a06f54` | Unchanged |
| Divine Powers M3 | `54226ac28d74bec5c977d65a7b571aa241058633` | `2a7850761aef5d79dee37c95702d0090a432d01c` |

The four P1 heads each contain a source commit and one notes-only child with a handoff, full statement inventory and verification record. Each child has the same game tree as its source. The earlier track handoffs describe their original pins. The [agreement](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/contracts.md), [first-home contract](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/first-home-contract.md) and [integration requirements](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/integration.md) remain in effect. Claude’s separate final evidence ZIP was unavailable. The shared audit, repository artifacts and new runs supplied the comparisons.

## What changed

The [six ordered merges](merges.csv) preserve both parents. Each full raw delta matched its incoming track against develop. No conflicts, dropped files or extra gameplay changes. The script counts were **159, 202, 233, 267, 267, 279**. R5 added only design notes and analysis. The Foundation Village Book is the sole production game change relative to develop. It was already in the previous candidate.

The [complete 35-path difference](delta.csv) comprises 18 edited prototype scripts (+299/−119 lines) and 17 additions under notes. Those additions are four graphics, three villager, four building, four miracle and two integration files. The final two are [preflight.py](https://github.com/mplepera-ai/EOD/blob/17cc7ebff3da7a36b0c3be278fc1bc1d2fb16060/notes/parallel/integration/P1/preflight.py) and its [handoff instructions](https://github.com/mplepera-ai/EOD/blob/17cc7ebff3da7a36b0c3be278fc1bc1d2fb16060/notes/parallel/integration/P1/README.md). The candidate’s final commit changed only these two files. All changed scripts retained their assertion counts. Every P1 delta and the full previous-candidate comparison passed `git diff --check`. The wider comparison to develop reports only the three existing Markdown hard breaks at lines 5, 8 and 11 of the read-only R2 README. They are unchanged.

The original handoffs failed the unchanged gate in precisely the expected 2, 12, 2 and 2 files. The original combined tree was reproduced and rejected even when the new wrapper ran under optimized Python. The gate remains blob `99611049cfd1a7aef388318a711a735a81691be2`. All five copies of first-home.json have SHA-256 `f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff`. The project configuration, export settings, simulation authority, schemas, balance, archived evidence and goldens were preserved.

In Living Village, six invitation sites can change protected-pair counts and twelve observations can update receipts or custody. Replay advances its own crew. Awakening, time advancement and casts remain at the original control point and retain their short circuits. The fixture decoder and interruption writes reuse values. Renderer, construction and miracle checks are read-only. Debug guards keep expensive diagnostics out of release. No new gameplay or milestone work was undertaken.

## Verification

All fresh Godot checks used the official assertion-enabled **4.7.2.stable.official.ed1daf0bf** on Linux. Engine SHA-256 `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`. Headless logic, Forward Mobile with Vulkan 1.4.305 on Mesa llvmpipe, separate profiles and authenticated Xvfb displays. The X11 driver used loopback because Unix display sockets were unavailable. Functional runs could overlap. The standalone graphics traversal ran alone. The combined traversal ran during headless work. No physical-device performance judgment.

- **All four corrected sources** passed parsing, the unchanged gate, dependency launches, production startup comparisons, the 1,367 focused checks, 5,179/5,179 under the historical gameplay configuration, D1 and the five historical restart families. The separate benchmark consistently returned 5,178/5,179 with only the documented P1A3 launcher mismatch. All 2,109 entries in 24 delivery manifests matched at their original revisions.
- **Foundation** passed its fresh supplemental probes at its own pin, including 109 defensive checks and 16 challenge pairs. Both decision logs matched the archived quiet and Rain transcripts, 5,464 and 5,510 rows respectively. That supplemental comparison used the Foundation reference suite. The combined supplemental rerun remains open.
- **Combined** passed `ASSERTIONS_OK 279 scripts`, 18 changed-file parses, both startup comparisons and all 27 first-party scene launches. The separate 838-entry Foundation manifest passed on the candidate. GitHub readback confirmed every P1 blob against its track, the unchanged project and scanner, and all fixtures. The checker’s missing-branch negative control worked before publication. After the host loss the live pins were checked through GitHub. A successful live execution of the published Python checker still needs recording.
- **Graphics** passed 140,796 checks. All 30 native clicks across 640×360, 1280×720 and 2400×1080 at 75% and 100% showed four nearby and produced 38 → 36 → 39 → 37 → 38. All 39 draft hashes and 2,400 traversal counters matched. The original archive contains 30 footer and two full-frame captures. The driver also produced four additional full frames. The first standalone render showed variability on scene entry. A fresh full rerender matched the archive. The combined capture matched that repeat on all 816 PNGs and matched the archived movie, 93 views and three plates.
- **Living Village** passed V1–V5a with 40 choices, 30,003 sensitivity inputs, custody, priority, arrival and expiry checks. V4 covered 144,000 person-ticks. Both V5 directions covered 576,000 person-ticks each, including the negative cases. All 46 files matched, including gzip bytes and independently decompressed contents. The balance check covered 57,632 boundaries and 7,200 frames. The older inspector deliberately raised an assertion despite process exit 0.
- **Construction** passed 271 feedback checks, 230 receipts across 11 cases, 241 restores and 7,443 continuation ticks. All 253 output files matched. Both input sizes, native mouse and touch, cancellation, withdrawal, 130 log identities, 32 viewport captures and all 546 combined film frames passed. An isolated repeat reproduced the one differing opening frame in the first track render.
- **Economy** passed R1–R5 design calculations, including the pinned home. No runtime integration.
- **Divine Powers** passed the original M1–M3 PowerShell scripts on PowerShell 7.7.1, including rendered controls. The launcher maps APPDATA to isolated XDG paths and uses dummy audio. Both M2 tapes matched over 235 restore boundaries and 4,501 continuation ticks. M3 reproduced routes, weather, fuel, reserve, exposure, 204 independently checked boundaries and 79 samples.

### Diagnosed comparisons and warnings

The standalone B5a suite passed unmodified expectations on its track. On the combined tree its old B4 Village Book transcript stopped at byte 569 on line 15. The [continuation](finish-building.sh) ran the same 113-line probe on Foundation and the old combined candidate. Both matched the new candidate byte for byte. The only changes against B4 were five removals of an unsupported adjective and 24 removals of an unsupported hunger explanation from 1E.2a. The continuation then ran every remaining B5a command. None of the original files was edited.

The shed claimed three logs at tick 5 with one still in transit. The sixth arrived at 6. The ledger records commissioning at **22** and the final storage delivery at **39**, correcting the previous audit’s description of that tick. The home stayed pending. Withdrawal remains permanent for that proposal. Another proposal requires new evidence, fresh consent and a new identity. Rain stays at 180 ticks. The three-contributor cap remains a proposal.

Logs were scanned for warnings and errors independently of exit codes. The B5a MovieWriter emitted its existing 48 kHz / 14 Hz sound warning on both pins. The movie is silent. The combined render also emitted free-space advisories. Every planned frame was written, decoded and compared. The old inspector, old B5 feedback and old B5 touch failures are negative controls. No new GDScript warning or parse failure was found in the completed checks.

## I3 status and seven judgments

The original `notes/1e-2/run.sh` began on this exact combined commit with empty output. All 112 comparisons passed across 14 marks, two routes, two views and two speeds. The review covered adjacent saves, the 12/24/96 pairs, 439,531 layout checks over 2,481 pages, 9,153 navigation checks and the rendered tours. The fresh 1× desktop trial completed 1,800 ticks over 4,810 draws. Fast finished at 108. The live verifier accepted both endpoints. Sixteen desktop frame gaps lasted at least one second on this software renderer. Hardware responsiveness remains unqualified.

The inherited parent completed its own 1,800-tick run, D1, restarts and `PORT_VERIFIED`. The inherited candidate pass had started when contact was lost. The environment subsequently reported offline. Only selected results observed before disconnection are recorded here. The full fresh log and screenshot directories were inaccessible. Do not count the interrupted run or the earlier independent audit as acceptance.

| Judgment | Result |
|---|---|
| Logic | Focused and route checks passed. Combined final oracle pending. |
| Compatibility | Histories matched individually. Candidate-side inherited D1/V1 completion, full 26-pair Village Life proof and package checks pending. |
| Endurance | Desktop and Fast endpoints passed. Remaining live runs and complete save verification pending. |
| Meaning | Foundation histories matched. Fresh combined explanation audit pending. |
| Experience | Native and rendered controls passed. Matthew’s playtest is open. |
| Scope | Exact P1 delta accounted for. The six tracks remain separate in play. |
| Explainability | Foundation defensive cases passed. Combined challenge and final negative controls pending. |

## Next decision

**Claude** should start from a clean full clone on a persistent host. Follow [the reproduction steps](reproduce.md) and the [Foundation independent assignment](https://github.com/mplepera-ai/EOD/blob/17cc7ebff3da7a36b0c3be278fc1bc1d2fb16060/notes/1e-2a/Claude_Audit.md). Check the complete ordered merge, all release effects, a fresh I3 run from the beginning, negative controls and supplemental probes. Report any first divergent tick, minimal reproduction, expected and observed evidence, uncovered cases and seven judgments. Keep the integration PR and the three existing PRs in draft.

**Matthew** should use [the isolated desktop play sheet](https://github.com/mplepera-ai/EOD/blob/17cc7ebff3da7a36b0c3be278fc1bc1d2fb16060/notes/1e-2a/PLAY.md) and open Village Life with F6. F5 starts the separate benchmark. First try a quiet run without hints. Check Alder at the start, Juniper’s first opening and Sage’s missing offer at 24 seconds, Back and larger text. In the separate prototypes, try the five taps on four villagers, Walking versus Original at 12 seconds, the late log, withdrawal and weather. Record the build, display, text size, actions and any confusing result. Physical-device testing remains deferred. No merge or release is authorized.
