# Reproduce the 1D.3.3 runs

Run from a clean candidate checkout with Python 3.11+, Bash, Linux coreutils and an assertion-enabled official Godot editor. Keep every test outside real user directories. Inspect the probes first. The supplied [report](report.py) reads receipts only. Rebuild the published tables with `python3 notes/1d3-3/report.py | diff -u notes/1d3-3/measurements.md -`. Independent verification requires fresh runs.

## Prepare scratch space

```bash
set -euo pipefail
export A=$(mktemp -d)
S=$PWD/notes/1d3-3
N=$PWD/notes/1d3-2
D=0b0744d3f6f1def817fc08e20186bbc9565b7139
base=f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87
git fetch origin '+refs/heads/*:refs/remotes/origin/*'
git show "$D:notes/1b-gameplay-prompts/post-audit/Codex_1D_3_3.md"
git ls-remote origin 'refs/pull/*/head' refs/heads/main
git merge-base --is-ancestor "$base" HEAD
git rev-parse HEAD:game
git diff --name-status "$base" HEAD -- game | diff "$S/changes.txt" -
git archive "$D:notes/1b-gameplay-prompts/post-audit" | tar -xC "$A"
E=$A/evidence/probes
mkdir "$A/logs"
tree() {
    mkdir "$A/$1"
    git archive "$2" game | tar -xC "$A/$1"
}
tree nine 71b7832bd48e8c072a1bbeeb8b7012a705fe6078
tree eleven ef043c4837d6691943a49830da3863d1de4d2e33
tree before "$base"
tree after HEAD
godot --version
sha256sum "$(command -v godot)"
probe() { bash "$S/run.sh" "$@"; }
```

[Machine record](evidence/machine.txt) includes the executable hash, renderer, CPU, cgroup CPU quota and RAM limit in bytes, then the implementation commit, game tree and dispatch revision. Only Godot 4.7.2.stable.official.ed1daf0bf was used for this submission. The reviewer's earlier 4.8 observations belong to the dispatch. The game project stays in its benchmark configuration except in the historical verifier's disposable gameplay copy. No project settings are edited in place.

[run.sh](run.sh) takes tree, fresh home name, log name, mode, script and script arguments. It sets HOME and the three XDG roots per tree and home, and captures both streams and exit status. Mode `plain` runs headless. Mode `h` also supplies the home as argument zero. A resolution selects a rendered run with the same argument. Export the X display and Vulkan provider in advance. Here Xvfb ran a single 1600×900×24 screen, software Vulkan via Mesa lavapipe, four llvmpipe threads, Mobile renderer, dummy audio, VSync off and a 15 fps ceiling. Use one rendered process at a time. There is no fixed delta. Check completion markers as well as exit status and all diagnostics. Treat script errors, warnings, leaks and incomplete assertions as failures.

## Scheduler and scenes

```bash
probe after clock final-clock h "$S/clock.gd"
for v in before after; do
  probe "$v" reviewer "$v-reviewer" h "$A/review-1d3-2/scene_clock.gd"
  for speed in 1x Fast; do
    size=832x468; goal=40
    if test "$speed" = Fast; then size=960x540; goal=108; fi
    tag=$v-$speed-250
    probe "$v" "$tag" "$tag" h "$S/scene.gd" "$speed" 6 250
    tag=$v-$speed-0
    probe "$v" "$tag" "$tag" "$size" "$S/scene.gd" "$speed" "$goal" 0
  done
done
probe after desktop desktop 832x468 "$S/scene.gd" 1x 1800 0
```

If the Fast harness reports an assertion after a burst crosses the required input tick, retain the entire log and diagnostic. Terminate the failed process and retry in a fresh home. Do not move the input to another tick. The recorded first attempt is in [fast-crossed-input.log](evidence/fast-crossed-input.log).

The original headless review probes are saved as `parent-clock.log` and `after-clock.log`. The delayed runs sample 16 actual 250 ms sleeps at the frame signal. Read LOADED at frame 16 even if the probe then waits for tick 6. In rendered mode six paused warmup frames precede speed selection. The regular scene advances using its own time source. The callback wrapper times the same single session advance. The selected route receives a West Ridge touch and rain confirmation at 20, inspections of villager 12 at 60 and object 105 at 600 and 1080, and panel clears six ticks later. Only the long run encounters all three. Capture follows Pause. Use DEADLINE for the first completed frame crossing the wall target and END for the commit timestamp, final frame, delta sum, failures and frame count. Do not substitute the eventual endpoint for the deadline.

F fields are frame, elapsed µs, frame gap µs, engine delta seconds, delta sum seconds, committed tick, pending ticks, calls completed, simulation µs, other node work µs, post-process sample to draw µs, cumulative failures, last tick commit µs and early process sample µs. Node samples use priorities −100 and +100. Other work includes scene refresh. The render tail includes submission and scheduling. These are CPU observations, without a GPU timing claim. Input after draw is included in the next gap. ACCOUNT records frame, active, paused, inactive, requested and admitted microseconds. Every active frame checks equality even when no ACCOUNT row is printed. STOP settles the final post-sample interval. The delayed probes use process frames and have no rendered tail.

## Save checks and worker behavior

```bash
probe after faults faults plain "$N/faults.gd"
probe after readback readback plain "$S/readback.gd"
probe after storage bad plain "$N/storage.gd" write
probe after storage recovery plain "$N/storage.gd" read
probe after xsave seed plain "$E/xsave_write.gd" focus 60 focus60 20
probe after xsave forgeries plain "$E/forged_save.gd" focus60
sed 's/f.store_string(text)/f.store_buffer(Save.Storage.pack(text.to_utf8_buffer()))/' \
    "$E/forged_save.gd" >"$A/packed.gd"
probe after xsave containers plain "$A/packed.gd" focus60
for mode in write read; do
  probe after boundary limit-$mode plain "$S/limit.gd" "$mode"
done
diff <(grep CONTINUATION "$A/logs/limit-write.log") <(grep CONTINUATION "$A/logs/limit-read.log")
probe after workers final-workers 1280x720 "$S/workers.gd" 0
for tick in 56 600 1800; do
  for v in after before; do
    tag=$v-quit-$tick
    if ! probe "$v" "$tag" "$tag" 1280x720 "$S/shutdown.gd" "$tick"; then
      test "$v" = before
      grep -q "ERROR: Resumed function '_continuous_checkpoint()' after await" "$A/logs/$tag.log"
    fi
    grep -qx "QUIT_OK $tick" "$A/logs/$tag.log"
  done
done
```

The parent shutdown error is an expected reproduction and remains a failure. QUIT_OK only attests to the joined writer and subsequent verified restore. The reported join time covers freeing the scene during an active worker and excludes the following audit read. The worker test uses actual queued mouse and key input plus targeted calls for reentrancy, a forced startup error and a forced newer revision. It uses a subclass solely for the startup seam.

## End-to-end persistence profiling

```bash
for v in before after; do
  python3 "$S/profile.py" "$A/$v/game" "$A/$v-io/game"
  for tick in 56 600 1800; do
    for temp in cold warm; do
      tag=$v-$tick-$temp
      probe "$v-io" "$tag" "$tag" 1280x720 "$S/checkpoints.gd" "$tick" "$temp"
    done
  done
done
profile='data/godot/app_userdata/Echoes of Divinity Renderer Benchmark/profiles/development'
for tick in 56 600 1800; do
  for v in before after; do
    tag=$v-reader-$tick
    dir=$A/$v-io/$tag/$profile
    mkdir -p "$dir"
    cp "$A/$v-io/$v-$tick-cold/$profile/focus.json.bak" "$dir/focus.json"
    probe "$v-io" "$tag" "$tag" 1280x720 "$S/cold_read.gd" "$tick"
  done
done
for v in before after; do
  tag=$v-isolated
  probe "$v-io" "$tag" "$tag" 1280x720 "$S/checkpoints.gd" 1800 warm
done
```

Start with a new profile on every run. Cold includes the first rendered use after setup. Warm draws 12 more paused frames. Reader starts a new Godot process with a verified older generation. Filesystem and host shader caches are uncontrolled. Each four-action run performs F7, advances 12, F8, F7 with a byte-checked real backup, truncates the primary to 40 bytes, advances 12 and does recovery F8. Input goes through the scene key handler. Each operation challenges duplicate F7/F8, disabled controls, a speed change and wheel input. The first drawn history label is the feedback sample. Elapsed ends on the first observed draw with the worker cleared and controls available. The probe checks the entire snapshot outside the timer. P rows are inclusive wrappers added to scratch copies only. Count settlement validation entries for historical replay. The matrix uses separate public load and restoration calls, unlike the integrated F8 job.

## Determinism and independent process restarts

```bash
marks=56,108,300,600,1080,1800
python3 "$N/collect.py" "$A/eleven" &
collector=$!
for p in focus drought; do for r in rain20 silence; do
  route=${p}_$r
  probe eleven "$route" "$route-ref-growth" plain "$E/h2_save_growth.gd" "$p" "$r" "$marks"
  probe eleven "$route" "$route-ref-reload" plain "$E/h2_reload.gd" "$route"
done; done
wait "$collector"
sed '/func _write_buffer/,/^$/d' "$N/matrix.gd" >"$A/parent.gd"
for p in focus drought; do for r in rain20 silence; do
  route=${p}_$r
  dest="$A/eleven/m-$route/data/godot/app_userdata/Echoes of Divinity Renderer Benchmark/profiles/test"
  mkdir -p "$dest"
  for t in 56 108 300 600 1080 1800 1812; do
    k=$t
    if test "$t" = 1812; then k=after_1812; fi
    cp "$A/eleven/samples/${route}_$k.json" "$dest/${route}_$t.json"
  done
  probe eleven "m-$route" "$route-oracle" plain "$A/parent.gd" "$p" "$r" parent
  for mode in write read; do
    probe after "m-$route" "$route-$mode" plain "$S/matrix.gd" "$p" "$r" "$mode"
  done
  for mode in oracle read write; do
    diff <(grep '^HASH ' "$N/evidence/before/m-$route/oracle.log") <(grep '^HASH ' "$A/logs/$route-$mode.log")
  done
  diff <(grep '^CONTINUE ' "$A/logs/$route-write.log") <(grep '^CONTINUE ' "$A/logs/$route-read.log")
  probe after "h2-$route" "$route-growth" plain "$E/h2_save_growth.gd" "$p" "$r" "$marks"
  probe after "h2-$route" "$route-reload" plain "$E/h2_reload.gd" "$route"
done; done
```

For this submission the 28 retained original #11 disk samples from the PR #12 exercise were read anew with the pinned #11 binary and scripts. The first loop above regenerates them if unavailable. Only the timing override changes in the new matrix. The oracle removes the unsupported binary writer override. The four route jobs ran concurrently on CPUs 1–4. Use matrix times as diagnostics only.

## Per-step timings and existing coverage

```bash
python3 "$N/trace.py" "$A/after/game" "$A/traced/game"
probe traced instrument trace plain "$N/trace.gd"
for v in before after; do
  python3 "$S/count.py" "$A/$v/game" "$A/$v-count/game"
  for p in focus drought; do for r in rain20 silence; do
    taskset -c 0 bash "$S/run.sh" "$v-count" "$p-$r" "$v-count-$p-$r" plain "$S/count.gd" "$p" "$r"
  done; done
  taskset -c 0 bash "$S/run.sh" "$v" "$v-solo" "$v-solo" plain "$E/tick_cost.gd" focus 24,56,108,200,300,450,600 rain20
done
for j in 1 2 3; do for p in focus drought; do for r in rain20 silence; do
  for v in before after; do
    tag=$v-$p-$r-$j
    taskset -c 0 bash "$S/run.sh" "$v" "$tag" "$tag" plain "$N/measure.gd" "$p" "$r" "$marks" 12
  done
done; done; done
python3 -u notes/1d3/verify.py "$A/current"
(cd "$A/after" && python3 -u "$N/../1d3/verify.py" "$A/clean")
python3 -u notes/1d3-1/verify.py "$A/startup" "$A/evidence"
python3 notes/1d3-1/review.py
probe after after180 after180 plain "$PWD/notes/1d2/aftermath.gd"
for v in 1c1 1c2 1d1 1d2 1d3; do
  python3 -u "notes/$v/restart.py" "$A/restart-$v"
  for f in "$A/restart-$v"/*.txt; do cmp "$f" "$N/evidence/restart-$v/$(basename "$f")"; done
done
probe nine old nine-move plain "$PWD/notes/1d3-1/legal_move.gd" write
for v in eleven after; do
  mkdir -p "$A/$v/old"
  cp -a "$A/nine/old/data" "$A/$v/old/"
  probe "$v" old "$v-move" plain "$PWD/notes/1d3-1/legal_move.gd" read
  probe "$v" stone "$v-table" plain "$E/stone_table.gd"
  probe "$v" cards "$v-cards" plain "$E/card_reload.gd"
done
for f in move table cards; do cmp "$A/logs/eleven-$f.log" "$A/logs/after-$f.log"; done
for name in focus_capture drought_capture table_capture paired; do
  script=res://preview/$name.gd
  if [[ $name =~ ^(table_capture|paired)$ ]]; then script="$PWD/notes/1d3-1/$name.gd"; fi
  probe after "$name" "$name" 1280x720 "$script"
done
```

Run the three paired timing rounds serially with other tests stopped. Each window is 25 individual ticks. The TC probe's three-tick average cannot stand in for the center tick. Repeat the historical verifier and startup commands with fresh output paths after any game change. For plain cross-version tests use [cross.sh](cross.sh) from the checkout with `E="$A/evidence" bash "$S/cross.sh"`. It creates separate #4, #7 and #8 copies and compares +12 digests in new processes. See [the inherited protocol](../1d3-2/reproduce.md) for additional details.
