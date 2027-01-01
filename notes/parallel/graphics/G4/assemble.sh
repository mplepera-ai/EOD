#!/usr/bin/env bash
# No processing of scene pixels on either sheet. Each panel is a native frame.
set -euo pipefail
raw=${1:?capture root}
out=${2:?review directory}
mkdir -p "$out"
if [[ ${3:-plates} == film ]]; then
    ffmpeg -v error -xerror -framerate 24 -i "$raw/frames/frame-%04d.png" \
        -c:v libx264 -crf 16 -threads 4 -pix_fmt yuv420p -movflags +faststart "$out/village.mp4"
    exit
fi
cp "$raw"/large/{before-,day-,dusk-}{wide,close}.png "$out/"
cp "$raw"/large/{mill,water,rain,access,selected,roof,water-run}.png "$out/"
cp "$raw"/small/crowd-{1,2}.png "$out/"
bold=$(fc-match -f '%{file}' 'Noto Sans:style=Bold')
serif=$(fc-match -f '%{file}' 'Noto Serif:style=Regular')
ink='#132425'
paper='#fff4df'
sand='#ffbe65'
mint='#83dcca'
for sheet in village inspection; do
    if [[ $sheet == village ]]; then
        title='Willow Bend'
        note='MATCHED VIEWS      /      40 VILLAGERS      /      TICK 31.5'
        files=(before-wide before-close day-wide day-close dusk-wide dusk-close)
        captions=('Valley' 'Valley' 'Painted daylight' 'Painted daylight' 'Dusk' 'Dusk')
        tags=('WIDE' 'CLOSE' 'WIDE' 'CLOSE' 'WIDE' 'CLOSE')
    else
        title='Finding a villager'
        note='NATIVE 640 × 360      /      REPLAY CONTROLS'
        files=(crowd-1 crowd-2 roof water-run rain access)
        captions=('First tap in a crowd' 'Same spot, next villager' 'Behind the roof' 'Water collected' 'Rain on West Ridge' 'Paths and boundaries')
        tags=('TICK 28' 'TICK 28' 'TICK 0' 'TICK 52' 'RAIN' 'RAIN   /   PATHS')
    fi
    options=(-size 1360x1370 "xc:$ink" -font "$bold" -gravity NorthWest
        -fill "$sand" -pointsize 16 -annotate +28+16 'ECHOES OF DIVINITY     /     G4'
        -font "$serif" -fill "$paper" -pointsize 44 -annotate +26+36 "$title"
        -font "$bold" -gravity NorthEast -fill "$mint" -pointsize 17 -annotate +28+59 "$note"
        -gravity NorthWest)
    for i in {0..5}; do
        x=$((28+i%2*664))
        y=$((110+i/2*418))
        options+=('(' "$raw/small/${files[i]}.png" ')' -geometry "+$x+$y" -composite
            -pointsize 20 -fill "$paper" -annotate "+$x+$((y+371))" "${captions[i]}"
            -pointsize 16 -fill "$mint" -gravity NorthEast -annotate "+$((1360-x-640))+$((y+375))" "${tags[i]}" -gravity NorthWest)
    done
    magick "${options[@]}" -depth 8 "$out/$sheet.png"
done
