#!/usr/bin/env bash
set -eu
root=$(realpath "$1")
shift
for v in "$@"; do
 (
 export XDG_DATA_HOME="$root/home-$v"
 godot --headless --path "$root/$v" --script res://performance/pass_a6_semantic_capture.gd -- "$root/$v-156.json" "$v"
 godot --headless --path "$root/$v" --script res://performance/pass_a61_semantic_capture.gd -- "$root/$v-600.json" "$v" 600
 ) > "$root/$v-capture.txt" 2>&1 &
done
wait
for v in "$@"; do
 cat "$root/$v-capture.txt"
 grep -q 'COMPLETE ticks=600' "$root/$v-capture.txt"
 if grep -E 'ERROR|WARNING' "$root/$v-capture.txt"; then exit 1; fi
done
