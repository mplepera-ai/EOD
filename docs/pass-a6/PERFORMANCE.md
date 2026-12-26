# Pass A6 Performance Evidence

Godot 4.7.2 stable was run headless on Windows. A5 basis and A6 candidate runs were interleaved seven times. Each run covered 156 ticks, yielding 77 ordinary cadence observations and 7 threshold observations per variant. Raw JSON and complete stage summaries are under `evidence/timing/`.

| Cadence | A5 basis | A6 candidate | Change |
|---|---:|---:|---:|
| Ordinary recurring | 1.218909 ms | 1.025636 ms | -15.86% |
| Threshold-only tick 144 | 2.436143 ms | 2.049857 ms | -15.86% |
| First decision-heavy tick 12 | 8.317143 ms | 8.428000 ms | +1.33% |
| All-tick mean | 0.201169 ms | 0.187918 ms | -6.59% |
| Short-run p99 | 2.490000 ms | 2.122000 ms | -14.78% |

Ordinary stages:

| Stage | A5 basis | A6 candidate | Change |
|---|---:|---:|---:|
| Candidate construction | 0.147870 ms | 0.148403 ms | +0.36% |
| Latest clone/COW setup | 0.002545 ms | 0.000935 ms | -63.26% |
| HumanStore fork | 0.107377 ms | 0.111506 ms | +3.84% |
| Villager preparation | 0.102416 ms | 0.106468 ms | +3.96% |
| Maintenance | 0.578662 ms | 0.404662 ms | -30.07% |
| Context lookup + utility evaluation | 0.146324 ms | 0 ms | eliminated on idle fast path |
| Idle classification fast path | 0 ms | 0.023727 ms | new |
| Validation/commit | 0.492377 ms | 0.472571 ms | -4.02% |

Threshold stages:

| Stage | A5 basis | A6 candidate | Change |
|---|---:|---:|---:|
| Candidate construction | 0.151143 ms | 0.138571 ms | -8.32% |
| Maintenance | 1.325714 ms | 1.007714 ms | -23.99% |
| Need drift/threshold wrapper | 0.915857 ms | 0.782429 ms | -14.57% |
| Event construction (combined old construction stages) | 0.248857 ms | 0.146143 ms | -41.27% |
| Event/ledger staging | 0.258714 ms | 0.198286 ms | -23.36% |
| Validation/commit | 0.959286 ms | 0.903571 ms | -5.81% |

These are development diagnostics, not Phase 1A.4.2a acceptance or physical Pixel certification.
