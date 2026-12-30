#!/usr/bin/env bash
# Compose review sheets from the Godot capture folders. Keep the source frames.
set -euo pipefail
raw=${1:?capture root}
out=${2:?review directory}
mkdir -p "$out"
case "${3:-plates}" in
film)
    ffmpeg -v error -xerror -framerate 24 -i "$raw/frames/frame-%04d.png" \
        -c:v libx264 -crf 16 -preset medium -threads 4 -an -movflags +faststart -pix_fmt yuv420p "$out/first-home.mp4"
    exit;;
plates) ;;
*) exit 2;;
esac
cp "$raw"/wide/{lean-?,live-?,access,structure}.png "$out/"
cp "$raw"/restore/{paused.json,paused.png,restored.png} "$out/"
cp "$raw/wide/cut-0880.png" "$out/pile.png"
cp "$raw/small/cut-4170.png" "$out/occupied-360.png"
cmp "$out/paused.png" "$out/restored.png"
bold=$(fc-match -f '%{file}' 'Noto Sans:style=Bold')
serif=$(fc-match -f '%{file}' 'Noto Serif:style=Regular')
ink='#132425'
paper='#fff4df'
sand='#ffbe65'
mint='#83dcca'
names=('Footprint' 'Frame' 'Walls' 'Roof' 'Occupied' 'Occupied without decorations')
data=('0 timber     0 work' '2 timber     1 work' '4 timber     2 work' '6 timber     3 work' '6 timber     4 work' 'Structure only')
options=(-size 1360x1410 "xc:$ink" -font "$bold" -gravity NorthWest
    -fill "$sand" -pointsize 16 -annotate +28+15 'WILLOW BEND    /    G3'
    -font "$serif" -fill "$paper" -pointsize 44 -annotate +26+35 'The first home'
    -font "$bold" -gravity NorthEast -fill "$mint" -pointsize 18 -annotate +28+60 'TIMBER INSTALLED       /       WORK COMPLETED'
    -gravity NorthWest)
for i in {0..5}; do
    x=$((28+i%2*664))
    y=$((111+i/2*422))
    file=lean-$i
    id="0$((i+1))"
    if (( i==5 )); then file=structure; id='V'; fi
    options+=('(' "$raw/small/$file.png" ')' -geometry "+$x+$y" -composite
        -gravity NorthWest -pointsize 17 -fill "$sand" -annotate "+$x+$((y+376))" "$id"
        -pointsize 21 -fill "$paper" -annotate "+$((x+42))+$((y+372))" "${names[i]}"
        -pointsize 16 -fill "$mint" -gravity NorthEast -annotate "+$((1360-x-640))+$((y+377))" "${data[i]}" -gravity NorthWest)
done
magick "${options[@]}" -depth 8 "$out/stages.png"

# Both images are reduced by exactly half on this sheet. The PNGs beside it
# are the full native evidence. Compare those before any layout operations.
magick -size 1360x607 "xc:$ink" -gravity NorthWest \
    -font "$bold" -pointsize 16 -fill "$sand" -annotate +28+16 'WILLOW BEND    /    G3' \
    -font "$serif" -pointsize 42 -fill "$paper" -annotate +26+37 'The third delivery' \
    -font "$bold" -pointsize 17 -fill "$mint" -gravity NorthEast -annotate +28+60 '1280 × 720      /      0 DIFFERING PIXELS' \
    -gravity NorthWest '(' "$out/paused.png" -resize 640x360 ')' -geometry +28+111 -composite \
    '(' "$out/restored.png" -resize 640x360 ')' -geometry +692+111 -composite \
    -fill "$paper" -pointsize 21 -annotate +28+485 'Paused after 35.75 seconds' -annotate +692+485 'Restored in a fresh scene' \
    -pointsize 17 -fill "$mint" -annotate +28+548 'Four timbers installed, two at the site. The walls are up. The roof is still open.' \
    -depth 8 "$out/restore.png"
