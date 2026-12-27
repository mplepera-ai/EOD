# Phase 1A.4 renderer gate implementation

Document 95 only, governed by Documents 93/94 and frozen renderer/performance contracts. This is a measurement and decision checkpoint. See PERFORMANCE_REPORT.md for the measured recommendation and device-gate status; no Phase 1B implementation or checkpoint acceptance is claimed.

## Production reuse and isolated visual load

`performance/benchmark.tscn` instantiates the accepted `app/gameplay/gameplay_shell.tscn`. WorldSession, starting-island fixture, WorldRoot, read models, camera, selection, UI and proxy pool remain the production implementations. Forty villagers and three objects remain authoritative. No prior production file is modified. The only existing file change is additive test-runner wiring.

`representative_load.gd` is a removable Node3D layer with 12 two-mesh huts, 48 fence sections, eight storage props, 256 multimesh crop stalks split between healthy/stressed cosmetic materials, 512 rain particles and 48 sign particles. One unshaded sign ring and one non-shadowed point light accompany the existing daylight. There is no EnvironmentCell, crop state, miracle, DivineState, event creation or gameplay command in this layer.

The representative configuration limits live shadow casters to 64 (40 villager bodies plus 24 hut meshes), lights to two, and shadowed lights to one. Existing shadow settings are retained for restoration. Because production WorldRoot replaces site markers on completed refresh, the layer prunes removed instance IDs and reapplies the cap after fixed-tick refresh. The restoration inventory remains bounded by live production geometry. Removing the layer restores surviving original shadow settings and frees its own props/VFX. Baseline A preserves accepted shell settings without applying the spike policy.

These are initial explicit benchmark budgets, not claimed performance improvements. No unmeasured production optimization, population reduction, renderer switch, simulation reduction or raised budget was made.

## Sampling and scheduling

`spike_config.gd` fixes visual seed 950004, accepted authoritative seed 910003, profile durations A=60, B=180, C=600 and D=60 seconds, plus ten seconds warm-up each. The benchmark-only ceiling is 120 FPS. The normal and clean suites run sequentially; no simultaneous GPU benchmark is used.

Frame intervals use the monotonic clock, stored in a preallocated 120,000-value buffer. Fixed-tick timing has a 2,000-value cap; scripted input timing has a 128-value cap. One-second engine samples are capped at 640 dictionaries. The desktop helper samples process working set/private bytes every five seconds with a 150-record cap. Overflow is explicit; unavailable metrics are null with explanations. Export and percentile sorting happen after the timed run. Screenshots are captured during warm-up, not during measured frames.

Profile C schedules the accepted SimulationRunner at 1x while applying a cosmetic camera tour. The measured callback wraps the unchanged WorldSession.advance_time(1); the existing four-tick frame budget and fixed tick size remain intact. Profile D exercises production camera input, selection/card clearing and actual Pause/1x/Fast UI signals. Input timing ends at the engine post-draw callback and is identified as a proxy rather than physical touch-to-photon measurement.

After each timed profile, a fresh accepted starting session advances explicitly to the same final tick. The full authoritative snapshot must equal the benchmark session. A/B additionally require exact unchanged snapshots. Before/after digests, population, final tick, backlog and caps are in every profile JSON. This verification happens outside the measured interval.

## Verification and reproducibility

Normal and fresh clean-export regressions each preserve 51 groups / 3,872 checks before 326 additive checks, for 53 groups / 4,198 checks / zero failures. Tests prove bounded storage and percentile computation, unavailable-data semantics, live caps, idempotent installation, real particle geometry, inert prop nodes, authority isolation, removal/restoration and cap/inventory stability after production site replacement. Previous tests and assertions remain intact.

Run `performance/run_benchmarks.ps1` with `-Godot`, `-OutputDirectory`, `-RuntimeRoot` and `-CertificateBundle`. Default profiles are A,B,C,D. Use a short writable RuntimeRoot on Windows (for example `C:/benchdata`) to avoid long shader-cache paths. A development smoke run encountered shader-cache directory creation failures with a long runtime path; the short-path run was clean. `-Smoke` is explicitly labeled short validation only and is never gate evidence.

The helper validates the pinned engine, isolates user data, refuses to overwrite an existing override.cfg, records complete stdout/stderr, enforces profile timeouts and rejects engine warnings/errors, short full runs, dropped frame samples, population changes or failed authoritative equivalence. The temporary certificate override addresses the restricted Windows certificate-store environment and is removed after execution.

Raw frame/tick/input CSVs, engine JSON, Windows process-memory JSON, complete logs and captures are included for both full suites. All reported distributions are independently recomputed from raw CSVs. Normal and clean source integrity is recorded in tested-source-manifest.txt and clean-export-integrity.txt; performance variability between runs is retained rather than hidden.

## Mobile evidence path and scope boundary

`prepare_mobile.py` creates a standalone benchmark project outside the source tree and an Android debug export preset, selecting A/B/C/D without changing the production project. The output retains Godot Mobile and the full profile duration. The development environment lacks the checked Android SDK/JDK/export templates, so no APK is claimed. `capture_android.py` reads actual device metadata, battery/thermal/process-memory outputs at the prescribed times and can pull debug-app result files. A detailed procedure also covers iOS tooling on a Mac.

No physical reference-class device was tested. Desktop rendering and scripted inputs do not close the mobile thermal or perceived-response gate. All unavailable evidence remains explicit. The candidate must stop before Phase 1B until the performance decision is formally accepted.

The lean delivery contains complete candidate source, exact source patch, changed-file inventory, receipt, reports, logs, bounded raw samples, captures, device helpers, SHA-256 manifest and a checkpoint-local delta Git bundle with the exact accepted parent prerequisite. No full history, prior ZIP or dispatch archive is transferred.
