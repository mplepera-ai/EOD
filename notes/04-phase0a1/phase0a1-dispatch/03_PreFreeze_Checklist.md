# Echoes of Divinity — Code Baseline 0.1 Pre-Freeze Checklist

Phase 0A.1 is not accepted until every applicable item is checked.

- [ ] Migration source checksum is verified before migration.
- [ ] Different source envelope shape can reach the migration seam.
- [ ] All current-schema validation after migration uses `migration.candidate`.
- [ ] Validated result returns the migrated candidate/snapshot.
- [ ] Corrupt source never invokes migration.
- [ ] Current schema-1 no-op migration still passes.
- [ ] `game_build` mismatch alone does not reject a compatible save.
- [ ] `engine_version` remains exact for this baseline.
- [ ] `content_manifest_version` remains a hard compatibility gate.
- [ ] Autosave cold-start limitation is explicitly documented.
- [ ] Playable Resume is explicitly blocked until autosave discovery is redesigned/tested.
- [ ] Structural scan covers `app/` and `persistence/`.
- [ ] Original test intent is unchanged; no assertion weakened or removed.
- [ ] Passing assertion count > 1,615.
- [ ] Normal full run: zero failures/warnings/errors.
- [ ] Clean-checkout run: zero failures/warnings/errors.
- [ ] Headless/no-display/no-gameplay-node guarantees still pass.
- [ ] Frozen architecture manifest = 26/26.
- [ ] `docs/architecture/` byte-identical to frozen baseline.
- [ ] No gameplay/presentation code introduced.
- [ ] Corrected candidate commit hash supplied.
- [ ] Chief Developer delta review passes.
- [ ] Claude delta verification returns READY TO FREEZE with no blocking finding.
- [ ] Only then create/mark Code Baseline 0.1.
