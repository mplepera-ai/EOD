#!/usr/bin/env bash
# From repository root on Linux, with a Vulkan display and Godot 4.7.2.
set -euo pipefail
P=78be78bef9000a1a8fa5826aa676a671aeaab4b8
D=e2d20e8817d31e60788e9af316e5213f9694d02d
B=71b7832bd48e8c072a1bbeeb8b7012a705fe6078
DOC=e8c0adc18ade80317fa280f67f163a7e0607fc6d
OUT=$(realpath -m "${1:?provide a new, nonexistent output directory}")
HERE=$PWD/notes/1e-1
mkdir "$OUT"
mkdir "$OUT"/{logs,parent,donor,pics,docs}
test "$(godot --version)" = 4.7.2.stable.official.ed1daf0bf
git archive "$P" game notes/{1d3-3a,1d3-3,1d3-2} | tar -xC "$OUT/parent"
cp -r "$OUT/parent/game" "$OUT/donor/"
git diff --name-only "$B" "$D" -- game > "$OUT/files"
test "$(wc -l <"$OUT/files")" = 5
mapfile -t files <"$OUT/files"
git archive "$D" "${files[@]}" | tar -xC "$OUT/donor"
git archive "$DOC:notes/1b-gameplay-prompts/post-audit" | tar -xC "$OUT/docs"

launch() {
    local name=$1 size=$2 project=$3
    shift 3
    local dir="$OUT/home/${PROFILE:-$name}" pics="$OUT/pics/$name"
    local log="$OUT/logs/$name.log" result=0
    mkdir -p "$dir" "$pics"
    local flags=(--rendering-method mobile --audio-driver Dummy --disable-vsync --max-fps 15)
    local args=("$pics")
    if [[ $size = head ]]; then
        flags=(--headless --quit-after 120)
        size=1280x720
        args=()
    fi
    if [[ -n ${ARGS:-} ]]; then
        local extra
        read -ra extra <<<"$ARGS"
        args+=("${extra[@]}")
    fi
    HOME="$dir" XDG_DATA_HOME="$dir/data" XDG_CONFIG_HOME="$dir/config" XDG_CACHE_HOME="$dir/cache" \
        timeout "${WAIT:-900}" godot --path "$project" --resolution "$size" "${flags[@]}" "$@" -- "${args[@]}" >"$log" 2>&1 || result=$?
    echo EXIT "$result" >> "$log"
    echo "$name exit $result"
    if grep -E 'ERROR:|WARNING:|Assertion failed|FATAL|FAIL:' "$log"; then exit 1; fi
    test "$result" = 0
}

launch smoke 1280x720 "$OUT/parent/game" --quit-after 16 res://preview/sacred_focus.tscn
launch smoke-port 1280x720 game --quit-after 16 res://preview/touch_discovery.tscn
for state in before final; do
    project=game
    if [[ $state == before ]]; then project=$OUT/donor/game; fi
    for scene in sacred_focus touch_discovery; do
        for pair in 'Fast F8' 'Pause F7'; do
            ARGS="$scene $pair" launch "$state-$scene-${pair% *}" head "$project" --script "$OUT/docs/review-1e1/port_check.gd"
        done
    done
done
launch reference head "$OUT/parent/game" --script "$HERE/reference.gd"
for name in clock edges profiles; do launch "$name" head game --script "$HERE/$name.gd"; done
for route in actions normal restart small tablet wide orbit quiet reduced grow silence late; do
    size=1280x720
    case "$route" in
        small) size=640x360 ;;
        wide) size=960x432 ;;
        tablet) size=1024x768 ;;
        late) size=832x468 ;;
        restart)
            ARGS=restart PROFILE=normal launch normal-restart "$size" game --script res://preview/discovery_capture.gd
            continue ;;
    esac
    ARGS="$route" launch "$route" "$size" game --script res://preview/discovery_capture.gd
done
EOD_DISPOSABLE=yes launch checkpoints 832x468 game --script "$HERE/worker.gd"
launch meaning 832x468 game --script "$HERE/meaning.gd"
launch paired 1280x720 game --script "$PWD/notes/1d3-1/paired.gd"
ARGS=0 launch inherited-worker 1280x720 game --script "$PWD/notes/1d3-3/workers.gd"
ARGS=56 launch shutdown 1280x720 game --script "$PWD/notes/1d3-3/shutdown.gd"
ARGS='Fast 108' launch fast 960x540 game --script "$HERE/live.gd"
ARGS='1x 1800' WAIT=3300 launch desktop 832x468 game --script "$HERE/live.gd"
for v in 1c1 1c2 1d1 1d2 1d3; do
    python3 -u "notes/$v/restart.py" "$OUT/restart-$v" > "$OUT/logs/restart-$v.log" 2>&1
done
python3 -u notes/1d3-1/verify.py "$OUT/startup" "$OUT/docs/evidence" > "$OUT/logs/startup.log" 2>&1
python3 -u "$OUT/parent/notes/1d3-3a/verify.py" "$OUT/d1-parent" > "$OUT/logs/parent.log" 2>&1
python3 -u notes/1d3-3a/verify.py "$OUT/d1-port" > "$OUT/logs/port.log" 2>&1
python3 "$HERE/check.py" "$OUT"
