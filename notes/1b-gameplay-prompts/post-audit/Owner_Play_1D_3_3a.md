# 1D.3.3a · Owner play sheet

**Purpose** — Find out whether the island tells a story you can follow and whether you want to intervene again. Use a throwaway desktop world. Leave personal saves alone. This is a gameplay test, with no mobile export or formal acceptance.

## Start the right scene

Use Godot 4.7.2 stable and a disposable copy of [the exact source](https://github.com/mplepera-ai/EOD/archive/78be78bef9000a1a8fa5826aa676a671aeaab4b8.zip). The project is inside `game`. Use a fresh test OS account or isolate the development data. This is the verified checkpoint build, before Touch and Discovery. A second checkout alone can share the same Godot user directory. Do not copy saves between scenarios.

On Windows, the following optional PowerShell steps create a detached worktree and change only that throwaway copy's project name to give it its own Godot data directory. Run from an existing EOD checkout. Review the Git output before opening the project. The script is provided for Windows and was not run as part of this review.

```powershell
git fetch origin fix/1d3-3a-scenario-checkpoints
if ($LASTEXITCODE -ne 0) { throw "Fetch failed" }
$pin = "78be78bef9000a1a8fa5826aa676a671aeaab4b8"
$actual = git rev-parse FETCH_HEAD
if ($LASTEXITCODE -ne 0 -or $actual -ne $pin) { throw "The fetched branch differs from the reviewed build" }
$label = "EOD-D1-" + [guid]::NewGuid().ToString("N")
$play = Join-Path $env:TEMP $label
git worktree add --detach $play $pin
if ($LASTEXITCODE -ne 0) { throw "Worktree creation failed" }
$project = Join-Path $play "game\project.godot"
$config = [IO.File]::ReadAllText($project)
$old = 'config/name="Echoes of Divinity Renderer Benchmark"'
if (-not $config.Contains($old)) { throw "Unexpected project settings" }
[IO.File]::WriteAllText($project, $config.Replace($old, ('config/name="' + $label + '"')), [Text.UTF8Encoding]::new($false))
Write-Output $project
```

Import the printed project file. Open **res://preview/sacred_focus.tscn** and press **F6**. F5 starts the benchmark. Play at a comfortable desktop size first. Use drag to pan, the wheel to zoom and right-drag to orbit. Tap a villager or object to inspect. The scene starts running. Pause when needed.

## First impressions · avoid spoilers

1. Give yourself two minutes with no directions. What seems wrong on the island? What made you think so? What would you try first?
2. Try one power without a walkthrough. Does the game make the target, cost and effect clear? Does anything make you hesitate?
3. Follow one person. Can you explain a later choice or belief from what the game shows? Was there a moment you wanted to investigate?
4. If you can, spend 30 active minutes at 1×. Note visible stalls, ignored commands, repetitive stretches and when you first run out of interesting things to do. You can stop early. Record the reason.

Keep this test world disposable. A first checkpoint may pause the display for several seconds. At 30 minutes the auditor measured waits of roughly 15–35 seconds. A Focus rain world reached its save limit around 70 minutes at 1× or 18 minutes at Fast. Stay at 1× for the first session. If a save fails, record the message.

## Controlled comparison · read after first impressions

- **Silence.** Replay and let the drought unfold. Observe what the villagers do unprompted.
- **Rain.** Replay. At 1×, pause when the drought countdown shows **46 seconds left** (tick 20 of 66). Choose Rain, target West Ridge and confirm once while paused. Resume at 1×. On this exact route, look for the cairn around tick 56. Inspect it and villager 12. Can you distinguish who saw the rain from who heard about it? The builders in the reference are 6, 12 and 13. A different cast time is a different route.
- **Checkpoint, optional.** In this disposable world only, press F7 once early. Wait for confirmation, resume, let something change, then press F8. The recovered world should be paused. Check that your earlier state returns. Late operations can take tens of seconds. Avoid relying on this build for valuable progress. Do not swap files or intentionally interrupt a write.
- **Small screen.** Briefly check the top controls at 832×468 if practical. Record whether the Rain overlap conceals information or prevents input.

## Report back

Record your first action, the clearest villager story, the first confusing moment, the longest wait, anything lost after restore and one thing you wish you could do next. Include the route, approximate tick, screen size and screenshot for any issue. For 1D, record whether the world felt understandable and worth influencing. List any changes needed before acceptance separately from wishes for the new interface. No decision is assumed.
