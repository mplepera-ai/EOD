# Phase 1A.4 lean candidate receipt

Document 95 only. **STOP / OPTIMIZE — DEVICE GATE OPEN.** Phase 1B has not begun. No Phase 1A.4 acceptance claim.

Canonical accepted parent: `f64033c93aca265b516ffcb820a685308c130e47`

Candidate: `70ed614880e2cf32f24b52ea105c08700a25acda`

Branch: `feature/phase1a4-renderer-gate`. Direct-child lineage and clean final working tree verified. No existing history/tag rewritten.

Normal and clean-export regressions: **53 groups / 4,198 checks / 0 failures** each; original **51 / 3,872** floor and all earlier floors/digests preserved. No existing production code changed; tests/run.gd has additive wiring only.

Both benchmark suites ran A=60 s, B=180 s, C=600 s and D=60 s after ten-second warm-ups, sequentially. All retain 40 villagers / three objects, zero dropped metric samples and complete-snapshot equivalence to explicit accepted simulation at the final tick. Four profiles per run include raw frame/tick/input CSV, one-second engine metrics, Windows memory samples and captured scenes. The technical stop recommendation follows the measured fixed-tick budget failure; physical mobile thermal/perceived-response acceptance remains untested and open. See evidence/PERFORMANCE_REPORT.md for actual numbers and limitations.

Complete lean source: 131 files. source.patch was independently applied to accepted_source and every resulting file byte-verified. Source changes: evidence/changed-files.txt. Export preparation and physical-device helpers/procedure are in candidate_source/performance/. No APK is claimed without export tooling.

Delta-only bundle: `Echoes_of_Divinity_Phase1A4_Delta.bundle` (1011465 bytes), SHA-256 `814b4b07e1dfbb33491837a7642e9c131c08b5459e1ec935974e6b2a4a8d041e`. It declares accepted parent `f64033c93aca265b516ffcb820a685308c130e47` as its prerequisite and contains checkpoint-local new objects only. Import requires the canonical accepted parent object; this intentionally does not retransmit full history.

Every payload file is covered by MANIFEST_SHA256.txt, excluding that manifest's self-reference. ZIP SHA-256 is reported separately at delivery. No .git, prior candidate/frozen ZIP or nested dispatch is included. Historical archival blobs remain unchanged in the canonical repository.

Bundle verification:

```text
The bundle contains this ref:
70ed614880e2cf32f24b52ea105c08700a25acda refs/heads/feature/phase1a4-renderer-gate
The bundle requires this ref:
f64033c93aca265b516ffcb820a685308c130e47 
The bundle uses this hash algorithm: sha1
```
