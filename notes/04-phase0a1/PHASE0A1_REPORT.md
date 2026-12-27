# Phase 0A.1 corrective delta report

The four authorized correction items are addressed. Normal and clean-export verification both pass **17 groups / 1,655 assertions / zero failures**, with zero engine/script warnings or errors. No tests were weakened or removed, and no gameplay was added. Code Baseline 0.1 remains unaccepted pending Chief Developer review and Claude delta verification.

Base candidate: `103289a813c07af9ad651728132853f126ff4db8`.

Correction branch: `fix/phase0a1.audit-corrections`.

The exact corrected commit is recorded in the external Phase 0A.1 delivery receipt and in the Git bundle included with the corrected ZIP. No accepted-baseline tag was created. The bundle permits reviewers to verify the candidate and its parent without relying only on a reported short hash.

## Disposition of the four items

| Item | Disposition | Implementation and evidence |
|---|---|---|
| CD-01 / Claude C.1 migration pipeline | Fixed; awaiting independent delta verification | Minimal source dictionary/format/schema/integrity-header validation precedes canonical source checksum verification. Migration receives a deep copy only after verification. Successful result must contain a candidate. Current exact fields, schema, build metadata type, engine/content compatibility, timestamps, retention, candidate integrity, snapshot invariants and envelope/snapshot consistency are checked on that candidate. Detached copies of the candidate and its snapshot are returned. |
| CD-02 / Claude D.1 build compatibility | Fixed; awaiting independent delta verification | Any `game_build` string is descriptive metadata. Source is re-signed before the compatibility regression; real file loading preserves the changed label. Engine version remains exactly 4.7.2; content manifest and current schema remain hard gates. Negative controls prove those restrictions remain active. |
| CD-03 / Claude D.2 autosave discovery | Explicitly deferred, as instructed | `PHASE0A_DEFERRED_ITEMS.md` records P0A-DEFER-001 as OPEN and blocking future playable Resume acceptance. Persistence README explicitly prohibits cold-start Resume use, names silent stale-slot selection from a wrong generation, and requires self-discovering ordering plus cold-restart/out-of-order/corrupt-slot tests in a future authorized slice. No autosave algorithm or test changed. |
| Claude D.3 scan coverage | Fixed; awaiting independent delta verification | Existing rules now scan `app/` (1 script) and `persistence/` (4 scripts) as well as every original directory. Detector and all negative controls are unchanged. No violations. |

## Narrow source changes

- `persistence/save_service.gd`: corrected `validate`, shared `_valid_integrity`, and a minimal overridable `_migrate` transform seam. Production migration delegates to the existing registry. No production historical schema was added. All autosave and transaction I/O functions remain unchanged.
- `tests/fixtures/migration_save_service.gd`: test-only synthetic source transform, invocation counter, captured input, deliberate nested input mutation to prove deep-copy isolation, and controlled invalid migration results. It inherits the real save/load implementation and supplies only the transform.
- `tests/run.gd`: two new focused regression groups and two additional scan directories. Original assertions and helper behavior remain intact.
- `persistence/README.md`: corrected loading/compatibility contract and explicit Resume restriction.
- `docs/baselines/PHASE0A_DEFERRED_ITEMS.md`: future playable Resume blocker and closure criteria.
- `docs/baselines/PHASE0A_REPORT.md`: points to this corrective report and labels the original report historical.
- Other changes under `docs/baselines/`: current evidence, file list, and supplied correction/review documents under `phase0a1-dispatch/`. These supplied records are context, not newly performed independent audits. The included Claude delta prompt remains for the next reviewer.

`phase0a1-changed-files.txt` lists the exact paths relative to the base. `repository-tree.txt` lists the complete source snapshot. No unrelated module, production migration registry, frozen architecture file, dependency, renderer or test wrapper changed.

## Regression proof

The migration group contributes 32 checks including its infrastructure setup:

- A checksum-valid source containing `synthetic_payload` instead of the current envelope shape reaches the migration seam unchanged.
- The seam constructs a valid schema-1 candidate, then mutates the supplied nested source to prove the original caller's envelope is isolated by deep copy.
- Returned envelope and snapshot match the transformed candidate, and a real session installs that snapshot correctly.
- The transformed envelope also passes the production schema-1 no-op path.
- Corrupt source checksum and malformed minimal source headers are rejected with no additional migration invocation.
- Failed migration, missing/non-dictionary candidate and unchanged prior shape are rejected.
- Independently re-signed candidate faults cover exact-field shape, engine/content/schema compatibility, timestamps, retention, snapshot invariants and envelope consistency. These prove downstream checks operate on the candidate rather than the source.
- A real file read/decode/load returns the transformed candidate. The production registry still rejects the synthetic prior schema.

The build group adds 6 checks: changed-label validation and actual disk load succeed; altered engine/content/schema and non-string build metadata fail. The changed-label source is re-signed, so the test does not bypass integrity validation.

Original test comparison is recorded in `phase0a1-regression-preservation.txt`. All 23 original runner functions were mechanically compared to the base, allowing only the two new group invocations in `_run` and the two added directory names in `test_boundary`. Existing detector, negative controls, fault fixture, wrapper and migration registry remain unchanged. All original 1,615 checks remain; 32 migration checks, 6 build checks and 2 scan checks bring the total to 1,655.

## Verification environment and commands

Exact engine: **4.7.2.stable.official.ed1daf0bf**, standard Windows x86_64, non-.NET. Reported engine string is `4.7.2-stable (official)`. Display driver is headless; no display server is required.

The unchanged repository wrapper invokes the required command:

```text
godot --headless --path . --script res://tests/run.gd --quit-after 600
```

Exact normal-run invocation from the task directory:

```powershell
& .\outputs\EchoesOfDivinity\tests\run.ps1 `
  -Godot .\work\godot\Godot_v4.7.2-stable_win64_console.exe `
  -RuntimeRoot .\work\phase0a1-runtime `
  -CertificateBundle 'C:\Users\mplep\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\git\mingw64\etc\ssl\certs\ca-bundle.crt' `
  -Log "$PWD\outputs\EchoesOfDivinity\docs\baselines\phase0a1-test-output.txt"
```

For the clean run, the staged Git source tree was archived and extracted into a new `work/phase0a1-clean-checkout` directory, without `.git`, `.godot` or editor cache. The same wrapper ran from that directory with a new `work/phase0a1-clean-runtime` user-data root and log `phase0a1-clean-checkout-test-output.txt`. The executable, arguments and trusted certificate bundle were otherwise identical. No source changed after the normal run; subsequent changes were documentation/evidence only.

The temporary trusted-certificate override handles the sandbox certificate-store restriction and is removed by the unchanged wrapper. Certificate verification was not disabled. No runtime network dependency was introduced.

Both logs contain complete unfiltered captured stdout/stderr, including engine banner, all group results, measurements and summary. The runner prints group summaries rather than individual successful assertions; no output filter removes warnings, errors or failures. The wrapper also fails on missing successful completion or any warning/error marker.

| Group | Normal | Clean export |
|---|---:|---:|
| A EntityId | 1,003 pass | 1,003 pass |
| B EventId independence | 3 pass | 3 pass |
| C Named RNG | 103 pass | 103 pass |
| D Integer clock | 95 pass | 95 pass |
| E Append-only events/causality | 11 pass | 11 pass |
| F Roundtrip | 19 pass | 19 pass |
| G Mid-sequence determinism | 96 pass | 96 pass |
| H Allocator persistence | 10 pass | 10 pass |
| I Atomic-save failure/recovery | 27 pass | 27 pass |
| Additional autosave rotation | 15 pass | 15 pass |
| J Stable ordering | 34 pass | 34 pass |
| K Expanded boundary scan | 10 pass | 10 pass |
| M Serialization | 45 pass | 45 pass |
| Correction migration | 32 pass | 32 pass |
| Correction build metadata | 6 pass | 6 pass |
| Additional endurance | 141 pass | 141 pass |
| L Headless isolation | 4 pass | 4 pass |
| Engine pin assertion | 1 pass | 1 pass |
| **Total** | **1,655 pass / 0 fail** | **1,655 pass / 0 fail** |

Both runs report `renderable_nodes_created=0`, `gameplay_children=0`, and `initial_nodes=1 final_nodes=1` (the engine's root). Both exit successfully with zero engine/script warnings or errors.

## Integrity and scope evidence

`phase0a1-architecture-integrity.txt` records **26/26 manifest entries passing** and **28/28 frozen architecture files byte-identical** to base commit `103289a813c07af9ad651728132853f126ff4db8`, including the manifest and START_HERE prompt. The final archive is also checked against the original input ZIP at delivery.

No tests were weakened, removed or bypassed. No gameplay, presentation, First Miracle, broader refactor, C#/.NET/GDExtension, plugin, third-party test framework, paid service or runtime network dependency was added. No accepted-baseline tag was created.

Two setup-only tooling findings were handled without changing production behavior: the current sandbox account differs from the account that created the repository, so Git commands use a per-command `safe.directory` for this exact known repository; copied review Markdown contains intentional hard-break trailing spaces and a source EOF blank line, so implementation whitespace checks exclude the preserved dispatch records. New authored implementation files pass whitespace checking. Neither finding is an engine/script test warning.

## Remaining review and stop

Chief Developer delta review and independent Claude delta verification remain required. This report is implementation/self-test evidence, not an independent audit or a READY TO FREEZE decision. The autosave cold-start blocker remains open for future Resume acceptance. Windows injection tests do not prove physical-power-loss or mobile-filesystem durability; the earlier limitations continue to apply.

Phase 0A.1 work stops after this corrective delta and evidence package. No Phase 0B, First Miracle or gameplay work is authorized or started.
