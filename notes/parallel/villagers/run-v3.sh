#!/usr/bin/env bash
# Read the V2 evidence in place. Write all new output outside the worktree.
set -euo pipefail
here="$PWD/notes/parallel/villagers"
out="$(realpath -m "${1:?fresh external output path required}")"
case "$out/" in "$PWD/"*) echo "Use an external scratch path" >&2; exit 2;; esac
test "$(godot --version)" = "4.7.2.stable.official.ed1daf0bf"
mkdir "$out"
mkdir "$out"/{v3,repeat}
export PYTHONDONTWRITEBYTECODE=1
check() {
    local folder="$1" tag="$2" marker="$3" script="$4" code=0
    local log="$out/$folder/$tag.txt"
    export HOME="$out/$folder-$tag-home"
    mkdir "$HOME"
    export XDG_DATA_HOME="$HOME/data" XDG_CACHE_HOME="$HOME/cache" XDG_CONFIG_HOME="$HOME/config"
    local args=(--headless --path game --quit-after 160 --script "$script")
    if test "$tag" != controls; then args+=(-- "$out/$folder"); fi
    timeout 600 godot "${args[@]}" >"$log" 2>&1 || code=$?
    cat "$log"
    test "$code" = 0
    if grep -Eq "ERROR:|WARNING:|Assertion failed|FATAL" "$log"; then exit 1; fi
    grep -q "^$marker" "$log"
}
check v3 controls CREW_UI_OK "$here/crew_controls.gd"
for folder in v3 repeat; do
    check "$folder" crew CREW_OK res://prototypes/eod_agents/crew_probe.gd
    check "$folder" priority PRIORITY_OK "$here/priority_probe.gd"
    python3 "$here/audit_crew.py" "$out/$folder" | tee "$out/$folder/audit.txt"
done
for file in "$out/repeat"/*; do cmp "$file" "$out/v3/$(basename "$file")"; done
cat "$out/v3/summary.csv"
echo V3_REPLAY_OK
