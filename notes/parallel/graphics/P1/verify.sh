#!/bin/bash
set -euo pipefail
out=$(mktemp -d)
echo "G5a verification in $out"
: "${DISPLAY:?Provide a dedicated X11 test display}"
case "$DISPLAY" in
    :*|127.0.0.1:*) ;;
    *) echo "Use a private local display" >&2; exit 2 ;;
esac
review=$PWD/notes/parallel/graphics/G5a
sed 's/startswith(":")/startswith((":", "127.0.0.1:"))/' "$review/pointer.py" >"$out/pointer.py"
cp "$review/rendered.gd" "$out/"
source_pin=d9e0ebe84339fb21f51d79ec25e14f1854536dfe
git merge-base --is-ancestor "$source_pin" HEAD
git diff --exit-code "$source_pin" HEAD -- game/prototypes/eod_visual
git diff --exit-code HEAD -- game
sed "s/^code=.*/code=$(git rev-parse HEAD)/" "$review/revision.sh" >"$out/revision.sh"
fresh_profile() {
 export HOME="$out/home-$1" XDG_DATA_HOME="$out/home-$1/data" XDG_CONFIG_HOME="$out/home-$1/config" XDG_CACHE_HOME="$out/home-$1/cache"
 mkdir -p "$HOME"
}
fresh_profile inputs
bash "$out/revision.sh" "$out/revision" inputs
art=res://prototypes/eod_visual
for suite in check labor/check construction/check village/check sanctuary/check atelier/check village/selection_check; do
 godot --headless --path game --script "$art/$suite.gd"
done
git show 6c11be6:notes/1b-gameplay-prompts/parallel/audit-2026-12-30/EOD-G5a-probe.gd > "$out/EOD-G5a-probe.gd"
godot --headless --path game --quit-after 180 --script "$out/EOD-G5a-probe.gd"
fresh_profile rendered
godot --path game --audio-driver Dummy --disable-vsync --rendering-method mobile --rendering-driver vulkan --resolution 640x360 --script "$art/village/selection_check.gd"
fresh_profile pointer
timeout 1200 python3 -u "$out/pointer.py" game "$out/pointer" | tee "$out/native.txt"
grep 'G5A_RENDERED presses=30 releases=30 failures=0' "$out/native.txt"
for expected in "$review/pointer-after/"*.png;do cmp "$expected" "$out/pointer/${expected##*/}";done
test "$(find "$out/pointer" -name '*.png' | wc -l)" = 36
echo "G5A_ARCHIVE_OK 30 captions, 2 published full frames, 4 additional full frames"
for dim in 640x360 1280x720 2400x1080; do
 fresh_profile "draft-$dim"
 mkdir -p "$out/draft/$dim"
 godot --path game --audio-driver Dummy --disable-vsync --rendering-method mobile --rendering-driver vulkan --resolution "$dim" --script "$art/village/capture.gd" -- "$out/draft/$dim" draft
done
for part in controls captures film; do
 fresh_profile "revision-$part"
 bash "$out/revision.sh" "$out/revision" "$part"
done
fresh_profile revision-timing
bash "$out/revision.sh" "$out/revision" timing
for pair in 'timing revised-360' 'oldsmall previous-360' 'oldlarge previous-720' 'large revised-720' 'reduced compact-720';do
 read -r folder file <<<"$pair"
 f="$out/revision/$folder/timing.csv"
 test "$(wc -l <"$f")" = 481
 diff -u <(cut -d, -f1-3,5- "$f") <(cut -d, -f1-3,5- "notes/parallel/graphics/G5a/timing/$file.csv")
 echo "COUNTERS_OK $file 480"
done

fresh_profile revision-assemble
bash "$out/revision.sh" "$out/revision" assemble
python3 - "$out/draft" "$review/logs/draft.txt" <<'CHECK'
from hashlib import sha256
from pathlib import Path
import sys

rows = Path(sys.argv[2]).read_text().splitlines()[1:-1]
if len(rows) != 39:
    sys.exit("Expected 39 G5a draft captures")
for row in rows:
    name, status, old, expected = row.split()
    if sha256((Path(sys.argv[1]) / name).read_bytes()).hexdigest() != expected:
        sys.exit("Changed view " + name)
print("G5A_DRAFT_OK 39")
CHECK
