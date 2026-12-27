# Pass A6.1 Performance Comparison

Seven interleaved A6/A6.1 pairs, Godot 4.7.2 headless on a 2-core Linux VM. These are development diagnostics only, not Pixel or acceptance evidence. Raw JSON is in `evidence/timing/`.

The Pass A6 156-tick smoke never reaches the changed code. The first threshold transaction for an actor already in the latest map is tick 192. So `performance/pass_a61_smoke.gd` also runs to tick 288 and times the validator directly at ticks 192 and 276, 400 calls each.

| Measure | A6 | A6.1 | Change |
|---|---:|---:|---:|
| 156-tick all-tick mean | 0.2429 ms | 0.2277 ms | -6.3% |
| 156-tick p99 | 2.5870 ms | 2.4720 ms | -4.4% |
| Ordinary cadence mean | 1.4843 ms | 1.3992 ms | -5.7% |
| Threshold tick 144 (unchanged code path) | 2.9870 ms | 2.6539 ms | -11.2% |
| First decision tick 12 (unchanged code path) | 11.3899 ms | 10.6734 ms | -6.3% |
| Threshold tick 192, median | 2.1250 ms | 2.1460 ms | +1.0% |
| Threshold tick 276, median (one sample per run) | 2.1490 ms | 2.4680 ms | +14.8% |
| Threshold validator at 192, median | 0.8540 ms | 0.8720 ms | +2.1% |
| Threshold validator at 276, median | 0.8696 ms | 0.8884 ms | +2.2% |

Isolated `_valid_latest_overlay()` at tick 276 (40 touched actors, 20,000 calls, `evidence/timing/overlay_bench.txt`): median 66.50 µs on A6 versus 69.03 µs on A6.1, about 2.5 µs more per threshold tick. That is roughly 0.1% of a ~2 ms threshold tick.

Run-to-run noise on this machine is about ±10%: unchanged code paths such as ticks 12 and 144 moved 6-11% between identical sources. No regression is distinguishable from that noise. Final snapshot digests at 156 and 288 ticks are identical for both variants.
