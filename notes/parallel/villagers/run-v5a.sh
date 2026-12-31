#!/usr/bin/env bash
# Run from the repository root. The old inspector runs from an archive,
# with its own profile. Pass "full" for V1–V5 and the project suite.
set -euo pipefail
here="$PWD/notes/parallel/villagers"
out="$(realpath -m "${1:?fresh external output path required}")"
mode="${2:-inspect}"
case "$out/" in "$PWD/"*) echo "Choose an external scratch directory" >&2; exit 2;; esac
case "$mode" in inspect|full) ;; *) exit 2;; esac
test "$(godot --version)" = "4.7.2.stable.official.ed1daf0bf"
export PYTHONDONTWRITEBYTECODE=1
pin=5c7e46ba949e79049acea17599ab001ff9c2f716
mkdir "$out"
mkdir "$out"/{base,before,after}
git archive "$pin" game | tar -x -C "$out/base"
profile() {
    export HOME="$out/home-$1"
    mkdir "$HOME"
    export XDG_DATA_HOME="$HOME/data" XDG_CACHE_HOME="$HOME/cache" XDG_CONFIG_HOME="$HOME/config"
}
inspect() {
    local which="$1" project="$2" code=0 log="$out/$1/probe.txt"
    profile "$which"
    timeout 360 godot --headless --path "$project" --quit-after 180 \
        --script "$here/inspect_v5a.gd" -- "$which" "$out/$which" >"$log" 2>&1 || code=$?
    cat "$log"
    test "$code" = 0
    if grep -Eq 'ERROR:|WARNING:|Assertion failed|FATAL' "$log"; then exit 1; fi
    grep -q "^INSPECTION_OK $which" "$log"
}
inspect before "$out/base/game"
inspect after game
cmp "$out/before/receipts.jsonl" "$out/after/receipts.jsonl"
echo RECEIPTS_MATCH
if test "$mode" = inspect; then exit 0; fi

# Independent functional replays, each with its own output and profiles.
# Run the project suite separately once all five have finished.
pids=()
for v in v1 v2 v3 v4 v5; do
    (cd "$here/$v" && sha256sum --check --quiet SHA256SUMS)
    script="run-$v.sh"
    if test "$v" = v1; then script="run.sh"; fi
    bash "$here/$script" "$out/$v" >"$out/$v.txt" 2>&1 &
    pids+=("$!")
done
failed=0
for pid in "${pids[@]}"; do wait "$pid" || failed=1; done
if test "$failed" != 0; then echo "Check $out/v*.txt" >&2; exit 1; fi

# Check deterministic files against the original evidence. Timings and
# capture metadata are deliberately excluded from the comparison.
compare() {
    local v="$1" file
    shift
    for file in "$@"; do
        cmp "$here/$v/$file" "$out/$v/$v/$file"
        (cd "$out/$v" && sha256sum "$v/$file") >> "$out/matched.sha256"
    done
    echo "$v MATCH $#"
}
(cd "$out/v1/raw" && sha256sum -c "$here/v2/motion-before.sha256")
compare v1 {quiet,rain}.{json,csv}.gz {expiry,histograms,summary,ticks,trips}.csv probe.txt
compare v2 comparison.csv drivers.csv sensitivity.csv scenarios.jsonl {quiet,rain}-{controls.json,legacy.csv,pairs.jsonl.gz,visits.csv}
compare v3 summary.csv workers.csv receipts.csv priority.csv traces.jsonl.gz
days=()
for file in "$here"/v4/*.csv; do days+=("$(basename "$file")"); done
compare v4 "${days[@]}" days.jsonl.gz
compare v5 {controls,crops,decisions,people,queue,results}.csv {stress.jsonl,motion.csv}.gz
(cd "$here" && sha256sum --check --quiet "$out/matched.sha256")
cmp "$out/v5/v5/stress.jsonl" "$out/v5/reverse/stress.jsonl"
cmp "$out/v5/v5/stress.jsonl" <(gzip -dc "$here/v5/stress.jsonl.gz")
(cd "$out/v5" && sha256sum {v5,reverse}/stress.jsonl)
echo REVERSED_BIDS_MATCH

profile suite
code=0
timeout 720 godot --headless --path game --script res://tests/run.gd >"$out/suite.txt" 2>&1 || code=$?
echo "EXIT $code" >>"$out/suite.txt"
grep -E '^(FAIL|SUMMARY|EXIT)' "$out/suite.txt"
test "$code" = 1
if grep -Eq "ERROR:|WARNING:|Assertion failed|FATAL" "$out/suite.txt"; then exit 1; fi
diff -u <(grep -E '^(PASS |FAIL|SUMMARY|EXIT)' "$here/v5/suite.txt") \
        <(grep -E '^(PASS |FAIL|SUMMARY|EXIT)' "$out/suite.txt")
echo V5A_OK
