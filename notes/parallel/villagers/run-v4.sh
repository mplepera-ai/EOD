#!/usr/bin/env bash
# Run the two schedules twice under separate profiles. Never use a user slot.
set -euo pipefail
here="$PWD/notes/parallel/villagers"
out="$(realpath -m "${1:?fresh external output path required}")"
case "$out/" in "$PWD/"*) echo "Use an external scratch path" >&2; exit 2;; esac
test "$(godot --version)" = "4.7.2.stable.official.ed1daf0bf"
mkdir "$out"
mkdir "$out"/{v4,repeat}
export PYTHONDONTWRITEBYTECODE=1
probe() {
    local folder="$1" tag="$2" marker="$3" script="$4" code=0
    local log="$out/$folder/$tag.txt"
    export HOME="$out/$folder-$tag-home"
    mkdir "$HOME"
    export XDG_DATA_HOME="$HOME/data" XDG_CACHE_HOME="$HOME/cache" XDG_CONFIG_HOME="$HOME/config"
    local args=(--headless --path game --quit-after 240 --script "$script")
    if test "$tag" = probe; then args+=(-- "$out/$folder"); fi
    timeout 480 godot "${args[@]}" >"$log" 2>&1 || code=$?
    cat "$log"
    test "$code" = 0
    if grep -Eq "ERROR:|WARNING:|Assertion failed|FATAL" "$log"; then exit 1; fi
    grep -q "^$marker" "$log"
}
probe v4 inspector DAYS_UI_OK "$here/day_controls.gd"
for folder in v4 repeat; do
    probe "$folder" probe DAYS_OK res://prototypes/eod_agents/day_probe.gd
    python3 "$here/audit_days.py" "$out/$folder" | tee "$out/$folder/audit.txt"
done
for file in "$out/repeat"/*; do cmp "$file" "$out/v4/$(basename "$file")"; done
echo V4_REPLAY_OK
