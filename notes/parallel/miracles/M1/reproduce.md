# Reproducing the Divine Hand trial

Use the game from code commit `f4c2b671b6eca96874d6c3d7e78fa455e61b753e` and the notes from its separate handoff commit on `prototype/divine-powers`. Run from the repository root in Windows PowerShell with Godot 4.7.2 stable console. Assertions must be enabled. The project already selects Mobile. There are no added dependencies, plug-ins, imports, autoloads or override files.

## Play or repeat the scripted checks

Set `$Godot` to the pinned console executable. The first command runs the targeted checks, the production controls and the scripted Mobile recording. Omit both switches for the three focused suites and the fresh replay only. The script creates a new temporary directory every run. No private save slot is used.

```powershell
$Godot = (Get-Command Godot_v4.7.2-stable_win64_console.exe).Source
& ./notes/parallel/miracles/M1/verify.ps1 -Godot $Godot -Regression -Film
```

For manual play from an isolated shell use the following. To run from the editor with the same isolated environment, replace the last invocation with `& $Godot --editor --path game`, open `res://prototypes/eod_miracles/miracle_lab.tscn` and press F6. F5 still runs the benchmark launcher.

```powershell
$env:APPDATA = Join-Path ([IO.Path]::GetTempPath()) ("EOD-M1-" + [Guid]::NewGuid())
$env:LOCALAPPDATA = "$env:APPDATA/local"
New-Item -ItemType Directory -Path $env:LOCALAPPDATA -Force | Out-Null
& $Godot --path game --rendering-method mobile --resolution 1440x810 res://prototypes/eod_miracles/miracle_lab.tscn
```

1. Leave the clock paused. Tap the ring around 300-1, then tap the stream. See the refusal with reserve still 5. Cancel with the button or Escape.
2. Drag the log to the rack. Releasing only previews the move. Confirm once. Look for the same ID on the rack, one filled segment, 4 reserve and a two-tick cooldown. Double confirmation cannot spend again. The presentation has a 650 ms arc even when simulation time is paused.
3. Restart and select 1× or 4× without aiming. Watch carrier 202 collect 300-1 at tick 8 and deliver it at tick 11 with 5 reserve. The post-delivery state leaves the cottage at its footprint.
4. Restart, turn the receiving point off and aim at the rack. Accept the suggested ground aim, then confirm separately. Custody stays loose. Advance until pickup. The worker waits with the log until the point reopens.
5. Aim and press Pause or switch application focus. The quote is discarded. Running with a pending quote invalidates it on a new revision. The model test separately holds a quote until after the carrier has taken custody and attempts the stale commit.

## Parent comparison and the known failure

I used `git archive --format=tar -o <scratch>/initial.tar 7156d5c8ac0216bc169156a94a5b321b247c61db game notes/1e-1b notes/1e-2` and extracted into an empty temporary parent directory. Repeat each command below from the extracted parent and the tested worktree, starting a new disposable profile before each invocation as above. Use the last command only on the candidate.

```powershell
& $Godot --headless --path game --script res://tests/run.gd --quit-after 600
& $Godot --headless --path game --verbose --fixed-fps 30 --quit-after 5
& $Godot --headless --path game --verbose --fixed-fps 30 --quit-after 5 res://preview/village_life.tscn
& $Godot --headless --path game --verbose --fixed-fps 30 --quit-after 5 res://prototypes/eod_miracles/miracle_lab.tscn
```

Compare the `Loading resource: res://` lines and all warnings or errors. In the suite transcripts ignore only numeric time values matching `([a-zA-Z0-9_]*us)=[0-9]+`. Both default-project suite runs must expose the inherited launcher mismatch. Keep their exit codes visible. A changed first failure, extra mismatch or changed check count needs investigation. The known assertion in `game/tests/phase1a3.gd` expects the gameplay shell as the F5 main scene while `project.godot` names the benchmark. No alternate project configuration was substituted.

## What is replayed

The common input is the exact JSON from docs commit `ec23a95f0b17be8db65d78839eb54bf12495a81b`. Check with `git rev-parse ec23a95:notes/1b-gameplay-prompts/parallel/first-home.json HEAD:game/prototypes/eod_miracles/first-home.json`. Both must be `c6b5fac2f6244de9f786d2651a8c64f264b23a4f`. The overlay, patch and carrier responses are deterministic. No random draws or frame-time choices are used by the fixture.

The two `test_lab.gd` processes each inject mouse and touch events, replay the two routes at both speeds and compare every whole tick from 0 through 16. Each SHA-256 covers the ordered pair of traces, including worker position, custody, reserve, revision, ready tick, receipts, effects and history. The runner requires byte-identical transcripts. This starts anew from the same inputs. It makes no claim of restoring a live timber save. Three independent pairs of production Village Book writers and readers use their own shared profiles at ticks 12, 24 and 96.

## Capture and verification

The film mode of `test_lab.gd` sends the same viewport input used by the controls and saves six key PNGs plus 188 numbered JPEG frames at 12 frames per simulated second. Frames are read after Mobile draws. No artwork or input layer is substituted. A locally installed FFmpeg encoded the JPEGs in numeric order via standard input. Equivalent command with an FFmpeg build supporting image sequences, run within the frames directory, follows.

```sh
ffmpeg -framerate 12 -i %03d.jpg -an -c:v libvpx-vp9 -deadline realtime -cpu-used 3 -b:v 0 -crf 20 -pix_fmt yuv420p hand.webm
```

Encoding is optional. The film checks run without FFmpeg. Font availability and renderer hardware may change pixels. Functional checks, trigger order and identity should agree. The hash list uses repository-relative paths, LF text and SHA-256 for all eight game files plus the notes and evidence except the manifest itself.
