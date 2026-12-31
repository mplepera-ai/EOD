# Reproduce G1

Use the root of the graphics worktree at the tested game revision or its notes-only successor. A normal assertion-enabled Godot 4.7.2 build is required. Captures require a Vulkan display. The checks use no sound. Keep the output outside the repository in a fresh disposable directory.

## Checks and captures

```bash
set -eu
review="$PWD/notes/parallel/graphics/G1"
work=$(mktemp -d "$PWD/../g1-review.XXXXXX")
export XDG_DATA_HOME="$work/data" XDG_CACHE_HOME="$work/cache" XDG_CONFIG_HOME="$work/config"
mkdir -p "$work/stills" "$work/frames" "$work/review"
godot --version
godot --headless --path game --quit-after 3
godot --headless --path game --script res://prototypes/eod_visual/check.gd
godot --headless --path game --quit-after 5 res://prototypes/eod_visual/showcase.tscn
render=(--audio-driver Dummy --disable-vsync --rendering-method mobile --rendering-driver vulkan)
godot --path game "${render[@]}" --resolution 640x360 --quit-after 6 res://prototypes/eod_visual/showcase.tscn
godot --path game "${render[@]}" --resolution 1280x720 --fixed-fps 24 \
  --script "$review/control.gd" -- "$work/review/village-life.png"
for size in 640x360 1280x720; do
  godot --path game "${render[@]}" --resolution "$size" \
    --script res://prototypes/eod_visual/capture.gd -- "$work/stills" stills
done
godot --path game "${render[@]}" --resolution 960x540 \
  --script res://prototypes/eod_visual/capture.gd -- "$work/frames" orbit
"$review/assemble.sh" stills "$work/stills" "$work/review"
"$review/assemble.sh" orbit "$work/frames" "$work/review"
cp "$review/compare.html" "$work/review/"
ffprobe -v error -select_streams v:0 -show_entries stream=width,height,duration,r_frame_rate,nb_frames "$work/review/orbit.mp4"
ffmpeg -v error -xerror -i "$work/review/orbit.mp4" -f null -
(cd "$review" && sha256sum --check SHA256SUMS)
```

Check the console for errors and the completion markers even after exit 0. Do not combine interrupted frames with an old run. Use a new directory for a retry. Captures explicitly sample scene time at frame index divided by 24. The encoded frame rate is independent of rendering speed.

## Observations

- The pin and graphics worktree both started the configured default scene and exited 0 after three headless frames. Startup output matched. The prototype also started directly in headless and Mobile modes with exit 0.
- The headless fixture returned 1,164 checks and zero failures on two runs. It checks the opening camera and light, all 296 planting transforms, freeze, reset, switch, time, actor transforms and root separation at 384 matched times. It does not test collisions with every prop, precise grip contact or production foot planting.
- The separate Village Life control uses its original scene with the main game process stopped. A variable-frame comparison differed by five pixels in the windmill region. The inherited valley still advances the rotor by delta. To compare identical time, run the same control with `--fixed-fps 24` using the parent checkout's game directory and again on the candidate. The 1280 × 720 PNGs matched byte for byte. The parent image is preserved as `village-life.png`.
- Both native sizes rendered through Mobile. All eight frames across 360p and 720p matched a second run byte for byte. The four large labelled PNGs each retained all 1280 × 720 source pixels, verified with ImageMagick absolute-error comparison after removing the separate header. SHA-256 identifies this capture set. Driver or font differences may change pixels elsewhere.
- Scripted Chromium checks at 1440 × 960 and 390 × 844 exercised the self-contained review page, including the slider, keyboard, A/B, split and all three sizes. The managed browser blocked direct file navigation. The same HTML was tested in memory. The PNG sheet works without JavaScript.
- Short functional checks overlapped offline frame rendering on the same host. No benchmark, endurance, gameplay integration, device certification or full inherited regression suite was requested or run.

## Recovery record

The first Vulkan probe used Chromium's SwiftShader and fell back to Compatibility because it lacked the Xlib surface extension. Those results were discarded. The host had Xorg with the dummy driver, but no system Vulkan ICD for this display. For the review only, the matching Debian Mesa Vulkan 25.0.7-2+deb13u1 driver was extracted into a disposable user directory and selected through `VK_DRIVER_FILES` and `LD_LIBRARY_PATH`. All review media use Forward Mobile on lavapipe. No runtime dependency or project renderer setting changed.

The initial script parse rejected six inferred vector expressions with untyped loop variables. Typed loop counters fixed them. That failed run still printed the completion marker, so the capture now asserts successful scene construction as well. The original failure excerpts are retained in [observations](observations.txt).
