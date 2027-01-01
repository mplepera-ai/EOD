#!/usr/bin/env bash
# Repeat the Revision checks without writing to any archived review folder.
# Run from the repo root with a working Vulkan display and a disposable profile.
set -euo pipefail
r=${1:?empty output directory}
part=${2:?inputs, controls, captures, film, timing or assemble}
review="$PWD/notes/parallel/graphics"
engine=4.7.2.stable.official.ed1daf0bf
code=1d7590e78f6c741045ac554a90b42e0bb97c3a5c
art=res://prototypes/eod_visual
game="$r/current/game"
base="$r/base/game"
helper="$review/Revision/compact.gd"
mobile=(--audio-driver Dummy --disable-vsync --rendering-method mobile --rendering-driver vulkan)
test "$(godot --version)" = "$engine"

render() {
    local size=$1 script=$2 folder=$3 mode=$4 project=${5:-$game}
    mkdir -p "$r/$folder"
    timeout 1200 godot --path "$project" "${mobile[@]}" --resolution "$size" \
        --script "$script" -- "$r/$folder" "$mode" 2>&1 | tee "$r/$folder/run.txt"
    if grep -E 'ERROR|WARNING' "$r/$folder/run.txt"; then exit 1; fi
}

measure() {
    render "$2" "$art/village/capture.gd" "$1" profile "$3"
    grep -q 'G4_CAPTURE_OK.*frames=480' "$r/$1/run.txt"
    python3 "$review/G4/report.py" "$r/$1/timing.csv"
}

case "$part" in
    inputs)
        mkdir -p "$r"/{current,base,revision,rebuild}
        git archive "$code" game | tar -x -C "$r/current"
        git archive e0d7508311bc78bd5355b531b4031f0163cf8ea6 game | tar -x -C "$r/base"
        git archive a6b572268b086b66fc91b65cf66ed0f44bd17e63 game notes/parallel/graphics/Revision | tar -x -C "$r/revision"
        (cd "$r/revision/notes/parallel/graphics/Revision" && sha256sum -c --quiet SHA256SUMS && wc -l SHA256SUMS)
        godot --headless --path "$base" --quit-after 3 > "$r/base.txt"
        godot --headless --path "$game" --quit-after 3 > "$r/current.txt"
        cmp "$r/base.txt" "$r/current.txt"
        echo 'REVISION_INPUTS_OK'
        ;;
    controls)
        godot --path "$game" "${mobile[@]}" --resolution 640x360 --quit-after 6 "$art/atelier/river.tscn"
        godot --path "$game" "${mobile[@]}" --resolution 1280x720 --fixed-fps 24 \
            --script "$review/G1/control.gd" -- "$r/reference.png"
        cmp "$r/reference.png" "$review/G1/village-life.png"
        godot --path "$game" "${mobile[@]}" --resolution 1280x720 --quit-after 45 --script "$helper"
        render 1280x720 "$helper" scale check
        grep -q SCALE_OK "$r/scale/run.txt"
        cmp "$r/scale/scale0.png" "$r/scale/scale2.png"
        cmp "$r/scale/scale0.png" "$review/Revision/compact.png"
        if cmp -s "$r/scale/scale0.png" "$r/scale/scale1.png"; then exit 1; fi
        render 640x360 "$art/village/capture.gd" trim trim
        test "$(grep -c 'identical=true' "$r/trim/run.txt")" = 6
        echo 'REVISION_CONTROLS_OK'
        ;;
    captures)
        render 960x540 "$game/prototypes/eod_visual/atelier/compare.gd" before x "$base"
        render 960x540 "$art/atelier/compare.gd" after x
        render 1280x720 "$art/atelier/capture.gd" stills all
        grep -q 'REV_CAPTURE_OK matched 12' "$r/before/run.txt"
        grep -q 'REV_CAPTURE_OK matched 12' "$r/after/run.txt"
        grep -q 'REV_CAPTURE_OK 69 day restores=19' "$r/stills/run.txt"
        echo 'REVISION_CAPTURES_OK'
        ;;
    film)
        render 960x540 "$art/atelier/film.gd" frames film
        grep -q 'REV_CAPTURE_OK 816' "$r/frames/run.txt"
        echo 'REVISION_FILM_OK'
        ;;
    timing)
        measure timing 640x360 "$game"
        measure oldsmall 640x360 "$base"
        measure oldlarge 1280x720 "$base"
        measure large 1280x720 "$game"
        render 1280x720 "$helper" reduced profile
        grep -q 'G4_CAPTURE_OK.*frames=480' "$r/reduced/run.txt"
        python3 "$review/G4/report.py" "$r/reduced/timing.csv"
        echo 'REVISION_TIMING_OK'
        ;;
    assemble)
        bash "$review/Revision/assemble.sh" "$r" "$r/rebuild"
        cp "$review/Revision/"{gallery.html,pack.py,check-gallery.cjs} "$r/rebuild/"
        python3 "$r/rebuild/pack.py" "$r/rebuilt.html"
        node "$r/rebuild/check-gallery.cjs" "$r/rebuilt.html"
        for f in "$r"/rebuild/views/*.webp; do
            cmp "$f" "$review/Revision/views/$(basename "$f")"
        done
        for name in people.png light.png comparison.png riverbank.mp4; do
            cmp "$r/rebuild/$name" "$review/Revision/$name"
        done
        echo 'REVISION_ASSEMBLE_OK'
        ;;
    *) exit 2 ;;
esac
