# Performance Evidence

Environment: Godot 4.7.2 stable, Windows headless. Each variant was run seven times for 156 ticks. The summary uses 77 ordinary cadence observations and 7 threshold cadence observations per variant. Raw JSON is in `evidence/timing/`.

| Cadence kind | Basis serial mean | Candidate serial mean | Change |
|---|---:|---:|---:|
| Ordinary | 1.577987 ms | 1.399468 ms | -11.31% |
| Threshold (tick 144) | 2.845000 ms | 2.574000 ms | -9.53% |
| First decision-heavy (information only) | 9.295143 ms | 9.469000 ms | +1.87% |

Ordinary substages:

| Stage | Basis | Candidate | Change |
|---|---:|---:|---:|
| Candidate copy/restore | 0.273831 ms | 0.193532 ms | -29.33% |
| Maintenance iteration | 0.660571 ms | 0.644169 ms | -2.48% |
| Need drift/threshold | 0.261325 ms | 0.243429 ms | -6.85% |
| Tick validation | 0.633532 ms | 0.550909 ms | -13.04% |
| Validation/commit | 0.643584 ms | 0.561766 ms | -12.71% |

Threshold substages:

| Stage | Basis | Candidate | Change |
|---|---:|---:|---:|
| Candidate copy/restore | 0.243000 ms | 0.170286 ms | -29.92% |
| Maintenance iteration | 1.569429 ms | 1.340143 ms | -14.61% |
| Need drift/threshold | 1.135571 ms | 0.914714 ms | -19.45% |
| Event/ledger staging | 0.480429 ms | 0.277000 ms | -42.34% |
| Tick validation | 0.944857 ms | 0.996286 ms | +5.44% |
| Validation/commit | 1.032571 ms | 1.063571 ms | +3.00% |

The aggregate threshold path improved because candidate creation and maintenance/staging reductions exceeded the small validator increase. These are short desktop development measurements, not acceptance or Pixel certification.
