#!/usr/bin/env bash
# Run from a clean repository root with Godot 4.7.2, a Vulkan display and Python 3.
set -euo pipefail
parent=e9fa6552f42b059f3483ce630908e9f852abb69b
docs=cb1dc39e74610a6f5efc97d32a660b9b801f2e47
out=$(realpath -m "${1:?provide a new output folder}")
here=$PWD/notes/1e-1b
mkdir "$out"
mkdir "$out"/{parent,docs,logs,pics,noassert}
test "$(godot --version)" = 4.7.2.stable.official.ed1daf0bf
git archive "$parent" game | tar -xC "$out/parent"
git archive "$docs:notes/1b-gameplay-prompts/post-audit" | tar -xC "$out/docs"
git archive HEAD game | tar -xC "$out/noassert"
python3 "$out/docs/evidence/tools/strip_asserts.py" "$out/noassert/game" >"$out/logs/strip.log"
export PYTHONDONTWRITEBYTECODE=1

run() {
    local name=$1 size=$2 script=$3
    shift 3
    local dir="$out/home/${PROFILE:-$name}" pics="$out/pics/$name" log="$out/logs/$name.log"
    local flags=(--headless --quit-after 600) exitcode=0
    mkdir -p "$dir" "$pics"
    if [[ $size = head ]]; then
        size=1280x720
    else
        flags=(--rendering-method mobile --audio-driver Dummy --max-fps 15 --disable-vsync)
        set -- "$pics" "$@"
    fi
    HOME="$dir" XDG_DATA_HOME="$dir/data" XDG_CONFIG_HOME="$dir/config" XDG_CACHE_HOME="$dir/cache" \
        timeout 4200 godot --path "${GAME:-game}" --resolution "$size" "${flags[@]}" --script "$script" -- "$@" >"$log" 2>&1 || exitcode=$?
    echo EXIT "$exitcode" >> "$log"
    echo "$name exit $exitcode"
    if grep -E 'ERROR:|WARNING:|Assertion failed|FATAL|FAIL:' "$log"; then exit 1; fi
    test "$exitcode" = 0
}

GAME="$out/parent/game" run activity head "$out/docs/play-1e1/activity.gd"
(cd "$out/logs" && python3 "$out/docs/play-1e1/summarize.py") >"$out/initial.txt"
sed 's|g=Play.instantiate()|g=load("res://preview/village_life.tscn").instantiate()|' "$out/docs/play-1e1/activity.gd" >"$out/activity-village.gd"
run activity-village head "$out/activity-village.gd"
run first-final 1280x720 "$here/first.gd"
run logic2 head "$here/logic.gd"
run regular head "$here/startup.gd"
GAME="$out/noassert/game" run stripped head "$here/startup.gd"
for route in rain silence; do
    GAME="$out/parent/game" run parent-$route head "$here/survey.gd" touch_discovery "$route" 1800
    run village-$route head "$here/survey.gd" village_life "$route" 1800
    for pair in 'inspect Fast' 'inspect 1x' 'plain Fast'; do
        read -r view rate <<< "$pair"
        run "$route-$view-$rate" head "$here/paired.gd" "$route" "$view" "$rate"
    done
    for op in write read limit; do
        PROFILE=matrix-$route run "$route-$op" head "$here/matrix.gd" "$route" "$op"
    done
done
run village-repeat head "$here/survey.gd" village_life repeat 1800
for pair in 'normal 1280x720' 'small 640x360' 'tablet 1024x768' 'interrupt 832x468' 'power 1280x720' 'actions 1280x720'; do
    read -r name size <<< "$pair"
    run render-$name "$size" "$here/render.gd" "$name"
done
run close 1280x720 "$here/close.gd"
run life-desktop 832x468 "$here/live.gd" 1x 1800
run life-fast 960x540 "$here/live.gd" Fast 108
run after 832x468 "$here/film.gd" village_life
GAME="$out/parent/game" run prior 832x468 "$here/film.gd" touch_discovery
python3 "$here/stats.py" "$out/logs" >"$out/stats.json"
python3 "$here/tables.py" "$out/stats.json" >"$out/activity.md"
python3 "$here/access.py" "$out/logs" >"$out/access.txt"
python3 "$here/verify.py" "$out/logs" | tee "$out/verified.txt"
ffmpeg -hide_banner -loglevel error -framerate 10 -i "$out/pics/prior/%04d.jpg" -framerate 10 -i "$out/pics/after/%04d.jpg" -filter_complex "[0:v]pad=iw:ih+36:0:36:color=0x122c31,drawtext=fontfile=/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf:text='BEFORE    /    TOUCH AND DISCOVERY':fontcolor=white:fontsize=16:x=16:y=9[a];[1:v]pad=iw:ih+36:0:36:color=0x184641,drawtext=fontfile=/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf:text='AFTER    /    VILLAGE LIFE':fontcolor=white:fontsize=16:x=16:y=9[b];[a][b]hstack=inputs=2[v]" -map '[v]' -frames:v 1200 -pix_fmt yuv420p -threads 2 -preset veryfast -crf 20 -movflags +faststart -an -y "$out/Comparison.mp4"
