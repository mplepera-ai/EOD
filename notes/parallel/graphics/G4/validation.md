# Reproducing the village review

Run these commands at the graphics worktree root on the notes revision. Its game tree is identical to code commit `97130f0057352f47ebb8bf6ab61485330bebbc62`. Use an assertion-enabled Godot 4.7.2 and a working Vulkan display. This run used Debian 13, Godot `4.7.2.stable.official.ed1daf0bf`, Xorg dummy, Vulkan Forward Mobile via Mesa lavapipe (llvmpipe, LLVM 19.1.7), ImageMagick 7.1.1-43, FFmpeg 7.1.5 and installed Noto Sans and Serif. All game data went to disposable test homes. No owner saves were opened.

## Inputs and functional checks

```bash
set -euo pipefail
code=97130f0057352f47ebb8bf6ab61485330bebbc62
docs=4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21
trace=78acea6970698661c3a3b020ad3d356456bd2454
source_v=613243767f8acfd64781f83dea277159b660cc7c
review="$PWD/notes/parallel/graphics/G4"
work=$(mktemp -d)
export XDG_DATA_HOME="$work/data" XDG_CONFIG_HOME="$work/config" XDG_CACHE_HOME="$work/cache"
git status --short --branch
git merge-base --is-ancestor "$code" HEAD
git rev-parse HEAD:game HEAD:game/prototypes/eod_visual
git show "$docs:notes/1b-gameplay-prompts/parallel/02-graphics.md"
(cd "$review" && sha256sum -c --quiet SHA256SUMS)
godot --version
mkdir -p "$work"/{supplier,raw,code}
git archive "$source_v" game | tar -x -C "$work/supplier"
godot --headless --path "$work/supplier/game" --script res://prototypes/eod_agents/probe.gd -- "$work/raw"
git show "$trace:notes/parallel/villagers/v1/quiet.csv.gz" | gzip -dc | cmp - "$work/raw/quiet.csv"
python3 "$review/extract.py"
git archive "$code" game | tar -x -C "$work/code"
game="$work/code/game"
godot --headless --path "$game" --quit-after 3
base=res://prototypes/eod_visual
for test in check.gd labor/check.gd construction/check.gd village/check.gd; do
    godot --headless --path "$game" --script "$base/$test"
done
render=(--audio-driver Dummy --disable-vsync --rendering-method mobile --rendering-driver vulkan)
godot --path "$game" "${render[@]}" --resolution 640x360 --quit-after 6 "$base/village.tscn"
godot --path "$game" "${render[@]}" --resolution 1280x720 --fixed-fps 24 \
    --script "$review/../G1/control.gd" -- "$work/reference.png"
cmp "$work/reference.png" "$review/../G1/village-life.png"
```

The supplier probe ran separately from the graphics prototype. The expected markers are `V1_PROBE_OK` from the V2 source and `G4_TRACE_OK`. The SHA-256 of the uncompressed quiet CSV is `e0684debd18e41b3d0eb444a9339bb6c8e18c116258ebbc46efb2ae9ee81289d`. The normalized drawing data is `7f2612f28973afdf46c7878ab31fc33bedd51a7273a914932fb85164f656e89b`. Run `extract.py --write` only to regenerate that file. It checks the source hash, order and continuity. The game itself reads its local JSON with no sibling branch dependency.

Expected and observed exits were zero. All four checks reported zero failures. G4 enters the V shortcut and returns through Tab. It checks painted defaults, 21 pick regions, field edges, 290 tree clearances against the authored paths, stored mesh variants, overlapping selections, the sight line behind a roof, real mouse events, seeking, both full-length playbacks at 24 and 60 updates per second, and an unchanged input fixture. The first test draft needed an explicit Vector3 type for the roof intersection. The corrected suite passed in place and from a clean archive. The default startup log, prior G3 log and fixed-rate G1 control matched their references.

## Stills, traversal and film

Continue in the same shell. Use a fresh directory for a rerun. Let each timing pass finish alone. After any interruption, repeat the whole affected mode.

```bash
capture_village() {
    mkdir -p "$work/$1"
    godot --path "$game" "${render[@]}" --resolution "$2" \
        --script "$base/village/capture.gd" -- "$work/$1" "$3"
}
capture_village small 640x360 stills
capture_village large 1280x720 stills
capture_village trim 640x360 trim
for i in {0..5}; do cmp "$work/trim/all-$i.png" "$work/trim/trim-$i.png"; done
capture_village profile360 640x360 profile
capture_village profile720 1280x720 profile
capture_village frames 960x540 film
out="$work/review"
bash "$review/assemble.sh" "$work" "$out"
bash "$review/assemble.sh" "$work" "$out" film
for h in 360 720; do cp "$work/profile$h/timing.csv" "$out/timing-$h.csv"; done
python3 "$review/report.py" "$out"/timing-*.csv
ffprobe -v error -select_streams v:0 -count_frames \
    -show_entries stream=codec_name,width,height,r_frame_rate,nb_read_frames,duration "$out/village.mp4"
cp "$review"/{compare.html,standalone.py} "$out/"
python3 "$out/standalone.py" "$work/Willow-Bend-G4.html"
```

Expect 15 stills at each size, 12 trim images with six equal pairs, 480 observations per resolution and 528 movie frames. Inspect [the recorded run](observations.txt) for actual counts. The film uses six real-time shots, beginning at ticks 26, 30, 47, 51, 55 and 59. Durations are 4, 4, 4, 3, 3 and 4 seconds. The cuts advance time to show a loaded walker returning from the pond. All motion uses the same sampled clock. Offline encoding at 24 fps says nothing about live playback speed.

## What was measured

The default G4 renderer uses 2× MSAA and painted contact shade. For the paired shots both sets use the same orthographic camera, yaw 0.12 rad, 40 G4 people, pose, tick 31.5, mill rotation, resolution and disabled HUD. Wide centres on the origin at height 66. Close centres on (−21.4, 0, −19.4) at 25.6. The reference builds the inherited `preview/valley.gd` on an expanse of grass with its initial seed-1 village plots and a directional light. It omits simulation, old people and HUD. The new view uses its authored vertex lighting and mature crop samples. This comparison isolates the environment from changes in actor art and framing. It cannot measure a change in production frame rate or compare crop outcomes.

For traversal, `profile` warms for 12 rendered frames per pass then records 120 consecutive post-draw intervals. Each route runs twice, advancing the replay uniformly from 31.5 to 76.5. The focus follows an ellipse with X/Z radii 6/4 m or 25/19 m. Yaw varies by ±0.156 radians. Rain is on from normalized time 0.115 through just before 0.435. Dusk starts at 0.5. A normal HUD is present. The close circuit can pass out of sight of the shower. The test has no PNG readback, video encode or simultaneous benchmark. CPU software rendering, desktop scheduling and presentation are included. Timings will vary.

The CSV reports microseconds, engine draw calls and submitted primitives. Use nearest-rank percentiles in milliseconds. The 3D material column is a census of distinct material resources on visible-in-tree geometry, including groups outside the frustum. It is sampled once per pass. A separate Rain capture verifies that Rain shares the smoke material. The counters include drawn HUD geometry but the material census excludes CanvasItem fonts and engine internals.

The initial small wide and close draft submitted 198,443 and 146,719 primitives. The art changed while simplifying crops and compacting tree lists, so only the paired trim run isolates the tree savings. At 640 × 360 the same close frame submits 163,727 primitives with all trees, 85,052 with trimming. All six trim comparisons were identical byte for byte. The early path overlay submitted 286 draws with Rain after tree compaction. Batching the outlines brought that view to 44.

[Return to the village](README.md) · [Session record](../HANDOFF.md)
