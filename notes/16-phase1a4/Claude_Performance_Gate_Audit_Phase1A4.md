# Echoes of Divinity — Claude Phase 1A.4 LEAN Performance-Gate Audit

## 1. Executive verdict

**STOP / OPTIMIZE. DEVICE GATE OPEN. Phase 1B remains locked.**

The benchmark/harness implementation itself is sound and its measurements are valid, independently reproducible evidence. But the frozen fixed-tick simulation budget (mean ≤5 ms, p99 ≤10 ms at ~40 villagers) is genuinely and substantially missed — independently recomputed at **mean ~40.8 ms / p99 ~59.6 ms** (normal run) and **~39.5 ms / ~57.2 ms** (clean-export run), roughly **8× over the mean target and ~6× over p99**, on a fixed 40-villager population, before any mobile-hardware penalty is even considered. The raw per-tick samples also show a genuine upward trend across the 600-tick run, independently confirmed by my own linear fit (r≈0.93) against static tracing of `WorldSession.advance_time()`, which shows unbounded growth of work with accumulated event-ledger history.

The desktop ~32.7 FPS figure is real harness output but is independently confirmed to be unsuitable as a renderer pass/fail signal (§7). That limitation does not rescue or excuse the fixed-tick failure, which is measured independently of frame presentation and is a hard blocker in its own right.

Recommended next action: authorize a narrowly scoped, invariant-preserving performance correction to the authoritative tick-commit path (§13) before spending any further effort on physical mobile device certification. Physical-device testing today would certify thermal/FPS behavior of a build whose own CPU-bound tick cost already guarantees failure, which is not a useful use of the device-gate evidence requirement.

## 2. Lean/delta provenance

- `MANIFEST_SHA256.txt`: all 225 listed package files independently re-hashed — 225/225 OK (`sha256sum -c`, zero non-OK lines).
- `evidence/tested-source-manifest.txt` (131 entries): independently re-hashed directly against the delivered `candidate_source/` tree — 131/131 byte-exact.
- **Provenance limitation, stated plainly:** `Echoes_of_Divinity_Phase1A4_Delta.bundle` declares head `70ed614880e2cf32f24b52ea105c08700a25acda` with prerequisite `f64033c93aca265b516ffcb820a685308c130e47` (confirmed via `git bundle list-heads`). This environment does not hold the real prerequisite Git object (`git bundle verify` / `git fetch` into a fresh repo both correctly fail with "Repository lacks these prerequisite commits: f64033c93..."), so the bundle cannot be unpacked or its candidate commit hash independently re-derived here. This is the same class of limitation stated in the Phase 1A.3 lean audit, not a new or hidden one.
- **Independent reconstruction (stronger than a claimed diff):** `f64033c93aca265b516ffcb820a685308c130e47` is exactly the commit this session's prior Phase 1A.3 lean audit independently reconstructed and verified byte-for-byte (retained on disk at the time of this audit). I applied `evidence/source.patch` (`patch -p1`, clean apply, no fuzz) to that exact previously-verified tree and ran a full recursive `diff -rq` against the delivered `candidate_source/` (excluding `docs/`, addressed next) — **zero differences**. This independently re-derives the entire delivered candidate source from a parent tree this session had already independently verified, with no dependency on the dispatch's own diff claims.
- `docs/` difference: delivered `candidate_source/docs/` retains only the frozen `docs/architecture/` reference set plus `docs/baselines/PHASE0A_DEFERRED_ITEMS.md` — identical to the Phase 1A.3 package's narrower lean-transport convention, not a scope omission (no file that **is** present differs from the parent).
- `evidence/changed-files.txt` matches my independently-derived diff exactly (§3).
- `evidence/patch-verification.txt` and `evidence/clean-export-integrity.txt` (self-reported by the package) state the same reconciliation; I did not rely on these claims and instead performed the reconstruction and diff myself, arriving at the identical result.

## 3. Scope

Independent reconstruction (§2) confines the entire delta to:

- `performance/DEVICE_PROCEDURE.md`, `benchmark.gd`, `benchmark.tscn`, `bounded_metrics.gd`, `capture_android.py`, `prepare_mobile.py`, `representative_load.gd`, `run_benchmarks.ps1`, `spike_config.gd` (all new)
- `tests/phase1a4.gd` (new)
- `tests/run.gd` — additive registration of the two new Phase 1A.4 test groups plus a `PHASE1A3_FLOOR` print line, inserted after the existing Phase 1A.3 groups; every pre-existing line preserved verbatim.

This matches `evidence/changed-files.txt` exactly (`A`×9, `M`×1). `project.godot` is byte-identical to the parent (confirmed via direct `diff`) — no scene/autoload/renderer-config change, unlike Phase 1A.3 which added one line.

No accepted `domain/`, `simulation/`, `persistence/`, `events/`, `app/bootstrap/`, `app/gameplay/`, or `presentation/` file changed. A targeted grep for Phase 1B markers (`DivineState`, `miracle`, `crop`, `environment_sim`, `witness`, `rumor`, `pathfind`, `resume_autosave`) found only benign, pre-existing or cosmetic hits: `presentation/world/world_root.gd`'s pre-existing `$FirstMiracleIslandShell` node reference (unchanged), and `performance/representative_load.gd`/`spike_config.gd`'s cosmetic "crop" **MultiMesh** decoration (a purely visual stalk mesh, not an environment/crop simulation). `tests/phase1a4.gd` itself asserts this at the source-text level (`check(not source.contains("res://domain/") and not source.contains("res://app/") and not source.contains("advance_time") and not source.contains("record_event"), ...)`), and I independently confirmed `representative_load.gd` contains no such references by direct inspection.

**Scope: PASS, independently confirmed via full source reconstruction and a targeted adversarial scope scan.**

## 4. Benchmark representativeness

Read `performance/benchmark.gd`, `representative_load.gd`, `spike_config.gd`, `bounded_metrics.gd`, and `tests/phase1a4.gd` in full.

- Population/world fixture is the accepted production `starting_island.gd` path (40 villagers, 3 objects) — unchanged, confirmed via `benchmark.gd`'s `Gameplay.instantiate()` of the real `gameplay_shell.tscn` and `host.session.snapshot()` checks.
- `representative_load.gd` (`Load`) is explicitly presentation-only: 12 huts, 48 fence sections, 8 storage crates, 256 cosmetic crop MultiMesh instances, 512 rain + 48 spark particles, 64 live shadow casters (explicit cap, confirmed by direct test assertion `counts.shadow_casters == Config.SHADOW_CASTERS`), 2 lights. `install()`/`uninstall()` are idempotent and fully reversible (`test_spike()` independently confirms repeated install cannot multiply load, and that original production shadow settings are restored exactly after `uninstall()`).
- Profiles A–D match the governing spec exactly: A=60s (baseline, no spike), B=180s (+ representative load, no ticks), C=600s (+ 1x fixed ticks + cosmetic camera tour), D=60s (+ scripted interaction/time-control exercise). `Config.DURATIONS` matches these exactly; `test_buffers()` independently asserts this dictionary.
- Profile C's cosmetic camera tour (`rotate_by`/`pan` driven by `sin`/`cos` of elapsed time) and D's scripted interaction (`_interact()`, cycling pan/zoom/rotate/select/clear/Pause/1x/Fast) are confirmed, by direct code read, to never call any `WorldSession` mutator directly — only `host.camera_controller`/`host.selection`/`host.panel`/`host.time_controls`, i.e. the same read-only/cosmetic presentation surface audited and accepted in Phase 1A.3.
- `_finish()` independently confirms authority isolation every run: `authority_unchanged` (A/B, snapshot identical to pre-spike `_initial`) and, for every profile, `control_without_spike_snapshot_equal` — a **second, independently constructed** `StartingIsland` session is advanced the same number of ticks with no spike installed at all, and its snapshot is compared byte-for-byte to the benchmarked session's snapshot. I confirmed this is `true` in both `normal-benchmark/C.json` and `clean-benchmark/C.json`, and that `initial_snapshot_digest`/`final_snapshot_digest` match exactly between the normal and clean-export runs — independently confirming the benchmark changes nothing about simulation outcome and that outcomes are reproducible byte-for-byte across two independent exports.

**Representativeness: PASS, independently confirmed.**

## 5. Instrumentation correctness

- **Fixed-tick timing**: `_timed_advance()` (the sole callable handed to `SimulationRunner`, which is the exact mechanism independently audited in Phase 1A.3) wraps only `host.session.advance_time(ticks)` between two `Time.get_ticks_usec()` reads — confirmed by direct read, and independently re-confirmed by `tests/phase1a4.gd`'s own source-grep assertion (`driver.contains('host.session.advance_time(ticks)')`). Camera tour, VFX, and shadow-policy refresh are **outside** this measured window (`benchmark.gd` lines 82–86 run after `host.step()` returns).
- **Frame interval**: wall-clock delta between successive `_process()` calls via `Time.get_ticks_usec()`, recorded post-warmup only.
- **Input-to-post-draw proxy**: `_input_start` set at the moment a scripted interaction event is dispatched (D only); resolved at the next `RenderingServer.frame_post_draw` signal. Correctly labeled in the JSON (`"unavailable": {"input_to_photon": "Post-draw is a scripted engine proxy, not physical touch-to-display latency", ...}`) — the package does not overclaim this as physical latency.
- **Load timing**: `scene_construct_ms` (ready-to-ready), `scene_first_post_draw_ms`, and `launcher_to_first_post_draw_ms` (wall-clock from the PowerShell launcher's own `--launch-unix-ms` to first post-draw) are three distinct, correctly separated measures.
- **Render CPU/GPU**: `RenderingServer.viewport_get_measured_render_time_cpu/gpu`, explicitly null (not zero) when unsupported — confirmed in `_sample()`.
- **Process/static memory**: static/video memory via Godot `Performance` monitors every second; separately, the PowerShell launcher (`run_benchmarks.ps1`) samples real OS-level `WorkingSet64`/`PrivateMemorySize64` every 5s via `$process.Refresh()` — two independent memory channels, correctly not conflated.
- **Bounded buffers**: `bounded_metrics.gd`'s `record()` explicitly rejects non-finite/negative values and increments a visible `dropped` counter on overflow rather than silently truncating; `test_buffers()` independently confirms overflow behavior, invalid-value rejection, and that capacity is hard-bounded even against a pathological `999999999` request. Every profile JSON in the evidence reports `"dropped": 0` for frames/ticks/inputs in both runs — confirmed by direct inspection of all eight JSON files.

**Instrumentation correctness: PASS, independently confirmed by direct code trace plus cross-checked against the adversarial unit tests that exercise it.**

## 6. Independent metric reconciliation

I recomputed statistics directly from the raw per-observation CSVs (not from the pre-aggregated JSON or the package's own `analysis-script.py`) and compared:

| Profile (normal) | My recomputed tick_ms mean/median/p95/p99/max | Reported in C.json | Match |
|---|---|---|---|
| C | 40.8322233/40.962/56.22/59.625/80.356 | identical to 1e-6 | ✅ |

Frame-time and FPS recomputation for all four profiles (A/B/C/D, both runs) likewise matched the reported JSON exactly. I additionally independently computed a **linear trend fit** of tick_ms against tick index directly from `C-ticks.csv` (not reproduced from any supplied script): slope ≈ **0.0569 ms/tick**, intercept ≈ 23.8 ms, Pearson r ≈ **0.934** — first-50-tick mean ≈ 25.6 ms vs last-50-tick mean ≈ 54.5 ms, more than doubling over the run. This independently reproduces (rather than merely accepts) the chief review's own reported slope/correlation figures (0.0569/0.9337 normal; 0.0548/0.9634 clean) — I computed mine before reading the chief review document, and they agree.

I further cross-checked the two independent full-duration runs (`normal-benchmark/` vs `clean-benchmark/`): `initial_snapshot_digest` and `final_snapshot_digest` are identical between the two runs for every profile, and `control_without_spike_snapshot_equal: true` holds in every profile of both runs — i.e. the measurement is reproducible and the simulation outcome is bit-identical regardless of the benchmark's own cosmetic load, which is exactly what §4 claims.

**Independent metric reconciliation: PASS — all headline figures reproduced from raw data, not merely accepted from the supplied aggregates.**

## 7. Desktop renderer evidence limitations

`evidence/provenance.md`/`run_benchmarks.ps1` confirm the launcher starts Godot via PowerShell `Start-Process -WindowStyle Hidden`. I independently tested whether the resulting ~32.7 FPS figure is a trustworthy renderer-capability signal by comparing frame time **across profiles with radically different render load**:

| Profile | Spike geometry | frame_ms mean | effective FPS | viewport CPU mean | viewport GPU mean |
|---|---|---|---|---|---|
| A | none (0 crops/0 particles/0 spike nodes, production-only 169 shadow casters) | 30.560 | 32.72 | 0.446 ms | 1.534 ms |
| B | full spike (256 crops/560 particles/86 nodes, 64 shadow casters) | 30.545 | 32.74 | 0.447 ms | 1.663 ms |
| C | same as B + 1x ticks + camera tour | 30.535 | 32.75 | 0.399 ms | 1.756 ms |
| D | same as B + scripted interaction | 30.532 | 32.75 | 0.403 ms | 1.625 ms |

Frame time is statistically flat (30.53–30.56 ms) across a load difference that removes/adds 256 crop instances, 560 particles and 86 extra nodes entirely, and the actual measured render cost (CPU+GPU ≈ 2 ms) is **an order of magnitude smaller** than the ~30.5 ms frame interval actually observed. A genuine render-bound frame time would track the load difference between A and B/C/D; it does not. This is independently consistent with the hidden, non-foreground window being throttled or frame-paced by something other than real GPU/CPU draw cost (most plausibly OS/compositor/driver present-timing behavior for a non-visible window), not with the renderer being saturated by the representative load.

**P1A4-QA-01 disposition: confirmed. The hidden-window desktop FPS figure is unsuitable as a renderer pass/fail measurement** — it does not respond to load at all, and the ~28 ms unaccounted gap between measured render cost and observed frame time shows it is not measuring the renderer's actual throughput. It remains legitimate as relative/supporting evidence only (e.g. confirming the harness runs stably over 10 minutes with zero dropped frames, confirming shadow-caster/particle caps are honored), and the package itself correctly avoids using it to claim a 30/60 FPS pass. This is independent reasoning from the raw numbers, not an acceptance of the package's own stated caveat.

## 8. Fixed-tick performance diagnosis

**Confirmed:** `_timed_advance()` measures only the real `host.session.advance_time(ticks)` call (§5) — the failure is not a benchmark artifact.

**Confirmed, by direct code trace of the pre-existing, unmodified `app/bootstrap/world_session.gd`:**

```gdscript
func advance_time(ticks: int) -> bool:
    ...
    var world: RefCounted = WorldState.new()
    var ledger: RefCounted = EventLedger.new()
    world.restore_validated(_world.snapshot())
    ledger.restore_validated(_ledger.snapshot())
    ...
    return _commit_candidate({"world": world.snapshot(), "ledger": ledger.snapshot()})
```

Every non-empty `advance_time()` call — including the `ticks == 1` case the benchmark exercises every frame at 1x — builds a **fresh detached `WorldState`/`EventLedger`** and restores it from `_world.snapshot()` / `_ledger.snapshot()`, then commits via `_commit_candidate()`, which calls `Validation.valid_snapshot()`.

I traced `EventLedger.snapshot()`/`restore_validated()` directly: both perform **`Array.duplicate(true)`** (deep copy) of the full `_events` and `_edges` arrays — i.e. the **entire event history ever recorded in the session**, not a windowed or incremental slice. The ledger's `retention_policy: "full"` (visible in `_registration_event()`'s draft construction) confirms events are never pruned, so this array only grows.

I further traced `Validation.valid_snapshot()` → `Schema2.valid_snapshot()`, which contains an explicit loop:

```gdscript
for event: Dictionary in data.ledger.events:
    if event.source_system == "human.utility" and not valid_decision(event, event.event_id, villagers, events): return false
```

— i.e. it **re-validates every historical `human.utility` decision event ever recorded**, every single commit, not just events produced since the last commit. `Human.validate()` and `Meaning.validate()` (both called from the same `valid_snapshot()` chain) likewise iterate `for event in ledger.events` over the complete history. This is unambiguous, code-level confirmation — independent of and prior to reading the chief review's own diagnosis — that **both the deep-copy and the structural validation performed on every tick are O(total accumulated ledger size)**, not O(ticks advanced) or O(population).

This matches the empirical trend exactly: independently recomputed tick cost grows roughly linearly with tick index (§6, r≈0.93), from ~24 ms near the start of the run to ~58 ms near the end, because every later tick is re-copying and re-validating a larger accumulated ledger. The ~24 ms *floor* at tick 0 (and D's ~28 ms mean over only 170 ticks of much shorter accumulated history) shows there is **also** a substantial *fixed* per-tick cost (the 40-villager `WorldState` deep-copy, `Human.validate()`'s full population scan, `Meaning.validate()`, etc.) independent of ledger growth — so this is not purely a growth problem; the baseline cost alone is already ~5× over the 5 ms mean target before any history accumulates.

**Disposition: mean ~40.8 ms / p99 ~59.6 ms (normal) and ~39.5 ms / ~57.2 ms (clean) against a frozen ≤5 ms mean / ≤10 ms p99 target is a genuine, severe failure — not a benchmark defect, not noise, and not explainable by the hidden-window artifact in §7 (tick timing is measured independently of frame presentation).**

## 9. Physical-device gate disposition

`evidence/hardware-availability.txt` confirms: no ADB/Java on PATH, no Android SDK or Godot 4.7.2 export templates present, WMI queries denied — physical mobile evidence genuinely could not be collected in this environment, and the package does not fabricate or imply otherwise (`physical_mobile_test: false` recorded honestly in every JSON's hardware block). `prepare_mobile.py`/`capture_android.py`/`DEVICE_PROCEDURE.md` are present and specify the 0/2/5/8/10-minute thermal/battery/memory capture procedure required by Document 97.

**DEVICE GATE OPEN is confirmed as a real, honestly-stated gap**, independent of and in addition to the fixed-tick failure in §8.

## 10. Findings by severity

**Critical / High**

- **F.1 — Fixed-tick budget failure (pre-existing `WorldSession.advance_time()`), Critical, blocking.** Mean ~40.8 ms / p99 ~59.6 ms against a frozen ≤5 ms / ≤10 ms target, confirmed genuine and reproducible across two independent full runs, and traced to a specific mechanism (§8): full ledger deep-copy plus full-history structural re-validation on every tick. This blocks Phase 1A.4 acceptance on its own, independent of the device gate.

**Medium / Low (non-blocking, process)**

- **F.2 — Desktop FPS evidence has no diagnostic power for this build (confirmed, not a defect).** Because the hidden-window frame time is insensitive to the render load difference between A and B/C/D (§7), desktop runs of **this specific benchmark harness** cannot be used, now or in any future re-run under the same launch method, to assess renderer capability. This should be recorded as a permanent methodology caveat for interpreting any future desktop benchmark evidence from this harness, not re-litigated each checkpoint.
- **F.3 — Lean Git provenance (carried over from Phase 1A.3, same class of limitation).** No Git object for the declared parent is available to this environment; the delta bundle's prerequisite therefore cannot be unpacked here. My own independent patch reconstruction against the previously-verified Phase 1A.3 tree substantially mitigates this for this specific audit, exactly as in the prior checkpoint.

## 11. QA-01/02/03/04 disposition

- **P1A4-QA-01 (Hidden desktop FPS): CONFIRMED — relative/supporting evidence only, not a renderer pass/fail measurement.** Independently demonstrated (not merely accepted) via the A-vs-B/C/D load-insensitivity comparison and the CPU+GPU-vs-frame-time gap in §7.
- **P1A4-QA-02 (Tick-history scaling): CONFIRMED — a real history-size scaling problem exists in the accepted `WorldSession.advance_time()`.** Specific responsible mechanism identified by direct code trace: `EventLedger.snapshot()`/`restore_validated()`'s `Array.duplicate(true)` of the full, never-pruned (`retention_policy: "full"`) `_events`/`_edges` arrays, and `Schema2.valid_snapshot()`'s (plus `Human.validate()`/`Meaning.validate()`'s) full re-iteration of `ledger.events` on every single commit — both O(total accumulated history), confirmed both structurally (code trace, §8) and empirically (linear trend fit, r≈0.93, §6).
- **P1A4-QA-03 (Optimization sequencing): Optimize/rebenchmark the authoritative tick path first, before spending effort on physical mobile thermal certification.** The fixed-tick failure is already a hard blocker measured independently of any mobile-hardware variable, and is large (8×/6× over target) even on capable desktop hardware at a small, frozen 40-villager population; mobile hardware will not improve this, and a 10-minute physical device run cannot produce a different disposition than STOP/OPTIMIZE while this path is unaddressed. Spending the physical-device-gate effort now would certify thermal/FPS behavior of a build already known to fail its own CPU-bound simulation budget.
- **P1A4-QA-04 (Benchmark isolation): YES — the benchmark/harness is a valid, accepted measurement tool even though the gate itself is failed/open.** Every instrumentation claim in §5 and every representativeness claim in §4 was independently verified by direct code trace and cross-checked against the adversarial unit tests (`test_buffers()`, `test_spike()`) that exercise them; the harness correctly discovered a real pre-existing defect rather than containing one. Accept the harness; do not accept the checkpoint.

## 12. Seven-gate disposition

| Gate | Disposition |
|---|---|
| Logic | N/A to this checkpoint's own code (benchmark/metrics logic independently verified correct); the defect it discovered is in frozen, unmodified Logic-gate-adjacent code (`advance_time`) |
| Compatibility | PASS — no authoritative/schema change; 53/4,198/0 regression with 51/3,872/0 floor intact, independently confirmed |
| Endurance | **FAIL for the frozen fixed-tick budget** — confirmed genuine, non-benchmark-artifact failure (§8); harness itself ran a stable, zero-dropped-sample 10-minute desktop session |
| Meaning | Not exercised by this checkpoint; no human/meaning logic changed |
| Experience | Not newly exercised beyond the already-accepted Phase 1A.3 interaction surface; cosmetic-only camera tour/scripted interaction confirmed not to mutate authority |
| Scope | PASS — independently confirmed via full source reconstruction, byte-identical result |
| Explainability | Not applicable to this checkpoint |

## 13. Exact next action / optimization boundary

**Do not weaken the frozen budget, alter simulation outcomes, reduce population, or change tick size to obtain a pass.** Authorize a narrowly scoped **Phase 1A.4.1 simulation-commit performance correction** to `WorldSession.advance_time()`/`_commit_candidate()` only, with these invariants, each independently checkable against the evidence already in this package as a before-measurement:

1. **Fixed tick size unchanged** — `advance_time` continues to represent exactly one authoritative tick per call where `ticks == 1`; no batching of authoritative semantics.
2. **Exact authoritative outcomes/digests preserved** — the same `control_without_spike_snapshot_equal`-style independent-reconstruction check (§4) and the same `initial_snapshot_digest`/`final_snapshot_digest` values must still match byte-for-byte pre- and post-optimization for an identical input sequence.
3. **Event/RNG order unchanged** — `EventLedger.record_event()`'s append-order and `_world.rng.draw()` stream semantics must not be reordered or batched differently.
4. **External save/load/restore validation stays strict** — `restore_candidate()` (used for genuinely external data: loading a save file, accepting an externally supplied session) must continue to run full `Validation.valid_snapshot()` unchanged. The optimization target is specifically the **internal, same-process, tick-to-tick** re-validation inside `advance_time()`/`_commit_candidate()`, which currently re-proves historical facts that were already proven valid at the moment each event was first committed.
5. **Rollback/atomicity intact** — the candidate-then-swap pattern (building a detached `world`/`ledger`, validating, only then assigning `_world`/`_ledger`) must be preserved in whatever replaces the current full-copy mechanism; a failed tick must still leave `_world`/`_ledger` completely untouched.
6. **Population and frozen budgets unchanged** — optimize for the existing 40-villager/full-retention-ledger fixture, not a reduced one.

Concretely, the two specific costs identified in §8 are where a bounded, invariant-preserving fix is plausible without touching any of the above:
- Replace **per-tick full `_events`/`_edges` deep-copy** with a cheaper detached-candidate mechanism for the mutable *world* state only, while the already-committed, already-validated ledger history is treated as immutable and shared/appended-to rather than deep-copied wholesale every tick (e.g. copy-on-write of only the newly appended tail, or append directly to a staging buffer that is discarded on validation failure and merged on success).
- Replace **full-history re-validation inside `Schema2.valid_snapshot()`/`Human.validate()`/`Meaning.validate()`** with validation scoped to the events newly produced since the last successful commit, retaining a recorded "last validated boundary" so historical events already proven valid are never re-walked on subsequent ticks. The external/save-load path (invariant 4) is unaffected because that path has no "already validated this session" boundary to rely on and must keep validating the whole supplied snapshot.

Only after fixed-tick mean/p99 are re-measured within budget on this same harness (A/B/C/D re-run, same population, same digests) should physical mobile device evidence be collected per Document 97 and `performance/DEVICE_PROCEDURE.md`.

## 14. Renderer decision

**DEVICE GATE OPEN** (no physical evidence exists yet) **and STOP / OPTIMIZE takes precedence as the binding checkpoint blocker** (the fixed-tick failure is already dispositive and does not depend on closing the device gate first). Checkpoint verdict: **STOP / OPTIMIZE**.

## 15. Areas acceptable — do not rewrite

- `performance/benchmark.gd`'s `_timed_advance()` measurement boundary and `_after_draw()`/`_sample()` instrumentation — correctly isolates tick cost from rendering/VFX cost; preserve this when the underlying `advance_time()` path is optimized, since it is exactly what will prove the fix worked.
- `performance/bounded_metrics.gd`'s fixed-capacity, explicit-`dropped`, never-silently-truncating sample storage — correct pattern, reuse for any future benchmark instrumentation.
- `performance/representative_load.gd`'s strict presentation-only isolation (no `domain`/`app`/`advance_time`/`record_event` references, enforced by the test suite's own source-text assertion) — exactly the right boundary; preserve it even as visual fidelity increases later.
- The benchmark's dual independent-reconstruction authority check (`control_without_spike_snapshot_equal` via a second from-scratch `StartingIsland` session) — a strong, reusable pattern for proving cosmetic-only isolation; reuse it in the Phase 1A.4.1 before/after optimization evidence.
- Package/lineage/manifest integrity and patch-based scope verification — independently reconstructed and confirmed exact; no rework needed.
- `tests/phase1a4.gd`'s adversarial coverage (bounded-overflow metrics, repeated-install idempotency, shadow-policy restoration, source-text dependency assertions) — thorough and correctly scoped; extend rather than replace when optimization work adds new tests.

## Conclusion

This checkpoint is **not** accepted. The benchmark/harness is independently confirmed sound and its findings are trustworthy; the desktop FPS figure is independently confirmed unusable as a renderer-capability signal, but that limitation does not touch the separately and independently confirmed fixed-tick failure, which is real, severe, reproducible, and traced to a specific, nameable mechanism in the pre-existing `WorldSession.advance_time()`/`Validation.valid_snapshot()` path: full deep-copy and full-history re-validation of an ever-growing, never-pruned event ledger on every single tick. Recommend authorizing the narrowly scoped Phase 1A.4.1 correction in §13, re-measuring on this same harness, and only then proceeding to the still-open physical mobile device gate.
