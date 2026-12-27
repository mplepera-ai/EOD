# Phase 1A.4 performance decision

**Technical recommendation: STOP / OPTIMIZE. DEVICE GATE OPEN.** Do not begin Phase 1B. This is a measured candidate, not Phase 1A.4 acceptance.

The final full-duration normal and fresh clean-export runs use the same accepted production shell, 40 villagers / three objects, deterministic seeds, Godot 4.7.2 Mobile and identical source bytes. They ran sequentially on the available desktop, with ten seconds of warm-up before each profile. No physical mobile device was tested.

## Full desktop results

| Run | Profile / seconds | Effective FPS | Frame median / p95 / p99 ms | Tick mean / p99 ms | Scripted input p99 ms | Launcher to first post-draw ms |
|---|---|---:|---|---|---:|---:|
| normal | A / 60.02 | 32.72 | 30.54 / 31.38 / 31.80 | unavailable / unavailable | unavailable | 3370.00 |
| normal | B / 180.00 | 32.74 | 30.53 / 31.40 / 31.81 | unavailable / unavailable | unavailable | 1993.00 |
| normal | C / 600.02 | 32.75 | 30.52 / 31.56 / 54.05 | 40.83 / 59.62 | unavailable | 1659.00 |
| normal | D / 60.03 | 32.75 | 30.54 / 33.15 / 38.20 | 28.15 / 39.23 | 31.99 | 1594.00 |
| clean | A / 60.01 | 32.74 | 30.54 / 31.31 / 31.62 | unavailable / unavailable | unavailable | 3204.00 |
| clean | B / 180.00 | 32.74 | 30.53 / 31.31 / 31.64 | unavailable / unavailable | unavailable | 1875.00 |
| clean | C / 600.02 | 32.75 | 30.53 / 31.51 / 52.13 | 39.50 / 57.16 | unavailable | 1582.00 |
| clean | D / 60.02 | 32.77 | 30.51 / 32.27 / 36.75 | 27.01 / 33.60 | 31.66 | 1559.00 |

A is the accepted shell, B adds the representative load, C adds the camera tour plus 1x fixed ticks for ten minutes, and D exercises production interaction/time-control paths under load. A/B have no tick samples because they are paused; their null values are not zero-cost claims.

## Decision basis

The measured fixed-tick path exceeds the frozen mean <=5 ms and p99 <=10 ms targets. The 60 FPS / 16.67 ms target is also not established by these desktop runs. Desktop frame measurements cannot establish the sustained >=30 FPS / <=33.3 ms physical mobile proceed floor. Keep feature/art expansion and Phase 1B stopped pending profiling and approved optimization followed by remeasurement. Do not alter authoritative work, reduce population or raise budgets to obtain a pass.

No production optimization was applied. The representative spike starts with an explicit 64-caster / two-light policy; baseline A preserves the accepted shell settings. Thus A/B comparison includes the intended spike shadow policy as well as added geometry/VFX, and is not evidence of a separately measured optimization. Any further optimization must retain this evidence as its before-measurement.

## Hardware and measurement limits

{
  "cpu": "AMD Ryzen 7 7730U with Radeon Graphics",
  "device_model": "Dell 15 DC15255",
  "engine": "4.7.2-stable (official)",
  "gpu": "AMD Radeon (TM) Graphics",
  "gpu_vendor": "AMD",
  "os": "Windows",
  "os_version": "10.0.26200",
  "physical_mobile_test": false,
  "rendering_method": "mobile",
  "resolution": [
    1280,
    900
  ]
}

Desktop windows were launched hidden by the automated harness. Foreground/window-compositor behavior, other machine activity and power policy were not controlled as a reference-device laboratory test. These numbers are real harness measurements on the available machine, not predictions for Galaxy A35 or iPhone 13 hardware.

Frame CSVs are actual monotonic process-callback intervals after warm-up. Effective FPS is 1000 / mean interval; percentiles use nearest rank and were independently recomputed from every bounded raw CSV. All buffers report zero dropped observations. The 120 FPS ceiling is declared in the configuration, above the 60 FPS target. Captures occur before timed sampling to avoid screenshot readback contaminating measured frames.

CPU viewport-render and GPU viewport-render timings are available Godot monitor stages in milliseconds, not a synthesized total CPU frame. Engine process time is retained separately in the raw one-second records. Zero/unavailable viewport timing is recorded as null. Definitions: [Godot RenderingServer timing API](https://docs.godotengine.org/en/stable/classes/class_renderingserver.html#class-renderingserver-method-viewport-get-measured-render-time-cpu).

Input-to-post-draw is a deterministic scripted engine response proxy. It does not measure physical touch-to-photon latency or certify perceived responsiveness. Load timing reports both scene construction and launcher-wall-time to the first post-draw callback; physical display latency remains unmeasured. Process RSS/private bytes come from Windows process counters sampled every five seconds, separately from Godot static/video memory.

## Sustained and memory timeline

| Run | C one-minute effective FPS, minutes 1–10 | RSS start / end / max MiB | Static-memory start / end MiB |
|---|---|---|---|
| normal | 32.73, 32.75, 32.72, 32.75, 32.75, 32.75, 32.77, 32.77, 32.75, 32.77 | 7.2 / 7.1 / 7.2 | 50.5 / 53.6 |
| clean | 32.73, 32.75, 32.73, 32.73, 32.75, 32.73, 32.75, 32.77, 32.75, 32.77 | 7.2 / 7.1 / 7.2 | 50.5 / 53.6 |

These are desktop memory/frame trends, not thermal measurements. Memory includes the bounded sampler plus accepted authoritative simulation/ledger growth and rendering allocations; ten minutes alone cannot establish absence of all future leaks. No temperature or mobile thermal state was synthesized.

## Available rendering counters

| Run/profile | Viewport CPU mean / p95 ms | GPU mean / p95 ms | Draw calls min–max | Visible objects min–max | Primitives min–max |
|---|---|---|---|---|---|
| normal/A | 0.446 / 0.576 | 1.534 / 1.939 | 349–349 | 459–464 | 30458–30468 |
| normal/B | 0.447 / 0.708 | 1.663 / 2.193 | 325–325 | 436–440 | 45724–45732 |
| normal/C | 0.399 / 0.636 | 1.756 / 2.163 | 265–329 | 374–440 | 41000–46092 |
| normal/D | 0.403 / 0.667 | 1.625 / 1.958 | 253–325 | 364–598 | 40680–45732 |
| clean/A | 0.449 / 0.642 | 1.509 / 1.950 | 349–349 | 459–464 | 30458–30468 |
| clean/B | 0.421 / 0.594 | 1.633 / 2.012 | 325–325 | 436–440 | 45724–45732 |
| clean/C | 0.389 / 0.579 | 1.561 / 1.982 | 265–329 | 374–440 | 41000–46092 |
| clean/D | 0.381 / 0.495 | 1.576 / 2.029 | 253–325 | 364–598 | 40680–45732 |

## Device gate and next required evidence

DEVICE GATE OPEN: no physical reference-class device was tested. ADB/Java were not on PATH, the checked default Android SDK and Godot 4.7.2 export-template directories were absent, and WMI hardware queries were denied. Engine-reported hardware metadata is preserved above. An Android-debug export preparation helper creates an equivalent standalone runnable benchmark project with a preset; no APK or iOS build is falsely claimed.

Use `performance/DEVICE_PROCEDURE.md`, `prepare_mobile.py` and `capture_android.py`. The procedure records actual device/SoC/OS/resolution and thermal/battery/memory at 0, 2, 5, 8 and 10 minutes. Obtain physical reference-class C and D evidence, profile the failing tick/response stages within separately approved scope, remeasure against unchanged targets, then seek chief-developer acceptance. Phase 1B has not begun.
