# Test results

One folder per checkpoint, oldest first: headless test-suite output, clean-export checks, integrity and
lineage checks, benchmark CSV/JSON and screenshots, semantic captures, and Pixel 11 phone telemetry.

These are the results as delivered with each checkpoint. They are not re-run automatically.
To re-run the current suites, see the root README.

| # | Checkpoint | What it was | Status | Folder |
|---|---|---|---|---|
| 02 | Phase 0 architecture | Architecture Baseline 0.1 audit and RevA verification (design docs: docs/architecture-baseline-0.1) | Accepted, frozen | [02-phase0-architecture](02-phase0-architecture/) |
| 03 | Phase 0A | First code foundation | Ready with changes, corrected in 0A.1 | [03-phase0a](03-phase0a/) |
| 04 | Phase 0A.1 | Phase 0A corrections, Code Baseline 0.1 | Accepted | [04-phase0a1](04-phase0a1/) |
| 06 | Phase 0B.1 | Schema 2, numeric contract, persistence | Accepted | [06-phase0b1](06-phase0b1/) |
| 07 | Phase 0B.2 | Needs, health, household, utility AI | Accepted | [07-phase0b2](07-phase0b2/) |
| 08 | Phase 0B.3 | Perception, memory, belief, causality | Corrected in 0B.3.1 and 0B.3.2 | [08-phase0b3](08-phase0b3/) |
| 09 | Phase 0B.3.1 | First 0B.3 correction | Superseded by 0B.3.2 | [09-phase0b3-1](09-phase0b3-1/) |
| 10 | Phase 0B.3.2 | Second 0B.3 correction, Code Baseline 0.2 | Accepted | [10-phase0b3-2](10-phase0b3-2/) |
| 12 | Phase 1A.1 | Spatial and presentation foundation | Corrected in 1A.1.1 | [12-phase1a1](12-phase1a1/) |
| 13 | Phase 1A.1.1 | 1A.1 correction | Accepted | [13-phase1a1-1](13-phase1a1-1/) |
| 14 | Phase 1A.2 | Production scene and island rendering | Accepted | [14-phase1a2](14-phase1a2/) |
| 15 | Phase 1A.3 | Camera, touch, selection, inspection, time controls | Accepted | [15-phase1a3](15-phase1a3/) |
| 16 | Phase 1A.4 | Mobile renderer and performance gate | Stop / optimize | [16-phase1a4](16-phase1a4/) |
| 17 | Phase 1A.4.1 | Lean performance correction | Accepted; this is the game on main | [17-phase1a4-1](17-phase1a4-1/) |
| 18 | Pixel 11 device gate | Physical-phone test of 1A.4.1 | Stop / optimize mobile cadence | [18-phase1a4-pixel11-device-gate](18-phase1a4-pixel11-device-gate/) |
| 19 | Phase 1A.4.2a Pass A | Cadence optimization, first pass | Candidate | [19-phase1a4-2a-pass-a](19-phase1a4-2a-pass-a/) |
| 20 | Pass A2 | Cadence optimization | Candidate | [20-phase1a4-2a-pass-a2](20-phase1a4-2a-pass-a2/) |
| 21 | Pass A3 | Cadence optimization | Candidate | [21-phase1a4-2a-pass-a3](21-phase1a4-2a-pass-a3/) |
| 22 | Pass A4 | Cadence optimization | Candidate | [22-phase1a4-2a-pass-a4](22-phase1a4-2a-pass-a4/) |
| 23 | Pass A5 | Cadence optimization, Pixel stage | Candidate | [23-phase1a4-2a-pass-a5](23-phase1a4-2a-pass-a5/) |
| 24 | Pass A6 | Incremental validator; branch review/pass-a6 | Candidate, under review | [24-phase1a4-2a-pass-a6](24-phase1a4-2a-pass-a6/) |
| 25 | Pass A6.1 | Exact-int check in the latest-cause validator; branch review/pass-a6.1 | Built by Claude, not yet reviewed | [25-phase1a4-2a-pass-a6-1](25-phase1a4-2a-pass-a6-1/) |
