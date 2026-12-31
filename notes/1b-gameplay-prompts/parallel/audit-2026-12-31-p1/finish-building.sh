#!/usr/bin/env bash
# Continue only the combined B5a run stopped at B4/village.txt.
# Run from the clean candidate root with the retained output and the old merge.
set -euo pipefail
scratch=$(realpath "${1:?B5a scratch directory}")
old=${2:?reconstructed previous consolidation commit}
test "$(git rev-parse HEAD)" = 17cc7ebff3da7a36b0c3be278fc1bc1d2fb16060
test "$(git rev-parse "$old^{tree}")" = 955ffecf65e90bfac3361eb253880168be1ffb25
test "$(godot --version)" = 4.7.2.stable.official.ed1daf0bf
test -z "$(git status --porcelain)"
notes=notes/parallel/building
ev="$PWD/$notes/B5"
review="$PWD/$notes/B5a"
proto=game/prototypes/eod_build
test -s "$scratch/packets.txt"
cmp "$scratch/reject.txt" "$ev/reject.txt"
cmp "$scratch/packets.txt" "$review/packets.txt"
cmp "$scratch/logs-before/logic.txt" "$notes/B4/village.txt"
diff -qr --exclude=.godot game "$scratch/after/game"
work=$(mktemp -d)
echo "Cross-check logs in $work"
# Extract the published shell functions and the logic section in place.
sed -n '/^test_home() {/,/^}/p; /^block() {/,/^}/p' "$review/verify.sh" > "$work/helpers.sh"
source "$work/helpers.sh"
block "$notes/B4/reproduce.md" "Startup and compatibility" > "$work/startup.sh"
block "$ev/reproduce.md" "Startup, village and benchmark" > "$work/launch.sh"
cmp "$work/startup.sh" "$scratch/startup.sh"
cmp "$work/launch.sh" "$scratch/launch.sh"
sed -n '/^    ($/,/^    ) > .*logic.txt.*2>\&1$/p' "$work/startup.sh" > "$work/logic.sh"
grep -q '1e-2/offers.gd' "$work/logic.sh"
for rev in foundation original; do
    pin=340fc72723a1998ed83f7101782ff086976d102b
    if [[ $rev == original ]]; then pin="$old"; fi
    root="$work/$rev"
    out="$work/logs-$rev"
    project="$root/game"
    mkdir "$root" "$out"
    git archive "$pin" game notes/1e-1b notes/1e-2 | tar -xf - -C "$root"
    source "$work/logic.sh"
    if grep -E 'ERROR:|WARNING:|Assertion failed|FATAL|FAIL:' "$out/logic.txt"; then exit 1; fi
    cmp "$scratch/logs-after/logic.txt" "$out/logic.txt"
    sha256sum "$out/logic.txt"
done
python3 - "$scratch" <<'PY'
from pathlib import Path
import sys
root = Path(sys.argv[1])
before, after = [(root / ("logs-" + k) / "logic.txt").read_bytes() for k in ["before", "after"]]
a, b = b"Hungry. No meal was offered.", b" Hungry, with no meal offered."
if before.count(a) != 5 or before.count(b) != 24 or before.replace(a, b"No meal was offered.").replace(b, b"") != after:
    sys.exit("Unexplained B4 transcript change")
print("EXACT_TRANSCRIPT_MATCH Foundation and previous consolidation. Only 5 and 24 established wording changes.")
PY
# Execute every remaining original comparison, launch, input and film command.
rev=after
root="$scratch/after"
project="$root/game"
out="$scratch/logs-after"
game="$scratch/after/game"
sed -n '/^for file in default village normalized/,$p' "$work/startup.sh" > "$work/remainder.sh"
sed -n '/^source .*startup.sh/,$p' "$work/launch.sh" | tail -n +2 >> "$work/remainder.sh"
sed -n '/^source .*launch.sh/,$p' "$review/verify.sh" | tail -n +2 >> "$work/remainder.sh"
grep -q 'PROBE touch' "$work/remainder.sh"
grep -q 'B5a checks complete' "$work/remainder.sh"
source "$work/remainder.sh"
