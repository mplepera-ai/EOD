# Independent Pass A6.1 audit

## Disposition

CONTINUE verification. The targeted correction passes on the available Godot 4.8 environment. Final acceptance remains pending pinned Godot 4.7.2 verification and independent cross-version semantic comparison. No new production defect was reproduced.

## Source

Reviewed eab0d9f5008b768fe358dbdcc4d7e0b49c627ce9. All 93 candidate file checksums matched after reconstructing the manifest's CRLF bytes and using committed LF source bytes. The reconstructed manifest SHA-256 is 12dfc6425e0380010f0f39d630233665ce46a37dd1a6511495e2635dfd91323a. Its LF-only hash differs. The export preset matches the candidate manifest. Original signing settings remain unverified. No private keys were inspected.

## Verification

Godot 4.8 stable ran all five targeted suites successfully. Counts were 1601, 47, 57, 49 and 387. Total 2141. The A6.1 suite rejected the float at tick 192 and tested 39 mutation cases. The historical suite reported 5159 checks and two failures, pinned engine version and production gameplay shell under Android settings. It also logged a read-only dictionary error in the immutability test. This was not a clean full regression run.

The independent save continuation script saved at tick 192, loaded and restored the world, and compared canonical snapshots and ordered event arrays, RNG state and subsequent random draws at ticks 192, 240 and 288. All checks passed. Event arrays are compared using canonical encoding to ignore dictionary insertion order. Script is included beside this report.

## Performance

One 4.8 smoke run measured mean 0.15957 ms, p95 0.758 ms, p99 2.645 ms, first decision 8.217 ms. Validator means were 0.73387 ms at tick 192 and 0.69667 ms at tick 276. Single-run values are diagnostic only. No independent interleaved A6 comparison or memory measurement was completed.

## Remaining verification

Run the pinned 4.7.2 suite using a temporary gameplay configuration, and separately retain the Android benchmark configuration. Independently compare A5/A6/A6.1 captures and inspect the read-only error. Reconcile Android export signing locally. Review performance on the physical Pixel under existing gate criteria. Keep main unchanged and Phase 1B locked.
