# Echoes of Divinity — Claude Phase 1A.4 Pixel 11 Device-Gate Audit

Perform an independent adversarial audit of the physical Pixel 11 device evidence and the chief diagnosis.

## Current governance state

- Phase 1A.4.1 is accepted at source identity `85797512ffd7219bbfdb0e5f8c8567a102c3a542`.
- Phase 1A.4 itself remains open pending physical device certification.
- Phase 1B remains locked.
- Frozen performance targets include:
  - 60 FPS primary target;
  - sustained >=30 FPS physical-device floor;
  - authoritative simulation tick mean <=5 ms, p99 <=10 ms at ~40 villagers;
  - interaction response <100 ms;
  - initial load <=5 s.
- The Pixel 11 is newer/faster than the frozen Galaxy A35-class Android reference. A Pixel-only pass cannot by itself substitute for the eventual lower-class reference test.

## Required independent work

1. Recompute A/B/C/D frame statistics from the raw CSVs. Do not rely on JSON aggregates.
2. Recompute C tick mean/p95/p99/max from raw `C-ticks.csv`.
3. Determine all indices where C tick time exceeds 10 ms.
4. Verify whether every >10-ms sample is exactly divisible by `Config.CADENCE = 12`.
5. Independently inspect:
   - `source/simulation/humans/human_config.gd`;
   - `source/app/bootstrap/world_session.gd`;
   - `source/simulation/humans/human_maintenance.gd`;
   - utility/context/ledger code as needed.
6. Determine whether the mobile p99 failure is:
   - a real deterministic cadence-boundary burst;
   - random/thermal/OS noise;
   - benchmark instrumentation error;
   - or a target-definition misunderstanding.
7. Recompute D input-to-post-draw proxy statistics and assess the <100-ms target correctly without overclaiming physical touch-to-photon latency.
8. Inspect telemetry 0/120/300/480/600:
   - overall Android thermal status;
   - battery / virtual skin / SoC / GPU temperature trends;
   - USB-power condition;
   - app PSS/RSS trend.
9. Inspect screenshots for gross rendering/UI failures, while recognizing these are representative performance-spike visuals rather than final art.
10. Verify mobile C initial/final snapshot digests against the supplied accepted source/evidence where possible; assess `control_without_spike_snapshot_equal`.
11. Confirm whether renderer evidence on Pixel is strong enough to regard the renderer path itself as passing on this device.
12. Decide whether it is useful to proceed immediately to an A35-class reference device, or whether cadence-boundary p99 should be corrected first.
13. If correction is required, define the narrowest safe Phase 1A.4.2 boundary.

## Architecture constraints for any proposed correction

Do not solve this by:
- changing `Config.CADENCE`;
- relaxing the <=10-ms p99 budget;
- reducing villagers;
- weakening validation;
- changing utility formulas or decision semantics;
- changing RNG stream or draw order;
- changing event order/IDs;
- changing deterministic snapshot outcomes;
- dropping/defering authoritative effects beyond their existing semantic tick merely to spread CPU work;
- pruning history.

If you propose amortization/precomputation, prove it cannot observe stale world/context state or move authoritative side effects to another tick. Prefer pure algorithm/data-path optimization if equivalent semantics cannot be guaranteed.

## Questions

### QA-01 — Is the p99 failure real?
Does Profile C genuinely fail the frozen mobile tick p99 target?

### QA-02 — Why exactly every 12 ticks?
Trace the code path and identify the dominant workload responsible for the burst.

### QA-03 — Thermal?
Does the 10-minute telemetry show thermal escalation that could plausibly explain the tick spikes, or are the spikes cadence-locked independently of thermal state?

### QA-04 — Renderer?
Does the Mobile renderer itself pass on the Pixel 11 for this representative spike, distinct from the simulation p99 issue?

### QA-05 — Next step?
Should we:
A. proceed to A35/reference-device certification now;
B. authorize Phase 1A.4.2 correction first;
C. correct benchmark methodology first;
D. another action?

### QA-06 — Safe optimization boundary
If Phase 1A.4.2 is needed, define what may change and what must remain byte/digest equivalent.

## Verdict format

Use one primary verdict:

- `READY FOR REFERENCE-CLASS DEVICE TEST`
- `STOP / OPTIMIZE MOBILE CADENCE`
- `READY WITH EVIDENCE CHANGES`
- `NOT READY`

Also state separately:
- Renderer on Pixel: PASS / PASS WITH CONSTRAINTS / FAIL.
- Simulation fixed-tick on Pixel: PASS / FAIL.
- Thermal/memory: PASS / CONCERN / FAIL.
- Interaction: PASS / CONCERN / FAIL.
- Phase 1B: LOCKED.

Do not accept Phase 1A.4 solely because the Pixel renderer performs well. The full frozen gate must be satisfied.
