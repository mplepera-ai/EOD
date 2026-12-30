# Session 4 · Resources and construction

**B3 · Build and occupy the first home · Ready for Matthew’s review**

[Watch the 50-second run](B3/first-home.mp4) · [Review the stages and controls](B3/README.md) · [Trace each log](B3/materials.csv) · [Draft PR 18](https://github.com/mplepera-ai/EOD/pull/18) · [Previous B2 handoff](https://github.com/mplepera-ai/EOD/blob/34ef94982f449b53dccd06015328d0449b51a3fc/notes/parallel/building/HANDOFF.md)

Household 101 needs one more shelter place. That shortage starts the project. Plot 501 passes the access check, the workers deliver six logs, and builder 202 spends four work units. The household gains its one place at tick 141. The same scene with no timber stays at the pegged footprint. Neither example requires player orders.

Matthew dispatched B3 only, with B2 verification, required tests and evidence on the existing draft. The inherited launcher assertion still fails on both revisions. Owner acceptance, integration and merge remain pending.

## Run the example

Use the official Godot `4.7.2.stable.official.ed1daf0bf` build with assertions and Mobile rendering. From the repository root on the handoff commit, use a disposable home throughout.

```sh
set -eu
scratch="$(mktemp -d)"
test_home() {
    export XDG_DATA_HOME="$scratch/$1/data" XDG_CONFIG_HOME="$scratch/$1/config" XDG_CACHE_HOME="$scratch/$1/cache"
    mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
}
test_home worksite
godot --path game --rendering-method mobile res://prototypes/eod_build/worksite.tscn
```

Use **I** or select **Inspect** to check remaining deliveries, installed IDs, work, shelter and the reason for a delay. **Space** pauses playback and **R** replays. Append `-- --five` to see why a fifth log cannot finish the roof. The [test launches](B3/startup.txt) cover all options.

| Option after `--` | Expected and observed outcome |
| --- | --- |
| No option | All three chapters run continuously. The door opens only after the final work. |
| `--b1` or `--b2` | Original review runs ending at the first delivery or at six delivered. The B2 view starts at the shortage. |
| `--zero-need` | No proposal or harvesting. |
| `--occupied-cell`, `--service-route`, `--reserved-cell` | Footprint rejected with no partial reservation. |
| `--closed-door` or `--no-access` | The site is ineligible before felling. The doorway is obstructed or no route reaches it. |
| `--no-timber` | Pegs only, zero labor and zero new shelter. |
| `--five` | Walls, four installed, 302-2 on site, 302-3 loose at the stump. |
| `--paused` | Labor stops after the frame with four logs on site. |
| `--blocked` | Entrance closes after the roof. Six installed, three work, one unmet need. |

The last two examples stay interrupted for inspection. The automated tests also restore and resume both. Clearing an interruption spends nothing. Each still needs the remaining work.

## Source and evidence

| Item | Revision |
| --- | --- |
| Documentation | `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21` · [Map](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/README.md) · [Agreement](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/contracts.md) · [Roadmap](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/04-building.md) |
| Worktree | `../building` on `prototype/resources-construction` tracking `origin/prototype/resources-construction`. Clean on entry. No local changes needed to continue. |
| Base | `develop` at `7156d5c8ac0216bc169156a94a5b321b247c61db`, game tree `ece162075f7c2b0af82dd29674770b2ef3a06f54` |
| [B2 code](https://github.com/mplepera-ai/EOD/commit/a8b792d4c672ca25414fa512692a0a36cacdbbb3) | `a8b792d4c672ca25414fa512692a0a36cacdbbb3` · game tree `12fc995adfd32ede2b6f146e4cae4d594e5c5123` · prototype tree `b11e2e47144ae6d8ff06a96cb5a29fc7fc6d2d1a` |
| [B3 starting parent](https://github.com/mplepera-ai/EOD/commit/34ef94982f449b53dccd06015328d0449b51a3fc) | `34ef94982f449b53dccd06015328d0449b51a3fc`, the B2 notes commit. Identical game tree to tested B2. |
| [Tested B3 code](https://github.com/mplepera-ai/EOD/commit/466ecf999197423dbd54e8a7111ee2ef491be6a9) | `466ecf999197423dbd54e8a7111ee2ef491be6a9` · game tree `13ce7648562a8d8e536520eb5af213e9b7e43150` |
| [Tested directory](https://github.com/mplepera-ai/EOD/tree/466ecf999197423dbd54e8a7111ee2ef491be6a9/game/prototypes/eod_build) | `game/prototypes/eod_build/` · tree `2d37a95019739cad8076c87dd0be845432557997` |
| [Shared first-home input](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/first-home.json) | Byte-identical copy in the prototype. Git blob `c6b5fac2f6244de9f786d2651a8c64f264b23a4f`. Seed 104. |
| Handoff | Separate notes-only child of the code checkpoint. [Checksums](B3/checksums.sha256) cover this handoff, the prototype and B3 evidence. Use `git log -1 --format=%H -- notes/parallel/building/B3/checksums.sha256` here for the evidence SHA. |

## Construction and accounting

- `cottage_plot.gd` tests the single fixture parcel. Its 25 half-meter cells must be free. A four-direction search on the 13 × 13 grid finds a nine-cell approach from the protected service lane to the door. Reservation happens only after every check succeeds. The builder rechecks ownership and access at work boundaries.
- `cottage_workers.gd` uses the scripted B2 supplier. At tick 133 all six logs have arrived. The crew steps clear of the walls over four ticks. Worker 202 reaches the work position at (378, 388) cm. None of those steps costs construction labor.
- `cottage_run.gd` computes available stock from the uninstalled IDs in the delivery history. Frame, walls and roof each consume two distinct logs and one work unit. Occupancy costs the fourth work unit and zero logs. The grant names household 101 and site 501. Retrying the same command returns the existing receipt. A conflicting retry, a stage skip and a second proposal cannot change the balance.
- The [14 cottage events](B3/construction.jsonl) reference the [39 supplier events](B2/receipts.jsonl) by delivery ID. The streams have separate numbering. Each installment reports the builder, log IDs, delivery sources, work, balances and causal parent. [Independent reconciliation](B3/review.md) follows each log from harvest to installation.
- `worksite.gd`, `clearing.gd`, `cottage.gd` and `receipt_strip.gd` show committed stages. The original banded logs move from delivery stock into the cottage. A closed door and dark windows distinguish a finished roof from an occupied home. The camera and inspection card cannot grant work or shelter.

## Reproduce the focused checks

Run the shell blocks in order. Fetch the branch and inspect any newer handoff and diff before resuming. The recorded environment was Debian 13 x86-64 with Godot executable SHA-256 `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`. The B2 manifest includes its old handoff and scene files, so verify that manifest inside its original archive.

```sh
b2=34ef94982f449b53dccd06015328d0449b51a3fc
b3=466ecf999197423dbd54e8a7111ee2ef491be6a9
notes=notes/parallel/building
git merge-base --is-ancestor a8b792d4c672ca25414fa512692a0a36cacdbbb3 "$b2"
git merge-base --is-ancestor "$b2" "$b3"
git merge-base --is-ancestor "$b3" HEAD
git rev-parse HEAD HEAD:game HEAD:game/prototypes/eod_build
git diff --exit-code a8b792d4c672ca25414fa512692a0a36cacdbbb3 "$b2" -- game
git diff --exit-code "$b3" HEAD -- game
git diff --exit-code "$b2" HEAD -- "$notes/B1" "$notes/B2"
git diff --exit-code 7156d5c8ac0216bc169156a94a5b321b247c61db HEAD -- . ':!game/prototypes/eod_build/' ':!notes/parallel/building/'
sha256sum -c "$notes/B3/checksums.sha256"
old="$scratch/before"
mkdir "$old"
git archive "$b2" game "$notes" | tar -xf - -C "$old"
(cd "$old" && sha256sum -c "$notes/B2/checksums.sha256")
```

Run two clean repetitions on each revision. The next block also extracts the [B2 sweep](B2/boundaries.md). All probe folders must be new. Each writer and reader uses a separate Godot process.

```sh
awk '/^```gdscript$/{copy=1;next} /^```$/{copy=0} copy' "$notes/B2/boundaries.md" > "$scratch/boundaries.gd"
for rev in before after; do
    project=game
    if [ "$rev" = before ]; then project="$old/game"; fi
    for pass in 1 2; do
        key="$rev-$pass"
        out="$scratch/results-$key"
        mkdir "$out"
        for test in timber supply; do
            test_home "$key-$test"
            godot --headless --path "$project" --script "res://prototypes/eod_build/test_$test.gd" > "$out/test-$test.txt" 2>&1
        done
        for mode in write read; do
            test_home "$key-$mode"
            godot --headless --path "$project" --script res://prototypes/eod_build/supply_probe.gd -- "$mode" "$out" > "$out/$mode.txt" 2>&1
        done
        cmp "$out/test-timber.txt" "$notes/B1/test-timber.txt"
        cmp "$out/continuous.jsonl" "$out/restarted.jsonl"
        for name in test-supply.txt tasks.jsonl receipts.jsonl restart.json continuous.jsonl restarted.jsonl; do
            cmp "$out/$name" "$notes/B2/$name"
        done
    done
    diff -r "$scratch/results-$rev-1" "$scratch/results-$rev-2"
    test_home "$rev-sweep"
    godot --headless --path "$project" --script "$scratch/boundaries.gd" > "$scratch/$rev-sweep.txt" 2>&1
done
diff -r "$scratch/results-before-1" "$scratch/results-after-1"
cmp "$scratch/before-sweep.txt" "$scratch/after-sweep.txt"
for pass in 1 2; do
    out="$scratch/cottage-$pass"
    mkdir "$out"
    test_home "home-$pass-test"
    godot --headless --path game --script res://prototypes/eod_build/test_cottage.gd > "$out/test-cottage.txt" 2>&1
    for mode in write read; do
        test_home "home-$pass-$mode"
        godot --headless --path game --script res://prototypes/eod_build/cottage_probe.gd -- "$mode" "$out" > "$out/$mode.txt" 2>&1
    done
    for name in test-cottage.txt construction.jsonl move-in.json; do
        cmp "$out/$name" "$notes/B3/$name"
    done
done
diff -r "$scratch/cottage-1" "$scratch/cottage-2"
```

The [construction checkpoints](B3/move-in.json) are trusted, same-engine experiments after supply closes. They carry the original supplier state, project history, footprint, command results and grant. The writer produces temporary `roof.bin` and `occupied.bin` files. The reader finishes the roof and separately reloads the occupied cottage. The B2 probe covers the earlier mid-haul restart. No live slots or production saves are used.

## Compatibility and rendered review

The startup and settlement runs used clean archives of each game tree. The commands below reuse `old` and `test_home` from above. Record the suite exit even on failure. Check [the startup log](B3/startup.txt), [village results](B3/village.txt) and both full transcripts.

```sh
for rev in before after; do
    project=game
    if [ "$rev" = before ]; then project="$old/game"; fi
    test_home "$rev-default"
    godot --headless --path "$project" --verbose --fixed-fps 30 --quit-after 5
    test_home "$rev-village"
    godot --headless --path "$project" --verbose --fixed-fps 30 --quit-after 5 res://preview/village_life.tscn
    test_home "$rev-suite"
    status=0
    godot --headless --path "$project" --script res://tests/run.gd || status=$?
    echo "suite exit=$status"
done
for logic in 1e-1b 1e-2; do
    test_home "logic-$logic"
    godot --headless --path game -s "$PWD/notes/$logic/logic.gd"
done
for tick in 12 24 96; do
    test_home "offers-$tick"
    for mode in write read; do
        godot --headless --path game -s "$PWD/notes/1e-2/offers.gd" -- "$tick" "$mode"
    done
done
scene=res://prototypes/eod_build/worksite.tscn
test_home direct-default
godot --headless --path game --fixed-fps 20 --quit-after 2040 "$scene"
for option in b1 b2 no-timber five paused blocked zero-need occupied-cell reserved-cell service-route closed-door no-access; do
    case "$option" in
        b1) frames=440 ;;
        b2) frames=1400 ;;
        five|paused|blocked) frames=2040 ;;
        *) frames=120 ;;
    esac
    test_home "direct-$option"
    godot --headless --path game --fixed-fps 20 --quit-after "$frames" "$scene" -- "--$option"
done
```

The [movie](B3/first-home.mp4) uses the unmodified scene at twice playback speed without input. The [inspection and control images](B3/README.md) are separate viewport captures at 1280 × 720. [Review instructions](B3/review.md) include the inspection driver and independent material check. The recorded X11 display used private Xvfb, Mesa llvmpipe, Vulkan Mobile and FFmpeg 7.1.6. Godot recorded the project viewport at 1152 × 648.

```sh
test_home movie
out="$(mktemp -d)"
godot --path game --display-driver x11 --rendering-method mobile --rendering-driver vulkan \
  --audio-driver Dummy --resolution 1280x720 --fixed-fps 16 --time-scale 2 --disable-vsync \
  --quit-after 800 --write-movie "$out/frame.png" res://prototypes/eod_build/worksite.tscn
ffmpeg -v error -framerate 16 -i "$out/frame%08d.png" -frames:v 800 -c:v libx264 -crf 19 \
  -preset slow -pix_fmt yuv420p -movflags +faststart -an "$out/first-home.mp4"
ffprobe -v error -count_frames -show_entries stream=codec_name,width,height,pix_fmt,r_frame_rate,nb_read_frames,nb_frames,duration -of json "$out/first-home.mp4"
ffmpeg -v error -xerror -i "$out/first-home.mp4" -f null -
```

The display reported two interface enumeration warnings. Rendering continued over loopback. The baseline shared the host with development. Functional checks, rendering and regression tests overlapped in separate disposable homes. None of their timings establishes device performance or a benchmark comparison.

## Results and first divergences

| Check | Expected and observed |
| --- | --- |
| [Verify B2](B3/verify-b2.txt) | Correct ancestry, matching game and prototype hashes, all 32 original checksums and the pinned input passed. Two clean passes on B2 and two on B3 each passed B1’s 427 checks and B2’s 1,992 checks. All focused runs exited 0. |
| [Two-log restart](B2/restart.json) | Every writer and reader exited 0. Continuous and restored traces matched for all 39 rows from tick 95 to 133. The B2 task, receipt and restart samples matched byte for byte. Both [sweeps](B2/boundaries.md) passed 100 restores, 4,950 later ticks and 140 interruption cases. |
| [B3 tests](B3/test-cottage.txt) | Exit 0 twice, 1,213 checks each. Covered 75 footprint conflicts, access, duplicate proposals, premature and stale work, ten scenario controls, material conservation, damaged checkpoints, retry, pause, replay and read-only inspection. Both runs gave the same ordered results. |
| [Move-in](B3/reload.txt) | Two independent writer and reader pairs exited 0. All outputs matched between runs. The roof and occupied paths each repeated 32 reads and retries. Both ended with one grant, zero shortage and the same fingerprint as uninterrupted play. |
| [Additional construction sweep](B3/boundaries.md) | Exit 0 twice. Each pass restored all 36 post-supply boundaries across five scenarios and matched 152 later ticks. This includes each approach step and resumption after both interruptions. |
| [Startup](B3/startup.txt) | Both standard and Village Life launches exited 0 before and after. Their verbose logs were byte-identical. No prototype loaded on either path. All 13 direct worksite launches exited 0. |
| [Village checks](B3/village.txt) | All eight processes exited 0. Passed 258 Village Life and 127 Village Book checks, plus separate write and read runs at ticks 12, 24 and 96. The combined transcript matched B2 exactly. |
| [Full B2 suite](B3/b2-suite.txt) and [full B3 suite](B3/b3-suite.txt) | Both exited 1. Each passed 5,178 of 5,179 checks across 56 groups. Only the existing launcher assertion failed. The transcripts matched after masking microsecond measurements. |
| [Movie](B3/capture.txt) and [inspection](B3/inspection.txt) | Exit 0. Encoded and decoded 800 frames at 16 fps. The inspection driver recorded nine states. After 32 viewport clicks the fingerprint and single grant were unchanged. |

The first inherited failure was `production gameplay shell runnable from project`. The assertion in `game/tests/phase1a3.gd` expects `res://app/gameplay/gameplay_shell.tscn`. The project selects `res://performance/android_launcher.tscn`. The same failure occurred before B3. Both files are outside the lane and unchanged. All groups ran. The raw logs retain timing values. The six logs below each normalize to SHA-256 `3d5af017dcb1e1498a81d61c7b7b03cc5d8ac7b7cfdf1b00676e8fd9f5eda7cf`.

```sh
for log in B1/parent-suite.txt B1/prototype-suite.txt B2/b1-suite.txt B2/b2-suite.txt B3/b2-suite.txt B3/b3-suite.txt; do
    sed -E 's/([a-zA-Z0-9_]*us)=[0-9]+/\1=<time>/g' "notes/parallel/building/$log" | sha256sum
done
```

The first development run exposed an ambiguous event type in GDScript. The command now binds the event name as a string. Early renders also put a worker under the eaves and the Inspect button over the tree label. The crew now walks to recorded positions before the first work unit, and the controls leave the label visible. All reported B3 results use the corrected code pin.

## Dependencies and material offered for review

The shared input supplies one household, plot, worker offers and stage costs. The parcel grid, work positions, interruptions and scripted supply limits are B3 test inputs. The [V3 handoff](https://github.com/mplepera-ai/EOD/blob/8181ccd179838ace8eb3191a9859ccf4a791ca7e/notes/parallel/villagers/HANDOFF.md) on `prototype/living-village-ai` and [G4 handoff](https://github.com/mplepera-ai/EOD/blob/ea118a7c109fda62554bcd23fefa8853e549fa7b/notes/parallel/graphics/HANDOFF.md) on `prototype/visual-upgrade` were reviewed for context. There is no agreed integration for these arrivals or assets. The demonstration uses local scripted workers and simple meshes. It does not establish autonomous villager selection or production housing behavior.

- **V** can compare the [task samples](B2/tasks.jsonl), [arrivals and deliveries](B2/receipts.jsonl) and [builder positions](B3/construction.jsonl). The approach ends at cottage receipt 10.
- **G** can inspect [stage timing and images](B3/README.md) alongside installation receipts 11–13 and occupancy receipt 14.
- **F** can use the [move-in checkpoints](B3/move-in.json), [construction sweep](B3/boundaries.md) and [original haul snapshot details](B2/restart.json) to compare restart requirements.

All new samples belong to this handoff revision. B1 and B2 evidence is preserved at the starting parent. No shared files, save schema, startup behavior, existing tests, production code or sibling assets changed.

## Review gates

| Gate | B3 disposition |
| --- | --- |
| Logic | Passed proposal, access, reservation, stage cost, shortage and exactly-once grant tests. |
| Compatibility | Startup and village outputs matched. The inherited launcher assertion remains open. |
| Endurance | The bounded construction and hauling sweeps passed. Long-running worlds and device tests are outside this prototype. |
| Meaning | Six harvested and delivered, six installed, zero loose, carried, unspent or lost at completion. Four work units produce one place for household 101. Tree 303 remains standing. |
| Experience | The continuous film and controls show stage, costs, shortage and delay. Human comprehension and Matthew’s acceptance remain pending. |
| Scope | Only `game/prototypes/eod_build/` and `notes/parallel/building/` changed. Independent review is pending. |
| Explainability | Two linked ledgers identify each log, builder, work step and shelter grant. Inspection reads copies. The named examples use scripted decisions. |

## Next operation

Review [the final nine seconds](B3/first-home.mp4) beside [the five-log control](B3/five.png) and [the blocked entrance](B3/blocked.png). No B3 implementation decision is outstanding. Only Matthew accepts this checkpoint. Keep PR 18 in draft. No later milestone has been dispatched.

**Next eligible milestone · B4 · Turn the cottage into a reusable building system**

> Continue EOD Session 4 on `prototype/resources-construction` for B4 only. Read the latest building handoff, pinned roadmap and working agreement. Verify B3, repeat the timber, supply, cottage and restart checks, then separate building definitions from shared transactions. Demonstrate a cottage and stockpile shed competing for six timber. Cover partial work, repair, cancellation with explicit salvage, clean footprints and labor and material receipts. Follow the B4 fixture limits, run the compatibility checks and update the handoff and draft PR #18 with evidence. Do not merge.
