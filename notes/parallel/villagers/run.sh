#!/usr/bin/env bash
# From the repository root. Use a fresh scratch path outside the checkout.
set -euo pipefail
here="$PWD/notes/parallel/villagers"
out="$(realpath -m "${1:?new absolute output directory required}")"
test "$(godot --version)" = "4.7.2.stable.official.ed1daf0bf"
case "$out/" in "$PWD/"*) echo "Use an external scratch directory" >&2; exit 2;; esac
mkdir "$out"
mkdir "$out"/{home,raw,v1}
export HOME="$out/home" XDG_DATA_HOME="$out/home/data" XDG_CACHE_HOME="$out/home/cache"
export XDG_CONFIG_HOME="$out/home/config" PYTHONDONTWRITEBYTECODE=1
run_check() {
    local name="$1" marker="$2"
    shift 2
    local log="$out/v1/$name.txt" result=0
    timeout 300 godot --headless --path game "$@" >"$log" 2>&1 || result=$?
    cat "$log"
    test "$result" = 0
    if grep -Eq "ERROR:|WARNING:|Assertion failed|FATAL" "$log"; then exit 1; fi
    if test -n "$marker"; then grep -q "^$marker" "$log"; fi
}
run_check launcher "" --quit-after 3
run_check village "" --quit-after 3 res://preview/village_life.tscn
run_check controls CONTROLS_OK --script "$here/controls.gd"
run_check probe V1_PROBE_OK --script res://prototypes/eod_agents/probe.gd -- "$out/raw"
python3 "$here/analyze.py" "$out/raw" "$out/v1"
cat "$out/v1/summary.csv"
