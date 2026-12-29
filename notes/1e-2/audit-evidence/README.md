# Review evidence · draft 16

Use [the review report](../README.md) for source pins, the exact save table and the timing analysis. [verified.txt](verified.txt) is the aggregate output. [controls.txt](controls.txt) records deliberate failures against disposable log copies. [inventory.tsv](inventory.tsv) identifies each file's provenance and SHA-256. The [old aggregate challenge](old-rejection.txt) exits 1 on the unsupported table explanation despite the earlier 127 count. The original [pre-correction evidence](../evidence/) remains untouched.

## Provenance

The recovered local series comprised four commits on top of 99197c8. The source was already committed and the working tree was clean. Before fetching, the recovery preserved local commits, working files, probes, existing ZIPs and prior outputs outside the checkout. No reset, pull, history rewrite or recreation of user-facing code was needed. The [pins](pins) are the recovered checkpoint, game tree, parent and documentation head in that order. [Recovered digests](probes.sha256) refer to the scripts at f1e749d. Use [final digests](final-probes.sha256) to check the revised Python and shell tooling and unchanged Godot probes from the repository root.

| Origin | Coverage |
|---|---|
| Recovered completed runs on the corrected source | [Logic](logs/proof.log), [fit](logs/fit.log), [navigation](logs/navigation.log), [12](logs/offer-12-read.log), [24](logs/offer-24-read.log), [96](logs/offer-96-read.log) save/reload pairs, both double-cast probes, both adjacent Rain pairs and their actor surveys, parent Rain route, 11 viewport tours and source frames, Village Life logic and regular startup, opening, original activity and parent Rain survey |
| Fresh after recovery | The other four adjacent pairs, all eight candidate route runs, both serial 30-minute sessions, all three Fast launches, ZIP startup and two ZIP tours, film encode, stripped startup, revised activity, three surveys, six paired routes, both Village matrix routes including 2160, six Village tours and close-up, Touch smoke, nine profiles, D1 candidate, V1 controls and aggregate checks |
| Reused from prior publication with exact relevant inputs | Parent quiet route, prior quiet activity control, and the two 120-tick scene film traces. These controls use the same parents or leave the notebook closed throughout. The original Touch regression folders supply the #15 parent record and unchanged historical scene checks, controls, restart, startup, and historical D1 parent. No Touch route reads Village Life's revised notebook. Candidate profiles, Touch smoke, port D1, transcript and summary were replaced with fresh results. |
| Excluded | Interrupted processes, results without an exit, earlier offer wording, earlier 380-frame footage, old live traces for the changed notebook and development profiles. No human answers, device tests or owner approval were obtained. |

[Recovery log](progress.txt) records stages in UTC through aggregate verification. [Intake digests](reused.txt) show the recovered files considered, including the original stripped and activity-village logs superseded by fresh runs. `logic.log` at intake becomes `proof.log`. The older sampled matrix was staged before the fresh rerun and replaced in full. Only the fresh copies are delivered here. Original working paths are included for provenance. Use relative paths in this directory for review.

## What to check

| Question | Raw records |
|---|---|
| Which job was offered? | [Quiet](logs/revised-silence-write.log) and [Rain](logs/revised-rain-write.log) give counts, six idle decisions and the original two-task event. [Before](pics/extracted/wait.png), [later](pics/extracted/before.png) and [two tasks](pics/extracted/options.png) were rendered from the extracted ZIP. |
| Are the memories separated? | [Normal](logs/normal.log), [listener](pics/normal/listener.png), [speaker](pics/normal/speaker.png), [return](pics/small/back.png), [no knowledge](pics/normal/none.png), [public history](pics/normal/clearing.png), [recovery](pics/extracted/recovery.png), [earlier rain](pics/extracted/earlier-rain.png) |
| What was delivered? | [Available](pics/normal/available.png), [consumed](pics/normal/used.png), [diner](pics/normal/diner.png), [watered](pics/water/result.png), [released](pics/early/released.png), [returned](pics/late/result.png) |
| Were input and time preserved? | [Worker and replay](logs/locks.log), [real time](logs/desktop.log), [Fast](logs/fast.log), [ZIP Fast](logs/package.log), [ZIP startup](logs/startup-zip.log), [ZIP normal](logs/project.log), [ZIP offers](logs/extracted.log). [Offline walkthrough](walkthrough.mp4) and [capture log](logs/film.log) use scripted time. |
| Does reading change the world? | Under [logs](logs/), compare parent-ROUTE against ROUTE-{plain,read}-{1x,Fast}. Each ROUTE line includes the event count, ledger, RNG, spell and authority. PROOF adds envelope length, next ID, reserve, memories, villagers, jobs and continuation. For each of silence, rain, focus compare {base,revised}-ROUTE-{write,read}. A failed write must preserve both files and the live snapshot. |
| Does Village Life still agree? | [258 checks](village/logs/logic2.log), [activity](village/activity.md), [access](village/access.txt), [verification](village/verified.txt), [matrix, paired and launch traces](village/logs/). The largest logs are gzip-compressed without changing content. |
| Are the inherited suites intact? | [Parent](inherited/check.txt) and [candidate](candidate/check.txt) include startup, all prior restart comparisons and V1. [D1](candidate/logs/port.log) gives 1,367 focused checks plus four routes with seven hashes and six continuation pairs each. [Gameplay](candidate/d1-port/history.log) has 5,179 checks in 56 groups, zero failures. [Benchmark](candidate/d1-port/benchmark.log) has the sole permitted failure, production gameplay shell runnable from project, exit 1. The gameplay runner uses its established disposable launcher configuration. |
| Does storage fail safely? | [Foreign-primary recovery, rotation and rollback](candidate/d1-port/scenario-write.log), [restart](candidate/d1-port/scenario-read.log), [forgeries](candidate/d1-port/forgeries.log), [readback](candidate/d1-port/readback.log), [faults](candidate/d1-port/faults.log), [storage](candidate/d1-port/storage-write.log), [horizon](candidate/d1-port/limit-write.log) |
| Are controls sensitive? | [V1](logs/v1.log) twice accepted 8 and refused 48, including the same 3 retained live stalls per reference. [Candidate](logs/candidate-v1.log) accepted 5 and refused 45 without live fixtures. [New negative controls](../negative_controls.py) start and end with intact evidence and run the aggregate for each damaged copy. |

## Reproduction

[run.sh](../run.sh) is the full serialized recipe. Run from a clean clone with history. The [Village Life](../../1e-1b/run.sh) and [Touch](../../1e-1/run.sh) launchers supply the inherited settings. Collection used the same probes split into independent stages. Parent controls used the clean #15 worktree. Shell variables below stand for absolute directories. Use a new HOME and XDG data, config and cache directories for each independent run. Only corresponding writers and readers share a disposable profile. No save goes into either deliverable.

```bash
export HOME="$profile" XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache"
# Example headless invocation, with probe and arguments from run.sh
timeout 4200 godot --headless --path "$game" --resolution 1280x720 --script "$probe" --quit-after 600 -- "$@"
# Example display invocation, with the screenshot directory first
timeout 4200 godot --path "$game" --rendering-method mobile --resolution "$size" --audio-driver Dummy --max-fps 15 --disable-vsync --script "$probe" -- "$pics" "$@"
# Direct scene startup in the extracted project
timeout 4200 godot --path "$project/game" --rendering-method mobile --resolution 1280x720 --audio-driver Dummy --max-fps 15 --disable-vsync --quit-after 40 res://preview/village_life.tscn
python3 -u notes/1d3-3a/verify.py "$new_d1_output"
python3 notes/1e-1/check.py "$candidate"
python3 notes/1e-1b/verify.py "$village/logs"
python3 notes/1e-2/verify.py
python3 notes/1e-2/negative_controls.py
```

The split runners captured combined stdout and stderr and appended process status to Godot logs. The direct scene smoke has no script marker. Its renderer, clean exit and subsequent inspection checks are required. Inherited launchers retain their own per-process timeouts. The live sessions ran separately before the non-timed work. Parallel headless runtimes have no performance meaning. For the offline archive, extract to a new folder, check `sha256sum -c MANIFEST.sha256` there and run the final two commands. Reproducing the full game runs requires the Git history and pinned parent.
