# Pixel 11 diagnostic handoff

> Historical record for PR head 9086146. Use the [Pass A6.2 review](pass-a6.2/README.md) and [updated diagnostic procedure](pass-a6.2/PIXEL.md) for the current candidate.

**Review only.** No physical Pixel, exposed USB bus, ADB executable or matching export templates were present. No APK or device run was produced. This short stage test needs chief review before execution. It cannot close the device gate.

## Committed benchmark

The original A6.1 and correction share these exact files.

* `project.godot` SHA-256 `641f3504a20335a3066007bf01ac3063e4b60ee73c2a0f1cf6925ec12cde56dd`. Both renderer settings select Mobile. Editor add-ons are disabled. The Android launcher scene binds a Control script that writes A/B/C/D to `user://benchmark_profile.txt` and opens the benchmark. With no user arguments the benchmark reads that file. A is the baseline, B adds representative load, C runs 1× with the camera tour, D drives scripted interactions. Durations are 60/180/600/60 seconds after 10 seconds warmup. The CLI smoke flag is only three seconds.
* `export_presets.cfg` SHA-256 `8c225d4e95a5896f89f87b8cfd0062a8eb95910a409dae239a3f9d6f84626259`. Android Benchmark Debug uses arm64-v8a, no Gradle build, package `org.echoesdivinity.rendererbench`, signing enabled, version code 3, stale name `1A4.2a-PassA3` and filename `benchmark-passa3.apk`. These bytes match the candidate. The developer's original signing material and signing identity remain unverified. Keep SDK settings, keystore, passwords and credentials outside Git. Resolve the launcher, editor settings and stale labels separately before any production merge.

## Disposable diagnostic

From the review branch, use a new directory outside the repository.

```bash
python3 audit/mobile/pixel.py ../pixel-66fc1a8 > ../pixel-files.sha256
cmp ../pixel-files.sha256 audit/mobile/pixel.sha256
(cd ../pixel-66fc1a8 && sha256sum -c ../pixel-files.sha256)
godot --headless --path ../pixel-66fc1a8 --script "$PWD/audit/mobile/pixel_check.gd" --quit-after 600
```

The [69-file project manifest](pixel.sha256) hashes to `3ed75825c5d1de465bf741099180751b3521ad65eaeb251f694744c681474297` with LF. The builder checks the 95 source files, omits tests and non-runtime helpers, relabels the preset and launches the benchmark scene directly. It forces Profile C, records 16 bounded cadence rows at most, stops on reaching 156 ticks and marks the output smoke-only. The original simulation and runner are unchanged. The [headless check](results/pixel-preflight.txt) loaded the scene and independently reproduced the expected 13 rows and benchmark digest. Rendering, touch, export and the displayed run remain untested.

1. After authorization, use Godot 4.7.2 stable with matching Android templates, SDK/JDK and a local debug keystore. Export **Android Benchmark Debug** from the disposable project. Record the toolchain, manifest hash, actual APK SHA-256, version, signing certificate fingerprint and install time. Use the authorized Pixel 11 with compatible signing. Preserve previous results before installation. Stop on a signing conflict.
2. Match the previous native landscape 2424×1080, 60 Hz, Battery Saver off, normal room temperature, USB power recorded. Record model, SoC, OS/API, ambient conditions, charge and temperature. Close unrelated heavy apps. Start logcat and capture battery, thermalservice and process meminfo at launch, 120 seconds and finish. Launch the diagnostic with no arguments. Allow 10 seconds warmup and approximately 156 seconds of measured runtime. Retain all hitches. Repeat under comparable starting conditions and archive each run separately.
3. After completion pull only benchmark outputs, for example `adb -s "$SERIAL" exec-out run-as org.echoesdivinity.rendererbench tar -cf - files/benchmark > run01.tar`. Preserve C.json, C.png and C frame/tick/input CSVs plus telemetry, device metadata and logcat. Verify the diagnostic label, Mobile, population 40, final tick 156, zero dropped samples, 156 tick rows, 13 stage rows, true control equality and final digest `381ff58f17606118b7854a46d991d9a32da1d43ba9d6742851ca1b48acdac621`. This benchmark uses sorted JSON, distinct from the canonical save codec. Flag any deviation.
4. Report raw tick mean/p95/p99/max, tick 12 separately, eleven event-free boundaries and tick 144. Compare construction, maintenance and validation/commit against the A5 stage review. This smoke never reaches the corrected 192/276 cases. Discuss a longer diagnostic separately if needed. Return the evidence to the chief before Pass B.

The later formal gate requires the unshortened profiles and full device procedure in governance 94/97 and `game/performance/DEVICE_PROCEDURE.md`. Its 600-second helper is inappropriate for this short run. Preserve ten-minute C telemetry at 0/2/5/8/10 minutes, screenshots, frame/input data, manual interaction notes, deterministic control and load timing. Frozen targets include mean tick ≤5 ms, p99 ≤10 ms, 60 FPS target, sustained 30 FPS floor, input proxy <100 ms and load ≤5 s. Reference-class certification and Phase 1B remain blocked.
