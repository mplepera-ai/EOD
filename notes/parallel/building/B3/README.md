# B3 · The first occupied cottage

[Watch the continuous run](first-home.mp4) · [Launch and verification instructions](../HANDOFF.md) · [Tested source](https://github.com/mplepera-ai/EOD/tree/466ecf999197423dbd54e8a7111ee2ef491be6a9/game/prototypes/eod_build)

Household 101 needs one additional shelter place. The proposal reserves plot 501 after checking the footprint and finding a path to its entrance. The workers supply the site, step clear of the future walls and build the cottage. At tick 141, one final unit of work opens the door and resolves the shortage.

![The occupied cottage with the inspection card showing six installed IDs and one shelter place.](occupied.png)

## Watch the last nine seconds

The 50-second capture runs at twice normal speed. No player input occurs. The first 41 seconds follow the timber from trees 301 and 302. The remaining tree, 303, stays standing. The camera then moves closer as the delivery crew makes room for the builder.

| Time in film | Tick | Committed state | Timber at plot | Timber installed | Work spent | Shelter added |
| --- | ---: | --- | ---: | ---: | ---: | ---: |
| 0:00 | 0 | Footprint reserved | 0 | 0 | 0 | 0 |
| 0:41 | 133 | Fourth delivery | 6 | 0 | 0 | 0 |
| 0:42 | 137 | Crew in position | 6 | 0 | 0 | 0 |
| 0:43.5 | 138 | Frame | 4 | 2 | 1 | 0 |
| 0:45 | 139 | Walls | 2 | 4 | 2 | 0 |
| 0:46.5 | 140 | Roof | 0 | 6 | 3 | 0 |
| 0:48 | 141 | Occupied | 0 | 6 | 4 | 1 |

## Follow the material

[Six-log audit](materials.csv) · [Timber receipts](../B2/receipts.jsonl) · [Cottage receipts](construction.jsonl) · [Independent reconciliation](review.md)

The timber ledger records each original delivery. The cottage ledger references those receipts and reports how much of the delivered timber remains available. The two ledgers use separate receipt numbers. A delivery reference does not create a second copy of the log.

| Installation | Existing delivery receipts | Logs spent by builder 202 | Cottage receipt |
| --- | --- | --- | --- |
| Frame | 10 | 301-1, 301-2 | 11 |
| Walls | 26, 33 | 301-3, 302-1 | 12 |
| Roof | 33, 39 | 302-2, 302-3 | 13 |
| Entry check and occupancy | None | None | 14 |

For example, worker 201's first claim on 301-3 expired. Worker 202 collected it with a new claim, delivered it at tick 80 and installed it in the walls at tick 139. Its original delivery remains in the history. It is no longer spendable.

## When building stops

![Five logs reach the site. Four are installed in the frame and walls. The roof needs a second log.](five.png)

| Control | What remains true |
| --- | --- |
| [No timber](no-timber.png) | Only the pegs are visible. The trees stay standing. No work or shelter is credited. |
| Five delivered | One log remains on site and one at stump 302. The roof waits for the sixth delivery. |
| Paused labor | Two logs are installed in the frame. Four remain available. Resuming does not spend either timber or labor. |
| [Blocked entrance](blocked.png) | The roof is finished. The door stays closed, the windows stay dark and the household still needs shelter. Once the entrance clears, one work unit completes occupancy. |
| No shortfall | No proposal, reservation, harvest or work starts. |
| No eligible plot | Occupied, reserved or service cells, a blocked doorway or a disconnected route stop the proposal before harvesting. |
| Second proposal | The existing need cannot reserve a second footprint or grant a second place. |

## Reload and inspect

[Move-in checkpoints](move-in.json) · [Fresh-process comparison](reload.txt) · [Every construction step](boundaries.md) · [Focused tests](test-cottage.txt) · [Viewport controls](inspection.txt)

The writer captures both the finished roof and the occupied cottage. A separate process completes the saved roof, then independently restores the occupied result. Each path must match the uninterrupted run. Both paths repeat 32 card reads and completion retries. The household has one place and zero remaining shortage throughout those retries.

Use **I** or select **Inspect** to see the remaining stock, installed IDs, outstanding deliveries, work and cause of delay. **Space** pauses playback and **R** starts the selected example again. The inspection card is read-only.
