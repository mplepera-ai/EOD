# B-SCRIPT-01 · Deliver the second load after a change of plan

[Tests](https://github.com/mplepera-ai/EOD/commit/f4b730263d62e100dc1d298f0262c30a7e55e337) · [Script correction](https://github.com/mplepera-ai/EOD/commit/b25a82bcaa8c89303bd5f9fcc4f017ee325c9e66) · [Reproduce](reproduce.md) · [Withdrawal sweep](B-CANCEL-01.md)

This control changes the scripted action at tick 11 to a legal move. It contributes **zero** cases to the 68 injected cancellations.

## First divergence

1. Run `cancel` through tick 11. The frame is installed and the script would cancel 501. Issue `move` for 501 instead. Receipt 12 accepts it.
2. Follow five policy commands. At tick 17 worker 202 is back at the cottage carrying `301-3` and `302-1`. The stage, empty site stock and position look like the moment after installation. A delivery to 502 must fail with `wrong_job`. Directly cancelling 501 must fail with `finish_carry`.
3. Ask the worker what to do. [B4](diverge-before.txt) and the [reservation fix alone](first-script.txt) repeatedly request cancellation. Each refusal leaves the same two pieces in hand and the fingerprint at `75f90363f3a97750edcdc1b39841b639bb194c2c7e6b3e723e858291510d7dfd`.
4. At that identical state [B4a](diverge-after.txt) requests delivery. Receipt 18 delivers both pieces to 501. Receipt 19 records work. The worker finishes the cottage at tick 28 with all six pieces installed, four work units, one shelter place and an empty next command. Live and restored runs agree with the original six-ready endpoint `fd2184cec9ac918edc317d5586c14cdb21cad1f83a26a62c8c8295f8bc90732d`.

## Change and controls

The [example trigger](https://github.com/mplepera-ai/EOD/blob/b25a82bcaa8c89303bd5f9fcc4f017ee325c9e66/game/prototypes/eod_build/building_workers.gd) now checks that the latest receipt records `install`. The partial example already required that condition. The cancel example still triggers immediately after the first installation. Returning with a load now follows the ordinary task decision. The transaction code and carry guard are unchanged.

| Revision | Worker order at 17 | Explicit cancel at 17 | Checks | Failures | Exit |
| --- | --- | --- | ---: | ---: | ---: |
| [B4 with tests](before-script.txt) | Cancel | `finish_carry` | 116 | 6 | 1 |
| [Reservation fix alone](first-script.txt) | Cancel | `finish_carry` | 116 | 6 | 1 |
| [Both corrections](after-script.txt) | Deliver | `finish_carry` | 234 | 0 | 0 |

The two failing logs match byte for byte. Each covers live and restored arrivals. The [archived cancel example](../B4/cancel.jsonl) still tears down the frame. All five undiverted histories and the restart JSON [match B4](regression.txt) byte for byte.
