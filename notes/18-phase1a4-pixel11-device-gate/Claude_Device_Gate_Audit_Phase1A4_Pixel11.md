# Echoes of Divinity — Claude Phase 1A.4 Pixel 11 Device-Gate Audit

## 1. Verdict

**Primary verdict: STOP / OPTIMIZE MOBILE CADENCE.**

| Item | Disposition |
|---|---|
| Renderer on Pixel | **PASS WITH CONSTRAINTS** — GPU/render path holds 60 Hz under the full spike; frame pacing is broken once per tick by app-layer refresh work (§5) |
| Simulation fixed-tick on Pixel | **FAIL** — p99 30.612 ms vs frozen ≤10 ms (mean 3.492 ms passes) |
| Thermal/memory | **PASS** — with disclosed evidence caveats (USB charging, no t=0 app memory baseline) |
| Interaction | **PASS** — scripted post-draw proxy p99 67.0 ms < 100 ms; manual D normal. Not a touch-to-photon measurement |
| Phase 1A.4 | **NOT ACCEPTED** |
| Phase 1B | **LOCKED** |

Do not proceed to A35-class certification yet. Authorize a narrowly scoped **Phase 1A.4.2** (§10) covering (a) the cadence-boundary tick burst and (b) the per-tick O(history) ledger copy in the presentation refresh, preceded by a timing breakdown so the correction targets measured cost rather than assumed cost.

I agree with the chief's primary disposition. This audit adds one material finding the chief review does not contain (§5), corrects the attribution of the cadence burst (§4), and records three smaller evidence corrections (§9).

## 2. Integrity and identity

- `MANIFEST_SHA256.txt`: 179/179 entries re-hashed OK; no unlisted files in the package.
- Supplied `source/` is **byte-identical** (full recursive diff, including `docs/`) to the Phase 1A.4.1 candidate tree I independently reconstructed and verified in the prior audit (`85797512…`).
- Device identity from `device.json`: Google Pixel 11, Tensor G6 (`ro.hardware=cubs`), Android 17 / API 37, 1080×2424 physical. Every profile JSON records `physical_mobile_test: true`, `rendering_method: mobile`, PowerVR CXTP-48-1536 GPU, Godot 4.7.2-stable, landscape 2424×1080, `smoke_only: false`, full durations (60.0/180.0/600.0/60.0 s), zero dropped frame/tick/input samples.
- **Limitation:** the APK is not in the package; its SHA-256 (`FA7F0DB0…2D6C1B`) and the claim that it was exported from `85797512…` are declared, not independently verifiable here. The cross-platform digest evidence below substantially mitigates this for authoritative behavior.

**Cross-platform determinism — independently confirmed and stronger than the chief reports.** Pixel initial/final snapshot digests match every desktop run I have on disk: Phase 1A.4.1 normal and clean C (initial `c9041df0…`, final `c66bfad0…` at tick 600), **and** Phase 1A.4 normal and clean A/B/C/D, which is the *pre-optimization* code. So pre-optimization x86 desktop, post-optimization x86 desktop and post-optimization ARM Android all reach byte-identical authoritative states. `control_without_spike_snapshot_equal: true` in all four Pixel profiles; `authority_unchanged: true` for A/B.

## 3. Independently recomputed statistics (raw CSV only)

All recomputed from raw CSVs with nearest-rank percentiles; every value matches the profile JSON to 1e-6.

### Frames (60 Hz display; 16.67 ms target, 33.33 ms floor)

| Profile | n | Mean | Median | p95 | p99 | Max | Eff. FPS | >33.3 ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| A | 3,595 | 16.693 | 16.683 | 18.276 | 20.260 | 33.926 | 59.91 | 1 |
| B | 10,794 | 16.677 | 16.664 | 18.648 | 19.829 | 28.115 | 59.96 | 0 |
| C | 35,171 | 17.060 | 16.684 | 18.842 | 36.378 | 53.223 | 58.62 | 479 |
| D | 3,426 | 17.513 | 16.742 | 24.833 | 33.999 | 67.635 | 57.10 | 47 |

C per-minute effective FPS: 58.90, 58.94, 58.87, 58.76, 58.77, 58.64, 58.52, 58.27, 58.30, 58.21. Worst rolling 1-second window: 57 frames. The ≥30 FPS sustained floor passes with very large margin.

### Profile C ticks (600 × `advance_time(1)`)

Mean **3.492** · median 1.315 · p95 27.243 · **p99 30.612** · max 37.592 ms.

- **Exactly 50 samples exceed 10 ms**, at 0-based CSV rows 11, 23, 35, … 599. These are precisely the calls that move the clock onto ticks 12, 24, … 600; **(row + 1) mod 12 = 0 for all 50**. (The row index itself is not divisible by 12; the chief's "indices 12, 24…" refers to the tick reached.)
- **All 50 cadence calls exceed 10 ms** (min 22.739, mean 28.054, median 27.776 ms). **No non-cadence call exceeds 3.352 ms** (mean 1.259 ms).
- Because cadence calls are 8.3% of samples, nearest-rank p99 (rank 594 of 600) is always the **7th-largest cadence tick**. On this distribution, "p99 ≤ 10 ms" is equivalent to "the 7th-slowest cadence tick ≤ 10 ms". Cadence work must shrink at least **~3.06×** on the Pixel just to meet the line, before any headroom for the slower A35 reference class.
- First cadence (tick 12, which emits all 40 initial decisions) is 37.59 ms vs 27.86 ms mean for the rest, so each emitted decision costs only ~0.2–0.25 ms on the Pixel. Steady-state cadences emit few events; the ~28 ms is fixed per-cadence work.

### Profile D

Ticks: n=170 (14 cadence boundaries), mean 2.952, p99 27.049, max 35.109 ms; exactly 14 samples exceed 10 ms. Input proxy: n=61, mean 16.683, median 15.991, p95 17.853, p99 = max 67.022 ms; none ≥ 100 ms, one > 50 ms (a `select`). All eight scripted selections resolved a villager. All eight action types exercised.

## 4. QA-01 / QA-02 / QA-03 — the p99 failure is real, deterministic and cadence-locked

**Not a target-definition misunderstanding.** Document 94 defines "Simulation tick: Mean ≤5 ms; p99 ≤10 ms for ~40-villager fixture", measured by "benchmark-specific timing around advance_time(1)". Document 71's frozen row reads "**≤ 10 ms for slice; no repeated visible hitches.**" The benchmark measures exactly that boundary (unchanged `_timed_advance()`, verified in the 1A.4 audit).

**Not instrumentation error.** The same harness, source and boundary produced matching digests on two platforms. Tick timing is independent of frame presentation. The 12-tick periodicity is exact over all 50 boundaries.

**Not thermal or OS noise.** Cadence cost is flat across the run: 2-minute block means 28.3, 28.2, 27.6, 28.8, 27.4 ms; slope −0.08 ms/min, r = −0.09. That includes the 0–120 s window, when the device was still warming. Overall thermal status was 0 in every snapshot. The desktop 1A.4.1 runs already showed the same structure at lower magnitude (cadence mean ~6.6 ms, max 13.7 ms, two samples > 10 ms); desktop p99 passed only because the 7th-largest cadence sample was 8.675 ms. My 1A.4.1 audit flagged that thin margin (F.2); this device run realizes it at a ~4.3× desktop→Pixel factor.

**QA-02 — what runs every 12th tick.** `advance_time()` uses the clock-only fast path for 11 of every 12 ticks. At the boundary it runs the full commit path. All of the following is O(population), deterministic, and has no history term:

| Stage (per cadence tick) | Source | Work |
|---|---|---|
| Before-copy | `world_session.gd` `_world.snapshot()` | Whole-world deep copy (humans + spatial + RNG + identities) |
| Detached candidate | `world.restore_validated(before)` → `HumanStore.restore_validated` | Second whole-world deep copy |
| Per villager ×40 | `human_maintenance.gd` `step()` | `read()` deep copy, `duplicate(true)`, drift, 5-band threshold check, `context_for()`, `Context.valid()`, `replace_villager()` deep copy |
| Utility ×40 | `utility_selector.gd` `select()` | Scores ~6 candidates, each building nested contribution/modifier dicts, duplicating needs/traits/context into a full `DecisionTrace`. **The trace is discarded whenever the intent is unchanged** (`decide()` lines 41–42) |
| After-copy | `_commit_tick` → `world.snapshot()` | Third whole-world deep copy |
| Incremental validation | `incremental_tick_validation.gd` | Recursive `same_data` comparison of every non-villager world key, per-villager field comparison, `Human.exact`, legacy core validation, `valid_intent` ×40, and `valid_trace` re-scoring for each new decision |

The chief attributes the burst to drift/threshold/utility work. That's part of it, but the commit/validation wrapper (three whole-world copies plus whole-world recursive compare) runs on exactly the same 1-in-12 schedule, and the evidence cannot apportion the ~28 ms between them. Rough container-allocation counts put the world copies, the per-villager copies, and the 40 discarded-or-kept trace constructions in the same order of magnitude. **No single hotspot is proven by this evidence**, which is why §10 requires a stage breakdown first.

**QA-03 — thermal.** The spikes are cadence-locked independently of thermal state. Telemetry is benign:

| Sensor | 0 s | 120 s | 300 s | 480 s | 600 s |
|---|---:|---:|---:|---:|---:|
| Overall thermal status | 0 | 0 | 0 | 0 | 0 |
| Battery (°C) | 30.6 | 31.2 | 31.7 | 32.0 | 32.2 |
| VIRTUAL-SKIN (°C) | 32.1 | 32.8 | 33.3 | 33.6 | 33.7 |
| soc_therm (°C, status) | 34.5 (1) | 37.0 (1) | 37.6 (1) | 37.7 (1) | 38.0 (1) |
| GPU (°C) | 33 | 37 | 38 | 38 | 38 |
| CPU BIG / MID (°C) | 31 / 35 | 34 / 39 | 36 / 40 | 36 / 40 | 36 / 40 |

`soc_therm` reports status 1 (LIGHT) already at t=0, before load. Temperatures plateau from ~300 s.

## 5. Additional finding — per-tick presentation hitch with O(history) growth

I replayed the `SimulationRunner` accumulator over the raw C frame intervals (1 tick per 1.0 s at 1x, ≤4 ticks/frame). It reproduces exactly 600 ticks and the reported final `pending_ticks` of 0.012068, so frame-to-tick attribution is exact.

- **All 479 C frames over 33.3 ms are the frame immediately after a tick.** The remaining 34,572 frames — full spike load plus continuous camera tour — never exceed 30.35 ms (mean 16.71, p99 20.73 ms). The renderer itself holds 60 Hz.
- Even after a *non-cadence* tick (~1.3 ms of simulation), the next frame averages 36.6 ms, i.e. it misses at least one vsync. After a cadence tick it averages 46.5 ms (≈3 vsyncs) — a visible hitch every 12 s.
- **This post-tick cost grows across the run while tick cost stays flat.** Mean frame after a non-cadence tick, per minute: 31.7, 33.3, 33.5, 35.2, 36.1, 37.4, 38.1, 39.7, 39.8, 41.3 ms. The share of non-cadence ticks that cause a missed frame rises 42% → 98%. `engine_process_ms` sampled on tick frames rises ~28 → ~40 ms.
- **Rule-outs from the per-second engine samples:** draw calls, visible objects, primitives and video memory are flat (no node/geometry leak). Viewport GPU (~10.3–10.6 ms) and viewport CPU (~1.7–2.0 ms) render times are flat. Temperatures plateau by ~300 s while the excess keeps rising. The tick itself, on the same main thread, does not slow down. That rules out CPU throttling as the explanation.
- **Cause, by source trace:** `GameplayShell.step()` calls `refresh()` after every tick that advances, and `refresh()` begins with `_session.snapshot()`. That walks the entire ledger trie, deep-copies every retained event, and rebuilds the full edge list. **No consumer uses it:** `WorldViewBuilder.build()`, `InspectionViewBuilder.build()` and `GameplayShell.tick()` read only `snapshot.world`, and nothing in `presentation/` or `app/gameplay/` references the ledger. The retained ledger grows 45 → 325 events over C (golden fixture). Post-tick excess tracks interpolated ledger size at r = 0.994 (~0.036 ms per retained event on the Pixel). Both rise with time, so this is supporting rather than conclusive; §10 requires a timing split to confirm it.
- **Why desktop never showed it:** the hidden-window desktop runs are paced at ~30.5 ms. Replaying them shows ~0 ms post-tick excess because the slack absorbs it. Only a vsync-paced physical display exposes it.
- **Status:** this is not new in 1A.4.1. `refresh()` has taken a full session snapshot since the Phase 1A.2/1A.3 presentation work, which I audited and accepted without flagging the unused ledger portion. It is outside the frozen tick-timing boundary, but it violates Document 71's "no repeated visible hitches", it makes 60 FPS unreliable (Document 94's PROCEED WITH CONSTRAINTS condition), and it grows without bound under full retention. That matters for the required 30-minute rendered test. The manual D note ("graphics may have appeared somewhat jumpy at times") is consistent with it.
- Part of the bounded component is benchmark-only: `spike.refresh_shadow_policy(host)` walks the scene tree after every tick in C/D. Its cost is flat (node counts flat) but it is charged to the same frame.

**Correction to my own Phase 1A.4.1 audit:** its 5,000-tick diagnostic grew the ledger only from ~325 events (tick 600) to 445 (tick 5,000), because event generation decelerates in this fixture. It was a weaker history-scaling stress test than its length suggested. The source-trace argument in that audit still stands, and this device evidence confirms tick cost does not grow with history.

## 6. QA-04 — Renderer on Pixel: PASS WITH CONSTRAINTS

- A and B are vsync-locked (59.91 / 59.96 FPS; medians 16.68 / 16.66 ms). Adding the full representative load (256 crops, 560 particles, 86 spike nodes, 64 shadow casters, 2 lights) costs essentially nothing on frame time at 60 Hz.
- Viewport GPU ~10.3–10.6 ms under spike load leaves ~6 ms of 60 Hz headroom on this device. The A35 class has less.
- Non-tick frames in C hold 60 Hz for ten minutes under camera tour.
- Screenshots (`C_mid.png`, `D_manual_mid.png`): coherent scene, recognizable rain/crop/sign/hut placeholders, legible card limited to whitelisted fields, selection ring, no UI overlap in landscape, overlay reading 59 FPS. These are performance-spike visuals, not final art.

**Constraints to record:** (1) post-tick main-thread refresh must be bounded and must not copy authoritative history (§5); (2) the GPU headroom figure above is Pixel-specific and must be re-established on A35-class hardware; (3) the existing spike caps (64 shadow casters, 560 particles, 256 crop instances) remain the measured envelope.

## 7. Memory

PSS 563,223 → 570,388 KB (550.0 → 557.0 MiB; the chief's "MB" figures are MiB) between 120 s and 600 s. Graphics (~367 MB GL+EGL) is flat. Growth is in native heap (+3.9 MB, matching Godot static memory +3.2 MiB in C vs flat in B), Java (+3.6 MB) and private-other (+3.5 MB). This is consistent with the full-retention ledger plus the `_completed` snapshot copy that `refresh()` retains. No leak signature; no RAM budget is defined in Documents 71/94. Caveat: the t=0 snapshot captured "No process found", so there is no in-process baseline.

## 8. Load and interaction

- **Load:** `scene_first_post_draw_ms` 1,411.9 (A, first launch), 915.0, 503.2, 499.4 ms. Engine-internal times are well under 5 s, but `launcher_to_first_post_draw_ms` is null on Android, so cold-start-to-first-frame is **not measured**. Likely passing; not evidenced.
- **Interaction:** proxy p99 67.0 ms passes the <100 ms target as a scripted-dispatch-to-post-draw proxy only. It is not physical touch-to-photon latency. Manual D is reported normal.

## 9. Evidence corrections to the chief review

1. Cadence attribution should include the commit/validation wrapper, not only maintenance (§4).
2. The per-tick presentation hitch and its growth are absent from the chief's renderer assessment (§5). Minute FPS decline is real, attributable, and not merely cosmetic.
3. "Indices 12, 24…" are ticks reached; CSV rows are 11, 23… (§3). PSS figures are MiB (§7). Load time is not measured cold-start (§8).

## 10. QA-05 / QA-06 — Next step and safe Phase 1A.4.2 boundary

**QA-05: B — authorize Phase 1A.4.2 first.** A35-class testing now would only re-measure a known failure on slower hardware. Benchmark methodology is sound; the evidence additions below fold into the 1A.4.2 rerun rather than requiring a separate correction.

**Step 0 — measure before changing (required).** Add a test-harness or benchmark-only stage profiler (no production behavior change) that times, per cadence tick on the Pixel: before-copy, candidate restore, per-villager copy/replace, `Selector.select`, threshold/emit, after-copy, and incremental validation. Separately time `GameplayShell.refresh()` substages (session snapshot, view build, `apply_view`) and benchmark-only `refresh_shadow_policy`. Optimize the measured dominant stages.

**1A.4.2a — cadence-boundary data-path optimization.** Authorized production files, only as needed:

- `app/bootstrap/world_session.gd`
- `app/bootstrap/incremental_tick_validation.gd`
- `simulation/humans/human_maintenance.gd`
- `ai/humans/utility_selector.gd`
- `domain/humans/human_store.gd`, and `domain/world/world_state.gd` only for copy-avoidance mechanics

Permitted techniques (pure algorithm/data-path, same tick, same order):

- **Eliminate redundant deep copies.** Snapshot the world once. Have the detached candidate share unchanged stores (spatial, settlements, households, memories, identities) as recursively frozen references — the same pattern already accepted for the ledger in 1A.4.1. The validator may then prove "unchanged" by reference identity instead of recursive comparison, but only for stores that are frozen and provably unaliased.
- **Collapse the three per-villager copies** into one detached working copy where aliasing is provably impossible.
- **Score-first selection.** Compute the identical integer scores and tie set for each villager. Perform the `human.utility_tiebreak` draw **exactly when `ties.size() > 1`, in the same villager order, whether or not the intent changes**. Materialize the full `DecisionTrace` only when a decision event will be emitted. The emitted trace must be byte-identical to the current `select()` output.
- **Cheaper validation of the same premises.** Every premise listed in 1A.4.1's `VALIDATION_COVERAGE.md` must still be checked. Any new shortcut (e.g. reference-identity proof of an unchanged store) needs its own adversarial fault mode added to the existing 17, with the full-validation oracle agreeing.

**1A.4.2b — presentation refresh bounded in history.** Authorized files:

- `app/gameplay/gameplay_shell.gd`
- A new read-only accessor on `WorldSession` (e.g. `world_snapshot()` returning `_world.snapshot()`)

Use it for `refresh()` and the retained `_completed`. `snapshot()`, save/load and `restore_candidate()` stay unchanged and keep full ledger fidelity. Inspection and view building already read only `world`. The 1A.3 inspection-privacy tests and production-scene tests must continue to pass unchanged.

**Prohibited (in addition to the governing list):**

- Staggering villagers across ticks or deferring any villager's maintenance to another tick.
- Background or worker-thread precomputation before the boundary. `set_action_context`, `set_human_state` and `process_human_event` can change needs, intent or context between cadences, so precomputed decisions can observe stale state.
- Caching utility results across cadences. Inputs drift every cadence by design.
- Parallel scoring with deferred RNG draws.
- Any change to `CADENCE`, `DRIFT`, bands, formulas, `ACTIONS` order, event drafts, parent ordering or the tie-break stream.
- Removing or weakening any full-validator premise or any existing test.

**Must remain byte/digest-equivalent:**

- Full snapshot material digest at **every** tick 0–600 (not only the seven golden checkpoints), plus the existing golden fixture and mixed save/restore continuation. The change sits on the decision path, so per-tick equality is the appropriate bar.
- RNG stream digest at every cadence tick; event count, final event ID and edge count at every tick.
- Pixel and desktop C/D initial/final digests unchanged from this evidence (`c9041df0…`, `c66bfad0…` at tick 600, `de2ff309…` for D at tick 170).
- Regression: 56 groups / 5,159 checks / 0 failures preserved before additive groups, in both normal and clean-export runs.

**1A.4.2 acceptance evidence (Pixel 11, then reference class):**

- C tick mean ≤ 5 ms and p99 ≤ 10 ms on the Pixel. Report the full cadence-tick distribution. Treat the 7th-largest cadence tick as the controlling statistic.
- Engineering advisory, not a budget change: aim well under 10 ms on the Pixel, since the A35 class is slower and its factor is unmeasured.
- Post-tick frames: no growth trend across minute buckets; report the share of tick-bearing frames that miss a vsync, and per-tick refresh time. Document 71's "no repeated visible hitches" is the bar.
- Evidence additions:
  - Emit a per-frame tick-count column so attribution needs no replay.
  - Capture an in-process memory baseline immediately after launch.
  - Measure cold start with `adb shell am start -W` (TotalTime/WaitTime).
  - Record power state, and add one unplugged run (e.g. wireless ADB) for thermal comparison.
  - Keep `launcher_to_first_post_draw_ms` populated or explicitly explained.
- Then run A35-class C/D. A Pixel-only pass cannot close Phase 1A.4.

## 11. Summary

The Pixel 11 run is strong evidence that the Mobile renderer, cross-platform determinism, thermal stability and the interaction path are viable. It also shows two real, explicable main-thread costs that the hidden-window desktop runs masked:

1. A deterministic ~28 ms burst every 12th tick that fails the frozen p99 budget by ~3×.
2. A once-per-tick presentation refresh that copies the entire, unused authoritative ledger, growing with play time and breaking 60 Hz pacing on most ticks.

Both are fixable without touching cadence, formulas, RNG, event order or validation strictness. Phase 1A.4 remains open, **Phase 1B remains locked**, and A35-class certification should follow a measured Phase 1A.4.2 correction.
