# Phase 1A.4.1 correction candidate

Correction basis: `70ed614880e2cf32f24b52ea105c08700a25acda`. Candidate: `85797512ffd7219bbfdb0e5f8c8567a102c3a542`. Branch: `feature/phase1a41-simulation-commit`. Direct-child lineage verified; no acceptance tag created.

Both full desktop Profile C simulation-commit gates pass. **DEVICE GATE OPEN. Phase 1A.4 remains unaccepted; Phase 1B locked.** No physical certification was performed.

Normal and clean-export regressions: **56 groups / 5,159 checks / 0 failures** each, preserving the original 53 / 4,198 floor and adding 961 checks. All seven golden checkpoints and mixed registration/save/restore/continuation match exactly. Full validation oracles, eighteen staged-failure modes, detached-copy checks, and six actual rejected writes to shared immutable records are included.

See `evidence/PERFORMANCE_REPORT.md` for full before/after Profile C means, p99, first/last-50 growth gates and the post-gate 5,000-tick diagnostic. Raw CSV/JSON and independent analysis script are included. Profile C source/configuration and timing boundary are unchanged.

Complete lean source: 139 files. Exact source patch independently applied against the correction basis and all reconstructed bytes verified. Production scope is limited to WorldSession, EventLedger and one internal validation helper.

Delta-only bundle: `Echoes_of_Divinity_Phase1A4_1_Delta.bundle`, 496445 bytes, SHA-256 `ce91d5fd5fc4202275a70dbc01fd73fc8fc9fc43c473ddcc5616c5564248179a`. It requires `70ed614880e2cf32f24b52ea105c08700a25acda` and contains only correction-local objects. This is not a full-history bundle. The same bundle is included here and supplied separately.

Every payload file is covered by `MANIFEST_SHA256.txt` except the manifest's self-reference. No .git directory, prior candidate ZIP or nested dispatch is included. ZIP SHA-256 is supplied separately.

```
The bundle contains this ref:
85797512ffd7219bbfdb0e5f8c8567a102c3a542 refs/heads/feature/phase1a41-simulation-commit
The bundle requires this ref:
70ed614880e2cf32f24b52ea105c08700a25acda 
The bundle uses this hash algorithm: sha1
```
