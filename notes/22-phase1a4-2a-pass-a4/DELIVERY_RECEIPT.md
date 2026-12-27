# Echoes of Divinity — Phase 1A.4.2a Pass A4 lean development candidate

- Accepted ancestor: `85797512ffd7219bbfdb0e5f8c8567a102c3a542`
- Pass A3 basis: `81e442a4e2f9eec8bf6ae52d2f65625e6660d31b`
- Pass A4 candidate: `cdeedaa0e2c799b4b4b16b145ab68b7ba9268f74`
- Candidate branch: `feature/phase1a42a-pass-a4`
- Dispatch ZIP SHA-256: `82b2bf92331495e37e8aeece768fbba7b21fc098f96834b4a5e521181a389625`

This is a narrow Pass-A development candidate. It does not claim checkpoint acceptance. No Pass B, full regression, clean export, Android export, physical-device test, 5,000-tick endurance run, Phase 1A.4.2b work, or Phase 1B work was performed.

The candidate removes cadence `_world.snapshot()` plus `restore_detached()`, introduces a maintenance-specific structurally shared world fork, validates its ownership and complete mutation surface, adds a threshold-only validator, avoids the per-villager needs dictionary copy, and batches the persistent event-index update at `finish_tick()` while retaining same-tick lookup and measuring that work inside the tick.

Targeted checks passed: A3 `1,601/1,601`; A4 `47/47`; deterministic foundation `961/961`. The same capture implementation and schema produced 157 matching basis/candidate samples at ticks 0 through 156. Both semantic payloads hash to `18123edd91cb0cf171408f2196ba0968bf5ac5322485eb329089f27c19895304`.

The matched seven-run local smoke reduced the threshold-only tick-144 mean from `5.030429 ms` to `2.893286 ms` and the overall 156-tick mean from `0.251150 ms` to `0.229124 ms`. Ordinary event-free cadence changed from `1.640623 ms` to `1.585662 ms`. These figures are diagnostic only; a new Pixel run is required to measure the physical-device result.

`source.patch` is the exact basis-to-candidate patch. `passa4-delta.bundle` contains only the candidate commit and requires the Pass A3 basis commit. `MANIFEST_SHA256.txt` covers every other file in this directory.
