# Session 4 · Resources and construction

**B2 · Supply a site under contention · Ready for Matthew's review**

[Watch the run](B2/site-supply.mp4) · [Trace the six logs](B2/README.md) · [Draft PR 18](https://github.com/mplepera-ai/EOD/pull/18) · [Previous B1 handoff](https://github.com/mplepera-ai/EOD/blob/cb8ef98247f4fae7c9b9b0da69986e96a2addb0f/notes/parallel/building/HANDOFF.md)

Matthew dispatched B2 only, including verification of B1, tests and evidence on the existing draft. The scene now continues the first delivery through shortage, a second harvest, competing claims, a missed shift, expiry, reassignment, interrupted transport and final delivery. Four trips deliver six distinct timber to plot 501. Tree 303 stays standing. Construction and occupancy await B3. No merge, owner acceptance or production integration has occurred.

## Resume from this checkpoint

| Item | Verified input |
| --- | --- |
| Documentation | `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21` · [Map](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/README.md) · [Agreement](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/contracts.md) · [Building brief](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/04-building.md) |
| Isolated worktree | `../building` on `prototype/resources-construction` tracking the same branch on `origin` |
| Original base | `develop` at `7156d5c8ac0216bc169156a94a5b321b247c61db`, game tree `ece162075f7c2b0af82dd29674770b2ef3a06f54`. Unchanged at the B2 code checkpoint. |
| B1 | Tested code `eb9922404d0e0e3322c24c9f7540d7a30d6c6cf7`, starting notes commit `cb8ef98247f4fae7c9b9b0da69986e96a2addb0f`, game tree `7d410b7083da217cbdffc9a75e4d70c2344489b9` |
| [Tested B2 code](https://github.com/mplepera-ai/EOD/commit/a8b792d4c672ca25414fa512692a0a36cacdbbb3) | `a8b792d4c672ca25414fa512692a0a36cacdbbb3` · game tree `12fc995adfd32ede2b6f146e4cae4d594e5c5123` |
| [Tested directory](https://github.com/mplepera-ai/EOD/tree/a8b792d4c672ca25414fa512692a0a36cacdbbb3/game/prototypes/eod_build) | `game/prototypes/eod_build/` · tree `b11e2e47144ae6d8ff06a96cb5a29fc7fc6d2d1a` |
| [Shared fixture](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/first-home.json) | Exact copy in the tested directory, Git blob `c6b5fac2f6244de9f786d2651a8c64f264b23a4f` |
| Handoff | Separate notes-only child of the tested commit. The [B2 checksums](B2/checksums.sha256) cover this handoff, the tested directory and the evidence. No uncommitted work is needed. |

The branch was clean before development. The [B1 verification](B2/verify-b1.txt) checked ancestry, both tree hashes and all 17 original checksums. The pinned B1 focused run matched [the original transcript](B1/test-timber.txt) byte for byte. Check the B1 manifest against its original commit because it includes the earlier handoff and scene files. B1 evidence has been left intact.

## Reproduce

Use official Godot `4.7.2.stable.official.ed1daf0bf` with assertions. Recorded on Debian 13 x86-64, executable SHA-256 `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`. Run from the repository root on this notes commit. Fetch the branch and inspect any newer handoff and diff before resuming.

```sh
set -eu
git merge-base --is-ancestor a8b792d4c672ca25414fa512692a0a36cacdbbb3 HEAD
git rev-parse HEAD HEAD:game HEAD:game/prototypes/eod_build
git diff --exit-code a8b792d4c672ca25414fa512692a0a36cacdbbb3 HEAD -- game
git diff --exit-code 7156d5c8ac0216bc169156a94a5b321b247c61db HEAD -- . ':!game/prototypes/eod_build/' ':!notes/parallel/building/'
sha256sum -c notes/parallel/building/B2/checksums.sha256
old="$(mktemp -d)"
git archive cb8ef98247f4fae7c9b9b0da69986e96a2addb0f game notes/parallel/building | tar -xf - -C "$old"
(cd "$old" && sha256sum -c notes/parallel/building/B1/checksums.sha256)
scratch="$(mktemp -d)"
test_home() {
    export XDG_DATA_HOME="$scratch/$1/data" XDG_CONFIG_HOME="$scratch/$1/config" XDG_CACHE_HOME="$scratch/$1/cache"
    mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
}
test_home before
godot --headless --path "$old/game" --script res://prototypes/eod_build/test_timber.gd > "$scratch/before.txt" 2>&1
cmp "$scratch/before.txt" notes/parallel/building/B1/test-timber.txt
for pass in 1 2; do
    out="$scratch/pass$pass"
    mkdir "$out"
    for test in timber supply; do
        test_home "$pass-$test"
        godot --headless --path game --script "res://prototypes/eod_build/test_$test.gd" > "$out/test-$test.txt" 2>&1
    done
    for mode in write read; do
        test_home "$pass-$mode"
        godot --headless --path game --script res://prototypes/eod_build/supply_probe.gd -- "$mode" "$out" > "$out/$mode.txt" 2>&1
    done
    cmp "$out/continuous.jsonl" "$out/restarted.jsonl"
    cmp "$out/test-timber.txt" "$scratch/before.txt"
    for sample in test-supply.txt tasks.jsonl receipts.jsonl restart.json continuous.jsonl restarted.jsonl; do
        cmp "$out/$sample" "notes/parallel/building/B2/$sample"
    done
done
diff -r "$scratch/pass1" "$scratch/pass2"
```

The writer requires fresh output names. It captures the clock, worker poses, trip progress, loose and delivered stock, custody, claims, command retries, ledger and causal parent. It then continues normally. The reader uses the temporary packet and trusted control digest, hydrates the values directly and runs the remaining commands. No game slots are used. The packet is for this isolated fixture and engine only.

### See it in motion

```sh
test_home worksite
godot --path game --rendering-method mobile res://prototypes/eod_build/worksite.tscn
```

The default worksite automatically continues B1 after a short reading pause. Append `-- --b1` to stop after the first delivery or `-- --b2` to begin viewing at tick 34. The latter executes the original 33 commands first. Space pauses and resumes. R replays the selected chapter. Presentation time cannot award timber. The scene uses simple meshes and no player work orders.

## What changed

- `timber_run.gd` shares the inventory partition, felling strokes, pickup and unloading with B2. The original B1 test, adapter and input are unchanged.
- `supply_run.gd` handles one outstanding task. It checks the command revision, task, ticket, actor, position and balances before publication. A contested award and the losing receipt publish together. Exact retries return their earlier result. Reusing a revision for a changed action fails.
- A collection claim ends at pickup. The carrier then owns the physical cargo. Blocking the route invalidates movement permission without releasing the logs. Only that worker can resume with the new permit. A pre-pickup release leaves the log at the stump for handoff.
- `supply_route.gd` and `supply_workers.gd` supply integer travel estimates and scripted decisions. For this example 201 may help haul after the second cut. A missed shift or meal removes that worker from bidding until the last unit remains. The meal is an interruption input. No food is consumed. The original role lists stay unchanged.
- `worksite.gd`, `clearing.gd` and `receipt_strip.gd` display committed results, the assigned worker, both stumps, six individually banded logs and the reason for a delay. `test_supply.gd` and `supply_probe.gd` use the same run and adapter.

## Checks and limitations

| Check | Expected and observed |
| --- | --- |
| [B1](B2/verify-b1.txt) | Exit 0 before development and twice on B2. Each run passed 427 checks and reproduced tick 33, ten receipts, two delivered and one loose at stump 301. |
| [B2](B2/test-supply.txt) | Exit 0 twice, 1,992 checks per run. At seed 104 both bid orders gave the same 133 ticks, 39 receipts, positions and command history. The meal and quiet controls finished at ticks 121 and 122. |
| [Restart](B2/restart.txt) | Two independent writer/reader pairs exited 0. Every file matched between runs. The uninterrupted and restored traces matched byte for byte at all 39 boundaries from tick 95 through 133. The packet held 302-1 and 302-2 two steps into a 14-step haul. |
| [Additional controls](B2/boundaries.md) | Exit 0. All 100 B2 restart points matched across 4,950 subsequent ticks. Another 56 interruptions before pickup and 84 while carrying finished with the same timber and trees. |
| [Starts](B2/startup.txt) | Default and Village Life each exited 0 and matched the original B1 launches byte for byte. Neither loaded this prototype. The continuous scene and each chapter ran 1,740 headless frames at 20 fps and exited 0. |
| [Village logic](B2/village.txt) | All 258 Village Life and 127 Village Book checks passed. Separate writer and reader processes at ticks 12, 24 and 96 passed. All eight exits were 0. |
| [B1 suite](B2/b1-suite.txt) and [B2 suite](B2/b2-suite.txt) | Both exited 1. Each reported 5,179 checks across 56 groups with the same single failure. After masking only microsecond timings the transcripts matched each other and both original B1 evidence logs. |
| [Rendered review](B2/capture.txt) | Exit 0. FFmpeg encoded and decoded all 544 frames at 16 fps, 34 seconds. [Blocked haul](B2/blocked-haul.png) is unmodified frame 348. The final frame shows all six logs on the plot. |

### Compatibility commands

The inherited runs used clean game archives from the B1 starting commit and the B2 tested commit. The commands below reuse `test_home` and `old` from above. The suite logs include the exit code. Keep the inherited result visible even when the command exits nonzero.

```sh
for revision in before after; do
    project=game
    if [ "$revision" = before ]; then project="$old/game"; fi
    test_home "$revision-default"
    godot --headless --path "$project" --verbose --fixed-fps 30 --quit-after 5
    test_home "$revision-village"
    godot --headless --path "$project" --verbose --fixed-fps 30 --quit-after 5 res://preview/village_life.tscn
    test_home "$revision-suite"
    status=0
    godot --headless --path "$project" --script res://tests/run.gd || status=$?
    echo "suite exit=$status"
done
for logic in 1e-1b 1e-2; do
    test_home "$logic"
    godot --headless --path game -s "$PWD/notes/$logic/logic.gd"
done
for tick in 12 24 96; do
    test_home "offers-$tick"
    for mode in write read; do
        godot --headless --path game -s "$PWD/notes/1e-2/offers.gd" -- "$tick" "$mode"
    done
done
test_home direct
godot --headless --path game --fixed-fps 20 --quit-after 1740 res://prototypes/eod_build/worksite.tscn
godot --headless --path game --fixed-fps 20 --quit-after 1740 res://prototypes/eod_build/worksite.tscn -- --b1
godot --headless --path game --fixed-fps 20 --quit-after 1740 res://prototypes/eod_build/worksite.tscn -- --b2
```

To check the comparison independently, each of these four normalized logs has SHA-256 `3d5af017dcb1e1498a81d61c7b7b03cc5d8ac7b7cfdf1b00676e8fd9f5eda7cf`. The raw logs above retain the timings.

```sh
for log in B1/parent-suite.txt B1/prototype-suite.txt B2/b1-suite.txt B2/b2-suite.txt; do
    sed -E 's/([a-zA-Z0-9_]*us)=[0-9]+/\1=<time>/g' "notes/parallel/building/$log" | sha256sum
done
```

### Mobile capture

Use an X11 display. The recorded run used private Xvfb with Vulkan Mobile on Mesa llvmpipe and FFmpeg 7.1.6. The clip starts at the shortage and runs at twice normal playback speed. The project viewport is 1152 × 648.

```sh
test_home film
out="$(mktemp -d)"
godot --path game --display-driver x11 --rendering-method mobile --rendering-driver vulkan \
  --audio-driver Dummy --resolution 1280x720 --fixed-fps 16 --time-scale 2 --disable-vsync \
  --quit-after 544 --write-movie "$out/frame.png" res://prototypes/eod_build/worksite.tscn -- --b2
ffmpeg -v error -framerate 16 -i "$out/frame%08d.png" -frames:v 544 -c:v libx264 -crf 18 \
  -preset slow -pix_fmt yuv420p -movflags +faststart -an "$out/site-supply.mp4"
ffprobe -v error -count_frames -show_entries stream=codec_name,width,height,pix_fmt,r_frame_rate,nb_read_frames,nb_frames,duration -of json "$out/site-supply.mp4"
ffmpeg -v error -xerror -i "$out/site-supply.mp4" -f null -
```

Xvfb reported two interface enumeration warnings and rendered through loopback. The B1 baseline shared the host with development checks. B2 rendering, functional tests and the inherited suite overlapped using separate output paths and disposable homes. Timings in the logs describe those runs only. No performance, hardware or endurance comparison is claimed.

## First divergences and corrections

- The inherited B1 suite first failed the launcher assertion. B2 reproduced only that failure. `game/tests/phase1a3.gd` expects `res://app/gameplay/gameplay_shell.tscn` while the existing `game/project.godot` selects `res://performance/android_launcher.tscn`. Neither file changed. All inherited tests ran.
- An early snapshot helper passed three arguments to a two-argument integer validator. The upper bound is now checked separately. The subsequent restore checks used the corrected build.
- The first scene replay failed the B1 check for two meshes at the plot. A reading pause had stretched the unloading movement. Animation now finishes on its original half-second schedule even when the receipt stays visible longer.
- A stale-delivery test inherited the next offer's bids, so validation stopped at `invalid_bids`. The corrected input clears the bids and uses the original worker and position. The test now reaches `stale_ticket` and verifies that nothing changed.

## Handoffs to V and F

The [task samples](B2/tasks.jsonl), [receipt ledger](B2/receipts.jsonl), [per-log audit](B2/timber.csv) and [restart details](B2/restart.json) belong to this notes revision, generated from the code pin above. Use `git log -1 --format=%H -- notes/parallel/building/B2/checksums.sha256` at this checkpoint to obtain the evidence revision. The [review guide](B2/README.md) explains the offer and collection deadlines, paths, failed bids and retained cargo.

V's `prototype/living-village-ai` [handoff](https://github.com/mplepera-ai/EOD/blob/0eeb7731fe3475bfc8c21efd768fedbf1afbe926/notes/parallel/villagers/HANDOFF.md) and [V1 timing observations](https://github.com/mplepera-ai/EOD/blob/0eeb7731fe3475bfc8c21efd768fedbf1afbe926/notes/parallel/villagers/README.md) informed the timing controls. Its V2 material offers are test inputs. There is no agreed movement trace for these timber tasks. V can compare both contenders' estimates and the measured arrival receipts. F can reproduce the detached restart without changing a live checkpoint. No sibling code or assets were imported.

## Review gates

| Gate | B2 disposition |
| --- | --- |
| Logic | Passed stock partition, exclusive deadlines, late arrivals, contested bids, stale commands, meal, missed shift, blocking, handoff, retry and restart checks. |
| Compatibility | Startup comparison and village controls recorded above. The inherited launcher assertion remains open. No changes to startup, saves, production scenes or existing tests. |
| Endurance | Finite restart and interruption sweeps passed. Long-running worlds and device testing are outside this experiment. |
| Meaning | Reservations stay inside loose stock. The delivered six remain uninstalled. No labor toward a house, shelter, food or belief was granted. |
| Experience | The capture shows the cause of each pause, current owner and visible loads. Matthew's comprehension and acceptance are pending. |
| Scope | The branch changes only `game/prototypes/eod_build/` and `notes/parallel/building/`. Independent review is pending. |
| Explainability | Each movement completion, transfer and denial has an event ID and causal parent. The display reports scripted facts. No autonomous worker choice is claimed. |

## Next operation

Review [the capture](B2/site-supply.mp4) alongside [the log history](B2/README.md). No B2 implementation decision is outstanding. Only Matthew accepts the checkpoint. Keep the PR in draft. No later milestone has been dispatched.

**Next eligible milestone · B3 · Build and occupy the first home**

> Continue EOD Session 4 on `prototype/resources-construction` for B3 only. Read the latest building handoff and pinned roadmap. Verify B2, rerun both timber tests and the detached restart. Implement the shelter proposal, accessible footprint, staged timber and labor accounting, occupancy and B3 controls. Demonstrate the uninterrupted run and no-timber control, then update the handoff and draft PR #18 with evidence. Do not merge.
