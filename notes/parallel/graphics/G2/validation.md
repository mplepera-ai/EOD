# Reproduce G2

Use the root of the graphics worktree at the G2 notes commit. The tested source is `ed00d57a7190078d33b0044b066f104aae66d37f`. The notes-only commit adds the evidence and packaging scripts. Use assertion-enabled Godot `4.7.2.stable.official.ed1daf0bf` and a Vulkan display for rendered checks. Desktop captures here used Debian 13, Forward Mobile, Mesa lavapipe on Xorg dummy, FFmpeg 7.1.5, ImageMagick 7.1.1-43 and installed Noto fonts. The tests and captures overlapped on the same CPU. These are functional checks only.

## Source and startup

```bash
set -euo pipefail
review="$PWD/notes/parallel/graphics/G2"
work=$(mktemp -d)
export XDG_DATA_HOME="$work/data" XDG_CACHE_HOME="$work/cache" XDG_CONFIG_HOME="$work/config"
git status --short --branch
git merge-base --is-ancestor ed00d57a7190078d33b0044b066f104aae66d37f HEAD
git rev-parse HEAD:game HEAD:game/prototypes/eod_visual
(cd "$review" && sha256sum --check SHA256SUMS)
godot --version
godot --headless --path game --quit-after 3
godot --headless --path game --script res://prototypes/eod_visual/check.gd
godot --headless --path game --script res://prototypes/eod_visual/labor/check.gd
render=(--audio-driver Dummy --disable-vsync --rendering-method mobile --rendering-driver vulkan)
godot --path game "${render[@]}" --resolution 640x360 --quit-after 6 res://prototypes/eod_visual/labor.tscn
godot --path game "${render[@]}" --resolution 1280x720 --fixed-fps 24 \
  --script "$review/../G1/control.gd" -- "$work/reference.png"
cmp "$work/reference.png" "$review/../G1/village-life.png"
```

Expected and observed exits were zero. Check stderr and completion markers even on a successful exit. Default headless output matched the pre-edit run. The fixed-rate Village Life frame matched the G1 reference byte for byte. The G1 test still passed 1,164 checks. The historical G1 manifest includes `showcase.gd` before the new L shortcut. Verify it against its own handoff commit `2093d94fd96f08cc076ec676a6c8bd6d7ed5b5bc`. No G1 evidence or tests were edited.

The G2 test entered through L, returned through Tab, and passed 76,085 checks twice. A clean `git archive` of the code commit repeated the same output and all 20 frames at 640 × 360 matched. Tests cover 501 samples per action, both tools at impact, loop seams, one-shot holds, equal elapsed times at 30/60/144 updates per second, grip targets, track distances, stationary cargo, camera containment, pause, scrubbing and fallback actions. A 120 Hz sweep measured 3,354 consecutive planted-foot pairs. Maximum drift was 0.00000394 m or less. Maximum hand-to-target error was below 0.00000007 m. Pose markers either side of each action change differed by less than 0.000046 m across a 20 μs window. These measurements use pivots and link geometry. They cannot establish full mesh clearance, human interpretation or animation quality at every angle.

## V1 source

The supplying branch is `prototype/living-village-ai`. Reproduction requires the following two Git objects locally. Playback is self-contained. No network or runtime connection to the supplying branch is used.

```bash
code=d4a869569ff9b829e7b3600c3c8ee82c15d8cde2
notes=7b96eb8b3472c5b00e53ca0d7a4bf6a14c26632e
git merge-base --is-ancestor "$code" "$notes"
mkdir -p "$work/v1" "$work/raw"
git archive "$code" game | tar -x -C "$work/v1"
godot --headless --path "$work/v1/game" --script res://prototypes/eod_agents/probe.gd -- "$work/raw"
for ext in csv json; do
  git show "$notes:notes/parallel/villagers/v1/quiet.$ext.gz" | gzip -dc | cmp - "$work/raw/quiet.$ext"
done
python3 "$review/verify_trace.py"
```

The probe exited 0 with `V1_PROBE_OK`. Both files matched. The Python verifier checks published compressed hashes, job identity, path continuity, load flags and the exact subset committed as `motion.json`. Expect `G2_TRACE_OK`. This verifies the source of the motion only. The water job has a different destination, purpose and schedule. The [staged delivery](README.md#what-is-staged) makes no job decision.

## Captures and media

Continue with the same shell variables. Use clean output directories on a retry.

```bash
mkdir -p "$work"/{actions,poses,delivery,small,wide,review}
capture_g2() {
  godot --path game "${render[@]}" --resolution "$2" \
    --script res://prototypes/eod_visual/labor/capture.gd -- "$work/$1" "$3"
}
capture_g2 actions 320x320 cycles
capture_g2 poses 400x400 poses
capture_g2 small 640x360 shots
capture_g2 wide 1280x720 shots
capture_g2 delivery 1280x720 film
for mode in actions scales film; do
  "$review/assemble.sh" "$mode" "$work" "$work/review"
done
for name in actions delivery; do
  file="$work/review/$name.mp4"
  ffprobe -v error -select_streams v:0 -show_entries stream=width,height,duration,r_frame_rate,nb_frames "$file"
  ffmpeg -v error -xerror -i "$file" -f null -
done
```

Look for `G2_CAPTURE_OK` with 960 single-action frames, 20 isolated poses, 20 shots per native size and 504 delivery frames. Frame times derive from index divided by 24. The action grid is 1680 × 944 for 96 frames. The delivery is 1280 × 720 for 504 frames. Both are silent 24 fps H.264. Pixel hashes identify this capture set. Other drivers and fonts may produce different pixels. The two camera presets showed 135 close and 299 play draw calls at the sampled endpoint. No hardware timings, endurance, crowd tests, integration, save migration or wider regression suite were run.

## Recovery record

1. Foreground foliage initially hid the approaching porter's feet. The revised angle and path keep both workers visible at the start. The fixed village views preserve G1's camera.
2. A draft constant attempted a runtime normalization and failed to parse. Both affected capture processes were stopped before writing frames. The fixed direction uses a numeric unit vector, verified by the test. All published captures started fresh.
3. Three loop tests initially compared arrays of floating-point points for bitwise equality. Measuring vector distance showed sub-picometre differences at the cycle endpoints. The motion test now uses the same 0.00002 m tolerance as the limb checks and reports the residual. Seek comparisons at identical times still require exact equality. See [the run record](observations.txt).
