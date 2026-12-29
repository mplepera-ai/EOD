#!/usr/bin/env bash
# Use a clean checkout with full history, official Godot and a Vulkan display.
# This serialized recipe favors simple reproduction over run time.
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1
a=$(realpath -m "${1:?new output directory outside the checkout}")
here="$PWD/notes/1e-2"
p=76e07b073d5c47e57dbcc759085ce8253df879a3
test "$(godot --version)" = 4.7.2.stable.official.ed1daf0bf
git merge-base --is-ancestor "$p" HEAD
test "$(git rev-parse "$p:game")" = 7ebca052deb3835f34657608954c08f0b967d248
git diff --exit-code "$p" HEAD -- game/tests notes/1e-1 notes/1e-1b
mkdir "$a"
mkdir "$a"/{base,logs,pics,home}
progress() {
    printf '%s %s\n' "$(date -u +%FT%TZ)" "$*" >> "$a/progress.txt"
}
git diff --exit-code HEAD -- game notes/1e-2/*.gd
progress "HEAD $(git rev-parse HEAD) game $(git rev-parse HEAD:game)"
sha256sum "$here"/*.gd >"$a/probes.sha256"
git archive "$p" game | tar -xC "$a/base"
run() {
    local name=$1 size=$2 script=$3 flags=(--headless --quit-after 600)
    shift 3
    local home="$a/home/${PROFILE:-$name}" dir="$a/pics/$name" log="$a/logs/$name.log" status=0
    mkdir -p "$home" "$dir"
    if [[ "$size" = head ]];then
        size=1280x720
    else
        flags=(--rendering-method mobile --audio-driver Dummy --disable-vsync --max-fps 15)
        set -- "$dir" "$@"
    fi
    HOME="$home" XDG_DATA_HOME="$home/data" XDG_CONFIG_HOME="$home/config" XDG_CACHE_HOME="$home/cache" \
        timeout 4200 godot --path "${GAME:-game}" --resolution "$size" "${flags[@]}" --script "$here/$script.gd" -- "$@" >"$log" 2>&1 || status=$?
    echo EXIT "$status" >> "$log"
    if grep -E 'ERROR:|WARNING:|Assertion failed|FATAL|FAIL:' "$log"; then exit 1; fi
    test "$status" = 0
    progress "$name exit 0 $(tail -2 "$log" | head -1)"
}
for scenario in rain silence focus; do
    for op in write read; do
        GAME="$a/base/game" PROFILE=base-$scenario run base-$scenario-$op head adjacent "$scenario" "$op"
        PROFILE=revised-$scenario run revised-$scenario-$op head adjacent "$scenario" "$op"
    done
done
for tick in 12 24 96; do
    for op in write read; do
        PROFILE=offer-$tick run offer-$tick-$op head offers "$tick" "$op"
    done
done
GAME="$a/base/game" run base-double head double
run revised-double head double
run proof head logic
run fit head fit
run navigation head navigation
for route in rain silence; do
    GAME="$a/base/game" run parent-$route head routes "$route" plain 1x
    for rate in 1x Fast; do
        for view in plain read; do
            run "$route-$view-$rate" head routes "$route" "$view" "$rate"
        done
    done
done
for pair in "offers 1280x720" "locks 832x468" "normal 1280x720" "small 640x360" "wide 960x432" "tablet 1024x768" "early 832x468" "late 832x468" "water 832x468" "double 832x468" "film 640x360";do
    read -r name res <<< "$pair"
    run "$name" "$res" inspect "$name"
done
ffmpeg -hide_banner -loglevel error -framerate 4 -i "$a/pics/film/%04d.jpg" -c:v libx264 -crf 18 -pix_fmt yuv420p -movflags +faststart -an "$a/walkthrough.mp4"
run desktop 832x468 live 1x 1800
run fast 960x540 live Fast 108

# Both inherited scripts include live runs. Preserve the original checkers.
git worktree add --detach "$a/parent" "$p"
(cd "$a/parent" && bash notes/1e-1/run.sh "$a/inherited")
bash notes/1e-1/run.sh "$a/candidate"
cmp "$a/inherited/logs/reference.log" "$a/candidate/logs/reference.log"
python3 notes/1e-1/test_fast.py "$a/candidate/logs/reference.log" >"$a/logs/candidate-v1.log"
echo EXIT 0 >>"$a/logs/candidate-v1.log"
e=notes/1e-1b/evidence
{
    python3 notes/1e-1b/verify.py | cmp - "$e/verified.txt"
    python3 notes/1e-1b/access.py | cmp - "$e/access.txt"
    python3 notes/1e-1b/stats.py "$e/logs" | cmp - "$e/stats.json"
    python3 notes/1e-1b/tables.py "$e/stats.json" | cmp - notes/1e-1b/activity.md
    python3 notes/1e-1/check.py | cmp - notes/1e-1/evidence/check.txt
    python3 notes/1e-1/check.py "$e/regression/candidate" | cmp - "$e/regression/candidate/check.txt"
    python3 notes/1e-1/test_fast.py "$e/regression/candidate/logs/reference.log" --live "$e/controls/"{overshoot,stall-106,stall-107}.log
    echo RETAINED_OK
    python3 notes/1e-1/test_fast.py "$a/inherited/logs/reference.log" --live "$e/controls/"{overshoot,stall-106,stall-107}.log
    echo V1_OK
    echo EXIT 0
} >"$a/logs/v1.log"
bash notes/1e-1b/run.sh "$a/village"
git archive --format=zip -o "$a/play.zip" HEAD game notes/1e-2/PLAY.md
unzip -qt "$a/play.zip"
unzip -q "$a/play.zip" -d "$a/project"
diff -qr --exclude=.godot game "$a/project/game"
GAME="$a/project/game" run project head inspect _ normal
GAME="$a/project/game" run extracted 1280x720 inspect offers
home="$a/home/startup-zip"
mkdir "$home"
HOME="$home" XDG_DATA_HOME="$home/data" XDG_CONFIG_HOME="$home/config" XDG_CACHE_HOME="$home/cache" \
    timeout 900 godot --path "$a/project/game" --resolution 1280x720 --rendering-method mobile \
    --audio-driver Dummy --max-fps 15 --disable-vsync --quit-after 40 res://preview/village_life.tscn \
    >"$a/logs/startup-zip.log" 2>&1
echo EXIT 0 >>"$a/logs/startup-zip.log"
GAME="$a/project/game" run package 960x540 live Fast 108
python3 "$here/verify.py" "$a" | tee "$a/verified.txt"
python3 "$here/negative_controls.py" "$a" | tee "$a/controls.txt"
progress "WHY_VERIFIED and negative controls complete"
