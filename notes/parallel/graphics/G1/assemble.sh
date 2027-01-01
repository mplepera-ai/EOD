#!/usr/bin/env bash
# Compose lossless review plates or a silent matched orbit. The two arguments after
# the mode are the Godot output directory and a separate review directory.
set -euo pipefail
mode=${1:?stills or orbit}
raw=${2:?Godot output folder}
out=${3:?review folder}
mkdir -p "$out"
bold=$(fc-match -f '%{file}' 'Noto Sans:style=Bold')
serif=$(fc-match -f '%{file}' 'Noto Serif:style=Regular')
ink='#132425'
paper='#fff4df'
sand='#ffbe65'
mint='#83dcca'

if [[ "$mode" == stills ]]; then
    for style in A B; do
        if [[ "$style" == A ]]; then
            title='Handcrafted miniature'
            accent=$sand
        else
            title='Painted landscape'
            accent=$mint
        fi
        for view in play close; do
            if [[ "$view" == play ]]; then
                lens='PLAY    /    66 m'
            else
                lens='CLOSE    /    25.6 m'
            fi
            magick -size 1280x78 xc:"$ink" \
                -fill "$accent" -draw 'rectangle 0,13 5,63' \
                -gravity West -font "$bold" -pointsize 32 -annotate +24+0 "$style" \
                -fill "$paper" -font "$serif" -pointsize 39 -annotate +85-2 "$title" \
                -gravity East -fill "$accent" -font "$bold" -pointsize 24 -annotate +8+1 "$lens" \
                "$raw/$style-$view-720.png" -append -strip -depth 8 "$out/$style-$view.png"
        done
        cp "$raw/$style-play-360.png" "$out/"
    done
    magick -size 2592x142 xc:"$ink" \
        -fill '#a0b8b0' -font "$bold" -pointsize 21 -kerning 4 -annotate +2+35 'ECHOES OF DIVINITY    /    G1' \
        -fill "$paper" -kerning 0 -font "$serif" -pointsize 70 -annotate +0+109 'Willow Bend' \
        -gravity East -font "$bold" -pointsize 25 -fill '#a0b8b0' -annotate +0+22 'Village Life camera     /     Godot Mobile     /     1280 × 720' \
        -gravity NorthWest -fill '#46605b' -draw 'rectangle 0,137 2592,139' \
        \( "$out/A-play.png" -size 32x798 xc:"$ink" "$out/B-play.png" +append \) \
        -size 2592x24 xc:"$ink" \
        \( "$out/A-close.png" -size 32x798 xc:"$ink" "$out/B-close.png" +append \) \
        -append -bordercolor "$ink" -border 40x32 -depth 8 -strip "$out/comparison.png"
elif [[ "$mode" == orbit ]]; then
    ffmpeg -hide_banner -loglevel error -n -framerate 24 -i "$raw/A-%04d.png" \
        -framerate 24 -i "$raw/B-%04d.png" -filter_complex \
        "[0:v][1:v]hstack=inputs=2,pad=1920:604:0:64:color=0x132425,\
drawtext=fontfile=$bold:text='A    Handcrafted miniature':fontsize=27:x=24:y=18:fontcolor=0xffbe65,\
drawtext=fontfile=$bold:text='B    Painted landscape':fontsize=27:x=984:y=18:fontcolor=0x83dcca" \
        -frames:v 384 -an -c:v libx264 -crf 16 -preset medium -pix_fmt yuv420p -movflags +faststart "$out/orbit.mp4"
else
    echo 'Use stills or orbit.' >&2
    exit 2
fi
