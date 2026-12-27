# Phase 1A.1 delivery receipt

Document 76 only. Candidate for chief-developer review. Stop before Phase 1A.2; no checkpoint acceptance or later-phase implementation is claimed.

- Candidate: `a45eba9434c894a0a1cba152de89b326fc3d4d43`
- Exact parent / Code Baseline 0.2: `5084386c9e1e5c02bc7295e2c8778926c26b8e78`
- Branch: `feature/phase1a1-spatial-schema`
- ZIP SHA-256: `3ca9e642088aa2562195ce1ad7d20a9bd124dee03ff66e714a5f0f789a6d5aeb`
- Full-history bundle SHA-256: `0972f0f7f30bff563438a87c7c2a47645813b4c3c0890a3325ad5d4ce8c2409d`
- Dispatch SHA-256: `81bc55247db1fbc39ed055eed7c21d2b235c2f58b4225ef25ec1517057abbe08`

The ZIP contains the complete repository and the same full-history bundle at its root. All 172 tracked files match committed Git objects byte-for-byte. Bundle verification and ancestor checks pass; all five accepted tags are preserved unchanged, including the supplied annotated `code-baseline-0.2` and `checkpoint-phase0b3-accepted` tags. Working tree is clean.

Schema 3 adds authoritative island, site, spatial-presence and world-object stores with strict integer validation, atomic registration, deterministic distance/site queries and real schema-2 migration. Generic historical saves gain only empty spatial stores. No scene, read model, environment simulation, movement execution or later checkpoint is included.

Both complete candidate Godot 4.7.2 headless runs passed **43 groups / 3,267 checks / zero failures**, with no warnings/errors. The full original **37 groups / 2,848 checks** run first; all original group counts remain. There are 419 additive checks. Separate untouched-baseline normal and clean logs also confirm the accepted regression floor. The candidate clean run uses a fresh Git export, fresh user data and no editor cache. Final executable source/fixtures match the tested export.

Forty- and 100-villager spatial fixtures remain deterministic through 30-day simulation, exact save/load and continued site registrations, RNG and maintenance. Final snapshot sizes are 325,550 and 808,899 bytes, within retained limits. Complete normal/clean digests and group-by-group evidence are in `verification-summary.md`. Prior Phase 0B standard/stress snapshot fields remain exactly unchanged apart from the new empty spatial store. Frozen architecture/design manifests and protected utility/meaning/cadence raw-byte hashes pass. P0A-DEFER-001 remains open.

Evidence is in `EchoesOfDivinity/docs/baselines/phase1a1/`:

- `PHASE1A1_REPORT.md`: implementation, schema contracts, API and scope.
- `normal-test-output.txt`, `clean-export-test-output.txt`: complete candidate logs.
- `baseline-normal-test-output.txt`, `baseline-clean-test-output.txt`: untouched baseline logs.
- `verification-summary.md`: group counts, migration/dependency evidence, sizes and digests.
- `changed-files.txt`, `source-diff.patch`, `repository-tree.txt`: exact delta and inventory.
- `prior-assertion-preservation.txt`, `phase0b-state-preservation.txt`: regression integrity.
- `integrity-and-lineage.txt`, `clean-export-integrity.txt`: hashes, manifests, tags and export provenance.
- `dispatch.zip`: original authorized dispatch and its frozen references.

Restore the complete history:

```powershell
git clone -b feature/phase1a1-spatial-schema ./Echoes_of_Divinity_Phase1A1_Candidate.bundle EchoesOfDivinity-review
git -C EchoesOfDivinity-review rev-parse HEAD
git -C EchoesOfDivinity-review rev-parse HEAD^
```

Document 76 delivery complete. Stop for chief-developer review before Phase 1A.2.
