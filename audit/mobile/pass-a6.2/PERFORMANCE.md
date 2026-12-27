# Pass A6.2 timing evidence

**A6.2 has a measurable validation cost.** Compared with the previous PR correction, the final VM run had a slightly lower overall mean and p99 but a higher maximum. Median isolated validation was slower at all three boundaries. Every A6.2 first decision exceeded 10 ms. The mixed stress workload also exceeded 10 ms in 10 of 36 advances. Prioritize those cases during review. The VM cannot establish mobile acceptance.

## Fresh processes

Milliseconds, pooled over 12 processes per version. Ordinary, threshold, first decision and mixed columns are means. Mixed values come from a separate trajectory and do not contribute to the first six columns.

| Version | Mean | Median | p95 | p99 | Max | >10 ms | Ordinary | Threshold | First decision | Mixed |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| A6.1 | 0.290 | 0.046 | 1.442 | 3.734 | 77.363 | 14 | 1.780 | 3.206 | 12.955 | 9.139 |
| PR #2 before A6.2 | 0.261 | 0.046 | 1.475 | 3.244 | 24.859 | 10 | 1.682 | 3.281 | 13.822 | 10.145 |
| A6.2 | 0.256 | 0.046 | 1.388 | 3.019 | 29.102 | 12 | 1.531 | 3.249 | 16.957 | 9.723 |

| Version | 144 mean | 192 mean | 276 mean | Mixed p95 | Mixed max | Static at 288 MiB | Mean peak RSS MiB |
|---|---:|---:|---:|---:|---:|---:|---:|
| A6.1 | 3.400 | 3.155 | 3.062 | 16.302 | 21.559 | 26.853 | 76.567 |
| Prior PR | 3.280 | 3.309 | 3.253 | 19.373 | 20.029 | 26.853 | 76.609 |
| A6.2 | 3.400 | 3.192 | 3.156 | 16.448 | 22.023 | 26.872 | 76.740 |

The [previous comparison](../results/statistics.txt) measured a threshold mean increase from 2.923 to 4.092 ms and p99 from 2.733 to 3.062. This run reproduced only a small threshold mean increase for that pair and reversed the p99 ordering. The isolated comparisons below vary in direction for those two versions. Scheduling variability and rare large samples limit attribution. A6.2's worst natural tick was 12. Its threshold maximum was 7.012 ms, up from 5.566. The all-tick p99 can hide recurring first decisions and mixed workloads.

Godot reported 1,518 objects at all three sampling points. Static memory grew by about 0.82 MiB from start to 288 on all versions. The A6.2 increase over the prior PR was about 20 KiB at 288. Process peak includes initialization and both trajectories. Per-process minor faults and involuntary switches are in the [raw output](results/fresh.jsonl). These counters cannot identify transient allocations or garbage collection pauses.

## Same-process medians in ms

| Version | Threshold 144 | 192 | 276 | Mixed 144 | 192 | 276 |
|---|---:|---:|---:|---:|---:|---:|
| A6.1 | 1.050 | 1.094 | 1.153 | 3.253 | 3.363 | 3.328 |
| Prior PR | 1.012 | 1.178 | 1.155 | 3.261 | 3.271 | 3.168 |
| A6.2 | 1.238 | 1.334 | 1.377 | 3.433 | 3.437 | 3.378 |

Compared with the prior PR, A6.2 took longer by block median in 10, 10 and 8 of 12 threshold blocks and in 9, 10 and 9 mixed blocks respectively. The new checks include nested immutability and ordered mixed-event proof. The timings do not isolate the cost of each check.

## Optimization decision

The [first implementation](results/first-pass/statistics.csv) at 8939e9e repeated the generic draft and schema walk before the fixed threshold proof. Mixed fresh-process mean rose from 8.206 to 9.742 ms. In a separate [matched trial](results/optimization.txt), replacing the duplicate work with one fixed-shape proof cut median mixed validation from 4.398 to 3.150 ms at 144, 4.415 to 3.082 at 192 and 4.232 to 3.084 at 276. The optimized block median was lower at all 36 mixed comparisons. Threshold-only code did not change during this trial. Five frozen malformed event cases protect the shared proof. The final comparison above reran all three versions. Use within-trial comparisons because baseline speed varied between trials. See [trial label mapping](REPRODUCE.md#matched-optimization-trial).

## Method and data

* [Inputs](results/inputs.txt) and [host](results/environment.txt) identify A61, fix and A62. Godot 4.7.2 headless ran on logical CPU 2 of a KVM Xeon Platinum 8573C guest, Linux x86-64, five visible CPUs, quota four, 16 GiB. All six version orders ran twice, sequentially, over 12 blocks.
* [Measurement code](scripts/measure.gd) uses the 40-villager starting island with seed 910003. Each process times 288 one-tick advances. Per version this gives 3,456 ticks, including 12 first decisions, 240 ordinary maintenance ticks and 36 thresholds. A second island receives food context for actors 6, 7 and 8 respectively just before 144, 192 and 276. Each timed mixed advance adds 41 events. Setup and snapshot hashing are outside the timers. Final digest pairs agree across all 36 processes.
* [Paired data](results/paired.txt) time validation alone on the same staged 12-tick transactions, with actor 6 for each mixed case. Each version gets 12 warmup calls per case, then 12 balanced blocks of 12 calls per case. This excludes staging and publication.
* [Complete statistics](results/statistics.csv) use arithmetic means, numeric medians and nearest-rank percentiles. All samples remain, including 678, 604 and 732 upper outliers respectively in the natural runs. The upper fence is Q3 + 1.5 × IQR within each group. In the pooled group the gap between routine ticks and cadence ticks makes this flag particularly sensitive. The absolute 10 ms counts and per-group distributions are more informative. [Reproduction steps](REPRODUCE.md) include the statistics script.
