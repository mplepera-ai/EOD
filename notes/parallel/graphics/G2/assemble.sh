#!/usr/bin/env bash
# Package Godot frames. Supply a mode, capture root and separate review folder.
set -euo pipefail
mode=${1:?actions, scales or film}
raw=${2:?capture root}
out=${3:?review folder}
mkdir -p "$out"
bold=$(fc-match -f '%{file}' 'Noto Sans:style=Bold')
serif=$(fc-match -f '%{file}' 'Noto Serif:style=Regular')
ink='#132425'
paper='#fff4df'
sand='#ffbe65'
mint='#83dcca'
encode=(-an -c:v libx264 -preset medium -crf 16 -threads 4 -pix_fmt yuv420p -movflags +faststart)
ff=(ffmpeg -v error -xerror -filter_complex_threads 2 -y)

if [[ "$mode" == film ]]; then
    "${ff[@]}" -framerate 24 -i "$raw/delivery/frame-%04d.png" -frames:v 504 \
        "${encode[@]}" "$out/delivery.mp4"
elif [[ "$mode" == actions ]]; then
    actions=(idle walk loaded_walk chop lift carry lower hammer eat rest)
    names=(Idle Walk 'Loaded walk' Chop Lift Carry Lower Hammer Eat Rest)
    board=(-size 1680x944 "xc:$ink" -gravity NorthWest
        -font "$bold" -pointsize 16 -fill "$sand" -annotate +25+16 'WILLOW BEND    /    G2'
        -font "$serif" -pointsize 41 -fill "$paper" -annotate +23+36 'Villager motion'
        -gravity NorthEast -font "$bold" -pointsize 18 -fill "$mint"
        -annotate +24+56 'ONE RIG      /      TEN ACTIONS' -gravity NorthWest)
    poses=()
    sides=()
    inputs=()
    graph=''
    for i in {0..9}; do
        x=$((24+i%5*328))
        y=$((106+i/5*388))
        index=$(printf '%02d' "$i")
        board+=(-font "$bold" -pointsize 18 -fill "$sand" -annotate "+$x+$((y+335))" "$(((i+1)%10))"
            -pointsize 23 -fill "$paper" -annotate "+$((x+33))+$((y+330))" "${names[i]}")
        poses+=('(' "$raw/poses/${actions[i]}.png" -resize 320x320 ')' -geometry "+$x+$y" -composite)
        sides+=('(' "$raw/poses/${actions[i]}-side.png" -resize 320x320 ')' -geometry "+$x+$y" -composite)
        inputs+=(-framerate 24 -threads 1 -i "$raw/actions/$index-%03d.png")
        graph+="[v$i][$((i+1)):v]overlay=$x:$y:shortest=1[v$((i+1))];"
    done
    board+=(-fill '#35504b' -draw 'rectangle 24,885 1655,886' -pointsize 17
        -fill "$mint" -annotate +24+901 'HALF-METRE MARKS'
        -gravity NorthEast -fill "$paper" -annotate +24+901 'V1     /     Walk   1.07 m/s      •      Loaded   0.80 m/s')
    magick "${board[@]}" "$raw/labels.png"
    magick "$raw/labels.png" -gravity NorthWest "${poses[@]}" -depth 8 "$out/actions.png"
    magick "$raw/labels.png" -gravity NorthWest "${sides[@]}" -depth 8 "$out/profile.png"
    "${ff[@]}" -loop 1 -framerate 24 -i "$raw/labels.png" "${inputs[@]}" \
        -filter_complex "[0:v]format=yuv420p[v0];${graph%;}" -map '[v10]' -frames:v 96 \
        "${encode[@]}" "$out/actions.mp4"
elif [[ "$mode" == scales ]]; then
    cp "$raw/wide/play-01110.png" "$out/village.png"
    cp "$raw/small/play-01110.png" "$out/village-360.png"
    board=(-size 1440x1024 "xc:$ink" -gravity NorthWest
        -font "$bold" -pointsize 16 -fill "$sand" -annotate +25+16 'WILLOW BEND    /    G2'
        -font "$serif" -pointsize 40 -fill "$paper" -annotate +23+33 'Reading the load'
        -gravity NorthEast -font "$bold" -pointsize 17 -fill "$mint"
        -annotate +24+54 'MATCHED FRAMES     /     NATIVE PIXELS' -gravity NorthWest)
    titles=('Following camera' 'Close   /   25.6 m' 'Play   /   66 m' 'Play   /   66 m')
    stamps=(00495 01110 01832)
    phases=(Lift Haul Lower)
    times=('4.95 s' '11.10 s' '18.32 s')
    # Left and top of the central 320 x 256 crops, in source pixels.
    left=(160 368 420 130)
    top=(55 235 228 50)
    for col in {0..3}; do
        x=$((106+col*328))
        board+=(-fill "$paper" -pointsize 19 -annotate "+$x+104" "${titles[col]}")
        for row in {0..2}; do
            y=$((146+row*264))
            stamp=${stamps[row]}
            case "$col" in
                0) frame=small/detail; top[0]=$((row==0 ? 79 : 55));;
                1) frame=wide/close;;
                2) frame=wide/play;;
                3) frame=small/play;;
            esac
            board+=('(' "$raw/$frame-$stamp.png" -crop "320x256+${left[col]}+${top[col]}" +repage ')'
                -geometry "+$x+$y" -composite)
            if [[ "$col" == 0 ]]; then
                board+=(-pointsize 19 -fill "$sand" -annotate "+19+$((y+94))" "${phases[row]}"
                    -pointsize 15 -fill "$paper" -annotate "+19+$((y+125))" "${times[row]}")
            fi
        done
    done
    board+=(-pointsize 16 -fill "$mint" -annotate +106+958 '640 × 360'
        -annotate +434+958 '1280 × 720' -annotate +762+958 '1280 × 720' -annotate +1090+958 '640 × 360')
    magick "${board[@]}" -depth 8 "$out/scales.png"
else
    exit 2
fi
