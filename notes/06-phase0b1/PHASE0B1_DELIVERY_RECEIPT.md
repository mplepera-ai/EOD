# Phase 0B.1 delivery receipt

Document 33 only completed; independent review pending. Phase 0B.2 has not begun.

- Candidate commit: `32a79aca6ef52293c770f057f06fb8e7dc7407a0`
- Exact parent: `cf65261bf8f359dd2b70881f1074e1dc19f9c3b6`
- Branch: `feature/phase0b1-human-domain`
- Accepted annotated tag: `code-baseline-0.1`, preserved and resolves to the parent.
- Candidate ZIP SHA-256: `2cdc8a8f6231eff7ffe23f8683480048554287140b254be24a0ce5e7be7eb2d9`
- Git bundle SHA-256: `d9033c29c922463cbcad384e3cd4789b429da9c64932a8745491f8bc2d6aa40f`
- Golden schema-1 fixture SHA-256: `804f237b690b48ccfb6f12509618de95ad0e5c29968e583ae5827fba05a28b93`

ZIP contains the complete committed source and the full-history Git bundle. All 101 tracked archive files were compared byte-for-byte with committed Git objects. Bundle verification passed; working tree is clean. Frozen architecture manifest 26/26 and all 28 frozen files are unchanged; dispatch manifest 25/25 passes.

Both normal and fresh clean-export headless runs pass 25 groups / 2,055 assertions, zero failures and zero warnings/errors. Full logs, changed-file list, integrity evidence, golden fixture and PHASE0B1_REPORT.md are included in the repository. Tests ran on the candidate source before committing; subsequent edits added evidence and reports only.

Restore history from the bundle:

```powershell
git clone -b feature/phase0b1-human-domain ./Echoes_of_Divinity_Phase0B1_Candidate.bundle EchoesOfDivinity-review
git -C EchoesOfDivinity-review rev-parse HEAD
git -C EchoesOfDivinity-review rev-parse HEAD^
```

The implementation report is `EchoesOfDivinity/docs/baselines/PHASE0B1_REPORT.md`. No new accepted baseline is claimed.
