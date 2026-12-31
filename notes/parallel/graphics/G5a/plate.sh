#!/usr/bin/env bash
# Lay out the original footer pixels side by side. Never typeset the HUD result.
set -euo pipefail
cd "${1:?folder with pointer-before and pointer-after}"
cream='#fff6df'
mint='#96e0cb'
gold='#ffce80'
font=$(fc-match -f '%{file}' 'Noto Sans:style=Bold')
cmd=(magick -size 1200x2624 xc:'#102727' -font "$font" -fill "$cream"
     -pointsize 34 -annotate +31+54 'Willow Bend   /   Five taps at sample 28'
     -fill "$mint" -pointsize 19 -annotate +31+90 'Godot 4.7.2     ·     Mobile / Vulkan     ·     Native mouse input     ·     Each row is one rendered caption'
     -fill "$gold" -pointsize 23 -annotate +70+145 'Before    a6b5722' -annotate +636+145 'G5a    1d7590e')
y=160
for dim in 640x360 1280x720 2400x1080; do
    for scale in 100 75; do
        cmd+=(-pointsize 20 -fill "$mint" -annotate "+31+$((y+28))" "${dim/x/ × }      /      $scale% 3D")
        for tap in 1 2 3 4 5; do
            row=$((y+43+71*(tap-1)))
            cmd+=(-pointsize 18 -fill "$cream" -annotate "+31+$((row+42))" "$tap")
            x=70
            for pass in before after; do
                file=pointer-$pass/$dim-$scale-$tap.png
                cmd+=( '(' "$file" -gravity Center )
                if [[ "$dim" == 640x360 ]]; then
                    cmd+=(-crop 360x47+0+0 +repage -resize 540x)
                else
                    cmd+=(-crop 540x70+0+0 +repage)
                fi
                cmd+=( ')' -gravity NorthWest -geometry "+$x+$row" -composite +gravity )
                x=$((x+566))
            done
        done
        y=$((y+406))
    done
done
"${cmd[@]}" -depth 8 -strip taps.png
