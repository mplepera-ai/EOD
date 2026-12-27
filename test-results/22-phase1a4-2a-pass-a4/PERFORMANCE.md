# Matched short smoke timing

Seven 156-tick diagnostic runs were recorded for the exact Pass A3 basis and seven for the Pass A4 candidate with the same harness. Stage diagnostics add overhead and these desktop figures are development evidence only.

| Path / stage | Pass A3 basis (ms) | Pass A4 candidate (ms) | Change |
|---|---:|---:|---:|
| Ordinary event-free cadence elapsed | 1.640623 | 1.585662 | -3.35% |
| Ordinary candidate construction | 0.255649 | 0.234468 | -8.29% |
| Ordinary maintenance | 0.667662 | 0.650455 | -2.58% |
| Ordinary validation/commit | 0.605610 | 0.629987 | +4.03% |
| Threshold tick 144 elapsed | 5.030429 | 2.893286 | -42.48% |
| Threshold candidate construction | 0.230286 | 0.222000 | -3.60% |
| Threshold maintenance | 1.811857 | 1.622143 | -10.47% |
| Threshold `tick_validation` | 2.842714 | 0.919000 | -67.67% |
| Threshold event staging | 0.734286 | 0.497571 | -32.24% |
| Threshold ledger `finish_tick()` | 0.002143 | 0.053429 | +0.051286 ms |
| Initial decision tick 12 elapsed | 9.522571 | 8.863143 | -6.92% |
| Overall 156-tick mean | 0.251150 | 0.229124 | -8.77% |

The chief-provided Pixel A3 diagnostic measured ordinary candidate copy/restore at about `5.193 ms`, far above its desktop measurement here. Pass A4 removes that full deep snapshot/restore operation rather than moving it. The physical-device effect remains unmeasured in this pass, as required. `evidence/SMOKE_SUMMARY.json` contains every stage mean and hashes of all raw runs; the raw basis and candidate JSON files are included beside it.
