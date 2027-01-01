# Reproduce the Stone clearing study

Start from the graphics notes commit. It has the same game tree as tested code `c94b19e77f8964db429e3b71cf68b7a4e91d3d42`. The test run used Debian 13, assertion-enabled Godot `4.7.2.stable.official.ed1daf0bf`, Vulkan Forward Mobile on Mesa lavapipe (llvmpipe LLVM 19.1.7), a disposable Xorg dummy display, Python 3.12, FFmpeg 7.1.5, ImageMagick 7.1.1-43 and installed Noto fonts. Use a working Vulkan display for image capture. No personal saves or project settings participate.

## Inputs

```bash
set -euo pipefail
code=c94b19e77f8964db429e3b71cf68b7a4e91d3d42
docs=4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21
design=d42823504fb9f0737d4942b4e7d57dc3818b40cd
review="$PWD/notes/parallel/graphics/G5"
work=$(mktemp -d)
export XDG_DATA_HOME="$work/data" XDG_CONFIG_HOME="$work/config" XDG_CACHE_HOME="$work/cache"
git status --short --branch
git merge-base --is-ancestor "$code" HEAD
git rev-parse HEAD:game HEAD:game/prototypes/eod_visual
(cd "$review" && sha256sum --check --quiet SHA256SUMS)
mkdir -p "$work"/{supplier,clean}
git show "$docs:notes/1b-gameplay-prompts/parallel/first-home.json" > "$work/first-home.json"
git archive "$design" game notes/parallel/belief notes/1e-2/audit-evidence | tar -x -C "$work/supplier"
(
    cd "$work/supplier"
    python3 -B notes/parallel/belief/R3/check_shrine.py --home ../first-home.json
    python3 -B notes/parallel/belief/R4/check_temple.py --home ../first-home.json
)
git archive "$code" game | tar -x -C "$work/clean"
game="$work/clean/game"
base=res://prototypes/eod_visual
godot --version
godot --headless --path "$game" --quit-after 3
for test in check.gd labor/check.gd construction/check.gd village/check.gd sanctuary/check.gd; do
    godot --headless --path "$game" --script "$base/$test"
done
```

The supplier checks ran separately from the prototype. Both passed with the pinned home example. The first extraction omitted the original audit logs, so the reproduction above includes the full evidence folder. G5 transcribes only the public layout and illustrative states. No sibling code is imported by the scene.

## Capture and review

Use a fresh destination for each run. Complete the timing pass by itself before starting other captures or encoding.

```bash
render=(--audio-driver Dummy --disable-vsync --rendering-method mobile --rendering-driver vulkan)
godot --path "$game" "${render[@]}" --resolution 640x360 --quit-after 6 "$base/sanctuary.tscn"
godot --path "$game" "${render[@]}" --resolution 1280x720 --fixed-fps 24 \
    --script "$review/../G1/control.gd" -- "$work/reference.png"
cmp "$work/reference.png" "$review/../G1/village-life.png"
mkdir -p "$work/g4"
godot --path "$game" "${render[@]}" --resolution 640x360 \
    --script "$base/village/capture.gd" -- "$work/g4" stills
capture_site() {
    mkdir -p "$work/$1"
    godot --path "$game" "${render[@]}" --resolution "$2" \
        --script "$base/sanctuary/capture.gd" -- "$work/$1" "$3"
}
capture_site profile 640x360 profile
capture_site small 640x360 stills
capture_site large 1280x720 stills
capture_site details 1280x720 details
capture_site frames 960x540 film
out="$work/review"
bash "$review/assemble.sh" "$work" "$out"
python3 "$review/report.py" "$out/timing.csv"
cp "$review"/{gallery.html,pack.py} "$out/"
python3 "$out/pack.py" "$work/Willow-Bend-G5.html"
ffmpeg -v error -xerror -framerate 24 -i "$work/frames/frame-%04d.png" \
    -c:v libx264 -crf 16 -threads 4 -pix_fmt yuv420p -movflags +faststart "$out/clearing.mp4"
ffprobe -v error -select_streams v:0 -count_frames \
    -show_entries stream=codec_name,width,height,r_frame_rate,nb_read_frames,duration "$out/clearing.mp4"
```

Expect 46 images at each size, ten additional close studies, 384 profile records and 528 silent video frames. All final commands exited zero. Inspect [the output](observations.txt) and check for script errors even after a successful shell exit. The review sheets place native 640 × 360 images without resizing. The film cuts between example states. Its offline playback rate is independent of GPU performance.

## What passed and what changed

- **History and geometry.** The same model and node retain the original cairn throughout. Tests cover the two footprints, minimum headroom, every low post vertex at both levels of detail, post separation from people, the visitor slot circles, entrances, delivery bay, aisle and turn. The scenic channel was sampled at one-centimetre X intervals along the hall. Geometry checks do not certify paths, collisions or construction eligibility.
- **Corrections.** The first render script needed a typed loop value. The first camera clipped the ridge and put the crossing directly behind it. The revised approach looks across the water and preserves the complete roof. An early vertex check found 144 points outside the post allowance. The inlay now follows an octagonal facet. Tightening the roof test to the exact eave footprint exposed up to 5.3 cm of beam projection. Insetting the cuts fixed it without expanding the allowed site. Final geometry and controls passed 7,486 checks.
- **Reversibility.** Forward and reverse PNGs matched across all 16 stages at both resolutions. Fresh scene instances drawn directly at the shrine frame and hall rafters matched the corresponding frames without any prior reveal animation. The clean archive also reproduced all 46 small images. This is a presentation restore, with no production save or inventory.
- **Compatibility.** G1 through G4 reported zero failures. Default headless output and the 1280 × 720 fixed-rate Village Life image matched their references. The G4 control remained byte-identical across 15 frames after the stream and crossing functions became overridable. Their digests appear in the G4 observations and in the G5 record. The offline gallery script was checked with a local DOM test double across 27 images, buttons, keyboard and seeking. Physical touch and browser layout on individual devices remain untested.
- **Measurements.** The G5 profile holds the quiet hall, 40 background figures and visible controls. At each of two zooms it sweeps ±0.25 rad twice, with 12 warm-up frames per pass. Each 96-frame sample series measures intervals between consecutive rendered frames including camera updates and software presentation. No image readback, concurrent benchmark or encoding in that run. Percentiles are nearest rank in milliseconds. Corresponding draw and primitive counts agreed across passes. Wall time varied. For the extra geometry comparison, `sky-00`, `sky-11` and `near-mesh-wide` hold the wide camera and lighting constant with controls hidden. Only the site state or its mesh detail changes. These observations cannot predict performance on a particular GPU.

[Design notes and asset budget](README.md) · [Handoff](../HANDOFF.md)
