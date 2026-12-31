#!/usr/bin/env bash
# Use the Godot images directly. Resize with aspect preserved for print plates.
set -euo pipefail
raw=${1:?folder containing stills, before, after and frames}
out=${2:?review folder}
mkdir -p "$out/views"
case "${3:-all}" in
    encode|all)
        for src in "$raw"/{stills,before,after}/*.png; do
            name=$(basename "$src" .png)
            group=$(basename "$(dirname "$src")")
            if [[ $group != stills ]]; then name=$group-$name; fi
            magick "$src" -quality 95 -define webp:method=4 "$out/views/$name.webp"
        done
        test "$(find "$out/views" -name '*.webp' | wc -l)" -eq 93
        ;;
esac
case "${3:-all}" in
    plates|all)
        ink='#112627'
        cream='#fff3d7'
        gold='#ffc87b'
        green='#95ccba'
        serif=$(fc-match -f '%{file}' 'Noto Serif')
        sans=$(fc-match -f '%{file}' 'Noto Sans:style=Bold')
        begin() {
            cmd=(magick -size "${1}x${2}" "xc:$ink" -font "$sans" -pointsize 22 -fill "$gold"
                 -annotate +42+54 'W I L L O W    B E N D      /      E O D'
                 -font "$serif" -fill "$cream" -pointsize 55 -annotate +40+127 "$3")
        }
        line() {
            cmd+=(-font "$sans" -pointsize 23 -fill "$green" -annotate "+$1+$2" "$3")
        }
        pic() {
            cmd+=( '(' "$1" -resize "${4}x" ')' -geometry "+$2+$3" -composite )
        }
        begin 1620 1318 'People of the riverbank'
        for j in {0..3}; do
            names=(Porter Forester Joiner Cook)
            x=$((42+776*(j%2)))
            y=$((166+557*(j/2)))
            pic "$raw/stills/portrait${j}0.png" "$x" "$y" 760
            line "$x" "$((y+478))" "${names[j]}"
            pic "$raw/stills/tools$j.png" "$((x+524))" "$((y+401))" 224
        done
        "${cmd[@]}" -depth 8 -strip "$out/people.png"
        begin 2004 1772 'From sunlight to lamplight'
        for j in {0..2}; do
            names=(Daylight Twilight Night)
            x=$((42+j*644))
            line "$x" 195 "${names[j]}"
            for k in {0..3}; do
                view=(lane bridge finish temple)
                pic "$raw/stills/${view[k]}$j.png" "$x" "$((221+376*k))" 632
            done
        done
        "${cmd[@]}" -depth 8 -strip "$out/light.png"
        begin 1758 2604 'The same camera, revisited'
        line 42 193 'Previous studies'
        line 888 193 'Revised studies'
        for j in {0..4}; do
            labels=(face carry cottage water gathering)
            y=$((216+474*j))
            pic "$raw/before/${labels[j]}.png" 42 "$y" 828
            pic "$raw/after/${labels[j]}.png" 888 "$y" 828
        done
        "${cmd[@]}" -depth 8 -strip "$out/comparison.png"
        ;;
esac
case "${3:-all}" in
    movie|all)
        test "$(find "$raw/frames" -name 'frame-*.png' | wc -l)" -eq 816
        ffmpeg -nostdin -v error -xerror -framerate 24 -i "$raw/frames/frame-%04d.png" \
            -an -c:v libx264 -crf 16 -threads 4 -pix_fmt yuv420p -movflags +faststart "$out/riverbank.mp4"
        ffmpeg -nostdin -v error -xerror -i "$out/riverbank.mp4" -f null -
        ffprobe -v error -show_entries stream=width,height,duration,nb_frames,r_frame_rate,pix_fmt -of default=noprint_wrappers=1 "$out/riverbank.mp4"
        ;;
esac
