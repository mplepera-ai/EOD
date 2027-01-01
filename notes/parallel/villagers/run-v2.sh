#!/usr/bin/env bash
# Use an external, fresh scratch path. All jobs are local unsaved processes.
set -euo pipefail
here="$PWD/notes/parallel/villagers"
out="$(realpath -m "${1:?new external directory required}")"
case "$out/" in "$PWD/"*) echo "Choose an external scratch directory" >&2; exit 2;; esac
test "$(godot --version)" = "4.7.2.stable.official.ed1daf0bf"
mkdir "$out"
mkdir "$out"/{v2,replay}
export PYTHONDONTWRITEBYTECODE=1
run_check() {
    local name="$1" marker="$2" script="$3" dest="$4" code=0
    local log="$dest/$name.txt"
    export HOME="$out/home-$name-$(basename "$dest")"
    mkdir "$HOME"
    export XDG_DATA_HOME="$HOME/data" XDG_CACHE_HOME="$HOME/cache" XDG_CONFIG_HOME="$HOME/config"
    local args=(--headless --path game --quit-after 60 --script "$script")
    if test "$name" != "controls"; then args+=(-- "$dest"); fi
    timeout 600 godot "${args[@]}" >"$log" 2>&1 || code=$?
    cat "$log"
    test "$code" = 0
    if grep -Eq "ERROR:|WARNING:|Assertion failed|FATAL" "$log"; then exit 1; fi
    grep -q "^$marker" "$log"
}
run_check legacy LEGACY_OK "$here/legacy.gd" "$out/v2"
run_check controls CHOICE_UI_OK "$here/choice_controls.gd" "$out/v2"
for dest in "$out/v2" "$out/replay"; do
    run_check choices CHOICES_OK res://prototypes/eod_agents/choice_probe.gd "$dest"
    run_check visits VISITS_OK "$here/visit_probe.gd" "$dest"
    for route in quiet rain; do
        digest="$(awk -v r="$route" '$1=="REFERENCE" && $2==r {print $NF}' "$out/v2/legacy.txt")"
        test -n "$digest"
        grep -q "^SURVEY $route .* state $digest$" "$dest/visits.txt"
    done
done
for file in "$out/replay"/*; do cmp "$file" "$out/v2/$(basename "$file")"; done
python3 "$here/compare.py" "$out/v2" | tee "$out/v2/join.txt"
cat "$out/v2/comparison.csv"
echo V2_REPLAY_OK
