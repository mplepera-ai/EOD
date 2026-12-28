#!/bin/bash
set -eu
: "${A:?Set A to a fresh absolute scratch directory}"
mkdir -p "$A/logs"
cd "$A/$1"
export HOME="$PWD/$2" XDG_DATA_HOME="$PWD/$2/data" XDG_CONFIG_HOME="$PWD/$2/config" XDG_CACHE_HOME="$PWD/$2/cache"
mkdir -p "$HOME"
log=$A/logs/$3.log
mode=$4; script=$5; shift 5
outputarg=(); if [ "$mode" != "plain" ];then outputarg=("$HOME");else mode=h;fi
args=(--headless --quit-after 3600)
if [ "$mode" != h ]; then
 : "${DISPLAY:?Start an isolated X server first}"
 export LP_NUM_THREADS=4
 args=(--rendering-method mobile --resolution "$mode" --audio-driver Dummy --max-fps 15 --disable-vsync)
fi
status=0
timeout 3600 godot --path game "${args[@]}" --script "$script" -- "${outputarg[@]}" "$@" >"$log" 2>&1 || status=$?
echo EXIT $status >>"$log"
tail -3 "$log"|cut -c1-180
if grep -Ei 'ERROR:|WARNING:|FAIL:|SCRIPT ERROR|Assertion failed' "$log";then exit 1;fi
exit $status
