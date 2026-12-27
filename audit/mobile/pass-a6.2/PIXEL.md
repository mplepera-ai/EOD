# Pixel 11 handoff for independent review

**Wait for chief authorization before running on a device.** First review C156. Treat C288 as an optional separate run. Keep the resulting measurements separate. Neither run qualifies as the full device gate.

## Candidate and workloads

Both projects derive from `4a0ef3c6bdcbc3ab768f3c8957b27c1274c3a514` with the [source manifest](SOURCE_MANIFEST.sha256) SHA-256 `476abe19047b6e0d5143e4981302a18ffe4437a152a6baf068632094a6c02893`. The project manifests below cover the 68 pre-import files in each disposable project. The SHA-256 values identify the LF manifest bytes. Sorted benchmark JSON and the tagged save codec use different encodings.

| Project | Successful ticks | Stage rows and capacity | Sorted JSON snapshot SHA-256 |
|---|---:|---:|---|
| A6.2-4a0ef3c-C156 | 156 | 13 | `381ff58f17606118b7854a46d991d9a32da1d43ba9d6742851ca1b48acdac621` |
| A6.2-4a0ef3c-C288 | 288 | 24 | `be5af9cfbd72d286c4e212203a550091d0dd057ffcf27d3707030ece14a95ffc` |

* [C156 manifest](C156.sha256) SHA-256 `e66e72d7a31c179d8e0b3773223b5a8b0829ac7356361c2ac47ea9d30802a5c5`
* [C288 manifest](C288.sha256) SHA-256 `10687849b9e2601f57017f0436e8febec34f086f0052b886b09fb8abe08e4e10`

The builder directs the disposable project to the benchmark scene and forces Profile C. It retains the 40-villager island, Mobile renderer, spike load, camera tour, 10 s warmup, 1× rate and four-tick frame cap. Every real frame interval enters the frame metrics. The generated runner stops consuming pending time at its successful callback budget. The driver records only successful ticks and exposes residual time as `runner.pending_ticks`. It refuses to finish successfully on advance or refresh failure, sample loss, inconsistent counts, digest mismatch or a failed control. It marks both workloads smoke-only. The production scheduler, 600 s profile, launcher and export settings remain unchanged.

## Build and check

Run from the review checkout. For a supplied ZIP, extract to a fresh directory, use its `project` directory and invoke its bundled `scripts/preflight.py` with the corresponding tick count. Run before editor import. Use Godot `4.7.2.stable.official.ed1daf0bf` with Python 3.12. Choose new output directories.

```bash
D=audit/mobile/pass-a6.2
for n in 156 288; do
  python3 "$D/scripts/pixel.py" "../C$n" "$n" > "../C$n.sha256"
  cmp "../C$n.sha256" "$D/C$n.sha256"
  python3 "$D/scripts/preflight.py" "../C$n" "$n" --suite
done
```

Require wrapper exit 0 and one final `A62_PREFLIGHT_OK`. Use `--engine PATH` for another path to this exact version. The Python deadline defaults to 240 s. Never infer success from an editor process exit alone. The headless suite exercises the generated driver frame adapter and callback, bounded runner, production host/coordinator, UI refresh, spike and separate control. It does not exercise GPU rendering, Android packaging, file export or physical display timing.

The [environment check](results/environment.txt) found an OpenJDK 21 runtime but no javac, Android SDK tools, ADB, matching Android debug template or exposed USB bus. Debug signing identity is unverified. On the authorized build host install matching templates and configure the supported JDK, Android SDK, platform/build tools, ADB and local debug signing in Godot. Use **Android Benchmark Debug** for arm64-v8a, package `org.echoesdivinity.rendererbench`, non-Gradle export. Codes 6356 and 6488 identify the workloads. No custom runtime permissions are requested in the preset. Use app-private storage and authorized debug ADB access. Confirm actual APK permissions and debug status via `aapt dump badging` and `aapt dump permissions`. Verify the signature with `apksigner verify --print-certs`. Record tool versions, certificate fingerprint and APK SHA-256. Keep all private signing material and machine settings outside Git. No APK was built here.

## Authorized operator procedure

1. Preserve earlier results before installing. Use compatible signing, C156 before C288, and stop on a signing or downgrade conflict. Confirm the named device with `adb -s "$SERIAL" get-state`. Match the prior Pixel 11 at native 2424×1080 landscape, 60 Hz, Battery Saver off, normal idle temperature. Record model, SoC, OS/API, ambient conditions, battery, USB power and display mode. Close heavy background apps and log each run separately.
2. Start logcat and record battery, thermal status and process memory near launch, 120 s and finish, also at 240 s for C288. Use `adb -s "$SERIAL" shell dumpsys` with `battery`, `thermalservice` and `meminfo org.echoesdivinity.rendererbench` respectively. Capture the final in-process sample before exit. The existing capture_android.py waits 600 s and pulls all files, so reserve it for the formal procedure.
3. Launch the app without arguments. Do not interact. Preserve hitches and pending time. Wait for BENCH_COMPLETE and confirm logcat has no errors. Archive fresh outputs immediately after each run. For C156, use `adb -s "$SERIAL" exec-out run-as org.echoesdivinity.rendererbench tar -cf - files/benchmark/A6.2-4a0ef3c-C156 > C156-run01.tar`. Substitute C288 in both paths for the longer project. Check the archive before another run. The app path is `user://benchmark/<identifier>/`.
4. Preserve C.json, C.png, frame/tick/input CSVs, logcat, timestamps, APK identity, telemetry and metadata. Verify tag, workload, Mobile, device, 40 villagers, no dropped samples, exact counts, ordered 12-tick rows, control equality, final digest, successful runner and valid pending time. Flag stale artifacts or failed checks. Recompute nearest-rank percentiles from full raw CSVs. Separate first decision (12), ordinary and thresholds (144, plus 192 and 276 on C288). The fixture's later thresholds exercise existing actors, not the injected mixed-event cases.
5. Return the evidence for independent chief review. Compare C156 to A5's 1.645 ms mean, 12.600 p95, 16.409 p99 and 29.861 maximum. The 1A.4.1 full Pixel run was 3.492 ms mean, 30.612 p99, 37.592 maximum, with all 50 over-budget ticks on maintenance boundaries. Prior USB charging matters for thermal comparison.

The later formal decision requires the original full profiles, ten-minute C telemetry, manual and scripted D evidence and independent authorization. Governance 94/97 retain mean simulation ≤5 ms and p99 ≤10 ms, 60 FPS target, sustained 30 FPS minimum, input proxy <100 ms and load ≤5 s. A smoke cannot authorize Pass B, 1A.4.2b or 1B.
