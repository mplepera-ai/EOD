# B5 · A temple beside Stone clearing

[Watch the 39-second comparison](stone-clearing.mp4) · [Launch and reproduce](reproduce.md) · [Handoff](../HANDOFF.md) · [Source pins](pins.txt) · [Checksums](checksums.sha256)

Six neighbors back a place to sing. Briar wants to meet outdoors. A decision to build still needs a safe plot, available timber and someone willing to do the work. The three playbacks start with the same cairn and the same twelve loose logs.

| Film start | What to watch | Result |
| --- | --- | --- |
| 0 s · [Skeptical](skeptical.png) | Rain is in the record. No one asks for a hall. | [Receipt 1](skeptical.jsonl) leaves all twelve logs in the store. No proposal or claim. |
| 3.5 s · [Home first](home.png) | [Food is short](food.png). A separate supply report clears that hold. A family still needs shelter. | [Receipt 35](home.jsonl) opens one home. Six logs and four work units remain. The hall needs another six logs and four work units. |
| 17.5 s · [Temple](open.png) | Alder volunteers. Follow six pairs of logs past the stones. The roof is still closed after fastening. | [Receipt 81](hall.jsonl) records inspection of both exits. Six places open. The hall starts empty. |

![The completed temple, old cairn, open path and receipt 81](open.png)

## Play the comparison

Use a fresh checkout and disposable profile with Godot `4.7.2.stable.official.ed1daf0bf`. Run from the repository root.

```bash
profile="$(mktemp -d)"
XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache" \
godot --path game --rendering-method mobile res://prototypes/eod_build/worksite.tscn -- --b5
```

Select **Temple**, **Skeptical** or **Home first** with the buttons or keys 1–3. Use **More +** or M for the other eight cases. Press Space to pause, R to replay and I or **Inspect** to hold the scene and see each log. The **Cairn** label opens the same record. Escape closes the overlay. The controls review scripted choices. Construction runs without player work orders.

![Cairn history, public support, timber custody and the open aisle in cutaway](history.png)

## Follow the cost

[Opening evidence](hall.jsonl) records `store-01` through `store-12`. At receipt 3 Alder accepts the shift. Receipt 4 reserves the site. Receipt 5 claims the timber while all twelve pieces are physically in the store. Receipt 6 takes the first pair. [Both logs are still carried at receipt 9](carry.png). Alder can carry two at a time, must reach the work stand to unload, and can stage at most four on site. Each of the first six work receipts removes two delivered logs from the site. The final two spend labor alone.

| Store IDs | Pickup | Delivery | Work receipt | Visible stage |
| --- | --- | --- | --- | --- |
| 01, 02 | 6 | 13 | 14 | Sills |
| 03, 04 | 19 | 26 | 27 | Posts |
| 05, 06 | 32 | 39 | 40 | [Frame](frame.png) |
| 07, 08 | 45 | 52 | 53 | Ties |
| 09, 10 | 58 | 65 | 66 | Rafters |
| 11, 12 | 71 | 78 | 79 | Roof boards |
| — | — | — | 80 | Secured, zero places |
| — | — | — | 81 | Both exits checked, six places |

The [second ledger](materials.csv) follows 130 case-specific log identities across all eleven histories. Cases are separate alternatives. The [audit](audit.py) reconstructs custody and labor from receipts, checks before and after counts, and traces the cairn back to the archived Village Life record. See the [positive run](audit.txt) and [five deliberately damaged histories](reject.txt). All 230 receipts have a unique ID within their case and link to their predecessor.

## Where construction stops

Direct launches use `--b5-` followed by the case name, for example `--b5-inspection`. The main comparison uses `--b5`, `--b5-skeptical` and `--b5-home`. Each endpoint returns an empty next order.

| Case and history | Receipt | Observable stopping condition |
| --- | --- | --- |
| [quiet](quiet.jsonl) | 1 | No Rain marker and no request. The same stones remain. |
| [divided](divided.jsonl) | 1 | Six supporters and four objections fall short of two supporters per objection. No footprint. |
| [shortage](shortage.jsonl) | 2 | Only ten loose logs. Two are missing. No claim. |
| [declined](declined.jsonl) | 3 | Alder declines. Public backing supplies no labor. |
| [blocked](blocked.jsonl) | 2 | The east exit is obstructed. No reservation. |
| [interrupted](interrupted.jsonl) | 8 | [Route closed](interrupted.png). Two stay with the carrier and ten uncollected claims are released. A separate test supplies reopening and renewed consent and finishes both live and restored runs. |
| [withdrawn](withdrawn.jsonl) | 15 | [Elio withdraws](withdrawn.png). Five backers remain. Two logs stay installed in the sills, one work unit was spent, ten are free. No reason is invented. |
| [inspection](inspection.jsonl) | 81 | [The inspection shift is declined](inspection.png). All twelve logs are installed and seven work units were spent. No capacity is granted. |

## Evidence and boundaries

- **History.** The [Village Life archive](https://github.com/mplepera-ai/EOD/blob/70506c83c8c6b0232002a381bc871cddda9b4ad5/notes/1e-2/audit-evidence/village/logs/village-rain.log.gz) fixes site 65, agreement 491, arrival 504 and event 511 at tick 56. Alder, Fern and Iris built the three-stone cairn, object 104 at (−3400, −600) cm. The [R3 discussion](https://github.com/mplepera-ai/EOD/blob/d42823504fb9f0737d4942b4e7d57dc3818b40cd/notes/parallel/belief/R3/B-G.md) at 384 supplies no existing shelter or timber. Rain 191 alone never qualifies a proposal.
- **Scripted inputs.** The [R4 paper example](https://github.com/mplepera-ai/EOD/blob/d42823504fb9f0737d4942b4e7d57dc3818b40cd/notes/parallel/belief/R4/B-G-V.md) supplies public visits 91001–91006, statements, quote 91000 revision 1 and the 12 timber / 8 work budget. The [fixture](https://github.com/mplepera-ai/EOD/blob/70506c83c8c6b0232002a381bc871cddda9b4ad5/game/prototypes/eod_build/temple_fixture.gd) evaluates two gatherings with three distinct participants each, 192 ticks apart, inside a 720-tick window. Returning visitors Fern and Iris ask. Each person's latest declaration counts once. Six backers and at least two per objection are required. Public time ends at 840, or 864 on withdrawal. Construction uses a separate local receipt clock. Claims, work and stock never come from religious events.
- **Placement.** The [study plot](https://github.com/mplepera-ai/EOD/blob/70506c83c8c6b0232002a381bc871cddda9b4ad5/game/prototypes/eod_build/temple_site.gd) centers on (−3400, 160) cm. The original cairn and its 400 cm exclusion remain. A 160 cm through aisle, two exits and six places stay clear of posts and the local carrier route. [Checks](test-temple.txt) cover 268 parcel conflicts and 168 mesh parts over nine levels. The connection to village navigation remains untested.
- **Work.** [Local eligibility and consent](https://github.com/mplepera-ai/EOD/blob/70506c83c8c6b0232002a381bc871cddda9b4ad5/game/prototypes/eod_build/temple_run.gd) precede the [shared B4 transactions](https://github.com/mplepera-ai/EOD/blob/70506c83c8c6b0232002a381bc871cddda9b4ad5/game/prototypes/eod_build/building_run.gd). [Alder's decisions](https://github.com/mplepera-ai/EOD/blob/70506c83c8c6b0232002a381bc871cddda9b4ad5/game/prototypes/eod_build/temple_workers.gd) and the food report are scripted. Home 91050 uses the first-home six-log, four-work recipe on a separate plot. The store starts with accounted loose timber, with no harvesting or transfer from the B2 fixture. No private belief, devotion grant, power cost, staffing, service or maintenance simulation is introduced.
- **Restart.** Use the [writer and reader](https://github.com/mplepera-ai/EOD/blob/70506c83c8c6b0232002a381bc871cddda9b4ad5/game/prototypes/eod_build/temple_probe.gd) on the pinned engine and the same fixture, seed 104. Keep the source digest, format `eod.b5.detached.v1`, public record, resource identities and locations, land and jobs, decisions, pending holds, work, revision, commands and ordered receipt ledger. Verify the supplied fingerprint and command replay before replacement. A wrong case or damaged packet must leave the live state unchanged. The [fingerprint report](restart.json) includes tick zero and every committed boundary. [Write](write.txt) fresh disposable packets and [read](read.txt) in a new process. Continue from the last receipt, including any carried load. There is no production save or migration.

[Development findings and inspection drivers](review.md) · [Regression transcript](regression.txt) · [Launch checks](startup.txt) · [Capture details](capture.txt) · [B5 code](https://github.com/mplepera-ai/EOD/commit/70506c83c8c6b0232002a381bc871cddda9b4ad5)
