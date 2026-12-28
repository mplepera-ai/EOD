# Reproduction

Use the official Linux debug-capable editor `4.7.2.stable.official.ed1daf0bf` (SHA-256 `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`). Run from the checkout root with assertions on. Use fresh disposable directories, preserve the original environments, and inspect the scripts before execution. Keep probes outside the game tree. `python3 notes/1d3-2/check.py` verifies the supplied logs offline and emits the measurement tables. This is a receipt check only.

## Trees and isolation

```bash
set -eu
export A=$(mktemp -d)
N=$PWD/notes/1d3-2
P=ef043c4837d6691943a49830da3863d1de4d2e33
D=9bc34254d8e2054172cbb4badf72123f93429047
mkdir "$A/before" "$A/after" "$A/nine"
git archive "$P" game | tar -xC "$A/before"
git archive HEAD game | tar -xC "$A/after"
git archive 71b7832bd48e8c072a1bbeeb8b7012a705fe6078 game | tar -xC "$A/nine"
git archive "$D:notes/1b-gameplay-prompts/post-audit" | tar -xC "$A"
E=$A/evidence/probes
run_probe() (
  tree=$1
  profile=$2
  name=$3
  script=$4
  shift 4
  cd "$A/$tree"
  export HOME=$PWD/$profile
  mkdir -p "$HOME"
  export XDG_DATA_HOME=$HOME/data XDG_CONFIG_HOME=$HOME/config XDG_CACHE_HOME=$HOME/cache
  log=$HOME/$name.log
  status=0
  timeout 3600 godot --headless --path game --script "$script" --quit-after 600 -- "$@" >"$log" 2>&1 || status=$?
  echo EXIT "$status" >>"$log"
  test "$status" = 0
  ! grep -E 'ERROR:|WARNING:|Assertion failed|FATAL|FAIL:' "$log"
)
```

A zero editor exit alone is insufficient. For each probe require its terminal marker, row counts, no diagnostics and the expected results in `check.py`. The inherited history runner enforces the separate known benchmark failure. Run timing trials serially on an idle CPU, preserving samples before changing the build. Never count the three-tick TC window as the boundary value.

## Reference, live and storage

```bash
marks=56,108,300,600,1080,1800
for tree in before after; do
  run_probe "$tree" original tc "$E/tick_cost.gd" focus 24,56,108,200,300,450,600 rain20
  run_probe "$tree" timed timed "$N/measure.gd" focus rain20 "$marks" 1
  for p in drought focus; do
    for r in silence rain20; do
      route=${p}_$r
      run_probe "$tree" "$route" growth "$E/h2_save_growth.gd" "$p" "$r" "$marks"
      run_probe "$tree" "$route" reload "$E/h2_reload.gd" "$route"
    done
  done
done
```

For the parent, start `python3 "$N/collect.py" "$A/before"` alongside H2. It copies completed plain JSON generations into `before/samples` before the next overwrite. Check 28 files, including the four `_after_1812` copies. Trial sizes exclude the wrapper. To use the same report logic on #11, remove the timing override for the new binary-write method only from a disposable script.

```bash
run_probe before trial finaltrial "$N/trial.gd" "$A/before/samples"
sed '/func _write_buffer/,/^$/d' "$N/matrix.gd" >"$A/parent.gd"
for p in drought focus; do
  for r in silence rain20; do
    route=${p}_$r
    name=m-$route
    dest="$A/before/$name/data/godot/app_userdata/Echoes of Divinity Renderer Benchmark/profiles/test"
    mkdir -p "$dest"
    for t in 56 108 300 600 1080 1800 1812; do
      k=$t
      if test "$t" = 1812; then k=after_1812; fi
      cp "$A/before/samples/${route}_$k.json" "$dest/${route}_$t.json"
    done
    run_probe before "$name" oracle "$A/parent.gd" "$p" "$r" parent
    for mode in write read; do
      run_probe after "$name" "$mode" "$N/matrix.gd" "$p" "$r" "$mode"
    done
    for j in 1 2 3; do
      run_probe after "repeat-$p-$r" "trial$j" "$N/measure.gd" "$p" "$r" "$marks" 12
    done
  done
done
run_probe after m-focus_rain20 horizon "$N/matrix.gd" focus rain20 horizon
run_probe after faults faults "$N/faults.gd"
python3 "$N/trace.py" "$A/after/game" "$A/traced/game"
run_probe traced instrument trace "$N/trace.gd"
run_probe after storage bad "$N/storage.gd" write
run_probe after storage recovery "$N/storage.gd" read
run_probe after xsave seed "$E/xsave_write.gd" focus 60 focus60 20
run_probe after xsave forgeries "$E/forged_save.gd" focus60
sed 's/f.store_string(text)/f.store_buffer(Save.Storage.pack(text.to_utf8_buffer()))/' "$E/forged_save.gd" >"$A/packed.gd"
run_probe after xsave containers "$A/packed.gd" focus60
```

The float control cannot produce a signed canonical float. The encoder refuses it before signing, so the attempted write contains an invalid source envelope. The separate staged test directly injects a float tick. The other seven disk cases are re-signed semantic lies.

## Retained checks

```bash
python3 -u notes/1d3/verify.py "$A/current"
(cd "$A/after" && python3 -u "$N/../1d3/verify.py" "$A/clean")
python3 -u notes/1d3-1/verify.py "$A/startup" "$A/evidence"
python3 notes/1d3-1/review.py
for v in 1c1 1c2 1d1 1d2 1d3; do
  python3 -u "notes/$v/restart.py" "$A/restart-$v"
done
run_probe after after180 after180 "$PWD/notes/1d2/aftermath.gd"
run_probe nine old move "$PWD/notes/1d3-1/legal_move.gd" write
for tree in before after; do
  mkdir -p "$A/$tree/old"
  cp -a "$A/nine/old/data" "$A/$tree/old/"
  run_probe "$tree" old move "$PWD/notes/1d3-1/legal_move.gd" read
  run_probe "$tree" stone table "$E/stone_table.gd"
  run_probe "$tree" cards cards "$E/card_reload.gd"
done
```

Compare every restart transcript to the same command from the reviewed parent. Compare both Move digests, table and cards byte for byte. The cross-build run uses `xsave_write.gd` at #4 powers 20 10, #7 settlement 24 20, #8 drought 30 20 and #8 drought 42 20 (tick, rain tick). Give each row a new home and slot `old`, sharing that home with the clean candidate's `xsave_load.gd old` process. Require identical twelve-tick hashes and run `forged_save.gd old` on the #8 tick-30 case. Exact writer commits are in the frozen SHA inventory. The original verifier edits only its disposable gameplay copy as specified by game/preview/README.md.

## Desktop

Use Xvfb and software Vulkan on Linux, the Mobile renderer and a fresh home including XDG directories per run. The speed test intentionally omits `--quit-after`, `--fixed-fps` and synthetic deltas. The first user argument is an existing output directory. Run `res://preview/focus_capture.gd`, `res://preview/drought_capture.gd`, `notes/1d3-1/paired.gd` and `notes/1d3-1/table_capture.gd` at 1280×720, then `feedback.gd` with argument 1800. The walkthroughs use injected input and synthetic advances. The feedback test uses a batched setup and real asynchronous operations. See the run record for desktop resolution, frame cap, controls, timings and limits.

With the X display running, a Vulkan software device selected and `godot` on PATH, use the following commands for the clock and checkpoint runs. The Linux host had a four-core quota and five logical CPUs available. For timing repeats use a single pinned CPU (`taskset -c 0` here) with the other jobs stopped. For the solo audit repeats use the original TC command above with a new profile named `solo` on each tree. Run the long desktop test by itself.

```bash
scene() (
  cd "$A/after"
  export HOME="$PWD/$1" LP_NUM_THREADS=4
  export XDG_DATA_HOME=$HOME/data XDG_CONFIG_HOME=$HOME/config XDG_CACHE_HOME=$HOME/cache
  mkdir -p "$HOME"
  size=$2
  script=$3
  shift 3
  status=0
  timeout 3600 godot --path game --rendering-method mobile --resolution "$size" \
    --audio-driver Dummy --max-fps 15 --disable-vsync --script "$script" \
    -- "$HOME" "$@" >"$HOME/render.log" 2>&1 || status=$?
  echo EXIT "$status" >>"$HOME/render.log"
  test "$status" = 0
  ! grep -E 'ERROR:|WARNING:|Assertion failed|FATAL|FAIL:' "$HOME/render.log"
)
scene feedback 1280x720 "$N/feedback.gd" 1800
scene fast 960x540 "$N/desktop.gd" Fast 108
scene warm 1280x720 "$N/feedback.gd" 1800 warm
scene desktop 832x468 "$N/desktop.gd" 1x 1800
```

The long-run harness waits six frames on Pause before pressing the selected speed. It uses the normal frame loop. It injects a West Ridge touch and confirmation at 20, checks the builders and event at 56, taps 12 at 60 and the cairn at 600 and 1080, then clears each inspection. Each T row gives tick, elapsed microseconds, pending fraction, cumulative frames and latest frame gap in microseconds. GAP rows list all intervals of at least 150 ms. The script waits for both 1800 elapsed seconds and 1800 simulation ticks on 1×. The endpoint image and hash are taken after pausing. No user input is needed. Compare with the independent headless states at 108 and 1800.

Both feedback runs inject F7, repeat while busy, check elapsed status and wheel input, reject a speed change, advance twelve ticks after save, then do the same with F8 and compare the restored checkpoint. The second run draws twelve extra paused frames after setup before starting the timer. Frame gaps include the test's screenshot readback. Require `FEEDBACK_OK 1800` for both, `DESKTOP_OK` and the expected final digest for each speed.
