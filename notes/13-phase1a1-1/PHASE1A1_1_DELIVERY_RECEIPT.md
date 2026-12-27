# Phase 1A.1.1 delivery receipt

Document 82 only. M.1 belief-subject identity-collision correction candidate for chief-developer review. Phase 1A.2 remains unstarted; no acceptance is claimed.

- Candidate commit: `5cd85bdf57811fcfbc2e78ba9dbecd495ac8ae18`
- Exact reviewed parent: `a45eba9434c894a0a1cba152de89b326fc3d4d43`
- Accepted Code Baseline 0.2 ancestor: `5084386c9e1e5c02bc7295e2c8778926c26b8e78`
- Branch: `fix/phase1a1-1-belief-subject-collision`
- Candidate ZIP SHA-256: `ac3e9a5b289d12e2b83bb3a4b32054d81abc3b77c1cf262f450a540c25f9d343`
- Full-history bundle SHA-256: `14d6f986431311a7b50e030c90cba9f5e45be5851d625b01a8830d8aa3a2f383`
- Correction dispatch SHA-256: `70ecf7210f6f19004991c0bd4caa1ce9a95c453ad4a6854fd533c023d78448e0`

The complete repository ZIP includes the same full-history bundle at its root. All 182 tracked archive files match committed Git objects byte-for-byte. Bundle verification passes, all five accepted tags/ancestors are preserved, and the working tree is clean.

Only `domain/spatial/spatial_schema.gd` changes in production: each current villager belief subject joins the existing typed-identity incompatibility set before island/site/object checks. Additive coverage changes only `tests/phase1a1.gd`; all other changes are evidence under `docs/baselines/phase1a1_1/`. Every other prior production/fixture file is verified byte-identical. Registration, queries, record shapes, schema 3, migrations, HumanSchema, save behavior, formulas/cadence and Low L.1/L.2 are unchanged.

Both complete Godot 4.7.2 headless runs pass **43 groups / 3,290 checks / zero failures**, without warnings or errors. All 3,267 prior assertions remain with 23 new checks. The original **37 groups / 2,848 checks / zero failures** floor remains intact. The clean run uses a fresh Git export, fresh user data and no editor cache; final source matches the tested export. Standard/stress meaning and spatial digests remain identical to the reviewed candidate.

Evidence in `EchoesOfDivinity/docs/baselines/phase1a1_1/`:

- `PHASE1A1_1_REPORT.md`: correction, adversarial fixtures and scope.
- `normal-test-output.txt`, `clean-export-test-output.txt`: complete engine logs.
- `regression-count-comparison.md`: all group counts, preserved floor, digests and final source verification.
- `changed-files.txt`, `source-diff.patch`, `repository-tree.txt`: exact delivery scope and inventory.
- `integrity-and-lineage.txt`: reviewed input hashes, manifests, tags, original test preservation and non-authorized file hashes.
- `clean-export-integrity.txt`: exact exported source tree and file verification.
- `dispatch.zip`: original correction package.

No reserved-subject registry is introduced. IDs with zero current BeliefRecords remain a later DivineState governance item. No new accepted checkpoint or baseline tag is created. Document 83 is not executed.

```powershell
git clone -b fix/phase1a1-1-belief-subject-collision ./Echoes_of_Divinity_Phase1A1_1_Corrected_Candidate.bundle EchoesOfDivinity-review
git -C EchoesOfDivinity-review rev-parse HEAD
git -C EchoesOfDivinity-review rev-parse HEAD^
```

Document 82 delivery complete. Stop for chief-developer review before Phase 1A.2.
