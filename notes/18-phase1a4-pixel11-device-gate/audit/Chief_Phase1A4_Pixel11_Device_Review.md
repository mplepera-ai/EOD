# Echoes of Divinity — Phase 1A.4 Pixel 11 Physical Device Chief Review

## Disposition

**STOP / OPTIMIZE MOBILE CADENCE. Phase 1A.4 remains open. Phase 1B remains locked.**

The Pixel 11 run strongly validates the renderer, thermal stability, interaction path, and deterministic mobile execution, but the authoritative fixed-tick **p99 fails the frozen <=10 ms target**. This is not random noise: every tick over 10 ms is exactly a `Config.CADENCE = 12` boundary.

Phase 1A.4.1 remains accepted as the correction that removed O(history) growth. This device run has exposed a separate target-hardware burst-cost issue at the scheduled human-maintenance boundary.

## Device / build

- Device: Google Pixel 11
- SoC: Tensor G6
- Android: 17 / API 37
- Render resolution: 2424 x 1080 landscape
- Godot: 4.7.2 stable
- Renderer: Mobile
- Source identity: `85797512ffd7219bbfdb0e5f8c8567a102c3a542`
- APK SHA-256: `FA7F0DB061EF0C558C605F5BCF208FBBA8ADD409233CE69B4EE0A01F0F2D6C1B`
- Test setting: 60 Hz; Battery Saver off
- USB power remained connected for ADB telemetry and the battery charged during C.

## Independently recomputed benchmark results

| Profile | Effective FPS | Frame mean | Frame p95 | Frame p99 | Tick mean | Tick p99 | Input p99 |
|---|---:|---:|---:|---:|---:|---:|---:|
| A | 59.91 | 16.69 ms | 18.28 | 20.26 | n/a | n/a | n/a |
| B | 59.96 | 16.68 ms | 18.65 | 19.83 | n/a | n/a | n/a |
| C | 58.62 | 17.06 ms | 18.84 | 36.38 | **3.49 ms** | **30.61 ms FAIL** | n/a |
| D | 57.10 | 17.51 ms | 24.83 | 34.00 | 2.95 ms | 27.05 ms | **67.02 ms PASS** |

Frozen key targets:
- primary renderer target: 60 FPS;
- hard sustained floor: 30 FPS;
- authoritative tick mean <=5 ms and p99 <=10 ms for ~40 villagers;
- interaction-response proxy <100 ms;
- initial load <=5 seconds.

### Renderer

Profiles A and B are essentially locked at 60 FPS. Profile C sustains **58.62 FPS across ten minutes**, with minute-average FPS declining only from 58.90 to 58.21. The renderer therefore has large margin over the hard 30-FPS floor on the Pixel 11.

Viewport GPU samples are generally around 9–10 ms, leaving meaningful headroom inside a 16.67-ms 60-Hz frame.

### Fixed-tick blocker

Profile C raw tick evidence:
- 600 measured authoritative `WorldSession.advance_time(1)` calls;
- mean 3.492 ms — PASS;
- p99 30.612 ms — **FAIL**;
- max 37.592 ms.

Exactly **50 / 600** ticks exceed 10 ms.
Their indices are exactly 12, 24, 36, ... 600. **Every over-budget tick is a cadence boundary and no non-cadence tick exceeds 10 ms.**

- cadence-boundary mean: 28.054 ms;
- cadence-boundary median: 27.779 ms;
- cadence-boundary range: 22.739–37.592 ms;
- non-cadence mean: 1.259 ms;
- non-cadence max: 3.352 ms.

Source trace confirms `human_config.gd` defines `CADENCE = 12`; `WorldSession.advance_time()` takes the maintenance path at that boundary, and `HumanMaintenance.step()` iterates the complete ordered villager list, performing drift/threshold/utility work for all 40 villagers in one authoritative tick.

This is a deterministic burst-cost issue, not the former O(history) defect and not a thermal trend.

### Thermal and memory

Android overall `Thermal Status` remains **0** at all 0/2/5/8/10-minute samples. No platform thermal-status escalation is observed.

Battery temperature rises from about 30.6 C to 32.2 C.
Virtual skin rises from about 32.1 C to 33.7 C.
GPU reaches about 38 C.
SoC sensor is about 38.0 C at 10 minutes.

From the first in-process memory sample (120 s) to 600 s, PSS rises only from about 550.0 MB to 557.0 MB, with graphics memory effectively flat. No runaway memory trend is evident.

USB power is true throughout C; battery level rises from 87% to 88%. This condition must be disclosed when comparing thermals.

### Interaction

Profile D post-draw input proxy p99 is 67.02 ms, below the <100-ms target. Manual D testing was reported NORMAL: camera/selection/time controls responded, with only possible transient jumpiness while the scripted benchmark changed modes.

### Determinism / authority

Mobile Profile C begins and ends with the exact same authoritative snapshot digests as the accepted desktop Phase 1A.4.1 benchmark:
- initial digest: `c9041df04b581aa7e377ebaafd2353cacdd417d477c0ec623e81b062f91f47d4`;
- final digest: `c66bfad0b1356ef382c2de6da8f2b0a32f5c9d81793dbbcc8d81de6d65fb9c85`;
- final tick: 600;
- `control_without_spike_snapshot_equal = true`.

This is strong cross-platform deterministic-equivalence evidence.

### Visual evidence

The Pixel screenshots show the intended Phase 1A.4 representative spike load and readable controls/card. These are performance-spike visuals, not final game art.

## Chief conclusion

The **renderer side of the Pixel 11 test passes** and the physical run provides strong positive evidence for Mobile renderer viability, thermal stability, bounded memory, interaction response, and cross-platform deterministic outcomes.

However, the complete Phase 1A.4 device gate **cannot pass** because the fixed-tick p99 target fails at every 12-tick human-maintenance boundary. Since a newer Pixel already records ~28-ms cadence work, testing an A35-class device now would add little value and is likely to worsen this blocker.

Do not begin the A35/reference-class certification and do not begin Phase 1B.

Independent audit should determine whether to authorize a narrow **Phase 1A.4.2 mobile cadence-boundary performance correction** and define how to reduce the burst without changing cadence semantics, RNG/event order, deterministic outputs, or human-simulation behavior.
