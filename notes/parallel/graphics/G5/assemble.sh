#!/usr/bin/env bash
# Assemble the owner plates from unscaled Godot views.
set -euo pipefail
raw=${1:?capture folder}
out=${2:?output folder}
mkdir -p "$out"
cp "$raw"/large/{stage-??,entry,dusk,history,plan,shrine-plan,hud}.png "$out/"
cp "$raw"/details/{loads,aisle,hall-11,hall-12,shrine-02,shrine-03}.png "$out/"
cp "$raw/profile/timing.csv" "$out/"
for folder in small large; do
    for id in {00..15}; do
        cmp "$raw/$folder/stage-$id.png" "$raw/$folder/back-$id.png"
    done
    cmp "$raw/$folder/stage-01.png" "$raw/$folder/restore-shrine.png"
    cmp "$raw/$folder/stage-08.png" "$raw/$folder/restore-hall.png"
done
bold=$(fc-match -f '%{file}' 'Noto Sans:style=Bold')
serif=$(fc-match -f '%{file}' 'Noto Serif:style=Regular')
ink='#132425'
paper='#fff4df'
sand='#ffbe65'
mint='#83dcca'
for page in review skyline; do
    if [[ $page == review ]]; then
        heading='Stone clearing'
        note='SAME THREE STONES     /     TWO PROPOSALS'
        src=(stage-00 stage-02 stage-08 stage-11 stage-12 stage-15)
        titles=('Cairn 104' 'Open timber shrine' 'Rafters tied' 'Quiet temple' 'Gathering study' 'Weathered hall')
        tags=('ORIGINAL' 'SHRINE   /   3 TIMBER' 'HALL   /   10 INSTALLED' 'HALL   /   12 INSTALLED' 'SIX PLACES' 'CLOSED')
        foot='The shrine covers the stones. The hall stands beside them and leaves the clearing open.'
        h=1425
    else
        heading='Across the village'
        note='640 × 360     /     FIXED PLAY CAMERA'
        src=(sky-00 sky-02 sky-08 sky-11)
        titles=('Original stones' 'Shallow canopy' 'Open frame' 'Temple ridge')
        tags=('CAIRN' 'SHRINE' 'HALL' 'HALL')
        foot='Look to the right of the western field, just below the stream. The camera faces south.'
        h=1007
    fi
    opts=(-size "1360x$h" "xc:$ink" -font "$bold" -gravity NorthWest
        -fill "$sand" -pointsize 16 -annotate +28+16 'ECHOES OF DIVINITY     /     G5'
        -font "$serif" -fill "$paper" -pointsize 44 -annotate +26+36 "$heading"
        -font "$bold" -gravity NorthEast -fill "$mint" -pointsize 17 -annotate +28+59 "$note"
        -gravity NorthWest)
    for i in "${!src[@]}"; do
        x=$((28+i%2*664))
        y=$((110+i/2*418))
        opts+=('(' "$raw/small/${src[i]}.png" ')' -geometry "+$x+$y" -composite
            -pointsize 20 -fill "$paper" -annotate "+$x+$((y+371))" "${titles[i]}"
            -pointsize 15 -fill "$mint" -gravity NorthEast -annotate "+$((1360-x-640))+$((y+376))" "${tags[i]}" -gravity NorthWest)
    done
    magick "${opts[@]}" -pointsize 18 -fill "$sand" -annotate "+28+$((h-46))" "$foot" -depth 8 "$out/$page.png"
done
