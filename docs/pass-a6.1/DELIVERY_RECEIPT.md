# Pass A6.1 Delivery Receipt

- Executed Pass A6.1 only: narrow validation regression correction in `_valid_latest_overlay()`.
- Starting source: Pass A6 reconstructed candidate. Identity: SHA-256 of A6 `CANDIDATE_SOURCE_MANIFEST.sha256` is `447f120840359480e79b30a4c92784ec3b484d38fcb821ce5f9b21868ccb4e91` (matches the brief). 88 of 89 files were byte-verified against it; see `evidence/STARTING_SOURCE_VERIFICATION.txt`.
- Pass A6.1 candidate identity: SHA-256 of `CANDIDATE_SOURCE_MANIFEST.sha256` is `12dfc6425e0380010f0f39d630233665ce46a37dd1a6511495e2635dfd91323a`.
- Engine: Godot `4.7.2.stable.official.ed1daf0bf`, standard GDScript build, run headless on Linux x86_64.
- Deliverable form: lean changed-file subset under `candidate_source/` plus `pass-a6.1.patch` (git format), which applies to the A6 source root. Applying it to the reconstructed A6 tree reproduces the candidate tree exactly.
- One production file changed: `app/bootstrap/incremental_tick_validation.gd`. Four files added: one test suite and three performance diagnostics.
- No Pass B, full 600-tick acceptance run, Android export, physical-device test, Phase 1A.4.2b or Phase 1B work was performed. No formula, cadence, population, event-retention, architecture or dependency change.

## Disclosures

- `export_presets.cfg` was not available at its A6-declared hash from any supplied package. A6.1 does not change it, so the candidate manifest carries A6's declared hash unchanged. Test runs used the `prepare_mobile.py` template as a stand-in; no GDScript file reads export presets.
- The prior A3 to A6 passes reported Windows test runs. This pass ran on Linux with the same pinned engine version. All retained suites reproduced their check counts on both A6 and A6.1.
- This candidate was built by Claude, who has also served as the project's independent auditor. It should be audited by a reviewer other than the builder before acceptance.
