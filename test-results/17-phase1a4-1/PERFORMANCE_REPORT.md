# Phase 1A.4.1 performance correction

**Both desktop simulation-commit gates pass. DEVICE GATE OPEN. Phase 1B remains locked.**

The before measurements are the original full Profile C results from correction basis 70ed614880e2cf32f24b52ea105c08700a25acda. After measurements use the unchanged full 600-second Profile C, real advance_time(1) boundary, same 40 villagers and retained history.

| Run | Mean ms | p99 ms | First 50 mean ms | Last 50 mean ms | Last/first | Dropped ticks |
|---|---:|---:|---:|---:|---:|---:|
| normal before | 40.8322 | 59.6250 | 25.0555 | 55.0685 | 2.1979 | 0 |
| normal after | 0.6832 | 8.6750 | 0.7790 | 0.8341 | 1.0708 | 0 |
| clean before | 39.5050 | 57.1560 | 24.4657 | 53.9853 | 2.2066 | 0 |
| clean after | 0.6998 | 8.6290 | 0.8666 | 0.7958 | 0.9182 | 0 |

Targets: mean ≤5 ms, p99 ≤10 ms, both 50-tick window means ≤5 ms, last-window mean ≤1.25 × first-window mean, zero dropped tick samples. Each after run has 600 observations. Nearest-rank p99 and all means were independently recomputed from the raw CSV.

## 5,000-tick diagnostic

First 100 mean: 0.4075 ms. Last 100 mean: 0.3504 ms. Overall mean/p99: 0.3741/4.2040 ms. OLS slope: -0.000003500 ms/tick. Pearson correlation: -0.004576. Final full-retention ledger: 445 events / 40 edges.

Consecutive 500-tick block means (ms): 0.3997, 0.3726, 0.3722, 0.3599, 0.3792, 0.3783, 0.3730, 0.3726, 0.3673, 0.3662.

The diagnostic ran only after both full gates passed. It is a non-real-time simulation diagnostic; it does not replace the rendered Profile C gate. Review the block means, window means and slope jointly: cadence produces periodic work and the first window includes initial decisions. Full final snapshot validation passed.

The measured last-100 mean is lower than the first-100 mean, the fitted slope is slightly negative, and the 500-tick block means remain stable. No obvious history-linear growth is present in this 5,000-tick diagnostic. This is finite-horizon evidence; the implementation also avoids history traversal by using immutable-prefix lookup and staged-tail validation.

## Semantic and regression evidence

The complete pre/post golden files match byte-for-byte, including all seven checkpoints and mixed registration/save/restore/continuation. Full validation passed at each checkpoint. Normal and clean regression logs preserve the 53-group/4,198-check floor and add the correction checks. Immutability attacks and failure-injection evidence are included separately.

## Scope and limitations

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

These are actual measurements on the available desktop. Hidden-window scheduling, compositor behavior and power policy are not controlled mobile laboratory conditions. No population, formula, RNG order, cadence, renderer setting or performance target was changed. No physical mobile certification was performed. This correction does not accept Phase 1A.4 or authorize Phase 1B.
