#!/usr/bin/env bash
set -eu
root=$(realpath "$1")
for v in A5 A6 A61 fix A62; do
  XDG_DATA_HOME="$root/restore-$v" godot --headless --path "$root/$v" --script "$PWD/audit/mobile/pass-a6.2/scripts/continuation.gd" --quit-after 600 > "$root/$v-restore.txt" 2>&1
  grep -q '^CONTINUATION_OK' "$root/$v-restore.txt"
  if grep -E 'ERROR|WARNING' "$root/$v-restore.txt"; then exit 1; fi
  cmp "$root/A5-restore.txt" "$root/$v-restore.txt"
done
cat "$root/A5-restore.txt"
