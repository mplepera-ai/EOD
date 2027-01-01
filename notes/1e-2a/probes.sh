#!/usr/bin/env bash
# Run from a clean candidate checkout with a Vulkan display and full history.
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1
root=$(realpath -m "${1:?new external output directory}")
parent=7156d5c8ac0216bc169156a94a5b321b247c61db
here="$PWD/notes/1e-2a"
test -z "$(git status --porcelain)"
test "$(godot --version)" = 4.7.2.stable.official.ed1daf0bf
git merge-base --is-ancestor "$parent" HEAD
test "$(git rev-parse "$parent:game")" = ece162075f7c2b0af82dd29674770b2ef3a06f54
test "$(git rev-parse HEAD:game)" = fd10bb8486f052cfbd3868e63f1f4c4b68dea23f
mkdir "$root"
mkdir "$root"/{logs,home,pics}
git worktree add --detach "$root/parent" "$parent"
(cd "$root/parent" && python3 notes/1e-2/verify.py) > "$root/historical.log"
sed '/check(card.title/i\				print("PAGES ",JSON.stringify([t,a,g.hud.pages,card.copy]))' notes/1e-2/fit.gd > "$root/fit-breaks.gd"
probe() {
    local name=$1 script=$2 flags=(--headless --quit-after 1500) status=0
    shift 2
    local profile="$root/home/${PROFILE:-$name}" log="$root/logs/$name.log"
    mkdir -p "$profile" "$root/pics/$name"
    if [[ -n ${SIZE:-} ]]; then
        flags=(--resolution "$SIZE" --rendering-method mobile --max-fps 15 --disable-vsync --audio-driver Dummy)
        set -- "$root/pics/$name" "$@"
    fi
    [[ $script = /* ]] || script="$here/$script.gd"
    local cmd=(timeout 5000 godot --path "$project/game" "${flags[@]}" --script "$script" -- "$@")
    echo "$(date -u +%FT%TZ) START $name $(git -C "$project" rev-parse HEAD) $(sha256sum "$script") HOME=$profile $(printf '%q ' "${cmd[@]}")" >> "$root/progress.txt"
    HOME="$profile" XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache" \
        "${cmd[@]}" > "$log" 2>&1 || status=$?
    echo EXIT "$status" >> "$log"
    echo "$(date -u +%FT%TZ) END $name exit=$status $(sha256sum "$log")" >> "$root/progress.txt"
    if grep -E 'ERROR:|WARNING:|Assertion failed|FATAL|FAIL:' "$log"; then exit 1; fi
    test "$status" = 0
}
project="$root/parent"
for phase in before after; do
    for route in silence rain; do
        probe "$phase-$route" census "$route"
        if [[ $phase == before ]]; then
            probe "integrated-$route" "$project/notes/1e-2/routes.gd" "$route" plain 1x
        fi
    done
    SIZE=640x360 probe "delta-$phase" "$here/extra/film-$phase.gd" film
    probe "$phase-open" open
    probe "$phase-breaks" "$root/fit-breaks.gd"
    for size in 640x360 832x468 1280x720; do
        for mode in normal large; do
            SIZE=$size probe "$phase-$size-$mode" cards "$phase" "$mode" "$(git -C "$project" rev-parse HEAD)"
        done
    done
    if [[ $phase == before ]]; then
        result=0
        python3 "$here/review.py" red "$root/logs/before-640x360-normal.log" > "$root/red.txt" || result=$?
        echo EXIT "$result" >> "$root/red.txt"
        test "$result" = 1 && grep -qx 'RED both defects reproduced' "$root/red.txt" || exit 1
    fi
    project="$PWD"
done
for tick in 0 24 36; do
    for op in write read; do PROFILE=fixture-$tick probe "records-$tick-$op" records "$tick" "$op"; done
done
SIZE=832x468 probe replacement replacement
probe anchors anchors
probe defensive defensive
grep -Fxq 'DEFENSIVE 109 checks, 0 failures' "$root/logs/defensive.log"
for route in silence rain; do probe "times-$route" save_times "$route"; done
python3 "$here/review.py" "$root/logs" "${2:?fresh suite output}" | tee "$root/review.txt"
python3 "$here/challenge.py" "$root/logs" | tee "$root/challenge.txt"
