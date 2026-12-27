# Echoes of Divinity — Phase 0A Independent Audit Disposition

**Status:** CORRECTION REQUIRED BEFORE CODE BASELINE 0.1 FREEZE  
**Governing architecture:** Architecture Baseline 0.1 — FROZEN  
**Implementation candidate:** Phase 0A candidate commit reported as `103289a`  
**Review basis:** Chief Developer review + Claude Independent Code Audit, Phase 0A

## 1. Executive disposition

Claude's audit is accepted. Phase 0A remains a strong, scope-compliant implementation, but Code Baseline 0.1 is **not yet eligible for freeze** because the save migration pipeline contains a confirmed High-severity latent correctness defect.

No architecture redesign is authorized. The corrective pass must be a narrow delta against the Phase 0A candidate.

## 2. Finding dispositions

### CD-01 / Claude C.1 — Migration pipeline

**Disposition: ACCEPT — MUST FIX NOW.**

Required invariant:

`decode -> minimal source-envelope validation -> verify source checksum -> migrate a copy -> validate current candidate -> return/install migrated candidate`

The current-schema exact-field check must not prevent older source shapes from reaching migration. All checks after migration must operate on `migration.candidate`, not the original source envelope.

A regression fixture must prove both:

1. a different prior-source shape can enter the pipeline and be transformed into the current exact shape; and
2. an invalid source checksum is rejected **before** the migration hook/transform is invoked.

No fictitious shipped historical schema is to be added to production migration code merely for this test.

### CD-02 / Claude D.1 — `game_build` compatibility

**Disposition: DECIDED — FIX NOW.**

Policy for Code Baseline 0.1:

- `schema_version` is the save-structure compatibility mechanism.
- `content_manifest_version` remains a hard compatibility key.
- `engine_version` remains an exact compatibility gate for the current baseline. Any future relaxation or engine upgrade requires the already-established engine-upgrade ADR/regression process.
- `game_build` is **descriptive metadata only**. A same-schema/current-content save must not become unloadable merely because the application build label changed.

Required regression: a valid save whose only compatibility-relevant difference is `game_build` must still validate/load.

This decision is a code-baseline policy clarification within the frozen architecture; it does not modify Architecture Baseline 0.1.

### CD-03 / Claude D.2 — Autosave cold-start discovery

**Disposition: ACCEPT — EXPLICITLY DEFER.**

Do **not** design or implement the final cold-start autosave discovery mechanism in this correction pass.

Record the following blocking limitation in the baseline/deferred-items documentation and persistence boundary documentation:

- `load_autosave(generation)` is a low-level rotation/recovery API that assumes the caller already possesses the correct generation.
- It must **not** be used as the eventual cold-start "Resume" discovery API.
- With an incorrect generation guess it can return a valid but stale slot without knowing it is stale.
- A future autosave/resume slice must replace or wrap this with a self-discovering ordering mechanism (for example, persisted monotonic generation metadata or an atomic profile index) and must test out-of-order slots, corruption fallback, and cold process restart.
- No playable resume feature may be accepted while this item remains open.

Do not add a regression test that intentionally blesses the current stale-slot behavior.

### Claude D.3 — Structural boundary scan coverage

**Disposition: ACCEPT — FIX NOW.**

Extend the existing structural boundary scan to include `app/` and `persistence/` in addition to the currently scanned authoritative/non-presentation modules. Do not weaken the existing `RefCounted` / `_process` / `_physics_process` rules.

## 3. Low findings

Claude's low/polish observations about the 60-bit named-stream derivation comment and canonical int64 comment are acknowledged but **not authorized in this corrective pass**, because neither file needs modification for the blocking delta. They can be handled opportunistically in a future documentation-only cleanup.

The absence of `.git` in the review ZIP and compact test logs are process observations, not code defects. The corrective handoff must include an exact commit hash and unfiltered/complete test output from the implementation environment.

## 4. Freeze criteria after correction

Code Baseline 0.1 may be considered for freeze only after all of the following are true:

1. CD-01 is fixed and covered by a targeted migration-pipeline regression.
2. `game_build` is non-blocking and the policy is tested.
3. the autosave cold-start limitation is explicitly recorded as a blocker for any future resume slice.
4. `app/` and `persistence/` are included in the structural boundary scan.
5. every original Phase 0A assertion still passes; tests are added, not weakened or removed.
6. full suite count is greater than 1,615 with zero failures/warnings/errors.
7. the clean-checkout run also passes.
8. the frozen architecture manifest remains 26/26 byte-identical.
9. no gameplay/presentation systems are introduced.
10. Claude performs a narrow delta verification of the corrected candidate.

