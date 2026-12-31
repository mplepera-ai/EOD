# Reproducing the riverbank review

Use the notes successor to `0794958f06a615293008110e5837a96c6fb299c3`. The graphics branch preserves all five original evidence sets. Run the checks from the repository root with an assertion-enabled Godot 4.7.2, Python 3, Bash, Node, ImageMagick 7, Noto Serif and Noto Sans, FFmpeg with libx264 and a working Vulkan display. The captures used Debian 13 on an isolated dummy Xorg display, Godot Mobile and Mesa lavapipe. Frame times from a different environment will differ.

## Verify source and historical input

```bash
set -euo pipefail
old=e0d7508311bc78bd5355b531b4031f0163cf8ea6
code=0794958f06a615293008110e5837a96c6fb299c3
review="$PWD/notes/parallel/graphics"
w=$(mktemp -d)
mkdir -p "$w"/{base,clean,stills,frames,before,after,trim,rebuild}
git merge-base --is-ancestor "$old" "$code"
git merge-base --is-ancestor "$code" HEAD
git rev-parse "$code:game" "$code:game/prototypes/eod_visual"
git diff --exit-code "$code" HEAD -- game
(cd "$review/Revision" && sha256sum --check --quiet SHA256SUMS)
git archive "$old" game | tar -x -C "$w/base"
git archive "$code" game | tar -x -C "$w/clean"
export XDG_DATA_HOME="$w/data" XDG_CONFIG_HOME="$w/config" XDG_CACHE_HOME="$w/cache"
game="$w/clean/game"
art=res://prototypes/eod_visual
render=(--audio-driver Dummy --disable-vsync --rendering-method mobile --rendering-driver vulkan)
godot --version
godot --headless --path "$w/base/game" --quit-after 3 > "$w/original.txt"
godot --headless --path "$game" --quit-after 3 > "$w/start.txt"
cmp "$w/original.txt" "$w/start.txt"
for test in check labor/check construction/check village/check sanctuary/check atelier/check; do
    godot --headless --path "$game" --script "$art/$test.gd"
done
godot --path "$game" "${render[@]}" --resolution 640x360 --quit-after 6 "$art/atelier/river.tscn"
godot --path "$game" "${render[@]}" --resolution 1280x720 --fixed-fps 24 \
    --script "$review/G1/control.gd" -- "$w/reference.png"
cmp "$w/reference.png" "$review/G1/village-life.png"
```

All six scripts must report zero failures. The normal startup transcript and production reference matched. The original G3 count grows by two because the eyes are independent single-surface pieces in the two existing rigs. The added suite checks four distinct head meshes, blinks, support feet, contact reach, reverse seeks, pause, keyboard lighting, construction-dependent lights, roof cuts, visible instance counts and a rain retarget at night.

## Match camera, clock and renderer

```bash
compare="$game/prototypes/eod_visual/atelier/compare.gd"
godot --path "$w/base/game" "${render[@]}" --resolution 960x540 --script "$compare" -- "$w/before" x
godot --path "$game" "${render[@]}" --resolution 960x540 --script "$art/atelier/compare.gd" -- "$w/after" x
godot --path "$game" "${render[@]}" --resolution 1280x720 --script "$art/atelier/capture.gd" -- "$w/stills" all
godot --path "$game" "${render[@]}" --resolution 960x540 --script "$art/atelier/film.gd" -- "$w/frames" film
godot --path "$game" "${render[@]}" --resolution 640x360 --script "$art/village/capture.gd" -- "$w/trim" trim
```

Expect two sets of 12 fixed-camera images, 69 revision images including 19 daylight restores, 816 motion samples and six pairs of full versus compacted tree renders. The comparison script has no dependency on a new class. It loads each scene from the game tree supplied to Godot. The same day preset, transform and elapsed time are used in each pair. G1 and G2 intentionally move from live shadows and 4× MSAA to painted shadows and 2×. G3 through G5 use the existing painted defaults. The film samples the real pose and material functions at 24 Hz and blends the two sky weights in the final shots. The 24 Hz file rate is independent of playback performance.

## Measurements

```bash
measure() {
    local project=$1 output=$2 size=$3
    mkdir -p "$w/$output"
    godot --path "$project" "${render[@]}" --resolution "$size" \
        --script "$art/village/capture.gd" -- "$w/$output" profile
    python3 "$review/G4/report.py" "$w/$output/timing.csv"
}
measure "$game" timing 640x360
measure "$w/base/game" oldsmall 640x360
measure "$w/base/game" oldlarge 1280x720
measure "$game" large 1280x720
```

Run individually with no other rendering or encoding job active. Each measurement uses the unchanged G4 script, two traversals of 120 post-draw intervals at each camera size, 12 settling frames per pass, the HUD, movement, rain and dusk. The traversal uses the original dusk switch and excludes night. Night is covered separately by the matched lighting renders. The frame tables retain long intervals including first-pass stalls. Counts from the stills omit the HUD. The CSVs here are named `previous-360.csv`, `previous-720.csv`, `revised-360.csv` and `revised-720.csv`.

## Assemble and verify the review

```bash
bash "$review/Revision/assemble.sh" "$w" "$w/rebuild"
cp "$review/Revision/"{gallery.html,pack.py,check-gallery.cjs} "$w/rebuild/"
python3 "$w/rebuild/pack.py" "$w/Willow-Bend-Revision.html"
node "$w/rebuild/check-gallery.cjs" "$w/Willow-Bend-Revision.html"
```

The gallery uses WebP at quality 95. All image equality checks use lossless source pixels before compression. The plates use unretouched in-engine frames and ordinary layout and resizing. The offline copy embeds all 93 images. The separate film is silent. The Node check exercises the embedded data, scene selector, time controls, divider and keyboard state using a DOM stub. It does not measure a browser’s layout or media performance.

## Optional resolution control

The notes launcher inherits the original review harness. With no arguments it starts a live village and listens for **J**. With the profile argument it passes control to the unchanged traversal after setting the root window’s 3D scale. It leaves the UI, world camera, game files and main project settings alone.

```bash
helper="$review/Revision/compact.gd"
mkdir -p "$w/scale" "$w/reduced"
godot --path "$game" "${render[@]}" --resolution 1280x720 --script "$helper" -- "$w/scale" check
cmp "$w/scale/scale0.png" "$w/scale/scale2.png"
if cmp -s "$w/scale/scale0.png" "$w/scale/scale1.png"; then exit 1; fi
godot --path "$game" "${render[@]}" --resolution 1280x720 --script "$helper" -- "$w/reduced" profile
python3 "$review/G4/report.py" "$w/reduced/timing.csv"
```

The sequence uses 75%, 100% and 75%. The script asserts the same replay positions and HUD hit region after each change. The first and third images must match byte for byte and the middle one must differ. The HUD uses 1280×720 for all three. The 3D layer at 75% is 960×540, with 43.75% fewer pixels. See `compact-720.csv` for the live traversal measurements.
The historical G5 manifest covers source files. Verify it only in an archive of e0d7508, where all 59 digests match. Ten of those files changed deliberately in this revision. The Revision manifest covers the revised prototype files and review assets.
