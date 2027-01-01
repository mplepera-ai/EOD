# Reproduce the first home

Run the following from the graphics worktree root at the G3 notes commit. It includes the packaging tools. Code revision `24e7a59bfeaf91a028aac42b5c5196647ad72498` has exactly the same game tree. The recorded environment was Debian 13, assertion-enabled Godot `4.7.2.stable.official.ed1daf0bf`, Forward Mobile on Mesa lavapipe, Xorg dummy, ImageMagick 7.1.1-43 and FFmpeg 7.1.5. A Vulkan display is required for the rendered checks. All test data was disposable.

## Verify pins and run the checks

```bash
set -euo pipefail
review="$PWD/notes/parallel/graphics/G3"
work=$(mktemp -d)
export XDG_DATA_HOME="$work/data" XDG_CONFIG_HOME="$work/config" XDG_CACHE_HOME="$work/cache"
code=24e7a59bfeaf91a028aac42b5c5196647ad72498
docs=4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21
git status --short --branch
git merge-base --is-ancestor "$code" HEAD
git rev-parse HEAD:game HEAD:game/prototypes/eod_visual
git show "$docs:notes/1b-gameplay-prompts/parallel/first-home.json" | \
  cmp - game/prototypes/eod_visual/construction/first-home.json
(cd "$review" && sha256sum --check SHA256SUMS)
godot --version
godot --headless --path game --quit-after 3
for test in check.gd labor/check.gd construction/check.gd; do
  godot --headless --path game --script "res://prototypes/eod_visual/$test"
done
render=(--audio-driver Dummy --disable-vsync --rendering-method mobile --rendering-driver vulkan)
godot --path game "${render[@]}" --resolution 640x360 --quit-after 6 res://prototypes/eod_visual/construction.tscn
godot --path game "${render[@]}" --resolution 1280x720 --fixed-fps 24 \
  --script "$review/../G1/control.gd" -- "$work/reference.png"
cmp "$work/reference.png" "$review/../G1/village-life.png"
```

Expected exits are zero. Inspect the log for script errors as well as the final markers. Observed counts were 1,164 G1 checks, 76,085 G2 checks and 24,953 G3 checks, all passing. Default startup and the G2 log matched the pre-edit versions. The fixed-rate Village Life control PNG matched the existing G1 evidence. The old manifests include the launcher before B was added and remain valid at their original handoff commits.

The G3 test enters through B, checks the five stage presets and camera transform, tests all 35 timber/work combinations and hides decorative layers. During 2,065 samples at 48 Hz it checks bundle visibility and attachment, the service lane, planted feet, the control tree and deterministic restoration through JSON, including repeated packets. It exercises pause, seek, the access view, light profiles, three playback rates and return to the launcher. The same mesh instances remain resident throughout. The script verifies that the fixture remains unchanged.

## Render matching evidence

Continue with the same shell variables. Keep interrupted captures separate. Restart an affected mode in a fresh folder.

```bash
mkdir -p "$work"/{small,wide,restore,frames,review}
capture_g3() {
  godot --path game "${render[@]}" --resolution "$2" \
    --script res://prototypes/eod_visual/construction/capture.gd -- "$work/$1" "$3"
}
capture_g3 small 640x360 stills
capture_g3 wide 1280x720 stills
capture_g3 restore 1280x720 restore
cmp "$work/restore/paused.png" "$work/restore/restored.png"
magick compare -metric AE "$work/restore/paused.png" "$work/restore/restored.png" null:
"$review/assemble.sh" "$work" "$work/review"
cp "$review/compare.html" "$work/review/"
capture_g3 frames 1280x720 film
"$review/assemble.sh" "$work" "$work/review" film
file="$work/review/first-home.mp4"
ffprobe -v error -select_streams v:0 -show_entries stream=width,height,duration,r_frame_rate,nb_frames "$file"
ffmpeg -v error -xerror -i "$file" -f null -
```

Expect `G3_CAPTURE_OK` for 22 stills at each resolution, 2 restore frames and 1,032 film frames. The silent H.264 film runs 43 seconds at 24 fps. Frame times are sampled explicitly. The observed absolute-error count was zero before assembly. The source PNGs also matched byte for byte. Different drivers or fonts can change pixels on another machine.

## Independent reproduction from committed sources

```bash
mkdir -p "$work/clean" "$work/clean-small"
git archive "$code" game | tar -x -C "$work/clean"
export XDG_DATA_HOME="$work/clean/data" XDG_CONFIG_HOME="$work/clean/config" XDG_CACHE_HOME="$work/clean/cache"
godot --headless --path "$work/clean/game" --script res://prototypes/eod_visual/construction/check.gd
godot --path "$work/clean/game" "${render[@]}" --resolution 640x360 \
  --script res://prototypes/eod_visual/construction/capture.gd -- "$work/clean-small" stills
for frame in "$work"/small/*.png; do
  cmp "$frame" "$work/clean-small/${frame##*/}"
done
```

The clean archive reproduced the check output and all 22 images. A separate HTML check loaded the gallery with its ten local PNGs embedded. At 1440 × 960 and 390 × 844 it exercised all five stage buttons, number keys, the lighting selectors, dragging and keyboard control. Both layouts fit without horizontal overflow.

## Findings and limits

- In the first draft a foreground pine hid the porter's hands and the neighbouring logs sat too close to the pickup position. Moving the tree and spacing the pairs 2.16 m apart fixed the view. The back gable also showed stepped gaps. Continuous triangular panels replaced the steps. Earlier captures were excluded.
- After adding finer crown detail the intermediate occupied view submitted 63,677 primitives on the lighter profile. Reducing the back rows of trees, far tufts and shore clusters brought that to 49,241 for the staged plot. This was an art iteration with geometry changes. Use the final, matched [lighting comparison](README.md#graphics-for-smaller-gpus) for the two profiles.
- Renderer counters were sampled after settling the view. Diagnostic and offline capture jobs overlapped. No timing benchmark was run. Load on small GPUs, mobile heat, power draw, sustained frame rates and selection under crowding remain unknown.
- The access plan is a visual proposal. It checks the crosswise load against the illustrated strip. It does not solve navigation or certify clearance for every body and tool. No B3 integration, real inventory transfer, occupancy award, storage migration, production save test or hardware run took place.
