# Reproduce B4a

Use Bash, Git, Python 3.9+ with assertions and the official Godot `4.7.2.stable.official.ed1daf0bf` editor binary. Run the blocks in order at the root of a separate checkout of the **B4a notes commit**. Keep the documentation branch available locally for its pinned blobs. Run one full benchmark at a time. All checkpoints are generated in disposable directories. Use only packets created by these trusted test runs.

## Check the source

Expect only `building_workers.gd` and `test_withdrawal.gd` under the game diff. Validate B4's historical manifest in its own archive because it includes that revision's worker and handoff. The B4a manifest covers the corrected prototype, handoff and evidence.

```bash
set -euo pipefail
scratch="$(mktemp -d)"
test_home() {
    export XDG_DATA_HOME="$scratch/homes/$1/data"
    export XDG_CONFIG_HOME="$scratch/homes/$1/config"
    export XDG_CACHE_HOME="$scratch/homes/$1/cache"
    mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
}
test_home version
test "$(godot --version)" = 4.7.2.stable.official.ed1daf0bf
sha256sum "$(command -v godot)"
notes=notes/parallel/building
ev="$PWD/$notes/B4a"
proto=game/prototypes/eod_build
docs=1527d5742a5d2b94761619826c233612c98bac5c
roadmap=notes/1b-gameplay-prompts/parallel
base=7156d5c8ac0216bc169156a94a5b321b247c61db
code4=b040932f254cc71837b5727a2545d2b0f24652a3
before=f4ff93549fee8f40b0959ac3173e25bae7d7870f
red=f4b730263d62e100dc1d298f0262c30a7e55e337
first=9e00f343868e77358dc1ae060e354ff40bf7b474
after=b25a82bcaa8c89303bd5f9fcc4f017ee325c9e66
git status --short --branch
git rev-parse HEAD HEAD:game HEAD:"$proto"
git merge-base --is-ancestor "$base" "$code4"
test "$(git rev-parse "$before^")" = "$code4"
test "$(git rev-parse "$red^")" = "$before"
test "$(git rev-parse "$first^")" = "$red"
test "$(git rev-parse "$after^")" = "$first"
git diff --exit-code "$code4" "$before" -- game
git diff --exit-code "$base" HEAD -- . ':!game/prototypes/eod_build/' ':!notes/parallel/building/'
git diff --exit-code "$before" HEAD -- "$notes"/{B1,B2,B3,B4}
git diff --exit-code "$after" HEAD -- game
git diff --check "$base" HEAD
git diff --name-status "$before" "$after"
git show "$docs:$roadmap/first-home.json" | cmp - "$proto/first-home.json"
for rev in before red first after; do
    mkdir "$scratch/$rev"
    git archive "${!rev}" game "$notes" notes/1e-1b notes/1e-2 | tar -x -C "$scratch/$rev"
done
(cd "$scratch/before" && sha256sum -c "$notes/B4/checksums.sha256")
test "$(git rev-parse HEAD^)" = "$after"
sha256sum -c "$ev/checksums.sha256"
```

## Replay failing and passing tests

The external test first ran on unedited B4. The tests-only commit includes the identical file in the project. Its two failures reproduce [the original logs](before-withdrawal.txt). The first correction leaves [the carrying failure](first-script.txt) reproducible. The runner appends each actual exit value and compares the full output so a parse failure cannot satisfy a negative test.

```bash
script=res://prototypes/eod_build/test_withdrawal.gd
run_group() {
    local rev=$1 group=$2 expected=$3 label=$4 rc=0
    local log="$scratch/$label.txt"
    local -a args=()
    if [ "$group" != all ]; then args=(-- "$group"); fi
    test_home "$label"
    godot --headless --path "$scratch/$rev/game" --script "$script" "${args[@]}" > "$log" 2>&1 || rc=$?
    echo "exit=$rc" >> "$log"
    tail -2 "$log"
    test "$rc" = "$expected"
    cmp "$log" "$ev/$label.txt"
}
run_group red withdrawal 1 before-withdrawal
run_group red script 1 before-script
run_group first withdrawal 0 first-withdrawal
run_group first script 1 first-script
run_group after withdrawal 0 after-withdrawal
run_group after script 0 after-script
run_group after all 0 combined
```

## Compare the first changed order

The first two probes are from the pinned audit. The last prints both divergent states and attempts each policy step twice. The observational scripts exit 0 even when the original policy stalls. Compare their output and use the tests above for assertions.

```bash
git show "$docs:$roadmap/review-G5-V5-B4-R5.md" > "$scratch/review.md"
extract_probe() {
    awk -v key="$1" 'index($0,key){ready=1}
        ready && /^```gdscript$/{p=1;next} p && /^```$/{exit} p' "$2"
}
extract_probe "Minimal probe." "$scratch/review.md" > "$scratch/minimal.gd"
extract_probe "Extended comparison probe" "$scratch/review.md" > "$scratch/extended.gd"
extract_probe "## Diagnostic source" "$ev/reproduce.md" > "$scratch/diverge.gd"
for rev in before after; do
    for name in minimal extended diverge; do
        test_home "$rev-$name"
        godot --headless --path "$scratch/$rev/game" --script "$scratch/$name.gd" > "$scratch/$name-$rev.txt" 2>&1
        cmp "$scratch/$name-$rev.txt" "$ev/$name-$rev.txt"
    done
done
```

## Replay B1 through B4 and audit the regenerated histories

A writer and a new reader share only the explicit packet directory. Use a new home for each process. The directory comparisons include the generated binary packets. The ledger audit reads newly generated receipts and checks materials, work and capacities against B4's archived results.

```bash
cat > "$scratch/focus.sh" <<'FOCUS'
set -euo pipefail
# From the source checkout. Give this script a fresh absolute directory.
out="$1"
mkdir "$out"
old=notes/parallel/building
test_home() {
    export XDG_DATA_HOME="$out-home/$1/data" XDG_CONFIG_HOME="$out-home/$1/config" XDG_CACHE_HOME="$out-home/$1/cache"
    mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
}
run_case() {
    local label="$1"
    shift
    test_home "$label"
    godot --headless --path game --script "$@" > "$out/$label.txt" 2>&1 || { cat "$out/$label.txt"; return 1; }
    if grep -E 'ERROR|FAIL:' "$out/$label.txt"; then return 1; fi
    echo "$label exit=0"
    tail -n 1 "$out/$label.txt"
}
proto=res://prototypes/eod_build
for name in timber supply cottage building; do
    run_case "test-$name" "$proto/test_$name.gd"
done
for name in supply cottage building; do
    dir="$out/$name"
    mkdir "$dir"
    for mode in write read; do
        run_case "$name-$mode" "$proto/${name}_probe.gd" -- "$mode" "$dir"
    done
done
for file in B1/test-timber.txt B2/test-supply.txt B3/test-cottage.txt B4/test-building.txt; do
    cmp "$out/${file#*/}" "$old/$file"
    echo "MATCH $file"
done
compare() {
    local group=$1 dir=$2
    shift 2
    for f in "$@"; do
        cmp "$old/$group/$f" "$out/$dir/$f"
        echo "MATCH $group/$f"
    done
}
compare B2 supply tasks.jsonl receipts.jsonl restart.json continuous.jsonl restarted.jsonl
cmp "$out/supply/continuous.jsonl" "$out/supply/restarted.jsonl"
compare B3 cottage construction.jsonl move-in.json
compare B4 building {six,late,partial,cancel,repair}.jsonl restart.json
grep 'MATCH restores=169 later ticks=3113' "$out/building-read.txt"
test "$(find "$out/building" -name '*.bin' | wc -l)" = 169
for chapter in B2 B3 B4; do
    awk '/^```gdscript$/{p=1;next} /^```$/{p=0} p' "$old/$chapter/boundaries.md" > "$out/$chapter.gd"
    run_case "$chapter" "$out/$chapter.gd"
done
grep 'after pickup=84 all finished' "$out/B2.txt"
grep SWEEP_OK "$out/B3.txt"
grep CANCEL_OK "$out/B4.txt"
cmp "$old/B4/boundaries.txt" "$out/B4.txt"
echo 'Focused runs, byte comparisons and sweeps OK'
FOCUS
(cd "$scratch/before" && bash "$scratch/focus.sh" "$scratch/baseline")
for pass in pass1 pass2; do
    (cd "$scratch/after" && bash "$scratch/focus.sh" "$scratch/$pass")
    diff -rq "$scratch/baseline" "$scratch/$pass"
done
mkdir -p "$scratch/audit/$notes"/{B2,B4}
cp "$scratch/pass1/supply/receipts.jsonl" "$scratch/audit/$notes/B2/"
cp "$scratch/pass1/building"/{*.jsonl,restart.json} "$scratch/audit/$notes/B4/"
awk '/^```python$/{p=1;next} /^```$/{p=0} p' "$notes/B4/review.md" > "$scratch/audit/audit.py"
(cd "$scratch/audit" && python3 audit.py labor.csv > materials.csv 2> audit.txt)
for file in materials.csv labor.csv audit.txt; do
    cmp "$scratch/audit/$file" "$notes/B4/$file"
done
```

## Startup and full benchmark

Reuse only [B4's startup block](../B4/reproduce.md#startup-and-compatibility) with the B4 and B4a archives above. This runs both launch paths, village checks and benchmark per archive, plus the 18 direct B4a worksite launches. Each village write/read pair shares a disposable home. Expect [one P1A3 assertion on each tree](b4a-suite.txt). Inspect the raw logs before comparing results with only microsecond fields masked.

```bash
awk '/^## Startup and compatibility$/{section=1;next}
    section && /^```bash$/{p=1;next} p && /^```$/{exit} p' "$notes/B4/reproduce.md" > "$scratch/startup.sh"
source "$scratch/startup.sh"
for rev in before after; do
    file="$scratch/logs-$rev/suite.txt"
    test "$(grep -c '^FAIL:' "$file")" = 1
    grep -Fx 'FAIL: production gameplay shell runnable from project' "$file"
    grep -Fx 'SUMMARY groups=56 checks=5179 failures=1' "$file"
    grep -Fx 'suite: exit=1' "$file"
    ! grep -q 'res://prototypes/eod_build/' "$scratch/logs-$rev/"{default,village}.txt || exit 1
    sed -E 's/([a-zA-Z0-9_]*us)=[0-9]+/\1=<time>/g' "$ev/b4a-suite.txt" | cmp - "$scratch/logs-$rev/normalized.txt"
done
```

## Diagnostic source

The comparison block above extracts this script into the temporary directory.

```gdscript
extends SceneTree
const Crew = preload("res://prototypes/eod_build/building_workers.gd")
const Run = Crew.Run
func _initialize() -> void:
	assert(OS.is_debug_build())
	var source := Run.Source.new()
	for example: String in ["six", "cancel"]:
		var run := Crew.start(source, example)
		var boundary := 3 if example == "six" else 11
		for i: int in boundary:
			assert(run.step(Crew.order(run.view(), example)).ok)
		var cmd := Run.command(run.view(), "cancel" if example == "six" else "move", 502 if example == "six" else 501)
		print(example, " injected=", cmd, " result=", run.step(cmd))
		if example == "cancel":
			for i: int in 5: assert(run.step(Crew.order(run.view(), example)).ok)
		var s := run.view()
		print("tick=", s.tick, " yard=", s.yard, " cargo=", s.cargo, " home eligible=", Crew.Tasks.eligible(s, 501), " choice=", Crew.Tasks.choice(s), " shelter=", s.balance.shelter, " home labor=", s.projects[501].labor)
		if example == "cancel":
			assert(s.tick == 17 and s.cargo.size() == 2)
			print("explicit carry denial=", run.step(Run.command(s, "cancel", 501)))
		var f := run.fingerprint()
		print("fingerprint=", f)
		for i: int in 2:
			var order := Crew.order(run.view(), example)
			print("policy=", order, " result=", run.step(order), " unchanged=", run.fingerprint() == f)
	print("TRACE_DONE")
	quit()
```
