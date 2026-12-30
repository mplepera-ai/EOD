#!/usr/bin/env bash
# Run from a separate checkout at the B5a handoff. Requires a working X11
# Vulkan display. Only the disposable output directory is written.
set -euo pipefail
notes=notes/parallel/building
ev="$PWD/$notes/B5"
review="$PWD/$notes/B5a"
proto=game/prototypes/eod_build
prior=2711ebe0c07b4e90a15041ac6c41fb99f15d7856
before=207a43f6226d5f2e9fb63720731d258ec6379e28
after=d052bbf554dd19ab0c156d2d9ced28a2f634bcc3
scratch="$(mktemp -d)"
echo "Disposable output in $scratch"
test_home() {
    export XDG_DATA_HOME="$scratch/homes/$1/data"
    export XDG_CONFIG_HOME="$scratch/homes/$1/config"
    export XDG_CACHE_HOME="$scratch/homes/$1/cache"
    mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
}
test_home version
test "$(godot --version)" = 4.7.2.stable.official.ed1daf0bf
sha256sum "$(command -v godot)"
python3 -c 'import sys; sys.exit(0 if __debug__ else 1)'
test "$(git rev-parse "$before^")" = 70506c83c8c6b0232002a381bc871cddda9b4ad5
test "$(git rev-parse "$before^^")" = "$prior"
test "$(git rev-parse "$after^")" = "$before"
git diff --exit-code "$after" HEAD -- game
git diff --exit-code "$before" HEAD -- . ":!$proto/" ":!$notes/B5a/" ":!$notes/HANDOFF.md"
git diff --check "$before" HEAD
sha256sum -c "$notes/B5a/checksums.sha256"
for rev in prior before after; do
    mkdir "$scratch/$rev"
    git archive "${!rev}" game "$notes" notes/1e-1b notes/1e-2 | tar -xf - -C "$scratch/$rev"
done
(cd "$scratch/prior" && sha256sum -c "$notes/B4a/checksums.sha256")
(cd "$scratch/before" && sha256sum -c "$notes/B5/checksums.sha256")

# Reuse the exact checked-in B5 stage commands, including the independent
# cancellation driver, older cold readers, 29 direct launches and real film.
block() {
    awk -v heading="## $2" '
        $0 == heading {section=1; next}
        section && /^```bash$/ {body=1; next}
        body && /^```$/ {done=1; exit}
        body {print}
        END {if (!done) exit 1}' "$1"
}
block "$ev/reproduce.md" "Prior controls" > "$scratch/old.sh"
source "$scratch/old.sh"
(cd "$scratch/prior" && bash "$scratch/focus.sh" "$scratch/original") > "$scratch/original.txt"
diff -rq "$scratch/original" "$scratch/baseline"
test_home prior-withdraw
godot --headless --path "$scratch/prior/game" -s res://prototypes/eod_build/test_withdrawal.gd > "$scratch/prior-withdraw.txt" 2>&1
echo exit=0 >> "$scratch/prior-withdraw.txt"
cmp "$scratch/prior-withdraw.txt" "$notes/B4a/combined.txt"

# A separate B5 writer provides the old packets for cross-version checks.
test_home before-b5
game="$scratch/before/game"
godot --headless --path "$game" -s res://prototypes/eod_build/test_temple.gd > "$scratch/test-rev0.txt" 2>&1
cmp "$scratch/test-rev0.txt" "$ev/test-temple.txt"
mkdir "$scratch/rev0"
for mode in write read; do
    test_home "before-$mode"
    godot --headless --path "$game" -s res://prototypes/eod_build/temple_probe.gd -- "$mode" "$scratch/rev0" > "$scratch/rev0-$mode.txt" 2>&1
    cmp "$scratch/rev0-$mode.txt" "$ev/$mode.txt"
done
for f in "$ev"/*.jsonl "$ev"/restart.json; do cmp "$f" "$scratch/rev0/${f##*/}"; done

# Test the same new script against the old game without patching its source.
test_home feedback-before
rc=0
godot --headless --path "$game" -s "$scratch/after/$proto/test_temple_feedback.gd" > "$scratch/feedback-before.txt" 2>&1 || rc=$?
echo exit="$rc" >> "$scratch/feedback-before.txt"
test "$rc" = 1
cmp "$scratch/feedback-before.txt" "$review/feedback-before.txt"
source "$review/histories.sh"
cmp "$scratch/feedback-final1.txt" "$review/feedback-after.txt"
for f in home.jsonl restart.json; do cmp "$scratch/final1/$f" "$review/$f"; done
python3 -B "$review/compare_histories.py" "$scratch/rev0" "$scratch/final1" | tee "$scratch/delta.txt"
cmp "$scratch/delta.txt" "$review/delta.txt"
test_home packet-compare
godot --headless --path "$scratch/after/game" -s "$review/compare_packets.gd" -- "$scratch/rev0" "$scratch/final1" > "$scratch/packets.txt" 2>&1
cmp "$scratch/packets.txt" "$review/packets.txt"

# The B5 mutation test takes a directory with an audit program and input data.
mkdir "$scratch/mutations"
cp "$ev/audit.py" "$scratch/final1/"*.jsonl "$scratch/final1/restart.json" "$scratch/mutations/"
block "$ev/review.md" "Ledger controls" | sed '1s|notes/parallel/building/B5|"$scratch/mutations"|' > "$scratch/reject.sh"
source "$scratch/reject.sh" > "$scratch/reject.txt"
cmp "$scratch/reject.txt" "$ev/reject.txt"

# This runs the full benchmark in sequence on B5 and B5a. Each must exit 1
# with exactly the inherited P1A3 failure and identical normalized output.
block "$ev/reproduce.md" "Startup, village and benchmark" > "$scratch/launch.sh"
source "$scratch/launch.sh"

# Native input, with default emulation, viewport and mouse controls.
renderer=(--display-driver x11 --rendering-method mobile --rendering-driver vulkan --audio-driver Dummy --disable-vsync)
for rev in before after; do
    for size in 640x360 1280x720; do
        test_home "input-$rev-$size"
        log="$scratch/input-$rev-$size.txt"
        rc=0
        godot --path "$scratch/$rev/game" "${renderer[@]}" --resolution "$size" --fixed-fps 20 \
          --script "$scratch/after/$proto/test_temple_input.gd" -- --b5 > "$log" 2>&1 || rc=$?
        echo exit="$rc" >> "$log"
        if grep -Eq 'ERROR|WARNING' "$log"; then cat "$log"; exit 1; fi
        if [[ $rev == before ]]; then test "$rc" = 1; else test "$rc" = 0; fi
        # Driver and GPU names can differ. Compare only test output.
        diff -u <(sed -n '/^INPUT /,$p' "$review/input-$rev-$size.txt") <(sed -n '/^INPUT /,$p' "$log")
    done
    # Keep the engine's frame processing enabled for the original pause probe.
    test_home "automatic-$rev"
    log="$scratch/automatic-$rev.txt"
    rc=0
    godot --path "$scratch/$rev/game" "${renderer[@]}" --resolution 640x360 --fixed-fps 20 \
      --script "$review/live-input.gd" -- --b5 > "$log" 2>&1 || rc=$?
    if grep -Eq 'ERROR|WARNING' "$log"; then cat "$log"; exit 1; fi
    grep -Fx 'live scene default emulation=true processing=true' "$log"
    grep '^PROBE mouse .*paused=true tick=9 .*success=true$' "$log"
    if [[ $rev == before ]]; then
        test "$rc" = 1
        grep '^PROBE touch .*paused=false tick=12 .*success=false$' "$log"
    else
        test "$rc" = 0
        grep '^PROBE touch .*paused=true tick=9 .*success=true$' "$log"
    fi
done
block "$ev/reproduce.md" "Render and capture" > "$scratch/capture.sh"
source "$scratch/capture.sh"
echo "B5a checks complete. Review the fresh film and captures in $scratch."
